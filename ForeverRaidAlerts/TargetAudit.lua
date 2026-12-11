local _, ns = ...
local spells = {[3337]=1250387, [3345]=1298627}
ns.targetAuditSpells = spells
local current
local function plain(value)
    return issecretvalue and not issecretvalue(value)
end
local function outputRow(p)
    local r=p.row
    r.export=table.concat({"FRA64","P",p.key,p.id,p.stamp,p.build,p.ticks,p.blocked,p.unknown,
        #r.events,p.dropped,p.late and 1 or 0,r.status,math.floor((GetTime()-p.start)*1000),p.pullOffset}, "|")
end
local function saveEvent(p,e)
    p.row.events[e.index]=table.concat({"FRA64","S",p.key,e.group,e.guid,e.instance,e.slot,
        e.first,e.last,e.clear or "-",e.firstIcon,e.icon,e.changes},"|")
end
local function cleared(p,guid,ms)
    local old=p.active[guid]
    if old then old.clear=ms;saveEvent(p,old);p.active[guid]=nil end
end
local function addObservation(p, guid, instance, slot, icon, ms)
    local key=guid..":"..instance
    if p.active[guid] and p.active[guid].instance~=instance then cleared(p,guid,ms) end
    local entry=p.seen[key]
    if not entry then
        if #p.row.events>=64 then p.dropped=1;return end
        if not p.groupAt or ms-p.groupAt>1500 then p.group=p.group+1;p.groupAt=ms end
        entry={index=#p.row.events+1,group=p.group,first=ms,guid=guid,instance=instance,slot=slot,firstIcon=icon,icon=icon,changes=0}
        p.seen[key]=entry
        if UnitName then
            local ok,name=pcall(UnitName,slot)
            local same=UnitGUID(slot)
            if ok and plain(same) and same==guid and plain(name) and type(name)=="string" then
                p.row.names[guid]=name
            end
        end
    end
    if type(icon)=="number" then
        if entry.publicIcon~=nil and entry.publicIcon~=icon then entry.changes=entry.changes+1 end
        entry.publicIcon=icon
    end
    entry.last,entry.icon,entry.clear=ms,icon,nil
    p.active[guid]=entry
    saveEvent(p,entry)
end
local function reason(p,key)
    p.row.reasons[key]=(p.row.reasons[key] or 0)+1
end
local function scanUnit(p, unit, ms)
    local identity=C_Secrets.ShouldUnitIdentityBeSecret(unit)
    if not plain(identity) or identity~=false then reason(p,"auditIdentity");return "unknown" end
    local visible=UnitIsVisible(unit)
    if not plain(visible) or not visible then reason(p,"auditVisibility");return "unknown" end
    local guid=UnitGUID(unit)
    if not plain(guid) or type(guid)~="string" or not guid:match("^Player%-%x+%-%x+$") then return "unknown" end
    local aura=C_UnitAuras.GetUnitAuraBySpellID(unit,p.spell)
    if not plain(aura) then reason(p,"auditSecretData");return "blocked" end
    if aura==nil then
        local same=UnitGUID(unit)
        if plain(same) and same==guid then cleared(p,guid,ms) end
        return
    end
    if type(aura)~="table" or not canaccesstable(aura) then reason(p,"auditSecretData");return "blocked" end
    local spell,instance=aura.spellId,aura.auraInstanceID
    if not plain(spell) or not plain(instance) then reason(p,"auditSecretData");return "blocked" end
    if spell~=p.spell or type(instance)~="number" then return "unknown" end
    local after=UnitGUID(unit)
    if not plain(after) or after~=guid then return "unknown" end
    local ok,icon=pcall(GetRaidTargetIndex,unit)
    if not ok or not plain(icon) then icon="?";reason(p,"auditIconUnknown") else icon=tonumber(icon) or 0 end
    addObservation(p,guid,instance,unit,icon,ms)
end
local function scan(p)
    if not (issecretvalue and canaccesstable and C_Secrets and C_Secrets.ShouldSpellAuraBeSecret
        and C_Secrets.ShouldUnitIdentityBeSecret and C_UnitAuras and C_UnitAuras.AuraIsPrivate
        and C_UnitAuras.GetUnitAuraBySpellID and UnitIsVisible) then reason(p,"auditNoAPI");return "unknown" end
    local private=C_UnitAuras.AuraIsPrivate(p.spell)
    local restricted=C_Secrets.ShouldSpellAuraBeSecret(p.spell)
    if not plain(private) or not plain(restricted) then reason(p,"auditSecretData");return "blocked" end
    if private~=false then reason(p,"auditPrivate");return "blocked" end
    if restricted~=false then reason(p,"auditSpellLock");return "blocked" end
    local ms=math.floor((GetTime()-p.start)*1000+0.5)
    local count=GetNumGroupMembers()
    if not plain(count) or type(count)~="number" or count<1 or count>40 then return "unknown" end
    local blocked,unknown=false,false
    for i=1,count do
        local ok,result=pcall(scanUnit,p,"raid"..i,ms)
        if not ok then reason(p,"auditQueryError");unknown=true
        elseif result=="unknown" then unknown=true
        elseif result=="blocked" then blocked=true end
    end
    return blocked and "blocked" or unknown and "unknown" or nil
end
local function history()
    if type(ForeverRaidAlertsDB.targetAudit)~="table" then ForeverRaidAlertsDB.targetAudit={} end
    return ForeverRaidAlertsDB.targetAudit
end
function ns.StopTargetAudit(reason)
    local p=current
    if not p then return end
    current=nil
    if p.job then p.job:Cancel() end
    p.row.status=reason or "stopped"
    outputRow(p)
end
local function enabled(id)
    local opts=ForeverRaidAlertsDB.targetAuditOff
    return type(opts)~="table" or not opts[id]
end
ns.TargetAuditEnabled=enabled
function ns.SetTargetAudit(id,on)
    local db=ForeverRaidAlertsDB
    if type(db.targetAuditOff)~="table" then db.targetAuditOff={} end
    db.targetAuditOff[id]=not on or nil
    if current and current.id==id and not on then ns.StopTargetAudit("disabled") end
end
local function eligible(id)
    local leader=UnitIsGroupLeader and UnitIsGroupLeader("player")
    return plain(leader) and leader==true and ns.engagedID==id and ns.Map()==2981 and ns.InEncounter()==true
        and IsInRaid() and DBM:IsEnabled()
        and ns.Enabled(ns.raids[2981].bosses[id]) and enabled(id)
end
function ns.StartTargetAudit(id,startedAt)
    if not spells[id] or not eligible(id) then return end
    ns.StopTargetAudit()
    local rows=history()
    while #rows>=12 do table.remove(rows,1) end
    local stamp=GetServerTime()
    local _,build=GetBuildInfo()
    local key=("%d-%d-%d"):format(id,stamp,math.floor(GetTime()*1000))
    local opened=GetTime()
    local p={id=id,spell=spells[id],key=key,stamp=stamp,build=build,start=opened,late=not startedAt,
        pullOffset=startedAt and math.floor((opened-startedAt)*1000+0.5) or -1,
        ticks=0,blocked=0,unknown=0,dropped=0,group=0,seen={},active={},row={status="open",events={},names={},reasons={}}}
    current=p
    table.insert(rows,p.row)
    local function tick()
        if current~=p then return end
        -- ENCOUNTER_END finalizes this record. Stop scanning while its deferred
        -- cleanup is pending, without relabelling a complete pull as partial.
        if ns.engagedID==id and ns.Map()==2981 and ns.InEncounter()==false then return end
        if not eligible(id) then ns.StopTargetAudit("stopped");return end
        p.ticks=p.ticks+1
        local ok,result=pcall(scan,p)
        if not ok or result=="unknown" then p.unknown=p.unknown+1
        elseif result=="blocked" then p.blocked=p.blocked+1 end
        outputRow(p)
        p.job=C_Timer.NewTimer(1,tick)
    end
    tick()
end
function ns.PrintTargetAudit(index)
    local rows=history()
    if #rows==0 then print(ns.L.auditEmpty);return end
    for i=#rows,1,-1 do
        local rank=#rows-i+1
        local r=rows[i]
        if (not index or index==rank) and type(r)=="table" and type(r.export)=="string" then
            local id,stamp,build,ticks,blocked,unknown,count,drop,late,state=r.export:match("^FRA64|P|[^|]+|(%d+)|(%d+)|(%d+)|(%d+)|(%d+)|(%d+)|(%d+)|(%d+)|(%d+)|(%w+)|%d+|%-?%d+$")
            if id and ns.raids[2981].bosses[tonumber(id)] and tonumber(stamp)<4102444800 then
                print(("#%d %s %s  "):format(rank,date("%m-%d %H:%M",tonumber(stamp)),ns.raids[2981].bosses[tonumber(id)].name)..
                    ns.L.auditSummary:format(ticks,blocked,unknown,count)..(drop=="1" and ns.L.auditFull or ""))
                if index and type(r.reasons)=="table" then
                    for key,count in pairs(r.reasons) do
                        if ns.L[key] and type(count)=="number" then print(ns.L[key].." × "..count) end
                    end
                end
                if index and type(r.events)=="table" then
                    for _,line in ipairs(r.events) do
                        local g,guid,inst,slot,f,l,clearedAt,firstIcon,icon,changes
                        if type(line)=="string" then g,guid,inst,slot,f,l,clearedAt,firstIcon,icon,changes=line:match("^FRA64|S|[^|]+|(%d+)|([^|]+)|(%d+)|([^|]+)|(%d+)|(%d+)|([^|]+)|([^|]+)|([^|]+)|(%d+)$") end
                        if g then print(ns.L.auditSight:format(g,slot,type(r.names)=="table" and r.names[guid] or guid,tonumber(f)/1000,tonumber(l)/1000,clearedAt=="-" and "?" or clearedAt,firstIcon,icon,changes)) end
                    end
                end
            end
        end
    end
    if index and (index<1 or index>#rows) then print(ns.L.auditEmpty) end
    print(ns.L.auditHint)
end

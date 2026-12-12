local _,ns=...
local L=ns.L
local frame,record,current
local deliveries={UNIT_SPELLCAST_START="start",UNIT_SPELLCAST_CHANNEL_START="channel",UNIT_SPELLCAST_SUCCEEDED="success"}
local crystalKeys={[1305867]="pulse",[1322304]="breaker",[1304518]="attune",[1305127]="expel"}
local catalog={}
-- These are confirmed encounter actors for observation only. They never
-- identify a pull, change its owner or turn a hidden event into a warning.
for _,boss in ipairs(ns.ordered) do
    local map=boss.raid.map
    if map==249 or map==2981 or (map==3052 and boss.id==3484) then
        local entry={boss=boss,casters={},skills={}}
        catalog[boss.id]=entry
        for cid,id in pairs(ns.recoveryBoss[map] or {}) do
            if id==boss.id then entry.casters[cid]={} end
        end
        for _,cid in ipairs(ns.additionalActors[boss.id] or {}) do entry.casters[cid]={} end
        for _,a in ipairs(boss.actions) do
            for _,lane in ipairs(a.lanes or {}) do
                local spells=entry.casters[lane.npc]
                if spells then spells[lane.spell]=true;entry.skills[lane.spell]=a end
                for id,phase in pairs(lane.phases or {}) do
                    for _,cid in ipairs(phase.sources) do
                        if entry.casters[cid] then
                            entry.casters[cid][id]=true
                            entry.skills[id]=entry.skills[id] or {spell=id,name="Spell "..id}
                        end
                    end
                end
            end
        end
        if boss.id==1084 then
            entry.casters[10184][22191]=true
            entry.skills[22191]={en="Heated Ground",zh="地面火焰"}
        end
    end
end
local function public(value) return not (issecretvalue and issecretvalue(value)) end

local function source(unit)
    if not public(unit) or type(unit)~="string" then return "other" end
    if unit=="player" or unit=="pet" or unit:match("^raid%d+$") or unit:match("^party%d+$") then return "other" end
    local plate=unit:match("^nameplate%d+$")
    local ok,guid=pcall(UnitGUID,unit)
    if ok and public(guid) and type(guid)=="string" and guid~="" then
        local cid=guid:match("^Creature%-") and DBM:GetCIDFromGUID(guid)
        if public(cid) and current.casters[cid] then
            if plate then record.plate=true end
            return "boss",cid
        end
        return "other"
    end
    if plate then return "unresolvedPlate" end
    if unit:match("^boss%d+$") then return "unresolvedBoss" end
    return "other"
end

local function onEvent(_,event,unit,castGUID,spell)
    if not record then return end
    if event=="NAME_PLATE_UNIT_ADDED" then source(unit);return end
    local key=deliveries[event]
    if not key then return end
    record[key]=record[key]+1
    local origin,cid=source(unit)
    record[origin]=record[origin]+1
    if origin=="other" then return end
    if origin~="boss" then
        if not public(spell) or type(spell)~="number" or spell<=0 then record.unresolvedID=record.unresolvedID+1 end
    elseif not public(spell) then record.secret=record.secret+1
    elseif spell==nil then record.missing=record.missing+1
    elseif type(spell)~="number" or spell<=0 then record.invalid=record.invalid+1
    else
        record.readable=record.readable+1
        if current.casters[cid][spell] then
            record.matched=record.matched+1
            if current.boss.id==3484 then
                local bucket=crystalKeys[spell]
                if bucket then record[bucket]=(record[bucket] or 0)+1 end
            else
                record.spells[spell]=(record.spells[spell] or 0)+1
            end
        end
    end
end

function ns.StartCastAudit(stats)
    local entry=catalog[stats.id]
    if not entry or stats.map~=entry.boss.raid.map then return end
    local field=stats.id==3484 and "crystal" or "castAudit"
    if stats.id==3484 then ForeverRaidAlertsDB.lastAmethrax=stats
    else
        if type(ForeverRaidAlertsDB.raidCastRecords)~="table" then ForeverRaidAlertsDB.raidCastRecords={} end
        ForeverRaidAlertsDB.raidCastRecords[stats.id]=stats
    end
    stats[field]={monitored=false}
    stats.observedAt=time and time() or nil
    if stats.route~="local" then return end
    if not frame then frame=CreateFrame("Frame");frame:SetScript("OnEvent",onEvent) end
    local ok=pcall(function()
        for event in pairs(deliveries) do
            if frame:RegisterEvent(event)==false then error(event) end
        end
        if frame:RegisterEvent("NAME_PLATE_UNIT_ADDED")==false then error("nameplate") end
    end)
    if not ok then
        stats[field].registrationFailed=true
        for event in pairs(deliveries) do frame:UnregisterEvent(event) end
        frame:UnregisterEvent("NAME_PLATE_UNIT_ADDED")
        return
    end
    record={monitored=true,start=0,channel=0,success=0,boss=0,other=0,unresolvedPlate=0,unresolvedBoss=0,
        unresolvedID=0,secret=0,missing=0,invalid=0,readable=0,matched=0,plate=false}
    current=entry
    if field=="castAudit" then record.spells={} end
    stats[field]=record
    -- A plate may already exist when ENCOUNTER_START is delivered.
    for i=1,40 do source("nameplate"..i) end
end

function ns.StopCastAudit(ended)
    if not record then return end
    record.ended=ended==true
    record,current=nil,nil
    for event in pairs(deliveries) do frame:UnregisterEvent(event) end
    frame:UnregisterEvent("NAME_PLATE_UNIT_ADDED")
end

local function number(value)
    return type(value)=="number" and value>=0 and value<2147483648 and math.floor(value) or 0
end
ns.StatCount=number

function ns.SavedCastAudit(id)
    local entry=catalog[id]
    if not entry then return end
    local db=ForeverRaidAlertsDB
    local s
    if id==3484 then s=db.lastAmethrax
    elseif type(db.raidCastRecords)=="table" then s=db.raidCastRecords[id] end
    if type(s)~="table" and type(db.lastPull)=="table" and db.lastPull.id==id then s=db.lastPull end
    if type(s)=="table" and s.id==id and s.map==entry.boss.raid.map then return s end
end

function ns.CastAuditList()
    local lines={L.auditList.."  (/fra status ID)"}
    for _,boss in ipairs(ns.ordered) do
        if ns.SavedCastAudit(boss.id) then lines[#lines+1]=boss.id.."  "..boss.name end
    end
    if #lines==1 then lines[#lines+1]=L.noPull end
    return table.concat(lines,"\n")
end

local function skillDetails(entry,d)
    if number(d.matched)==0 then return "" end
    if entry.boss.id==3484 then
        return L.crystalSkills:format(number(d.pulse),number(d.breaker),number(d.attune),number(d.expel)).."\n"
    end
    if type(d.spells)~="table" then return "" end
    local ids={}
    for id in pairs(entry.skills) do if number(d.spells[id])>0 then ids[#ids+1]=id end end
    table.sort(ids)
    local parts={}
    for i,id in ipairs(ids) do
        parts[#parts+1]=ns.SpellName(entry.skills[id]).." "..number(d.spells[id])
        parts[#parts+1]=(i==#ids or i%3==0) and "\n" or " / "
    end
    return table.concat(parts)
end

local function onyxiaDetails(id,d)
    if id~=1084 or (d.onyxiaVersion~=1 and d.onyxiaVersion~=2) then return "" end
    local lines=L.onySignals:format(number(d.deepEmote),number(d.deepCast),number(d.frontConfirmed),number(d.tailConfirmed)).."\n"..
        L.onyChatStats:format(number(d.emoteRoutes),number(d.chatEvents),number(d.chatHidden),number(d.chatSourceSkipped)).."\n"
    if d.onyxiaVersion==2 and type(d.chatKinds)=="table" then
        local k=d.chatKinds
        lines=lines..L.onyKinds:format(number(k.CHAT_MSG_MONSTER_EMOTE),number(k.CHAT_MSG_RAID_BOSS_EMOTE),
            number(k.RAID_BOSS_EMOTE),number(k.CHAT_MSG_MONSTER_YELL),number(d.cautions)).."\n"
    end
    return lines
end

function ns.CastAuditStatus(last)
    local entry=type(last)=="table" and catalog[last.id]
    if not entry and type(last)=="table" and (last.map==249 or last.map==2981) then
        return "\n"..L.auditUnidentified
    end
    local stats=entry and last or ns.SavedCastAudit(3484)
    if type(stats)~="table" then return "" end
    entry=catalog[stats.id]
    if not entry or entry.boss.raid.map~=stats.map then return "" end
    local d=stats.id==3484 and stats.crystal or stats.castAudit
    local stamp=number(stats.observedAt)
    local name=stats.id==3484 and L.crystalTitle or L.auditPull:format(entry.boss.name)
    local title="\n"..name..(stamp>0 and date and (" ("..date("%m-%d %H:%M",stamp)..")") or "").."  "
    if type(d)~="table" then return title..L.crystalOld end
    if d.monitored~=true then
        return title..L.crystalOff.."  "..(d.registrationFailed and L.auditRegistration or L[stats.route] or L.unknown)
    end
    local total=number(d.start)+number(d.channel)+number(d.success)
    local summary
    if total==0 then summary=L.crystalNone
    elseif number(d.boss)==0 then summary=L.crystalNoSource
    elseif number(d.readable)==0 then summary=L.crystalNoID
    elseif number(d.matched)==0 then summary=L.crystalNoMatch
    else summary=L.crystalMatch end
    local state=d==record and L.crystalLive or d.ended==true and L.crystalEnded or L.crystalPartial
    return title..state.." · "..summary.."\n"..
        L.crystalEvents:format(number(d.start),number(d.channel),number(d.success)).."\n"..
        L.crystalSources:format(number(d.boss),number(d.unresolvedBoss),number(d.unresolvedPlate),number(d.other),number(d.unresolvedID)).."\n"..
        L.crystalIDs:format(number(d.readable),number(d.secret),number(d.missing),number(d.invalid),number(d.matched))..
        " · "..(d.plate==true and L.crystalPlate or L.crystalNoPlate).."\n"..
        skillDetails(entry,d)..
        (stats.map==2981 and (number(d.recoveredSpell)>0 or number(d.slotEvents)>0) and
            (L.hyjalSignals:format(number(d.recoveredSpell),number(d.slotEvents)).."\n") or "")..
        onyxiaDetails(stats.id,d)..
        L.barStats:format(number(stats.requests),number(stats.created)).." · "..
        (number(stats.created)>0 and L.crystalVisibility or number(stats.requests)>0 and L.crystalNoBars or L.crystalNoRequests)..
        (number(stats.errors)>0 and (" · "..L.barError) or "")
end

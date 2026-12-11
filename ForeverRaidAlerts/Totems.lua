local _, ns = ...
local boss = ns.raids[3052].bosses[3486]
local ownership = {gaps={r837=true}}
local elements = {[267487]="fire", [267489]="wind", [267488]="water", [267484]="earth"}
local defaults = {"fire", "wind", "water", "earth"}
function ns.ResetOrder()
    ForeverRaidAlertsDB.order = {unpack(defaults)}
end

function ns.InitTotems()
    local order = ForeverRaidAlertsDB.order
    local used = {}
    if type(order) == "table" and #order == 4 then
        for _,key in ipairs(order) do
            if not tContains(defaults,key) or used[key] then ns.ResetOrder(); return end
            used[key] = true
        end
    else
        ns.ResetOrder()
    end
end

-- DBM's Lorgus Jett opens ScanForMobs on a summon and expires the search.
-- Here the rank depends on the whole wave, so collect before writing any icons.
local icons = {8, 7, 4, 6}
local waveSize = {[1298801]=2, [1302496]=4}
local offsets = {0.35, 0.80, 1.50, 2.50, 4.50}
local listener, pull

local function public(value)
    return not (issecretvalue and issecretvalue(value))
end

local function iconOn(unit)
    local icon=GetRaidTargetIndex(unit)
    if public(icon) and icon==0 then return nil end
    return icon
end

local function mayMark()
    return ForeverRaidAlertsDB.markTotems == true and ns.engagedID == boss.id and ns.Map() == 3052
        and DBM:IsEnabled() and not DBM.Options.DontSetIcons and ns.Enabled(boss)
        and IsInRaid() and UnitIsGroupLeader("player") and ns.Owner(boss, ownership) == "local"
        and ns.InEncounter()
end

local function history()
    local db=ForeverRaidAlertsDB
    if type(db.elderHistory)~="table" then db.elderHistory={} end
    return db.elderHistory
end

function ns.RecordElder(reason)
    local rows=history()
    while #rows>=12 do table.remove(rows,1) end
    rows[#rows+1]={stamp=date and date("%m-%d %H:%M") or "",initial=reason,last=reason,waves={}}
end

local function elderRecord()
    if ns.engagedID~=3486 then return end
    local rows=history()
    return rows[#rows]
end

function ns.PrintElderHistory()
    local rows=history()
    print(ns.L.historyTitle)
    if #rows==0 then print(ns.L.historyEmpty) end
    for i=#rows,1,-1 do
        local record=rows[i]
        if type(record)=="table" and type(record.waves)=="table" then
            print(("%s  %s  /  %s"):format(tostring(record.stamp or ""),ns.L[record.initial] or ns.L.unknown,ns.L[record.last] or ns.L.unknown))
            if #record.waves==0 then print(ns.L.noWave) end
            for j,wave in ipairs(record.waves) do
                if type(wave)=="table" then
                    print(ns.L.waveHistory:format(j+(tonumber(record.dropped) or 0),tonumber(wave.count) or 0).." ("..(wave.automatic and ns.L.autoWave or ns.L.manualWave).."): "..(ns.L[wave.state] or ns.L.unknown))
                end
            end
        end
    end
end

local function status(state)
    ns.markState=state
    local record=elderRecord()
    if record then record.last=state end
    local last=ForeverRaidAlertsDB.lastPull
    if ns.engagedID==3486 and last and last.id==3486 then last.mark=state end
end

function ns.MarkStatus()
    if not ForeverRaidAlertsDB.markTotems then return "marksOff" end
    if not IsInRaid() or not UnitIsGroupLeader("player") then return "needLeader" end
    if DBM.Options.DontSetIcons then return "iconsOff" end
    if not DBM:IsEnabled() then return "dbmOff" end
    if not ns.Enabled(boss) then return "bossOff" end
    if ns.engagedID==3486 then
        local owner=ns.Owner(boss,ownership)
        if owner~="local" then return owner end
    end
    return pull and ns.markState or "waveIdle"
end

ns.NoteMarkState=status

local function retire(p,reason)
    if reason and p.wave and p.wave.result.state=="waiting" then p.wave.result.state=reason end
    local wave = p.wave
    if wave and wave.timer then wave.timer:Cancel() end
    p.wave = nil
end

function ns.StopMarks()
    if listener then listener:UnregisterEvent("UNIT_SPELLCAST_SUCCEEDED") end
    if pull then
        retire(pull,"scanStopped")
        if pull.verify then pull.verify:Cancel() end
    end
    pull = nil
    ns.markState = nil
end

local function snapshot(p, wave)
    local seen, occupied, byElement = {}, {}, {}
    for _, unit in ipairs(p.tokens) do
        local exists = UnitExists(unit)
        if not public(exists) then return nil, "unreadable" end
        if exists then
            local guid = UnitGUID(unit)
            if not public(guid) or not guid then
                local icon=iconOn(unit)
                if not public(icon) or (icon and tContains(icons,icon)) then return nil,"unreadable" end
            elseif not seen[guid] then
                seen[guid] = true
                local icon = iconOn(unit)
                if not public(icon) then return nil, "unreadable" end
                local key = guid:match("^Creature%-") and elements[DBM:GetCIDFromGUID(guid)]
                local dead=false
                if key or p.owned[guid] or (icon and tContains(icons,icon)) then dead=UnitIsDeadOrGhost(unit) end
                if not public(dead) then return nil, "unreadable" end
                if not dead then
                    if p.owned[guid] and p.owned[guid] ~= icon then return nil, "manual" end
                    if icon then occupied[icon] = guid end
                    if key and (wave.count == 4 or not p.used[guid]) then
                        if byElement[key] then return nil, "overlap" end
                        byElement[key] = {unit=unit, guid=guid, icon=icon}
                    end
                end
            end
        end
    end
    local picks, members = {}, {}
    for _, key in ipairs(p.order) do
        local target = byElement[key]
        if target then
            picks[#picks+1] = target
            members[target.guid] = true
        end
    end
    if #picks ~= wave.count then return nil, "waiting" end
    for rank, target in ipairs(picks) do
        local holder = occupied[icons[rank]]
        if target.icon and target.icon~=icons[rank] and not p.owned[target.guid] then return nil, "manual" end
        if holder and holder~=target.guid and not p.owned[holder] then return nil, "manual" end
        if holder and not members[holder] then return nil, "overlap" end
    end
    return picks
end

local function commit(p, wave, picks)
    -- Claim first. No subsequent death, visibility change or delayed icon ack
    -- may restart a partially written batch and promote its survivors.
    retire(p)
    if wave.count == 4 then p.quartet = true end
    for _, target in ipairs(picks) do p.used[target.guid] = true end
    local moved = {}
    for rank, target in ipairs(picks) do
        local guid, current, dead = UnitGUID(target.unit), iconOn(target.unit), UnitIsDeadOrGhost(target.unit)
        if not public(guid) or not public(current) or not public(dead) or guid ~= target.guid or dead or not mayMark() then
            wave.result.state="unreadable";status("unreadable")
            return
        end
        local icon = icons[rank]
        if current ~= target.icon and not (current == nil and target.icon and moved[target.icon]) then
            p.paused = true; wave.result.state="manual";status("manual"); return
        end
        if current ~= icon then
            SetRaidTarget(target.unit, icon)
            moved[icon] = true
            p.owned[guid] = icon
        end
        -- A reserved icon may move from an old dead/offscreen unit to the new wave.
        for old, assigned in pairs(p.owned) do
            if old~=guid and assigned == icon then p.owned[old] = nil end
        end
    end
    wave.result.state="marked"
    status("marked")
    p.verify=C_Timer.NewTimer(.4,function()
        if pull~=p or p.wave then return end
        p.verify=nil
        local ok,confirmed=pcall(function()
            for rank,target in ipairs(picks) do
                local guid,icon=UnitGUID(target.unit),iconOn(target.unit)
                if not public(guid) or not public(icon) or guid~=target.guid or icon~=icons[rank] then return false end
            end
            return true
        end)
        wave.result.state=ok and confirmed and "markConfirmed" or "markUnconfirmed"
        status(wave.result.state)
    end)
end

local function attempt(p, wave, index)
    wave.timer = C_Timer.NewTimer(math.max(0,wave.start+offsets[index]-GetTime()), function()
        if pull ~= p or p.wave ~= wave then return end
        if GetTime() > wave.start+5 then wave.result.state="windowExpired";status("windowExpired");retire(p); return end
        local ok = pcall(function()
            if not mayMark() then wave.result.state=ns.MarkStatus();status(wave.result.state);ns.StopMarks(); return end
            local picks, reason = snapshot(p, wave)
            if picks then commit(p, wave, picks); return end
            wave.result.state=reason
            status(reason)
            if reason == "manual" then p.paused = true end
            repeat index=index+1 until not offsets[index] or wave.start+offsets[index]>GetTime()
            if not p.paused and offsets[index] then attempt(p, wave, index)
            else
                if reason=="waiting" then wave.result.state="waveIncomplete"; status("waveIncomplete") end
                retire(p)
            end
        end)
        if not ok then
            -- commit retires its wave before writing. A failed write may be
            -- partial; a failed read before commit must not lock later waves.
            if p.wave~=wave then p.paused=true end
            wave.result.state="unreadable";retire(p);status("unreadable")
        end
    end)
end

function ns.BeginTotemWave(count, castGUID, automatic)
    local p = pull
    if not p or (count~=2 and count~=4) then return end
    if not mayMark() then status(ns.MarkStatus()); return end
    if p.paused then return end
    if count == 4 and p.quartet then return end
    if p.wave and p.wave.count == 4 and count == 2 then return end
    local now = GetTime()
    if p.lastCount == count and now - p.lastTime < 3 then return end
    if public(castGUID) and type(castGUID)=="string" and castGUID~="" then
        if p.casts[castGUID] then return end
        p.casts[castGUID] = true
    end
    p.lastTime, p.lastCount = now, count
    if p.verify then p.verify:Cancel();p.verify=nil end
    retire(p,"scanStopped")
    p.order={unpack(ForeverRaidAlertsDB.order)}
    local record=elderRecord()
    local result={count=count,state="waiting",automatic=automatic==true}
    if record then
        if #record.waves>=32 then table.remove(record.waves,1);record.dropped=(record.dropped or 0)+1 end
        table.insert(record.waves,result)
    end
    p.wave = {count=count,start=now,result=result}
    status("waiting")
    attempt(p, p.wave, 1)
end

local function onCast(_, _, unit, castGUID, spell)
    if not public(spell) or not waveSize[spell] or not public(unit) or not unit then return end
    local ok, guid = pcall(UnitGUID,unit)
    if not ok then return end
    local known=public(guid)
    if (known and type(guid)=="string" and guid:match("^Creature%-") and DBM:GetCIDFromGUID(guid)==259904)
        or (unit=="boss1" and (not known or guid==nil) and ns.InEncounter()) then
        ns.BeginTotemWave(waveSize[spell], castGUID,true)
    end
end

function ns.StartMarks()
    if pull then return end
    if ns.engagedID==3486 then status(ns.MarkStatus()) end
    if not ForeverRaidAlertsDB.markTotems or ns.engagedID ~= boss.id or ns.Map() ~= 3052
        or not IsInRaid() or not UnitIsGroupLeader("player") then return end
    local tokens = {"target", "focus", "mouseover", "player", "pet"}
    for i=1,5 do tokens[#tokens+1] = "boss"..i end
    for i=1,40 do tokens[#tokens+1] = "nameplate"..i end
    for i=1,GetNumGroupMembers() do
        tokens[#tokens+1] = "raid"..i
        tokens[#tokens+1] = "raidpet"..i
        tokens[#tokens+1] = "raid"..i.."target"
    end
    pull = {tokens=tokens, order={unpack(ForeverRaidAlertsDB.order)}, casts={}, used={}, owned={}}
    if not listener then
        listener = CreateFrame("Frame")
        listener:SetScript("OnEvent", onCast)
    end
    listener:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
    ns.markState=nil
    status(ns.MarkStatus())
end

function ns.SetTotemMarking(enabled)
    ForeverRaidAlertsDB.markTotems=enabled
    if enabled then ns.StartMarks() else ns.StopMarks(); status("marksOff") end
end

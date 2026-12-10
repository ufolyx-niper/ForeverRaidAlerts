local _, ns = ...
local boss = ns.raids[3052].bosses[3486]
local ownership = {gaps={r837=true}}
local elements = {[267487]="fire", [267489]="wind", [267488]="water", [267484]="earth"}
local defaults = {"fire", "wind", "water", "earth"}
local tokens = {"target", "focus", "mouseover", "player", "pet"}
for i=1,40 do
    tokens[#tokens+1]="nameplate"..i
    tokens[#tokens+1]="raid"..i
    tokens[#tokens+1]="raidpet"..i
    tokens[#tokens+1]="raid"..i.."target"
end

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

local ticker, owned, paused, pullOrder
local function safe(value)
    return not (issecretvalue and issecretvalue(value))
end

local function mayMark()
    return ForeverRaidAlertsDB.markTotems == true and ns.engagedID == 3486 and ns.Map() == 3052
        and DBM:IsEnabled() and not DBM.Options.DontSetIcons and ns.Enabled(boss)
        and ns.Owner(boss, ownership) == "local" and IsInRaid() and UnitIsGroupLeader("player")
        and C_InstanceEncounter and C_InstanceEncounter.IsEncounterInProgress()
end

local function scan()
    if paused or not mayMark() then return end
    ns.markState="unreadable"
    local seen, occupied, candidates = {}, {}, {}
    for _,unit in ipairs(tokens) do
        local exists = UnitExists(unit)
        if not safe(exists) then return end
        if exists then
            local guid, icon = UnitGUID(unit), GetRaidTargetIndex(unit)
            if not safe(guid) or not safe(icon) then return end
            if not guid then return end
            if not seen[guid] then
                seen[guid] = true
                if icon then occupied[icon]=guid end
                local key = guid:match("^Creature%-") and elements[DBM:GetCIDFromGUID(guid)]
                if key then
                    local dead = UnitIsDeadOrGhost(unit)
                    if not safe(dead) then return end
                    if not dead then
                        if owned[guid] and icon ~= owned[guid] then paused=true; ns.markState="manual"; return end
                        if candidates[key] then ns.markState="overlap"; return end
                        candidates[key] = {guid=guid, unit=unit, icon=icon}
                    end
                end
            end
        end
    end
    local picks = {}
    for _,key in ipairs(pullOrder) do
        if candidates[key] then picks[#picks+1]=candidates[key] end
    end
    if #picks < 2 then ns.markState="waiting"; return end
    for rank=1,2 do
        local dest, icon = picks[rank], 9-rank
        local holder = occupied[icon]
        if holder and not owned[holder] or dest.icon and not owned[dest.guid] then
            paused=true; ns.markState="manual"; return
        end
    end
    for rank=1,2 do
        local dest, icon = picks[rank], 9-rank
        local guid, current = UnitGUID(dest.unit), GetRaidTargetIndex(dest.unit)
        if not safe(guid) or not safe(current) or guid ~= dest.guid then return end
        if current and current ~= owned[guid] then return end
        if current ~= icon then
            if not mayMark() then return end
            SetRaidTarget(dest.unit,icon)
            local applied = GetRaidTargetIndex(dest.unit)
            if not safe(applied) or applied ~= icon then paused=true; return end
            for old,oldIcon in pairs(owned) do
                if oldIcon == icon then owned[old]=nil end
            end
            owned[guid]=icon
        end
    end
    ns.markState="marked"
end

function ns.StopMarks()
    if ticker then ticker:Cancel(); ticker=nil end
    owned,paused={},false
    ns.markState=nil
end

function ns.StartMarks()
    ns.StopMarks()
    if not ForeverRaidAlertsDB.markTotems or ns.engagedID ~= 3486 or ns.Map() ~= 3052
        or not IsInRaid() or not UnitIsGroupLeader("player") then return end
    pullOrder={unpack(ForeverRaidAlertsDB.order)}
    ns.markState="waiting"
    ticker=C_Timer.NewTicker(0.6,function()
        if ns.engagedID ~= 3486 or ns.Map() ~= 3052 or not UnitIsGroupLeader("player") then
            ns.StopMarks()
        elseif not paused then
            -- Some restricted clients reject a unit call outright.
            local ok=pcall(scan)
            if not ok then paused=true end
        end
    end)
end

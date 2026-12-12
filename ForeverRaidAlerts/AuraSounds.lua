local _, ns = ...

ns.auraList = {}
local state = {}     -- key -> { handle=, status=, channel= }

local function key(a) return a.map .. ":" .. a.spell .. ":" .. a.trig end
ns.AuraKey = key

function ns.Aura(map, spell, trig, sound, src, trial)
    table.insert(ns.auraList, { map = map, spell = spell, trig = trig, sound = sound, src = src, trial = trial })
    ns.zones[map] = true
end

local function locked()
    if InCombatLockdown() then return true end
    if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then return true end
    return false
end

-- Returns false when the old registration could not be removed; the handle is kept so no second one is added.
local function remove(s)
    if not s.handle then return true end
    local fn = C_UnitAuras and (C_UnitAuras.RemoveAuraSound or C_UnitAuras.RemovePrivateAuraAppliedSound)
    if not fn or not pcall(fn, s.handle) then return false end
    s.handle = nil
    return true
end

local function wanted(a)
    if not ns.db.enabled then return false end
    if ns.db.aura[key(a)] == false then return false end
    if a.trial and not ns.TrialOn("dgaura") then return false end
    local map = ns.CurrentMap()
    return map ~= nil and map == a.map
end

function ns.AuraRefresh(why)
    if not ns.db then return end
    local add = C_UnitAuras and C_UnitAuras.AddAuraSound
    for _, a in ipairs(ns.auraList) do
        local k = key(a)
        local s = state[k]
        if not s then s = {}; state[k] = s end
        local want = wanted(a)
        local stuck = false
        if s.handle and (not want or s.channel ~= ns.db.channel) then stuck = not remove(s) end
        if stuck then
            s.status = "stuck"
        elseif not want then
            s.status = (ns.db.aura[k] == false or not ns.db.enabled or (a.trial and not ns.TrialOn("dgaura"))) and "off" or "idle"
        elseif s.handle then
            s.status = "registered"
        elseif not add then
            s.status = "noapi"
        elseif not ns.sounds[a.sound] then
            s.status = "nosound"
        elseif locked() then
            s.status = "waiting"
        else
            local ok, handle = pcall(add, a.trig, {
                spellID = a.spell, unitToken = "player", soundFileID = ns.sounds[a.sound],
                outputChannel = ns.db.channel, throttleSeconds = 3,
            })
            if ok and handle then
                s.handle, s.channel, s.status = handle, ns.db.channel, "registered"
            else
                s.status = "failed"
            end
        end
    end
    if ns.OptionsRefresh then ns.OptionsRefresh() end
end

function ns.AuraStatus(a)
    local s = state[key(a)]
    return s and s.status or "idle"
end

-- Snapshot for the session header: only entries of the current map.
function ns.AuraStates()
    local out = {}
    local map = ns.CurrentMap()
    for _, a in ipairs(ns.auraList) do
        if a.map == map then out[a.spell .. "/" .. a.trig] = ns.AuraStatus(a) end
    end
    return out
end

ns.On("PLAYER_REGEN_ENABLED", function() ns.AuraRefresh("regen") end)
ns.On("ZONE_CHANGED_NEW_AREA", function() ns.AuraRefresh("zone") end)

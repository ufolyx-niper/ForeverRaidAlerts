local ADDON, ns = ...
ns.version = "1.6.4"
ns.bosses = {}
ns.zones = {}

local issecret = issecretvalue or function() return false end

-- Returns v only when it is a normal readable value. Secret values are never compared here.
function ns.pub(v)
    if issecret(v) then return nil end
    return v
end
function ns.readable(v)
    if issecret(v) then return false end
    return v ~= nil
end

local frame = CreateFrame("Frame")
local handlers = {}
function ns.On(event, fn)
    if not handlers[event] then
        handlers[event] = {}
        frame:RegisterEvent(event)
    end
    table.insert(handlers[event], fn)
end
function ns.EventRegistered(event)
    local ok, v = pcall(frame.IsEventRegistered, frame, event)
    if not ok then return "err" end
    return ns.pub(v)
end
frame:SetScript("OnEvent", function(_, event, ...)
    local list = handlers[event]
    if not list then return end
    for i = 1, #list do list[i](event, ...) end
end)

ns.defaults = {
    enabled = true,
    emphasize = 5,
    channel = "Master",
    lead = 0,
    anchors = {
        bars = { x = 420, y = 120, scale = 1.0 },
        emph = { x = 0, y = 180, scale = 1.2 },
        text = { x = 0, y = 260, scale = 1.0 },
        brief = { x = -470, y = 60, scale = 1.0 },
        cast = { x = 0, y = 138, scale = 1.0 },     -- where the cast bar sat in 1.2.0: 122 below the centre of the text block
        aura = { x = -470, y = 240, scale = 1.0 },      -- debuff icons on you (-300, -60 up to 1.4.0)
        cotank = { x = -470, y = 150, scale = 1.0 },   -- debuff icons on the other tank (-130 up to 1.3.3, -300 -160 up to 1.4.0)
    },
    schema = 5,              -- layout of this table; saves from 1.2.0 and earlier have no such key; 3 = 1.3.4 sizes, 4 = 1.3.6, 5 = 1.5.0
    emphSeparate = false,    -- true: emphasized bars keep their own anchor (the 1.2.0 layout)
    snap = true,             -- a block dropped within 12 of the vertical centre line of the screen goes onto it
    font = "standard",       -- "standard", "name" or "damage"
    texture = "flat",        -- "classic", "flat" or "smooth" (classic up to 1.4.0)
    barStyle = "solid",      -- timer bar drawing: "solid" or "line" (anything else counts as "solid")
    ui = { page = "home" },  -- settings window: last page, last encounter
    barWidth = 280,           -- 220 up to 1.3.3
    voice = "auto",          -- "auto", "none" or the id of an installed voice pack
    castSound = "builtin",   -- sound at a target cast start: "builtin" or "off" (anything else counts as "builtin")
    castText = true,
    role = "auto",           -- "auto" (group role), "TANK", "HEALER" or "DAMAGER"
    briefWipe = true,        -- show the briefing card after a clear wipe
    dbmNotice = true,        -- one chat notice per login when the DBM-Raids-Forever module is loaded
    auraBar = { self = true, cotank = true, bossOnly = true },     -- debuff icon bars: your own, the other tank's, boss or role debuffs only
    mech = {},
    trial = { raidcast = true, pattern = true, recast = true, reraid = true, resync = true },     -- 1.6.2: the recognition switches (recast, reraid, resync) are on by default; a save without the keys is filled with true, a saved false (turned off by the player) stays. pattern: the Soul Tether shape recogniser; the three dungeon items (dgid, dgcast, dgaura) are off unless the player turns them on
    targetProbe = true,      -- 1.5.0: record whether the debuffs of an attackable target are readable (recording only)
    xcap = true,             -- 1.5.1: research capture in raid encounters (Capture.lua); a save without the key counts as on
    auraVoice = true,        -- debuff sounds use the voice pack clip when the pack has it
    timerVoice = true,       -- the two timer sounds that have a clip use it
    aura = {},
    sessions = {},
}

local function copy(v)
    if type(v) ~= "table" then return v end
    local t = {}
    for k, x in pairs(v) do t[k] = copy(x) end
    return t
end
ns.copy = copy

local function fill(dst, src)
    for k, v in pairs(src) do
        if type(v) == "table" then
            if type(dst[k]) ~= "table" then dst[k] = {} end
            fill(dst[k], v)
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
end

-- One-time upgrade of a save written by 1.2.0 or earlier. Runs before the defaults are filled in.
-- No old key is renamed, removed or overwritten.
local OLD_EMPH = { x = 0, y = 180, scale = 1.2 }
local function upgrade(db)
    if db.schema ~= nil then return end
    local anchors = type(db.anchors) == "table" and db.anchors or nil
    local text = anchors and type(anchors.text) == "table" and anchors.text or nil
    if text and type(anchors.cast) ~= "table" then
        -- the cast bar hung 122 units (in the text block's own scale) below the centre of the text block
        local scale = type(text.scale) == "number" and text.scale or 1.0
        local x = type(text.x) == "number" and text.x or 0
        local y = type(text.y) == "number" and text.y or 260
        anchors.cast = { x = x, y = y - 122 * scale, scale = scale }
    end
    local emph = anchors and type(anchors.emph) == "table" and anchors.emph or nil
    local moved = false
    if emph then
        for k, v in pairs(OLD_EMPH) do
            if emph[k] ~= nil and emph[k] ~= v then moved = true end
        end
    end
    db.emphSeparate = moved      -- a player who placed the emphasized group keeps it
    db.schema = 2
end

-- 1.3.4: bars are larger, so the default width and the default place of the other tank's icons change. Only values still
-- at the old defaults move; anything the player changed is left alone. Runs once, before the defaults are filled in.
local function upgrade3(db)
    if db.schema ~= 2 then return end
    if db.barWidth == 220 then db.barWidth = 280 end
    local a = type(db.anchors) == "table" and db.anchors or nil
    local aura, co = a and a.aura, a and a.cotank
    if type(aura) == "table" and type(co) == "table"
        and aura.x == -300 and aura.y == -60 and aura.scale == 1.0
        and co.x == -300 and co.y == -130 and co.scale == 1.0 then
        co.y = -160
    end
    db.schema = 3
end

-- 1.3.6: the dungeon target cast sound has no "kick" value any more, the three dungeon trial items are off again (they were
-- switched on during the 1.0.1 tests), and a player who had turned the automatic briefing card off keeps it off after a wipe.
-- Runs once, before the defaults are filled in. No key is removed or renamed; briefSeconds stays in the save and is not read.
local function upgrade4(db)
    if db.schema ~= 3 then return end
    if db.castSound == "kick" then db.castSound = "builtin" end
    if type(db.trial) ~= "table" then db.trial = {} end
    db.trial.dgid, db.trial.dgcast, db.trial.dgaura = false, false, false
    if db.briefSeconds == 0 then db.briefWipe = false end
    db.schema = 4
end

-- 1.5.0: the default bar texture is "flat". A save that still has "classic" gets "flat" once (a player's own choice of classic
-- cannot be told apart and is set again in the appearance page). Only the texture and the schema change. Runs once, before the
-- defaults are filled in.
local function upgrade5(db)
    if db.schema ~= 4 then return end
    if db.texture == "classic" then db.texture = "flat" end
    db.schema = 5
end

function ns.InitDB()
    if type(FRA2DB) ~= "table" then FRA2DB = {} end
    upgrade(FRA2DB)
    upgrade3(FRA2DB)
    upgrade4(FRA2DB)
    upgrade5(FRA2DB)
    fill(FRA2DB, ns.defaults)
    ns.db = FRA2DB
end

function ns.ResetAnchor(name)
    ns.db.anchors[name] = copy(ns.defaults.anchors[name])
    if ns.ApplyLayout then ns.ApplyLayout() end
end

function ns.ResetAll()
    local wasOn = ns.db.enabled
    ns.RecCfg("reset")        -- before anything is cleared: every explicit setting is unset after this row
    local sessions = ns.db.sessions
    for k in pairs(ns.db) do ns.db[k] = nil end
    fill(ns.db, ns.defaults)
    ns.db.sessions = sessions
    if ns.Recording() then ns.RecCfg("voice", ns.db.voice, ns.VoiceCurrent() or 0) end
    -- the defaults switch alerts on: bars that came due while they were off are shown again (after the cfg rows above)
    if not wasOn and ns.db.enabled and ns.enc and ns.enc.boss and ns.TimelineResume then ns.TimelineResume() end
    if ns.CastEnd then ns.CastEnd("reset") end     -- the trial switch is off again
    -- 1.6.2: the defaults switch recast and reraid on; only a switch that is off after the restore voids what it had taken over
    if ns.RecogTrialOff then
        if not ns.TrialOn("recast") then ns.RecogTrialOff("recast") end
        if not ns.TrialOn("reraid") then ns.RecogTrialOff("reraid") end
    end
    if ns.ApplyLayout then ns.ApplyLayout() end
    ns.ApplyStyle()
    if ns.AuraRefresh then ns.AuraRefresh("reset") end
    if ns.AuraBarRefresh then ns.AuraBarRefresh("reset") end
    if ns.BriefRefresh then ns.BriefRefresh() end
    if ns.OptionsRefresh then ns.OptionsRefresh() end
end

-- Per-mechanism channel switch: channel is "bar", "text" or "sound".
function ns.MechOn(boss, mech, channel)
    local key = boss.id .. ":" .. mech.key .. ":" .. channel
    local v = ns.db.mech[key]
    if v == nil then return mech[channel] and true or false end
    return v
end
-- 1.6.0: the "recognised" voice switch of a mechanism that has a liveVoice. On unless the player turned it off (key <encounter>:<mechanism>:live).
function ns.LiveVoiceOn(boss, mech)
    return ns.db.mech[boss.id .. ":" .. mech.key .. ":live"] ~= false
end
function ns.SetMech(boss, mech, channel, on)
    local key = boss.id .. ":" .. mech.key .. ":" .. channel
    ns.RecCfg("mech", key, on and true or false)      -- the recording gets the input first, before anything it causes
    ns.db.mech[key] = on and true or false
end
function ns.TrialOn(key)
    return ns.db.trial[key] == true
end

function ns.Boss(def)
    ns.bosses[def.id] = def
    ns.zones[def.map] = true
    def.byKey = {}
    for _, m in ipairs(def.mechs or {}) do
        def.byKey[m.key] = m
        for _, f in ipairs(m.follow or {}) do def.byKey[f.key] = f end
    end
    def.bySpell = {}
    for _, m in ipairs(def.spells or {}) do def.bySpell[m.spell] = m; def.byKey[m.key] = m end
end

function ns.RoleOK(mech)
    if not mech.role then return true end
    local role = ns.Role()
    ns.RecRole(role)          -- 1.3.7: the recorder notes a change of the effective role; it reads nothing and changes nothing
    if role == "NONE" then return true end
    return mech.role[role] == true
end

-- Encounter session. Every timer carries the token of the session that created it.
ns.token = 0
ns.enc = nil

function ns.Now()
    return ns.enc and (GetTime() - ns.enc.t0) or 0
end

function ns.After(sec, fn)
    local token = ns.token
    C_Timer.After(sec > 0 and sec or 0, function()
        if ns.enc and ns.token == token then fn() end
    end)
end

-- Client return values are checked before any comparison, table lookup or storage.
function ns.CurrentMap()
    local _, _, _, _, _, _, _, map = GetInstanceInfo()
    map = ns.pub(map)
    if type(map) ~= "number" then return nil end
    return map
end
function ns.Role()
    local set = ns.db and ns.db.role
    if set == "TANK" or set == "HEALER" or set == "DAMAGER" then return set end
    local role
    if UnitGroupRolesAssigned then
        local ok, r = pcall(UnitGroupRolesAssigned, "player")     -- a throw means unknown
        if ok then role = ns.pub(r) end
    end
    if role == "TANK" or role == "HEALER" or role == "DAMAGER" then return role end
    return "NONE"
end

local function stop(reason, success)
    if not ns.enc then return end
    local boss = ns.enc.boss        -- taken before ns.enc is cleared
    if ns.CastEnd then ns.CastEnd("encounter") end      -- before the recorder closes, so the end row is kept
    if ns.RecogEnd then pcall(ns.RecogEnd) end       -- 1.6.0: its timing row goes into the recording before it closes
    ns.RecorderEnd(reason, success)
    ns.token = ns.token + 1
    ns.enc = nil
    if ns.SignalsEnd then ns.SignalsEnd() end       -- the shape recognition state is emptied at the end as well
    ns.BarsClear("end")
    ns.TextClear()
    ns.BriefOnEnd(boss, reason, success)
end
ns.StopEncounter = stop

ns.On("ENCOUNTER_START", function(_, id, name, difficulty, size)
    if ns.enc then stop("restart") end
    if ns.unlocked then ns.SetUnlocked(false) end     -- positions lock at a pull, before any timer starts
    ns.token = ns.token + 1
    id = ns.pub(id)
    ns.enc = { id = id, t0 = GetTime(), wall = time(), difficulty = ns.pub(difficulty), size = ns.pub(size), map = ns.CurrentMap() }
    local boss = type(id) == "number" and ns.bosses[id] or nil
    if boss and boss.map ~= ns.enc.map then boss = nil end   -- route only inside the registered instance
    ns.enc.boss = boss
    ns.RecorderStart()
    ns.SignalsReset()
    pcall(ns.DiagStart)      -- record-only; a failing probe must never stop the timeline below
    if ns.enc.boss then ns.TimelineStart(ns.enc.boss) end      -- 1.3.8: the plan is kept with the master switch off, outputs check it when due
    ns.BriefOnStart(ns.enc.boss)
    if ns.TargetProbeStart then pcall(ns.TargetProbeStart) end      -- 1.5.0: record-only, see Probe.lua
end)

ns.On("ENCOUNTER_END", function(_, id, name, difficulty, size, success)
    id = ns.pub(id)
    local e = ns.enc
    if e and e.id ~= nil and id ~= nil and id ~= e.id then
        -- a late end event of another encounter must not close this one
        ns.Rec("rule", "stale_end", id)
        return
    end
    -- unreadable id on either side: end conservatively, outputs are cleared
    stop((e and e.id ~= nil and id ~= nil) and "encounter_end" or "encounter_end_unverified", ns.pub(success))
    ns.AuraRefresh("encounter_end")
    if ns.AuraBarRefresh then ns.AuraBarRefresh("encounter_end") end
end)

ns.On("PLAYER_ENTERING_WORLD", function()
    if ns.enc then stop("left") end
    ns.AuraRefresh("world")
    if ns.AuraBarRefresh then ns.AuraBarRefresh("world") end
end)

-- One chat notice per login when the DBM-Raids-Forever module is loaded. Only the load state is queried.
local noticeDone = false
ns.On("PLAYER_LOGIN", function()
    if noticeDone then return end
    noticeDone = true
    if not ns.db or ns.db.dbmNotice ~= true or not ns.db.enabled then return end   -- silent in collect-only mode
    if not (C_AddOns and C_AddOns.IsAddOnLoaded) then return end
    local okLoaded, loaded = pcall(C_AddOns.IsAddOnLoaded, "DBM-Raids-Forever")
    if okLoaded and ns.pub(loaded) == true then
        print(ns.L.title .. "：" .. ns.L.dbmNoticeMsg)
    end
end)

ns.On("ADDON_LOADED", function(_, name)
    if name ~= ADDON then return end
    ns.InitDB()
    ns.ApplyLayout()
    ns.ApplyStyle()
    ns.OptionsInit()
    if ns.AuraBarRefresh then ns.AuraBarRefresh("init") end
    if (UnitAffectingCombat and UnitAffectingCombat("player")) and IsEncounterInProgress and IsEncounterInProgress() then
        ns.RecorderNote("interrupted")
    end
end)

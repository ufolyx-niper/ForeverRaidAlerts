local ADDON, ns = ...
ns.version = "1.63.7"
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

-- The saved switch is unavailable until ADDON_LOADED. Keep just one start reading.
function ns.PerfClock()
    local ok, t = pcall(GetTimePreciseSec)
    if ok and not issecret(t) and type(t) == "number" and t >= 0 and t < math.huge then return t end
end
local loadStart = ns.PerfClock()

-- Only internal labels go to diagnostics, never exception text or event payloads.
local startup, pending, closing = {}, {}, nil
local function note(tag)
    local notes = ns.db.notes or {}
    local replace
    for i, line in ipairs(notes) do
        if type(line) == "string" and line:find(" fault ", 1, true) then
            if line:sub(-#tag) == tag then return end
            replace = replace or i
        end
    end
    if #notes < 20 then ns.RecorderNote(tag)
    elseif replace then notes[replace] = time() .. " " .. tag end
end

function ns.Fault(stage, key)
    local e = ns.enc or closing
    if ns.Monitor then
        if e and e.closing then ns.Monitor("teardownError","cleanup")
        elseif stage=="new-timer" then ns.Monitor("timerError","create")
        elseif stage=="timer" then ns.Monitor("timerError","callback")
        elseif stage=="record" then ns.Monitor("coreError","record")
        else ns.Monitor("coreError","handler") end
    end
    local seen = e or startup
    local tag = "fault " .. (e and e.id or "-") .. " " .. stage .. " " .. (key or "-")
    if not seen.faults then seen.faults = {} end
    if seen.faults[tag] or #seen.faults >= 12 then return end
    seen.faults[tag] = true
    table.insert(seen.faults, tag)
    if not ns.db then pending[#pending+1] = tag
    elseif e and ns.Recording() and stage ~= "record" then
        pcall(ns.Rec, "rule", "fault", stage, key)
    else pcall(note, tag) end
end

function ns.Try(stage, key, fn, ...)
    local ok, result = pcall(fn, ...)
    if not ok then pcall(ns.Fault, stage, key); return false end
    return true, result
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
    for i = 1, #list do ns.Try(event, i, list[i], event, ...) end
end)

ns.defaults = {
    bossFrames = { on=true, party=true, raid=true, world=false, target=true, focus=true, bossRows=true,
        tankRows=false, roster=true, stages=true, stageLead=3, click=true, rightFocus=true, mine=true, flip=false, reverse=false, width=260, height=44,
        icon=22, gap=6, font=15, x=335, y=170 },
    enabled = true,
    raidList=true, raidCandidates=true, raidGap=3, raidWellSelf=true, raidWellMin=0,
    joint=false, entryFlash=false, castSolid=false, personalSize=43, personalGap=3, personalRed=3,
    personalFilterVersion=1, personalMode="standard", personalExtra=true, personalBridge=true,
    emphasize = 5,
    channel = "Master",
    lead = 0,
    anchors = {
        ring = { x=-540, y=450, scale=1 },
        wave = { x=480, y=502, scale=1 },
        raidlist = { x=-471, y=-47, scale=1 },
        bars = { x = 420, y = 120, scale = 1.0 },
        emph = { x = 530, y = 300, scale = 1.0 },
        text = { x = 0, y = 260, scale = 1.0 },
        cast = { x = 0, y = 138, scale = 1.0 },     -- where the cast bar sat in 1.2.0: 122 below the centre of the text block
        advice = { x = -164, y = 60, scale = 0.9 },
        aura = { x = -470, y = 240, scale = 1.0 },      -- debuff icons on you (-300, -60 up to 1.4.0)
        cotank = { x = -470, y = 150, scale = 1.0 },   -- debuff icons on the other tank (-130 up to 1.3.3, -300 -160 up to 1.4.0)
    },
    schema = 5,              -- layout of this table; saves from 1.2.0 and earlier have no such key; 3 = 1.3.4 sizes, 4 = 1.3.6, 5 = 1.5.0
    barHeight = 24, emphWidth = 340, emphHeight = 44, emphStyle = "solid", emphTexture = "flat",
    ringOn = true, waveOn = true, waveTones = false, ringEnd = false, ringCount = false,
    actionText = true,
    emphSeparate = true,    -- true: emphasized bars keep their own anchor (the 1.2.0 layout)
    snap = true,             -- a block dropped within 12 of the vertical centre line of the screen goes onto it
    font = "standard",       -- "standard", "name" or "damage"
    texture = "flat",        -- "classic", "flat" or "smooth" (classic up to 1.4.0)
    barStyle = "solid",      -- timer bar drawing: "solid" or "line" (anything else counts as "solid")
    ui = { page = "home" },  -- settings window: last page, last encounter
    barWidth = 280,           -- 220 up to 1.3.3
    voice = "none",          -- Alerts.lua sets the locale default before InitDB
    castSound = "builtin",   -- sound at a target cast start: "builtin" or "off" (anything else counts as "builtin")
    castText = true,
    role = "auto",           -- "auto" (group role), "TANK", "HEALER" or "DAMAGER"
    dbmNotice = true,        -- one chat notice per login when the DBM-Raids-Forever module is loaded
    auraBar = { enemy = true, self = true, cotank = true, bossOnly = true },     -- debuff icon bars: your own, the other tank's, boss or role debuffs only
    mech = {},
    trial = { targetAid = true, raidcast = true, pattern = true, recast = true, reraid = true, resync = true },     -- 1.6.2: the recognition switches (recast, reraid, resync) are on by default; a save without the keys is filled with true, a saved false (turned off by the player) stays. pattern: the Soul Tether shape recogniser; the three dungeon items (dgid, dgcast, dgaura) are off unless the player turns them on
    groupTimers=true, groupSpeak=true, pullSeconds=10, breakMinutes=5,
    perfEnabled = true,
    targetProbe = true,      -- 1.5.0: record whether the debuffs of an attackable target are readable (recording only)
    xcap = true,             -- 1.5.1: research capture in raid encounters (Capture.lua); a save without the key counts as on
    auraVoice = true,        -- use bundled voice for personal and tank alerts
    timerVoice = true,       -- the two timer sounds that have a clip use it
    aura = {}, markRemovalMigrated = true,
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

-- 1.3.6: retire the kick option and turn the three dungeon trials back off.
local function upgrade4(db)
    if db.schema ~= 3 then return end
    if db.castSound == "kick" then db.castSound = "builtin" end
    if type(db.trial) ~= "table" then db.trial = {} end
    db.trial.dgid, db.trial.dgcast, db.trial.dgaura = false, false, false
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

-- Joint coordinates are unrounded design offsets from UIParent centre (positive up).
local grid={
    -- Composite centres, including the caption on the left of the dial and the wave counter.
    ring={-58,135,1,true}, wave={-23,238,1,true},
    raidlist={-471,-47,1},
    bars={323,223,1}, emph={-219,136,1}, cast={-9,178,1}, aura={141,182,1},
    cotank={-428,80,236/302}, advice={-206,64,240/322}, text={0,316,.8},
}
local appearance={"entryFlash","anchors","emphSeparate","barWidth","barHeight","emphWidth","emphHeight","barStyle","emphStyle","castSolid","personalSize","personalGap"}
local frameFields={"width","height","icon","gap","font","x","y"}
function ns.DesignScale()
    if not ns.db or not ns.db.joint then return 1 end
    return ns.designK or 1
end
function ns.DefaultAnchor(name)
    local g=ns.db.joint and grid[name]
    if g then return {x=g[1],y=g[2],scale=g[3],compact=g[4]} end
    return copy(ns.defaults.anchors[name])
end
function ns.FrameDefaults(p)
    if ns.db.joint then
        p.x,p.y,p.width,p.height,p.gap,p.font,p.icon=579,211,200,34,6,12,17
    end
end
function ns.JointPreset(on)
    local d=ns.db
    if on then
        if not d.joint then
            local old={frames={}}
            for _,key in ipairs(appearance) do old[key]=copy(d[key]) end
            for _,key in ipairs(frameFields) do old.frames[key]=d.bossFrames[key] end
            d.independent=old
        end
        d.joint=true;d.entryFlash=true
        for name in pairs(grid) do d.anchors[name]=ns.DefaultAnchor(name) end
        d.barWidth,d.barHeight,d.emphWidth,d.emphHeight=216,18,154,28
        d.barStyle,d.emphStyle,d.emphSeparate,d.castSolid="line","solid",true,true
        d.personalSize,d.personalGap=43,3
        ns.FrameDefaults(d.bossFrames)
    elseif d.joint then
        local old=d.independent or {}
        for _,key in ipairs(appearance) do
            if type(old[key])==type(ns.defaults[key]) then d[key]=copy(old[key]) else d[key]=copy(ns.defaults[key]) end
        end
        for _,key in ipairs(frameFields) do d.bossFrames[key]=(old.frames and old.frames[key]) or ns.defaults.bossFrames[key] end
        d.independent=nil;d.joint=false
        fill(d.anchors,ns.defaults.anchors)
        ns.CheckListSettings(d)
    end
end
function ns.CheckListSettings(d)
    local a=d.anchors.raidlist
    if type(a)~="table" then a={};d.anchors.raidlist=a end
    for k,v in pairs(ns.defaults.anchors.raidlist) do
        if type(a[k])~="number" or not (math.abs(a[k])<100000) then a[k]=v end
    end
    a.scale=math.max(.6,math.min(2,a.scale))
    if type(d.raidGap)~="number" or not (d.raidGap>=1 and d.raidGap<=5) then d.raidGap=3 end
    if type(d.raidCandidates)~="boolean" then d.raidCandidates=false end
    if type(d.raidWellSelf)~="boolean" then d.raidWellSelf=true end
    local minimum=d.raidWellMin
    if type(minimum)~="number" or not (minimum>=0 and minimum<=60 and minimum==math.floor(minimum)) then d.raidWellMin=0 end
    if type(d.raidList)~="boolean" then d.raidList=true end
end
function ns.InitDB()
    if type(FRA2DB) ~= "table" then FRA2DB = {} end
    local fresh=next(FRA2DB)==nil
    upgrade(FRA2DB)
    upgrade3(FRA2DB)
    upgrade4(FRA2DB)
    upgrade5(FRA2DB)
    -- Retire only these keys. The independent layout can be restored later.
    FRA2DB.briefSeconds, FRA2DB.briefWipe = nil, nil
    if type(FRA2DB.anchors) == "table" then FRA2DB.anchors.brief = nil end
    local saved = FRA2DB.independent
    if type(saved) == "table" and type(saved.anchors) == "table" then saved.anchors.brief = nil end
    if fresh then FRA2DB.emphSeparate=ns.defaults.emphSeparate end
    -- Check before fill. A reset uses defaults directly and must also count
    -- as migrated, so later manual filter choices survive the next login.
    if FRA2DB.personalFilterVersion==nil then
        FRA2DB.personalMode="standard"
        FRA2DB.personalFilterVersion=1
    end
    FRA2DB.voice = ns.NormalizeVoice(FRA2DB.voice)
    local a=FRA2DB.anchors
    if FRA2DB.joint==true then
        if type(a)~="table" then a={};FRA2DB.anchors=a end
        for _,name in ipairs({"ring","wave"}) do
            local g=grid[name]
            if type(a[name])~="table" then a[name]={x=g[1],y=g[2],scale=g[3],compact=g[4]} end
        end
    end
    -- Carry over an old mute once. Enabling the new cue later clears its key.
    local inheritMute = not FRA2DB.markRemovalMigrated
    fill(FRA2DB, ns.defaults)
    if inheritMute and FRA2DB.aura["3052:1295767:0"] == false and FRA2DB.aura["3052:1295767:2"] == nil then
        FRA2DB.aura["3052:1295767:2"] = false
    end
    if fresh then ns.InitialAuraSounds(FRA2DB) end
    ns.db = FRA2DB
    ns.CheckListSettings(ns.db)
    for _,name in ipairs({"ring","wave"}) do
        local t=ns.db.anchors[name]
        if type(t)~="table" or type(t.x)~="number" or type(t.y)~="number" or type(t.scale)~="number"
           or not (math.abs(t.x)<1e6 and math.abs(t.y)<1e6 and t.scale>=.6 and t.scale<=2) then
            ns.db.anchors[name]=ns.DefaultAnchor(name)
        end
    end
    for _,name in ipairs({"ring","wave"}) do
        local saved=ns.db.anchors[name]
        if not ns.db.joint or saved.compact~=true then saved.compact=nil end
    end
    for _,k in ipairs({"groupTimers","groupSpeak","ringOn","waveOn","waveTones","ringEnd","ringCount"}) do
        if type(ns.db[k])~="boolean" then ns.db[k]=ns.defaults[k] end
    end
    for _,k in ipairs({"pullSeconds","breakMinutes"}) do
        local v=ns.db[k]
        if type(v)~="number" or not (v>=(k=="pullSeconds" and 3 or 1) and v<=60 and v==math.floor(v)) then ns.db[k]=ns.defaults[k] end
    end
    if fresh or ns.db.applyJoint190==true then ns.db.jointPending=true end
    ns.db.applyJoint190=nil
    if pending then
        for _, tag in ipairs(pending) do pcall(note, tag) end
        pending = nil
    end
end

function ns.ResetAnchor(name)
    ns.db.anchors[name] = ns.DefaultAnchor(name)
    if ns.ApplyLayout then ns.ApplyLayout() end
end

function ns.ResetAll()
    if ns.enc then ns.enc.formAction=nil; ns.enc.screamProof=nil end
    ns.GroupStop("reset")
    ns.PhaseClock.Clear()
    ns.CancelDelayedVoice()
    local unified=ns.db.joint
    local wasOn = ns.db.enabled
    ns.RecCfg("reset")        -- before anything is cleared: every explicit setting is unset after this row
    local sessions, probes, groupLog, samples = ns.db.sessions, ns.db.frameProbes, ns.db.groupLog, ns.db.raidSamples
    for k in pairs(ns.db) do ns.db[k] = nil end
    fill(ns.db, ns.defaults)
    ns.InitialAuraSounds(ns.db)
    if unified then ns.JointPreset(true) end
    ns.db.sessions, ns.db.frameProbes, ns.db.groupLog, ns.db.raidSamples = sessions, probes, groupLog, samples
    pcall(ns.PerfToggle, true)
    if ns.Recording() then ns.Checked("configError","reset",ns.MonitorSettings) end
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
    if ns.FrameRefresh then ns.FrameRefresh(true) end
    if ns.OptionsRefresh then ns.OptionsRefresh() end
end

-- Per-mechanism channel switch: channel is "bar", "text" or "sound".
function ns.MechOn(boss, mech, channel)
    if channel=="bar" and mech.stage then return false end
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
    if channel=="sound" and not on and ns.enc and ns.enc.boss==boss then ns.CancelDelayedVoice(mech.key) end
    ns.db.mech[key] = on and true or false
end
function ns.TrialOn(key)
    return ns.db.trial[key] == true
end

-- Build indexes before publishing. A broken definition cannot poison the list of encounters.
local function index(def)
    assert(type(def.id) == "number" and type(def.map) == "number" and not ns.bosses[def.id])
    local keys, spells = {}, {}
    local function add(list, kind)
        if list == nil then return end
        local kept = 0
        for i, m in ipairs(list) do
            local valid = type(m) == "table" and type(m.key) == "string" and not keys[m.key]
            if kind == "spell" then valid = valid and type(m.spell) == "number" and not spells[m.spell] end
            if valid then
                kept = kept + 1
                list[kept], keys[m.key] = m, m
                if kind == "spell" then spells[m.spell] = m end
                if kind == "skill" then
                    if m.follow and type(m.follow) ~= "table" then
                        ns.Fault("follow:" .. def.id, m.key)
                        m.follow = nil
                    end
                    add(m.follow, "follow")
                end
            else
                ns.Fault(kind .. ":" .. def.id, i)
            end
        end
        for i = #list, kept+1, -1 do list[i] = nil end
    end
    add(def.mechs, "skill")
    add(def.spells, "spell")
    def.byKey, def.bySpell = keys, spells
end

function ns.Boss(def)
    local id = type(def) == "table" and def.id
    if not ns.Try("register", type(id) == "number" and id, index, def) then return false end
    ns.bosses[id], ns.zones[def.map] = def, true
    return true
end

-- One synchronous declaration per named encounter. No partial module on a failed build.
local declared = {}
function ns.Declared(id) return declared[id] or ns.bosses[id] ~= nil end

local function define(id, build, alias)
    assert(type(id) == "number" and not ns.Declared(id))
    if alias then assert(type(alias) == "number" and alias ~= id and not ns.Declared(alias)) end
    declared[id] = true
    if alias then declared[alias] = true end
    local def, mod = build(ns.RecogLib)
    assert(def.id == id and (not mod or type(mod.init) == "function"))
    assert(not alias or (def.dungeon and def.spells and not mod))
    if not ns.Boss(def) then return false end
    if mod then ns.RecogMods[id] = mod end
    if alias then
        ns.Boss({ id=alias, shared=id, map=def.map, zh=def.zh, en=def.en, dungeon=true, spells=def.spells })
    end
    return true
end

function ns.DefineBoss(id, build, alias)
    local ok, registered = ns.Try("define", type(id) == "number" and id, define, id, build, alias)
    return ok and registered
end

-- A role override never grants a class-specific action. Unknown class fails closed.
function ns.ActionRole(mech)
    local role = ns.Role()
    if not mech.actionClass then return role end
    local ok, _, class = pcall(UnitClass, "player")
    if ok and ns.pub(class) == mech.actionClass and (role == mech.actionRole or role == "NONE") then
        return mech.actionRole
    end
end

function ns.RoleOK(mech, bar)
    if mech.actionClass then
        local role = ns.Role()
        ns.RecRole(role)
        return (bar and mech.barRoles and mech.barRoles[role] == true) or ns.ActionRole(mech) ~= nil
    end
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

-- Every outstanding combat callback belongs to one pull. The generation check
-- also protects clients without cancellable timers and callbacks already queued.
function ns.After(sec, fn, key)
    local e = ns.enc
    if not e or e.closing then return end
    local timers, token, handle = e.timers, ns.token
    local function fire()
        if handle then timers[handle] = nil end
        if ns.enc and ns.token == token then ns.Try("timer", key, fn) end
    end
    local delay = math.max(0, sec)
    if C_Timer.NewTimer then
        local ok, timer = pcall(C_Timer.NewTimer, delay, fire)
        if ok and timer then
            handle = timer
            timers[handle] = true
            return
        end
        ns.Fault("new-timer", key)
    end
    C_Timer.After(delay, fire)
end

local function cancel(handle) handle:Cancel() end
local function cancelTimers(e)
    for handle in pairs(e.timers) do
        if not ns.Try("cancel", nil, cancel, handle) and e.perf then
            e.perf.cancelErrors = e.perf.cancelErrors + 1
        end
    end
    e.timers = nil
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
    local e = ns.enc
    if not e or e.closing then return end
    e.closing = true
    ns.PhaseClock.Clear()
    ns.token = ns.token + 1
    ns.Try("timers-end", nil, cancelTimers, e)
    if e.targets then ns.Try("targets-end", nil, ns.TargetClear) end
    ns.Try("cast-end", nil, ns.CastEnd, "encounter")
    ns.Try("recognition-end", nil, ns.RecogEnd)
    if e.perf and reason == "encounter_end" then pcall(ns.PerfEnd, e) end
    if not ns.Try("record-end", nil, ns.RecorderEnd, reason, success) then
        ns.Try("record-release", nil, ns.ReleaseRecording, reason, success)
    end
    ns.Try("signals-end", nil, ns.ResetPattern)
    ns.Try("schedule-end", nil, ns.TimelineEnd)
    closing, ns.enc = e, nil
    if ns.RaidListRefresh then ns.RaidListRefresh("end") end
    ns.Try("bars-end", e.id, ns.BarsClear, "end")
    ns.Try("text-end", e.id, ns.TextClear)
    ns.EndMonitoring()
    closing = nil
    if ns.PerfDisplay then pcall(ns.PerfDisplay) end
end
ns.StopEncounter = stop

ns.On("ENCOUNTER_START", function(_, id, name, difficulty, size)
    if ns.enc then stop("restart") end
    ns.PhaseClock.Clear()
    if ns.unlocked then ns.Try("lock", nil, ns.SetUnlocked, false) end     -- positions lock at a pull, before any timer starts
    ns.token = ns.token + 1
    id = ns.pub(id)
    ns.enc = { timers = {}, id = id, t0 = GetTime(), wall = time(), difficulty = ns.pub(difficulty), size = ns.pub(size), map = ns.CurrentMap() }
    local boss = type(id) == "number" and ns.bosses[id] or nil
    if boss and boss.map ~= ns.enc.map then boss = nil end   -- route only inside the registered instance
    ns.enc.boss = boss
    ns.Try("record-start", nil, ns.RecorderStart)
    if ns.db.perfEnabled then pcall(ns.PerfStart, ns.enc) end
    ns.Try("pattern-start", nil, ns.ResetPattern)
    ns.Try("recognition-start", nil, ns.RecogStart, boss)
    ns.Try("signals-start", nil, ns.SignalsReset)
    ns.Try("diagnostics", nil, ns.DiagStart)
    if boss then ns.Try("schedule-start", nil, ns.TimelineStart, boss) end
    ns.Try("probe", nil, ns.TargetProbeStart)
    if boss and boss.targets then ns.Try("targets", nil, ns.TargetStart, boss) end
    if ns.PerfDisplay then pcall(ns.PerfDisplay) end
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
    if ns.db.perfEnabled then pcall(ns.PerfElapsed, "loadMs", loadStart) else ns.db.perfStats = nil end
    loadStart = nil
end)

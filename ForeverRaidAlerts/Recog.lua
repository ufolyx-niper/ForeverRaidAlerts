local _, ns = ...

-- 1.6.0 in-fight recognition (plan 3.2, 4). A rule names a boss ability from the order, spacing and duration of events the client
-- does let us read (cast start and success, channel start, group damage type, nameplates, targetable changes) and then either
-- re-plans the predictions that follow it (ns.TimelinePlan / ns.TimelineVoid) or shows a prompt (ns.TimelineLive).
-- Two trial switches decide whether a result reaches the timeline: "recast" (cast based rules) and "reraid" (damage based rules).
-- With the switch off every rule still runs and writes what it would have done (disposition "shadow"); the three timeline entry
-- points are then never called. Rules without a switch only record (disposition "record").
-- Nothing protected is read, compared, stored or used as a key: every value passes ns.pub or issecretvalue first, and the damage
-- amount of UNIT_COMBAT is never touched. All numbers of an encounter live in boss.recog (Data/*.lua).

local R           -- state of the encounter being recognised; nil when its boss has no recog table

local ROW_CAP, ERR_CAP, UNREAD_CAP = 400, 3, 5          -- rule|recog rows per encounter, error rows, unreadable rows per kind of event
local EXPIRE_MARGIN, STOP_GRACE = 0.5, 0.2               -- a candidate lives this much longer than the longest cast; a stop this soon after the start is not an end
local DEF_MAX_WIDTH, DEF_MIN_DUR = 6.0, 0.5              -- used when the data of the encounter gives none
local EPS = 1e-6                                     -- times are sums of floats: an edge of a window belongs to it

local function isSecret(v) return issecretvalue ~= nil and issecretvalue(v) end

-- A game query, protected: nil when it is missing, raises or returns a protected value.
local function query(fn, ...)
    if not fn then return nil end
    local ok, v = pcall(fn, ...)
    if not ok then return nil end
    return ns.pub(v)
end

-- true (raid), false (not a raid) or nil (unknown). Same meaning as in Capture.lua.
local function isRaid()
    local v = query(IsInRaid)
    if v == true or v == 1 then return true end
    if v == false or v == 0 then return false end
    return nil
end

-- The size the encounter started with (ENCOUNTER_START, through ns.pub in Core.lua): a number or nil when it was protected.
local function encounterSize()
    local v = ns.enc and ns.enc.size
    if type(v) == "number" then return v end
    return nil
end

-- Member number of a unit token, the same rule as Capture.lua: only raidN in a raid; outside a raid player (0) and partyN.
-- Pets and everything else give nil, so one player is never counted twice. nil as well while the raid state is unknown.
local function memberOf(r, unit, now)
    if isSecret(unit) or type(unit) ~= "string" then return nil end
    if r.raid == nil and r.raidT ~= now then r.raid = isRaid(); r.raidT = now end
    if r.raid == nil then return nil end
    if r.raid == true then
        local n = unit:match("^raid([1-9]%d*)$")
        return n and tonumber(n) or nil
    end
    if unit == "player" then return 0 end
    local n = unit:match("^party([1-9]%d*)$")
    return n and tonumber(n) or nil
end

local function friendlyToken(unit)
    return unit == "player" or unit == "pet" or unit == "vehicle"
        or unit:find("^raid") or unit:find("^party") or unit:find("^arena")
end

-- ---------------------------------------------------------------------------------------------
-- Recording

local function row(r, ...)
    if r.rows >= ROW_CAP then
        if not r.cut then r.cut = true; ns.Rec("rule", "recog", "truncated") end
        return
    end
    r.rows = r.rows + 1
    ns.Rec("rule", "recog", ...)
end

local function unreadable(r, event)
    local n = r.unread[event] or 0
    if n >= UNREAD_CAP then return end
    r.unread[event] = n + 1
    row(r, "unreadable", event)
end

local function windowText(list)
    if type(list) ~= "table" or #list == 0 then return "-" end
    local parts = {}
    for i = 1, math.min(#list, 4) do parts[i] = string.format("%.1f-%.1f", list[i][1], list[i][2]) end
    return table.concat(parts, ";")
end

-- Windows e + lo*k to l + hi*k for k = 0 to rounds, the first one wider than maxW (and everything after it) left out.
local function chain(e, l, lo, hi, rounds, maxW)
    maxW = maxW or DEF_MAX_WIDTH
    local out = {}
    for k = 0, rounds do
        local we, wl = e + lo * k, l + hi * k
        if wl - we > maxW + 1e-9 then break end
        out[#out + 1] = { we, wl }
    end
    return out
end
ns.RecogChain = chain

-- Voids what recognition took over, with errors of the timeline itself ignored (this runs while the recognition is being shut down).
local function voidTaken(r)
    for _, set in pairs(r.taken) do
        for key in pairs(set) do
            pcall(ns.TimelineVoid, r.boss, key)
            set[key] = nil
        end
    end
end

-- A failure inside any entry point: one row, the recognition of this encounter stops, what it took over is voided. The cast display,
-- the bars and the recorder are not touched.
local function fail(r, where)
    r.dead = true
    voidTaken(r)                         -- first: it must not depend on the recording working
    if r.errs < ERR_CAP then
        r.errs = r.errs + 1
        pcall(ns.Rec, "rule", "recog", "error", where)
    end
end

local function clock()
    if not debugprofilestop then return nil end
    local ok, v = pcall(debugprofilestop)
    if not ok then return nil end
    v = ns.pub(v)
    if type(v) == "number" then return v end
    return nil
end

local SLOW_MS, SLOW_CAP = 2.0, 10

-- Runs fn(r, ...) isolated and timed.
local function body(r, where, fn, ...)
    local t0 = clock()
    local ok = pcall(fn, r, ...)
    r.timed = r.timed + 1
    if t0 then
        local t1 = clock()
        if t1 then
            local d = t1 - t0
            r.ms = r.ms + d
            r.clocked = true
            if d > r.maxMs then r.maxMs = d end
            -- 1.6.2: a single call of 2.0 ms or more is written (at most SLOW_CAP per fight, its own count, outside the row budget). Formatting and
            -- writing are isolated: a failure here is neither an error of the recognition nor does it stop it.
            if d >= SLOW_MS and (r.slow or 0) < SLOW_CAP then
                pcall(function()
                    r.slow = (r.slow or 0) + 1
                    ns.Rec("rule", "recog", "slow", where, string.format("%.3f", d), r.timed)
                end)
            end
        end
    end
    if not ok then fail(r, where) end
end

-- Everything of an entry point, the timing and the failure record included, is inside this one pcall.
local function guarded(r, where, fn, ...)
    if not pcall(body, r, where, fn, ...) then
        r.dead = true
        pcall(fail, r, where)
    end
end

-- One result. rule = { name, trial } (trial nil: record only); action: "plan" (windows), "void", "live" or "none".
-- Row: rule|recog|<rule>|<key>|<verdict>|<time of the event>|<windows>|<disposition>, written before the timeline is called, so that
-- the outputs it causes come after it. Disposition: applied (the switch is on and the timeline was called), shadow (the switch is
-- off, nothing was called), record (a rule that only records, or a result that asks for no action).
local function emit(r, rule, key, verdict, windows, action, at)
    local disp
    if action == nil or action == "none" or rule.trial == nil then disp = "record"
    elseif ns.TrialOn(rule.trial) then disp = "applied"
    else disp = "shadow" end
    -- what a switch took over and that was then voided (the switch turned off or reset) stays voided until the fight ends
    if disp == "applied" and (action == "plan" or action == "void") and r.suppressed[key] then disp = "suppressed" end
    row(r, rule.name, key, verdict, at and string.format("%.3f", at) or "-", windowText(windows), disp)
    if disp ~= "applied" then return end
    if action == "plan" then
        r.taken[rule.trial][key] = true          -- registered before the call: an error after the engine did its work still finds it
        ns.TimelinePlan(r.boss, key, windows)
    elseif action == "void" then
        r.taken[rule.trial][key] = true
        ns.TimelineVoid(r.boss, key)
    elseif action == "live" then
        ns.TimelineLive(r.boss, key)
    end
end

local function note(r, rule, key, verdict, at)
    emit(r, rule, key, verdict, nil, "none", at)
end

-- ---------------------------------------------------------------------------------------------
-- Pairing of a cast start with its success (single boss encounters). State p: has, t (GetTime), s (seconds since pull), guid.
-- A start with a candidate in place is ignored (the same cast on another token, or a repeated start). The success names the cast by
-- its duration d: below minDur it is ignored (an instant ability of the boss also brings a success), inside a band it is named, in no
-- band the candidate is dropped. A stop or interrupt later than STOP_GRACE after the start drops it.

local function newPair() return { has = false } end

local function boundsOf(bands)
    local top = 0
    for _, b in pairs(bands) do if b[2] > top then top = b[2] end end
    return top
end

-- hostile and level are readable and say boss level, or false (with an unreadable row for starts and channel starts).
local function bossLevel(r, short, hostile, level)
    if hostile == nil or level == nil then
        if short == "START" or short == "CHANNEL_START" then unreadable(r, short) end
        return false
    end
    return hostile == true and level == -1
end

-- Returns the band name and the start of the cast (seconds since pull) when a success names a cast, else nil.
local function pairStep(r, p, rc, bands, short, guid)
    local now = GetTime()
    if p.has and now - p.t > boundsOf(bands) + EXPIRE_MARGIN then
        p.has = false
        row(r, "expired", tostring(r.boss.id))
    end
    if short == "START" then
        if p.has then return nil end
        p.has, p.t, p.s, p.guid = true, now, ns.Now(), guid
    elseif short == "SUCCEEDED" then
        if not p.has then return nil end
        if guid ~= nil and p.guid ~= nil and guid ~= p.guid then return nil end
        local d = now - p.t
        if d < (rc.minDur or DEF_MIN_DUR) then return nil end
        p.has = false
        for name, b in pairs(bands) do
            if d >= b[1] and d < b[2] then return name, p.s end
        end
    elseif short == "STOP" or short == "INTERRUPTED" then
        if p.has and now - p.t >= STOP_GRACE then p.has = false end
    end
    return nil
end

local MODS = {}

-- ---------------------------------------------------------------------------------------------
-- 3484 Amethrax. The long casts (Attunement, Expulsion) have the same duration and are told apart by their clocks; the two short ones
-- by duration and by the phase. All the numbers are in boss.recog.

local R3484 = { name = "3484", trial = "recast" }
local mod3484 = {}

function mod3484.init(r)
    local b, rc = r.boss, r.rc
    local att, exp = b.byKey.attune, b.byKey.expulsion
    r.s = {
        p = newPair(),
        A = { lo = att.first[1], hi = att.first[2] },      -- window of the next Attunement start
        E = { lo = exp.first[1], hi = exp.first[2] },      -- window of the next Expulsion start
        phase = "pulse",                                   -- "pulse", "breaker" or "unknown"
    }
end

-- A clock whose window is over (upper edge plus the slack plus the longest cast: a cast that began inside it can still succeed and
-- be named until then) moves one round on; the phase is then unknown until the next long cast names itself.
local function tick3484(r, nowP)
    local rc, st = r.rc, r.s
    local limit = rc.slack + rc.bands.long[2]
    for _, c in ipairs({ { st.A, rc.attuneGap }, { st.E, rc.expulsionGap } }) do
        local clk, gap = c[1], c[2]
        local moved = false
        while nowP > clk.hi + limit + EPS do
            clk.lo, clk.hi = clk.lo + gap[1], clk.hi + gap[2]
            moved = true
        end
        if moved and st.phase ~= "unknown" then
            st.phase = "unknown"
            note(r, R3484, "phase", "unknown", nowP)
            emit(r, R3484, "breaker", "void", nil, "void", nowP)
            emit(r, R3484, "geode", "void", nil, "void", nowP)
        end
    end
end

local function long3484(r, s)
    local rc, st = r.rc, r.s
    local endT = ns.Now()
    tick3484(r, endT)
    local slack = rc.slack
    local A, E = st.A, st.E
    local inA = s >= A.lo - slack - EPS and s <= A.hi + slack + EPS
    local inE = s >= E.lo - slack - EPS and s <= E.hi + slack + EPS
    if inA == inE then note(r, R3484, "long", "unknown", s); return end
    local which, gap, clk = "expulsion", rc.expulsionGap, E
    if inA then which, gap, clk = "attune", rc.attuneGap, A end
    clk.lo, clk.hi = s + gap[1], s + gap[2]
    emit(r, R3484, which, "named", chain(s + gap[1], s + gap[2], gap[1], gap[2], rc.chainRounds, rc.maxWidth), "plan", s)
    local first, otherKey, nextKey
    if inA then
        st.phase = "breaker"
        otherKey, nextKey, first = "geode", "breaker", rc.breakerFirst
    else
        st.phase = "pulse"
        otherKey, nextKey, first = "breaker", "geode", rc.geodeFirst
    end
    emit(r, R3484, otherKey, "void", nil, "void", s)
    emit(r, R3484, nextKey, "first", { { endT + first[1], endT + first[2] } }, "plan", s)
end

local function short3484(r, which, s)
    local rc, st = r.rc, r.s
    tick3484(r, ns.Now())
    local gap, wantPhase, pad, other
    if which == "breaker" then gap, wantPhase, pad, other = rc.breakerGap, "breaker", rc.breakerPad, st.E
    else gap, wantPhase, pad, other = rc.geodeGap, "pulse", rc.geodePad, st.A end
    if st.phase ~= wantPhase then note(r, R3484, which, "implausible", s); return end
    local e, l = s + gap[1], s + gap[2]
    -- the third Breaker lands on the Expulsion, which skips it; the third Geode Pulse on the Attunement
    if l + pad >= other.lo - EPS then
        emit(r, R3484, which, "void", nil, "void", s)
    else
        emit(r, R3484, which, "named", { { e, l } }, "plan", s)
    end
end

function mod3484.cast(r, short, unit, guid, hostile, level)
    local rc, st = r.rc, r.s
    if short ~= "START" and short ~= "SUCCEEDED" and short ~= "STOP" and short ~= "INTERRUPTED" then return end
    if not bossLevel(r, short, hostile, level) then return end
    tick3484(r, ns.Now())          -- a window that has run out is noticed at the next cast event of the boss, not only at the next naming
    local name, s = pairStep(r, st.p, rc, rc.bands, short, guid)
    if name == "long" then long3484(r, s)
    elseif name == "breaker" or name == "geode" then short3484(r, name, s) end
end
MODS[3484] = mod3484

-- ---------------------------------------------------------------------------------------------
-- 3491 Chillhowl. Frigid Squall is the only channel of the boss: it is recognised at once (a prompt), and when its start can be
-- trusted as an anchor, the next squalls and the Furious Smash and Snowlder Toss after each are planned from it.

local R3491 = { name = "3491", trial = "recast" }
local mod3491 = {}

function mod3491.init(r)
    r.s = { lastRecog = nil, lastBossCast = nil, anchor = nil }
end

local function void3491(r, t, reason)
    note(r, R3491, "squall", "anchor_rejected|" .. reason, t)
    for _, key in ipairs({ "squall", "smash", "snowlder" }) do emit(r, R3491, key, "void", nil, "void", t) end
end

local function squall3491(r, t)
    local rc, st = r.rc, r.s
    emit(r, R3491, "squall", "channel", nil, "live", t)
    local take = false
    if st.anchor == nil then
        -- the start may be a repeat sent while the channel runs: trust it only when the boss was seen casting just before
        if st.lastBossCast ~= nil and t - st.lastBossCast <= rc.visWindow then take = true
        else void3491(r, t, "novis") end
    else
        local dt, g, slack = t - st.anchor, rc.squallGap, rc.slack
        for k = 1, rc.kMax do
            if dt >= g[1] * k - slack - EPS and dt <= g[2] * k + slack + EPS then take = true; break end
        end
        if not take then
            st.anchor = nil
            void3491(r, t, "inconsistent")
        end
    end
    if not take then return end
    st.anchor = t
    local g = rc.squallGap
    local later = chain(t + g[1], t + g[2], g[1], g[2], 1, rc.maxWidth)
    emit(r, R3491, "squall", "plan", later, "plan", t)
    local starts = { { t, t } }
    for _, w in ipairs(later) do starts[#starts + 1] = w end
    for _, f in ipairs({ { "smash", rc.smashOff }, { "snowlder", rc.snowlderOff } }) do
        local list = {}
        for i, w in ipairs(starts) do list[i] = { w[1] + f[2][1], w[2] + f[2][2] } end
        emit(r, R3491, f[1], "plan", list, "plan", t)
    end
end

function mod3491.cast(r, short, unit, guid, hostile, level)
    local rc, st = r.rc, r.s
    if not bossLevel(r, short, hostile, level) then return end
    local t = ns.Now()
    if short == "CHANNEL_START" and (st.lastRecog == nil or t - st.lastRecog >= rc.dedupe - EPS) then
        st.lastRecog = t
        squall3491(r, t)
    end
    st.lastBossCast = t       -- after the decision: "seen before" means before this event
end
MODS[3491] = mod3491

-- ---------------------------------------------------------------------------------------------
-- 3486 Elder Tangleclaw. Chain Lightning (the only cast of the boss body) plans the next one; the Fire Totem is recognised from
-- the fire damage group members take. Totem summon, water and wind totem are recorded only.

local R3486c = { name = "3486", trial = "recast" }
local R3486f = { name = "3486", trial = "reraid" }
local R3486r = { name = "3486", trial = nil }
local mod3486 = {}

function mod3486.init(r)
    r.s = { lastChain = nil, lastFire = nil, lastPrompt = nil, lastWater = nil, lastPlate = nil, lastWind = nil }
end

function mod3486.cast(r, short, unit, guid, hostile, level)
    local rc, st = r.rc, r.s
    if short ~= "START" and short ~= "CHANNEL_START" then return end
    if hostile == nil or level == nil then unreadable(r, short); return end
    if hostile ~= true then return end
    local t = ns.Now()
    if level == -1 then
        if short ~= "START" then return end
        if st.lastChain ~= nil and t - st.lastChain < rc.chainDedupe - EPS then return end
        st.lastChain = t
        local g = rc.chainGap
        emit(r, R3486c, "chain", "cast", chain(t + g[1], t + g[2], 0, 0, 0, rc.maxWidth), "plan", t)
    elseif short == "CHANNEL_START" then
        if st.lastWind ~= nil and t - st.lastWind < rc.windDedupe - EPS then return end
        st.lastWind = t
        note(r, R3486r, "windtotem", "channel", t)
    end
end

function mod3486.combat(r, unit, school)
    local rc, st = r.rc, r.s
    local now = GetTime()
    if memberOf(r, unit, now) == nil then return end
    local t = ns.Now()
    if school == rc.fireSchool then
        local gapOK = st.lastFire == nil or t - st.lastFire >= rc.fireDedupe - EPS
        st.lastFire = t
        if gapOK and (st.lastPrompt == nil or t - st.lastPrompt >= rc.firePrompt - EPS) then
            st.lastPrompt = t
            if r.size == nil then note(r, R3486f, "firetotem", "size_unreadable", t)
            elseif r.size ~= rc.fireSize then note(r, R3486f, "firetotem", "size_" .. tostring(r.size), t)
            else emit(r, R3486f, "firetotem", "fire", nil, "live", t) end
        end
    elseif school == rc.frostSchool then
        local gapOK = st.lastWater == nil or t - st.lastWater >= rc.waterGap - EPS
        st.lastWater = t
        if gapOK then note(r, R3486r, "watertotem", "frost", t) end
    end
end

-- A second nameplate of a hostile, readable level, not boss level unit that is out of combat within summonWindow of the first.
function mod3486.plate(r, unit)
    local rc, st = r.rc, r.s
    if isSecret(unit) or type(unit) ~= "string" then unreadable(r, "NAME_PLATE_UNIT_ADDED"); return end
    local hostile = query(UnitCanAttack, "player", unit)
    local level = query(UnitLevel, unit)
    local fighting = query(UnitAffectingCombat, unit)
    if hostile == nil or type(level) ~= "number" or fighting == nil then unreadable(r, "NAME_PLATE_UNIT_ADDED"); return end
    if hostile ~= true or level == -1 or fighting ~= false then return end
    local t = ns.Now()
    if st.lastPlate ~= nil and t - st.lastPlate <= rc.summonWindow + EPS then
        st.lastPlate = nil
        note(r, R3486r, "totemsummon", "plates", t)
    else
        st.lastPlate = t
    end
end
MODS[3486] = mod3486

-- ---------------------------------------------------------------------------------------------
-- 3483 Well of Sorrow. Merciless Flood hits `need` or more group members with frost damage in one frame (a frame is one GetTime value).

local R3483 = { name = "3483", trial = "reraid" }
local mod3483 = {}

function mod3483.init(r)
    r.s = { frameT = nil, frameId = 0, frameN = 0, seen = {}, lastFlood = nil }
end

function mod3483.combat(r, unit, school)
    local rc, st = r.rc, r.s
    local now = GetTime()
    local idx = memberOf(r, unit, now)
    if idx == nil then return end
    if now ~= st.frameT then st.frameT = now; st.frameId = st.frameId + 1; st.frameN = 0 end
    if st.seen[idx] == st.frameId then return end
    st.seen[idx] = st.frameId
    st.frameN = st.frameN + 1
    if st.frameN ~= rc.floodNeed then return end
    local h = ns.Now()
    if h < rc.floodEarliest - EPS then return end
    if st.lastFlood ~= nil and h - st.lastFlood < rc.floodDedupe - EPS then return end
    st.lastFlood = h
    if r.size == nil then note(r, R3483, "flood", "size_unreadable", h); return end
    if r.size ~= rc.floodSize then note(r, R3483, "flood", "size_" .. tostring(r.size), h); return end
    local nx = rc.floodNext
    emit(r, R3483, "flood", "hit", { { h + nx[1], h + nx[2] } }, "plan", h)
end
MODS[3483] = mod3483

-- ---------------------------------------------------------------------------------------------
-- 3345 Gharalis the Abyssal. Rotting Spit (long) and Boiling Scream (short) by duration; the spit plans the next spit. When the boss
-- leaves (targetable changes and it cannot be attacked) everything planned is voided and the recognition of the fight stops.

local R3345 = { name = "3345", trial = "recast" }
local mod3345 = {}

function mod3345.init(r)
    r.s = { p = newPair(), exited = 0, lastExit = nil }
end

function mod3345.cast(r, short, unit, guid, hostile, level)
    local rc, st = r.rc, r.s
    if st.exited > 0 then return end
    if short ~= "START" and short ~= "SUCCEEDED" and short ~= "STOP" and short ~= "INTERRUPTED" then return end
    if not bossLevel(r, short, hostile, level) then return end
    local name, s = pairStep(r, st.p, rc, rc.bands, short, guid)
    if name == "spit" then
        local g = rc.spitGap
        local w = chain(s + g[1], s + g[2], 0, 0, 0, rc.maxWidth)
        if #w == 0 then note(r, R3345, "spit", "toowide", s)
        else emit(r, R3345, "spit", "named", w, "plan", s) end
    elseif name == "scream" then
        note(r, R3345, "scream", "named", s)
    end
end

-- 1.6.4: the exits are counted. The first one voids the spit and the scream, announces Kathris and plans Possession; the second one
-- plans Piercing Wail. A second event less than exitGap seconds after the one before is the same exit (another unit token).
function mod3345.targetable(r, unit)
    local rc, st = r.rc, r.s
    if st.exited >= 2 then return end
    if isSecret(unit) or type(unit) ~= "string" or friendlyToken(unit) then return end
    local level = query(UnitLevel, unit)
    local attackable = query(UnitCanAttack, "player", unit)
    if level ~= -1 or attackable ~= false then return end
    local t = ns.Now()
    if st.lastExit ~= nil and t - st.lastExit < (rc.exitGap or 10.0) - EPS then return end
    st.lastExit = t
    st.exited = st.exited + 1
    if st.exited == 1 then
        st.p.has = false
        emit(r, R3345, "spit", "exit", nil, "void", t)
        emit(r, R3345, "scream", "exit", nil, "void", t)
        emit(r, R3345, "kathris", "exit", nil, "live", t)
        local g = rc.possessAfter
        emit(r, R3345, "possess", "exit1", { { t + g[1], t + g[2] } }, "plan", t)
    else
        local g = rc.wailAfter
        emit(r, R3345, "wail", "exit2", { { t + g[1], t + g[2] } }, "plan", t)
    end
end
MODS[3345] = mod3345

-- ---------------------------------------------------------------------------------------------
-- 3489 Khalith the Dreadspinner: Dreadful Pierce is only recorded. Paired per unit token (nameplateN, target, focus); a token that
-- changes its unit drops its candidate.

local R3489 = { name = "3489", trial = nil }
local mod3489 = {}

function mod3489.init(r)
    r.s = { tok = {} }
end

local function pierceToken(unit)
    return unit == "target" or unit == "focus" or unit:find("^nameplate%d+$") ~= nil
end

function mod3489.cast(r, short, unit, guid, hostile, level)
    local rc, st = r.rc, r.s
    if short ~= "START" and short ~= "SUCCEEDED" and short ~= "STOP" and short ~= "INTERRUPTED" then return end
    if not pierceToken(unit) then return end
    if hostile == nil then unreadable(r, short); return end
    if hostile ~= true then return end
    local now = GetTime()
    local c = st.tok[unit]
    if c and now - c.t > rc.pierceDur[2] + EXPIRE_MARGIN then st.tok[unit] = nil; c = nil end      -- a cast this old has ended or been lost
    if short == "START" then
        if c then return end
        st.tok[unit] = { t = now, s = ns.Now(), guid = guid }
    elseif not c then
        return
    elseif short == "SUCCEEDED" then
        if guid ~= nil and c.guid ~= nil and guid ~= c.guid then return end
        local d = now - c.t
        if d < (rc.minDur or DEF_MIN_DUR) then return end
        st.tok[unit] = nil
        if d >= rc.pierceDur[1] and d <= rc.pierceDur[2] then note(r, R3489, "pierce", "cast", c.s) end
    elseif now - c.t >= STOP_GRACE then
        st.tok[unit] = nil
    end
end

function mod3489.tokenGone(r, unit)
    r.s.tok[unit] = nil
end
MODS[3489] = mod3489

-- ---------------------------------------------------------------------------------------------
-- 1.6.1 Upper Blackrock Spire (Data/Spire.lua). The cast tracker below is new and does not use pairStep: the five-man bosses are
-- not boss level in every client, so the rules ask for a hostile unit only. A candidate { t, s, guid, level } only records the cast
-- time of a cast (rows dur_ok, dur_off, dur_stopped, dur_replaced, dur_expired, elapsed seconds and, for a success, the level, in the
-- verdict field joined by ";"). Whether a start counts (a prompt or a re-plan) is decided by the dedupe interval of each rule alone.

local JOIN_WINDOW = 1.0                                  -- a start this soon after the candidate began is the same cast on another token

local function lvlText(level) return type(level) == "number" and tostring(level) or "?" end

-- Hostile and level are the values after ns.pub. Returns true when the event may be used (hostile is true).
local function trackCast(r, rule, key, tr, rc, short, guid, hostile, level)
    if short ~= "START" and short ~= "SUCCEEDED" and short ~= "STOP" and short ~= "INTERRUPTED" then return false end
    if hostile == nil then
        unreadable(r, short)          -- every kind of event: "the end event was unreadable" differs from "the end event never came"
        return false
    end
    if hostile ~= true then return false end
    local now = GetTime()
    local band = rc.castDur
    local c = tr.c
    if c and now - c.t > band[2] + 1.5 then
        tr.c = nil
        note(r, rule, key, "dur_expired;-", c.s)
        c = nil
    end
    if short == "START" then
        if c then
            if now - c.t < JOIN_WINDOW then return true end
            note(r, rule, key, string.format("dur_replaced;%.2f", now - c.t), c.s)
        end
        tr.c = { t = now, s = ns.Now(), guid = guid, level = level }
    elseif not c then
        return true
    elseif guid ~= nil and c.guid ~= nil and guid ~= c.guid then
        return true                                      -- the end of another cast
    elseif short == "SUCCEEDED" then
        local d = now - c.t
        if d < (rc.minDur or DEF_MIN_DUR) then return true end
        tr.c = nil
        local inBand = d >= band[1] - EPS and d <= band[2] + EPS
        note(r, rule, key, string.format("%s;%.2f;lvl=%s", inBand and "dur_ok" or "dur_off", d, lvlText(c.level)), c.s)
    elseif now - c.t >= STOP_GRACE then
        tr.c = nil
        note(r, rule, key, string.format("dur_stopped;%.2f", now - c.t), c.s)
    end
    return true
end

-- The end of the fight (ns.RecogEnd, before the timing row): a candidate that is still open is written, so that a lost end event
-- leaves its evidence. Older than the upper edge of the band plus the margin: dur_expired;-, else dur_open;<seconds so far>.
local function finishCast(r, rule, key, tr, rc)
    local c = tr.c
    if not c then return end
    tr.c = nil
    local now = GetTime()
    if now - c.t > rc.castDur[2] + 1.5 then note(r, rule, key, "dur_expired;-", c.s)
    else note(r, rule, key, string.format("dur_open;%.2f", now - c.t), c.s) end
end

-- A start that counts: none counted yet or the gap to the last counted one is the dedupe interval or more.
local function counts(st, field, t, dedupe)
    if st[field] ~= nil and t - st[field] < dedupe - EPS then return false end
    st[field] = t
    return true
end

-- 3069 General Drakkisath: Flamestrike (cast start) and Thunderclap (nature damage on a member), both prompts only.
local R3069f = { name = "3069", trial = "recast" }
local R3069t = { name = "3069", trial = "reraid" }
local mod3069 = {}

function mod3069.init(r) r.s = { tr = {}, lastCast = nil, lastHit = nil } end

function mod3069.cast(r, short, unit, guid, hostile, level)
    local rc, st = r.rc, r.s
    if not trackCast(r, R3069f, "flamestrike", st.tr, rc, short, guid, hostile, level) then return end
    if short ~= "START" then return end
    local t = ns.Now()
    if counts(st, "lastCast", t, rc.castDedupe) then emit(r, R3069f, "flamestrike", "cast", nil, "live", t) end
end

function mod3069.combat(r, unit, school)
    local rc, st = r.rc, r.s
    if school ~= rc.natureSchool then return end
    if memberOf(r, unit, GetTime()) == nil then return end
    local t = ns.Now()
    if counts(st, "lastHit", t, rc.hitDedupe) then emit(r, R3069t, "thunderclap", "wound", nil, "live", t) end
end
function mod3069.finish(r) finishCast(r, R3069f, "flamestrike", r.s.tr, r.rc) end
MODS[3069] = mod3069

-- 3068 The Beast: Fireball re-plans the next one (never a prompt); Flamebreak is a prompt when two members take fire damage in one frame.
local R3068f = { name = "3068", trial = "recast" }
local R3068b = { name = "3068", trial = "reraid" }
local mod3068 = {}

function mod3068.init(r) r.s = { tr = {}, lastCast = nil, lastBurst = nil, frameT = nil, frameId = 0, frameN = 0, seen = {} } end

function mod3068.cast(r, short, unit, guid, hostile, level)
    local rc, st = r.rc, r.s
    if not trackCast(r, R3068f, "fireball", st.tr, rc, short, guid, hostile, level) then return end
    if short ~= "START" then return end
    local t = ns.Now()
    if counts(st, "lastCast", t, rc.castDedupe) then
        local g = rc.fireballNext
        emit(r, R3068f, "fireball", "cast", { { t + g[1], t + g[2] } }, "plan", t)
    end
end

function mod3068.combat(r, unit, school)
    local rc, st = r.rc, r.s
    if school ~= rc.fireSchool then return end
    local now = GetTime()
    local idx = memberOf(r, unit, now)
    if idx == nil then return end
    if now ~= st.frameT then st.frameT = now; st.frameId = st.frameId + 1; st.frameN = 0 end
    if st.seen[idx] == st.frameId then return end
    st.seen[idx] = st.frameId
    st.frameN = st.frameN + 1
    if st.frameN ~= rc.burstNeed then return end
    local t = ns.Now()
    if counts(st, "lastBurst", t, rc.burstDedupe) then emit(r, R3068b, "burst", "fire", nil, "live", t) end
end
function mod3068.finish(r) finishCast(r, R3068f, "fireball", r.s.tr, r.rc) end
MODS[3068] = mod3068

-- 3063 Warchief Rend Blackhand (Gyth): Breath of Fire, the cast time is recorded only.
local R3063 = { name = "3063", trial = nil }
local mod3063 = {}
function mod3063.init(r) r.s = { tr = {} } end
function mod3063.cast(r, short, unit, guid, hostile, level)
    trackCast(r, R3063, "firebreath", r.s.tr, r.rc, short, guid, hostile, level)
end
function mod3063.finish(r) finishCast(r, R3063, "firebreath", r.s.tr, r.rc) end
MODS[3063] = mod3063

-- ---------------------------------------------------------------------------------------------
-- 3346 Kathris the Haunted (1.6.3). Haunt (a 1.5 s cast) and Soul Tether (a 3.0 s cast) both turn into a channel. A boss level hostile
-- unit's cast start is the candidate; the age of the candidate when CHANNEL_START arrives names the cast. Only event types, hostile,
-- level and GetTime are read. All numbers are in boss.recog.
--   age < hauntAt[1]            channel_early;<age>: the candidate stays (a channel of another ability, or an early start)
--   hauntAt                     Haunt: the prompt "hauntnow" now, the next Haunt is planned hauntNext after the cast start
--   hauntAt[2] < age < tetherAt[1]   stays, nothing written
--   tetherAt                    Soul Tether: the next Haunt is planned tetherNext after the cast start (the tether itself: Signals.lua pattern)
--   age > tetherAt[2]           channel_off;<age>, the candidate is dropped
-- STOP, SUCCEEDED and INTERRUPTED drop the candidate; CHANNEL_STOP is not one of them (a channel that ends is not the end of a cast).
-- A START with a candidate younger than JOIN_WINDOW is the same cast on another token; a later one replaces the candidate.

local R3346 = { name = "3346", trial = "recast" }
local mod3346 = {}

function mod3346.init(r) r.s = { c = nil, lastHaunt = nil, lastTether = nil } end

function mod3346.cast(r, short, unit, guid, hostile, level)
    local rc, st = r.rc, r.s
    if short ~= "START" and short ~= "CHANNEL_START" and short ~= "STOP" and short ~= "SUCCEEDED" and short ~= "INTERRUPTED" then return end
    if not bossLevel(r, short, hostile, level) then return end
    local now = GetTime()
    if short == "START" then
        if st.c and now - st.c.t < JOIN_WINDOW then return end
        st.c = { t = now, s = ns.Now() }
    elseif short == "CHANNEL_START" then
        local c = st.c
        if not c then return end
        local age = now - c.t
        if age < rc.hauntAt[1] - EPS then
            note(r, R3346, "haunt", string.format("channel_early;%.2f", age), c.s)
        elseif age <= rc.hauntAt[2] + EPS then
            st.c = nil
            if counts(st, "lastHaunt", c.s, rc.hauntDedupe) then
                local g = rc.hauntNext
                local w = chain(c.s + g[1], c.s + g[2], 0, 0, 0, rc.maxWidth)
                emit(r, R3346, "hauntnow", "haunt", nil, "live", c.s)
                if #w == 0 then note(r, R3346, "haunt", "toowide", c.s)
                else emit(r, R3346, "haunt", "haunt", w, "plan", c.s) end
            end
        elseif age < rc.tetherAt[1] - EPS then
            return
        elseif age <= rc.tetherAt[2] + EPS then
            st.c = nil
            if counts(st, "lastTether", c.s, rc.tetherDedupe) then
                local g = rc.tetherNext
                local w = chain(c.s + g[1], c.s + g[2], 0, 0, 0, rc.maxWidth)
                if #w == 0 then note(r, R3346, "haunt", "toowide", c.s)
                else emit(r, R3346, "haunt", "tether", w, "plan", c.s) end
                -- 1.6.4: the next Shrieks (this runs after the shape recognition has cancelled the lists, see Signals.lua)
                if type(rc.shriekAfter) == "table" then
                    local sw = {}
                    for i, a in ipairs(rc.shriekAfter) do sw[i] = { c.s + a[1], c.s + a[2] } end
                    emit(r, R3346, "shriek", "tether", sw, "plan", c.s)
                end
            end
        else
            st.c = nil
            note(r, R3346, "haunt", string.format("channel_off;%.2f", age), c.s)
        end
    else
        st.c = nil
    end
end
MODS[3346] = mod3346

-- ---------------------------------------------------------------------------------------------
-- 1.6.4 candidates of a boss level cast, shared by the long cast rule, 3339 and 3342. A candidate { t, s, guid, units, fired } is made by a
-- START. The same cast arriving on another unit token (same readable cast id, or an unreadable id within JOIN_WINDOW) joins it. An end event
-- (STOP, INTERRUPTED, SUCCEEDED) ends it only when its cast id equals the candidate's; with an unreadable id only a STOP or INTERRUPTED of a
-- unit the candidate has seen ends it (a SUCCEEDED may be an instant ability) unless the rule allows the success of a known unit.

local function candStart(r, st, guid, unit, now)
    local c = st.c
    if c then
        local same
        if guid ~= nil and c.guid ~= nil then same = guid == c.guid
        else same = now - c.t < JOIN_WINDOW end
        if same then c.units[unit] = true; return c, false end
    end
    c = { t = now, s = ns.Now(), guid = guid, units = { [unit] = true } }
    st.c = c
    return c, true
end

-- The candidate an end event ends, or nil. allowUnitSuccess: with unreadable ids a SUCCEEDED of a unit the candidate has seen counts too.
local function candEnd(st, short, guid, unit, now, allowUnitSuccess)
    local c = st.c
    if not c then return nil end
    if guid ~= nil and c.guid ~= nil then
        if guid ~= c.guid then return nil end
    else
        if not c.units[unit] then return nil end
        if short == "SUCCEEDED" and not allowUnitSuccess then return nil end
    end
    if short ~= "SUCCEEDED" and now - c.t < STOP_GRACE then return nil end      -- a stop this soon after the start belongs to something else
    st.c = nil
    return c
end

local function isCastEvent(short)
    return short == "START" or short == "SUCCEEDED" or short == "STOP" or short == "INTERRUPTED"
end

-- Runs fn(r, c) after `delay` seconds when the candidate is still the live one. The callback is guarded and checks the fight generation.
local function after(r, c, delay, fn)
    if not C_Timer or not C_Timer.After then return end
    pcall(C_Timer.After, delay, function()
        if R ~= r or r.dead or r.s.c ~= c then return end
        guarded(r, "timer", fn, c)
    end)
end

local function plan1(r, rule, key, verdict, c, off)
    emit(r, rule, key, verdict, { { c.s + off[1], c.s + off[2] } }, "plan", c.s)
end

-- ---------------------------------------------------------------------------------------------
-- Long cast rule (3340, 3348, 3349 and any boss whose recog table has `long`): a boss level cast still running `after` seconds after its
-- start is the named ability. long = { { key, after, dedupe, once, plan = { { key, off } } } }. A prompt is `live`; plan entries are
-- planned from the cast start. Nothing here reads a cast id, a name or a spell.

local GEN = {}

function GEN.init(r)
    r.s = { c = nil, last = {}, done = {} }
    r.rule = { name = tostring(r.boss.id), trial = "recast" }
end

local function genFire(r, c, L)
    local st = r.s
    if c.fired and c.fired[L.key] then return end
    c.fired = c.fired or {}
    c.fired[L.key] = true
    if L.once and st.done[L.key] then return end
    if st.last[L.key] ~= nil and c.s - st.last[L.key] < (L.dedupe or 5.0) - EPS then return end
    st.last[L.key] = c.s
    st.done[L.key] = true
    emit(r, r.rule, L.key, "long", nil, "live", c.s)
    for _, p in ipairs(L.plan or {}) do plan1(r, r.rule, p.key, "long", c, p.off) end
end

function GEN.cast(r, short, unit, guid, hostile, level)
    local st = r.s
    if not isCastEvent(short) then return end
    if not bossLevel(r, short, hostile, level) then return end
    local now = GetTime()
    if short == "START" then
        local c, new = candStart(r, st, guid, unit, now)
        if new then
            for _, L in ipairs(r.rc.long) do after(r, c, L.after, function(rr, cc) genFire(rr, cc, L) end) end
        end
    else
        candEnd(st, short, guid, unit, now, false)
    end
end
MODS.generic = GEN

-- ---------------------------------------------------------------------------------------------
-- 3339 Time-Lost Battalion. Boulder Toss and Avalanche Wave are told apart by the arrival time of the monster yell (CHAT_MSG_MONSTER_YELL,
-- ns.RecogYell: the time only, never the text). A yell yellBefore seconds before a cast start: Boulder Toss. A yell yellAfter seconds after
-- the start: Avalanche Wave. No yell and the cast still running after `fallback` seconds: Avalanche Wave. A candidate that is named is never
-- named again.

local R3339 = { name = "3339", trial = "recast" }
local mod3339 = {}

function mod3339.init(r) r.s = { c = nil, yells = {} } end

local function named3339(r, c, kind, why)
    if c.kind then return end
    local rc = r.rc
    c.kind = kind
    if kind == "boulder" then
        emit(r, R3339, "bouldernow", why, nil, "live", c.s)
        plan1(r, R3339, "boulder", why, c, rc.boulderAfterBoulder)
    else
        emit(r, R3339, "avalanchenow", why, nil, "live", c.s)
        plan1(r, R3339, "avalanche", why, c, rc.avalancheNext)
        plan1(r, R3339, "boulder", why, c, rc.boulderAfterAvalanche)
    end
end

function mod3339.yell(r, now)
    local st, rc = r.s, r.rc
    local y = st.yells
    y[#y + 1] = now
    while #y > 4 do table.remove(y, 1) end
    local c = st.c
    if c and not c.kind then
        local d = now - c.t
        if d >= rc.yellAfter[1] - EPS and d <= rc.yellAfter[2] + EPS then named3339(r, c, "avalanche", "yell_after") end
    end
end

function mod3339.cast(r, short, unit, guid, hostile, level)
    local st, rc = r.s, r.rc
    if not isCastEvent(short) then return end
    if not bossLevel(r, short, hostile, level) then return end
    local now = GetTime()
    if short == "START" then
        local c, new = candStart(r, st, guid, unit, now)
        if not new then return end
        for _, t in ipairs(st.yells) do
            local d = now - t
            if d >= rc.yellBefore[1] - EPS and d <= rc.yellBefore[2] + EPS then named3339(r, c, "boulder", "yell_before"); return end
        end
        after(r, c, rc.fallback, function(rr, cc) named3339(rr, cc, "avalanche", "fallback") end)
    else
        candEnd(st, short, guid, unit, now, false)
    end
end
MODS[3339] = mod3339

-- ---------------------------------------------------------------------------------------------
-- 3342 Elder Minderel (1.6.4, WCL 2026-12-15). The anchor is the first boss level cast of castDur seconds that ends with a success (the first Cyclone of phase 2
-- in the public fights); everything of phase 2 is planned from its start. Cyclone and Prismatic Affliction are both 2 s casts. Two Cyclones
-- are never closer than 22 s (103 public gaps), so a cast less than cycloneMin after the last Cyclone is Prismatic Affliction and a later
-- one is taken for a Cyclone (the few Prismatic Afflictions that come just before a late Cyclone are announced as Cyclone, see the replay
-- report). A Cyclone is announced at its start and plans the next one at its success. The success of a unit seen at the start counts even when the cast ids are unreadable.

local R3342 = { name = "3342", trial = "recast" }
local mod3342 = {}

function mod3342.init(r) r.s = { c = nil, anchor = nil, lastCyc = nil } end

-- Is a 2 s cast that started at s a Cyclone? (after the anchor only)
local function isCyclone(st, rc, s)
    return s - st.lastCyc >= rc.cycloneMin - EPS
end

local function setAnchor3342(r, c)
    local st, rc = r.s, r.rc
    st.anchor = c.s
    st.lastCyc = c.s
    local fw, cw, xw = {}, {}, {}
    for i, w in ipairs(rc.ffire) do fw[i] = { c.s + w[1], c.s + w[2] } end
    for i, w in ipairs(rc.cyclone) do cw[i] = { c.s + w[1], c.s + w[2] } end
    for i, w in ipairs(rc.crystal) do xw[i] = { c.s + w[1], c.s + w[2] } end
    st.base = cw
    emit(r, R3342, "ffire", "anchor", fw, "plan", c.s)
    plan1(r, R3342, "moonfire", "anchor", c, rc.moonfire)
    emit(r, R3342, "cyclone", "anchor", cw, "plan", c.s)
    emit(r, R3342, "crystal", "anchor", xw, "plan", c.s)
end

function mod3342.cast(r, short, unit, guid, hostile, level)
    local st, rc = r.s, r.rc
    if not isCastEvent(short) then return end
    if not bossLevel(r, short, hostile, level) then return end
    local now = GetTime()
    if short == "START" then
        local c, new = candStart(r, st, guid, unit, now)
        if new and st.anchor and isCyclone(st, rc, c.s) then
            c.cyc = true
            emit(r, R3342, "cyclonenow", "start", nil, "live", c.s)
        end
    else
        -- with unreadable ids a success before the cast can be over is an instant ability of the same unit: the candidate stays
        local p = st.c
        if p and short == "SUCCEEDED" and (guid == nil or p.guid == nil) and now - p.t < rc.castDur[1] - EPS then return end
        local c = candEnd(st, short, guid, unit, now, true)
        if c and short == "SUCCEEDED" then
            local d = now - c.t
            if d >= rc.castDur[1] - EPS and d <= rc.castDur[2] + EPS then
                if not st.anchor then
                    setAnchor3342(r, c)
                elseif isCyclone(st, rc, c.s) then
                    st.lastCyc = c.s
                    if not c.cyc then emit(r, R3342, "cyclonenow", "success", nil, "live", c.s) end
                    -- re-plan the next Cyclone from this cast; the windows planned from the anchor that lie later stay, and every
                    -- window planned so far keeps counting for the test above (a later Cyclone must not be taken for Prismatic Affliction)
                    local g = rc.cycloneNext
                    local w = { { c.s + g[1], c.s + g[2] } }
                    for _, b in ipairs(st.base) do if b[1] > w[1][2] + 1.0 then w[#w + 1] = b end end
                    emit(r, R3342, "cyclone", "cyclone", w, "plan", c.s)
                else
                    emit(r, R3342, "prismnow", "success", nil, "live", c.s)
                end
            end
        end
    end
end
MODS[3342] = mod3342

-- ---------------------------------------------------------------------------------------------
-- Entry points

-- Called by Signals.lua after the raw row of a cast event is written; independent of the master switch. The arguments have been
-- through ns.pub already: unit is a string, guid a string or nil, hostile and level a value or nil (unreadable).
function ns.RecogCast(boss, short, unit, guid, hostile, level)
    local r = R
    if not r or r.dead or r.boss ~= boss then return end
    local fn = r.mod.cast
    if not fn then return end
    guarded(r, "cast", fn, short, unit, guid, hostile, level)
end

-- Called by Signals.lua when a monster yell arrives: the arrival time only, the text and the name are never passed. 1.6.4.
function ns.RecogYell(boss)
    local r = R
    if not r or r.dead or r.boss ~= boss then return end
    local fn = r.mod.yell
    if not fn then return end
    guarded(r, "yell", fn, GetTime())
end

-- Called when an encounter starts (after the recorder row of the session exists) and when it ends (before the recorder closes).
function ns.RecogStart(boss)
    R = nil
    if type(boss) ~= "table" or type(boss.recog) ~= "table" then return end
    local mod = MODS[boss.id]
    if not mod and type(boss.recog.long) == "table" then mod = MODS.generic end      -- 1.6.4: bosses with a `long` rule and no module of their own
    if not mod then return end
    local r = { boss = boss, rc = boss.recog, mod = mod, taken = { recast = {}, reraid = {} }, suppressed = {}, rows = 0, errs = 0, unread = {},
        ms = 0, maxMs = 0, timed = 0 }
    R = r
    local ok = pcall(function()
        r.raid, r.raidT, r.size = isRaid(), GetTime(), encounterSize()
        mod.init(r)
        local schools = {}
        local rc = boss.recog
        for _, k in ipairs({ "fireSchool", "frostSchool", "natureSchool" }) do
            if type(rc[k]) == "number" then schools[rc[k]] = true end
        end
        r.schools = schools
    end)
    if not ok then fail(r, "start") end
end

function ns.RecogEnd()
    local r = R
    R = nil
    if not r then return end
    if not r.dead and r.mod.finish then guarded(r, "end", r.mod.finish) end      -- R is already nil: a second call finds nothing and writes nothing
    pcall(function()
        if r.clocked then ns.Rec("rule", "recog", "ms", string.format("%.3f", r.ms), string.format("%.3f", r.maxMs)) end
    end)
end

-- A trial switch was turned off or reset to its default during the encounter: what that switch took over is voided now, so no
-- prediction of recognition stays on screen or fires later. The other switch is not touched.
function ns.RecogTrialOff(trial)
    local r = R
    if not r or not r.taken[trial] then return end
    pcall(function()
        local n = 0
        for key in pairs(r.taken[trial]) do
            n = n + 1
            pcall(ns.TimelineVoid, r.boss, key)
            r.suppressed[key] = true
            r.taken[trial][key] = nil
        end
        if n > 0 then row(r, "trial_off", trial, n) end
    end)
end

function ns.RecogStatus()
    local r = R
    if not r then return nil end
    return { dead = r.dead == true, rows = r.rows }
end

-- ---------------------------------------------------------------------------------------------
-- Events. The first lines of every handler are cheap tests; nothing is allocated for an event that has no rule here.

ns.On("UNIT_COMBAT", function(_, unit, action, _, _, school)
    local r = R
    if not r or r.dead then return end
    local fn = r.mod.combat
    if not fn then return end
    if isSecret(action) then guarded(r, "UNIT_COMBAT", unreadable, "UNIT_COMBAT"); return end
    if action ~= "WOUND" then return end
    if isSecret(school) then guarded(r, "UNIT_COMBAT", unreadable, "UNIT_COMBAT"); return end
    if type(school) ~= "number" or not r.schools[school] then return end
    guarded(r, "UNIT_COMBAT", fn, unit, school)
end)

ns.On("NAME_PLATE_UNIT_ADDED", function(_, unit)
    local r = R
    if not r or r.dead then return end
    local fn = r.mod.plate
    if fn then guarded(r, "NAME_PLATE_UNIT_ADDED", fn, unit) end
end)

ns.On("NAME_PLATE_UNIT_REMOVED", function(_, unit)
    local r = R
    if not r or r.dead then return end
    local fn = r.mod.tokenGone
    if not fn or isSecret(unit) or type(unit) ~= "string" then return end
    guarded(r, "NAME_PLATE_UNIT_REMOVED", fn, unit)
end)

ns.On("PLAYER_TARGET_CHANGED", function()
    local r = R
    if not r or r.dead then return end
    local fn = r.mod.tokenGone
    if fn then guarded(r, "PLAYER_TARGET_CHANGED", fn, "target") end
end)

ns.On("PLAYER_FOCUS_CHANGED", function()
    local r = R
    if not r or r.dead then return end
    local fn = r.mod.tokenGone
    if fn then guarded(r, "PLAYER_FOCUS_CHANGED", fn, "focus") end
end)

ns.On("UNIT_TARGETABLE_CHANGED", function(_, unit)
    local r = R
    if not r or r.dead then return end
    local fn = r.mod.targetable
    if fn then guarded(r, "UNIT_TARGETABLE_CHANGED", fn, unit) end
end)

ns.On("GROUP_ROSTER_UPDATE", function()
    local r = R
    if not r or r.dead then return end
    pcall(function() r.raid, r.raidT = isRaid(), nil end)
end)

local _, ns = ...

-- 1.6.6 in-fight recognition of the Barrow Deeps (map 3052), moved out of Recog.lua: one module for each encounter with a rule of its own (3488 uses the
-- generic rules). What a module may do, the two trial switches and the rolling tables (q...) are described in Recog.lua. All numbers of an encounter live in
-- boss.recog (Data/Deeps.lua). Nothing protected is read, compared, stored or used as a key; no name, no spell id and no damage amount is looked at.

local lib, MODS = ns.RecogLib, ns.RecogMods
local isSecret, query, memberOf, unreadable, bossLevel = lib.isSecret, lib.query, lib.memberOf, lib.unreadable, lib.bossLevel
local emit, note, after, later = lib.emit, lib.note, lib.after, lib.later
local qGet, qSorted, qAdvance, qAppend, qSubmit, qClear = lib.qGet, lib.qSorted, lib.qAdvance, lib.qAppend, lib.qSubmit, lib.qClear
local candStart, candEnd, isCastEvent = lib.candStart, lib.candEnd, lib.isCastEvent
local EPS, STOP_GRACE, DEF_MIN_DUR, FIND = 1e-6, 0.2, 0.5, 3.0

local function within(v, b) return v >= b[1] - EPS and v <= b[2] + EPS end

-- The windows of a new phase take the place of every older round up to the end of the last new one; later rounds of the old table stay behind them.
local REPLACE = { adopt = true }

-- A cast of the boss on one clock (st.c). Returns the candidate and "start" for a new cast, or the candidate, "done" and its duration for a success.
local function castStep(r, short, unit, guid)
    local st, now = r.s, GetTime()
    if short == "START" then
        local c, new = candStart(r, st, guid, unit, now)
        if new then return c, "start" end
        return nil
    end
    local c0 = st.c
    -- an instant ability of the same unit brings a success as well: the cast that runs stays
    if short == "SUCCEEDED" and c0 and now - c0.t < (r.rc.minDur or DEF_MIN_DUR) and (guid == nil or c0.guid == nil) then return nil end
    local c = candEnd(st, short, guid, unit, now, true)
    if c and short == "SUCCEEDED" then return c, "done", now - c.t end
    return nil
end

-- A token that no longer points at the unit leaves the candidate; the candidate ends when no token is left.
local function candGone(r, unit)
    local c = r.s.c
    if c and c.units[unit] then
        c.units[unit] = nil
        if next(c.units) == nil then r.s.c = nil end
    end
end

-- Casts of several hostile units at once, one candidate for each token: st.tok[unit] = { t, s, guid, alt }. A second START on the token while the first is
-- younger than `keep` seconds may be a repeat: the first one counts and the later one is kept as `alt`.
local function tokenStart(r, unit, guid, keep)
    local st, now = r.s, GetTime()
    local c = st.tok[unit]
    if c and now - c.t < keep and (guid == nil or c.guid == nil or guid == c.guid) then
        if now - c.t >= STOP_GRACE then c.alt = { t = now, s = ns.Now() } end
        return nil
    end
    c = { t = now, s = ns.Now(), guid = guid }
    st.tok[unit] = c
    return c
end

local function tokenOK(unit)
    return unit == "target" or unit == "focus" or unit:find("^nameplate%d+$") ~= nil
end

-- ---------------------------------------------------------------------------------------------
-- 3484 Amethrax. The long casts (Attunement, Expulsion) have the same duration and are told apart by their clocks; the two short ones by duration. A named long
-- cast plans the whole remaining fight of the five keys (the clocks of both long casts plus the measured offsets); a named short one corrects the next of its period.

local R3484 = { name = "3484", trial = "recast" }
local mod3484 = {}

function mod3484.init(r)
    local rc = r.rc
    r.s = { c = nil, A = { lo = rc.attuneFirst[1], hi = rc.attuneFirst[2] }, E = { lo = rc.expulsionFirst[1], hi = rc.expulsionFirst[2] } }      -- windows of the next start
end

-- A clock whose window is over (upper edge plus the slack plus the longest cast: a cast that began inside it can still succeed and be named until then) moves one
-- round on. The tables stay: they hold the rest of the fight already.
local function tick3484(r, now)
    local rc, st = r.rc, r.s
    for _, c in ipairs({ { st.A, rc.attuneGap }, { st.E, rc.expulsionGap } }) do
        while now > c[1].hi + rc.slack + rc.bands.long[2] + EPS do c[1].lo, c[1].hi = c[1].lo + c[2][1], c[1].hi + c[2][2] end
    end
end

-- Windows of the next starts of a clock: the next one and `periods` - 1 more.
local function clockWindows(clk, gap, n)
    local out = {}
    for k = 0, n - 1 do out[#out + 1] = { clk.lo + gap[1] * k, clk.hi + gap[2] * k } end
    return out
end

local function submit3484(r, key, verdict, s, list)
    table.sort(list, function(a, b) return a[1] < b[1] end)
    local offs = {}
    for i, w in ipairs(list) do offs[i] = { w[1] - s, w[2] - s } end
    r.s.nph = (r.s.nph or 0) + 1
    qAppend(r, R3484, key, verdict, "p" .. r.s.nph, s, offs, REPLACE)
end

local function long3484(r, s)
    local rc, st = r.rc, r.s
    tick3484(r, ns.Now())
    local A, E = st.A, st.E
    local inA, inE = within(s, { A.lo - rc.slack, A.hi + rc.slack }), within(s, { E.lo - rc.slack, E.hi + rc.slack })
    if inA == inE then note(r, R3484, "long", "unknown", s); return end
    local clk, gap = E, rc.expulsionGap
    if inA then clk, gap = A, rc.attuneGap end
    clk.lo, clk.hi = s + gap[1], s + gap[2]
    local att, exp = clockWindows(A, rc.attuneGap, rc.periods), clockWindows(E, rc.expulsionGap, rc.periods)
    submit3484(r, "attune", inA and "named" or "clock", s, att)
    submit3484(r, "expulsion", inA and "clock" or "named", s, exp)
    if inA then table.insert(att, 1, { s, s }) else table.insert(exp, 1, { s, s }) end
    local breaker, geode, shards = {}, {}, {}
    for _, a in ipairs(att) do
        local stop                  -- the next Expulsion after this Attunement: a Breaker that cannot start before it does not come
        for _, x in ipairs(exp) do if x[1] > a[1] and (not stop or x[1] < stop) then stop = x[1] end end
        for _, o in ipairs(rc.breakerAfter) do
            local e, l = a[1] + o[1], a[2] + o[2]
            if not stop then breaker[#breaker + 1] = { e, l }
            elseif e + rc.breakerPad < stop then breaker[#breaker + 1] = { e, math.min(l, stop) } end
        end
        shards[#shards + 1] = { a[1] + rc.shardsAfter[1], a[2] + rc.shardsAfter[2] }
    end
    for _, x in ipairs(exp) do
        for _, o in ipairs(rc.geodeAfter) do geode[#geode + 1] = { x[1] + o[1], x[2] + o[2] } end
        shards[#shards + 1] = { x[1] + rc.shardsAfter[1], x[2] + rc.shardsAfter[2] }
    end
    submit3484(r, "breaker", inA and "attune" or "expulsion", s, breaker)
    submit3484(r, "geode", inA and "attune" or "expulsion", s, geode)
    submit3484(r, "shards", inA and "attune" or "expulsion", s, shards)
end

-- A Breaker or a Geode Pulse started at s: its round is over, the next round of the same period (one that can be `gap` later) is corrected.
local function short3484(r, key, s, gap)
    local rc, st = r.rc, r.s
    tick3484(r, ns.Now())
    local q = qGet(r, key)
    local keep, hit = {}, false
    for _, it in ipairs(qSorted(q)) do
        if it.e - FIND > s then keep[#keep + 1] = it
        elseif it.l + FIND >= s then hit = true end
    end
    if not hit then note(r, R3484, key, "implausible", s); return end
    q.items = keep
    local nx = keep[1]
    local e, l = s + gap[1], s + gap[2]
    if nx and nx.e < l + FIND and nx.l > e - FIND then
        local stop = key == "breaker" and st.E.lo or nil
        if stop and e + rc.breakerPad >= stop then table.remove(keep, 1)
        else nx.e, nx.l, nx.cal, nx.calL = e, stop and math.min(l, stop) or l, true, stop and math.min(l, stop) or l end
    end
    qSubmit(r, R3484, key, "named", s)
end

function mod3484.cast(r, short, unit, guid, hostile, level)
    if not isCastEvent(short) or not bossLevel(r, short, hostile, level) then return end
    local c, what, d = castStep(r, short, unit, guid)
    if what ~= "done" then return end
    local rc = r.rc
    if d >= rc.bands.long[1] and d < rc.bands.long[2] then long3484(r, c.s)
    elseif d >= rc.bands.breaker[1] and d < rc.bands.breaker[2] then short3484(r, "breaker", c.s, rc.breakerGap)
    elseif d >= rc.bands.geode[1] and d < rc.bands.geode[2] then short3484(r, "geode", c.s, rc.geodeGap) end
end
mod3484.tokenGone = candGone
MODS[3484] = mod3484

-- ---------------------------------------------------------------------------------------------
-- 3491 Chillhowl. Frigid Squall is the only channel of the boss: it is recognised at once (a prompt), and when its start can be trusted as an anchor every other
-- table is counted from it. A cast that still runs after snowAt seconds is Snowlder Toss (a prompt).

local R3491 = { name = "3491", trial = "recast" }
local mod3491 = {}

function mod3491.init(r)
    r.s = { c = nil, lastRecog = nil, unsure = nil, lastBossCast = nil, anchor = nil, nsq = 0, lastSnow = nil }
    -- 1.6.5: Rime Slam is never cast from the next Frigid Squall to noCast seconds after it (the zone is cut out of the whole table of the key)
    r.forbid.rime = function(rr)
        local st, rc = rr.s, rr.rc
        if st.anchor == nil then return nil end
        return { { st.anchor + rc.squallGap[1], st.anchor + rc.squallGap[2] + rc.noCast } }
    end
end

local function squall3491(r, t)
    local rc, st = r.rc, r.s
    emit(r, R3491, "squall", "channel", nil, "live", t)
    local g, why = rc.squallGap, nil
    if st.anchor == nil then
        -- the start may be a repeat sent while the channel runs: trust it only when the boss was seen casting just before
        if st.lastBossCast == nil or t - st.lastBossCast > rc.visWindow then why = "novis" end
    else
        why = "inconsistent"
        for k = 1, rc.kMax do if within(t - st.anchor, { g[1] * k - rc.slack, g[2] * k + rc.slack }) then why = nil; break end end
    end
    -- a start that cannot be trusted moves nothing: the tables that are there stay (1.6.6; they were voided before)
    st.unsure = why and t or nil
    if why then st.anchor = nil; note(r, R3491, "squall", "anchor_rejected|" .. why, t); return end
    st.anchor = t
    st.nsq = st.nsq + 1
    local ph = "sq" .. st.nsq
    qAppend(r, R3491, "rime", "squall", ph, t, rc.rimeAfter, REPLACE)
    qAppend(r, R3491, "stalagmite", "squall", ph, t, rc.stalagmiteAfter, REPLACE)
    qAppend(r, R3491, "snowlder", "squall", ph, t, rc.snowlderAfter, REPLACE)
    local squalls, smashes = {}, { rc.smashOff }
    for k = 1, rc.kMax do
        squalls[k] = { g[1] * k, g[2] * k }
        smashes[k + 1] = { g[1] * k + rc.smashOff[1], g[2] * k + rc.smashOff[2] }
    end
    qAppend(r, R3491, "squall", "squall", ph, t, squalls, REPLACE)
    qAppend(r, R3491, "smash", "squall", ph, t, smashes, REPLACE)
end

function mod3491.cast(r, short, unit, guid, hostile, level)
    local rc, st = r.rc, r.s
    if not bossLevel(r, short, hostile, level) then return end
    local t = ns.Now()
    if isCastEvent(short) then
        local c, what, d = castStep(r, short, unit, guid)
        if what == "start" then
            after(r, c, rc.snowAt, function(rr, cc)
                local s2 = rr.s
                if s2.lastSnow ~= nil and cc.s - s2.lastSnow < rc.snowDedupe - EPS then return end
                s2.lastSnow = cc.s
                emit(rr, R3491, "snownow", "long", nil, "live", cc.s)
            end)
        elseif what == "done" and d >= rc.bands.cast1[1] and d < rc.bands.cast1[2] then
            -- the channel was seen late or does not fit: a short cast soon after it can be either of the two, so it names nothing
            if st.unsure and c.s - st.unsure < rc.smashAfter[2] + EPS then note(r, R3491, "smash", "ambiguous", c.s)
            elseif st.lastRecog and within(c.s - st.lastRecog, rc.smashAfter) then note(r, R3491, "smash", "named", c.s)
            else qAdvance(r, R3491, "rime", "named", c.s, rc.rimeGap) end
        end
    end
    if short == "CHANNEL_START" and (st.lastRecog == nil or t - st.lastRecog >= rc.dedupe - EPS) then
        st.lastRecog = t
        squall3491(r, t)
    end
    st.lastBossCast = t       -- after the decision: "seen before" means before this event
end
mod3491.tokenGone = candGone
MODS[3491] = mod3491

-- ---------------------------------------------------------------------------------------------
-- 3486 Elder Tangleclaw. Chain Lightning (the only cast of the boss body) plans the next one. Prompts: the Fire Totem from the fire damage members take, the Water
-- Totem from frost damage, the Wind Totem from its channel, Summon Totem and Totemic Resurgence from the name plates that appear together.

local R3486c = { name = "3486", trial = "recast" }
local R3486f = { name = "3486", trial = "reraid" }
local mod3486 = {}

-- Whether a prompt of the key is sure to reach the player: its recognition switch and its large text are on for this role (a voice alone can be dropped for the
-- one before it). A result that nobody sees must not hold back the prompt of the other switch.
local function speaks(r, rule, key)
    local m = r.boss.byKey[key]
    return ns.TrialOn(rule.trial) and ns.db.enabled and m ~= nil and ns.RoleOK(m) and ns.MechOn(r.boss, m, "text") or false
end

function mod3486.init(r)
    r.s = { lastChain = nil, lastFire = nil, lastPrompt = nil, lastWater = nil, waterPrompt = nil, lastWind = nil, windPrompt = nil,
        plates = {}, lost = {}, grp = nil, lastGroup = nil, lastTotem = nil, res = nil, resAt = nil }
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
        -- 1.6.5: the rolling table: this cast is a round of the fixed table or follows the one before; the next two rounds are projected, the rest stays
        qAdvance(r, R3486c, "chain", "cast", t, rc.chainGap, { free = true, maxFirst = rc.maxWidth, maxW = rc.maxWidth })
    elseif short == "CHANNEL_START" then
        if st.lastWind ~= nil and t - st.lastWind < rc.windDedupe - EPS then return end
        st.lastWind = t
        if st.windPrompt ~= nil and t - st.windPrompt < rc.windPrompt - EPS then return end
        st.windPrompt = t
        emit(r, R3486c, "windtotem", "channel", nil, "live", t)
    end
end

-- A prompt from damage, in the 10 player instance only.
local function sized(r, key, verdict, t)
    if r.size == nil then note(r, R3486f, key, "size_unreadable", t)
    elseif r.size ~= r.rc.fireSize then note(r, R3486f, key, "size_" .. tostring(r.size), t)
    else emit(r, R3486f, key, verdict, nil, "live", t) end
end

function mod3486.combat(r, unit, school)
    local rc, st = r.rc, r.s
    if memberOf(r, unit, GetTime()) == nil then return end
    local t = ns.Now()
    if school == rc.fireSchool then
        local gapOK = st.lastFire == nil or t - st.lastFire >= rc.fireDedupe - EPS
        st.lastFire = t
        if gapOK and (st.lastPrompt == nil or t - st.lastPrompt >= rc.firePrompt - EPS) then
            st.lastPrompt = t
            sized(r, "firetotem", "fire", t)
        end
    elseif school == rc.frostSchool then
        local gapOK = st.lastWater == nil or t - st.lastWater >= rc.waterGap - EPS
        st.lastWater = t
        if gapOK and (st.waterPrompt == nil or t - st.waterPrompt >= rc.waterPrompt - EPS) then
            st.waterPrompt = t
            sized(r, "watertotem", "frost", t)
        end
    end
end

-- The plates of a group are counted plateSettle seconds after the first one. Plates that were taken away just before (a turn of the camera) are not new.
local function settle3486(r, g)
    local rc, st = r.rc, r.s
    local n = g.n - g.lost
    if n < 2 then return end
    local second = st.lastGroup ~= nil and g.t - st.lastGroup <= rc.resSecond + EPS
    st.lastGroup = g.t
    -- a second group counts only while enough plates stand together: two plates that left for a while and come back are no new totems
    local strong = n >= rc.resNeed
    if second and not strong then
        local stand = 0
        for _ in pairs(st.plates) do stand = stand + 1 end
        second = stand >= rc.resNeed
    end
    if (strong or second) and g.t >= rc.resFrom - EPS then
        -- worked out from two groups: three or more plates at once, later, are still prompted
        if st.res == "strong" or (st.res and not strong) or (st.res and g.t - st.resAt <= rc.resSecond) then note(r, R3486c, "resurgence", "again", g.t); return end
        st.res, st.resAt, st.lastTotem = strong and "strong" or "second", g.t, g.t
        if speaks(r, R3486c, "resurgence") then st.lastPrompt = g.t end        -- the sentence names the Fire Totem: no prompt of its own right after it
        emit(r, R3486c, "resurgence", "plates", nil, "live", g.t)
    elseif st.lastTotem == nil or g.t - st.lastTotem >= rc.totemDedupe - EPS then
        st.lastTotem = g.t
        if speaks(r, R3486c, "totemnow") then st.lastPrompt = g.t end
        emit(r, R3486c, "totemnow", "plates", nil, "live", g.t)
    end
end

function mod3486.plate(r, unit)
    local rc, st = r.rc, r.s
    if isSecret(unit) or type(unit) ~= "string" then unreadable(r, "NAME_PLATE_UNIT_ADDED"); return end
    local hostile = query(UnitCanAttack, "player", unit)
    local level = query(UnitLevel, unit)
    local fighting = query(UnitAffectingCombat, unit)
    st.plates[unit] = nil
    if hostile == nil or type(level) ~= "number" or fighting == nil then unreadable(r, "NAME_PLATE_UNIT_ADDED"); return end
    if hostile ~= true or level == -1 or fighting ~= false then return end
    local t = ns.Now()
    st.plates[unit] = true
    local g = st.grp
    if g and t - g.t <= rc.plateWindow + EPS then
        if not g.seen[unit] then g.seen[unit] = true; g.n = g.n + 1 end
        return
    end
    local lost = 0
    for _, x in ipairs(st.lost) do if t - x <= rc.plateLost + EPS then lost = lost + 1 end end
    st.lost = {}
    g = { t = t, n = 1, seen = { [unit] = true }, lost = lost }
    st.grp = g
    later(r, rc.plateSettle, function(rr) settle3486(rr, g) end)
end

function mod3486.tokenGone(r, unit)
    local st = r.s
    if st.plates[unit] then st.plates[unit] = nil; st.lost[#st.lost + 1] = ns.Now() end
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
    qAdvance(r, R3483, "flood", "hit", h - rc.floodCast, rc.floodNext)
end
MODS[3483] = mod3483

-- ---------------------------------------------------------------------------------------------
-- 3489 Khalith the Dreadspinner. Paired per unit token (nameplateN, target, focus); a token that changes its unit drops its candidate. Dreadful Pierce is named by
-- its duration and rolls its table (the same cast seen on another token counts once); Fixate is a cast of about one second that turns into a channel of the same
-- unit; Coiled Gallows is the only cast of 4 seconds (a prompt).

local R3489 = { name = "3489", trial = "recast" }
local mod3489 = {}

function mod3489.init(r) r.s = { tok = {}, fix = {}, lastPierce = nil, lastFix = nil, lastGallows = nil } end

local function duration(c, now, b)
    if within(now - c.t, b) then return c.s end
    if c.alt and within(now - c.alt.t, b) then return c.alt.s end
end

function mod3489.cast(r, short, unit, guid, hostile, level)
    local rc, st = r.rc, r.s
    if not isCastEvent(short) and short ~= "CHANNEL_START" then return end
    if not tokenOK(unit) then return end
    if hostile == nil then unreadable(r, short); return end
    if hostile ~= true then return end
    local now = GetTime()
    if short == "START" then tokenStart(r, unit, guid, rc.gallowsDur[2] + DEF_MIN_DUR); return end
    local c = st.tok[unit]
    if short == "CHANNEL_START" then
        local f = st.fix[unit]
        local s = c and duration(c, now, rc.fixateDur) or f and now - f.t <= 0.3 and f.s or nil
        st.tok[unit], st.fix[unit] = nil, nil
        if s and (st.lastFix == nil or math.abs(s - st.lastFix) >= rc.fixateDedupe - EPS) then
            st.lastFix = s
            qAdvance(r, R3489, "fixate", "channel", s, rc.fixateGap)
        end
        return
    end
    if not c then return end
    if short == "SUCCEEDED" then
        if guid ~= nil and c.guid ~= nil and guid ~= c.guid then return end
        if now - c.t < (rc.minDur or DEF_MIN_DUR) then return end
        st.tok[unit] = nil
        local s = duration(c, now, rc.fixateDur)
        if s then st.fix[unit] = { s = s, t = now } end
        s = duration(c, now, rc.pierceDur)
        if s then
            if st.lastPierce ~= nil and math.abs(s - st.lastPierce) < rc.pierceDedupe - EPS then note(r, R3489, "pierce", "dup", s)
            else
                st.lastPierce = s
                qAdvance(r, R3489, "pierce", "cast", s, rc.pierceGap)
            end
            return
        end
        s = duration(c, now, rc.gallowsDur)
        if s and (st.lastGallows == nil or s - st.lastGallows >= rc.gallowsDedupe - EPS) then
            st.lastGallows = s
            emit(r, R3489, "gallows", "cast", nil, "live", s)
        end
    elseif now - c.t >= STOP_GRACE then
        st.tok[unit] = nil
    end
end

function mod3489.tokenGone(r, unit)
    r.s.tok[unit], r.s.fix[unit] = nil, nil
end
MODS[3489] = mod3489

-- ---------------------------------------------------------------------------------------------
-- 3485 Torment of the Sayaad. Both bosses cast Passion Nova (2.0 s) and Ravish (start and success at once) on a clock of their own. A boss is told by its name plate:
-- the plate that was seen casting a key keeps its slot until the plate goes; without one the slot follows from the time (the last cast, then the nearer window).

local R3485 = { name = "3485", trial = "recast" }
local mod3485 = {}

function mod3485.init(r)
    r.s = { tok = {}, nova = { last = {}, map = {}, seen = {} }, ravish = { last = {}, map = {}, seen = {} } }
end

local function slotOf(r, key, K, s)
    local free = {}
    for i = 1, 2 do if K.last[i] == nil or s - K.last[i] >= r.rc.slotMin[key] - EPS then free[#free + 1] = i end end
    if #free < 2 then return free[1] end
    if K.last[1] == nil and K.last[2] == nil then return 1 end
    -- both are possible: a slot that belongs to another plate on the screen is the other boss, then the nearer window
    for _, i in pairs(K.map) do return 3 - i end
    local best, bd
    for i, name in ipairs({ key, key .. "2" }) do
        for _, it in ipairs(qGet(r, name).items) do
            local d = math.abs(s - (it.e + it.l) / 2)
            if not bd or d < bd then best, bd = i, d end
        end
    end
    return best or 1
end

local LATE3485 = 1.0      -- engineering: a name plate reports a cast at most this long after target or focus did

-- The same cast: the same readable cast id, or (when one of the two has none) target or focus next to a name plate within joinWindow. Two name plates
-- without readable ids are two casts.
local function same3485(r, x, plate, s, guid)
    if guid ~= nil and x.guid ~= nil then return guid == x.guid and math.abs(x.s - s) <= LATE3485 end
    return (not plate or not x.plate) and math.abs(x.s - s) <= r.rc.joinWindow + EPS
end

local function count3485(r, key, unit, plate, s, guid)
    local K = r.s[key]
    for _, x in ipairs(K.seen) do
        if same3485(r, x, plate, s, guid) and (not plate or K.map[unit] == nil or K.map[unit] == x.slot or guid ~= nil and guid == x.guid) then
            if plate and K.map[unit] == nil then      -- counted on target first: the plate belongs to that boss
                for u, i in pairs(K.map) do if i == x.slot then K.map[u] = nil end end
                K.map[unit], x.plate = x.slot, true
            end
            return
        end
    end
    local slot = plate and K.map[unit] or slotOf(r, key, K, s)
    if slot == nil then note(r, R3485, key, "noslot", s); return end
    if K.last[slot] ~= nil and s - K.last[slot] < r.rc.slotMin[key] - EPS then note(r, R3485, key, "early", s); return end
    K.last[slot] = s
    K.seen = { { s = s, slot = slot, plate = plate, guid = guid }, K.seen[1] }
    if plate then
        for u, i in pairs(K.map) do if i == slot then K.map[u] = nil end end
        K.map[unit] = slot
    end
    local name = slot == 1 and key or key .. "2"
    qAdvance(r, R3485, name, "cast", s, r.rc[name .. "Gap"])
end

-- A cast seen on target or focus waits until a name plate had the time to report it: only the plate tells which boss it is.
local function hit3485(r, key, unit, s, guid)
    if unit:find("^nameplate") then count3485(r, key, unit, true, s, guid)
    else later(r, LATE3485 + 0.05, function(rr) count3485(rr, key, unit, false, s, guid) end) end
end

function mod3485.cast(r, short, unit, guid, hostile, level)
    local rc, st = r.rc, r.s
    if not isCastEvent(short) or not tokenOK(unit) or not bossLevel(r, short, hostile, level) then return end
    if short == "START" then tokenStart(r, unit, guid, rc.novaDur[2] + DEF_MIN_DUR); return end
    local c, now = st.tok[unit], GetTime()
    if not c then return end
    if short == "SUCCEEDED" then
        if guid ~= nil and c.guid ~= nil and guid ~= c.guid then return end
        local nova, ravish = duration(c, now, rc.novaDur), duration(c, now, rc.ravishDur)
        if not nova and not ravish then return end
        st.tok[unit] = nil
        local id = guid or c.guid
        if nova then hit3485(r, "nova", unit, nova, id) else hit3485(r, "ravish", unit, ravish, id) end
    elseif now - c.t >= STOP_GRACE then
        st.tok[unit] = nil
    end
end

function mod3485.tokenGone(r, unit)
    local st = r.s
    st.tok[unit], st.nova.map[unit], st.ravish.map[unit] = nil, nil, nil
end
MODS[3485] = mod3485

-- ---------------------------------------------------------------------------------------------
-- 3487 Del'lynar Songwood. Arcane Orb is named by its duration; the time since the orb before says whether it is the first or the second of a pair, and every
-- table is counted from it by offset. When that cannot be told only the orb is planned (both windows, bar only); the other tables stay.

local R3487 = { name = "3487", trial = "recast" }
local mod3487 = {}

function mod3487.init(r) r.s = { c = nil, last = nil, kind = "pull", n = 0 } end

function mod3487.cast(r, short, unit, guid, hostile, level)
    local rc, st = r.rc, r.s
    if not isCastEvent(short) or not bossLevel(r, short, hostile, level) then return end
    local c, what, d = castStep(r, short, unit, guid)
    if what ~= "done" or not within(d, rc.orbDur) then return end
    local s = c.s
    if st.last ~= nil and s - st.last < rc.orbDedupe - EPS then return end
    local dt, kind = s - (st.last or 0), nil
    for _, g in ipairs(rc.gaps) do
        if g[1] == st.kind and within(dt, { g[2], g[3] }) then kind = g[4]; break end
    end
    st.last, st.kind, st.n = s, kind or "x", st.n + 1
    local ph = "o" .. st.n
    if not kind then
        local offs = {}
        for i, o in ipairs(rc.nextUnknown) do offs[i] = { o[1], o[2], false, 0 } end
        qAppend(r, R3487, "orb", "unknown", ph, s, offs, REPLACE)
        return
    end
    for _, key in ipairs({ "orb", "advance", "tempest", "cascade" }) do qAppend(r, R3487, key, "orb" .. kind, ph, s, rc.after[kind][key], REPLACE) end
end
mod3487.tokenGone = candGone
MODS[3487] = mod3487

-- ---------------------------------------------------------------------------------------------
-- 3490 Sonya Darkhallow. Enveloping Shadows, Shadow Barrage and the Mark of the Raven of the effigies are all casts of 3.0 s. The anchor (the start of Encroaching
-- Shadows, st.A) is taken provisionally from the first such cast that can be one, and confirmed or corrected by what follows it: three more starts at the offsets of
-- the Barrages, or the first Forceful Kick (two casts of 0.5 s of one unit). A unit that was seen casting a Kick is the boss; one that casts while the name plate
-- of the boss does not, or at the offset of the first Mark of the Raven after a confirmed anchor, is an effigy.

local R3490 = { name = "3490", trial = "recast" }
local mod3490 = {}

function mod3490.init(r)
    r.s = { tok = {}, tag = {}, half = {}, seq = {}, open = {}, A = nil, conf = false, aUnit = nil, n = 0, gen = 0, lastPair = nil }
end

local function avatar3490(r, verdict)
    local rc, st = r.rc, r.s
    local w = st.conf and rc.avatarAfter or rc.avatarEarly
    if st.A + w[2] <= ns.Now() then return end
    qClear(r, R3490, "avatar", verdict, st.A)
    qAppend(r, R3490, "avatar", verdict, "a" .. st.gen .. (st.conf and "c" or "t"), st.A, { w }, REPLACE)
end

-- Everything is counted from the anchor again. pad: the anchor was worked out from a Kick and may be that much off.
local function plan3490(r, verdict, pad)
    local rc, st = r.rc, r.s
    st.gen = st.gen + 1
    local ph = "s" .. st.gen
    for _, key in ipairs({ "barrage", "kick", "knives", "raven" }) do
        local offs = {}
        for i, o in ipairs(rc.after[key]) do offs[i] = { o[1] - (pad or 0), o[2] + (pad or 0), o[3], o[4] } end
        qAppend(r, R3490, key, verdict, ph, st.A, offs, REPLACE)
    end
    local count = st.n + (st.conf and 0 or 1)
    if count < rc.phases then
        qAppend(r, R3490, "shroud", verdict, ph, st.A, { rc.shroudNext }, REPLACE)
        qClear(r, R3490, "avatar", verdict, st.A)
    else
        qClear(r, R3490, "shroud", verdict, st.A)
        avatar3490(r, verdict)
        local gen = st.gen
        later(r, math.max(0, st.A + rc.avatarCheck - ns.Now()), function(rr)
            if rr.s.gen == gen and rr.s.conf then avatar3490(rr, "confirmed") end
        end)
    end
end

local function confirm3490(r, s, verdict, pad)
    local st = r.s
    local same = st.A ~= nil and math.abs(st.A - s) < 0.05
    if same and st.conf then return end
    if not st.conf or not same then st.n = st.n + 1 end
    st.A, st.conf = s, true
    if same then
        note(r, R3490, "shroud", verdict, s)
        if st.n >= r.rc.phases then avatar3490(r, verdict) end
    else plan3490(r, verdict, pad) end
end

-- Whether two casts were seen on the same token.
local function shared(a, b)
    for u in pairs(a.units) do if b.units[u] then return true end end
    return false
end

-- One cast of 3.0 s with every token it was seen on (x.units).
local function decide3490(r, x)
    local rc, st = r.rc, r.s
    local s, d, tag, unit = x.s, st.A and x.s - st.A or nil, nil, nil
    for u in pairs(x.units) do
        if st.tag[u] == "boss" or tag == nil then tag = st.tag[u] or tag end
        if unit == nil or u:find("^nameplate") then unit = u end
    end
    local function mark(t) tag = t; for u in pairs(x.units) do st.tag[u] = t end end
    if tag ~= nil then mark(tag)
    else      -- the name plate of the boss is on the screen and was not seen casting now: most likely an effigy, or the start was missed on the plate
        for u, t in pairs(st.tag) do if t == "boss" and not x.units[u] and u:find("^nameplate") then x.weak = true end end
        if st.conf and within(d, rc.raven1) then mark("effigy") end
    end
    if tag == "effigy" or x.weak then note(r, R3490, "raven", "effigy", s) end
    if tag == "effigy" then return end
    local seq = {}
    for _, y in ipairs(st.seq) do if s - y.s <= rc.seq[3][2] + 1 then seq[#seq + 1] = y end end
    seq[#seq + 1] = x
    st.seq = seq
    -- three casts at the offsets of the Barrages after a fourth: that one was Enveloping Shadows. A doubtful one needs a token that saw all four.
    local function isBoss(y) for u in pairs(y.units) do if st.tag[u] == "boss" then return true end end return false end
    local best
    for _, y in ipairs(seq) do
        if within(s - y.s, rc.seq[3]) then
            local function complete(u)      -- u = a token that saw all four, nil = any
                local one, two
                for _, z in ipairs(seq) do
                    if u == nil or z.units[u] then
                        one = one or within(z.s - y.s, rc.seq[1])
                        two = two or within(z.s - y.s, rc.seq[2])
                    end
                end
                return one and two
            end
            local found = not y.weak and complete()
            if y.weak then for u in pairs(y.units) do found = found or x.units[u] and complete(u) end end
            if found and (not best or (isBoss(y) and not isBoss(best))) then best = y end
        end
    end
    if best and not (st.conf and best.s - st.A < rc.sure) then
        if best.weak then for u in pairs(best.units) do if x.units[u] then st.tag[u] = "boss" end end end
        confirm3490(r, best.s, "sequence")
        return
    end
    -- a doubtful cast and another one on the same token at the offset of the first Barrage: an effigy never casts that fast, so the phase began with the doubtful one
    for _, y in ipairs(seq) do
        if y.weak and shared(y, x) and within(s - y.s, rc.seq[1]) and y.s >= rc.first - EPS
            and (st.A == nil or y.s - st.A >= (st.conf and rc.sure or rc.tentative) - EPS) then
            if st.A and not st.conf and st.tag[st.aUnit or ""] == "boss" then st.n = st.n + 1 end
            for u in pairs(y.units) do if x.units[u] then st.tag[u] = "boss"; unit = u end end
            st.A, st.conf, st.aUnit = y.s, false, unit
            plan3490(r, "late")
            return
        end
    end
    if x.weak then return end
    local fresh
    if not d then fresh = s >= rc.first - EPS
    elseif st.conf then fresh = d >= rc.sure - EPS
    else fresh = d >= rc.tentative - EPS or (tag == "boss" and st.aUnit ~= unit and st.tag[st.aUnit or ""] ~= "boss") end
    if not fresh then return end
    if st.A and not st.conf and st.tag[st.aUnit or ""] == "boss" then st.n = st.n + 1 end      -- the one before was cast by the boss: it counts although nothing confirmed it
    st.A, st.conf, st.aUnit = s, false, unit
    emit(r, R3490, "shroud", "long", nil, "live", s)
    plan3490(r, "tentative")
end

-- The same cast arrives once for the name plate and once for target or focus: the tokens are collected first, then the cast is judged once.
local function long3490(r, unit, c)
    local st = r.s
    for _, x in ipairs(st.open) do
        if math.abs(x.s - c.s) <= 0.05 and not (unit:find("^nameplate") and x.plate and x.plate ~= unit) then
            x.units[unit] = true
            if unit:find("^nameplate") then x.plate = unit end
            return
        end
    end
    local x = { s = c.s, units = { [unit] = true }, plate = unit:find("^nameplate") and unit or nil }
    st.open[#st.open + 1] = x
    later(r, 0.1, function(rr)
        for i, y in ipairs(rr.s.open) do if y == x then table.remove(rr.s.open, i); break end end
        if next(x.units) ~= nil then decide3490(rr, x) end
    end)
end

local function half3490(r, unit, s)
    local rc, st = r.rc, r.s
    local p = st.half[unit]
    st.half[unit] = s
    if not p or not within(s - p, rc.pair) then return end
    st.half[unit] = nil
    if st.tag[unit] ~= "boss" then st.tag[unit] = "boss" end
    if st.lastPair ~= nil and p - st.lastPair < 5.0 then return end      -- the same pair on another token
    st.lastPair = p
    local d = st.A and p - st.A or nil
    if d and not st.conf and within(d, rc.kickShift) then confirm3490(r, p - rc.kickMid, "kick", rc.shiftPad)
    elseif d and not st.conf and within(d, rc.kickOk) then confirm3490(r, st.A, "kick") end
    if d and not st.conf then note(r, R3490, "kick", "unplaced", p); return end      -- the anchor is not sure: a Kick of the phase before moves nothing
    qAdvance(r, R3490, "kick", "pair", p, d and rc.kickGap or rc.kickGap0, { rounds = 1 })
end

function mod3490.cast(r, short, unit, guid, hostile, level)
    local rc, st = r.rc, r.s
    if not isCastEvent(short) or not tokenOK(unit) or not bossLevel(r, short, hostile, level) then return end
    local now = GetTime()
    if short == "START" then
        local c = tokenStart(r, unit, guid, 3.0 + DEF_MIN_DUR)
        if c then
            later(r, rc.longAfter, function(rr)
                if rr.s.tok[unit] == c then long3490(rr, unit, c) end
            end)
        end
        return
    end
    local c = st.tok[unit]
    if not c then return end
    if short == "SUCCEEDED" then
        if guid ~= nil and c.guid ~= nil and guid ~= c.guid then return end
        local s = duration(c, now, rc.halfDur)
        if now - c.t < rc.halfDur[1] then return end
        st.tok[unit] = nil
        if s then half3490(r, unit, s) end
    elseif now - c.t >= STOP_GRACE then
        st.tok[unit] = nil
    end
end

function mod3490.tokenGone(r, unit)
    local st = r.s
    st.tok[unit], st.tag[unit], st.half[unit] = nil, nil, nil
    for _, l in ipairs({ st.seq, st.open }) do for _, y in ipairs(l) do y.units[unit] = nil end end      -- the token shows another unit from now on
    if st.aUnit == unit then st.aUnit = nil end
end
MODS[3490] = mod3490

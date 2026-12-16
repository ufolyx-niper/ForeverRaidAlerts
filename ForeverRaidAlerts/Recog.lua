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
-- 1.6.5 rolling schedule. For every key the recognition takes over it keeps the table of the windows that are still to come:
-- r.q[key] = { items, ph, rec, ... }. An item is one round { ph, n, e, l, cal, done } with the stable id ph .. ":" .. n (ph = the phase,
-- "0" is the fixed table from the pull; n counts inside the phase). e and l are the range as measured (never cut); `cal` marks a round that
-- one recognition calibrated (the next round after a recognised cast); done = { bar, text, sound } is what the timeline reported for the round
-- (ns.RecogMark). Every operation ends by handing the WHOLE remaining table to the timeline (qSubmit), so no valid round is lost to a re-plan.
--   qAdvance  a cast was recognised at s: find its round, consume it and the earlier ones, calibrate the next round and add the two after it
--   qAppend   an anchor of a new phase: windows by offset from `start`, merged round by round with the old table (by id, never by overlap)
--   qRefine   another ability corrects one round: only the range changes, what was reported stays
--   qClear    the phase is over: table, timeline and callbacks of the key are void
-- Nothing in here reads anything but times.

local ADV_MAX_W = 12.0            -- an extra round that is projected from one recognition is kept only when it is at most this wide
local ADV_FIND = 3.0              -- without an earlier recognition a cast belongs to the round whose window, widened by this much, holds it
local GUESS_PAD = 3.0             -- rounds seen in fewer than three public fights (marked guess in the data) are widened by this much on both sides

local function itemId(it) return it.ph .. ":" .. it.n end

local function qGet(r, key)
    local q = r.q[key]
    if q then return q end
    q = { items = {}, ph = "0", rec = nil }
    r.q[key] = q
    local m = r.boss.byKey[key]
    if m and m.kind == "list" and ns.ListTimes then
        local src = {}
        local full = ns.ListTimes(m)
        for i, t in ipairs(full) do src[i] = { e = t[1], l = t[2] or t[1] } end
        local now = ns.Now()
        local shown = {}
        for _, w in ipairs(ns.CutOverlaps(src)) do shown[w.src] = w end
        for i, t in ipairs(full) do
            local it = { ph = "0", n = i, e = t[1], l = t[2] or t[1], done = {} }
            local w = shown[i]
            -- what the opening schedule of the timeline has already shown is not shown again
            if (w and w[1] <= now) or (not w and it.l <= now) then it.done.bar, it.done.text, it.done.sound = true, true, true end
            q.items[#q.items + 1] = it
        end
    end
    return q
end

local function qFind(q, id)
    for _, it in ipairs(q.items) do if itemId(it) == id then return it end end
end

local function qFindN(q, ph, n)
    for _, it in ipairs(q.items) do if it.ph == ph and it.n == n then return it end end
end

local function qSorted(q)
    local list = {}
    for _, it in ipairs(q.items) do list[#list + 1] = it end
    table.sort(list, function(a, b) if a.e ~= b.e then return a.e < b.e end return a.n < b.n end)
    return list
end

-- Zones in which the key is never cast (r.forbid[key]: function(r) -> { { lo, hi } }). A window that starts inside one starts at its end;
-- one that ends inside one ends at its start; a window that holds a whole zone is kept.
local function inForbidden(zones, e, l)
    for _, z in ipairs(zones or {}) do
        if e >= z[1] - EPS and e < z[2] then e = z[2]
        elseif l > z[1] and l <= z[2] + EPS and e < z[1] then l = z[1] end
    end
    return e, l
end

-- The windows handed to the timeline: what is still to come (l later than now), cut for display, with the ids and what was done.
local function qWindows(r, key)
    local q = r.q[key]
    local now = ns.Now()
    local zones = r.forbid and r.forbid[key] and r.forbid[key](r) or nil
    local live = {}
    for _, it in ipairs(qSorted(q)) do
        if it.l > now then
            local e, l = it.e, it.l
            if zones then e, l = inForbidden(zones, e, l) end
            if l >= e and (l > e or it.l == it.e) then live[#live + 1] = { e = e, l = l, cal = it.cal, calL = it.calL, src = it } end
        end
    end
    local out = {}
    for _, w in ipairs(ns.CutOverlaps(live)) do
        local it = w.src
        local win = { w[1], w[2], id = itemId(it) }
        if it.done.text or it.done.sound or it.lowRate then win.quiet = { text = it.done.text or it.lowRate, sound = it.done.sound or it.lowRate } end
        if r.qopt[key] and r.qopt[key].nofollow then win.nofollow = true end
        out[#out + 1] = win
    end
    return out
end

local MORE_CHUNK = 4
-- The row of a submission, and the continuation rows when more than four windows go to the timeline (they stay inside the row budget).
local function qSubmit(r, rule, key, verdict, at)
    local list = qWindows(r, key)
    emit(r, rule, key, verdict, list, "plan", at)
    if #list > MORE_CHUNK then
        for i = MORE_CHUNK + 1, #list, MORE_CHUNK do
            local part = {}
            for j = i, math.min(i + MORE_CHUNK - 1, #list) do part[#part + 1] = list[j] end
            row(r, "more", key, tostring(#list), tostring(i), windowText(part))
        end
    end
    return list
end

local function mid(g) return (g[1] + g[2]) / 2 end

-- A cast of `key` was recognised with its start at s. gap = { lo, hi } start to the next start. opt: init (this recognition starts the phase:
-- it is round 1 whatever the table says), rounds (how many rounds after the next one are projected, default 2), maxW.
-- Returns the round (number) or nil when the round cannot be told (then only the time is recorded and the table is kept as it is).
local function qAdvance(r, rule, key, verdict, s, gap, opt)
    opt = opt or {}
    local q = qGet(r, key)
    local cur
    if (opt.init or #q.items == 0) and not q.rec then
        cur = 1
    elseif q.rec then
        local k = math.max(1, math.floor((s - q.rec.s) / mid(gap) + 0.5))
        cur = q.rec.n + k
    else
        local best, bd
        for _, it in ipairs(q.items) do
            if it.ph == q.ph and s >= it.e - ADV_FIND and s <= it.l + ADV_FIND then
                local d = math.abs(s - mid({ it.e, it.l }))
                if not bd or d < bd then best, bd = it, d end
            end
        end
        if best then cur = best.n end
    end
    q.last = s
    local keepAll = false
    if not cur and not opt.strict then
        local now = ns.Now()
        local fut = {}
        for _, it in ipairs(qSorted(q)) do if it.l > now then fut[#fut + 1] = it end end
        if #fut > 0 then
            -- no round of the table fits this cast: the windows that are still to come stay as they are, the next round (cast + gap) is added;
            -- when it overlaps the first of them it is merged into it
            local F
            for _, it in ipairs(fut) do
                if it.e <= s + gap[2] + 1e-9 and it.l >= s + gap[1] - 1e-9 then F = it; break end
            end
            if F then
                q.ph, cur = F.ph, F.n - 1
            else
                q.ph = fut[#fut].ph
                local mx = 0
                for _, it in ipairs(q.items) do if it.ph == q.ph and it.n > mx then mx = it.n end end
                cur, keepAll = mx, true
            end
        else
            -- nothing is left to come (or the key has no table): this cast is round 1
            q.items, q.rec, q.ph = {}, nil, "0"
            cur = 1
        end
    end
    if not cur then
        note(r, rule, key, "unplaced", s)
        return nil
    end
    if opt.maxFirst and (gap[2] - gap[1]) > opt.maxFirst + 1e-9 then
        note(r, rule, key, "toowide", s)
        return nil
    end
    q.rec = { n = cur, s = s }
    -- consume this round and the earlier ones of the phase (the ones in between were missed)
    local keep = {}
    for _, it in ipairs(q.items) do
        if keepAll or not (it.ph == q.ph and it.n <= cur) then keep[#keep + 1] = it end
    end
    q.items = keep
    local function put(n, e, l, calib, narrower)
        local old = qFindN(q, q.ph, n)
        if old then
            if narrower then
                if (l - e) < (old.l - old.e) - 1e-9 then old.e, old.l = e, l end
            elseif old.l >= e - 1e-9 and old.e <= l + 1e-9 then
                old.e, old.l = e, math.max(old.l, l)       -- the same round, overlapping: the new start, the later end
            else
                old.e, old.l = e, l
            end
            if calib then old.cal = true; old.calL = l end
        else
            q.items[#q.items + 1] = { ph = q.ph, n = n, e = e, l = l, cal = calib or nil, calL = calib and l or nil, done = {} }
        end
    end
    put(cur + 1, s + gap[1], s + gap[2], true, false)
    -- a later round of the table cannot come before the calibrated round: one that starts earlier is moved behind it (one that lies inside it is
    -- dropped), so the display never shows a sliver of it in front of the calibrated window (an early second alert for the same event)
    do
        local cal = qFindN(q, q.ph, cur + 1)
        if cal then
            local k2 = {}
            for _, it in ipairs(q.items) do
                if it ~= cal and it.ph == q.ph and it.n > cur + 1 and it.e < cal.e - 1e-9 then
                    local lim = cal.calL or cal.l      -- the calibrated end: what was merged in from the old table behind it is not protected
                    if it.l > lim + 1e-9 then it.e = lim; k2[#k2 + 1] = it end
                else
                    k2[#k2 + 1] = it
                end
            end
            q.items = k2
        end
    end
    local maxW = opt.maxW or ADV_MAX_W
    for j = 2, 1 + (opt.rounds == nil and 2 or opt.rounds) do
        local e, l = s + gap[1] * j, s + gap[2] * j
        if l - e <= maxW + 1e-9 then put(cur + j, e, l, false, true) end
    end
    qSubmit(r, rule, key, verdict, s)
    return cur
end

-- An anchor of a new phase `ph` at time `start`: offs = { { lo, hi [, guess] } } by round. opt.adopt: the table that is there holds the rounds
-- of the same phase of the fight in the same order (its round i is offs[i]); every old item is taken over by index (kept done state, new range) and
-- the old ones beyond #offs stay as the later rounds of the new phase. Without adopt the old items stay where they are and a new round is added
-- only when no old round that is still to come overlaps it ("the correspondence is not known": nothing that is valid is overwritten).
local function qAppend(r, rule, key, verdict, ph, start, offs, opt)
    opt = opt or {}
    local q = qGet(r, key)
    local now = ns.Now()
    local function win(o)
        local e, l = start + o[1], start + o[2]
        if o[3] then e, l = e - GUESS_PAD, l + GUESS_PAD end
        return e, l
    end
    if opt.adopt then
        local old, rest = {}, {}
        for _, it in ipairs(qSorted(q)) do
            if opt.adopt == true or it.ph == opt.adopt then old[#old + 1] = it else rest[#rest + 1] = it end
        end
        -- 1.6.5: an old round is the same cast as a new one only when their windows overlap (in order, one to one): then what was reported stays. An
        -- old round that fits none is over, or it lies behind the last new one and stays as a later round.
        local from, top, got, tail = 1, start, {}, {}
        for _, o in ipairs(offs) do local _, l = win(o); if l > top then top = l end end
        for _, it in ipairs(old) do
            local hit
            for i = from, #offs do
                local e, l = win(offs[i])
                if it.l >= e and it.e <= l then hit = i; break end
            end
            if hit then got[hit] = it; from = hit + 1
            elseif it.e > top then tail[#tail + 1] = it end
        end
        local nxt = rest
        for i, o in ipairs(offs) do
            local e, l = win(o)
            nxt[#nxt + 1] = { ph = ph, n = i, e = e, l = l, done = got[i] and got[i].done or {}, lowRate = (type(o[4]) == "number" and o[4] < 0.5) or nil }
        end
        for i, it in ipairs(tail) do
            it.ph, it.n, it.cal, it.calL = ph, #offs + i, nil, nil
            nxt[#nxt + 1] = it
        end
        q.items = nxt
    else
        if opt.drop then       -- the items of the earlier phases that start with this prefix are over
            local keep = {}
            for _, it in ipairs(q.items) do
                if not (it.ph:sub(1, #opt.drop) == opt.drop and it.ph ~= ph) then keep[#keep + 1] = it end
            end
            q.items = keep
        end
        for i, o in ipairs(offs) do
            local e, l = win(o)
            local it = qFindN(q, ph, i)
            if it then it.e, it.l = e, l
            else
                local clash = false
                for _, o2 in ipairs(q.items) do
                    if o2.ph ~= ph and o2.l > now and o2.e <= l and o2.l >= e then clash = true; break end
                end
                local done = {}
                for k, o2 in ipairs(opt.carry or {}) do      -- the table was replaced: a round that was announced and means the same cast is not announced again
                    if o2.l >= e and o2.e <= l then done = o2.done; table.remove(opt.carry, k); break end
                end
                if not clash then q.items[#q.items + 1] = { ph = ph, n = i, e = e, l = l, done = done, lowRate = (type(o[4]) == "number" and o[4] < 0.5) or nil } end
            end
        end
    end
    q.ph, q.rec, q.last = ph, nil, nil
    return qSubmit(r, rule, key, verdict, start)
end

-- Another ability corrects the round `id` (or, with id nil, the first round that is still to come): only the range changes.
local function qRefine(r, rule, key, verdict, id, e, l, at)
    local q = qGet(r, key)
    local now = ns.Now()
    local it
    if id then it = qFind(q, id)
    else
        for _, o in ipairs(qSorted(q)) do if o.l > now then it = o; break end end
    end
    if not it then note(r, rule, key, "norefine", at); return nil end
    it.e, it.l, it.cal, it.calL = e, l, true, l
    qSubmit(r, rule, key, verdict, at)
    return itemId(it)
end

-- A cast of the key was confirmed at s and nothing follows from it: its round (and the earlier ones) is over, the later ones stay.
local function qConsume(r, rule, key, verdict, s)
    local q = qGet(r, key)
    local keep = {}
    for _, it in ipairs(q.items) do if it.e - ADV_FIND > s then keep[#keep + 1] = it end end
    if #keep == #q.items then return end
    q.items = keep
    qSubmit(r, rule, key, verdict, s)
end

-- The phase of the key is over: table, timeline and callbacks are void.
local function qClear(r, rule, key, verdict, at)
    local q = qGet(r, key)
    q.items, q.rec, q.last, q.ph = {}, nil, nil, "0"
    emit(r, rule, key, verdict, nil, "void", at)
end

-- The rounds of the phases that start with `prefix` are taken out (their anchor was refused); the fixed table and the other phases stay.
local function qDropPhase(r, rule, key, verdict, prefix, at)
    local q = qGet(r, key)
    local keep, n = {}, 0
    for _, it in ipairs(q.items) do
        if it.ph:sub(1, #prefix) == prefix then n = n + 1 else keep[#keep + 1] = it end
    end
    if n == 0 then return end
    q.items = keep
    if q.ph:sub(1, #prefix) == prefix then q.ph, q.rec = "0", nil end
    qSubmit(r, rule, key, verdict, at)
end

-- The timeline reports that a round was shown / alerted / voiced (Timeline.lua: ns.RecogMark).
function ns.RecogMark(boss, key, id, channel)
    local r = R
    if not r or r.dead or r.boss ~= boss then return end
    local q = r.q[key]
    if not q then return end
    local it = qFind(q, id)
    if it then it.done[channel] = true end
end

-- TimelineEvent (the shape recognition of 3346) has voided every list of the boss: the remaining windows of these lists are void in the table too.
-- Nothing is submitted here; the recognition that follows (Signals.lua runs it after the shape) builds the new phase.
function ns.RecogListsCancelled(boss)
    local r = R
    if not r or r.dead or r.boss ~= boss then return end
    for _, m in ipairs(boss.mechs or {}) do
        if m.kind == "list" then
            local q = r.q[m.key]
            if q then q.items, q.rec, q.last = {}, nil, nil
            else r.q[m.key] = { items = {}, ph = "0" } end
        end
    end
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
    r.s = { lastRecog = nil, lastBossCast = nil, anchor = nil, p = newPair(), nsq = 0 }
    -- 1.6.5: Rime Slam is never cast from the next Frigid Squall to noCast seconds after it (the zone is cut out of the whole table of the key)
    r.forbid.rime = function(rr)
        local st, rc = rr.s, rr.rc
        if st.anchor == nil or not rc.noCast then return nil end
        local g = rc.squallGap
        return { { st.anchor + g[1], st.anchor + g[2] + rc.noCast } }
    end
end

local function void3491(r, t, reason)
    note(r, R3491, "squall", "anchor_rejected|" .. reason, t)
    for _, key in ipairs({ "squall", "smash", "snowlder" }) do emit(r, R3491, key, "void", nil, "void", t) end
    -- 1.6.5: what was planned from the refused anchor is out of the tables; the fixed rounds stay
    for _, key in ipairs({ "rime", "stalagmite", "snowlder" }) do qDropPhase(r, R3491, key, "anchor_rejected", "sq", t) end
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
    st.nsq = st.nsq + 1
    local ph = "sq" .. st.nsq
    -- 1.6.5: the rounds after this squall are added to the tables of the key by offset (the ones of the squall before are over)
    if rc.rimeAfter then qAppend(r, R3491, "rime", "squall", ph, t, rc.rimeAfter, { drop = "sq" }) end
    if rc.stalagmiteAfter then qAppend(r, R3491, "stalagmite", "squall", ph, t, rc.stalagmiteAfter, { drop = "sq" }) end
    if rc.snowlderAfter then qAppend(r, R3491, "snowlder", "squall", ph, t, rc.snowlderAfter, { drop = "sq" }) end
    local g = rc.squallGap
    local later = chain(t + g[1], t + g[2], g[1], g[2], 1, rc.maxWidth)
    emit(r, R3491, "squall", "plan", later, "plan", t)
    local starts = { { t, t } }
    for _, w in ipairs(later) do starts[#starts + 1] = w end
    for _, f in ipairs({ { "smash", rc.smashOff } }) do
        local list = {}
        for i, w in ipairs(starts) do list[i] = { w[1] + f[2][1], w[2] + f[2][2] } end
        emit(r, R3491, f[1], "plan", list, "plan", t)
    end
end

function mod3491.cast(r, short, unit, guid, hostile, level)
    local rc, st = r.rc, r.s
    if not bossLevel(r, short, hostile, level) then return end
    local t = ns.Now()
    -- 1.6.5: a 1.0 s cast of the boss that ends with a success is a Furious Smash (9 to 11 s after a squall start) or a Rime Slam
    if rc.bands and (short == "START" or short == "SUCCEEDED" or short == "STOP" or short == "INTERRUPTED") then
        local name, s = pairStep(r, st.p, rc, rc.bands, short, guid)
        if name == "cast1" then
            local d = st.lastRecog and (s - st.lastRecog) or nil
            if d and d >= rc.smashAfter[1] - EPS and d <= rc.smashAfter[2] + EPS then note(r, R3491, "smash", "named", s)
            else qAdvance(r, R3491, "rime", "named", s, rc.rimeGap) end
        end
    end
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
        -- 1.6.5: the rolling table: this cast is a round of the fixed table or follows the one before; the next two rounds are projected, the rest stays
        qAdvance(r, R3486c, "chain", "cast", t, rc.chainGap, { free = true, maxFirst = rc.maxWidth, maxW = rc.maxWidth })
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
    qAdvance(r, R3483, "flood", "hit", h - (rc.floodCast or 0), nx)
end
MODS[3483] = mod3483

-- ---------------------------------------------------------------------------------------------
-- 3345 Gharalis the Abyssal. Rotting Spit (long) and Boiling Scream (short) by duration. Before the first exit a spit plans the next spit; the
-- boss leaves twice (targetable changes and it cannot be attacked). 1.6.5: the first exit clears the four repeating keys and plans every round
-- of the second part from the revive window (exit + possessAfter) plus the offsets of each round (rc.revive, public fights); in that part a spit
-- and a scream are rolled on (advance). The second exit clears the four keys again and plans Piercing Wail; the recognition of casts stops there.
-- The second part is recognised from the first revive, the rounds are told by the table, see qAdvance.

local R3345 = { name = "3345", trial = "recast" }
local mod3345 = {}
local KEYS3345 = { "spit", "scream", "miasma", "bite" }

function mod3345.init(r)
    r.s = { p = newPair(), exited = 0, lastExit = nil }
end

function mod3345.cast(r, short, unit, guid, hostile, level)
    local rc, st = r.rc, r.s
    if st.exited >= 2 then return end
    if short ~= "START" and short ~= "SUCCEEDED" and short ~= "STOP" and short ~= "INTERRUPTED" then return end
    if not bossLevel(r, short, hostile, level) then return end
    local name, s = pairStep(r, st.p, rc, rc.bands, short, guid)
    if name == "spit" then
        qAdvance(r, R3345, "spit", "named", s, rc.spitGap, { maxFirst = rc.maxWidth, maxW = rc.maxWidth })
    elseif name == "scream" then
        if st.exited == 1 and rc.screamGap then qAdvance(r, R3345, "scream", "named", s, rc.screamGap, { rounds = 0 })
        else note(r, R3345, "scream", "named", s) end
    end
end

-- 1.6.4: the exits are counted. The first one clears the repeating keys, announces Kathris and plans Possession and every round of the second
-- part; the second one clears them again and plans Piercing Wail. A second event less than exitGap seconds after the one before is the same exit
-- (another unit token).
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
    st.p.has = false
    for _, k in ipairs(KEYS3345) do qClear(r, R3345, k, "exit", t) end
    if st.exited == 1 then
        emit(r, R3345, "kathris", "exit", nil, "live", t)
        local g = rc.possessAfter
        emit(r, R3345, "possess", "exit1", { { t + g[1], t + g[2] } }, "plan", t)
        for _, k in ipairs(KEYS3345) do
            local offs = {}
            for i, o in ipairs(rc.revive[k] or {}) do offs[i] = { g[1] + o[1], g[2] + o[2], o[3] } end
            qAppend(r, R3345, k, "exit1", "revive", t, offs)
        end
    else
        local g = rc.wailAfter
        emit(r, R3345, "wail", "exit2", { { t + g[1], t + g[2] } }, "plan", t)
    end
end
MODS[3345] = mod3345

-- ---------------------------------------------------------------------------------------------
-- 3344 Ancient of Decay (1.6.5). The putrefaction cycle and the spore follow-up stay as they are. Three small adds that begin a cast within
-- burst.window seconds of each other are one wave of spores: the corruption it belongs to is told by the cycle windows of Putrefaction (when it
-- cannot be told, the time is only recorded), and the rounds of Putrid Strike, Mycosis and Rotting Breath of that corruption are added by offset
-- from the first start (burst.lead seconds earlier at the lower edge). The first corruption takes over the fixed rounds of the keys by index.

local R3344 = { name = "3344", trial = "recast" }
local mod3344 = {}
local KEYS3344 = { "strike", "mycosis", "breath" }

function mod3344.init(r) r.s = { last = nil, n = 0 } end

-- 1.6.5: the boss itself channels at the start of every Putrefaction (the first channel of the boss in the records, 4 of 4 fights). The first boss
-- level CHANNEL_START (30 s dedupe over all unit tokens) plans the rounds of strike, mycosis and breath of that corruption by offset. Putrefaction
-- and the spores are not touched here: the cycle and the resync keep them.
function mod3344.cast(r, short, unit, guid, hostile, level)
    local st, rc = r.s, r.rc
    if short ~= "CHANNEL_START" then return end
    if not bossLevel(r, short, hostile, level) then return end
    local t = ns.Now()
    if st.last ~= nil and t - st.last < rc.anchorDedupe - EPS then return end
    st.last = t
    st.n = st.n + 1
    local ph = "c" .. st.n
    for _, key in ipairs(KEYS3344) do
        qAppend(r, R3344, key, "anchor", ph, t, rc.rounds[key] or {}, { adopt = (st.n == 1) and "0" or nil, drop = "c" })
    end
end

MODS[3344] = mod3344

-- ---------------------------------------------------------------------------------------------
-- 3489 Khalith the Dreadspinner: Dreadful Pierce. Paired per unit token (nameplateN, target, focus); a token that changes its unit drops its
-- candidate. 1.6.5: a success that names Pierce rolls the table (advance); the same cast seen on another token (starts less than pierceDedupe
-- apart) counts once.

local R3489 = { name = "3489", trial = "recast" }
local mod3489 = {}

function mod3489.init(r)
    r.s = { tok = {}, lastPierce = nil }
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
        if d >= rc.pierceDur[1] and d <= rc.pierceDur[2] then
            if st.lastPierce ~= nil and math.abs(c.s - st.lastPierce) < (rc.pierceDedupe or 8.0) - EPS then
                note(r, R3489, "pierce", "dup", c.s)
            else
                st.lastPierce = c.s
                qAdvance(r, R3489, "pierce", "cast", c.s, rc.pierceGap)
            end
        end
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
--   hauntAt                     Haunt: the prompt "hauntnow" now, the next Haunt is rolled on (advance), the first Shrouding Bolt that is
--                               still to come is corrected from this Haunt (refine, nothing new is made)
--   hauntAt[2] < age < tetherAt[1]   stays, nothing written
--   tetherAt                    Soul Tether: 1.6.5 every Tether starts a period: the haunt, shriek, bolt and mind of the period before are
--                               cleared (whether or not the shape recognition is on), and the rounds of the new period are added by offset
--                               (rc.tetherRounds, the public range of each round of every Tether period, not cut)
--   age > tetherAt[2]           channel_off;<age>, the candidate is dropped
-- STOP, SUCCEEDED and INTERRUPTED drop the candidate; CHANNEL_STOP is not one of them (a channel that ends is not the end of a cast).
-- A START with a candidate younger than JOIN_WINDOW is the same cast on another token; a later one replaces the candidate.

local R3346 = { name = "3346", trial = "recast" }
local mod3346 = {}
local KEYS3346 = { "haunt", "shriek", "bolt", "mind", "nexttether" }

function mod3346.init(r) r.s = { c = nil, lastHaunt = nil, lastTether = nil, tethers = 0 } end

function mod3346.cast(r, short, unit, guid, hostile, level)
    local rc, st = r.rc, r.s
    if short ~= "START" and short ~= "CHANNEL_START" and short ~= "STOP" and short ~= "SUCCEEDED" and short ~= "INTERRUPTED" then return end
    if not bossLevel(r, short, hostile, level) then return end
    local now = GetTime()
    if short == "START" then
        if st.c and (now - st.c.t < JOIN_WINDOW or (st.c.units[unit] and now - st.c.t < rc.tetherAt[2])) then      -- the same cast (see REPEAT_MAX)
            -- the repeat arrives on every token the unit has: the first of them is the alternative
            if now - st.c.t >= STOP_GRACE and not (st.c.alt and now - st.c.alt.t < JOIN_WINDOW) then st.c.alt = { t = now, s = ns.Now(), units = st.c.units } end
            st.c.units[unit] = true
            return
        end
        st.c = { t = now, s = ns.Now(), units = { [unit] = true } }
    elseif short == "CHANNEL_START" then
        local c = st.c
        if not c then return end
        local age = now - c.t
        local function fits(a) return (a >= rc.hauntAt[1] - EPS and a <= rc.hauntAt[2] + EPS) or (a >= rc.tetherAt[1] - EPS and a <= rc.tetherAt[2] + EPS) end
        if c.alt and not fits(age) and fits(now - c.alt.t) then st.c = c.alt; c = st.c; age = now - c.t end      -- the first start belongs to a cast that was given up
        if age < rc.hauntAt[1] - EPS then
            note(r, R3346, "haunt", string.format("channel_early;%.2f", age), c.s)
        elseif age <= rc.hauntAt[2] + EPS then
            st.c = nil
            if counts(st, "lastHaunt", c.s, rc.hauntDedupe) then
                emit(r, R3346, "hauntnow", "haunt", nil, "live", c.s)
                qAdvance(r, R3346, "haunt", "haunt", c.s, rc.hauntNext, { free = true, maxFirst = rc.maxWidth, maxW = rc.maxWidth })
                local b = rc.boltAfterHaunt
                if b then qRefine(r, R3346, "bolt", "haunt", nil, c.s + b[1], c.s + b[2], c.s) end
            end
        elseif age < rc.tetherAt[1] - EPS then
            return
        elseif age <= rc.tetherAt[2] + EPS then
            st.c = nil
            if counts(st, "lastTether", c.s, rc.tetherDedupe) then
                st.tethers = st.tethers + 1
                -- 1.6.5: the cast is registered first; when the shape did not confirm it the event runs from here (only with the shape switch and
                -- this one on: with the shape off nothing is triggered from here, with this one off only the rows are written)
                if ns.CastClaim(c.t) and ns.TrialOn("pattern") and ns.TrialOn("recast") then
                    row(r, "tether_event", "3346", string.format("%.3f", c.s))
                    pcall(ns.TimelineEvent, r.boss, "tether")
                end
                local ph = "t" .. st.tethers
                for _, k in ipairs(KEYS3346) do qClear(r, R3346, k, "tether", c.s) end
                for _, k in ipairs(KEYS3346) do
                    local offs = rc.tetherRounds[k]
                    if offs then qAppend(r, R3346, k, "tether", ph, c.s, offs) end
                end
                -- the next Soul Tether: 43.6 to 81.6 s after this one (the first one of the fight is the fixed table of the key)
                qAppend(r, R3346, "nexttether", "tether", ph, c.s, { rc.nextAfter })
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

-- 1.6.5: the client sends a second START while a cast of the boss is still running (7 of 7 in the fights of 2026-12-15: 0.3 to 3.3 s after the first
-- one, and the cast always ended 1.5, 2.0 or 4.0 s after the FIRST start). A start of a unit the candidate has seen, with no end event in between and
-- younger than REPEAT_MAX (the longest named boss cast is 4.2 s), is the same cast: the first start counts.
local REPEAT_MAX = 4.3

local function candStart(r, st, guid, unit, now)
    local c = st.c
    if c then
        local same
        if guid ~= nil and c.guid ~= nil then same = guid == c.guid
        else same = now - c.t < JOIN_WINDOW or (c.units[unit] == true and now - c.t < REPEAT_MAX) end
        if same then
            if now - c.t >= STOP_GRACE then c.alt = { t = now, s = ns.Now() } end      -- the later start, used only when the first one fits no named cast
            c.units[unit] = true
            return c, false
        end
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
-- ---------------------------------------------------------------------------------------------
-- The generic rules (any boss whose recog table has one of long, casts, hit, burst, emote, twin; each field is checked on its own). Four states
-- are kept apart: the candidate of a boss level cast (st.c), the small add casts (st.burst), the group damage frame (st.frame*) and the boss level
-- nameplates (st.plates). Nothing here reads a cast id, a name, a spell or a text.
--   long    a boss level cast still running `after` seconds after its start is the named ability: a prompt (`live`), plan entries from the start
--   casts   a boss level cast of a known unit that succeeds with a duration inside `dur` is the named ability at once; the candidate ends there
--           and its long timers are void. { key, dur, gap, quiet, openRounds, phase, live, once, append, clear,
--           id, between, needs }
--   hit     group members hit by one damage type in one frame: { school, need, dedupe, key, gap, live }
--   emote   ns.RecogEmote: the arrival of the boss emote line: { key, dedupe, plan }; the same key as a long rule counts once per `dedupe`
--   twin    two boss level nameplates at once inside [from, to]: once per fight: { from, to, clear, append }

local GEN = {}

function GEN.init(r)
    r.s = { c = nil, last = {}, done = {}, plates = {}, burst = {}, castLast = {}, lastHit = nil,
        frameT = nil, frameId = 0, frameN = 0, seen = {}, twinDone = false, bursts = 0 }
    r.rule = { name = tostring(r.boss.id), trial = "recast" }
    r.ruleHit = { name = tostring(r.boss.id), trial = "reraid" }
    GEN.scanPlates(r)
    local T = r.rc.twin
    if type(T) == "table" and type(T.from) == "number" and C_Timer and C_Timer.After and T.from > 0 then
        pcall(C_Timer.After, T.from, function()
            if R ~= r or r.dead then return end
            guarded(r, "timer", function(rr) rr.mod.scanPlates(rr); rr.mod.twinCheck(rr) end)
        end)
    end
end

local function genAppend(r, rule, A, verdict, s, reset)
    local carry
    if reset then      -- the whole table that is left is replaced by the one counted from this cast
        local now = ns.Now()
        carry = {}
        for _, it in ipairs(qSorted(qGet(r, A.key))) do
            if it.l > now and (it.done.text or it.done.sound) then carry[#carry + 1] = it end
        end
        qClear(r, rule, A.key, verdict, s)
    end
    qAppend(r, rule, A.key, verdict, A.phase or "g", s, A.offs, { adopt = A.adopt, drop = A.drop, carry = carry })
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
    -- 1.6.5: the rounds of a phase that this cast starts: the earlier table of the key is cleared first, then every round is planned
    for _, A in ipairs(L.reset or {}) do
        genAppend(r, r.rule, A, "long", c.s, true)
    end
end

-- between: the start times of the fight in which a cast of this length is this ability; needs: the id of a rule that was seen before in this fight.
local function castFits(st, E, s)
    if E.needs and not st.done["c:" .. E.needs] then return false end
    if not E.between then return true end
    for _, b in ipairs(E.between) do if s >= b[1] - EPS and s <= b[2] + EPS then return true end end
    return false
end

-- A cast of a known unit succeeded with the duration d: the cast that has such a duration is named at once.
local function genCasts(r, c, now, again)
    local st, rc = r.s, r.rc
    local d = now - c.t
    for _, E in ipairs(rc.casts) do
        if d >= E.dur[1] - EPS and d <= E.dur[2] + EPS and castFits(st, E, c.s) then
            c.named = E.key
            local id = "c:" .. (E.id or E.key)
            if E.once and st.done[id] then return end
            st.done[id] = true
            if E.live then emit(r, r.rule, E.live, "cast", nil, "live", c.s) end
            if E.gap then
                local q = qGet(r, E.key)
                local last = st.castLast[E.key]
                local init = false
                -- a key that was cleared (twin) or that was silent for `quiet` seconds starts its next phase with this cast
                if q.mute or (E.quiet and last ~= nil and c.s - last >= E.quiet) then
                    q.mute = nil
                    q.items, q.rec, q.ph = {}, nil, E.phase or "p3"
                    init = true
                end
                st.castLast[E.key] = c.s
                qAdvance(r, r.rule, E.key, "cast", c.s, E.gap, { init = init, rounds = (q.ph == "0") and E.openRounds or nil })
            end
            for _, k in ipairs(E.clear or {}) do qClear(r, r.rule, k, "cast", c.s) end      -- this cast ends the phase of these keys
            for _, p in ipairs(E.plan or {}) do plan1(r, r.rule, p.key, "cast", c, p.off) end
            for _, A in ipairs(E.append or {}) do
                genAppend(r, r.rule, A, "cast", c.s, A.reset)
            end
            return
        end
    end
    -- no named cast has this duration: a cast that was given up without an end event may have come first, so the later start is tried once
    if c.alt and not again then c.t, c.s = c.alt.t, c.alt.s; genCasts(r, c, now, true) end
end

local function castMin(rc)
    local m
    for _, E in ipairs(rc.casts) do if not m or E.dur[1] < m then m = E.dur[1] end end
    return m or 0
end

function GEN.cast(r, short, unit, guid, hostile, level)
    local st, rc = r.s, r.rc
    if not isCastEvent(short) then return end
    if not bossLevel(r, short, hostile, level) then return end
    local now = GetTime()
    if short == "START" then
        local c, new = candStart(r, st, guid, unit, now)
        if new then
            for _, L in ipairs(rc.long or {}) do after(r, c, L.after, function(rr, cc) genFire(rr, cc, L) end) end
        end
    else
        local c0 = st.c
        -- with unreadable ids a success earlier than any named duration is an instant ability of the same unit: the candidate stays
        if short == "SUCCEEDED" and rc.casts and c0 and (guid == nil or c0.guid == nil) and now - c0.t < castMin(rc) - EPS then return end
        local c = candEnd(st, short, guid, unit, now, rc.casts ~= nil)
        if c and short == "SUCCEEDED" and rc.casts and not c.named then genCasts(r, c, now) end
    end
end

function GEN.combat(r, unit, school)
    local st, rc = r.s, r.rc
    local H = rc.hit
    if type(H) ~= "table" or school ~= H.school then return end
    local now = GetTime()
    local idx = memberOf(r, unit, now)
    if idx == nil then return end
    if now ~= st.frameT then st.frameT = now; st.frameId = st.frameId + 1; st.frameN = 0 end
    if st.seen[idx] == st.frameId then return end
    st.seen[idx] = st.frameId
    st.frameN = st.frameN + 1
    if st.frameN ~= H.need then return end
    local h = ns.Now()
    if st.lastHit ~= nil and h - st.lastHit < (H.dedupe or 10.0) - EPS then return end
    st.lastHit = h
    if H.live then emit(r, r.ruleHit, H.live, "hit", nil, "live", h) end
    if H.gap then qAdvance(r, r.ruleHit, H.key, "hit", h, H.gap, { init = H.init }) end
end

-- ns.RecogEmote: the line arrived (nothing of it is read).
function GEN.emote(r)
    local st, E = r.s, r.rc.emote
    if type(E) ~= "table" then return end
    if st.c and st.c.named then return end                  -- a candidate that is already named (a fireball) is not a breath
    local t = ns.Now()
    local last = st.last[E.key]
    if last ~= nil and math.abs(t - last) < (E.dedupe or 30.0) - EPS then return end      -- the same cast as a long rule of the same key: once
    st.last[E.key] = t
    st.done[E.key] = true
    emit(r, r.rule, E.key, "emote", nil, "live", t)
end

-- The plates that are there already (the boss plates of the start of the fight give no NAME_PLATE_UNIT_ADDED later): every token is read once.
function GEN.scanPlates(r)
    local st = r.s
    if type(r.rc.twin) ~= "table" then return end
    for i = 1, 40 do
        local u = "nameplate" .. i
        local hostile = query(UnitCanAttack, "player", u)
        local level = query(UnitLevel, u)
        if hostile == true and level == -1 then st.plates[u] = true
        elseif hostile == false or (level ~= nil and level ~= -1) or query(UnitExists, u) == false then st.plates[u] = nil end      -- gone while its removal could not be read
    end
end

function GEN.twinCheck(r)
    local st, T = r.s, r.rc.twin
    if type(T) ~= "table" or st.twinDone then return end
    local t = ns.Now()
    if T.from and t < T.from - EPS then return end
    if T.to and t > T.to + EPS then return end
    local n = 0
    for _ in pairs(st.plates) do n = n + 1 end
    if n < 2 then return end
    st.twinDone = true       -- locked at once: the second plate exists for as little as 0.6 s, nothing is checked later
    for _, k in ipairs(T.clear or {}) do
        qClear(r, r.rule, k, "twin", t)
        qGet(r, k).mute = true
    end
    -- the second boss appears 0.8 s before the Blessing of Elune that the table rounds are counted from (measured: 0.75 and 0.91 s)
    local a = t + (T.anchorAfter or 0)
    for _, A in ipairs(T.append or {}) do genAppend(r, r.rule, A, "twin", a) end
    note(r, r.rule, "twin", "two", t)
end

function GEN.plate(r, unit)
    local st = r.s
    if type(r.rc.twin) ~= "table" then return end
    if isSecret(unit) or type(unit) ~= "string" then unreadable(r, "NAME_PLATE_UNIT_ADDED"); return end
    local hostile = query(UnitCanAttack, "player", unit)
    local level = query(UnitLevel, unit)
    if hostile == nil or level == nil then unreadable(r, "NAME_PLATE_UNIT_ADDED"); return end
    if hostile == true and level == -1 then st.plates[unit] = true else st.plates[unit] = nil end
    GEN.twinCheck(r)
end

-- A token that no longer points at the unit (plate removed, target or focus changed) leaves every set and the candidate.
function GEN.tokenGone(r, unit)
    local st = r.s
    st.plates[unit] = nil
    local c = st.c
    if c and c.units[unit] then
        c.units[unit] = nil
        if next(c.units) == nil then st.c = nil end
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

function mod3339.init(r)
    r.s = { c = nil, yells = {} }
    r.qopt.meta = { nofollow = true }          -- 1.6.5: no follow-up of a Metamorphosis window (the end of the form is a key of its own)
end

local function named3339(r, c, kind, why)
    if c.kind then return end
    local rc = r.rc
    c.kind = kind
    if kind == "boulder" then
        emit(r, R3339, "bouldernow", why, nil, "live", c.s)
        plan1(r, R3339, "boulder", why, c, rc.boulderAfterBoulder)
        plan1(r, R3339, "curse", why, c, rc.curseAfterBoulder)
    else
        emit(r, R3339, "avalanchenow", why, nil, "live", c.s)
        plan1(r, R3339, "avalanche", why, c, rc.avalancheNext)
        plan1(r, R3339, "boulder", why, c, rc.boulderAfterAvalanche)
        plan1(r, R3339, "curse", why, c, rc.curseAfterAvalanche)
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

-- 1.6.5: Prismatic Aegis is a channel of the boss (CHANNEL_START, 4 of 4 fights); the same channel arrives again on other tokens 6 to 16 s later, so
-- the first valid arrival counts and the 25 s after it are the same one (an ignored repeat does not move the start). At most two a cycle: more than 70 s
-- after the one before (or the first of the fight) is the first of the cycle and the next one is expected aegisAfter[1] later, otherwise it is the second
-- and the next one comes aegisAfter[2] later. Every recognition replaces all the windows of aegis that are still to come.
local function aegis3339(r, short, hostile, level)
    local st, rc = r.s, r.rc
    if not bossLevel(r, short, hostile, level) then return end
    local t = ns.Now()
    if st.aegisAt ~= nil and t - st.aegisAt < rc.aegisDedupe - EPS then return end
    local first = st.aegisLast == nil or t - st.aegisLast > rc.aegisCycle
    st.aegisAt, st.aegisLast = t, t
    st.aegisN = (st.aegisN or 0) + 1
    emit(r, R3339, "aegisnow", "channel", nil, "live", t)
    local offs = first and { rc.aegisAfter[1], rc.aegisAfter[3] } or { rc.aegisAfter[2] }      -- some cycles have only one Aegis
    st.aegisFirst = first and t or nil
    qClear(r, R3339, "aegis", "aegisnow", t)
    qAppend(r, R3339, "aegis", first and "first" or "second", "g" .. st.aegisN, t, offs)
end

function mod3339.cast(r, short, unit, guid, hostile, level)
    local st, rc = r.s, r.rc
    if short == "CHANNEL_START" then aegis3339(r, short, hostile, level); return end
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
        -- 1.6.5: a cast of the boss that ends with a success is a Fel Kindling (a 1.5 s cast) or a Metamorphosis (3.0 s) by its duration. The same
        -- candidate as the boulder and the avalanche: one that is named already is never named again, and the earlier rules go first.
        local c0 = st.c
        if short == "SUCCEEDED" and c0 and not c0.kind and rc.kindDur then
            local d = now - c0.t
            local kind
            if d >= rc.kindDur[1] - EPS and d <= rc.kindDur[2] + EPS then kind = "kindling"
            elseif d >= rc.metaDur[1] - EPS and d <= rc.metaDur[2] + EPS then kind = "meta" end
            if kind then
                local c = candEnd(st, short, guid, unit, now, true)
                if c then
                    c.kind = kind
                    if kind == "kindling" then
                        -- the first Metamorphosis that is still to come comes metaAfterKindling after this cast
                        local g = rc.metaAfterKindling
                        qRefine(r, R3339, "meta", "kindling", nil, c.s + g[1], c.s + g[2], c.s)
                        if c.s > 100 then plan1(r, R3339, "curse", "kindling", c, rc.curseAfterKindling) end      -- the first cycle has its own table
                        -- the end of that form cannot come before the latest Metamorphosis plus its offset: the round of the table before
                        -- that (it starts before the form has even begun) is moved there, so no end of the form is announced early; the
                        -- Metamorphosis itself puts it in its place from its own start
                        if st.aegisFirst then      -- a new cycle: the prediction of a second Aegis in the old one is over
                            qClear(r, R3339, "aegis", "kindling", c.s)
                            qAppend(r, R3339, "aegis", "next", "g" .. st.aegisN .. "n", st.aegisFirst, { rc.aegisAfter[3] })
                            st.aegisFirst = nil
                        end
                        local e = rc.metaEnd
                        if e then qRefine(r, R3339, "metaend", "kindling", nil, c.s + g[2] + e[1], c.s + g[2] + e[2], c.s) end
                    else
                        -- the end of this form: from the start of the cast, merged with the round of the fixed table of the end
                        local g = rc.metaEnd
                        qRefine(r, R3339, "metaend", "meta", nil, c.s + g[1], c.s + g[2], c.s)
                        qConsume(r, R3339, "meta", "meta", c.s)      -- the form has begun: its own bar is over
                    end
                    return
                end
            end
        end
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
    local mw = {}
    for i, w in ipairs(rc.moonfire) do mw[i] = { c.s + w[1], c.s + w[2] } end
    emit(r, R3342, "moonfire", "anchor", mw, "plan", c.s)
    for _, k in ipairs(rc.voidAfterAnchor or {}) do
        if r.boss.byKey and r.boss.byKey[k] then emit(r, R3342, k, "anchor_void", nil, "void", c.s) end
    end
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

-- Called by Signals.lua when the emote line of the boss arrives: the arrival only (no text, no name). 1.6.5.
function ns.RecogEmote(boss)
    local r = R
    if not r or r.dead or r.boss ~= boss then return end
    local fn = r.mod.emote
    if not fn then return end
    guarded(r, "emote", fn)
end

-- Called when an encounter starts (after the recorder row of the session exists) and when it ends (before the recorder closes).
function ns.RecogStart(boss)
    R = nil
    if type(boss) ~= "table" or type(boss.recog) ~= "table" then return end
    local mod = MODS[boss.id]
    if not mod then       -- bosses with one of the generic rules and no module of their own
        for _, f in ipairs({ "long", "casts", "hit", "emote", "twin" }) do
            if type(boss.recog[f]) == "table" then mod = MODS.generic; break end
        end
    end
    if not mod then return end
    local r = { boss = boss, rc = boss.recog, mod = mod, taken = { recast = {}, reraid = {} }, suppressed = {}, rows = 0, errs = 0, unread = {},
        ms = 0, maxMs = 0, timed = 0, q = {}, qopt = {}, forbid = {} }
    R = r
    local ok = pcall(function()
        r.raid, r.raidT, r.size = isRaid(), GetTime(), encounterSize()
        mod.init(r)
        local schools = {}
        local rc = boss.recog
        for _, k in ipairs({ "fireSchool", "frostSchool", "natureSchool" }) do
            if type(rc[k]) == "number" then schools[rc[k]] = true end
        end
        if type(rc.hit) == "table" and type(rc.hit.school) == "number" then schools[rc.hit.school] = true end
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

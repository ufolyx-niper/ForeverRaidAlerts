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
            ns.Checked("recogError","void",ns.TimelineVoid, r.boss, key)
            set[key] = nil
        end
    end
end

-- A failure inside any entry point: one row, the recognition of this encounter stops, what it took over is voided. The cast display,
-- the bars and the recorder are not touched.
local function fail(r, where)
    r.dead = true
    r.longHold = nil
    ns.Monitor("recog","stopped")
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
local function emit(r, rule, key, verdict, windows, action, at, detail)
    local disp
    if action == nil or action == "none" or rule.trial == nil then disp = "record"
    elseif ns.TrialOn(rule.trial) then disp = "applied"
    else disp = "shadow" end
    -- Revoked queues stay suppressed until a new trusted anchor or the next pull.
    if disp == "applied" and (action == "plan" or action == "void") and r.suppressed[key] then disp = "suppressed" end
    row(r, rule.name, key, verdict, at and string.format("%.3f", at) or "-", windowText(windows), disp)
    if disp ~= "applied" then return end
    if action == "plan" then
        r.taken[rule.trial][key] = true          -- registered before the call: an error after the engine did its work still finds it
        return ns.TimelinePlan(r.boss, key, windows)
    elseif action == "void" then
        r.taken[rule.trial][key] = true
        ns.TimelineVoid(r.boss, key, detail)
    elseif action=="estimate" then
        if not r.suppressed[key] then ns.TimelineCaution(r.boss,key,at,detail) end
    elseif action == "live" then
        ns.TimelineLive(r.boss, key, detail)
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

-- 1.6.6 (recog.quietGuess, bar-only guesses): a round that is a guess (marked `true` in the data) or wider than QUIET_W shows its bar only, as in the opening
-- schedule, until a recognition has calibrated it.
local QUIET_W = 12.0
local function isQuiet(r, it)
    return not it.cal and (it.guess == true or (r.rc.quietGuess == true and it.l - it.e > QUIET_W + 1e-9))
end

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
            local it = { ph = "0", n = i, e = t[1], l = t[2] or t[1], done = {}, guess = t[3] == true or nil }
            local w = shown[i]
            -- what the opening schedule of the timeline has already shown is not shown again
            if (w and w[1] <= now) or (not w and it.l <= now) then
                it.done.bar = true
            end
            if (it.done.bar or (w and w[1] - (m.warnBefore or 0) <= now)) and not isQuiet(r, it) then
                it.done.text, it.done.sound = true, true
            end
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
        local win = { w[1], w[2], id = itemId(it), expiredAfter = it.expiredAfter, showAfter=q.showAfter }
        it.hushed = isQuiet(r, it) or nil
        local low = it.lowRate or it.hushed
        if it.done.text or it.done.sound or low then win.quiet = { text = it.done.text or low, sound = it.done.sound or low } end
        if r.qopt[key] and r.qopt[key].nofollow then win.nofollow = true end
        out[#out + 1] = win
    end
    return out
end

local MORE_CHUNK = 4
-- The row of a submission, and the continuation rows when more than four windows go to the timeline (they stay inside the row budget).
-- 1.6.6 rc.horizon: an encounter with long tables that are planned again often hands over only what starts within that many seconds; the rest follows by itself
-- refresh with a minimum five-second gap, unless the key was planned again meanwhile.
local function qSubmit(r, rule, key, verdict, at)
    local list = qWindows(r, key)
    -- A transfer belongs only to this exact submission. Later calibration,
    -- rollback or a new generation must never arm it again.
    for _, it in ipairs(r.q[key].items) do it.expiredAfter=nil end
    local hz = r.rc.horizon
    if hz~=nil and not (type(hz)=="number" and hz>60 and hz<math.huge) then
        ns.Count("recog:invalid-horizon")
        hz=nil
    end
    if hz then
        local q, now, keep = r.q[key], ns.Now(), {}
        q.hgen = (q.hgen or 0) + 1
        local gen = q.hgen
        for _, w in ipairs(list) do if w[1] <= now + hz then keep[#keep + 1] = w end end
        if #keep < #list then
            ns.RecogLib.later(r, math.max(5,hz - 60), function(rr)
                if rr.q[key] == q and q.hgen == gen then qSubmit(rr, rule, key, "later", at) end
            end)
        end
        list = keep
    end
    local applied=emit(r, rule, key, verdict, list, "plan", at)
    if #list > MORE_CHUNK then
        for i = MORE_CHUNK + 1, #list, MORE_CHUNK do
            local part = {}
            for j = i, math.min(i + MORE_CHUNK - 1, #list) do part[#part + 1] = list[j] end
            row(r, "more", key, tostring(#list), tostring(i), windowText(part))
        end
    end
    return list,applied
end

local function mid(g) return (g[1] + g[2]) / 2 end

-- A cast of `key` was recognised with its start at s. gap = { lo, hi } start to the next start. opt: init (this recognition starts the phase:
-- it is round 1 whatever the table says), rounds (how many rounds after the next one are projected, default 2), maxW.
-- Returns the round (number) or nil when the round cannot be told (then only the time is recorded and the table is kept as it is).
local function qAdvance(r, rule, key, verdict, s, gap, opt)
    if not (type(gap)=="table" and type(gap[1])=="number" and type(gap[2])=="number"
        and gap[1]>0 and gap[2]>=gap[1] and gap[2]<math.huge and s+gap[1]>s) then
        ns.Count("recog:invalid-gap")
        return nil
    end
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
            elseif not isQuiet(r, old) and old.l >= e - 1e-9 and old.e <= l + 1e-9 then
                old.e, old.l = e, math.max(old.l, l)       -- the same round, overlapping: the new start, the later end
            else
                old.e, old.l = e, l
            end
            if calib then old.cal = true; old.calL = l end
            if r.rc.quietGuess and old.e == e and old.l == l then old.guess, old.lowRate = nil, nil end      -- it has the range worked out from a recognised cast now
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
    local windows,applied=qSubmit(r, rule, key, verdict, s)
    local extra=opt.reserve
    if extra and applied then
        local epoch=r.gen.last[extra.phase]
        local phase=r.boss.byKey[extra.phase].spell
        local seen=ns.enc.phaseSeen and ns.enc.phaseSeen[phase]
        local finished=seen and seen-ns.enc.t0
        local cal=qFindN(q,q.ph,cur+1)
        local valid=epoch and finished and finished>epoch and s-finished>=extra.after-EPS
            and r.gen.reserveUntil and finished<=r.gen.reserveUntil
            and not (r.reopened and r.reopened[rule.trial] and epoch<=r.reopened[rule.trial])
        if not valid or #windows~=1 or not cal or windows[1].id~=itemId(cal) then
            pcall(ns.Monitor,key.."ReserveEvent",valid and "refused" or "noAnchor")
        else
            ns.TimelineReserve(r.boss,key,epoch,s,extra.offsets,extra.label,s+gap[1])
        end
    end
    return cur
end

-- An anchor of a new phase `ph` at time `start`: offs = { { lo, hi [, guess] } } by round. opt.adopt: the table that is there holds the rounds
-- of the same phase of the fight in the same order (its round i is offs[i]); every old item is taken over by index (kept done state, new range) and
-- the old ones beyond #offs stay as the later rounds of the new phase. Without adopt the old items stay where they are and a new round is added
-- unless it conflicts with a different future round. A narrower range for the same opening round replaces it.
local function qAppend(r, rule, key, verdict, ph, start, offs, opt)
    opt = opt or {}
    local q = qGet(r, key)
    local now = ns.Now()
    -- A fresh full-phase anchor must be explicitly declared by the rule.
    -- Do not inherit a shadow queue, its delivery flags or its tail.
    local enabledAt=r.reopened and r.reopened[rule.trial]
    if enabledAt and rule.resumeAnchor and verdict==rule.resumeAnchor
        and r.suppressed[key]==rule.trial and ns.TrialOn(rule.trial)
        and opt.adopt==true and #offs>0 and start>enabledAt and start<=now+EPS then
        q={items={},ph=ph}
        r.q[key]=q
        r.suppressed[key]=nil
        row(r,"resume",rule.trial,key)
    end
    q.showAfter=opt.showAfter
    local function win(o)
        local e, l = start + o[1], start + o[2]
        if o[3] then e, l = e - GUESS_PAD, l + GUESS_PAD end
        return e, l
    end
    -- A fixed window's third field explicitly disables speech. The same field
    -- on an offset only widens a small sample. It must not mute a new
    -- interrupt or tank warning with no later calibration path.
    local function offset(i, o, e, l, done, old)
        return { ph = ph, n = i, e = e, l = l, done = done or {},
                 guess = o.barOnly or (old and old.guess and not old.cal) or nil,
                 lowRate = (type(o[4]) == "number" and o[4] < 0.5) or nil }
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
            -- Explicit takeover is a fresh prediction. Only the delivered channels carry over.
            nxt[#nxt + 1] = offset(i, o, e, l, got[i] and got[i].done)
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
            if it then
                it.e, it.l = e, l
            else
                -- A phase anchor can narrow its own opening round. Overlap alone
                -- cannot identify a cast in another phase or a different round.
                local clash, match
                for k, old in ipairs(q.items) do
                    if old.ph ~= ph and old.l > now and old.e <= l and old.l >= e then
                        if old.ph == "0" and old.n == i and e >= old.e and l <= old.l then match = k
                        else clash = true; break end
                    end
                end
                local done, expiredAfter = {}
                for k, o2 in ipairs(opt.carry or {}) do      -- the table was replaced: a round that was announced and means the same cast is not announced again
                    if o2.l >= e and o2.e <= l then
                        done = o2.done
                        -- Keep both predictive channels quiet. Only an actual new
                        -- cast outside the raw old window can supersede the silence.
                        if opt.freshPhase and i==1 and o2.ph~=ph and o2.l<l
                            and done.textAt and done.soundAt and done.textAt<=now and done.soundAt<=now then
                            expiredAfter=o2.l
                        end
                        table.remove(opt.carry, k)
                        break
                    end
                end
                if match and not clash then
                    q.items[match] = offset(i, o, e, l, q.items[match].done, q.items[match])
                elseif not clash then
                    local nextItem=offset(i, o, e, l, done)
                    nextItem.expiredAfter=expiredAfter
                    q.items[#q.items + 1] = nextItem
                end
            end
        end
    end
    q.ph, q.rec, q.last = ph, nil, nil
    return (qSubmit(r, rule, key, verdict, start))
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
local function qConsume(r, rule, key, verdict, s, openingThrough)
    local q = qGet(r, key)
    local keep = {}
    for _, it in ipairs(q.items) do
        if it.e - ADV_FIND > s and not (openingThrough and it.ph=="0" and it.n<=openingThrough) then
            keep[#keep + 1] = it
        end
    end
    if #keep == #q.items then return end
    q.items = keep
    qSubmit(r, rule, key, verdict, s)
end

-- The phase of the key is over: table, timeline and callbacks are void.
local function qClear(r, rule, key, verdict, at, keepNotice)
    local q = qGet(r, key)
    q.items, q.rec, q.last, q.ph, q.showAfter = {}, nil, nil, "0", nil
    emit(r, rule, key, verdict, nil, "void", at, keepNotice)
end

-- The timeline reports that a round was shown / alerted / voiced (Timeline.lua: ns.RecogMark).
function ns.RecogMark(boss, key, id, channel)
    local r = R
    if not r or r.dead or r.boss ~= boss then return end
    local q = r.q[key]
    if not q then return end
    local it = qFind(q, id)
    if it and (channel == "bar" or not it.hushed) then
        it.done[channel] = true
        -- Observed channel decisions only. qGet's inferred flags have no timestamp.
        if channel == "text" then it.done.textAt = ns.Now()
        elseif channel == "sound" then it.done.soundAt = ns.Now() end
    end
end

-- TimelineEvent has voided every list of the boss: the remaining windows of these lists are void in the table too.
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
ns.RecogMods = MODS

-- ---------------------------------------------------------------------------------------------
-- 1.6.1 Hostile cast tracker. The cast tracker below is new and does not use pairStep: the five-man bosses are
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

-- ---------------------------------------------------------------------------------------------
-- 1.6.4 candidates of a boss level cast, shared by multiple recognition rules. A candidate { t, s, guid, units, fired } is made by a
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
local function after(r, c, delay, fn, state)
    ns.After(delay, function()
        if R ~= r or r.dead or (state or r.s).c ~= c then return end
        guarded(r, "timer", fn, c)
    end)
end

-- Runs fn(r) after `delay` seconds while this fight is still recognised.
local function later(r, delay, fn)
    ns.After(delay, function()
        if R ~= r or r.dead then return end
        guarded(r, "timer", fn)
    end)
end

local function plan1(r, rule, key, verdict, c, off)
    emit(r, rule, key, verdict, { { c.s + off[1], c.s + off[2] } }, "plan", c.s)
end

local FIND = 3.0
local function within(v, b) return v >= b[1] - EPS and v <= b[2] + EPS end

-- The windows of a new phase take the place of every older round up to the end of the last new one; later rounds of the old table stay behind them.
local REPLACE = { adopt = true }

-- A cast of the boss on one clock (st.c). Returns the candidate and "start" for a new cast, or the candidate, "done" and its duration for a success.
local function castStep(r, short, unit, guid, state)
    local st, now = state or r.s, GetTime()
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
local function candGone(r, unit, state)
    local st = state or r.s
    local c = st.c
    if c and c.units[unit] then
        c.units[unit] = nil
        if next(c.units) == nil then st.c = nil end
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

local function duration(c, now, b)
    if within(now - c.t, b) then return c.s end
    if c.alt and within(now - c.alt.t, b) then return c.alt.s end
end

ns.RecogLib = {
    DEF_MIN_DUR = DEF_MIN_DUR, EPS = EPS, FIND = FIND, JOIN_WINDOW = JOIN_WINDOW,
    REPLACE = REPLACE, STOP_GRACE = STOP_GRACE, after = after, bossLevel = bossLevel,
    candEnd = candEnd, candGone = candGone, candStart = candStart, castStep = castStep,
    counts = counts, duration = duration, emit = emit, finishCast = finishCast,
    friendlyToken = friendlyToken, isCastEvent = isCastEvent, isSecret = isSecret, later = later,
    memberOf = memberOf, newPair = newPair, note = note, pairStep = pairStep,
    plan1 = plan1, qAdvance = qAdvance, qAppend = qAppend, qClear = qClear,
    qConsume = qConsume, qGet = qGet, qRefine = qRefine, qSorted = qSorted,
    qSubmit = qSubmit, query = query, row = row, tokenOK = tokenOK,
    tokenStart = tokenStart, trackCast = trackCast, unreadable = unreadable, within = within,
}

-- ---------------------------------------------------------------------------------------------
do
    local lib = ns.RecogLib

    -- Only the first arrival of a cast can trigger an immediate decision.
    -- A joined token may still be needed when pairing the later success.
    function lib.startCandidate(r, st, guid, unit, now)
        local c, fresh = candStart(r, st, guid, unit, now)
        if fresh then return c end
    end

    -- No chat strings: keep a bounded history of arrival times on the same
    -- clock as the cast. A shout by itself does not establish a phase.
    function lib.rememberYell(history, t, capacity)
        history[#history+1] = t
        assert(type(capacity) == "number" and capacity >= 1 and capacity % 1 == 0)
        while #history > capacity do table.remove(history, 1) end
    end

    function lib.yellCast(history, start, before)
        for _, t in ipairs(history) do
            if within(start-t, before) then return true end
        end
        return false
    end

    -- The client can repeat START while the first cast is active. Prefer
    -- the original start unless only the alternative matches an allowed band.
    function lib.channelAge(st, now, first, second)
        local c = st.c
        if not c then return end
        local function fits(age)
            return within(age, first) or (second and within(age, second))
        end
        if c.alt and not fits(now-c.t) and fits(now-c.alt.t) then
            c = c.alt
            st.c = c
        end
        return c, now-c.t
    end

    -- A successful cast and the cast-to-channel path must share castLast.
    -- Return handled even for a duplicate to consume the paired candidate.
    function lib.channelAdvance(r, c, now, spec, dedupe)
        if not within(now-c.t, spec.dur) then return false end
        local st = r.gen
        local last = st.castLast[spec.key]
        -- Success can precede the channel. Only the channel hook is still due.
        if c.named==spec.key and last==c.s then return true,c.s end
        if last and c.s-last < dedupe then return true end
        st.castLast[spec.key] = c.s
        qAdvance(r, st.rule, spec.key, "channel", c.s, spec.gap)
        return true, c.s
    end

    -- A repeating channel can own several schedules. Adopt opening slots
    -- only once; later rounds replace only this family's phase prefix.
    function lib.channelRounds(rule, keys, prefix)
        local function init(r) r.s = { n=0 } end
        local function cast(r, short, unit, guid, hostile, level)
            if short~="CHANNEL_START" or not bossLevel(r,short,hostile,level) then return end
            local st,rc,t = r.s,r.rc,ns.Now()
            if not counts(st,"last",t,rc.anchorDedupe) then return end
            st.n=st.n+1
            for _,key in ipairs(keys) do
                qAppend(r,rule,key,"anchor",prefix..st.n,t,rc.rounds[key] or {},
                    {adopt=st.n==1 and "0" or nil,drop=prefix})
            end
        end
        return {init=init,cast=cast}
    end
end

do
    local lib = ns.RecogLib

    -- Optional event handles. A readable mismatch wins over another match.
    function lib.sameCast(c,guid,bar,unit)
        local known=c.bar
        -- A cast GUID is shared, but cast bar IDs are local to each token.
        -- An unobserved alias cannot borrow another token's bar.
        if c.bars then known=c.bars[unit] end
        if c.guid and guid and c.guid~=guid or known and bar and known~=bar then return false end
        if c.guid and guid or known and bar then return true end
    end
    -- Resolve again on each observation. Never cache the identity of a token.
    function lib.sameSource(units,u,npc)
        local id=query(ns.PublicCreature,u)
        if id then return id==npc,"sourceConflict" end
        for _,other in ipairs(units or {}) do
            if other~=u and query(ns.PublicCreature,other)==npc and query(UnitIsUnit,other,u)==true then return true end
        end
        return false,"sourceMissing"
    end
    -- The caller owns the ordered unit list and cadence. Protected and missing
    -- fields are inconclusive, so another token may still supply the percentage.
    function lib.readHP(units,npc)
        if not (CurveConstants and CurveConstants.ScaleTo100 and UnitHealthPercent) then return end
        for _,u in ipairs(units) do
            if lib.query(UnitExists,u)==true and lib.query(UnitCanAttack,"player",u)==true
                and lib.sameSource(units,u,npc) then
                local hp=lib.query(UnitHealthPercent,u,false,CurveConstants.ScaleTo100)
                if type(hp)=="number" and hp>0 and hp<=100 then return hp end
            end
        end
    end

    -- One barless, threshold-driven preparation per key. Do not replace a
    -- consumed clock or keep a deferred preparation beyond its useful window.
    function lib.prepareHealth(r,rule,key,hp,t,margin,grace)
        local st=r.s[key]
        if st.done then return end
        local m=r.boss.byKey[key]
        local clock=m.times[1][1]
        if not st.held and t>=clock then st.done=true;return end
        if not ns.TrialOn(rule.trial) or r.suppressed[key] then
            if st.held then st.done=true end
            return
        end
        if hp then
            st.missing=nil
            if hp<m.threshold then
                lib.emit(r,rule,key,"passed",nil,"void",t)
                st.done=true
                return
            end
            if hp>m.threshold+margin then
                if not st.held and t>=clock-1 then
                    lib.emit(r,rule,key,"hold",nil,"void",t)
                    st.held=true
                end
                return
            end
        elseif not st.held then
            return
        else
            st.missing=st.missing or t
            if t-st.missing<grace-lib.EPS then return end
            if t+.1>=m.lostUntil then st.done=true;return end
        end
        lib.emit(r,rule,key,hp and "prepare" or "fallback",{{t+.1,t+4.1}},"plan",t)
        st.done=true
    end

    -- Called on SUCCEEDED with already-public event fields. Only record the
    -- first eligible form in the round. This does not request text or sound.
    function lib.recordForm(r,rule,spell,unit,hostile,level,npc,window,key,span,ttl)
        local act=spell and r.rc.forms[spell]
        if not act or not ns.db.enabled or r.s.ended or hostile~=true or level and level~=-1 or not ns.TrialOn(rule.trial)
            or not lib.sameSource(r.s.sources,unit,npc) then return end
        local t=ns.Now()
        for i,w in ipairs(ns.ListTimes(r.boss.byKey[window])) do
            if t>=w[1] and t<w[1]+span and r.s.formRound~=i then
                r.s.formRound=i
                ns.enc.formAction={mech=r.boss.byKey[key],hint=r.rc.formHints[spell],act=act,expires=t+ttl,round=i}
                lib.note(r,rule,key,"form"..spell,t)
                return
            end
        end
    end

    -- Called only on UNIT_TARGETABLE_CHANGED. Unknown is not a negative.
    function lib.bossExit(unit)
        if lib.isSecret(unit) or type(unit)~="string" or lib.friendlyToken(unit) then return false end
        local level=lib.query(UnitLevel,unit)
        local attackable=lib.query(UnitCanAttack,"player",unit)
        return level==-1 and attackable==false
    end

    -- nil: unknown, false: confirmed absence, positive instance or true:
    -- confirmed harmful contact. API errors stay under the caller's ns.Checked.
    local function harmfulState(spell)
        local data=C_UnitAuras.GetPlayerAuraBySpellID(spell)
        if lib.isSecret(data) then return end
        if data==nil then
            if C_Secrets and C_Secrets.ShouldAurasBeSecret and ns.pub(C_Secrets.ShouldAurasBeSecret())==false
                and C_Secrets.ShouldSpellAuraBeSecret and ns.pub(C_Secrets.ShouldSpellAuraBeSecret(spell))==false then
                return false
            end
            return
        end
        if type(data)~="table" or not canaccesstable or ns.pub(canaccesstable(data))~=true then return end
        if ns.pub(data.spellId)~=spell or ns.pub(data.isHarmful)~=true then return end
        local id=ns.pub(data.auraInstanceID)
        return type(id)=="number" and id>0 and id or true
    end

    function lib.harmfulContact(e,spell,gap)
        local current=harmfulState(spell)
        if current==nil then return false end
        local st=e.harmfulContacts and e.harmfulContacts[spell]
        if not current then
            if st then st.instance=nil end
            return false
        end
        if not st then
            e.harmfulContacts=e.harmfulContacts or {}
            st={nextAt=0}
            e.harmfulContacts[spell]=st
        end
        local prev=st.instance
        st.instance=current
        if prev and (prev==current or prev==true or current==true) then return false end
        local now=ns.Now()
        if now<st.nextAt then return false end
        st.nextAt=now+gap
        return true
    end
end

do
    local lib = ns.RecogLib

    -- One independent counter per rule. The caller selects school, clock and
    -- post-threshold suppression. Never carry members across GetTime frames.
    function lib.frameHit(r, st, unit, need)
        local now = GetTime()
        local idx = memberOf(r, unit, now)
        if idx == nil then return false end
        if now ~= st.frameT then st.frameT = now; st.frameId = st.frameId + 1; st.frameN = 0 end
        if st.seen[idx] == st.frameId then return false end
        st.seen[idx] = st.frameId
        st.frameN = st.frameN + 1
        return st.frameN == need
    end

    -- For a per-unit candidate after START only. A matching success may still
    -- be instantaneous or belong to another ability. The caller consumes it.
    function lib.tokenFinish(st, short, unit, guid, now)
        local c = st.tok[unit]
        if not c then return end
        if short == "SUCCEEDED" then
            if guid ~= nil and c.guid ~= nil and guid ~= c.guid then return end
            return c
        elseif (short == "STOP" or short == "INTERRUPTED") and now - c.t >= STOP_GRACE then
            st.tok[unit] = nil
        end
    end

    -- Eligible boss/non-boss source and a shared dedupe across its tokens.
    -- A later prompt filter may decline without releasing this event stamp.
    function lib.sourceEvent(r, st, short, hostile, level, boss, stamp, gap)
        if hostile == nil or level == nil then unreadable(r, short); return end
        if hostile ~= true then return end
        local t = ns.Now()
        if (level == -1) ~= boss then return end
        if st[stamp] ~= nil and t - st[stamp] < gap - EPS then return end
        st[stamp] = t
        return t
    end

    -- Caller filters the plates. Count different tokens in a wave, subtract
    -- recent losses (camera turns), and let each encounter interpret the group.
    function lib.plateAdd(r, st, unit, t, rc, settle)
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
        later(r, rc.plateSettle, function(rr) settle(rr, g) end)
    end

    function lib.plateGone(st, unit)
        if st.plates[unit] then st.plates[unit] = nil; st.lost[#st.lost + 1] = ns.Now() end
    end
end

-- The generic rules (any boss whose recog table has one of long, casts, hit, emote, twin; each field is checked on its own). Four states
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
    r.gen = { c = nil, last = {}, done = {}, plates = {}, burst = {}, castLast = {}, lastHit = nil,
        frameT = nil, frameId = 0, frameN = 0, seen = {}, twinDone = false, bursts = 0 }
    r.s = r.mod.usesGeneric and {} or r.gen
    r.gen.rule = { name = tostring(r.boss.id), trial = "recast" }
    r.gen.ruleHit = { name = tostring(r.boss.id), trial = "reraid" }
    GEN.scanPlates(r,"initial")
    local T = r.rc.twin
    if type(T) == "table" and type(T.from) == "number" and T.from > 0 then
        ns.After(T.from, function()
            if R ~= r or r.dead then return end
            guarded(r, "timer", function(rr) GEN.scanPlates(rr); GEN.twinCheck(rr) end)
        end)
    end
end

local function genAppend(r, rule, A, verdict, s, reset)
    local carry
    if reset then      -- the whole table that is left is replaced by the one counted from this cast
        local now = ns.Now()
        carry = {}
        for _, it in ipairs(qSorted(qGet(r, A.key))) do
            if it.l > now and (it.done.text or it.done.sound) then
                carry[#carry + 1] = it
            end
        end
        local keepNotice=false
        for _,it in ipairs(carry) do
            for _,o in ipairs(A.offs) do
                local pad=o[3] and GUESS_PAD or 0
                if it.l>=s+o[1]-pad and it.e<=s+o[2]+pad then keepNotice=true end
            end
        end
        qClear(r, rule, A.key, verdict, s, keepNotice)
    end
    qAppend(r, rule, A.key, verdict, A.phase or "g", s, A.offs, { adopt = A.adopt, drop = A.drop, carry = carry, freshPhase = reset and A.freshPhase })
end

-- A long cast can provisionally replace several plans. A STOP is not a
-- verdict. Keep a short-lived ticket independent of the current candidate.
local function longNote(key, reason)
    pcall(ns.StudyReason,reason)
    if ns.ClockNote then pcall(ns.ClockNote,key,reason) end
end

local function longOwner(unit, spec, trace)
    if type(unit)~="string" or friendlyToken(unit) then return false end
    local hostile=query(UnitCanAttack,"player",unit)
    local player
    if hostile==true then player=query(UnitIsPlayer,unit) end
    local npc
    if player==false then npc=query(ns.PublicCreature,unit) end
    if trace and npc~=spec.npc then
        pcall(ns.StudyReason,(hostile==false or player==true or npc~=nil) and "sourceConflict" or "sourceMissing")
    end
    return npc==spec.npc
end

-- Optional, encounter-local comparisons. No queue writes or alert ownership.
do
    local lib = ns.RecogLib
    local function active(r)
        return r==R and not r.dead and ns.db.xcap~=false and ns.CompareNote
    end
    function lib.studyToken(unit)
        return tokenOK(unit) or unit:match("^boss%d+$")~=nil
    end
    -- Called after the hostile/boss-level filter. An unreadable NPC is not
    -- a different creature. Tokens alone never authorize a spell identity.
    function lib.studySource(unit,spec)
        local npc=query(ns.PublicCreature,unit)
        return lib.studyToken(unit) and query(UnitIsPlayer,unit)~=true and (not npc or npc==spec.npc)
    end
    -- Two correlated clocks from one cast. A match is NOT confirmation.
    function lib.compareClocks(spec, a, b, spell)
        if spell then return spell==spec.target and "bpublic" or "bexclude" end
        if not a or not b then return "bunknown" end
        local x,y=math.abs(a-spec.start)<=spec.jitter+EPS, math.abs(b-spec.channel)<=spec.jitter+EPS
        if x~=y then return "bconflict" end
        return x and "bmatch" or "bunknown"
    end

    -- Only one observation of the first following start. Losing the token
    -- loses continuity, even if the new unit has the same creature id.
    function lib.clockStart(r,c,unit,guid,spell)
        r.awaitChannel=nil
        local prev,spec=r.dual,r.rc.compareClocks
        if not active(r) then r.dual=nil;return end
        local owner=lib.studySource(unit,spec)
        if prev then
            local a=c.s-prev.s
            if a>spec.scan[2] or (owner and prev.unit==unit and spell==spec.source) then r.dual=nil
            elseif a>=spec.scan[1] and (not spell or spell==spec.target or spec.exclude[spell]) then
                if owner and prev.unit==unit and prev.round==r.s.tethers then
                    r.dual=nil
                    local b=c.s-prev.channel
                    local code=lib.compareClocks(spec,a,b,spell)
                    if prev.anonymous and not spell then code="banon" end
                    pcall(ns.CompareNote,spec.key,code,a,b)
                elseif not prev.unknown then
                    prev.unknown=true
                    pcall(ns.CompareNote,spec.key,"bunknown",nil,nil)
                end
            end
        end
        if owner and (not spell or spell==spec.source) then
            c.study={unit=unit,guid=guid,spell=spell}
        end
    end
    function lib.clockChannel(r,c,unit,guid,spell)
        local retry=not c
        c=c or r.awaitChannel
        if not c then return end
        r.awaitChannel,r.dual=nil,nil
        local spec,m=r.rc.compareClocks,c.study
        if not active(r) or not within(GetTime()-c.t,r.rc.tetherAt) then return end
        if m and m.unit==unit and lib.studySource(unit,spec) and (not spell or spell==spec.source) then
            local paired=m.guid and m.guid~="" and (guid==m.guid or (m.spell==spec.source and spell==spec.source))
            r.dual={unit=unit,s=c.s,channel=ns.Now(),round=r.s.tethers,startID=m.guid,channelID=guid,anonymous=not paired}
        else
            -- An unrelated first channel can consume the legacy candidate.
            -- Wait only inside its original band for the matching token.
            if m and m.unit~=unit then r.awaitChannel=c end
            if not retry then pcall(ns.CompareNote,spec.key,"bunknown",nil,nil) end
        end
    end

    local function discard(c,unit,guid)
        local m=c and c.study
        if m and m.unit==unit and (not guid or guid==m.guid) then c.study=nil end
    end
    function lib.dropStudy(r,unit,guid)
        local c=r.gen and r.gen.c or r.s.c
        if r.gen and r.gen.toChannel then
            local pending=r.gen.toChannel
            if pending.units[unit] and (not guid or not pending.guid or guid==pending.guid) then
                pending.units[unit]=nil
            end
        end
        discard(c,unit,guid)
        if c then discard(c.alt,unit,guid) end
        discard(r.awaitChannel,unit,guid)
        local v=r.dual
        if v and unit==v.unit and (not guid or guid==v.startID or guid==v.channelID) then r.dual=nil end
    end

    -- Inspect one already announced, calibrated round. Only offline tests
    -- supply a trial floor. Live samples keep the old relative bounds.
    function lib.compareFloor(q,phase,s,now,lower)
        if not q or not q.rec then return "cskip" end
        if q.ph~=phase then return "cphase" end
        if q.rec.s>=s then return "cnewer" end
        local item
        for _,v in ipairs(q.items) do
            if v.n==q.rec.n+1 and v.ph==phase then
                if item then return "cskip" end
                item=v
            end
        end
        if not item then return "cskip" end
        local a,b=item.e-s,item.l-s
        if item.l<=now or lower and lower>b then return "cexpired",a,b end
        if not item.cal or item.guess or not item.done.text or not item.done.sound then return "cskip",a,b end
        if not lower then return "cwindow",a,b end
        return lower>a and "ctry" or "ckeep",math.max(a,lower),b
    end
    function lib.floorStart(r,c,unit,spell)
        local spec=r.rc.compareFloor
        if not active(r) then return end
        local q=r.q[spec.key]
        c.study={unit=unit,guid=c.guid,gen=ns.TimelineGeneration(r.boss,spec.key),rec=q and q.rec,
            conflict=not lib.studySource(unit,spec) or spell and spell~=spec.source}
    end
    function lib.floorChannel(r,c,unit,spell)
        if not active(r) then return end
        local spec,m=r.rc.compareFloor,c.study
        local q,s=r.q[spec.key],c.s
        local why,a,b
        if not m or unit~=m.unit and not (c.guid and c.units[unit] and query(UnitIsUnit,unit,m.unit)==true) then why="cunpaired"
        elseif m.conflict or c.excludeKey==spec.from or not lib.studySource(unit,spec) or spell and spell~=spec.source then why="cconflict"
        elseif s<=spec.openEnd then why="copen"
        elseif not m.gen or not q or r.suppressed[spec.key] then why="cskip"
        elseif m.gen~=ns.TimelineGeneration(r.boss,spec.key) or m.rec~=q.rec then why="cnewer"
        else why,a,b=lib.compareFloor(q,spec.phase,s,ns.Now()) end
        pcall(ns.CompareNote,spec.key,why,a,b)
    end
end

local function reserveLong(r, c, L)
    local spec = L.rollback
    if not spec or not (c.guid and c.guid~="" or c.bars and next(c.bars)) then return end
    if not ns.TrialOn(r.gen.rule.trial) then pcall(ns.StudyReason,"disabled");return end
    local remaining = c.t+spec.ttl-GetTime()
    if remaining<=0 then return end
    if c.allowUndo~=spec then longNote(L.key,"longsource");return end
    local hold = {rule=L, guid=c.guid, bars=c.bars, units=c.units, start=c.s, expires=c.t+spec.ttl, saved={}}
    for _,p in ipairs(L.plan or {}) do
        -- Direct plans do not have a queue. Copy only the live windows,
        -- never retain or resurrect a timer handle or generation.
        local gen,pending = ns.TimelineGeneration(r.boss,p.key)
        local windows = {}
        for _,it in ipairs(pending or {}) do
            if it.gen==gen and not it.ended and not it.retired and it.l>ns.Now() then
                windows[#windows+1] = {it.e,it.l}
            end
        end
        hold.saved[#hold.saved+1] = {key=p.key, previous=gen, windows=windows}
    end
    for _,a in ipairs(L.reset or {}) do
        -- qClear mutates the old queue and qAppend can share done tables.
        hold.saved[#hold.saved+1] = {key=a.key, previous=ns.TimelineGeneration(r.boss,a.key),
                                    queue=ns.copy(qGet(r,a.key))}
    end
    r.longHold = hold
    longNote(L.key,"longhold")
    later(r,remaining,function(rr)
        if rr.longHold==hold then rr.longHold=nil;longNote(L.key,"longexpire") end
    end)
    return hold
end

local function longResult(r, unit, guid, spell, success, bar)
    local hold = r.longHold
    if not hold then return end
    local rule, st = hold.rule,r.gen
    local spec = rule.rollback
    if GetTime()>=hold.expires then r.longHold=nil;longNote(rule.key,"longexpire");return end
    local match=ns.RecogLib.sameCast(hold,guid,bar,unit)
    if match==false then pcall(ns.StudyReason,"unrelated");return end
    -- A replacement bar can give a long cast a later origin. Only the
    -- same public cast GUID across both starts and success can repair it.
    local c,fix=st.c,spec.finishPlan
    if fix and success and match and guid and guid~="" and hold.guid==guid and c and c.guid==guid
        and c.priorStart and c.priorUnit==unit and c.units[unit] and c.s==hold.start
        and spell==spec.spell and not c.conflict and longOwner(unit,spec)
        and within(ns.Now()-c.priorStart,spec.duration) and ns.Now()-c.s<spec.duration[1]
        and ns.TrialOn(st.rule.trial) and not r.suppressed[fix.key] then
        for _,saved in ipairs(hold.saved) do
            if saved.key==fix.key and saved.gen and saved.gen~=saved.previous then
                local gen,items=ns.TimelineGeneration(r.boss,fix.key)
                local it=items and items[1]
                if gen==saved.gen and it and it.gen==gen and not it.ended and ns.Now()<it.e then
                    local t=ns.Now()
                    r.longHold=nil
                    emit(r,st.rule,fix.key,"completion",{{t+fix.delay,t+fix.delay+.2}},"plan",t)
                    return
                end
            end
        end
    end
    if success and (match or (spell==spec.spell and longOwner(unit,spec))) then
        r.longHold=nil
        longNote(rule.key,"longkeep")
        return
    end
    if success or not match or not (guid and hold.guid or hold.units[unit]) then
        if not success then pcall(ns.StudyReason,"unpairedEnd") end
        return
    end
    if spell and spell~=spec.spell then
        pcall(ns.StudyReason,"wrongSpell");longNote(rule.key,"longsource");return
    end
    if not longOwner(unit,spec,true) then longNote(rule.key,"longsource");return end
    r.longHold=nil
    if not ns.TrialOn(st.rule.trial) then return end
    if st.last[rule.key]==hold.start then st.last[rule.key],st.done[rule.key]=nil,nil end
    longNote(rule.key,"longabort")
    for _,saved in ipairs(hold.saved) do
        local key=saved.key
        if saved.gen and saved.gen~=saved.previous and not r.suppressed[key]
            and ns.TimelineGeneration(r.boss,key)==saved.gen then
            if saved.queue then
                r.q[key]=saved.queue
                qSubmit(r,st.rule,key,"restore",hold.start)
            else
                emit(r,st.rule,key,"restore",saved.windows,"plan",hold.start)
            end
            longNote(key,"longrestore")
        else
            longNote(key,"longnewer")
        end
    end
end

-- FAILED is not a normal cast end for other recognisers.
local function failedLong(r,unit,guid,spell,bar)
    local c=r.gen.c
    if c and c.allowUndo and ns.RecogLib.sameCast(c,guid,bar,unit) and (guid and c.guid or c.units[unit]) and (not spell or spell==c.allowUndo.spell)
        and longOwner(unit,c.allowUndo) then r.gen.c=nil end
    longResult(r,unit,guid,spell,false,bar)
end
function ns.RecogFailure(boss,unit,guid,spell,bar)
    local r=R
    if r and not r.dead and r.boss==boss and (r.rc.compareClocks or r.rc.compareFloor) then
        pcall(ns.RecogLib.dropStudy,r,unit,guid)
    end
    if not r or r.dead or r.boss~=boss then return end
    if r.mod.failure then guarded(r,"failed",r.mod.failure,unit,guid,spell,bar) end
    if not r.gen or not (guid and guid~="" or bar) then return end
    if r.longHold or (r.gen.c and r.gen.c.allowUndo) then
        guarded(r,"failed",failedLong,unit,guid,spell,bar)
    end
end

local function genFire(r, c, L)
    local st = r.gen
    if r.boss.castSource then
        if c.conflict or c.startID and c.startID~=r.boss.byKey[L.key].spell then return end
        local valid=false
        for u in pairs(c.units) do
            local npc=query(ns.PublicCreature,u)
            if not npc or npc==r.boss.castSource.main then valid=true;break end
        end
        if not valid then return end
    end
    if c.fired and c.fired[L.key] then return end
    c.fired = c.fired or {}
    c.fired[L.key] = true
    if L.once and st.done[L.key] then return end
    if st.last[L.key] ~= nil and c.s - st.last[L.key] < (L.dedupe or 5.0) - EPS then return end
    st.last[L.key] = c.s
    if L.rollback then st.reserveUntil=c.s+L.rollback.ttl end
    st.done[L.key] = true
    local hold = reserveLong(r,c,L)
    emit(r, r.gen.rule, L.key, "long", nil, "live", c.s)
    for _, p in ipairs(L.plan or {}) do plan1(r, r.gen.rule, p.key, "long", c, p.off) end
    -- 1.6.5: the rounds of a phase that this cast starts: the earlier table of the key is cleared first, then every round is planned
    for _, A in ipairs(L.reset or {}) do
        genAppend(r, r.gen.rule, A, "long", c.s, true)
    end
    if hold then
        for _,saved in ipairs(hold.saved) do saved.gen=ns.TimelineGeneration(r.boss,saved.key) end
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
    local st, rc = r.gen, r.rc
    local d = now - c.t
    for _, E in ipairs(rc.casts) do
        if d >= E.dur[1] - EPS and d <= E.dur[2] + EPS and castFits(st, E, c.s) and E.key~=c.excludeKey
            and (not r.boss.castSource or not c.conflict and (not c.startID or c.startID==r.boss.byKey[E.key].spell)) then
            if st.withdrawn and c.s<=st.withdrawn and E.gap then return end
            c.named = E.key
            local id = "c:" .. (E.id or E.key)
            if E.once and st.done[id] then return end
            st.done[id] = true
            if E.live then emit(r, r.gen.rule, E.live, "cast", nil, "live", c.s) end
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
                qAdvance(r, r.gen.rule, E.key, "cast", c.s, E.gap, { reserve=E.reserve, init = init, rounds = (q.ph == "0") and E.openRounds or nil })
            end
            for _, k in ipairs(E.clear or {}) do qClear(r, r.gen.rule, k, "cast", c.s) end      -- this cast ends the phase of these keys
            for _, p in ipairs(E.plan or {}) do plan1(r, r.gen.rule, p.key, "cast", c, p.off) end
            for _, A in ipairs(E.append or {}) do
                genAppend(r, r.gen.rule, A, "cast", c.s, A.reset)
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

-- Two timed arrivals, without reading the speaker or the protected chat text.
-- Early corroboration only withdraws forecasts. The original scan owns the phase clock.
function GEN.twinEarly(r,yell)
    local T,st=r.rc.twin,r.gen
    local candidate=st.twinCandidate
    if not T or not T.earlyFrom then return end
    if not candidate or st.withdrawn or st.twinDone then
        if yell and not st.twinDone then pcall(ns.TwinTrace,st.withdrawn and "already" or "absent",true,candidate) end
        return
    end
    if not ns.TrialOn("recast") or not ns.db.enabled then
        pcall(ns.TwinTrace,"disabled",yell,candidate);return
    end
    local t=ns.Now()
    if t<T.earlyFrom or t>=T.from or t<candidate.at or t-candidate.at>T.yellLimit then pcall(ns.TwinTrace,"stale",yell,candidate);return end
    local a,b=candidate.a,candidate.b
    local function active(u)
        return st.plates[u] and query(UnitExists,u)==true and query(UnitIsPlayer,u)==false
            and query(UnitCanAttack,"player",u)==true and query(UnitLevel,u)==-1
    end
    if not active(a) or not active(b) then pcall(ns.TwinTrace,"inactive",yell,candidate);return end
    local same=query(UnitIsUnit,a,b)
    local x,y=ns.PublicCreature(a),ns.PublicCreature(b)
    local source=r.boss.castSource
    local function allowed(n) return not n or n==source.main or source.others[n] end
    if same or not allowed(x) or not allowed(y) then pcall(ns.TwinTrace,same and "same" or "foreign",yell,candidate,same,x,y);return end
    if x and y then
        if x==y then pcall(ns.TwinTrace,"identical",yell,candidate,same,x,y);return end
    elseif not yell or same~=false then pcall(ns.TwinTrace,"wait",yell,candidate,same,x,y);return end
    pcall(ns.TwinTrace,"accepted",yell,candidate,same,x,y)
    st.withdrawn=t
    for _,key in ipairs(T.clear) do
        qClear(r,st.rule,key,"early",t)
        qGet(r,key).mute=true
    end
    qClear(r,st.rule,T.phaseKey,"early",t)
end

function GEN.yell(r)
    if r.rc.twin then GEN.twinEarly(r,true) end
    local rule, st = r.rc.yellPair, r.gen
    if not rule then return end
    if not st.twinAt or st.yellDone then
        pcall(ns.RaidTrace,"pair",st.yellDone and "already" or "before");return
    end
    local t = ns.Now()
    if not st.yellAt and within(t - st.twinAt, rule.afterTwin) then st.yellAt = t;pcall(ns.RaidTrace,"pair","first")
    elseif st.yellAt and within(t, rule.second) and within(t - st.yellAt, rule.gap) then
        st.yellDone = true;pcall(ns.RaidTrace,"pair","paired")
        -- A single-use hint completes its own forecast, even when it lands before the estimated range.
        emit(r, r.gen.rule, rule.key, "yell_end", nil, "void", t)
        emit(r, r.gen.rule, rule.key, "yell_pair", nil, "live", t)
    else pcall(ns.RaidTrace,"pair",st.yellAt and "second" or "outside") end
end

function GEN.cast(r, short, unit, guid, hostile, level, spell, bar,npc)
    local st, rc = r.gen, r.rc
    if r.longHold and (short=="INTERRUPTED" or short=="SUCCEEDED") then
        longResult(r,unit,guid,spell,short=="SUCCEEDED",bar)
    end
    local channel = r.mod.channel or rc.channel
    if short == "CHANNEL_START" and channel then
        local c = st.c or st.toChannel
        if c and c.units[unit] and ns.RecogLib.studyToken(unit) and bossLevel(r, short, hostile, level)
            and (not guid or not c.guid or guid == c.guid or (rc.compareFloor and spell==rc.compareFloor.source and c.sourceSpell==spell))
            and channel(r, c, GetTime(),unit,spell) then
            st.c,st.toChannel = nil,nil
        end
        return
    end
    if not isCastEvent(short) then return end
    local evidence=rc.long and rc.long[1] and rc.long[1].rollback
    local owner=r.boss.castSource
    if owner and npc and npc~=owner.main then return end
    if evidence and not owner and not level and hostile==true and longOwner(unit,evidence) then level=-1 end
    if not bossLevel(r, short, hostile, level) then return end
    local now = GetTime()
    if short == "START" then
        st.toChannel=nil
        local prior=owner and st.c and st.c.bars and st.c.bars[unit]
        local earlier
        if prior and bar and prior~=bar then
            local old=st.c
            if evidence and evidence.finishPlan and guid and guid~="" and guid==old.guid
                and old.units[unit] and not old.conflict and old.allowUndo==evidence
                and old.startID==evidence.spell and spell==evidence.spell
                and now-old.t<rc.long[1].after and not old.fired then
                earlier=old.s
            end
            st.c=nil
        end
        local c, new = candStart(r, st, guid, unit, now)
        if owner then
            c.bars=c.bars or {}
            if bar then c.bars[unit]=bar end
        end
        if owner and (spell==false or c.startID and spell and c.startID~=spell) then c.conflict=true end
        if owner and not new and spell then c.startID=c.startID or spell end
        if owner and spell and not c.conflict and now-c.t < JOIN_WINDOW
            and ns.RecogLib.studyToken(unit) and query(UnitIsPlayer,unit)==false then
            for _, spec in ipairs(rc.casts or {}) do
                local m=spec.key and r.boss.byKey[spec.key]
                if m and spell==m.spell and not r.suppressed[spec.key] and ns.TrialOn(st.rule.trial)
                    and ns.TimelineTakeInherited(r.boss,spec.key,c.s) then
                    emit(r,st.rule,spec.key,"public",nil,"live",c.s)
                end
            end
        end
        if new then
            c.startID=spell
            if earlier then c.priorStart,c.priorUnit=earlier,unit end
            if evidence then c.qualifiedLong=ns.RecogLib.studySource(unit,evidence) end
            if rc.compareFloor then
                local spec=rc.compareFloor
                c.sourceSpell=spell
                -- An unsupported first alias is not a conflicting creature.
                local npc=query(ns.PublicCreature,unit)
                if spec.other[spell] or npc and npc~=spec.npc then c.excludeKey=spec.from end
                pcall(ns.RecogLib.floorStart,r,c,unit,spell)
            end
            for _, L in ipairs(rc.long or {}) do
                if L.rollback then
                    if c.conflict then pcall(ns.StudyReason,"wrongSpell")
                    elseif not (guid and guid~="" or bar) then pcall(ns.StudyReason,"noHandle")
                    elseif spell and spell~=L.rollback.spell then pcall(ns.StudyReason,"wrongSpell")
                    elseif longOwner(unit,L.rollback,true) then
                        c.allowUndo=L.rollback
                        pcall(ns.StudyReason,"qualified")
                    end
                end
                after(r, c, L.after, function(rr, cc) genFire(rr, cc, L) end, st)
            end
        end
    else
        local c0 = st.c
        if evidence and c0 and ns.RecogLib.sameCast(c0,guid,bar,unit)==false then return end
        -- with unreadable ids a success earlier than any named duration is an instant ability of the same unit: the candidate stays
        if short == "SUCCEEDED" and rc.casts and c0 and (guid == nil or c0.guid == nil) and now - c0.t < castMin(rc) - EPS then return end
        if owner and c0 and short=="SUCCEEDED" and spell and c0.startID and c0.startID~=spell then return end
        local c = candEnd(st, short, guid, unit, now, rc.casts ~= nil)
        if owner and c and short=="SUCCEEDED" and spell then c.startID=spell end
        if c and short=="SUCCEEDED" and evidence and c.fired and c.fired[rc.long[1].key]
            and within(now-c.t,evidence.duration) then
            -- A repeat START can be 2 or 3 seconds before this success.
            -- It cannot turn a completed long cast into a short one.
            if not c.conflict and c.qualifiedLong and c.units[unit] and ns.TrialOn(st.rule.trial) and (not spell or spell==evidence.spell)
                and (not c.startID or c.startID==evidence.spell) and ns.RecogLib.studySource(unit,evidence)
                and ns.PhaseConfirmed then
                ns.Checked("recogError","phase",ns.PhaseConfirmed,r.boss,evidence.spell,unit,ns.Now())
            end
            return
        end
        if c and short == "SUCCEEDED" and rc.casts and not c.named then
            if rc.compareFloor and rc.compareFloor.other[spell] then c.excludeKey=rc.compareFloor.from end
            genCasts(r, c, now)
            if channel and rc.compareFloor and c.named==rc.compareFloor.from and c.units[unit] then st.toChannel=c end
        end
        if short=="INTERRUPTED" and st.toChannel and st.toChannel.units[unit] then st.toChannel=nil end
    end
end

function GEN.combat(r, unit, school)
    local st, rc = r.gen, r.rc
    local H = rc.hit
    if type(H) ~= "table" or school ~= H.school then return end
    if not ns.RecogLib.frameHit(r, st, unit, H.need) then return end
    local h = ns.Now()
    if st.lastHit ~= nil and h - st.lastHit < (H.dedupe or 10.0) - EPS then return end
    st.lastHit = h
    if H.live then emit(r, r.gen.ruleHit, H.live, "hit", nil, "live", h) end
    if H.gap then qAdvance(r, r.gen.ruleHit, H.key, "hit", h, H.gap, { init = H.init }) end
end

-- ns.RecogEmote: the line arrived (nothing of it is read).
function GEN.emote(r)
    local st, E = r.gen, r.rc.emote
    if type(E) ~= "table" then return end
    if st.c and st.c.named then return end                  -- a candidate that is already named (a fireball) is not a breath
    local t = ns.Now()
    local last = st.last[E.key]
    if last ~= nil and math.abs(t - last) < (E.dedupe or 30.0) - EPS then return end      -- the same cast as a long rule of the same key: once
    st.last[E.key] = t
    st.done[E.key] = true
    emit(r, r.gen.rule, E.key, "emote", nil, "live", t)
end

-- The plates that are there already (the boss plates of the start of the fight give no NAME_PLATE_UNIT_ADDED later): every token is read once.
function GEN.scanPlates(r,origin)
    local st = r.gen
    if type(r.rc.twin) ~= "table" then return end
    if not origin then pcall(ns.StudyPlate,"scan") end
    for i = 1, 40 do
        local u = "nameplate" .. i
        local hostile = query(UnitCanAttack, "player", u)
        local level = query(UnitLevel, u)
        level=ns.CastQualification(r.boss,u,hostile,level)
        pcall(ns.StudyPlate,origin or "rescan",u,hostile,level)
        if hostile == true and level == -1 then st.plates[u] = true
        elseif hostile == false or (level ~= nil and level ~= -1) or query(UnitExists, u) == false then st.plates[u] = nil end      -- gone while its removal could not be read
    end
end

function GEN.twinCheck(r)
    local st, T = r.gen, r.rc.twin
    if type(T) ~= "table" or st.twinDone then return end
    local t = ns.Now()
    if T.from and t < T.from - EPS then return end
    if T.to and t > T.to + EPS then return end
    local n = 0
    for _ in pairs(st.plates) do n = n + 1 end
    if n < 2 then return end
    if T.phaseKey then
        -- The plate leads the phase. A forecast due by the original anchor is still timely.
        local first=ns.ListTimes(r.boss.byKey[T.phaseKey])[1]
        if not st.withdrawn and first and first[1]>t+(T.anchorAfter or 0)+EPS then
            qClear(r,st.rule,T.phaseKey,"twin",t)
        end
        st.withdrawn=t
    end
    pcall(ns.StudyPlate,"lock")
    pcall(ns.RaidTrace,"pair","locked",n)
    st.twinDone, st.twinAt = true, t       -- locked at once: the second plate exists for as little as 0.6 s, nothing is checked later
    for _, k in ipairs(T.clear or {}) do
        qClear(r, r.gen.rule, k, "twin", t)
        qGet(r, k).mute = true
    end
    -- the second boss appears 0.8 s before the Blessing of Elune that the table rounds are counted from (measured: 0.75 and 0.91 s)
    local a = t + (T.anchorAfter or 0)
    for _, A in ipairs(T.append or {}) do genAppend(r, r.gen.rule, A, "twin", a) end
    note(r, r.gen.rule, "twin", "two", t)
end

function GEN.plate(r, unit)
    local st = r.gen
    if r.rc.plateBatch and ns.PlateSample then pcall(ns.PlateSample,r.rc.plateBatch,unit) end
    if type(r.rc.twin) ~= "table" then return end
    if isSecret(unit) or type(unit) ~= "string" then unreadable(r, "NAME_PLATE_UNIT_ADDED"); return end
    local hostile = query(UnitCanAttack, "player", unit)
    local level = query(UnitLevel, unit)
    local unused,basis
    level,unused,basis=ns.CastQualification(r.boss,unit,hostile,level)
    pcall(ns.StudyPlate,"add",unit,hostile,level)
    if basis=="foreign" then pcall(ns.RaidTrace,"twin","foreign","plate",nil,unit,nil,nil,nil,"notRun","other","notRun") end
    if hostile == nil or level == nil then unreadable(r, "NAME_PLATE_UNIT_ADDED"); return end
    local T=r.rc.twin
    if T.earlyFrom and not st.plates[unit] and hostile==true and level==-1 and ns.Now()>=T.earlyFrom
        and ns.Now()<T.from and ns.db.enabled and ns.TrialOn("recast") then
        local first=next(st.plates)
        st.twinCandidate=nil
        if first and not next(st.plates,first) then st.twinCandidate={a=first,b=unit,at=ns.Now()} end
    end
    if hostile == true and level == -1 then st.plates[unit] = true else st.plates[unit] = nil end
    if T.earlyFrom then GEN.twinEarly(r,false) end
    GEN.twinCheck(r)
end

-- A token that no longer points at the unit (plate removed, target or focus changed) leaves every set and the candidate.
function GEN.tokenGone(r, unit)
    if r.rc.twin then pcall(ns.StudyPlate,"remove",unit) end
    if r.longHold then
        r.longHold.units[unit]=nil
        if r.longHold.bars then r.longHold.bars[unit]=nil end
    end
    if r.rc.compareFloor then pcall(ns.RecogLib.dropStudy,r,unit) end
    local st = r.gen
    if st.toChannel then st.toChannel.units[unit]=nil end
    local twin=st.twinCandidate
    if twin and (unit==twin.a or unit==twin.b) then st.twinCandidate=nil end
    st.plates[unit] = nil
    local c = st.c
    if c and c.bars then c.bars[unit]=nil end
    if c and c.priorUnit==unit then c.priorStart,c.priorUnit=nil,nil end
    if c and c.units[unit] then
        c.units[unit] = nil
        if next(c.units) == nil then st.c = nil end
    end
end
MODS.generic = GEN

-- A custom boss explicitly opts in by returning lib.withGeneric(hooks).
-- GEN owns r.gen, hooks own r.s. They share only the encounter lifecycle,
-- queue and diagnostic budget. A key must have a single owner per operation.
-- Custom consumers run after GEN. No second event registration or clock.
function ns.RecogLib.withGeneric(hooks)
    local function combine(generic, hook)
        if not hook then return generic end
        return function(r,...)
            generic(r,...)
            if not r.dead and R==r then hook(r,...) end
        end
    end
    return {
        usesGeneric=true,
        init=combine(GEN.init,hooks.init),
        cast=combine(GEN.cast,hooks.cast),
        combat=combine(GEN.combat,hooks.combat),
        yell=combine(GEN.yell,hooks.yell),
        emote=combine(GEN.emote,hooks.emote),
        plate=combine(GEN.plate,hooks.plate),
        tokenGone=combine(GEN.tokenGone,hooks.tokenGone),
        channel=hooks.channel, targetable=hooks.targetable, finish=hooks.finish,
    }
end


-- ---------------------------------------------------------------------------------------------
-- Entry points

-- Called by Signals.lua after the raw row of a cast event is written; independent of the master switch. The arguments have been
-- through ns.pub already: unit is a string, guid a string or nil, hostile and level a value or nil (unreadable).
function ns.RecogCast(boss, short, unit, guid, hostile, level, spell, bar,npc,linked)
    local r = R
    if not r or r.dead or r.boss ~= boss then return end
    local fn = r.mod.cast
    if not fn then return end
    guarded(r, "cast", fn, short, unit, guid, hostile, level, spell, bar,npc,linked)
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
    if type(boss) ~= "table" or type(boss.recog) ~= "table" then ns.Monitor("recog","noRule");return end
    local mod = MODS[boss.id]
    if not mod then       -- bosses with one of the generic rules and no module of their own
        for _, f in ipairs({ "long", "casts", "hit", "emote", "twin" }) do
            if type(boss.recog[f]) == "table" then mod = MODS.generic; break end
        end
    end
    if not mod then ns.Monitor("recog","inactive");return end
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
    if not ok then fail(r, "start") else ns.Monitor("recog","ready") end
end

function ns.RecogEnd()
    local r = R
    R = nil
    if not r then return end
    r.longHold=nil
    if not r.dead and r.mod.finish then guarded(r, "end", r.mod.finish) end      -- R is already nil: a second call finds nothing and writes nothing
    pcall(function()
        if r.clocked then ns.Rec("rule", "recog", "ms", string.format("%.3f", r.ms), string.format("%.3f", r.maxMs)) end
    end)
end

-- A trial switch was turned off or reset to its default during the encounter: what that switch took over is voided now, so no
-- prediction of recognition stays on screen or fires later. The other switch is not touched.
function ns.RecogTrialOn(trial)
    if not R or R.dead or not ns.enc or ns.enc.boss~=R.boss then return end
    R.reopened=R.reopened or {}
    R.reopened[trial]=ns.Now()
end

function ns.RecogTrialOff(trial)
    if trial=="recast" and ns.enc then ns.enc.formAction=nil; ns.enc.pendingForm=nil end
    local b=ns.enc and ns.enc.boss
    if trial=="recast" and b and b.observe then ns.ObservedTime(b,b.observe,nil) end
    local r = R
    if not r or not r.taken[trial] then return end
    if trial=="recast" then
        r.longHold=nil
        if r.gen then r.gen.twinCandidate=nil end
        if r.mod.discardPending then r.mod.discardPending(r) end
        if r.rc.compareClocks or r.rc.compareFloor then
            r.dual,r.awaitChannel=nil,nil
            if r.gen then r.gen.toChannel=nil end
            local c=r.gen and r.gen.c or r.s and r.s.c
            if c then c.study=nil;if c.alt then c.alt.study=nil end end
        end
        if r.gen and r.gen.c then r.gen.c.allowUndo=nil end
    end
    if r.reopened then r.reopened[trial]=nil end
    pcall(function()
        local n = 0
        for key in pairs(r.taken[trial]) do
            n = n + 1
            ns.Checked("recogError","void",ns.TimelineVoid, r.boss, key)
            r.suppressed[key] = trial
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

ns.On("INSTANCE_ENCOUNTER_ENGAGE_UNIT",function()
    local r=R
    if not r or r.dead or not r.mod.tokenGone or not (r.rc.plateBatch or r.rc.repeatBar or r.rc.compareClocks or r.boss.castSource or r.boss.queryStart) then return end
    for i=1,4 do guarded(r,"bossSlot",r.mod.tokenGone,"boss"..i) end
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

-- A public phase anchor can qualify a subsequent success. Only that
-- observation arms the next silent bar. No extrapolation from the bar.
function ns.RecogLib.observedNext(r,rule,spec,start,npc,unit,hostile,level,spell,pairedPhase)
    if not pairedPhase and spell~=spec.phaseSpell and spell~=spec.spell then
        if not spell and hostile==true and level==-1 then pcall(ns.StudyReason,"hiddenSuccess") end
        return
    end
    local function mark(reason)
        if reason=="duplicate" then pcall(ns.StudyReason,"duplicate") end
        if ns.ClockNote then pcall(ns.ClockNote,spec.key,reason) end
    end
    local function reject(reason)
        pcall(ns.StudyReason,reason)
        mark("unverified")
    end
    if not start then return reject("beforePhase") end
    if not ns.TrialOn(rule.trial) then return reject("disabled") end
    if r.suppressed[spec.key] then return reject("suppressed") end
    if r.reopened and r.reopened[rule.trial] and start<=r.reopened[rule.trial] then return reject("stale") end
    if hostile~=true or level and level~=-1 or query(UnitIsPlayer,unit)==true then return reject("badUnit") end
    local valid,why=ns.RecogLib.sameSource(r.s.sources,unit,npc)
    if not valid then return reject(why) end
    local t=ns.Now()
    r.nextBars=r.nextBars or {}
    local st=r.nextBars[spec.key]
    if not st or st.start~=start then st={start=start};r.nextBars[spec.key]=st end
    if pairedPhase or spell==spec.phaseSpell then
        if not within(t-start,spec.phaseAge) then return reject("phaseAge") end
        if st.nextAnchor then mark("duplicate");return end
        pcall(ns.StudyReason,"anchor")
        st.nextAnchor=t
        if spec.reserve then
            ns.TimelineReserve(r.boss,spec.key,start,t,spec.reserve,spec.label,start+r.rc.chain[1])
        end
        return
    end
    local anchor=st.nextAnchor
    if not anchor then return reject("noAnchor") end
    if t-start<spec.after or t-anchor<spec.first then return reject("early") end
    if t-anchor>spec.limit then return reject("late") end
    if st.nextSeen and t-st.nextSeen<spec.gap[1]-EPS then mark("duplicate");return end
    st.nextSeen=t
    local window={t+spec.gap[1], t+spec.gap[2], id="next:"..spec.key,
        quiet={text=true,sound=true}, nofollow=true, barOnly=true, barLabel=ns.LT(spec.label)}
    if emit(r,rule,spec.key,"observedNext",{window},"plan",t) then
        pcall(ns.StudyReason,"scheduled");mark("next")
    else pcall(ns.StudyReason,"declined") end
end

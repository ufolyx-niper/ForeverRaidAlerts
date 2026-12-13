local _, ns = ...

local st   -- per-mechanism state for the current session

local function name(m)
    return ns.SpellName(m)
end

-- Locale helpers are provided by Locale.lua; resolved when used, so load order does not matter.
local function LT(t)
    if ns.LT then return ns.LT(t) end
    return t and t.zh
end

-- Large text of a predicted alert: the action sentence for the player's role (else the one for everyone), if the mechanism has any.
local function expectedText(m)
    local nm = name(m)
    local act = m.act
    if act and ns.L.expectedAct then
        local sentence = LT(act[ns.Role()])
        if sentence == nil then sentence = LT(act.ALL) end
        if sentence ~= nil then return ns.L.expectedAct:format(nm, sentence) end
    end
    return ns.L.expected:format(nm)
end

-- Large text of a recognised event: the action sentence with the mechanism name, no "expected" in front.
local function eventText(m)
    local nm = name(m)
    local act = m.act
    if act and ns.L.eventAct then
        local sentence = LT(act[ns.Role()])
        if sentence == nil then sentence = LT(act.ALL) end
        if sentence ~= nil then return ns.L.eventAct:format(nm, sentence) end
    end
    return nm
end

-- Sound of a mechanism: its voice clip when it has a key, else the built-in sound. Returns the word for the output row.
local function soundOf(m)
    if m.voice then return ns.Voice(m.voice, m.sev or 2) end
    return ns.Sound(m.sev or 2) and "play" or "failed"
end

-- Label of a predicted bar.
local function expectedLabel(m)
    local nm = name(m)
    if ns.L.barExpected then return ns.L.barExpected:format(nm) end
    return nm
end

-- Range of round n for a cycle mechanism, in seconds since pull.
local function range(m, s, n)
    if s.anchor and n > s.anchor.n then
        local k = n - s.anchor.n
        return s.anchor.t + m.gap[1] * k, s.anchor.t + m.gap[2] * k
    end
    return m.first[1] + m.gap[1] * (n - 1), m.first[2] + m.gap[2] * (n - 1)
end
ns.CycleRange = function(m, n, anchor) return range(m, { anchor = anchor }, n) end

local function tooWide(m, e, l)
    return (l - e) > m.gap[1] * 0.5 + 1e-6
end

-- e, l: the planned range this alert belongs to; written on the row so text and sound can be checked
-- without a bar. A sound row says "play" only when the client accepted the request.
local function alert(boss, m, round, basis, e, l)
    if not ns.db.enabled or not ns.RoleOK(m) then return end
    local rng = e and string.format("%.1f-%.1f", e, l) or nil
    if ns.MechOn(boss, m, "text") then
        local txt = rng and expectedText(m) or name(m)   -- a range means this is a prediction
        ns.Text(txt, m.sev or 2)
        ns.Out(m.key, round, "text", "show", basis, rng)
    end
    if ns.MechOn(boss, m, "sound") then
        ns.Out(m.key, round, "sound", soundOf(m), basis, rng)
    end
end

-- Shows a bar for [e, l] (seconds since pull) from `from` (seconds since pull) on.
local function bar(boss, m, round, from, e, l, basis)
    local s = st[m.key]
    local gen = s.gen
    local function show()
        if st[m.key] ~= s or s.gen ~= gen then return end
        -- switches are read when the bar is due, so turning something off mid-fight holds
        if not ns.db.enabled or not ns.RoleOK(m) or not ns.MechOn(boss, m, "bar") then return end
        ns.BarStart({ id = m.key, label = expectedLabel(m), spell = m.spell, e = ns.enc.t0 + e, l = ns.enc.t0 + l })
        ns.Out(m.key, round, "bar", "start", basis, string.format("%.1f-%.1f", e, l))
    end
    local lead = ns.db.lead or 0
    local at = from
    if lead > 0 and e - lead > from then at = e - lead end
    local now = ns.Now()
    if at <= now then show() else ns.After(at - now, show) end
end

local function later(m, at, fn)
    local s = st[m.key]
    local gen = s.gen
    local now = ns.Now()
    ns.After(at - now, function()
        if st[m.key] == s and s.gen == gen then fn() end
    end)
end

local scheduleRound

local function followers(boss, m, round, from, e, l, basis)
    for _, f in ipairs(m.follow or {}) do
        local fs = st[f.key]
        fs.gen = fs.gen + 1
        if ns.BarStop(f.key, "reschedule") then ns.Out(f.key, round, "bar", "cancel", basis, "reschedule") end
        local fe, fl = e + f.off[1], l + f.off[2]
        bar(boss, f, round, from, fe, fl, basis)
        later(f, fe, function() alert(boss, f, round, basis, fe, fl) end)
        later(f, fl, function() if ns.BarStop(f.key, "elapsed") then ns.Out(f.key, round, "bar", "end", basis) end end)
    end
end

scheduleRound = function(boss, m, n, from)
    local s = st[m.key]
    local e, l = range(m, s, n)
    s.n, s.e, s.l = n, e, l
    if tooWide(m, e, l) then
        s.stopped = true
        ns.Rec("rule", m.key, "suppressed", n, string.format("%.1f-%.1f", e, l))
        return
    end
    -- rounds counted from a signal are marked as such, so their accuracy can be told apart offline
    local basis = (s.anchor and n > s.anchor.n) and "signal" or "clock"
    bar(boss, m, n, from, e, l, basis)
    later(m, e, function()
        alert(boss, m, n, basis, e, l)
        followers(boss, m, n, e, e, l, basis)
    end)
    later(m, l, function()
        if ns.BarStop(m.key, "elapsed") then ns.Out(m.key, n, "bar", "end", basis) end
        s.lastL = l
        scheduleRound(boss, m, n + 1, l)
    end)
end

local function scheduleList(boss, m)
    local from = 0
    for i, t in ipairs(m.times) do
        local e, l = t[1], t[2] or t[1]
        bar(boss, m, i, from, e, l, "clock")
        later(m, e, function() alert(boss, m, i, "clock", e, l) end)
        later(m, l, function() if ns.BarStop(m.key, "elapsed") then ns.Out(m.key, i, "bar", "end", "clock") end end)
        from = l
    end
end

function ns.TimelineStart(boss)
    st = {}
    for _, m in ipairs(boss.mechs or {}) do
        st[m.key] = { gen = 0 }
        for _, f in ipairs(m.follow or {}) do st[f.key] = { gen = 0 } end
    end
    for _, m in ipairs(boss.mechs or {}) do
        if m.kind == "cycle" then scheduleRound(boss, m, 1, 0)
        elseif m.kind == "list" then scheduleList(boss, m) end
    end
end

-- A recognised event (kind "event", see the pattern of the boss in Signals.lua). Nothing is predicted: when the shape
-- of the cast has been seen, the mechanism shows its large text, plays its voice and runs a bar of m.dur seconds.
-- The opening lists of the boss are over from this moment. Returns whether it fired.
function ns.TimelineEvent(boss, key)
    local s = st and st[key]
    local m = boss and boss.byKey and boss.byKey[key]
    if not s or not m or m.kind ~= "event" then return false end
    s.n = (s.n or 0) + 1
    local round = s.n
    s.gen = s.gen + 1          -- the end of an earlier bar of this mechanism is dropped
    for _, o in ipairs(boss.mechs or {}) do
        if o.kind == "list" and st[o.key] then
            st[o.key].gen = st[o.key].gen + 1
            if ns.BarStop(o.key, "event") then ns.Out(o.key, 0, "bar", "cancel", "pattern", "event") end
        end
    end
    -- recorded only: what would come next (plan 9.1)
    for _, f in ipairs(m.shadow or {}) do
        ns.Rec("shadow", f.key, string.format("%.1f-%.1f", f.off[1], f.off[2]))
    end
    if not ns.db.enabled or not ns.RoleOK(m) then return true end
    if ns.MechOn(boss, m, "text") then
        ns.Text(eventText(m), m.sev or 2)
        ns.Out(m.key, round, "text", "show", "pattern")
    end
    if ns.MechOn(boss, m, "sound") then
        ns.Out(m.key, round, "sound", soundOf(m), "pattern")
    end
    if ns.MechOn(boss, m, "bar") and m.dur then
        local now = GetTime()
        ns.BarStart({ id = m.key, label = name(m), spell = m.spell, e = now + m.dur, l = now + m.dur })
        ns.Out(m.key, round, "bar", "start", "pattern", string.format("%.1f", m.dur))
        later(m, ns.Now() + m.dur, function()
            if ns.BarStop(m.key, "elapsed") then ns.Out(m.key, round, "bar", "end", "pattern") end
        end)
    end
    return true
end

-- Anonymous signal for a cycle mechanism. dry=true only reports what would happen.
-- Returns verdict ("round" / "merge" / "outside"), round number.
function ns.TimelineSignal(m, dry)
    local boss = ns.enc and ns.enc.boss
    local s = st and m and st[m.key]
    if not boss or not s then return "nostate", 0 end
    local t = ns.Now()
    local verdict, round
    if not s.stopped and s.e and t >= s.e - 5 and t <= s.l + 2 then
        verdict, round = "round", s.n
    elseif s.lastL and s.n and s.n > 1 and t - s.lastL <= 20 and t >= s.lastL then
        verdict, round = "merge", s.n - 1
    elseif s.stopped and s.e and t >= s.e - 5 and t <= s.l + 2 then
        verdict, round = "round", s.n
    else
        verdict, round = "outside", s.n or 0
    end
    if dry then return verdict, round end
    ns.Rec("rule", "resync", verdict, round)
    if verdict == "outside" then return verdict, round end
    s.gen = s.gen + 1
    if s.stopped then ns.Rec("rule", m.key, "resumed", round) end   -- rounds after this one are scheduled again
    s.stopped = nil
    if ns.BarStop(m.key, "signal") then ns.Out(m.key, s.n or 0, "bar", "cancel", "signal", "signal") end
    s.anchor = { t = t, n = round }
    s.lastL = t
    if verdict == "round" then
        if ns.RoleOK(m) and ns.MechOn(boss, m, "text") then
            ns.Text(name(m), m.sev or 2)
            ns.Out(m.key, round, "text", "show", "signal")
        end
        if ns.RoleOK(m) and ns.MechOn(boss, m, "sound") then
            ns.Out(m.key, round, "sound", soundOf(m), "signal")
        end
    end
    followers(boss, m, round, t, t, t, "signal")
    scheduleRound(boss, m, round + 1, t)
    return verdict, round
end

-- Named cast recognised by a readable spell id (five-man trial).
function ns.FireSpell(boss, m, unit, dur, barOnly)
    if not ns.db.enabled or not ns.RoleOK(m) then return end
    local label = name(m)
    local barId
    if m.on == "START" and ns.MechOn(boss, m, "bar") then
        local now = GetTime()
        barId = "cast:" .. m.key .. ":" .. unit     -- one bar per mechanism and unit token
        ns.BarStart({ id = barId, label = label, spell = m.spell, e = now + (dur or 10), l = now + (dur or 10), cast = true, open = dur == nil })
        ns.Out(m.key, 0, "bar", "start", "id", dur and string.format("%.1f", dur) or "open")
    end
    if barOnly then return barId end
    if ns.MechOn(boss, m, "text") then
        ns.Text(m.kick and ns.L.kick:format(label) or label, m.sev or 2)
        ns.Out(m.key, 0, "text", "show", "id")
    end
    if ns.MechOn(boss, m, "sound") then
        ns.Out(m.key, 0, "sound", ns.Sound(m.sev or 2) and "play" or "failed", "id")
    end
    return barId
end

function ns.GenericCast(unit, dur)
    local now = GetTime()
    local barId = "cast:generic:" .. unit
    ns.BarStart({ id = barId, label = ns.L.genericCast, e = now + (dur or 10), l = now + (dur or 10), cast = true, open = dur == nil })
    ns.Out("generic", 0, "bar", "start", "anon", dur and string.format("%.1f", dur) or "open")
    return barId
end

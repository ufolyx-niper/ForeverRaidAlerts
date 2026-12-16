local _, ns = ...
ns.DefineBoss(3068, function(lib)
    local MAP = 229

    -- 3068 The Beast. Fireball is the only hostile cast of the fight: when it starts, the next one is planned 9.6 to 14.6 s later (the
    -- opening list covers the first one, 8.0 to 13.2 s). It is never a prompt. Flamebreak is a prompt when two or more group members take
    -- fire damage in one frame.
    local boss = {
        id = 3068, map = MAP, zh = "比斯巨兽", en = "The Beast", dungeon = true, spells = {},
        recog = {
            drives = { "fireball" },
            castDur = { 2.9, 3.1 },            -- measured 2.99 to 3.02 s (Fireball cast time)
            fireballNext = { 9.6, 14.6 },      -- measured: start to start of two counted Fireballs 9.65 to 14.58
            castDedupe = 5.0,                  -- engineering: a start within this of the last counted one is a repeat (a cancelled cast is read again 3.6 s later)
            fireSchool = 4,                    -- damage type of fire in UNIT_COMBAT
            burstNeed = 2, burstDedupe = 3.0,  -- engineering: members hit by fire damage in one frame, and the prompt dedupe
            minDur = 0.5,
        },
        mechs = {
            { key = "fireball", spell = 16788, zh = "火球术", en = "Fireball", kind = "list",
              times = { { 8.0, 13.2 } }, bar = true, text = true, sound = false, sev = 1 },
            { key = "burst", spell = 16785, zh = "火焰突变", en = "Flamebreak", kind = "live",
              text = true, sound = true, sev = 2, voice = "scatter" },
        },
    }
    local counts, emit, finishCast, memberOf, trackCast = lib.counts, lib.emit, lib.finishCast, lib.memberOf, lib.trackCast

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
    return boss, mod3068
end)

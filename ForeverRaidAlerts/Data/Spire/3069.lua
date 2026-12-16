local _, ns = ...
ns.DefineBoss(3069, function(lib)
    local MAP = 229

    -- 3069 General Drakkisath. Flamestrike is the only hostile cast of the fight: a prompt at the cast start. Thunderclap is the only nature
    -- damage source on the group: a prompt when a group member takes nature damage.
    local boss = {
        id = 3069, map = MAP, zh = "达基萨斯将军", en = "General Drakkisath", dungeon = true, spells = {},
        recog = {
            castDur = { 2.4, 2.6 },            -- measured 2.49 to 2.52 s (Flamestrike cast time; recorded as dur_ok or dur_off)
            castDedupe = 5.0,                  -- engineering: a cast start within this of the last counted one is the same cast
            natureSchool = 8,                  -- damage type of nature in UNIT_COMBAT
            hitDedupe = 5.0,                   -- engineering: nature damage on a member within this of the last counted one is the same Thunderclap
            minDur = 0.5,
        },
        mechs = {
            { key = "flamestrike", spell = 16419, zh = "烈焰风暴", en = "Flamestrike", kind = "live",
              text = true, sound = true, sev = 2, voice = "watchstep" },
            { key = "thunderclap", spell = 15588, zh = "雷霆一击", en = "Thunderclap", kind = "live",
              text = true, sound = true, sev = 2, voice = "aesoon" },
        },
    }
    local counts, emit, finishCast, memberOf, trackCast = lib.counts, lib.emit, lib.finishCast, lib.memberOf, lib.trackCast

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
    return boss, mod3069
end)

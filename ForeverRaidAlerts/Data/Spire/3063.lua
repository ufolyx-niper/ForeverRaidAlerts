local _, ns = ...
ns.DefineBoss(3063, function(lib)
    local MAP = 229

    -- 3063 Warchief Rend Blackhand (the encounter is Gyth's): Breath of Fire is recorded only, nothing is planned or shown.
    local boss = {
        id = 3063, map = MAP, zh = "大酋长雷德·黑手", en = "Warchief Rend Blackhand", dungeon = true, hidden = true, spells = {},
        roster = { { zh = "盖斯", en = "Gyth" }, { zh = "大酋长雷德·黑手", en = "Warchief Rend Blackhand" } },
        recog = {
            castDur = { 1.95, 2.08 },          -- measured 2.00 to 2.02 s (Breath of Fire cast time)
            minDur = 0.5,
        },
    }
    local finishCast, trackCast = lib.finishCast, lib.trackCast

    -- 3063 Warchief Rend Blackhand (Gyth): Breath of Fire, the cast time is recorded only.
    local R3063 = { name = "3063", trial = nil }
    local mod3063 = {}
    function mod3063.init(r) r.s = { tr = {} } end
    function mod3063.cast(r, short, unit, guid, hostile, level)
        trackCast(r, R3063, "firebreath", r.s.tr, r.rc, short, guid, hostile, level)
    end
    function mod3063.finish(r) finishCast(r, R3063, "firebreath", r.s.tr, r.rc) end
    return boss, mod3063
end)

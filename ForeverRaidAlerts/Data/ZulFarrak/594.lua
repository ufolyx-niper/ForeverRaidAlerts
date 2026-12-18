local _, ns = ...
ns.DefineBoss(594, function()
    -- Forever combat log 2026-12-18 and DBM-Party-Vanilla r275 candidates.
    local S = ns.DungeonSpell
    return {
        id = 594, map = 209, npc = 7273, dungeon = true, zh = "加兹瑞拉", en = "Gahz'rilla",
        spells = {
            S("freeze", 11836, "START"),
            S("slam", 11902, "SUCCEEDED"),
            S("icicle", 11131, "START"),
        },
    }
end)

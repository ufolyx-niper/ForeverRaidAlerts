local _, ns = ...
ns.DefineBoss(596, function()
    -- Forever combat log 2026-12-18 and DBM-Party-Vanilla r275 candidates.
    local S = ns.DungeonSpell
    return {
        id = 596, map = 209, npc = 7272, dungeon = true, zh = "殉教者塞卡", en = "Theka the Martyr",
        spells = {
            S("transform", 11089, "SUCCEEDED"),
            S("plague", 8600, "START"),
        },
    }
end)

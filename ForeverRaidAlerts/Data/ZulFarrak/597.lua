local _, ns = ...
ns.DefineBoss(597, function()
    -- Forever combat log 2026-12-18 and DBM-Party-Vanilla r275 candidates.
    local S = ns.DungeonSpell
    return {
        id = 597, map = 209, npc = 7271, dungeon = true, zh = "巫医祖穆拉恩", en = "Witch Doctor Zum'rah",
        spells = {
            S("wave", 12491, "START", true),
            S("volley", 15245, "START", true),
            S("ward", 11086, "SUCCEEDED"),
            S("bolt", 12739, "START"),
        },
    }
end)

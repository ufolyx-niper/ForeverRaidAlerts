local _, ns = ...
ns.DefineBoss(593, function()
    -- Forever combat log 2026-12-18 and DBM-Party-Vanilla r275 candidates.
    local S = ns.DungeonSpell
    return {
        id = 593, map = 209, npc = 7795, dungeon = true, zh = "水占师维蕾萨", en = "Hydromancer Velratha",
        spells = {
            S("wave", 12491, "START", true),
            S("bolt", 12739, "START"),
            S("volley", 15245, "START", true),
        },
    }
end)

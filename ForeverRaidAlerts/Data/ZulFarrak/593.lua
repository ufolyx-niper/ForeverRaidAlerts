local _, ns = ...
ns.DefineBoss(593, function()
    -- Candidate IDs only. DBM-Party-Vanilla r275, Shared/ZulFarrak.
    local S = ns.DungeonSpell
    return {
        id = 593, map = 209, dungeon = true, zh = "水占师维蕾萨", en = "Hydromancer Velratha",
        spells = {
            S("wave", 12491, "START", true),
        },
    }
end)

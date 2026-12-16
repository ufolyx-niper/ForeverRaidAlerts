local _, ns = ...
ns.DefineBoss(481, function()
    local S = ns.DungeonSpell
    return { id = 481, dungeon = true, map = 329, zh = "苍白的玛勒基", en = "Maleki the Pallid", spells = { S("tomb", 16869, "START") } }
end)

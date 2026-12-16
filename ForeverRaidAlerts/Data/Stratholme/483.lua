local _, ns = ...
ns.DefineBoss(483, function()
    local S = ns.DungeonSpell
    return { id = 483, dungeon = true, map = 329, zh = "吞咽者拉姆斯登", en = "Ramstein the Gorger", spells = { S("knockout", 17307, "SUCCEEDED"), S("trample", 5568, "SUCCEEDED") } }
end)

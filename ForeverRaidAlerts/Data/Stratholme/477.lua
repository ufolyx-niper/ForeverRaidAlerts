local _, ns = ...
ns.DefineBoss(477, function()
    local S = ns.DungeonSpell
    return { id = 477, dungeon = true, map = 329, zh = "档案管理员加尔福特", en = "Instructor Galford", spells = { S("winds", 17293, "START"), S("nova", 17366, "SUCCEEDED") } }
end)

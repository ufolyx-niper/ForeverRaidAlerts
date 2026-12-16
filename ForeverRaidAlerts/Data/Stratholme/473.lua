local _, ns = ...
ns.DefineBoss(473, function()
    local S = ns.DungeonSpell
    return { id = 473, dungeon = true, map = 329, zh = "弗雷斯特恩", en = "Hearthsinger Forresten", spells = { S("lullaby", 16798, "START", true) } }
end)

local _, ns = ...
ns.DefineBoss(482, function()
    local S = ns.DungeonSpell
    return { id = 482, dungeon = true, map = 329, zh = "巴瑟拉斯镇长", en = "Magistrate Barthilas", spells = { S("pummel", 10887, "SUCCEEDED"), S("blow", 14099, "SUCCEEDED") } }
end)

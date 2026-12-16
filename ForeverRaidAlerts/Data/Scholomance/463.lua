local _, ns = ...
ns.DefineBoss(463, function()
    local S = ns.DungeonSpell
    return { id = 463, map = 289, zh = "黑暗院长加丁", en = "Darkmaster Gandling", dungeon = true, spells = { S("portal", 17950, "SUCCEEDED") } }
end, 2801)

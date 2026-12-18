local _, ns = ...
ns.DefineBoss(478, function()
    local S = ns.DungeonSpell
    return { id = 478, roster = { { zh = "大十字军战士达索汉", en = "Grand Crusader Dathrohan" } }, dungeon = true, map = 329, zh = "巴纳扎尔", en = "Balnazzar", spells = { S("domination", 17405, "SUCCEEDED"), S("scream", 13704, "SUCCEEDED") } }
end)

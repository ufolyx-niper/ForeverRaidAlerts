local _, ns = ...
ns.DefineBoss(476, function()
    local S = ns.DungeonSpell
    return { id = 476, dungeon = true, map = 329, zh = "指挥官玛洛尔", en = "Commander Malor", spells = { S("volley", 15245, "START", true), S("smash", 12734, "SUCCEEDED") } }
end)

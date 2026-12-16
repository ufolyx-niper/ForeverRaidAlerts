local _, ns = ...
ns.DefineBoss(480, function()
    local S = ns.DungeonSpell
    return { id = 480, dungeon = true, map = 329, zh = "奈鲁布恩坎", en = "Nerub'enkan", spells = { S("scarab", 17235, "START"), S("pierce", 6016, "SUCCEEDED") } }
end)

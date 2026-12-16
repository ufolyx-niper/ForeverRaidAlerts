local _, ns = ...
ns.DefineBoss(475, function()
    local S = ns.DungeonSpell
    return { id = 475, dungeon = true, map = 329, zh = "希望破坏者威利", en = "Willey Hopebreaker", spells = { S("rifleman", 17279, "SUCCEEDED") } }
end)

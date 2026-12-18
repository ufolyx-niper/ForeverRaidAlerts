local _, ns = ...
ns.DefineBoss(599, function()
    -- Both entry points track the same two actors and use the same switches.
    local pair = assert(ns.bosses[598])
    return {
        id = 599, map = 209, dungeon = true, zh = "暗影祭司塞瑟斯", en = "Shadowpriest Sezz'ziz",
        shared = 598, roster = pair.roster, spells = pair.spells,
    }
end)

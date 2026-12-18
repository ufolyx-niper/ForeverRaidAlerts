local _, ns = ...
ns.DefineBoss(600, function()
    return {
        id = 600, map = 209, dungeon = true, zh = "乌克兹·沙顶", en = "Chief Ukorz Sandscalp",
        roster = {
            { npc = 7267, zh = "乌克兹·沙顶", en = "Chief Ukorz Sandscalp" },
            { npc = 7797, zh = "卢兹鲁", en = "Ruuzlu" },
        },
        -- Routine instant cleaves and stance changes stay in the raw log.
        spells = {},
    }
end)

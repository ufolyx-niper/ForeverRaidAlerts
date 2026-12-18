local _, ns = ...
ns.DefineBoss(600, function()
    return {
        id = 600, map = 209, dungeon = true, zh = "乌克兹·沙顶", en = "Chief Ukorz Sandscalp",
        roster = {
            { zh = "乌克兹·沙顶", en = "Chief Ukorz Sandscalp" },
            { zh = "卢兹鲁", en = "Ruuzlu" },
        },
        -- Enrage is an aura, not a cast. Do not invent a cast time.
        spells = {},
    }
end)

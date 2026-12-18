local _, ns = ...
ns.DefineBoss(598, function()
    -- Candidate IDs only. DBM-Party-Vanilla r275, Shared/ZulFarrak.
    local S = ns.DungeonSpell
    return {
        id = 598, map = 209, dungeon = true, zh = "耐克鲁姆和暗影祭司塞瑟斯", en = "Nekrum Gutchewer and Shadowpriest Sezz'ziz",
        roster = {
            { npc = 7796, zh = "耐克鲁姆", en = "Nekrum Gutchewer" },
            { npc = 7275, zh = "暗影祭司塞瑟斯", en = "Shadowpriest Sezz'ziz" },
        },
        spells = {
            S("renew", 8362, "START", true),
            S("heal", 12039, "START", true),
            S("scream", 13704, "SUCCEEDED"),
        },
    }
end)

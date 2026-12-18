local _, ns = ...
ns.DefineBoss(596, function()
    -- Candidate IDs only. DBM-Party-Vanilla r275, Shared/ZulFarrak.
    local S = ns.DungeonSpell
    return {
        id = 596, map = 209, dungeon = true, zh = "殉教者塞卡", en = "Theka the Martyr",
        spells = {
            S("transform", 11089, "SUCCEEDED"),
        },
    }
end)

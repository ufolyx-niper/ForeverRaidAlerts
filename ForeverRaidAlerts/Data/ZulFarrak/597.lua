local _, ns = ...
ns.DefineBoss(597, function()
    -- Candidate IDs only. DBM-Party-Vanilla r275, Shared/ZulFarrak.
    local S = ns.DungeonSpell
    return {
        id = 597, map = 209, dungeon = true, zh = "巫医祖穆拉恩", en = "Witch Doctor Zum'rah",
        spells = {
            S("wave", 12491, "START", true),
            S("volley", 15245, "START", true),
            S("ward", 11086, "SUCCEEDED"),
        },
    }
end)

local _, ns = ...
ns.DefineBoss(594, function()
    -- Candidate IDs only. DBM-Party-Vanilla r275, Shared/ZulFarrak.
    local S = ns.DungeonSpell
    return {
        id = 594, map = 209, dungeon = true, zh = "加兹瑞拉", en = "Gahz'rilla",
        spells = {
            S("freeze", 11836, "START"),
            S("slam", 11902, "SUCCEEDED"),
        },
    }
end)

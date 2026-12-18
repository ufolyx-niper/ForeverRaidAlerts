local _, ns = ...
ns.DefineBoss(595, function()
    -- Candidate IDs only. DBM-Party-Vanilla r275, Shared/ZulFarrak.
    local S = ns.DungeonSpell
    return {
        id = 595, map = 209, dungeon = true, zh = "安图苏尔", en = "Antu'sul",
        spells = {
            S("selfheal", 11895, "START", true),
            S("allyheal", 15982, "START", true),
            S("ward", 4971, "START"),
            S("totem", 8376, "START"),
            S("minions", 11894, "SUCCEEDED"),
        },
    }
end)

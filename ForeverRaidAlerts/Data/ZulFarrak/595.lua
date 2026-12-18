local _, ns = ...
ns.DefineBoss(595, function()
    -- Forever combat log 2026-12-18 and DBM-Party-Vanilla r275 candidates.
    local S = ns.DungeonSpell
    return {
        id = 595, map = 209, npc = 8127, dungeon = true, zh = "安图苏尔", en = "Antu'sul",
        spells = {
            S("selfheal", 11895, "START", true),
            S("allyheal", 15982, "START", true),
            S("ward", 11899, "START"),
            S("totem", 8376, "START"),
            S("minions", 11894, "SUCCEEDED"),
            S("flash", 17843, "START"),
            S("chain", 15659, "START"),
        },
    }
end)

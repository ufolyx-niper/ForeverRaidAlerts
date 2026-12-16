local _, ns = ...
ns.DefineBoss(3062, function()
    local MAP = 229

    -- 3062 and 3070: no rule, record and capture only.
    return { id = 3062, map = MAP, zh = "烈焰卫士艾博希尔", en = "Pyroguard Emberseer", dungeon = true, hidden = true, spells = {} }
end)

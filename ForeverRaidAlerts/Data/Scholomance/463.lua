local _, ns = ...
local S = ns.DungeonSpell
local d = { ids = { 463, 2801 }, map = 289, zh = "黑暗院长加丁", en = "Darkmaster Gandling", spells = { S("portal", 17950, "SUCCEEDED") } }
for _, id in ipairs(d.ids) do
    ns.Boss({ id = id, map = d.map, zh = d.zh, en = d.en, dungeon = true, spells = d.spells, shared = d.ids[1] ~= id and d.ids[1] or nil })
end

local _, ns = ...
-- Candidate spell ids and their event, from DBM-Party-Vanilla Shared/Scholomance_Old and Shared/Stratholme
-- (the RegisterEventsInCombat lines). Trial only: whether the ids are readable on this client is not verified.
-- on = "START": cast bar + text. on = "SUCCEEDED": text only. kick = interruptible per DBM.
local function S(key, spell, on, kick)
    return { key = key, spell = spell, on = on, kick = kick, bar = on == "START", text = true, sound = true, sev = 2 }
end
local SCHOLO, STRAT = 289, 329
local defs = {
    { ids = { 463, 2801 }, map = SCHOLO, zh = "黑暗院长加丁", en = "Darkmaster Gandling", spells = { S("portal", 17950, "SUCCEEDED") } },
    { ids = { 478 }, map = STRAT, zh = "巴纳扎尔", en = "Balnazzar", spells = { S("domination", 17405, "SUCCEEDED"), S("scream", 13704, "SUCCEEDED") } },
    { ids = { 476 }, map = STRAT, zh = "指挥官玛洛尔", en = "Commander Malor", spells = { S("volley", 15245, "START", true), S("smash", 12734, "SUCCEEDED") } },
    { ids = { 473 }, map = STRAT, zh = "弗雷斯特恩", en = "Hearthsinger Forresten", spells = { S("lullaby", 16798, "START", true) } },
    { ids = { 477 }, map = STRAT, zh = "档案管理员加尔福特", en = "Instructor Galford", spells = { S("winds", 17293, "START"), S("nova", 17366, "SUCCEEDED") } },
    { ids = { 482 }, map = STRAT, zh = "巴瑟拉斯镇长", en = "Magistrate Barthilas", spells = { S("pummel", 10887, "SUCCEEDED"), S("blow", 14099, "SUCCEEDED") } },
    { ids = { 481 }, map = STRAT, zh = "苍白的玛勒基", en = "Maleki the Pallid", spells = { S("tomb", 16869, "START") } },
    { ids = { 480 }, map = STRAT, zh = "奈鲁布恩坎", en = "Nerub'enkan", spells = { S("scarab", 17235, "START"), S("pierce", 6016, "SUCCEEDED") } },
    { ids = { 483 }, map = STRAT, zh = "吞咽者拉姆斯登", en = "Ramstein the Gorger", spells = { S("knockout", 17307, "SUCCEEDED"), S("trample", 5568, "SUCCEEDED") } },
    { ids = { 475 }, map = STRAT, zh = "希望破坏者威利", en = "Willey Hopebreaker", spells = { S("rifleman", 17279, "SUCCEEDED") } },
}
local seen = {}
for _, d in ipairs(defs) do
    for _, id in ipairs(d.ids) do
        seen[id] = true
        ns.Boss({ id = id, map = d.map, zh = d.zh, en = d.en, dungeon = true, spells = d.spells, shared = d.ids[1] ~= id and d.ids[1] or nil })
    end
end
-- Remaining encounters of both dungeons: no candidates, record only (plus the unnamed cast bar trial).
local function rest(map, from, to)
    for id = from, to do
        if not seen[id] then seen[id] = true; ns.Boss({ id = id, map = map, dungeon = true, spells = {}, hidden = true }) end
    end
end
rest(SCHOLO, 451, 463); rest(SCHOLO, 2801, 2813)
rest(STRAT, 472, 484); rest(STRAT, 1885, 1885); rest(STRAT, 3760, 3760)

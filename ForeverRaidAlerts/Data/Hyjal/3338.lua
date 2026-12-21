local _, ns = ...
ns.DefineBoss(3338, function()
    local function T(zh, en) return { zh = zh, en = en } end
    local FIT = "时间表重算-1.3.4.md"
    local TAIL = "尾项窗口-1.6.5.json"
    local COV = "海加尔窗口-1.6.4.json"
    local MAP = 2981

    -- 3338 Old Gloomlurker. Chinese encounter names follow the zhCN achievement wording (cross-checked against two sources;
    -- 3337, 3339 and 3344 also against local combat logs).
    return {
        -- Local casts and sources, 2026-12-11 to 17. Public signals only.
        observe={spell=1315307,npc=250070,key="beseech",lock=30,span=3},
        id = 3338, map = MAP, zh = "老暮暗潜伏者", en = "Old Gloomlurker",
        -- 1.6.5: Gruesome Wail is recognised from the group: physical damage (school 1) on 7 members in one frame, at most once in 10 s. The next
        -- wail is rolled on (advance, gap measured as the start of a wail to the next start, at most 30 s). The windows of the list are the whole fixed
        -- table, one per round, as measured in 14 public fights (the last one has 2 fights: a guess).
        recog = {
            drives = { "gruesome" },
            hit = { school = 1, need = 7, dedupe = 10.0, key = "gruesome", gap = { 13.7, 25.0 } },
        },
        brief = {
            TANK = {
                T("留在水面范围内拉首领，离开水面会重置战斗。", "Hold the boss inside the water area. Leaving the water resets the fight."),
                T("悲哀之击之后是否换坦，按团队约定。", "Whether to swap tanks after Mournful Blow follows your raid's plan."),
                T("首领周围出现小怪时，把首领拉离小怪。", "When adds appear around the boss, pull the boss away from them."),
            },
            HEALER = {
                T("迷雾小怪存活时全团持续掉血，开群疗。", "While the mist adds live, the whole raid takes steady damage. Use group healing."),
                T("阴森哀嚎每约 19 秒一次，站位按团队约定。", "Gruesome Wail comes about every 19 seconds. Stand where your raid agreed."),
                T("哀嚎之后先补近战。", "After each wail, heal the melee players first."),
            },
            DAMAGER = {
                T("召唤读条后立刻找到并集火迷雾小怪。", "After the summon cast, find the mist adds at once and focus them."),
                T("迷雾小怪活着，全团每两秒受伤。", "While the mist adds live, the raid takes damage every two seconds."),
                T("不要离开水面。", "Do not leave the water."),
            },
        },
        mechs = {
            { key = "beseech", spell = 1315307, zh = "祈求迷雾", en = "Beseech the Mists", kind = "cycle", first = { 29.2, 31.3 }, gap = { 43.6, 43.7 },
              bar = true, text = true, sound = true, sev = 2, say = { TANK = "mobsoon", DAMAGER = "mobsoon", HEALER = "aesoon" }, src = FIT, n = 17,
              act = { TANK = T("拉首领离开小怪", "Pull the boss off the adds"), HEALER = T("小怪在场持续掉血", "Steady damage while adds live"), DAMAGER = T("立刻转火小怪", "Switch to the adds now") },
              follow = {
                  -- guess: follows beseech
                  { key = "fog", spell = 1289927, zh = "复苏之雾", en = "Revitalizing Mist", off = { 3.0, 5.0 },
                    bar = false, text = true, sound = false, sev = 2, lead = 25, role = { TANK = true }, src = COV, n = 14, guess = true,      -- 1.6.5: the mist does not come every time: text only
                    act = { TANK = T("拉首领离开迷雾", "Pull the boss out of the mist") } },
              } },
            { key = "mournful", spell = 1306438, zh = "悲哀之击", en = "Mournful Blow", kind = "cycle", first = { 35.0, 37.0 }, gap = { 35.1, 35.2 },
              bar = true, text = true, sound = true, sev = 2, role = { TANK = true, HEALER = true }, say = { TANK = "pushbackincoming" }, src = FIT, n = 17,
              act = { TANK = T("防击退，准备接怪", "Brace for the knockback, pick up adds"), HEALER = T("抬满坦克", "Top up the tank") } },
            { key = "gruesome", spell = 1271848, zh = "阴森哀嚎", en = "Gruesome Wail", kind = "list", times = { { 15.6, 20.3 }, { 33.9, 57.7 }, { 49.8, 92.1 }, { 69.2, 110.1 }, { 88.6, 128.3 }, { 106.7, 159.0 }, { 126.7, 197.7 }, { 147.8, 187.7 }, { 164.8, 193.2 }, { 185.4, 195.3 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, role = { HEALER = true }, voice = "aesoon", src = TAIL, n = 14, guess = true,
              act = { HEALER = T("抬满全团", "Top up the raid") } },
        },
    }
end)

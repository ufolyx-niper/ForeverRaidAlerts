local _, ns = ...
-- Hyjal Summit encounters other than 3337 (Bandalar.lua) and 3344 (Decay.lua).
-- brief: briefing card, three lines per role, from 证据/机制表/<id>.md section 2 ("开打前要点卡"). Every encounter has one.
-- mechs: since 1.6.4 every boss ability that matters has a mechanism (证据/覆盖/海加尔-1.6.4.csv lists them all). Windows come from
-- two tools. tools/fit_cycles.py (证据/调查/时间表重算-1.3.4.md) fits a cycle (first and gap) only when at least 8 fights agree, at
-- least 95 percent of the casts fall inside the windows and the window at round 6 is narrow, otherwise a list of fixed opening
-- moments; src = FIT marks these. tools/cover_windows.py (证据/覆盖/海加尔窗口-1.6.4.json) writes a list with one window per round
-- seen in at least three public fights (src = COV, guess = true where the rounds are assumed); lead = 25 shows its bars early.
-- Mechanisms that only a recognition can place have kind "list" with empty times (planned by TimelinePlan) or kind "live" (a prompt
-- without a bar).
-- src names the evidence file the windows come from; n is the number of fights in the fit (public kills plus local pulls).
-- kind "event": no prediction. It fires when Signals.lua recognises the shape of the cast (see pattern on the boss).
-- act: one action sentence per audience (TANK, HEALER, DAMAGER, ALL), only where the sentence holds for the whole role.
-- voice: key of a voice pack clip (plan 11.1: the mechanism then has sound = true and plays it at the start of its window) (Data/VoiceKeys.lua lists the keys and packs that have the file).
local function T(zh, en) return { zh = zh, en = en } end
local FIT = "时间表重算-1.3.4.md"
local TAIL = "尾项窗口-1.6.5.json"
local COV = "海加尔窗口-1.6.4.json"
local MAP = 2981

-- 3338 Old Gloomlurker. Chinese encounter names follow the zhCN achievement wording (cross-checked against two sources;
-- 3337, 3339 and 3344 also against local combat logs).
ns.Boss({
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
})

-- 3339 Time-Lost Battalion. Three bosses swap by health; their abilities count from the moment each one enters. The add wave is a cycle from the
-- recorded yells; Avalanche Wave and Boulder Toss are planned by the yell recognition (RecogYell) and are empty lists until it fires.
ns.Boss({
    id = 3339, map = MAP, zh = "迷时军团", en = "Time-Lost Battalion",
    -- 1.6.4: Boulder Toss and Avalanche Wave are told apart by when the monster yell arrives (only the arrival time is used, never the text).
    -- A yell 0.24 to 0.42 s before the cast start: Boulder Toss. A yell 0.06 to 0.27 s after the start: Avalanche Wave; with no yell, a cast
    -- that is still running 3.3 s after its start is taken for Avalanche Wave. The offsets are cast start to the next cast start (public fights).
    recog = {
        drives = { "avalanche", "boulder", "curse", "meta", "metaend", "aegis" },
        yellBefore = { 0.24, 0.42 }, yellAfter = { 0.06, 0.27 }, fallback = 3.3,
        -- 1.6.5: a boss level cast that succeeds after 1.5 s is Fel Kindling, after 3.0 s Metamorphosis (public fights: 1.49 to 1.53 and 2.98 to 3.02 s).
        -- Fel Kindling corrects the first Metamorphosis that is still to come (offset from the cast start, WCL 2026-12-15); Metamorphosis plans the end
        -- of the form from the cast start (the end of the form is a key of its own).
        aegisDedupe = 25.0, aegisCycle = 70.0, aegisAfter = { { 41.2, 55.0 }, { 145.6, 168.0 }, { 129.7, 220.0 } },
        kindDur = { 1.35, 1.7 }, metaDur = { 2.9, 3.15 }, metaAfterKindling = { 10.8, 35.2 }, metaEnd = { 14.4, 23.2 },
        avalancheNext = { 25.4, 32.8 },
        boulderAfterAvalanche = { 6.5, 17.4 }, boulderAfterBoulder = { 15.7, 33.1 },
        -- 1.6.5: cast start to the next Mountain's Curse (public: 50 of 61 and 26 of 33 inside); the first curse after the second and later Fel Kindling
        curseAfterBoulder = { 4.2, 13.4 }, curseAfterAvalanche = { 5.1, 14.7 }, curseAfterKindling = { 31.5, 63.1 },
    },
    brief = {
        TANK = {
            T("新首领上场时，没拉首领的坦克立刻接住它。", "When a new boss steps in, the tank not holding a boss picks it up at once."),
            T("瓦洛里安变回人形与回场时仇恨清零，立刻嘲讽。", "Vaelorian's threat resets when he turns back to human form and when he returns. Taunt at once."),
            T("让巴萨图斯背对团队，投掷巨石只打正面。", "Face Basaltus away from the raid. Boulder Toss only hits the front."),
        },
        HEALER = {
            T("恶魔变形期间全团持续受伤，开群疗。", "During Metamorphosis the whole raid takes steady damage. Use group healing."),
            T("邪能薪火每轮点四至五人，驱散魔法；奥术绽放先让人跑出人群再驱散。", "Fel Kindling marks four to five players each round. Dispel magic. For Arcane Bloom, the player runs out of the group first, then dispel."),
            T("阿斯特蕾亚在场时留意全团血量，提前抬血。", "While Astraea is active, watch raid health and raise it in advance."),
        },
        DAMAGER = {
            T("新首领上场时，转火顺序按团队约定。", "When a new boss steps in, follow your raid's target order."),
            T("阿斯特蕾亚开盾时，全力打破棱彩神盾。", "When Astraea shields, break Prismatic Aegis with everything you have."),
            T("永远不站巴萨图斯正面，被点名的人离开人群。", "Never stand in front of Basaltus. A marked player leaves the group."),
        },
    },
    mechs = {
        -- first 19.9 to 20.5 s; recorded yells are 59.64 to 60.36 s apart (7 recorder fights)
        { key = "bear", spell = 1294092, ownName = true, zh = "小怪波次", en = "Add wave", kind = "cycle", first = { 19.9, 20.5 }, gap = { 60.0, 60.0 },
          bar = true, text = true, sound = true, sev = 2, say = { TANK = "mobsoon", DAMAGER = "mobsoon" }, src = "WoWCombatLog-121226_211157.txt", n = "local log",
          act = { TANK = T("接住小怪", "Pick up the adds"), HEALER = T("留意副坦，准备解毒", "Watch the off-tank, ready to cure"), DAMAGER = T("转火小怪，打断弓箭手", "Kill the adds, kick the archers") } },
        { key = "kindling", spell = 1290729, zh = "邪能薪火", en = "Fel Kindling", kind = "list", times = { { 10.9, 17.4 }, { 155.4, 241.3 } },
          bar = true, text = true, sound = true, sev = 2, say = { HEALER = "dispelnow", ALL = "scatter" }, src = TAIL, n = 14,
          act = { HEALER = T("立即驱散魔法", "Dispel magic now"), ALL = T("分散站位", "Spread out") } },
        { key = "meta", spell = 1291019, zh = "恶魔变形", en = "Metamorphosis", kind = "list", times = { { 30.0, 52.6 }, { 178.5, 263.2 } },
          bar = true, text = true, sound = true, sev = 2, say = { HEALER = "aesoon", ALL = "scatter" }, src = TAIL, n = 14,
          act = { TANK = T("分散，开减伤", "Spread out, use a defensive"), HEALER = T("分散，开群疗", "Spread out, use group heals"), ALL = T("分散站位", "Spread out") } },
        -- 1.6.5: the end of the form is its own key (it was a follow-up of Metamorphosis, which put its start at the lower edge of a window that is
        -- 22 s wide, long before the form began). Fixed table: the end of the form from the pull, public fights; the recognition of the cast of
        -- Metamorphosis corrects the round that is still to come.
        { key = "metaend", spell = 1291019, ownName = true, zh = "变形结束", en = "Metamorphosis ends", kind = "list", times = { { 46.5, 61.5 }, { 182.9, 276.1 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, role = { TANK = true }, voice = "swapsoon", src = TAIL, n = 14,
          act = { TANK = T("仇恨重置，重新接怪", "Threat reset, pick him up again") } },
        -- public 36.2 to 50.6 s, local log 48.2 to 55.5 s
        { key = "basaltus", zh = "巴萨图斯上场", en = "Basaltus enters", kind = "list", times = { { 36.2, 55.5 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, say = { TANK = "swapsoon", DAMAGER = "phasechange" }, src = COV, n = 14, guess = true,
          act = { TANK = T("准备接住新首领", "Get ready to take the new boss"), HEALER = T("准备解除诅咒", "Get ready to remove curses"), DAMAGER = T("按约定转火", "Switch targets as agreed") } },
        -- 1.6.5: a mechanism of its own (it was a follow-up of Basaltus enters, which gave one curse a fight of the 7 to 8 there are). The first one is counted
        -- from the pull; the next ones come after every Boulder Toss and Avalanche Wave that is recognised, the first one of the later cycle after the Fel Kindling
        { key = "curse", spell = 1313152, zh = "山脉诅咒", en = "Mountain's Curse", kind = "list", times = { { 39.0, 64.4 } },
          bar = true, text = true, sound = false, sev = 2, lead = 25, role = { HEALER = true }, src = COV, n = 14,
          act = { HEALER = T("优先解巨石路径上的人", "Cleanse players in the boulder path first") } },
        -- public 87.9 to 128.7 s, local log 121.8 to 151.3 s
        { key = "astraea", zh = "阿斯特蕾亚上场", en = "Astraea enters", kind = "list", times = { { 87.9, 151.3 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, say = { TANK = "swapsoon" }, src = COV, n = 14, guess = true,
          act = { TANK = T("准备接住新首领", "Get ready to take the new boss"), HEALER = T("留减伤，准备群疗", "Save defensives, ready group heals"), DAMAGER = T("准备打破护盾", "Get ready to break the shield") } },
        { key = "aegis", spell = 1291148, zh = "棱彩神盾", en = "Prismatic Aegis", kind = "list", times = { { 114.5, 160.3 }, { 157.1, 248.8 }, { 335.8, 362.6 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, say = { DAMAGER = "attackshield", HEALER = "aesoon", TANK = "attackshield" }, src = TAIL, n = 14, guess = true,
          act = { TANK = T("稳住首领，躲开地面", "Hold the boss, avoid the ground"), HEALER = T("开群疗，躲开地面", "Use group heals, avoid the ground"), DAMAGER = T("全力打破护盾", "Break the shield with everything") } },
        -- public 143.2 to 227.3 s, local log 201.1 to 246.0 s
        { key = "return", zh = "瓦洛里安回场", en = "Vaelorian returns", kind = "list", times = { { 143.2, 246.0 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, say = { TANK = "swapsoon" }, src = COV, n = 14, guess = true,
          act = { TANK = T("准备接回首领", "Get ready to take the boss back"), HEALER = T("留意新坦克", "Watch the new tank"), DAMAGER = T("等坦克接稳再打", "Wait for the tank to settle") } },
        { key = "bouldernow", spell = 1291084, zh = "投掷巨石", en = "Boulder Toss", kind = "live",
          text = true, sound = true, sev = 3, voice = "frontal", src = COV, n = 14,
          act = { TANK = T("首领背对团队", "Face away from the raid"), ALL = T("横向躲开巨石", "Step sideways out of the boulder line") } },
        { key = "avalanchenow", spell = 1291107, zh = "雪崩之浪", en = "Avalanche Wave", kind = "live",
          text = true, sound = true, sev = 3, voice = "pushbackincoming", src = COV, n = 14,
          act = { HEALER = T("即将击飞，准备群疗", "Knockback soon, ready group heals"), ALL = T("即将击飞，站好位置", "Knockback soon, hold your position") } },
        -- planned after the avalanche is recognised {25.4, 32.8}
        { key = "avalanche", spell = 1291107, ownName = true, zh = "下一次雪崩", en = "Next avalanche", kind = "list", times = {},
          bar = true, text = false, sound = false, sev = 2, lead = 25, src = COV, n = 14 },
        -- planned after a recognition: after an avalanche {6.5, 17.4}, after a boulder {15.7, 33.1}
        { key = "boulder", spell = 1291084, ownName = true, zh = "下一次巨石", en = "Next boulder", kind = "list", times = {},
          bar = true, text = false, sound = false, sev = 2, lead = 25, role = { TANK = true }, src = COV, n = 14 },
        -- 1.6.5: the channel of the boss (first valid arrival, 25 s dedupe); the voice is the one of aegis
        { key = "aegisnow", spell = 1291148, ownName = true, zh = "棱彩神盾", en = "Prismatic Aegis", kind = "live",
          text = true, sound = true, sev = 3, say = { DAMAGER = "attackshield", HEALER = "aesoon", TANK = "attackshield" }, src = TAIL, n = "local log",
          act = { TANK = T("稳住首领，躲开地面", "Hold the boss, avoid the ground"), HEALER = T("开群疗，躲开地面", "Use group heals, avoid the ground"), DAMAGER = T("全力打破护盾", "Break the shield with everything") } },
    },
})

-- 3340 Sylvestris Dusksong. Two health thresholds (about 79% and 59%). Charged Shot has a live prompt (chargednow) from the long cast recognition.
ns.Boss({
    id = 3340, map = MAP, zh = "希尔维斯翠丝·暮歌", en = "Sylvestris Dusksong",
    -- 1.6.4: a boss level cast still running 2.3 s after its start is Charged Shot (a four second cast; the other casts end sooner).
    -- 1.6.5: the casts are named at their success by duration (Charged Shot 4.0 s, Ricochet 2.0 s, public fights 3.98 to 4.03 and 1.97 to 2.05 s) and
    -- roll their own table (advance, gap = the start of a successful cast to the next start). Before the second boss joins only the next round is
    -- planned (openRounds = 0). Two boss level nameplates at once inside [from, to] are the second boss: Charged Shot and Ricochet are cleared (they
    -- are not cast while both bosses are up) and Ruination and Storm Leap take the rounds counted from that moment (the rounds of the fixed table are
    -- taken over by index). The first success after the silence (quiet seconds, or the clear above) starts the third phase by itself.
    recog = {
        drives = { "charged", "ricochet", "ruin", "leap" },
        long = { { key = "chargednow", after = 2.3, dedupe = 5.0 } },
        casts = {
            { key = "charged", dur = { 3.8, 4.2 }, gap = { 14.5, 20.8 }, quiet = 40, openRounds = 0, phase = "p3" },
            { key = "ricochet", dur = { 1.8, 2.2 }, gap = { 8.1, 17.1 }, quiet = 40, openRounds = 0, phase = "p3" },
        },
        twin = { from = 45.0, to = 80.0, anchorAfter = 0.8, clear = { "charged", "ricochet" },
            append = { { key = "ruin", phase = "twin", adopt = true, offs = { { 10.9, 17.1 }, { 35.1, 42.6 }, { 58.2, 70.5 }, { 83.7, 96.0 }, { 106.8, 122.3 }, { 131.0, 146.5 }, { 157.7, 171.2 }, { 181.1, 195.8 }, { 204.2, 220.9 }, { 227.7, 245.1 }, { 254.1, 269.3 } } },
                       { key = "leap", phase = "twin", adopt = true, offs = { { 9.6, 15.8 }, { 25.5, 32.8 }, { 41.2, 49.7 }, { 55.8, 66.8 }, { 72.8, 82.6 }, { 88.6, 100.8 }, { 104.4, 117.8 }, { 120.2, 133.5 }, { 134.7, 149.3 }, { 149.7, 165.1 }, { 165.1, 182.0 }, { 182.1, 196.8 }, { 197.9, 213.8 }, { 213.7, 229.6 }, { 229.5, 245.3 }, { 245.2, 261.0 }, { 261.0, 275.4 }, { 276.8, 291.6 } } } } },
    },
    brief = {
        TANK = {
            T("Charged Shot 读条四秒，一开始就开减伤。", "Charged Shot is a four second cast. Use a defensive cooldown from the start."),
            T("Stormwraith 落地时，副坦立刻接住并贴近她。", "When Stormwraith lands, the off-tank picks her up at once and stays close to her."),
            T("被 Charged Shot 击退后，另一个坦克接手首领。", "After a Charged Shot knockback, the other tank takes the boss."),
        },
        HEALER = {
            T("指定解诅咒的人，Ruination 到期有延迟大伤害。", "Assign who removes curses. Ruination deals heavy delayed damage when it expires."),
            T("Charged Shot 读条前给坦克套盾。", "Shield the tank before Charged Shot is cast."),
            T("Ricochet 每次都打团队，读条后补血。", "Ricochet hits the raid every time. Heal after the cast."),
        },
        DAMAGER = {
            T("Rain of Arrows 落在脚下，立刻走出。", "Move out of Rain of Arrows at once when it lands at your feet."),
            T("Ricochet 读条前拉开间距，躲完不要重新叠在一起。", "Spread out before Ricochet is cast and do not stack up again afterwards."),
            T("双首领开场带护盾，Elune's Grace 出现后也一样，打没有护盾的一个，持续伤害两边都挂。", "Both bosses start with a shield, and again after Elune's Grace. Attack the one without a shield and apply damage over time to both."),
        },
    },
    mechs = {
        { key = "charged", spell = 1272771, zh = "Charged Shot", en = "Charged Shot", kind = "list", times = { { 10.5, 14.8 }, { 27.6, 33.0 }, { 43.7, 48.8 }, { 60.5, 60.6 } },
          bar = true, text = true, sound = true, sev = 2, role = { TANK = true, HEALER = true }, say = { TANK = "slamincoming" }, src = TAIL, n = 14,
          act = { TANK = T("开减伤，防击退", "Use a defensive, brace for the knockback"), HEALER = T("抬满坦克", "Top up the tank") } },
        { key = "chargednow", spell = 1272771, zh = "Charged Shot", en = "Charged Shot", kind = "live",
          text = true, sound = true, sev = 2, role = { TANK = true, HEALER = true }, say = { TANK = "defensive" }, src = COV, n = 14,
          act = { TANK = T("开减伤，防击退", "Use a defensive, brace for the knockback"), HEALER = T("抬满坦克", "Top up the tank") } },
        { key = "ricochet", spell = 1272758, zh = "弹射", en = "Ricochet", kind = "list", times = { { 8.7, 16.7 }, { 18.4, 26.4 }, { 28.8, 37.4 }, { 38.5, 51.0 }, { 49.8, 58.2 }, { 61.7, 61.8 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "scatter", src = TAIL, n = 14,
          act = { HEALER = T("分散，准备群疗", "Spread out, ready group heals"), ALL = T("分散站位", "Spread out") } },
        -- public first events 49.9 to 67.9 s
        { key = "phase2", spell = 1272794, ownName = true, zh = "双首领", en = "Two bosses", kind = "list", times = { { 49.9, 67.9 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "phasechange", src = COV, n = 14, guess = true,
          act = { TANK = T("接住另一名首领", "Pick up the other boss"), HEALER = T("转看新坦克", "Watch the new tank"), DAMAGER = T("转火无盾目标", "Attack the target without a shield") } },
        -- WCL 2026-12-15: offsets from the second boss joining (10.9-17.0, 35.2-42.5, 58.3-70.4, 83.8-95.9, 106.8-122.2) added to the two boss window 49.9 to 67.9; overlaps cut at the middle
        { key = "ruin", spell = 1272973, zh = "毁灭诅咒", en = "Ruination", kind = "list", times = { { 63.2, 80.0 }, { 88.7, 104.4 }, { 112.5, 130.1 }, { 137.3, 155.6 }, { 161.0, 182.3 }, { 185.3, 207.8 }, { 210.0, 234.5 }, { 235.0, 257.6 }, { 263.0, 281.9 }, { 288.5, 305.0 }, { 314.1, 328.0 }, { 338.5, 338.6 } },
          bar = true, text = true, sound = false, sev = 2, lead = 25, role = { HEALER = true }, src = TAIL, n = 14, guess = true,
          act = { HEALER = T("准备解除诅咒", "Get ready to remove curses") } },
        { key = "leap", spell = 1272959, zh = "风暴之跃", en = "Storm Leap", kind = "list", times = { { 60.6, 82.5 }, { 77.6, 97.1 }, { 92.4, 114.1 }, { 109.4, 130.3 }, { 125.1, 146.8 }, { 140.9, 164.1 }, { 155.5, 181.1 }, { 172.4, 196.9 }, { 189.4, 211.5 }, { 205.1, 227.1 }, { 222.1, 243.1 }, { 238.2, 260.1 }, { 260.6, 277.1 }, { 278.8, 292.8 }, { 294.6, 308.6 }, { 309.3, 325.6 }, { 326.3, 335.4 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "scatter", src = TAIL, n = 14, guess = true,
          act = { HEALER = T("分散，准备群疗", "Spread out, ready group heals"), ALL = T("分散站位", "Spread out") } },
        -- public 99.5 to 138.3 s
        { key = "aura", spell = 1307007, zh = "闪电光环", en = "Lightning Aura", kind = "list", times = { { 99.0, 139.0 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "scatter", src = COV, n = 14, guess = true,
          act = { HEALER = T("持续群疗", "Keep group healing"), ALL = T("分散站位", "Spread out") } },
    },
})

-- 3341 Anara Chillwind. Windows come from the coverage file (tools/cover_windows.py); the marks and fires have one window per public round.
ns.Boss({
    id = 3341, map = MAP, zh = "阿娜拉·寒风", en = "Anara Chillwind",
    -- 1.6.5: measured in the 14 public fights and in the two fights of 2026-12-15 (证据/调查/今晚四首领-20261215/月蚀校准.py). The fight opens in one of two
    -- ways: the Lunar Mark first (5.1 to 6.1 s, 10 fights) or the Lunar Fire first (8.1 to 8.5 s, 6 fights, both of ours). The first cast tells which one, and the
    -- same order comes back after the Singularity. The Umbral half is counted from the Astral Bulwark. Lunar Cascade gives no success event (a
    -- channel starts instead), so it is not an anchor. Every table runs to the end of the next cycle (142.1 s).
    recog = {
        drives = { "lmark", "lfire", "starfall", "umark", "ufire", "singularity" },
        casts = {
            { id = "markfirst", key = "lmark", dur = { 1.35, 1.65 }, between = { { 4.0, 7.2 } }, once = true, append = {
                { key = "lmark", phase = "open", reset = true, offs = { { 21.4, 22.4 }, { 43.3, 45.0 }, { 141.2, 143.0 }, { 163.6, 164.8 }, { 185.5, 186.7 } } },
                { key = "lfire", phase = "open", reset = true, offs = { { 4.7, 5.9 }, { 36.3, 37.7 }, { 146.6, 147.9 }, { 178.2, 179.7 } } },
                { key = "starfall", phase = "open", reset = true, offs = { { 9.4, 10.7 }, { 27.7, 28.9 }, { 45.9, 47.4 }, { 151.5, 152.7 }, { 169.7, 170.9 }, { 187.9, 189.1 } } } } },
            { id = "firefirst", key = "lfire", dur = { 1.35, 1.65 }, between = { { 7.3, 9.6 } }, once = true, append = {
                { key = "lmark", phase = "open", reset = true, offs = { { 3.5, 5.0 }, { 25.4, 26.8 }, { 49.6, 51.2 }, { 143.5, 147.9 }, { 165.5, 167.5 }, { 189.7, 191.7 } } },
                { key = "lfire", phase = "open", reset = true, offs = { { 31.4, 32.9 }, { 140.0, 145.5 }, { 171.5, 173.5 } } },
                { key = "starfall", phase = "open", reset = true, offs = { { 9.6, 11.0 }, { 27.8, 29.3 }, { 46.0, 47.5 }, { 149.7, 154.0 }, { 167.9, 169.9 }, { 186.1, 188.1 } } } } },
            { id = "bulwark", key = "bulwark", dur = { 1.85, 2.15 }, between = { { 58.0, 66.0 }, { 198.0, 209.0 }, { 339.0, 352.0 } }, append = {
                { key = "umark", phase = "umbral", reset = true, offs = { { 20.0, 20.8 }, { 51.6, 53.5 }, { 161.4, 163.6 }, { 193.0, 196.3 } } },
                { key = "ufire", phase = "umbral", reset = true, offs = { { 29.7, 32.2 }, { 61.3, 63.2 }, { 171.1, 175.0 }, { 202.7, 206.0 } } },
                { key = "singularity", phase = "umbral", reset = true, offs = { { 77.7, 79.2 }, { 219.1, 222.0 } } } } },
            { id = "singmark", needs = "markfirst", key = "singularity", dur = { 1.85, 2.15 }, between = { { 135.0, 146.0 }, { 276.0, 289.0 }, { 417.0, 432.0 } }, append = {
                { key = "lmark", phase = "lunar", reset = true, offs = { { 7.6, 8.6 }, { 30.2, 30.4 }, { 52.0, 52.3 }, { 149.0, 151.4 }, { 171.6, 173.2 }, { 193.4, 195.1 } } },
                { key = "lfire", phase = "lunar", reset = true, offs = { { 13.2, 13.5 }, { 44.8, 46.2 }, { 154.6, 156.3 }, { 186.2, 189.0 } } },
                { key = "starfall", phase = "lunar", reset = true, offs = { { 18.1, 18.3 }, { 36.3, 36.5 }, { 54.5, 54.8 }, { 159.5, 161.1 }, { 177.7, 179.3 }, { 195.9, 197.6 } } } } },
            { id = "singfire", needs = "firefirst", key = "singularity", dur = { 1.85, 2.15 }, between = { { 135.0, 146.0 }, { 276.0, 289.0 }, { 417.0, 432.0 } }, append = {
                { key = "lmark", phase = "lunar", reset = true, offs = { { 13.5, 15.5 }, { 35.4, 37.4 }, { 59.7, 61.7 }, { 154.9, 158.3 }, { 176.8, 180.2 }, { 201.1, 204.5 } } },
                { key = "lfire", phase = "lunar", reset = true, offs = { { 9.9, 13.1 }, { 41.5, 43.5 }, { 151.3, 155.9 }, { 182.9, 186.3 } } },
                { key = "starfall", phase = "lunar", reset = true, offs = { { 19.6, 21.7 }, { 37.9, 39.9 }, { 56.1, 58.1 }, { 161.0, 164.5 }, { 179.3, 182.7 }, { 197.5, 200.9 } } } } },
        },
    },
    brief = {
        TANK = {
            T("带月光之火或黯影之火的坦克跑到远离人群处，另一个坦克立刻嘲讽接手。", "The tank with Lunar Fire or Umbral Fire runs away from the group and the other tank taunts the boss at once."),
            T("两个坦克按月光之火或黯影之火来回换，每次都换。", "The two tanks swap on every Fire."),
            T("首领不要拉回旧的幽影虚空。", "Do not pull the boss back into an old Umbral Void."),
        },
        HEALER = {
            T("月光印记与晦暗印记不要立刻驱散，等被点名者到外圈再驱。", "Do not dispel Lunar Mark or Umbral Mark at once. Wait until the marked player reaches the outer edge."),
            T("星辰坠落与月神瀑流读条前把全团抬满。", "Raise the whole raid to full health before Starfall and Lunar Cascade."),
            T("奇点读条时跟随全团向外跑，不要留在中央。", "During the Singularity cast run outward with the raid and do not stay in the middle."),
        },
        DAMAGER = {
            T("被点名者走到外圈，其他人离开地面效果。", "A marked player goes to the outer edge. Everyone else leaves the ground effects."),
            T("星辰坠落读条结束的一刻立刻移开三码，远程保持三码间隔。", "Move three yards away the moment the Starfall cast ends. Ranged players keep three yards apart."),
            T("奇点读条开始就远离中央，持续向外跑。", "Move away from the middle as the Singularity cast starts and keep running outward."),
        },
    },
    mechs = {
        -- keep
        { key = "bulwark", spell = 1271632, zh = "星界壁垒", en = "Astral Bulwark", kind = "cycle", first = { 60.1, 61.9 }, gap = { 141.2, 142.4 },
          bar = true, text = true, sound = true, sev = 2, voice = "aesoon", src = FIT, n = 14,
          act = { ALL = T("准备承受三波伤害", "Prepare for three waves of damage"), HEALER = T("抬满团血", "Raise the raid to full health") } },
        -- keep
        { key = "cascade", spell = 1288388, zh = "月神瀑流", en = "Lunar Cascade", kind = "cycle", first = { 63.1, 65.6 }, gap = { 141.9, 142.4 },
          bar = true, text = true, sound = true, sev = 2, voice = "pushbackincoming", src = FIT, n = 14,
          act = { ALL = T("避免被击退进地面效果", "Avoid being knocked into ground effects"), HEALER = T("抬满团血", "Raise the raid to full health") } },
        { key = "lmark", spell = 1271351, zh = "月光印记", en = "Lunar Mark", kind = "list", times = { { 5.0, 13.3 }, { 26.5, 35.2 }, { 48.4, 59.5 }, { 147.1, 155.3 }, { 169.4, 175.1 }, { 191.3, 199.3 } },
          bar = true, text = true, sound = false, sev = 2, lead = 25, src = TAIL, n = 14,
          act = { HEALER = T("到外圈后再驱散", "Dispel at the outer edge"), ALL = T("点名去外圈放池", "Marked, go to the edge") } },
        { key = "lfire", spell = 1270650, zh = "月光之火", en = "Lunar Fire", kind = "list", times = { { 8.0, 11.1 }, { 40.0, 43.5 }, { 149.4, 152.9 }, { 180.9, 185.4 } },
          bar = true, text = true, sound = true, sev = 3, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "swapsoon" }, src = TAIL, n = 14,
          act = { TANK = T("换坦，中火者跑远", "Swap tanks, the burned tank runs away"), HEALER = T("先别驱散，等坦克跑远", "Hold the dispel until the tank is far") } },
        { key = "starfall", spell = 1286114, zh = "星辰坠落", en = "Starfall", kind = "list", times = { { 15.3, 19.1 }, { 33.5, 37.6 }, { 51.7, 55.9 }, { 157.3, 161.4 }, { 175.5, 177.5 }, { 193.7, 195.7 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "keepmove", src = TAIL, n = 14,
          act = { HEALER = T("抬满，读完移开三码", "Top up, move three yards after the cast"), ALL = T("读条结束移开三码", "Move three yards after the cast") } },
        { key = "umark", spell = 1271352, zh = "晦暗印记", en = "Umbral Mark", kind = "list", times = { { 80.2, 82.6 }, { 111.7, 114.9 }, { 222.3, 223.4 }, { 253.9, 255.0 } },
          bar = true, text = true, sound = false, sev = 2, lead = 25, src = TAIL, n = 14,
          act = { HEALER = T("到外圈后再驱散", "Dispel at the outer edge"), ALL = T("点名去外圈放池", "Marked, go to the edge") } },
        { key = "ufire", spell = 1270651, zh = "黯影之火", en = "Umbral Fire", kind = "list", times = { { 89.9, 92.9 }, { 121.4, 125.0 }, { 232.0, 233.1 }, { 263.6, 264.7 } },
          bar = true, text = true, sound = true, sev = 3, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "swapsoon" }, src = TAIL, n = 14,
          act = { TANK = T("换坦，中火者跑远", "Swap tanks, the burned tank runs away"), HEALER = T("先别驱散，等坦克跑远", "Hold the dispel until the tank is far") } },
        { key = "singularity", spell = 1293989, zh = "奇点", en = "Singularity", kind = "list", times = { { 138.4, 140.8 }, { 280.0, 281.4 } },
          bar = true, text = true, sound = true, sev = 3, lead = 25, voice = "runout", src = TAIL, n = 14,
          act = { HEALER = T("持续向外跑，边跑边治疗", "Run outward and heal on the move"), ALL = T("持续向外跑", "Keep running outward") } },
    },
})

-- 3342 Elder Minderel. Phase 1 is planned from the pull; phase 2 from the first Cyclone, which Recog.lua recognises (empty lists until then).
ns.Boss({
    id = 3342, map = MAP, zh = "长者敏德雷尔", en = "Elder Minderel",
    -- 1.6.4: the first boss level cast of 1.85 to 2.15 s that ends with a success is the anchor of phase 2 (in the public fights it is the first
    -- Cyclone). Everything of phase 2 is planned from its start. A later 2 s cast less than cycloneMin after the last
    -- Cyclone is Prismatic Affliction (prismnow), any other a Cyclone (cyclonenow, announced at its start).
    recog = {
        drives = { "cyclone", "ffire", "moonfire", "crystal" },
        castDur = { 1.85, 2.15 }, minDur = 0.5, cycloneMin = 21.9,
        -- offsets from the start of the anchor (the first Cyclone) in the 14 public fights (tools/cover_check.py data, WCL 2026-12-15)
        ffire = { { 3.2, 4.1 }, { 40.4, 41.4 }, { 71.5, 73.8 }, { 101.8, 104.2 }, { 132.1, 134.5 }, { 162.4, 165.2 }, { 194.0, 196.0 }, { 224.1, 226.1 } },
        -- 1.6.5: every round after the anchor (the last two of ffire have 4 and 2 samples, so they are widened to 2 s; the 8th is a guess). The first Moonfire
        -- may be cast before the anchor is recognised (0.9 s before to 4.1 s after the start), so only its part still to come is planned
        moonfire = { { 2.1, 4.1 }, { 20.7, 27.6 }, { 42.9, 52.2 }, { 63.5, 76.4 }, { 86.4, 100.7 }, { 111.9, 131.4 }, { 134.9, 155.8 }, { 157.9, 187.4 }, { 187.3, 221.4 }, { 210.4, 244.0 }, { 233.6, 267.0 } },
        -- the keys of the first phase that never come again after the anchor (14 fights, 0 casts); claw does (37 casts) and keeps its fixed times
        voidAfterAnchor = { "glaive", "beam", "debil", "rage" },
        -- the 2nd to the 8th Cyclone; the 8th ranges over 15 s in the records, so it is the median 161.2 s plus and minus 3 s (a hand window)
        cyclone = { { 22.2, 25.5 }, { 45.1, 49.7 }, { 68.0, 72.9 }, { 91.3, 96.0 }, { 114.4, 119.1 }, { 137.4, 143.1 }, { 158.2, 164.2 } },
        cycloneNext = { 22.1, 26.7 },
        crystal = { { 30.4, 31.4 }, { 75.4, 76.4 }, { 120.4, 121.4 }, { 165.4, 166.4 }, { 210.4, 211.4 } },
    },
    brief = {
        TANK = {
            T("两个坦克各拉一个 Huntress 并分开，第三个收其余小怪集中顺劈。", "Two tanks each pick up one Huntress and keep them apart. The third gathers the other adds for cleave."),
            T("不要把小怪拉进边缘的水里，会重置。", "Do not pull adds into the water at the edge. It resets them."),
            T("精灵之火降低当前坦克护甲，落到身上时开减伤。", "Faerie Fire reduces the armor of the current tank. Use a defensive when it lands on you."),
        },
        HEALER = {
            T("阶段 1 把友方野神 Ala'ro 奶满，才能进入阶段 2。", "In phase 1 heal the friendly Ala'ro to full health. Only then does phase 2 start."),
            T("Moonfire 全团持续受伤，Cyclone 之前把团血抬高。", "Moonfire damages the whole raid over time. Raise raid health before Cyclone."),
            T("棱彩折磨分诅咒、毒、疾病三种，开怪前分配解除的人。辉光射线靠抬血。", "Prismatic Affliction is a curse, a poison or a disease. Assign who removes each before the pull. Heal through Lucent Beam."),
        },
        DAMAGER = {
            T("阶段 1 不要打 Minderel，去杀小怪。第一阶段飞刃持续不断，保持分散。", "In phase 1 do not attack Minderel. Kill the adds. The glaives keep coming in phase 1, so stay spread out."),
            T("Druid of the Claw 一出现就集火并控制，不让它靠近治疗；小怪也会放精灵之火和增益。", "Focus and control Druid of the Claw as soon as it appears. Keep it away from healers. The adds also cast Faerie Fire and a strength buff."),
            T("Cyclone 沿首领面朝方向飞出，看朝向，横向离开直线。", "Cyclone flies in the direction the boss faces. Watch the facing and step sideways out of the line."),
        },
    },
    mechs = {
        { key = "glaive", spell = 1288471, zh = "飞刃", en = "Glaive", kind = "list", times = { { 5.2, 6.4 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "scatter", src = TAIL, n = 14,
          act = { ALL = T("分散站位", "Spread out") } },
        { key = "beam", spell = 1288490, zh = "辉光射线", en = "Lucent Beam", kind = "list", times = { { 15.3, 16.2 }, { 47.2, 52.2 }, { 78.9, 95.9, true }, { 110.6, 128.8, true } },
          bar = true, text = true, sound = false, sev = 2, lead = 25, role = { HEALER = true }, src = TAIL, n = 14,
          act = { HEALER = T("抬满被点名的人", "Top up the marked player") } },
        { key = "debil", spell = 1307882, zh = "衰弱", en = "Debilitate", kind = "list", times = { { 34.7, 36.0 }, { 64.8, 66.0 }, { 94.7, 96.7 }, { 124.8, 126.0 }, { 154.9, 155.7 }, { 184.9, 185.9 }, { 214.8, 215.8 }, { 244.8, 245.8 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, role = { HEALER = true }, voice = "aesoon", src = COV, n = 14,
          act = { HEALER = T("奶满友方目标", "Heal the friendly target to full") } },
        { key = "rage", spell = 1306794, zh = "月之怒", en = "Lunar Rage", kind = "list", times = { { 23.5, 41.6 }, { 41.7, 85.2 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "runout", src = COV, n = 14, guess = true,
          act = { ALL = T("远离女猎手", "Stay away from the huntress") } },
        { key = "claw", spell = 1331089, ownName = true, zh = "利爪德鲁伊狂暴", en = "Druid of the Claw enrages", kind = "list", times = { { 70.0, 78.6 }, { 129.9, 136.3 }, { 190.4, 197.5 }, { 249.9, 256.2 }, { 309.9, 316.0 }, { 370.6, 379.3 }, { 429.9, 435.9 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, say = { TANK = "slamincoming", DAMAGER = "killmob" }, src = TAIL, n = 14, guess = true,
          act = { TANK = T("开减伤", "Use a defensive"), HEALER = T("抬满坦克", "Top up the tank"), DAMAGER = T("集火利爪德鲁伊", "Focus the Druid of the Claw") } },
        { key = "cyclonenow", spell = 1289916, zh = "龙卷风", en = "Cyclone", kind = "live",
          text = true, sound = true, sev = 2, voice = "frontal", src = COV, n = 14,
          act = { TANK = T("首领背对团队，横向躲开", "Face away, step sideways"), ALL = T("横向躲开往返旋风", "Step sideways out of the cyclone") } },
        -- anchor + seven windows (the 2nd to the 8th Cyclone minus the first; the 8th is a hand window: median 161.2 +- 3 s)
        { key = "cyclone", spell = 1289916, zh = "龙卷风", en = "Cyclone", kind = "list", times = {},
          bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "frontal", src = COV, n = 14,
          act = { TANK = T("首领背对团队，横向躲开", "Face away, step sideways"), ALL = T("横向躲开往返旋风", "Step sideways out of the cyclone") } },
        { key = "prismnow", spell = 1286043, zh = "棱彩折磨", en = "Prismatic Affliction", kind = "live",
          text = true, sound = true, sev = 2, say = { HEALER = "dispelnow" }, src = COV, n = 14,
          act = { HEALER = T("解诅咒、解毒、驱疾病", "Remove the curse, poison and disease"), ALL = T("中减益等待驱散", "Afflicted, wait for a dispel") } },
        -- anchor + {3.2, 4.1}, {40.4, 41.4}, {71.5, 73.7}
        { key = "ffire", spell = 1288561, zh = "精灵之火", en = "Faerie Fire", kind = "list", times = {},
          bar = true, text = true, sound = true, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "slamincoming" }, src = COV, n = 14,
          act = { TANK = T("护甲降低，开减伤", "Armor is reduced, use a defensive"), HEALER = T("抬满坦克", "Top up the tank") } },
        -- anchor + {2.1, 4.1}
        { key = "moonfire", spell = 1331079, zh = "月火术", en = "Moonfire", kind = "list", times = {},
          bar = true, text = true, sound = true, sev = 2, lead = 25, role = { HEALER = true }, voice = "aesoon", src = COV, n = 14,
          act = { HEALER = T("全团持续掉血", "Steady raid damage") } },
        -- anchor + {30.4, 31.4}, {75.4, 76.4}, {120.4, 121.4}, {165.4, 166.4}
        { key = "crystal", spell = 1293889, zh = "结晶", en = "Crystal", kind = "list", times = {},
          bar = true, text = true, sound = true, sev = 2, lead = 25, say = { DAMAGER = "dpshard" }, src = COV, n = 14,
          act = { HEALER = T("补满全团", "Top up the raid"), DAMAGER = T("火焰技能打易伤", "Use fire spells on the vulnerable boss") } },
    },
})

-- 3343 Tracker Stillwind. Pure pull clock; Enrage comes at about 15% health and is in the briefing only.
ns.Boss({
    id = 3343, map = MAP, zh = "追踪者静风", en = "Tracker Stillwind",
    brief = {
        TANK = {
            T("Pierce Armor 后是否换坦按团队约定，不要让首领朝向团队。", "Whether to swap tanks after Pierce Armor follows your raid's plan. Do not let the boss face the raid."),
            T("首领放在平台中间，坦克不要把他拉到陷阱上。", "Keep the boss in the middle of the platform and do not pull him over traps."),
            T("Howling Wind 前回到场地中间，不要站在边缘或入口。", "Return to the middle before Howling Wind. Do not stand at the edge or the entrance."),
        },
        HEALER = {
            T("Serrated Barb 点名后立刻抬血并顶住流血。", "After Serrated Barb marks a player, raise their health at once and cover the bleed."),
            T("Multi-Shot 之后补满被击中的人；酷寒一直在，不单独提醒。", "After Multi-Shot, top up everyone who was hit. Biting Cold is always on and has no separate prompt."),
            T("被 Freezing Trap 冻住的人，在下一次 Multi-Shot 前抬满。", "Raise anyone frozen by a Freezing Trap to full health before the next Multi-Shot."),
        },
        DAMAGER = {
            T("Multi-Shot 锥形里的人横向走出，远程站得靠近首领。", "Players inside the Multi-Shot cone step out sideways. Ranged players stand close to the boss."),
            T("Freezing Arrow 点名后，把落点丢到场边，不要丢在中间。", "After Freezing Arrow marks you, drop the landing spot at the edge and not in the middle."),
            T("Howling Wind 读条时回到中间，首领无敌，停手。", "During the Howling Wind cast return to the middle. The boss is immune, so stop attacking."),
        },
    },
    mechs = {
        { key = "barb", spell = 1287976, zh = "锯齿倒刺", en = "Serrated Barb", kind = "list", times = { { 5.6, 16.4 }, { 36.4, 62.2 }, { 67.6, 82.8 }, { 89.5, 108.5 }, { 110.5, 154.3 }, { 153.1, 174.9 }, { 173.7, 200.7 }, { 198.8, 246.3 }, { 244.6, 258.4 } },
          bar = true, text = true, sound = false, sev = 2, lead = 25, role = { HEALER = true }, src = TAIL, n = 14,
          act = { HEALER = T("抬满被点名的人", "Top up the marked player") } },
        { key = "multishot", spell = 1293958, zh = "Multi-Shot", en = "Multi-Shot", kind = "list", times = { { 10.5, 12.2 }, { 31.1, 32.8 }, { 102.6, 104.6 }, { 123.2, 125.2 }, { 193.5, 196.6 }, { 214.2, 217.2 } }, loop = 2,
          bar = true, text = true, sound = true, sev = 2, voice = "frontal", src = FIT, n = 14,
          act = { ALL = T("横向走出锥形", "Step sideways out of the cone"), HEALER = T("补满被击中的人", "Top up everyone who was hit") } },
        { key = "howling", spell = 1285990, zh = "Howling Wind", en = "Howling Wind", kind = "list", times = { { 55.8, 57.2 }, { 84.6, 86.3 }, { 148.0, 149.4 }, { 177.2, 178.5 } }, loop = 2,
          bar = true, text = true, sound = true, sev = 2, voice = "movecenter", src = FIT, n = 14,
          act = { ALL = T("回场地中间集合", "Gather in the middle of the platform") } },
        { key = "frost", spell = 1294274, zh = "冰霜武装", en = "Frost Armament", kind = "list", times = { { 45.1, 46.5 }, { 137.1, 138.5 }, { 228.7, 230.8 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "phasechange", src = COV, n = 14,
          act = { TANK = T("保持在场地中央", "Stay in the middle of the platform"), HEALER = T("准备群疗", "Get ready for group heals"), ALL = T("准备放陷阱", "Get ready to drop traps") } },
        { key = "fire", spell = 1294270, zh = "火焰武装", en = "Fire Armament", kind = "list", times = { { 91.0, 92.5 }, { 183.2, 184.6 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "phasechange", src = COV, n = 14,
          act = { TANK = T("首领背对团队", "Face away from the raid"), HEALER = T("加强抬坦", "Heal the tank harder"), ALL = T("离开首领正面", "Leave the front of the boss") } },
        { key = "arrow", spell = 1288850, zh = "冰冻箭", en = "Freezing Arrow", kind = "list", times = { { 51.8, 60.6 }, { 68.8, 77.6 }, { 88.3, 89.9 }, { 143.4, 148.2 }, { 160.5, 165.2 }, { 180.8, 182.2 }, { 234.8, 240.2 }, { 251.9, 256.0 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "watchstep", src = COV, n = 14,
          act = { ALL = T("点名放边，立即离开", "Marked, drop it at the edge and leave") } },
        { key = "pierce", spell = 1288908, zh = "刺穿护甲", en = "Pierce Armor", kind = "list", times = { { 60.7, 62.2 }, { 82.0, 88.7 }, { 152.9, 154.3 }, { 173.7, 181.9 }, { 244.5, 246.5 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "swapsoon" }, src = COV, n = 14,
          act = { TANK = T("准备换坦", "Get ready to swap"), HEALER = T("抬满坦克", "Top up the tank") } },
        -- guess
        { key = "enrage", spell = 1288972, zh = "狂怒", en = "Enrage", kind = "list", times = { { 170.0, 230.0 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "slamincoming", HEALER = "aesoon" }, src = COV, n = 14, guess = true,
          act = { TANK = T("轮流减伤", "Take turns on defensives"), HEALER = T("留好团队减伤", "Save raid defensives") } },
    },
})

-- 3345 Gharalis the Abyssal. Gharalis falls at 54 to 68 s and Kathris takes over for about 35 s. Possession and Piercing Wail are planned after the
-- recognised health events (empty lists until then); the arrival of Kathris is a live prompt.
ns.Boss({
    id = 3345, map = MAP, zh = "深渊者加拉里斯", en = "Gharalis the Abyssal",
    recog = {
        drives = { "spit", "scream", "miasma", "bite", "possess", "wail" },
        -- 1.6.5: the rounds of the second part, as offsets from the revive window (exit + possessAfter), public fights (a round seen in fewer than
        -- three fights is marked true: it is widened by 3 s on both sides when it is planned)
        revive = { spit = { { 2.3, 7.0 }, { 18.9, 26.3 }, { 37.5, 45.3 }, { 54.2, 62.2 }, { 79.1, 79.2, true } },
                   scream = { { 2.7, 8.5 }, { 23.3, 43.3 }, { 41.5, 56.1 }, { 65.5, 65.6, true } },
                   miasma = { { 2.3, 10.5 }, { 20.5, 30.8 }, { 38.4, 48.1 }, { 60.9, 61.0, true }, { 83.1, 83.2, true } },
                   bite = { { 2.7, 10.5 }, { 22.1, 31.1 }, { 46.3, 52.1 }, { 71.8, 71.9, true }, { 91.6, 91.7, true } } },
        spitGap = { 15.3, 20.7 },          -- measured (tools/tail_windows.py): Rotting Spit start to the next start (the whole fight; the second part alone gives the same)
        screamGap = { 18.1, 43.8 },        -- Boiling Scream start to the next start (second part: one round ahead only, the later rounds stay as they were planned)
        bands = { scream = { 1.7, 2.5 }, spit = { 2.5, 3.5 } },       -- cast duration classes, seconds [lo, hi)
        minDur = 0.5, maxWidth = 6.0,
        -- 1.6.4: the boss leaves twice, at least 10 s apart (Kathris takes over, then Gharalis comes back). First exit: Kathris appears and Possession
        -- is planned; second exit: Piercing Wail is planned.
        exitGap = 10.0, possessAfter = { 33.0, 37.0 }, wailAfter = { 17.0, 26.0 },
    },
    brief = {
        TANK = {
            T("凶猛撕咬留下 20 秒流血，换坦时机按团队约定。", "Vicious Bite leaves a 20 second bleed. Swap tanks as your raid agreed."),
            T("加拉里斯倒下后，空闲的坦克接住卡斯里斯。", "After Gharalis falls, the free tank picks up Kathris."),
            T("首领背对团队，沿圈慢走，避开地上的酸液池。", "Face the boss away from the raid, walk slowly in a circle and avoid the acid pools on the ground."),
        },
        HEALER = {
            T("每次沸腾尖啸后全团有 30 秒流血，按次序排好团队减伤。", "After each Boiling Scream the raid bleeds for 30 seconds. Line up raid cooldowns in order."),
            T("恶臭瘴气不可驱散，不要浪费驱散。", "Reeking Miasma cannot be dispelled. Do not waste dispels on it."),
            T("刺耳哀嚎会晕全团，晕之前把流血和坦克抬满。", "Piercing Wail stuns the whole raid. Before it, raise the bleeds and the tank to full health."),
        },
        DAMAGER = {
            T("点到恶臭瘴气，立刻离开人群。", "If marked by Reeking Miasma, leave the group at once."),
            T("加拉里斯到 0% 后转火卡斯里斯，约 35 秒后加拉里斯复活。", "When Gharalis reaches 0%, switch to Kathris. Gharalis revives about 35 seconds later."),
            T("加拉里斯倒下后约 35 秒复活，爆发时机按团队约定；深渊护盾未证实，先打破再输出。", "Gharalis revives about 35 seconds after falling. Use burst cooldowns as your raid agreed. The Abyssal shield is not confirmed: break it first if it appears."),
        },
    },
    mechs = {
        -- keep
        { key = "spit", spell = 1263726, zh = "腐烂喷吐", en = "Rotting Spit", kind = "list", times = { { 8.0, 8.9 }, { 24.2, 28.3 }, { 41.1, 48.4 }, { 59.1, 61.9 } },
          bar = true, text = true, sound = true, sev = 2, voice = "watchstep", src = TAIL, n = 14,
          act = { ALL = T("走出紫色酸液", "Move out of the purple acid"), TANK = T("让首领背对团队", "Face the boss away from the raid") } },
        { key = "scream", spell = 1263086, zh = "沸腾尖啸", en = "Boiling Scream", kind = "list", times = { { 11.0, 12.5 }, { 32.7, 48.4 }, { 52.1, 52.2 } },
          bar = true, text = true, sound = true, sev = 2, say = { HEALER = "aesoon", TANK = "defensive" }, src = TAIL, n = 14,
          act = { TANK = T("开减伤", "Use a defensive"), HEALER = T("抬满全团", "Top up the raid") } },
        { key = "miasma", spell = 1298627, zh = "恶臭瘴气", en = "Reeking Miasma", kind = "list", times = { { 14.2, 16.0 }, { 30.2, 35.2 }, { 47.1, 54.5 } },
          bar = true, text = true, sound = false, sev = 2, lead = 25, src = TAIL, n = 14,
          act = { HEALER = T("不要驱散", "Do not dispel"), ALL = T("点名远离，清水洗掉", "Marked, move away, wash it off") } },
        { key = "bite", spell = 1263129, zh = "恶毒之咬", en = "Vicious Bite", kind = "list", times = { { 20.3, 21.0 }, { 38.5, 45.1 }, { 60.4, 65.5 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "slamincoming" }, src = TAIL, n = 14,
          act = { TANK = T("流血，开减伤", "Bleeding, use a defensive"), HEALER = T("抬满流血坦克", "Top up the bleeding tank") } },
        { key = "kathris", zh = "卡斯里斯出现", en = "Kathris appears", kind = "live",
          text = true, sound = true, sev = 2, voice = "phasechange", src = COV, n = 14,
          act = { TANK = T("接住卡斯里斯", "Pick up Kathris"), DAMAGER = T("转火卡斯里斯", "Switch to Kathris") } },
        { key = "possess", spell = 1287664, ownName = true, zh = "首领复活", en = "Gharalis revives", kind = "list", times = {},
          bar = true, text = true, sound = true, sev = 2, lead = 25, say = { TANK = "swapsoon", DAMAGER = "dpshard" }, src = COV, n = 14,
          act = { TANK = T("接住首领", "Pick up the boss"), HEALER = T("集中抬坦", "Focus the tank"), DAMAGER = T("首领易伤，开爆发", "The boss is vulnerable, burst") } },
        { key = "wail", spell = 1287735, zh = "穿透哀嚎", en = "Piercing Wail", kind = "list", times = {},
          bar = true, text = true, sound = true, sev = 2, lead = 25, say = { ALL = "stunsoon", HEALER = "aesoon" }, src = COV, n = 14,
          act = { TANK = T("提前开减伤", "Use a defensive early"), HEALER = T("眩晕前抬满", "Top up before the stun"), ALL = T("即将眩晕，准备自保", "Stun soon, get ready") } },
    },
})

-- 3346 Kathris the Haunted. The opening casts are lists; Shriek is replanned after the soul bind is recognised. The Soul Tether itself is
-- recognised from the shape of its events (pattern), not predicted: the "tether" event shows text, voice and a 30 s bar, followed by souls and plague.
-- shadow: what is only written to the recording (the first Haunt after the channel, 0.6 to 9.6 s after it ends).
ns.Boss({
    id = 3346, map = MAP, zh = "鬼影缠身的卡斯里斯", en = "Kathris the Haunted",
    pattern = { key = "tether", yell = { -0.3, 0.6 }, channelAt = { 2.7, 3.3 } },
    -- 1.6.3: Haunt (a 1.5 s cast that turns into a channel) and Soul Tether (a 3.0 s cast that turns into a channel) are told apart by how old the
    -- cast is when the channel starts (证据/调查/识别数值-1.6.3.md, tools/recog_fit.py --check). Haunt: a prompt now and the next Haunt is planned;
    -- Soul Tether: the next Haunt is planned (the tether itself is shown by the shape recognition above).
    recog = {
        drives = { "haunt", "shriek", "bolt", "mind", "nexttether" },
        nextAfter = { 43.6, 81.6 },       -- Soul Tether start to the next one (28 public gaps); the first one is the table of nexttether
        hauntAt = { 1.35, 1.70 },          -- age of the cast at the channel start: Haunt (measured 1.49 to 1.55 s)
        tetherAt = { 2.70, 3.30 },         -- Soul Tether (measured 3.00 to 3.03 s); older than this: channel_off, the candidate is dropped
        hauntNext = { 26.6, 34.0 },        -- Haunt start to the next Haunt start while no Soul Tether is between
        tetherNext = { 33.6, 42.6 },       -- Soul Tether start to the next Haunt start
        hauntDedupe = 5.0, tetherDedupe = 20.0,      -- engineering: the same channel arriving on another unit token
        -- 1.6.4: Shriek after a Soul Tether: cast start of the tether to the window of each of the next four Shrieks (public range of each round,
        -- overlaps cut at the middle of the overlap)
        -- 1.6.5: the rounds of every Tether period (cast start of the tether + offset): the public range of each round over all periods, not cut
        -- (the overlap is cut only when the list is shown); a round seen in fewer than three fights is marked true. Shrouding Bolt after Haunt: the
        -- first bolt that is still to come is corrected from the start of the Haunt (public range, 47 bolts).
        tetherRounds = { haunt = { { 33.6, 42.6 }, { 60.6, 71.6 } },
                         shriek = { { 32.9, 45.0 }, { 43.7, 58.3 }, { 52.1, 72.2 }, { 64.6, 73.0, true } },
                         bolt = { { 32.9, 52.2, false, 0.97 }, { 49.7, 74.1, false, 0.65 }, { 69.2, 69.3, true, 0.25 } },
                         mind = { { 32.9, 55.9 } } },
        boltAfterHaunt = { 6.8, 20.6 },
        maxWidth = 9.0,
    },
    brief = {
        TANK = {
            T("开战前把首领拉到房间边缘，她传送到中央时离团队远。", "Before the pull, drag the boss to the edge of the room so that she is far from the raid when she teleports to the middle."),
            T("笼罩之箭读条 1.5 秒，读条时开减伤；叠层后换坦与否按团队约定。", "Shrouding Bolt is a 1.5 second cast. Use a defensive cooldown during it. Whether to swap tanks on stacks follows the raid's agreement."),
            T("被恐惧时首领会冲进人群，主坦先找牧师套防恐惧结界。", "When feared the boss runs into the group. The main tank first asks a priest for Fear Ward."),
        },
        HEALER = {
            T("尖啸必须有人打断，不断则全团沉默 6 秒，治疗也无法施法。", "Someone must interrupt Shriek. Otherwise the whole raid is silenced for 6 seconds and healers cannot cast."),
            T("每次灵魂束缚结束前准备团队冷却，灵魂到达首领会叠疾病，最多 10 层。", "Prepare raid cooldowns before each Soul Tether ends. Souls that reach the boss stack Malady, up to 10 stacks."),
            T("鬼影缠身与疾病重叠时最危险，提前开群疗。", "Haunt overlapping with Malady is the most dangerous. Use group healing in advance."),
        },
        DAMAGER = {
            T("灵魂出现后立刻转火，优先打最靠近首领的灵魂。", "Switch to the souls as soon as they appear. Hit the ones closest to the boss first."),
            T("点到夺魂，朝同一方向分开跑出去，不要叠水池。", "If marked by Soul Rip, run out in the same direction as the others, spread apart, and do not stack the pools."),
            T("可打断的人排好轮次，每次尖啸都打断；可解诅咒的人解受折磨的心智。", "Interrupters set a rotation and interrupt every Shriek. Players who can remove curses remove Tortured Mind."),
        },
    },
    mechs = {
        { key = "bolt", spell = 1269404, zh = "笼罩之箭", en = "Shrouding Bolt", kind = "list", times = { { 4.4, 5.8 }, { 27.7, 37.6 } },
          bar = true, text = true, sound = true, sev = 2, role = { TANK = true, HEALER = true }, say = { TANK = "slamincoming" }, src = FIT, n = 20,
          act = { TANK = T("开减伤", "Use a defensive"), HEALER = T("抬满坦克", "Top up the tank") } },
        -- round 4 added by hand (before the first tether); widened to 36.0 to 44.8 s because two local casts (36.1 and 44.6 s) lay outside 36.3 to 41.3
        { key = "shriek", spell = 1269546, zh = "尖啸", en = "Shriek", kind = "list", times = { { 6.6, 8.2 }, { 14.3, 19.1 }, { 27.1, 34.8 }, { 36.0, 44.8 } },
          bar = true, text = true, sound = true, sev = 2, voice = "kickcast", src = FIT, n = 20,
          act = { HEALER = T("准备群疗", "Get ready for group heals"), ALL = T("打断尖啸", "Interrupt Shriek") } },
        -- keep
        { key = "haunt", spell = 1269872, zh = "鬼影缠身", en = "Haunt", kind = "list", times = { { 20.3, 26.4 } },
          bar = true, text = false, sound = false, sev = 2, src = FIT, n = 20 },
        -- guess: public first events 15.4 to 33.7 s
        { key = "mind", spell = 1289435, zh = "受折磨的心智", en = "Tortured Mind", kind = "list", times = { { 15.4, 33.7 } },
          bar = true, text = true, sound = false, sev = 2, lead = 25, role = { HEALER = true }, src = COV, n = 14, guess = true,
          act = { HEALER = T("准备解除诅咒", "Get ready to remove curses") } },
        { key = "hauntnow", spell = 1269872, zh = "鬼影缠身", en = "Haunt", kind = "live",
          text = true, sound = true, sev = 2, voice = "aesoon", src = COV, n = 14,
          act = { ALL = T("全团受伤，抬血", "Raid damage, heal the raid") } },
        -- the Shattered Souls appear 8.0 to 8.1 s after the cast starts; the shape is recognised 2.7 to 3.3 s after it (证据/机制表/3346.md)
        { key = "tether", spell = 1270498, zh = "灵魂束缚", en = "Soul Tether", kind = "event", dur = 30.0,
          bar = true, text = true, sound = true, sev = 3, voice = "ghostsoon",
          src = FIT, n = 11,
          act = { ALL = T("灵魂即将出现", "The souls are about to appear") },
          follow = {
              { key = "souls", zh = "破碎之魂", en = "Shattered Souls", off = { 4.7, 5.4 },
                bar = true, text = true, sound = true, sev = 3, say = { TANK = "killspirit", DAMAGER = "killspirit" }, src = FIT, n = 11,
                act = { ALL = T("转火破碎之魂", "Switch to the Shattered Souls"), DAMAGER = T("转火灵魂，阻止首领吸收", "Kill the souls so the boss cannot absorb them") } },
              -- follows the soul tether recognition, same time as the souls
              -- 1.6.5: the Malady (the shattered souls reach the boss) comes 17.7 to 34.5 s after the cast starts; the event runs about 3.0 s after the start
              { key = "plague", spell = 1270427, ownName = true, zh = "疾病风险", en = "Malady risk", off = { 14.7, 31.5 },
                bar = true, text = true, sound = true, sev = 3, lead = 25, say = { TANK = "killspirit", DAMAGER = "killspirit", HEALER = "aesoon" }, src = COV, n = 14, guess = true,
                -- for every role: in the three fights of 2026-12-15 most deaths came 1 to 5 s after the souls reached the boss
                act = { TANK = T("灵魂将到首领，留减伤", "Souls are reaching the boss, save defensives"), HEALER = T("灵魂爆炸叠疾病，留减伤", "Souls stack disease, save defensives"), DAMAGER = T("立刻击杀剩余灵魂", "Kill the remaining souls now") } },
          },
          shadow = { { key = "haunt2", spell = 1269872, off = { 0.6, 9.6 } } } },
        -- 1.6.5: the next Soul Tether (planned by the recognition of one; bar and text, no voice)
        { key = "nexttether", spell = 1270498, ownName = true, zh = "下一次灵魂束缚", en = "Next Soul Tether", kind = "list", times = { { 34.2, 51.1 } },
          bar = true, text = true, sound = false, sev = 1, lead = 25, src = TAIL, n = 14,
          act = { ALL = T("灵魂束缚即将到来", "Soul Tether is coming") } },
    },
})

-- 3347 Council of Thorns. Pure pull clock, each druid has its own cycle or list of windows. Berserk has no cast event.
ns.Boss({
    id = 3347, map = MAP, zh = "荆棘议会", en = "Council of Thorns",
    brief = {
        TANK = {
            T("四个德鲁伊的坦克分配和站位按团队约定，首领之间分开站；森达瑞尔的坦克带他远离团队。", "Tank assignments and positions for the four druids follow your raid's plan, and the bosses stand apart. The tank on Sendariel takes him away from the raid."),
            T("贝林·灰叶变熊后重殴约每 6 秒一次，坦克轮流开减伤。奥术虚弱会一直挂在一名坦克身上，不单独提醒。", "After Baelin Ashleaf turns into a bear, Maul lands about every 6 seconds. Tanks take turns using defensive cooldowns. Arcane Weakness stays on one tank the whole time and has no alert of its own."),
            T("飓风读条时先出圈，再转目标。", "Move out of the Hurricane circle first during the cast, then change targets."),
        },
        HEALER = {
            T("吃重殴的坦克要留直接治疗，团队跑飓风时也不要离开坦克的治疗范围。", "Keep direct heals on the tank taking Maul. Even while the raid runs from Hurricane, stay within healing range of the tank."),
            T("群体虫群每约 46 秒一次，毒要立刻驱，历史上最长一次灭团打死 9 人。", "Mass Insect Swarm comes about every 46 seconds. Dispel the poison at once. One wipe in the records killed 9 players."),
            T("飓风每约 34 秒一次，团队要跑出圈，提前把全团抬满。", "Hurricane comes about every 34 seconds. The raid runs out of the circle. Raise the whole raid to full health in advance."),
        },
        DAMAGER = {
            T("梅芙·语风的宁静每约 22 秒一次，每次都必须打断，不断则议会回血。", "Mave Whisperwind casts Tranquility about every 22 seconds. Every cast must be interrupted or the council heals."),
            T("飓风读条开始就跑出圈，先出圈再输出。", "Run out of the Hurricane circle as the cast starts, and deal damage only after leaving it."),
            T("树人一出现就清掉，不要让它们冲到治疗身上。", "Kill the Treants as soon as they appear and do not let them reach the healers."),
        },
    },
    mechs = {
        { key = "tranq", spell = 1280634, zh = "宁静", en = "Tranquility", kind = "list", times = { { 20.2, 20.9 }, { 40.9, 43.8 }, { 61.6, 65.9 }, { 82.3, 88.3 }, { 104.0, 110.1 }, { 124.6, 132.5 }, { 145.2, 154.6 }, { 165.8, 176.4 }, { 186.4, 199.5 }, { 207.0, 221.3 }, { 228.9, 243.2 }, { 253.4, 265.0 }, { 274.1, 286.8 }, { 294.7, 307.5 }, { 315.3, 325.2 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "kickcast", src = COV, n = 14,
          act = { ALL = T("打断宁静", "Interrupt Tranquility") } },
        -- keep
        { key = "hurricane", spell = 1289129, zh = "飓风", en = "Hurricane", kind = "cycle", first = { 30.0, 31.2 }, gap = { 33.6, 34.0 },
          bar = true, text = true, sound = true, sev = 2, voice = "runout", src = FIT, n = 14,
          act = { ALL = T("跑出飓风范围", "Run out of the Hurricane area"), HEALER = T("抬满全团", "Raise the raid to full health") } },
        { key = "swarm", spell = 1289133, zh = "群体虫群", en = "Mass Insect Swarm", kind = "list", times = { { 45.7, 50.7 }, { 91.8, 99.4 }, { 137.9, 146.7 }, { 184.0, 196.4 }, { 230.1, 245.2 }, { 277.0, 292.4 }, { 322.0, 341.0 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, role = { HEALER = true }, voice = "aesoon", src = COV, n = 14,
          act = { HEALER = T("准备解毒", "Get ready to cure the poison") } },
        { key = "treants", spell = 1281765, zh = "自然之力", en = "Force of Nature", kind = "list", times = { { 15.3, 21.9 }, { 42.0, 49.8 }, { 70.6, 83.8 }, { 102.0, 111.3 }, { 129.9, 145.3 }, { 156.7, 180.4 }, { 189.5, 214.4 }, { 220.5, 237.7 }, { 252.6, 271.1 }, { 283.7, 305.0 }, { 311.7, 326.4 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, say = { TANK = "mobsoon", DAMAGER = "mobsoon" }, src = TAIL, n = 14,
          act = { TANK = T("接住树人", "Pick up the Treants"), DAMAGER = T("转火击杀树人", "Switch to the Treants and kill them") } },
        { key = "roar", spell = 1289145, zh = "强化咆哮", en = "Empowering Roar", kind = "cycle", first = { 60.7, 62.0 }, gap = { 70.5, 70.6 },
          bar = true, text = true, sound = true, sev = 2, role = { TANK = true }, voice = "moveboss", src = FIT, n = 14,
          act = { TANK = T("拉开首领间距", "Keep the bosses apart") } },
        { key = "cat", spell = 1289136, zh = "猎豹形态", en = "Cheetah Form", kind = "list", times = { { 5.1, 6.2 }, { 20.7, 22.0 }, { 75.5, 76.6 }, { 91.3, 92.3 }, { 145.8, 147.3 }, { 161.6, 163.1 }, { 216.5, 217.7 }, { 232.3, 233.5 }, { 287.1, 288.0 }, { 302.9, 303.8 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "phasechange" }, src = COV, n = 14,
          act = { TANK = T("留好减伤", "Keep a defensive ready"), HEALER = T("重点抬坦", "Focus the tank") },
          follow = {
              -- public offset from the cat cast
              { key = "bite", spell = 1289142, zh = "凶猛撕咬", en = "Vicious Bite", off = { 6.0, 6.5 },
                bar = true, text = true, sound = true, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "slamincoming" }, src = COV, n = 14,
                act = { TANK = T("开减伤", "Use a defensive"), HEALER = T("抬满坦克", "Top up the tank") } },
          } },
        { key = "bearform", spell = 1289137, zh = "巨熊形态", en = "Bear Form", kind = "list", times = { { 35.1, 36.2 }, { 105.5, 106.5 }, { 175.8, 177.3 }, { 246.2, 247.7 }, { 288.7, 318.0 } },
          bar = true, text = true, sound = false, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, src = TAIL, n = 14,
          act = { TANK = T("留好减伤", "Keep a defensive ready"), HEALER = T("重点抬坦", "Focus the tank") },
          follow = {
              -- public offset; later Mauls every 6.1 s are the same response
              { key = "maul", spell = 1289144, zh = "重殴", en = "Maul", off = { 3.9, 5.6 },
                bar = true, text = true, sound = true, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "slamincoming" }, src = COV, n = 14,
                act = { TANK = T("连续重击，轮流减伤", "Repeated hits, take turns on defensives"), HEALER = T("连续抬满坦克", "Keep the tank topped up") } },
          } },
        { key = "rip", spell = 1289141, zh = "割裂", en = "Rip", kind = "list", times = { { 15.7, 17.1 }, { 86.4, 87.5 }, { 156.7, 158.2 }, { 227.5, 228.6 }, { 298.0, 299.0 } },
          bar = true, text = true, sound = false, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, src = COV, n = 14,
          act = { TANK = T("流血，开减伤", "Bleeding, use a defensive"), HEALER = T("持续抬坦", "Keep the tank up") } },
        { key = "bark", spell = 1289128, zh = "树皮术", en = "Barkskin", kind = "list", times = { { 10.5, 11.2 }, { 31.1, 34.2 }, { 51.7, 54.9 }, { 72.3, 76.4 }, { 92.9, 97.1 }, { 113.5, 117.7 }, { 136.5, 139.6 }, { 157.1, 160.2 }, { 177.8, 180.8 }, { 198.4, 203.9 }, { 219.0, 224.6 }, { 239.6, 245.2 }, { 260.3, 262.0 }, { 280.9, 282.7 }, { 301.9, 306.2 }, { 322.6, 326.9 } },
          bar = true, text = true, sound = false, sev = 2, lead = 25, role = { DAMAGER = true }, src = COV, n = 14,
          act = { DAMAGER = T("首领减伤，爆发留后", "The boss takes less damage, hold bursts") } },
        { key = "stun", spell = 1289143, zh = "昏迷", en = "Stun", kind = "list", times = { { 65.1, 66.2 }, { 135.5, 136.6 }, { 205.8, 207.3 }, { 263.4, 277.7 }, { 323.0, 336.4 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, say = { DAMAGER = "dpshard" }, src = COV, n = 14,
          act = { TANK = T("贝林昏迷，稳住位置", "Baelin is stunned, hold your position"), HEALER = T("趁机补满全团", "Top up the raid now"), DAMAGER = T("贝林昏迷，全力输出", "Baelin is stunned, full damage") } },
    },
})

-- 3348 Nythus the Dreambound. Windows come from the coverage file; the dream and the waking are live prompts from the long cast recognition.
ns.Boss({
    id = 3348, map = MAP, zh = "缚梦者尼苏斯", en = "Nythus the Dreambound",
    -- 1.6.4: a boss level cast still running 3.3 s after its start is Unstable Dream: the prompt now, and the Dreamless Waking comes 34.9 to
    -- 35.1 s after the cast start. A boss level thorn or huntress with a long cast would be taken for the dream too.
    recog = {
        drives = { "waking", "lightning", "decay" },
        -- 1.6.5: Emerald Lightning (2.0 s cast) and Breath of Decay (3.0 s) are named at their success and roll their tables (advance); the dream
        -- (a 5.0 s cast, taken at 3.3 s) clears both tables and plans every round counted from the start of the dream (public fights, not cut).
        casts = {
            { key = "lightning", dur = { 1.8, 2.2 }, gap = { 13.3, 25.1 } },
            { key = "decay", dur = { 2.8, 3.2 }, gap = { 16.1, 32.8 } },
        },
        long = { { key = "dreamnow", after = 3.3, dedupe = 5.0, plan = { { key = "waking", off = { 34.9, 35.1 } } },
                   reset = { { key = "lightning", phase = "dream", offs = { { 8.4, 13.4 }, { 21.8, 29.2 }, { 45.0, 49.8 }, { 58.6, 67.6 }, { 75.3, 87.4 }, { 89.7, 106.9 }, { 105.5, 119.9 } } },
                             { key = "decay", phase = "dream", offs = { { 13.3, 16.2 }, { 31.5, 48.6 }, { 45.0, 66.0 }, { 63.0, 84.2 }, { 80.9, 103.6 }, { 98.2, 110.3 }, { 116.1, 119.5 } } } } } },
    },
    brief = {
        TANK = {
            T("腐朽吐息会叠层，换坦层数按团队约定。", "Breath of Decay stacks. Swap tanks at the stack count your raid agreed on."),
            T("把首领拉到房间一侧，背对团队。", "Pull the boss to one side of the room, facing away from the raid."),
            T("与分散的两三人小组保持距离。", "Keep your distance from the spread out groups of two or three players."),
        },
        HEALER = {
            T("缠根痛楚是持续的全团伤害，用持续群疗，不要单补。", "Rootbound Agony is steady damage on the whole raid. Use group healing over time and do not single target."),
            T("翡翠闪电读条前把全团抬满，残血的人会死在后面的跳跃里。", "Raise the whole raid to full health before Emerald Lightning is cast. Players at low health die to the later jumps."),
            T("约 50 秒时不稳定之梦开始，放开大治疗，不用省蓝。", "Unstable Dream starts at about 50 seconds. Use big heals and do not save mana."),
        },
        DAMAGER = {
            T("两三人一组，组与组之间拉开，近战不要站在两组之间。", "Stay in groups of two or three and keep the groups apart. Melee players do not stand between two groups."),
            T("荆棘一出现就杀掉；杀不掉就眩晕，被困的人 20 秒读条完成即死亡。", "Kill the brambles as soon as they appear. If you cannot kill one, stun it. A trapped player dies when its 20 second cast completes."),
            T("梦结束后的爆发时机按团队约定。", "Use burst cooldowns after the dream ends as your raid agreed."),
        },
    },
    mechs = {
        { key = "lightning", spell = 1296416, zh = "翡翠闪电", en = "Emerald Lightning", kind = "list", times = { { 8.3, 10.2 }, { 21.6, 26.6 }, { 36.3, 43.6 }, { 58.1, 64.1 }, { 71.6, 79.8 }, { 94.4, 103.2 }, { 108.1, 121.4 }, { 125.0, 138.4 }, { 139.1, 157.4 }, { 152.7, 174.4 }, { 169.7, 193.1 }, { 186.6, 210.8 }, { 200.0, 227.3 }, { 214.5, 244.3 }, { 230.3, 262.5 }, { 244.8, 279.4 }, { 261.8, 280.9 }, { 277.5, 292.2 }, { 294.5, 306.7 }, { 311.9, 324.1 }, { 330.5, 335.9 }, { 345.8, 345.9 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "scatter", src = TAIL, n = 14, guess = true,
          act = { ALL = T("拉开和他人的距离", "Keep your distance from others"), HEALER = T("抬满全团", "Raise the raid to full health") } },
        { key = "decay", spell = 1315237, zh = "腐朽吐息", en = "Breath of Decay", kind = "list", times = { { 12.5, 15.0 }, { 29.5, 33.9 }, { 46.1, 65.2 }, { 64.7, 83.6 }, { 84.0, 102.9 }, { 99.4, 120.3 }, { 116.9, 138.5 }, { 133.9, 157.9 }, { 152.9, 174.9 }, { 169.9, 195.5 }, { 188.1, 213.7 }, { 205.2, 231.9 }, { 222.2, 249.1 }, { 240.5, 268.5 }, { 258.7, 286.8 }, { 275.7, 301.1 }, { 308.2, 320.5 }, { 326.4, 332.3 }, { 348.3, 348.4 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "breathsoon", src = TAIL, n = 14, guess = true,
          act = { TANK = T("首领背对团队，准备换坦", "Face away, get ready to swap"), HEALER = T("抬满高层坦克", "Top up the tank with stacks"), ALL = T("离开首领正面", "Leave the front of the boss") } },
        { key = "bramble", spell = 1334278, zh = "碾压荆棘", en = "Crushing Brambles", kind = "list", times = { { 30.0, 34.3 }, { 80.1, 87.8 }, { 131.1, 140.9 }, { 182.0, 193.1 }, { 233.0, 247.7 }, { 284.0, 295.5 }, { 335.0, 348.0 } },
          bar = true, text = true, sound = true, sev = 3, lead = 25, say = { TANK = "killmob", DAMAGER = "killmob", HEALER = "aesoon" }, src = TAIL, n = 14,
          act = { TANK = T("帮忙击杀荆棘", "Help kill the brambles"), HEALER = T("抬满被困目标", "Top up the trapped player"), DAMAGER = T("击杀荆棘，必要时晕", "Kill the brambles, stun if needed") } },
        { key = "dream", spell = 1270643, zh = "不稳定之梦", en = "Unstable Dream", kind = "list", times = { { 47.1, 54.4 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "phasechange", src = COV, n = 14,
          act = { TANK = T("稳住位置", "Hold your position"), HEALER = T("全力治疗", "Heal with everything"), DAMAGER = T("集中输出", "Focus your damage") } },
        { key = "dreamnow", spell = 1270643, zh = "不稳定之梦", en = "Unstable Dream", kind = "live",
          text = true, sound = true, sev = 2, voice = "phasechange", src = COV, n = 14,
          act = { TANK = T("稳住位置", "Hold your position"), HEALER = T("全力治疗", "Heal with everything"), DAMAGER = T("集中输出", "Focus your damage") } },
        { key = "waking", spell = 1270648, zh = "无梦觉醒", en = "Dreamless Waking", kind = "list", times = { { 82.1, 89.4 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, say = { DAMAGER = "dpshard" }, src = COV, n = 14,
          act = { TANK = T("保持朝向", "Keep facing the boss"), HEALER = T("补满全团", "Top up the raid"), DAMAGER = T("开爆发打易伤", "Burst the vulnerable boss") } },
    },
})

-- 3349 The Wild King. Windows come from the coverage file; the health driven events (Dreamfall, Convoke the Spirits, Wild Form) are live prompts or planned after one.
ns.Boss({
    id = 3349, map = MAP, zh = "荒野之王", en = "The Wild King",
    -- 1.6.4: a boss level cast still running 3.3 s after its start is Wild Form, recognised once per fight; the green pool follows 15.7 to 21.9 s later.
    recog = {
        drives = { "pool" },
        long = { { key = "wildformnow", after = 3.3, dedupe = 5.0, once = true, plan = { { key = "pool", off = { 15.7, 21.9 } } } } },
    },
    brief = {
        TANK = {
            T("Dire Laceration 留下流血，换坦时机按团队约定。", "Dire Laceration leaves a bleed. Swap tanks as your raid agreed."),
            T("不要让首领站在绿色水池里，池子会给首领回血。", "Do not let the boss stand in the green pools. They heal the boss."),
            T("闪电链会弹跳，拉首领的坦克远离团队。", "Chain Lightning jumps between players. The tank holding the boss stays away from the raid."),
        },
        HEALER = {
            T("约 85% 首领血量时梦境坠落开始，全团持续伤害贯穿全程，读条前抬满。", "Dreamfall starts at about 85% boss health and damages the raid for the rest of the fight. Raise the raid to full health before the cast."),
            T("留蓝，约 44% 进入第三阶段，治疗压力最大。", "Save mana. At about 44% the third phase starts and healing pressure is highest."),
            T("恶毒侵染要立刻解毒，不要硬奶。", "Remove Malignancy with a poison dispel at once and do not heal through it."),
        },
        DAMAGER = {
            T("野性之灵到达目标会爆炸，在靠近前击杀。", "A Wild Spirit explodes when it reaches its target. Kill it before it gets close."),
            T("蜘蛛形态的茧靠拢用范围技能一次打破。", "Gather the cocoons of the spider form and break them with one area attack."),
            T("看到绿色水池立刻走出，哪怕还能打到首领。", "Leave a green pool at once, even if you could still reach the boss."),
        },
    },
    mechs = {
        { key = "shift", spell = 1268815, zh = "变形", en = "Shape Shift", kind = "list", times = { { 20.2, 22.2 }, { 55.5, 58.6 }, { 100.5, 103.5 }, { 136.4, 140.8 }, { 173.3, 186.4 }, { 217.5, 221.2 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "phasechange", src = COV, n = 14,
          act = { TANK = T("准备换坦", "Get ready to swap"), HEALER = T("准备群疗", "Get ready for group heals"), ALL = T("准备应对新形态", "Get ready for the new form") },
          follow = {
              { key = "formskill", spell = 1269904, ownName = true, zh = "形态技能", en = "Form ability", off = { 9.7, 18.2 },
                bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "watchstep", src = COV, n = 14, guess = true,
                act = { TANK = T("防恐惧，躲开落点", "Fear ward, avoid the landing"), HEALER = T("准备解毒、驱散恐惧", "Ready to cure poison and fear"), DAMAGER = T("见茧集火，见砸分散", "Burst cocoons, spread for slams") } },
          } },
        -- public first events 47.0 to 94.1 s
        { key = "dreamfall", spell = 1269045, zh = "梦境陨落", en = "Dreamfall", kind = "list", times = { { 47.0, 94.1 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, role = { HEALER = true }, voice = "aesoon", src = COV, n = 14, guess = true,
          act = { HEALER = T("大团伤，留好减伤", "Big raid damage, save defensives") } },
        -- public first events 112.5 to 142.6 s
        { key = "convoke", spell = 1269047, zh = "召唤众灵", en = "Convoke the Spirits", kind = "list", times = { { 112.5, 142.6 } },
          bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "ghostsoon", src = COV, n = 14, guess = true,
          act = { TANK = T("留出风筝路线", "Leave a kiting route"), HEALER = T("抬满被追的人", "Top up the chased player"), DAMAGER = T("立即转火灵魂", "Switch to the spirits now") } },
        { key = "wildformnow", spell = 1269150, zh = "野性形态", en = "Wild Form", kind = "live",
          text = true, sound = true, sev = 3, voice = "phasechange", src = COV, n = 14,
          act = { TANK = T("准备连续换坦", "Get ready to swap repeatedly"), HEALER = T("抬满全团", "Top up the raid"), DAMAGER = T("准备爆发", "Get ready to burst") } },
        -- planned after the wild form is recognised {15.7, 21.9}
        { key = "pool", spell = 1269048, zh = "同化", en = "Assimilation", kind = "list", times = {},
          bar = true, text = true, sound = true, sev = 2, lead = 25, say = { TANK = "moveboss", DAMAGER = "watchstep", HEALER = "watchstep" }, src = COV, n = 14,
          act = { TANK = T("拉首领离开绿池", "Pull the boss out of the green pool"), ALL = T("离开绿池", "Leave the green pool") } },
    },
})

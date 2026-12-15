local _, ns = ...
-- Hyjal Summit encounters other than 3337 (Bandalar.lua) and 3344 (Decay.lua).
-- brief: briefing card, three lines per role, from 证据/机制表/<id>.md section 2 ("开打前要点卡"). Every encounter has one.
-- mechs: predicted bars only for mechanisms that run on the pull clock (证据/调查/阶段与血量分析.md). The windows come from
-- tools/fit_cycles.py (证据/调查/时间表重算-1.3.4.md): each mechanism is fitted to a pull-clock grid; it gets a cycle (first and
-- gap) only when at least 8 fights agree, at least 95 percent of the casts fall inside the windows and the window at round 6 is
-- narrow; otherwise a list of fixed opening moments (each seen in at least 90 percent of the fights that reached it, at most
-- 12 s wide); otherwise no bar. Windows are rounded outward to 0.1 s. Anything driven by health, phase, kill order or the time
-- since another unit became active has no bar and appears only in the briefing.
-- src names the evidence file the windows come from; n is the number of fights in the fit (public kills plus local pulls).
-- kind "event": no prediction. It fires when Signals.lua recognises the shape of the cast (see pattern on the boss).
-- act: one action sentence per audience (TANK, HEALER, DAMAGER, ALL), only where the sentence holds for the whole role.
-- voice: key of a voice pack clip (plan 11.1: the mechanism then has sound = true and plays it at the start of its window) (Data/VoiceKeys.lua lists the keys and packs that have the file).
local function T(zh, en) return { zh = zh, en = en } end
local FIT = "时间表重算-1.3.4.md"
local MAP = 2981

-- 3338 Old Gloomlurker. Chinese encounter names follow the zhCN achievement wording (cross-checked against two sources;
-- 3337, 3339 and 3344 also against local combat logs).
ns.Boss({
    id = 3338, map = MAP, zh = "老暮暗潜伏者", en = "Old Gloomlurker",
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
        { key = "beseech", spell = 1315307, zh = "祈求迷雾", en = "Beseech the Mists", kind = "cycle",
          first = { 29.2, 31.3 }, gap = { 43.6, 43.7 }, bar = true, text = true, sound = true, sev = 2, voice = "mobsoon",
          src = FIT, n = 17,
          act = { HEALER = T("开群疗顶住持续伤害", "Use group healing"), DAMAGER = T("集火迷雾小怪", "Focus the mist adds") } },
        { key = "mournful", spell = 1306438, zh = "悲哀之击", en = "Mournful Blow", kind = "cycle",
          first = { 35.0, 37.0 }, gap = { 35.1, 35.2 }, bar = true, text = false, sound = true, voice = "defensive", sev = 2,
          role = { TANK = true, HEALER = true },
          src = FIT, n = 17 },
        { key = "gruesome", spell = 1271848, zh = "阴森哀嚎", en = "Gruesome Wail", kind = "list",
          times = { { 15.6, 20.3 }, { 33.9, 42.0 } }, bar = true, text = false, sound = true, voice = "aesoon", sev = 1,
          role = { HEALER = true },
          src = FIT, n = 17 },
    },
})

-- 3339 Time-Lost Battalion. Three bosses swap by health; their abilities count from the moment each one enters.
-- Only the opening casts of Vaelorian, Metamorphosis and Fel Kindling, and the first wave of Bear Form are fixed enough for a
-- bar. Avalanche Wave has no bar: its first cast is spread over about 30 s.
ns.Boss({
    id = 3339, map = MAP, zh = "迷时军团", en = "Time-Lost Battalion",
    brief = {
        TANK = {
            T("新首领上场时，没拉首领的坦克立刻接住它。", "When a new boss steps in, the tank not holding a boss picks it up at once."),
            T("瓦洛里安变回人形与回场时仇恨清零，立刻嘲讽。", "Vaelorian's threat resets when he turns back to human form and when he returns. Taunt at once."),
            T("让巴萨图斯背对团队，投掷巨石只打正面。", "Face Basaltus away from the raid. Boulder Toss only hits the front."),
        },
        HEALER = {
            T("恶魔变形期间全团持续受伤，开群疗。", "During Metamorphosis the whole raid takes steady damage. Use group healing."),
            T("邪能薪火每轮点四至五人，驱散魔法。", "Fel Kindling marks four to five players each round. Dispel magic."),
            T("阿斯特蕾亚在场时留意全团血量，提前抬血。", "While Astraea is active, watch raid health and raise it in advance."),
        },
        DAMAGER = {
            T("新首领上场时，转火顺序按团队约定。", "When a new boss steps in, follow your raid's target order."),
            T("阿斯特蕾亚开盾时，全力打破棱彩神盾。", "When Astraea shields, break Prismatic Aegis with everything you have."),
            T("永远不站巴萨图斯正面，被点名的人离开人群。", "Never stand in front of Basaltus. A marked player leaves the group."),
        },
    },
    mechs = {
        { key = "meta", spell = 1291019, zh = "恶魔变形", en = "Metamorphosis", kind = "list",
          times = { { 30.0, 39.8 } }, bar = true, text = true, sound = true, voice = "aesoon", sev = 2,
          role = { HEALER = true },
          src = FIT, n = 22,
          act = { HEALER = T("开群疗顶住持续伤害", "Use group healing") } },
        { key = "kindling", spell = 1290729, zh = "邪能薪火", en = "Fel Kindling", kind = "list",
          times = { { 10.5, 20.4 } }, bar = true, text = true, sound = false, sev = 1,
          role = { HEALER = true },
          src = FIT, n = 22,
          act = { HEALER = T("准备驱散魔法", "Get ready to dispel magic") } },
        { key = "bear", spell = 1294092, zh = "熊形态", en = "Bear Form", kind = "list",
          times = { { 91.3, 95.5 } }, bar = true, text = false, sound = true, voice = "mobsoon", sev = 1,
          src = FIT, n = 22 },
    },
})

-- 3340 Sylvestris Dusksong. Two health thresholds (about 79% and 59%); only the first two Charged Shots come before the first one.
ns.Boss({
    id = 3340, map = MAP, zh = "希尔维斯翠丝·暮歌", en = "Sylvestris Dusksong",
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
            T("Elune's Grace 出现后打没有护盾的一个，持续伤害两边都挂。", "After Elune's Grace, attack the one without a shield. Apply damage over time to both."),
        },
    },
    mechs = {
        { key = "charged", spell = 1272771, zh = "Charged Shot", en = "Charged Shot", kind = "list",
          times = { { 10.5, 14.8 }, { 27.6, 33.0 } }, bar = true, text = false, sound = true, voice = "defensive", sev = 2,
          role = { TANK = true, HEALER = true },
          src = FIT, n = 14 },
    },
})

-- 3341 Anara Chillwind. Pure pull clock. The opening of the first moon phase has two timetables of unknown cause,
-- so Lunar Mark, Lunar Fire and Starfall have no bar. Singularity was seen in 7 kills only. Umbral Mark and Umbral Fire come in
-- pairs about 31 s apart and then irregularly, so they have the first two moments only.
ns.Boss({
    id = 3341, map = MAP, zh = "阿娜拉·寒风", en = "Anara Chillwind",
    brief = {
        TANK = {
            T("带 Lunar Fire 或 Umbral Fire 的坦克跑到远离人群处，另一个坦克立刻嘲讽接手。", "The tank with Lunar Fire or Umbral Fire runs away from the group and the other tank taunts the boss at once."),
            T("两个坦克按 Fire 来回换，每次都换。", "The two tanks swap on every Fire."),
            T("首领不要拉回旧的 Umbral Void。", "Do not pull the boss back into an old Umbral Void."),
        },
        HEALER = {
            T("Lunar Mark 与 Umbral Mark 不要立刻驱散，等被点名者到外圈再驱。", "Do not dispel Lunar Mark or Umbral Mark at once. Wait until the marked player reaches the outer edge."),
            T("Starfall 与 Lunar Cascade 读条前把全团抬满。", "Raise the whole raid to full health before Starfall and Lunar Cascade."),
            T("Singularity 读条时跟随全团向外跑，不要留在中央。", "During the Singularity cast run outward with the raid and do not stay in the middle."),
        },
        DAMAGER = {
            T("被点名者走到外圈，其他人离开地面效果。", "A marked player goes to the outer edge. Everyone else leaves the ground effects."),
            T("Starfall 读条结束的一刻立刻移开三码，远程保持三码间隔。", "Move three yards away the moment the Starfall cast ends. Ranged players keep three yards apart."),
            T("Singularity 读条开始就远离中央，持续向外跑。", "Move away from the middle as the Singularity cast starts and keep running outward."),
        },
    },
    mechs = {
        { key = "bulwark", spell = 1271632, zh = "Astral Bulwark", en = "Astral Bulwark", kind = "cycle",
          first = { 60.1, 61.5 }, gap = { 141.2, 141.3 }, bar = true, text = true, sound = true, voice = "aesoon", sev = 2,
          src = FIT, n = 14,
          act = { ALL = T("准备承受三波伤害", "Prepare for three waves of damage"), HEALER = T("抬满团血", "Raise the raid to full health") } },
        { key = "cascade", spell = 1288388, zh = "Lunar Cascade", en = "Lunar Cascade", kind = "cycle",
          first = { 63.2, 65.2 }, gap = { 141.9, 142.0 }, bar = true, text = true, sound = true, voice = "pushbackincoming", sev = 2,
          src = FIT, n = 14,
          act = { ALL = T("避免被击退进地面效果", "Avoid being knocked back into ground effects"), HEALER = T("抬满团血", "Raise the raid to full health") } },
        { key = "umark", spell = 1271352, zh = "Umbral Mark", en = "Umbral Mark", kind = "list",
          times = { { 80.2, 82.2 }, { 111.8, 114.9 } }, bar = true, text = true, sound = false, sev = 2,
          src = FIT, n = 14,
          act = { ALL = T("远离虚空地面", "Stay away from the void ground"), TANK = T("避免把首领拉进虚空", "Do not pull the boss into the void") } },
        { key = "ufire", spell = 1270651, zh = "Umbral Fire", en = "Umbral Fire", kind = "list",
          times = { { 89.9, 91.9 }, { 121.5, 124.5 } }, bar = true, text = false, sound = true, voice = "swapsoon", sev = 2,
          role = { TANK = true, HEALER = true },
          src = FIT, n = 14 },
    },
})

-- 3342 Elder Minderel. Phase 2 starts on a condition that cannot be read (the friendly Ala'ro at full health),
-- and the abilities seen in phase 1 either stop at that moment or are too scattered, so there is no bar.
ns.Boss({
    id = 3342, map = MAP, zh = "长者敏德雷尔", en = "Elder Minderel",
    brief = {
        TANK = {
            T("两个坦克各拉一个 Huntress 并分开，第三个收其余小怪集中顺劈。", "Two tanks each pick up one Huntress and keep them apart. The third gathers the other adds for cleave."),
            T("不要把小怪拉进边缘的水里，会重置。", "Do not pull adds into the water at the edge. It resets them."),
            T("Faerie Fire 落在当前坦克身上时换坦。", "Swap tanks when Faerie Fire lands on the current tank."),
        },
        HEALER = {
            T("阶段 1 把友方野神 Ala'ro 奶满，才能进入阶段 2。", "In phase 1 heal the friendly Ala'ro to full health. Only then does phase 2 start."),
            T("Moonfire 全团持续受伤，Cyclone 之前把团血抬高。", "Moonfire damages the whole raid over time. Raise raid health before Cyclone."),
            T("开怪前分配好解诅咒（Enfeeble）、解毒（Bloom）、驱散魔法（Lucent Beam）的人。", "Before the pull, assign who removes curses (Enfeeble), poison (Bloom) and magic (Lucent Beam)."),
        },
        DAMAGER = {
            T("阶段 1 不要打 Minderel，去杀小怪。", "In phase 1 do not attack Minderel. Kill the adds."),
            T("Druid of the Claw 一出现就集火并控制，不让它靠近治疗。", "Focus and control Druid of the Claw as soon as it appears. Keep it away from healers."),
            T("Cyclone 沿首领面朝方向飞出，看朝向，横向离开直线。", "Cyclone flies in the direction the boss faces. Watch the facing and step sideways out of the line."),
        },
    },
    mechs = {},
})

-- 3343 Tracker Stillwind. Pure pull clock; Enrage comes at about 15% health and is in the briefing only. Multi-Shot and Howling
-- Wind come in pairs and then after a long pause, so they are lists. Serrated Barb and Freezing Arrow have first windows too
-- wide to draw, and Pierce Armor is instant with no single repeat interval.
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
            T("Multi-Shot 之后补满被击中的人。", "After Multi-Shot, top up everyone who was hit."),
            T("被 Freezing Trap 冻住的人，在下一次 Multi-Shot 前抬满。", "Raise anyone frozen by a Freezing Trap to full health before the next Multi-Shot."),
        },
        DAMAGER = {
            T("Multi-Shot 锥形里的人横向走出，远程站得靠近首领。", "Players inside the Multi-Shot cone step out sideways. Ranged players stand close to the boss."),
            T("Freezing Arrow 点名后，把落点丢到场边，不要丢在中间。", "After Freezing Arrow marks you, drop the landing spot at the edge and not in the middle."),
            T("Howling Wind 读条时回到中间，首领无敌，停手。", "During the Howling Wind cast return to the middle. The boss is immune, so stop attacking."),
        },
    },
    mechs = {
        { key = "multishot", spell = 1293958, zh = "Multi-Shot", en = "Multi-Shot", kind = "list", loop = 2,
          times = { { 10.5, 12.2 }, { 31.1, 32.8 }, { 102.6, 104.6 }, { 123.2, 125.2 }, { 193.5, 196.6 }, { 214.2, 217.2 } }, bar = true, text = true, sound = true, voice = "frontal", sev = 2,
          src = FIT, n = 14,
          act = { ALL = T("横向走出锥形", "Step sideways out of the cone"), HEALER = T("补满被击中的人", "Top up everyone who was hit") } },
        { key = "howling", spell = 1285990, zh = "Howling Wind", en = "Howling Wind", kind = "list", loop = 2,
          times = { { 55.8, 57.2 }, { 84.6, 86.3 }, { 148.0, 149.4 }, { 177.2, 178.5 } }, bar = true, text = true, sound = true, voice = "movecenter", sev = 2,
          src = FIT, n = 14,
          act = { ALL = T("回场地中间集合", "Gather in the middle of the platform") } },
    },
})

-- 3345 Gharalis the Abyssal. Gharalis falls at 54 to 68 s and Kathris takes over for about 35 s, so only the first casts
-- of phase 1 are on the pull clock, so both mechanisms are lists. The two instant abilities have no single repeat interval, so
-- they have no bar.
ns.Boss({
    id = 3345, map = MAP, zh = "深渊者加拉里斯", en = "Gharalis the Abyssal",
    recog = {
        drives = { "spit", "scream" },
        spitGap = { 15.3, 20.7 },          -- measured (tools/recog_fit.py): Rotting Spit start to the next start while the boss is out
        bands = { scream = { 1.7, 2.5 }, spit = { 2.5, 3.5 } },       -- cast duration classes, seconds [lo, hi)
        minDur = 0.5, maxWidth = 6.0,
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
            T("加拉里斯倒下后约 35 秒复活，爆发时机按团队约定。", "Gharalis revives about 35 seconds after falling. Use burst cooldowns as your raid agreed."),
        },
    },
    mechs = {
        { key = "spit", spell = 1263726, zh = "腐烂喷吐", en = "Rotting Spit", kind = "list",
          times = { { 8.0, 8.9 }, { 24.2, 28.4 }, { 41.1, 48.4 } }, bar = true, text = true, sound = true, voice = "watchstep", sev = 1,
          src = FIT, n = 15,
          act = { ALL = T("走出紫色酸液", "Move out of the purple acid"), TANK = T("让首领背对团队", "Face the boss away from the raid") } },
        { key = "scream", spell = 1263086, zh = "沸腾尖啸", en = "Boiling Scream", kind = "list",
          times = { { 11.0, 12.6 }, { 44.6, 48.4 } }, bar = true, text = false, sound = true, voice = "aesoon", sev = 2,
          src = FIT, n = 15 },
    },
})

-- 3346 Kathris the Haunted. Soul Tether comes at 30%, 20% and 10% health, so everything after the opening is health driven.
-- Tortured Mind is instant with no single repeat interval and has no bar. The opening casts are lists. The Soul Tether itself
-- is recognised from the shape of its events (pattern), not predicted: the "tether" event shows text, voice and a 30 s bar.
-- shadow: what is only written to the recording (the first Haunt after the channel, 0.6 to 9.6 s after it ends).
ns.Boss({
    id = 3346, map = MAP, zh = "鬼影缠身的卡斯里斯", en = "Kathris the Haunted",
    pattern = { key = "tether", yell = { -0.3, 0.6 }, channelAt = { 2.7, 3.3 } },
    -- 1.6.3: Haunt (a 1.5 s cast that turns into a channel) and Soul Tether (a 3.0 s cast that turns into a channel) are told apart by how old the
    -- cast is when the channel starts (证据/调查/识别数值-1.6.3.md, tools/recog_fit.py --check). Haunt: a prompt now and the next Haunt is planned;
    -- Soul Tether: the next Haunt is planned (the tether itself is shown by the shape recognition above).
    recog = {
        drives = { "haunt" },
        hauntAt = { 1.35, 1.70 },          -- age of the cast at the channel start: Haunt (measured 1.49 to 1.55 s)
        tetherAt = { 2.70, 3.30 },         -- Soul Tether (measured 3.00 to 3.03 s); older than this: channel_off, the candidate is dropped
        hauntNext = { 26.6, 34.0 },        -- Haunt start to the next Haunt start while no Soul Tether is between
        tetherNext = { 33.6, 42.6 },       -- Soul Tether start to the next Haunt start
        hauntDedupe = 5.0, tetherDedupe = 20.0,      -- engineering: the same channel arriving on another unit token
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
        { key = "bolt", spell = 1269404, zh = "笼罩之箭", en = "Shrouding Bolt", kind = "list",
          times = { { 4.4, 5.8 }, { 27.7, 37.6 } }, bar = true, text = false, sound = true, voice = "defensive", sev = 1,
          role = { TANK = true, HEALER = true },
          src = FIT, n = 20 },
        { key = "shriek", spell = 1269546, zh = "尖啸", en = "Shriek", kind = "list",
          times = { { 6.6, 8.2 }, { 14.3, 19.1 }, { 27.1, 34.8 } }, bar = true, text = false, sound = true, voice = "kickcast", sev = 2,
          src = FIT, n = 20 },
        { key = "haunt", spell = 1269872, zh = "鬼影缠身", en = "Haunt", kind = "list",
          times = { { 20.3, 25.4 } }, bar = true, text = false, sound = false, sev = 1,
          src = FIT, n = 20 },
        -- 1.6.3: never predicted. Shown when a Haunt channel starts (trial "recast"); no voice key, the built-in sound plays.
        { key = "hauntnow", spell = 1269872, zh = "鬼影缠身", en = "Haunt", kind = "live",
          text = true, sound = true, sev = 2, src = FIT, n = 17,
          act = { ALL = T("全团受伤，抬血", "Raid damage, heal the raid") } },
        { key = "tether", spell = 1270498, zh = "灵魂束缚", en = "Soul Tether", kind = "event", dur = 30.0,
          bar = true, text = true, sound = true, sev = 3, voice = "ghostsoon",
          src = FIT, n = 11,
          act = { ALL = T("灵魂即将出现", "The souls are about to appear") },
          -- the Shattered Souls appear 8.0 to 8.1 s after the cast starts; the shape is recognised 2.7 to 3.3 s after it (证据/机制表/3346.md)
          follow = { { key = "souls", zh = "破碎之魂", en = "Shattered Souls", off = { 4.7, 5.4 }, bar = true, text = true, sound = true,
              voice = "killspirit", sev = 3, act = { ALL = T("转火破碎之魂", "Switch to the Shattered Souls") } } },
          shadow = { { key = "haunt2", spell = 1269872, off = { 0.6, 9.6 } } } },
    },
})

-- 3347 Council of Thorns. Pure pull clock, each druid has its own cycle. Barkskin and Maul are left out as the evidence
-- table advises (Barkskin is nearly permanent, Maul repeats every 6 s). Berserk has no cast event.
ns.Boss({
    id = 3347, map = MAP, zh = "荆棘议会", en = "Council of Thorns",
    brief = {
        TANK = {
            T("四个德鲁伊的坦克分配和站位按团队约定；森达瑞尔的坦克带他远离团队。", "Tank assignments and positions for the four druids follow your raid's plan. The tank on Sendariel takes him away from the raid."),
            T("贝林·灰叶变熊后重殴约每 6 秒一次，坦克轮流开减伤。", "After Baelin Ashleaf turns into a bear, Maul lands about every 6 seconds. Tanks take turns using defensive cooldowns."),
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
        { key = "tranq", spell = 1280634, zh = "宁静", en = "Tranquility", kind = "list",
          times = { { 20.2, 20.9 }, { 40.9, 43.8 }, { 61.6, 65.9 }, { 82.3, 88.3 }, { 104.0, 110.1 }, { 124.6, 132.5 }, { 145.2, 154.6 }, { 165.8, 176.4 }, { 189.0, 199.5 }, { 210.9, 221.3 }, { 231.5, 243.2 }, { 253.4, 265.0 }, { 278.1, 286.8 } }, bar = true, text = false, sound = true, voice = "kickcast", sev = 2,
          src = FIT, n = 14 },
        { key = "hurricane", spell = 1289129, zh = "飓风", en = "Hurricane", kind = "cycle",
          first = { 30.0, 31.2 }, gap = { 33.6, 34.0 }, bar = true, text = true, sound = true, voice = "runout", sev = 2,
          src = FIT, n = 14,
          act = { ALL = T("跑出飓风范围", "Run out of the Hurricane area"), HEALER = T("抬满全团", "Raise the raid to full health") } },
        { key = "swarm", spell = 1289133, zh = "群体虫群", en = "Mass Insect Swarm", kind = "list",
          times = { { 45.7, 50.7 }, { 91.8, 99.4 }, { 137.9, 146.7 }, { 184.0, 195.4 } }, bar = true, text = true, sound = false, sev = 2,
          src = FIT, n = 14,
          act = { HEALER = T("抬高中毒者血量", "Raise the health of poisoned players") } },
        { key = "treants", spell = 1281765, zh = "自然之力", en = "Force of Nature", kind = "list",
          times = { { 15.3, 21.9 }, { 42.0, 49.8 }, { 70.6, 82.5 }, { 102.0, 111.3 } }, bar = true, text = true, sound = true, voice = "mobsoon", sev = 1,
          src = FIT, n = 14,
          act = { DAMAGER = T("顺劈清掉树人", "Cleave down the Treants") } },
        { key = "roar", spell = 1289145, zh = "强化咆哮", en = "Empowering Roar", kind = "cycle",
          first = { 60.7, 62.0 }, gap = { 70.5, 70.6 }, bar = true, text = false, sound = false, sev = 1,
          src = FIT, n = 14 },
    },
})

-- 3348 Nythus the Dreambound. Unstable Dream happens once at 47 to 54 s, but what drives it (time, health or energy) is
-- not known, so it and Dreamless Waking are in the briefing only. Crushing Brambles has no bar: the waves are 50 to 56 s apart
-- with too much spread (see 时间表重算-1.3.4.md).
ns.Boss({
    id = 3348, map = MAP, zh = "缚梦者尼苏斯", en = "Nythus the Dreambound",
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
        { key = "lightning", spell = 1296416, zh = "翡翠闪电", en = "Emerald Lightning", kind = "list",
          times = { { 8.3, 10.2 }, { 21.6, 26.6 }, { 36.3, 43.6 }, { 58.1, 64.1 }, { 71.6, 79.8 }, { 94.4, 103.2 }, { 108.1, 117.1 } }, bar = true, text = true, sound = true, voice = "scatter", sev = 2,
          src = FIT, n = 14,
          act = { ALL = T("拉开和他人的距离", "Keep your distance from others"), HEALER = T("抬满全团", "Raise the raid to full health") } },
        { key = "decay", spell = 1315237, zh = "腐朽吐息", en = "Breath of Decay", kind = "list",
          times = { { 12.5, 15.0 }, { 29.5, 33.9 } }, bar = true, text = false, sound = true, voice = "breathsoon", sev = 1,
          role = { TANK = true, HEALER = true },
          src = FIT, n = 14 },
    },
})

-- 3349 The Wild King. The first four shape shift windows are fixed on the pull clock (the form order is random); the fifth is
-- wider than 12 s. The three health driven events (Dreamfall, Convoke the Spirits, Wild Form) are in the briefing only.
ns.Boss({
    id = 3349, map = MAP, zh = "荒野之王", en = "The Wild King",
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
        { key = "shift", zh = "变形", en = "Shape Shift", kind = "list",
          times = { { 20.2, 22.2 }, { 55.5, 58.6 }, { 100.5, 103.5 }, { 136.4, 140.8 } },   -- the four fixed changes; later ones drift
          bar = true, text = true, sound = false, sev = 1,
          src = FIT, n = 14,
          act = { ALL = T("准备应对新形态", "Get ready for the new form") } },
    },
})

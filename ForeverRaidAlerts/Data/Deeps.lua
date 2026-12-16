local _, ns = ...
-- Barrow Deeps (map 3052), all nine encounters (1.6.6). 3488 Umbrinoth has no public kill: everything in it is an estimate.
-- Every window and every number of `recog` that names a gap or an offset is measured by tools/deeps_windows.py (证据/覆盖/深穴窗口-1.6.6.json, cast start
-- to cast start, smallest to largest value, nothing cut, rounded outward to 0.1 s); deeps_windows.py --check compares this file with the records.
-- A window { early, late, true } shows its bar only: seen in fewer than three fights, or wider than 12 s. In a table of offsets the fourth entry 0 says the
-- same and the third entry true (fewer than three fights) widens the window by 3 s on both sides when it is planned.
-- What every ability of the raid became (alert, voice, sentence per role, or the reason for none): 证据/覆盖/深穴-1.6.6.csv, checked by tools/cover_check.py.
-- Names: Chinese names are those of the client database 1.60.1.71427 (证据/调查/深穴-20261216); the game's own name of the spell is shown when it has one.
-- "engineering": a threshold chosen with a margin to the measured ranges. Public records show when an ability happened; they cannot show that its events reach the addon.
local function T(zh, en) return { zh = zh, en = en } end
local WIN = "深穴窗口-1.6.6.json"
local MAP = 3052

-- 3483 Well of Sorrow
ns.Boss({
    id = 3483, map = MAP, zh = "悲伤之井", en = "Well of Sorrow",
    recog = {
        quietGuess = true,
        drives = { "flood" },              -- keys of the mechanisms this recognition re-plans (the settings window says so on their rows)
        floodNext = { 23.0, 34.0 },         -- measured: the next Merciless Flood cast start after a cast start
        floodCast = 2.0,                   -- measured: the frost damage comes at the success of the 2.0 s cast, floodNext counts from the cast start
        floodNeed = 6,                     -- engineering: members hit by frost damage in one frame (Flood hits 7 to 10 while at least 6 are alive; see 识别数值-1.6.0.md for the other frost sources)
        floodSize = 10,                    -- engineering: the rule is for the 10 player instance only
        floodDedupe = 20, floodEarliest = 15,
        frostSchool = 16,                  -- damage type of frost in UNIT_COMBAT
    },
    brief = {
        TANK = {
            T("腐化之泪出现后立刻拉住，保护治疗。", "Pick up the Corrupted Tears as soon as they appear and protect the healers."),
            T("水流重压是瞬发的坦克重击，危险时用治疗药水。", "Hydraulic Press is an instant tank hit. Use a health potion when health is low."),
            T("任何时候不要离开首领近战范围，范围内无人时狂暴巨浪会持续打全团。", "Never leave the boss's melee range. With nobody in range, Violent Swell hits the whole raid repeatedly."),
        },
        HEALER = {
            T("无情洪水无法躲避，读条前把全团抬满。", "Merciless Flood cannot be avoided. Top the raid off before the cast ends."),
            T("势不可挡点三名随机玩家，叠层持续伤害并对 8 码内其他人造成脉冲，指定一人喊谁该清层。", "Power Overwhelming marks three players. It stacks damage and pulses on anyone within 8 yards. Assign one healer to call who should clear stacks."),
            T("腐化之泪刚出现时坦克最危险，保持坦克血量。", "The tank is most at risk when the Corrupted Tears first appear. Keep the tank's health high."),
        },
        DAMAGER = {
            T("势不可挡的目标尽量多叠层、多输出，离其他人 8 码以上，层数危险时踩绿色水池清层。", "Marked players build up stacks and deal damage but stay 8 yards from others, then use a green pool to clear the stacks when they get dangerous."),
            T("顺劈击杀腐化之泪，但不要让它们死在同一个位置，水池不能重叠。", "Cleave the Corrupted Tears down but do not let them die in one spot. Pools cannot overlap."),
            T("4:00 有硬狂暴，必须在此之前击杀。", "There is a hard enrage at 4:00. Kill the boss before then."),
        },
    },
    mechs = {
        { key = "power", spell = 1311134, zh = "势不可挡", en = "Power Overwhelming", kind = "list",
          times = { { 10.0, 11.2 }, { 40.5, 41.7 }, { 70.9, 72.7 }, { 101.1, 104.2 }, { 131.3, 133.6 }, { 161.5, 164.2 }, { 191.7, 194.6 }, { 222.8, 223.9, true } }, bar = true, text = true, sound = true, sev = 2, voice = "scatter",
          src = WIN, n = 24,
          act = { ALL = T("全团分散，离人8码以上", "Spread out and stay 8 yards from others"),
                  TANK = T("留在首领近战范围", "Stay in the boss's melee range") } },
        { key = "tears", spell = 1293400, zh = "召唤眼泪", en = "Summon Tears", kind = "list",
          times = { { 30.0, 31.2 }, { 70.1, 74.7 }, { 110.1, 115.7 }, { 150.1, 156.8 }, { 190.6, 199.1 }, { 232.3, 232.4, true } }, bar = true, text = true, sound = true, sev = 2, voice = "mobsoon",
          role = { TANK = true, DAMAGER = true },
          src = WIN, n = 24,
          act = { TANK = T("拉住腐化之泪", "Pick up the Corrupted Tears"), DAMAGER = T("顺劈击杀腐化之泪", "Cleave the Corrupted Tears down") } },
        { key = "flood", spell = 1293569, zh = "无情洪水", en = "Merciless Flood", kind = "list",
          times = { { 20.4, 25.6 }, { 44.7, 54.8 }, { 70.1, 85.8, true }, { 95.6, 113.7, true }, { 118.6, 143.9, true }, { 147.7, 174.3, true }, { 171.9, 202.2, true }, { 206.6, 228.7, true } }, bar = true, text = true, sound = true, sev = 2, voice = "aesoon",
          src = WIN, n = 24,
          act = { ALL = T("团队伤害，残血开减伤", "Unavoidable raid damage. Low players use a defensive"),
                  HEALER = T("读条前抬满全团", "Top the raid off before the cast ends") } },
        { key = "press", spell = 1293599, zh = "水流重压", en = "Hydraulic Press", kind = "list",
          times = { { 15.5, 20.5 }, { 32.3, 44.5, true }, { 51.0, 61.4 }, { 66.9, 80.7, true }, { 83.9, 100.0, true }, { 99.7, 120.5, true }, { 117.9, 141.1, true }, { 137.4, 158.0, true }, { 154.4, 177.3, true }, { 172.7, 199.7, true }, { 189.7, 206.2, true }, { 208.0, 208.1, true }, { 227.5, 227.6, true } }, bar = true, text = false, sound = false, sev = 1,
          role = { TANK = true, HEALER = true },
          src = WIN, n = 24,
          act = { TANK = T("血量低时用治疗药水", "Use a health potion when health is low"), HEALER = T("保持坦克血量", "Keep the tank's health high") } },
        -- one public fight lasted that long; the time is also the wording of the encounter guides
        { key = "enrage", spell = 1335469, zh = "狂暴", en = "Berserk", kind = "list", lead = 30, guess = true,
          times = { { 240.8, 240.9, true } }, bar = true, text = false, sound = false, sev = 2,
          src = WIN, n = 1,
          act = { ALL = T("在此之前击杀首领", "Kill the boss before this") } },
    },
})

-- 3484 Amethrax. Every named long cast plans the whole remaining fight of Crystal Breaker, Geode Pulse and Unstable Amethyst. One of 82 periods had a third
-- Geode Pulse: it is not planned. A third Crystal Breaker came in 62 of 75 periods: it is planned while it can start before the next Expulsion.
ns.Boss({
    id = 3484, map = MAP, zh = "阿梅斯拉克斯", en = "Amethrax",
    recog = {
        quietGuess = true,
        drives = { "attune", "expulsion", "breaker", "geode", "shards" },
        attuneFirst = { 30.0, 32.4 }, expulsionFirst = { 60.2, 61.1 },      -- measured: the first start of each long cast
        attuneGap = { 60.2, 61.2 }, expulsionGap = { 60.3, 60.9 },              -- measured: start to start of the same long cast
        breakerAfter = { { 8.9, 11.0 }, { 18.6, 20.7 }, { 28.3, 29.6 } }, geodeAfter = { { 8.9, 9.8 }, { 21.4, 22.1 } },       -- measured: starts after the start of Attunement / Expulsion
        breakerGap = { 9.2, 11.0 }, geodeGap = { 12.0, 12.9 },                    -- measured: start to start inside one period
        shardsAfter = { 6.9, 7.6 },                                              -- measured: the shards on the ground after the start of either long cast
        bands = { breaker = { 0.7, 1.45 }, geode = { 1.45, 2.5 }, long = { 2.5, 3.5 } },     -- cast duration classes, seconds [lo, hi)
        -- engineering
        slack = 1.0, minDur = 0.5, periods = 4,
        breakerPad = 0.6,                  -- a Breaker that cannot start this long before the next Expulsion is not planned
    },
    brief = {
        TANK = {
            T("水晶破坏者每轮两到三次，每次命中后另一名坦克立刻嘲讽。", "Crystal Breaker comes two or three times in a row. The other tank taunts right after each hit."),
            T("背靠墙站，水晶破坏者会强力击退，提前开减伤。", "Stand against a wall because Crystal Breaker knocks back hard, and use a defensive before it."),
            T("锯齿创伤每层使水晶破坏者伤害增加 50%，靠换坦避免叠层。", "Each Jagged Wounds stack adds 50% to Crystal Breaker damage. Swap tanks to avoid stacking."),
        },
        HEALER = {
            T("晶簇脉冲连续两次，两次之间把全团抬满。", "Geode Pulse comes twice in a row. Top the raid off between the two."),
            T("水晶破坏者每次之前给坦克套盾，命中后抬血。", "Shield the tank before every Crystal Breaker and heal after it lands."),
            T("紫水晶爆发后全团顺时针移动，移动期间保持治疗。", "After Amethyst Expulsion the raid moves clockwise. Keep healing while moving."),
        },
        DAMAGER = {
            T("始终站在首领背后或侧面，水晶破坏者是前方锥形。", "Stay behind or beside the boss because Crystal Breaker hits a frontal cone."),
            T("紫晶调和与紫水晶爆发约 7 秒后，地面出现不稳定的紫水晶，踩到会受伤，提前看好空地。", "About 7 seconds after Amethyst Attunement and Amethyst Expulsion, Unstable Amethyst appears on the ground and hurts anyone in it. Pick a clear spot early."),
            T("紫水晶爆发形成水晶后立刻离开，沿房间顺时针移动，之后再回来输出。", "When Amethyst Expulsion forms crystals, leave at once and move clockwise around the room, then return to deal damage."),
        },
    },
    mechs = {
        { key = "geode", spell = 1305867, zh = "晶簇脉冲", en = "Geode Pulse", kind = "list",
          times = { { 5.6, 6.1 }, { 17.7, 18.3 }, { 69.9, 70.8 }, { 82.1, 82.9 }, { 130.1, 131.4 }, { 142.8, 143.8 }, { 190.9, 192.1 }, { 203.5, 204.3 }, { 252.1, 252.7 }, { 264.2, 264.9 } }, bar = true, text = true, sound = true, sev = 2, voice = "aesoon",
          role = { HEALER = true },
          src = WIN, n = 24,
          act = { HEALER = T("两次之间抬满全团", "Top the raid off between the two hits") } },
        { key = "attune", spell = 1304518, zh = "紫晶调和", en = "Amethyst Attunement", kind = "list",
          times = { { 30.0, 32.4 }, { 90.6, 93.2 }, { 151.4, 153.9 }, { 212.2, 214.6 }, { 272.9, 275.2 } }, bar = true, text = true, sound = false, sev = 1,
          src = WIN, n = 24,
          act = { ALL = T("准备顺时针移动", "Prepare to move clockwise") } },
        { key = "breaker", spell = 1322304, zh = "水晶破坏者", en = "Crystal Breaker", kind = "list",
          times = { { 39.0, 43.3 }, { 48.8, 53.1 }, { 58.5, 59.8 }, { 100.4, 102.9 }, { 110.0, 112.6 }, { 119.8, 120.5 }, { 161.1, 163.6 }, { 170.8, 174.5 }, { 180.5, 181.1 }, { 221.9, 224.3 }, { 231.6, 234.0 }, { 241.3, 241.8 }, { 282.7, 285.0, true }, { 292.4, 292.5, true } }, bar = true, text = true, sound = true, sev = 2, say = { TANK = "defensive" },      -- 1.6.6: tank only; the third one comes 2 s before Expulsion and took its voice from the healers
          role = { TANK = true, HEALER = true },
          src = WIN, n = 24,
          act = { TANK = T("背靠墙并开减伤", "Stand against a wall and use a defensive"),
                  HEALER = T("套盾，命中后抬血", "Shield the tank and heal after the hit") } },
        { key = "expulsion", spell = 1305127, zh = "紫水晶爆发", en = "Amethyst Expulsion", kind = "list",
          times = { { 60.2, 61.1 }, { 120.9, 121.7 }, { 181.7, 182.4 }, { 242.4, 243.1 }, { 303.3, 303.4, true } }, bar = true, text = true, sound = true, sev = 3, voice = "keepmove",
          src = WIN, n = 24,
          act = { ALL = T("沿房间顺时针移动", "Move clockwise around the room") } },
        { key = "shards", spell = 1306262, zh = "不稳定的紫水晶", en = "Unstable Amethyst", kind = "list",
          times = { { 36.9, 40.0 }, { 67.1, 68.7 }, { 97.5, 100.8 }, { 127.8, 129.3 }, { 158.3, 161.5 }, { 188.6, 190.0 }, { 219.1, 222.2 }, { 249.3, 250.7 }, { 279.8, 282.8 }, { 310.2, 311.0, true } }, bar = true, text = true, sound = true, sev = 2, voice = "watchstep",
          src = WIN, n = 10,
          act = { ALL = T("离开地面的紫水晶", "Move off the amethyst on the ground") } },
    },
})

-- 3486 Elder Tangleclaw. Totemic Resurgence comes at about 30 percent health (92 to 198 s in the records): no bar, a prompt when its totems appear.
ns.Boss({
    id = 3486, map = MAP, zh = "长者纠爪", en = "Elder Tangleclaw",
    recog = {
        quietGuess = true,
        drives = { "chain" },
        chainGap = { 12.0, 16.2 },          -- measured: Chain Lightning start to the next start
        chainDedupe = 4.0,                 -- engineering: a second cast start within this is the same cast
        fireSize = 10,                     -- engineering: the prompts from damage are for the 10 player instance only (size of the encounter)
        fireSchool = 4, fireDedupe = 4.0, firePrompt = 20,             -- Fire Totem: fire damage on members, no second prompt within 20 s
        frostSchool = 16, waterGap = 8, waterPrompt = 20,              -- Water Totem: frost damage on members after this long without any
        windDedupe = 5, windPrompt = 20,   -- Wind Totem: a channel start of a hostile unit that is not boss level
        -- totems: name plates of hostile units out of combat that are not boss level, counted for plateSettle seconds from the first one
        plateWindow = 0.3, plateSettle = 0.4, plateLost = 1.5, totemDedupe = 30,
        resNeed = 3, resSecond = 10.0, resFrom = 60,                   -- Resurgence: this many plates at once, or a second group this soon after a group (the shortest Summon Totem gap is 42.4 s)
        maxWidth = 6.0,
    },
    brief = {
        TANK = {
            T("狂暴突袭让首领每次近战命中叠一层攻击速度，层数高时开减伤。", "Furious Assault adds attack speed on each melee hit. Use a defensive when the stacks are high."),
            T("暴怒奔岩者由大地图腾召唤，坦克负责拉住。", "Raging Rumblers come from the Earth Totem. The tank holds them."),
            T("约 30% 血量时图腾复苏补齐四种图腾，留最大减伤到这一刻。", "Around 30% health Totemic Resurgence restores all four totems. Save your strongest defensive for it."),
        },
        HEALER = {
            T("火图腾每次脉冲叠烈焰层，使烈焰新星更痛，期间把全团抬满。", "Each Fire Totem pulse stacks Kindling Flame and makes Flame Nova hit harder. Keep the raid topped off during that time."),
            T("风之图腾在场时盯住坦克。", "Watch the tank while the Wind Totem is up."),
            T("图腾复苏时留团队冷却；被怒涛碾压困住的治疗，队友先打破水泡。", "Save raid cooldowns for Totemic Resurgence. If a healer is trapped by Crushing Waters, teammates break the bubble first."),
        },
        DAMAGER = {
            T("图腾一出现就转火，图腾只受单体技能伤害。", "Switch to totems as they appear. Totems only take single-target damage."),
            T("击杀顺序：火图腾，风之图腾，水之图腾，大地图腾，最后首领。", "Kill order: Fire Totem, Wind Totem, Water Totem, Earth Totem, then the boss."),
            T("指定一名远程立刻打破怒涛碾压水泡，水泡里是治疗或近战时优先。", "One assigned ranged player breaks Crushing Waters bubbles at once, first when a healer or melee player is inside."),
        },
    },
    mechs = {
        { key = "totem", spell = 1298801, zh = "召唤图腾", en = "Summon Totem", kind = "list",
          times = { { 12.9, 15.3 }, { 55.9, 69.0, true }, { 102.8, 181.5, true }, { 148.3, 223.7, true }, { 225.3, 268.7, true } }, bar = true, text = true, sound = true, sev = 2, voice = "attacktotem",
          role = { DAMAGER = true },
          src = WIN, n = 26,
          act = { DAMAGER = T("图腾即将出现，出现后转火", "Totems are about to appear. Switch to them once they appear") } },
        { key = "chain", spell = 1302131, zh = "闪电链", en = "Chain Lightning", kind = "list",
          times = { { 4.4, 6.9 }, { 17.9, 21.7 }, { 31.2, 37.1 }, { 44.7, 52.1 }, { 58.2, 65.4 }, { 72.6, 80.0 }, { 86.3, 94.4 }, { 99.7, 109.1 }, { 113.0, 123.4 }, { 126.4, 137.9 }, { 139.7, 152.0, true }, { 154.3, 165.5 }, { 168.9, 180.0 }, { 182.6, 193.4 }, { 196.9, 207.9 }, { 210.3, 220.0 }, { 225.4, 234.5 }, { 238.7, 249.2 }, { 253.3, 263.7 }, { 266.6, 276.9 }, { 281.1, 289.3 }, { 295.7, 298.0, true } }, bar = true, text = false, sound = false, sev = 1,
          src = WIN, n = 26,
          act = { ALL = T("互相保持5码以上间距", "Chain Lightning jumps up to 5 times. Stay at least 5 yards apart") } },
        -- never predicted: the large text and the voice come from a recognition, so there is no bar
        { key = "firetotem", spell = 1298794, zh = "召唤火图腾", en = "Summon Fire Totem", kind = "live",
          text = true, sound = true, sev = 2, voice = "attacktotem", role = { DAMAGER = true },
          liveText = T("火图腾在场", "Fire Totem is up") },
        { key = "totemnow", spell = 1298801, ownName = true, zh = "图腾出现", en = "Totems appeared", kind = "live",
          text = true, sound = true, sev = 2, voice = "attacktotem", role = { DAMAGER = true },
          act = { DAMAGER = T("转火图腾，先打火图腾", "Switch to the totems, Fire Totem first") } },
        { key = "resurgence", spell = 1302496, zh = "图腾复苏", en = "Totemic Resurgence", kind = "live",
          text = true, sound = true, sev = 3, say = { TANK = "defensive", HEALER = "aesoon", DAMAGER = "attacktotem" },
          act = { TANK = T("开最大减伤", "Use your strongest defensive"), HEALER = T("开团队冷却", "Use raid cooldowns"), DAMAGER = T("转火图腾，先打火图腾", "Switch to the totems, Fire Totem first") } },
        { key = "watertotem", spell = 1298797, zh = "召唤水之图腾", en = "Summon Water Totem", kind = "live",
          text = true, sound = false, sev = 1, role = { HEALER = true, DAMAGER = true },
          act = { ALL = T("打破困住队友的水泡", "Break the bubble around trapped teammates") } },
        { key = "windtotem", spell = 1298799, zh = "召唤风之图腾", en = "Summon Wind Totem", kind = "live",
          text = true, sound = true, sev = 2, say = { TANK = "defensive" },
          act = { TANK = T("开减伤", "Use a defensive"), HEALER = T("盯住坦克", "Watch the tank"), DAMAGER = T("转火风之图腾", "Switch to the Wind Totem") } },
    },
})

-- 3489 Khalith the Dreadspinner (with Broodweaver Arrax, who casts Pierce and Blight; the client database has no Chinese name for Arrax).
ns.Boss({
    id = 3489, map = MAP, zh = "恐网者卡利斯", en = "Khalith the Dreadspinner",
    recog = {
        quietGuess = true,
        drives = { "pierce", "fixate" },
        pierceDur = { 1.8, 2.3 },          -- measured: Dreadful Pierce cast time (a success inside it rolls the table, advance)
        pierceGap = { 12.1, 18.2 },        -- measured: the start of a cast to the next start
        pierceDedupe = 8.0,                -- engineering: starts less than this apart on two tokens are one cast
        fixateDur = { 0.7, 1.4 },          -- measured 0.94 to 1.03: the cast of Fixate before its channel
        fixateGap = { 20.5, 22.3 }, fixateDedupe = 4.0,                -- measured: start to the next start (209 of 240 gaps; a shorter or longer one follows a Fixate that ended early or a Coiled Gallows)
        gallowsDur = { 3.7, 4.4 }, gallowsDedupe = 6.0,                -- measured 3.99 to 4.02: Coiled Gallows
        minDur = 0.5,
    },
    brief = {
        TANK = {
            T("一名坦克只拉 Broodweaver Arrax，卡利斯追人不用坦。", "One tank holds Broodweaver Arrax only. Khalith chases players and is not tanked."),
            T("恐怖穿刺约每 15 秒一次，每次开减伤或药水。", "Dreadful Pierce comes about every 15 seconds. Use a defensive or potion each time."),
            T("先死的一方会让另一方狂暴，两个首领要同时击杀。", "Whichever boss dies first enrages the other. Kill both at the same time."),
        },
        HEALER = {
            T("恐怖穿刺读条前给坦克套盾，命中后重点治疗。", "Shield the tank before Dreadful Pierce finishes and focus the tank after it lands."),
            T("毁灭凋零全团自然伤害并中毒，占承伤约 60%，留一名治疗专门盯坦克，不要所有人去解毒。", "Ruinous Blight deals raid-wide nature damage and poison, about 60% of damage taken. Keep one healer on the tank and do not send every healer to cleanse."),
            T("解毒职业优先解血量最低的人。", "Cleansers target the lowest players first."),
        },
        DAMAGER = {
            T("被凝视锁定时绕着 Arrax 跑圈，不被追上；近战在凝视结束时离开卡利斯。", "When fixated, run circles around Arrax and do not get caught. Melee players leave Khalith when the fixate ends."),
            T("单体打 Arrax，顺劈带卡利斯，让两者血量同步。", "Single-target Arrax and cleave Khalith to keep their health even."),
            T("队友被盘绕的绞架裹住时立刻打破蛛网，避开地上的网。", "When Coiled Gallows webs a teammate, break the web or cocoon at once. Do not step on webs on the ground."),
        },
    },
    mechs = {
        { key = "blight", spell = 1292328, zh = "毁灭凋零", en = "Ruinous Blight", kind = "list",
          times = { { 20.2, 21.1 }, { 45.8, 47.2 }, { 71.3, 73.4 }, { 96.8, 99.8 }, { 122.3, 126.6 }, { 147.9, 152.2 }, { 173.7, 177.8 }, { 198.9, 204.6 }, { 224.8, 230.2 }, { 251.1, 255.7 }, { 282.4, 282.5, true } }, bar = true, text = true, sound = true, sev = 2, voice = "aesoon",
          role = { HEALER = true },
          src = WIN, n = 24,
          act = { HEALER = T("一人盯坦，能解毒者解毒", "One healer stays on the tank. Those who can cleanse do so") } },
        { key = "pierce", spell = 1292327, zh = "恐怖穿刺", en = "Dreadful Pierce", kind = "list",
          times = { { 10.1, 11.2 }, { 22.7, 29.3 }, { 37.3, 45.1 }, { 50.6, 61.7 }, { 65.4, 76.7 }, { 82.2, 92.0 }, { 95.6, 108.1, true }, { 110.2, 124.3, true }, { 124.1, 142.2, true }, { 138.3, 158.0, true }, { 151.7, 172.6, true }, { 167.9, 189.7, true }, { 181.8, 203.1, true }, { 196.3, 220.1, true }, { 213.4, 237.2, true }, { 226.8, 250.6, true }, { 243.8, 261.1, true }, { 262.0, 265.5, true }, { 280.0, 280.1, true } }, bar = true, text = true, sound = true, sev = 2, voice = "defensive",
          role = { TANK = true, HEALER = true },
          src = WIN, n = 24,
          act = { TANK = T("开减伤或药水", "Use a defensive or a potion"), HEALER = T("读条前给坦克套盾", "Shield the tank before the cast ends") } },
        -- the player who is chased has a voice of his own (AuraList.lua)
        { key = "fixate", spell = 1308207, zh = "凝视", en = "Fixate", kind = "list",
          times = { { 0.0, 0.1 }, { 8.0, 21.6, true }, { 19.8, 42.7, true }, { 41.6, 65.7, true }, { 63.5, 86.7, true }, { 84.5, 107.7, true }, { 98.3, 128.8, true }, { 120.1, 149.8, true }, { 139.5, 170.8, true }, { 145.6, 191.8, true }, { 166.6, 210.8, true }, { 187.6, 232.7, true }, { 202.7, 253.7, true }, { 223.7, 265.8, true }, { 244.7, 286.8, true }, { 265.7, 265.8, true } }, bar = true, text = true, sound = false, sev = 1,
          src = WIN, n = 24,
          act = { ALL = T("卡利斯换目标，近战离开", "Khalith changes target, melee move away") } },
        { key = "gallows", spell = 1308194, zh = "盘绕的绞架", en = "Coiled Gallows", kind = "live",
          text = true, sound = true, sev = 3, say = { DAMAGER = "killmob" }, src = WIN, n = 11,
          act = { TANK = T("留意被裹住的队友", "Watch for a webbed teammate"), HEALER = T("抬住被裹住的队友", "Keep the webbed teammate alive"), DAMAGER = T("立刻打破蛛网", "Break the web at once") } },
    },
})

-- 3491 Chillhowl
ns.Boss({
    id = 3491, map = MAP, zh = "寒嚎", en = "Chillhowl",
    recog = {
        quietGuess = true,
        drives = { "squall", "smash", "snowlder", "rime", "stalagmite" },
        -- a 1.0 s cast of the boss that succeeds is Furious Smash when it starts 6.5 to 11 s after a squall start, otherwise Rime Slam (public
        -- fights: 0.85 to 1.18 s); Rime Slam rolls its table (advance). Rime Slam is never cast from the next squall to noCast seconds after it.
        bands = { cast1 = { 0.8, 1.25 } }, minDur = 0.5, smashAfter = { 6.5, 11.0 }, noCast = 11.0, rimeGap = { 9.0, 13.4 },
        -- a cast of the boss still running this long after its start is Snowlder Toss (1.45 to 1.58 s; every other cast ends by 1.18 s)
        snowAt = 1.25, snowDedupe = 8.0,
        -- the rounds after every squall (cast start of the squall + offset)
        rimeAfter = { { 11.0, 13.5 }, { 20.5, 24.4 }, { 29.7, 34.1 }, { 39.8, 46.3 } },
        stalagmiteAfter = { { 11.8, 13.5 }, { 20.6, 24.4 }, { 29.0, 35.4 }, { 37.6, 46.3 }, { 47.3, 50.0 } },
        squallGap = { 50.0, 51.2 },        -- measured: Frigid Squall start to the next start
        smashOff = { 6.9, 10.1 },       -- measured: Furious Smash cast start after the squall start (two of the fourth round came at 6.9 and 8.2 s)
        snowlderOff = { 18.1, 20.7 }, -- the first of snowlderAfter; kept for tools/recog_fit.py
        snowlderAfter = { { 18.1, 20.7 }, { 38.8, 45.4 } },
        visWindow = 15.0,                  -- engineering: the boss must have been seen casting this recently to trust a first squall start
        dedupe = 20, kMax = 3, slack = 1.0, maxWidth = 6.0,
    },
    brief = {
        TANK = {
            T("白霜猛击每次叠一层刺骨寒意，整场不消失，两名坦克保持层数接近。", "Each Rime Slam adds a Bitter Cold stack that never fades. Keep both tanks' stacks close."),
            T("寒冷风暴引导期间向外跑，结束时离首领 20 码以上。", "Run outward during Frigid Squall and be at least 20 yards from the boss when it ends."),
            T("暴怒打击之后把首领拉到干净地面，沿房间边缘按约定方向移动。", "After Furious Smash, move the boss to clean ground and along the room edge in the agreed direction."),
        },
        HEALER = {
            T("白霜猛击命中后重点治疗当前坦克。", "Focus the current tank after each Rime Slam."),
            T("石笋隆起占承伤约 25%，保持全团高血量。", "Stalagmite Upheaval is about 25% of damage taken. Keep the raid's health high."),
            T("寒冷风暴伴随的暴风雪每 2 秒伤害首领周围约 35 码，占承伤约 32%，准备群疗。", "The Blizzard from Frigid Squall hits everyone within about 35 yards of the boss every 2 seconds, about 32% of damage taken. Prepare group healing."),
        },
        DAMAGER = {
            T("始终与其他人保持 5 码以上间距，远程 8 码。", "Keep at least 5 yards from others, 8 yards for ranged."),
            T("雪球投掷的目标离开原位 5 码以上，其他人离开地上的阴影。", "The Snowlder Toss target moves at least 5 yards away and everyone else leaves the shadow on the ground."),
            T("暴怒打击打 20 码内并留下积雪，所有人在 20 码外，不站在积雪上。", "Furious Smash hits within 20 yards and leaves Snowdrift. Stay outside 20 yards and off Snowdrift."),
        },
    },
    mechs = {
        { key = "rime", spell = 1302623, zh = "白霜猛击", en = "Rime Slam", kind = "list",
          times = { { 8.1, 9.3 }, { 17.8, 20.3 }, { 27.1, 30.0 }, { 36.4, 52.4, true }, { 50.4, 62.1 }, { 60.1, 71.9 }, { 70.4, 82.8, true }, { 80.2, 102.3, true }, { 101.3, 112.9 }, { 111.0, 122.6 }, { 120.6, 134.8, true }, { 131.5, 153.0, true }, { 151.3, 162.8 }, { 160.5, 171.6 }, { 169.7, 179.5 }, { 179.9, 189.1, true }, { 207.2, 207.3, true }, { 216.9, 217.0, true } }, bar = true, text = true, sound = true, sev = 2, voice = "slamincoming",
          role = { TANK = true, HEALER = true },
          src = WIN, n = 24,
          act = { TANK = T("两坦克层数保持接近", "Keep both tanks' Bitter Cold stacks close"), HEALER = T("命中后重点治疗坦克", "Focus the tank after the hit") } },
        { key = "snowlder", spell = 1302770, zh = "雪球投掷", en = "Snowlder Toss", kind = "list",
          times = { { 15.0, 16.6 }, { 36.3, 59.3, true }, { 57.2, 82.4, true }, { 80.3, 110.3, true }, { 108.3, 132.2, true }, { 134.6, 161.4, true }, { 163.5, 180.6, true }, { 184.9, 186.7, true }, { 213.3, 213.4, true } }, bar = true, text = false, sound = false, sev = 1,
          src = WIN, n = 24,
          act = { ALL = T("点名者走开，其余离开阴影", "The targeted player moves away and everyone else leaves the shadow") } },
        -- the name of the target is drawn by the game on the boss cast display ("ability -> target")
        { key = "snownow", spell = 1302770, zh = "雪球投掷", en = "Snowlder Toss", kind = "live",
          text = true, sound = true, sev = 2, voice = "watchstep", src = WIN, n = 24,
          act = { ALL = T("点名者走开，其余离开阴影", "The targeted player moves away and everyone else leaves the shadow") } },
        { key = "stalagmite", spell = 1302987, zh = "石笋隆起", en = "Stalagmite Upheaval", kind = "list",
          times = { { 10.5, 12.6 }, { 19.2, 22.9 }, { 28.8, 43.3, true }, { 37.8, 53.0, true }, { 52.1, 62.7 }, { 60.6, 74.9, true }, { 70.3, 94.3, true }, { 80.0, 103.3, true }, { 94.0, 114.4, true }, { 109.0, 124.2, true }, { 118.7, 133.6, true }, { 128.4, 152.8, true }, { 136.9, 162.1, true }, { 151.4, 171.8, true }, { 161.2, 181.2, true }, { 170.8, 182.9, true }, { 183.0, 190.3, true }, { 208.4, 208.5, true } }, bar = true, text = false, sound = false, sev = 1,
          src = WIN, n = 24,
          act = { ALL = T("保持5码以上间距", "Stay at least 5 yards apart, 8 yards for ranged") } },
        { key = "squall", spell = 1302882, zh = "寒冷风暴", en = "Frigid Squall", kind = "list",
          times = { { 30.4, 45.5, true }, { 82.0, 96.6, true }, { 133.0, 147.7, true }, { 184.1, 195.2 } }, bar = true, text = true, sound = false, sev = 1,
          liveVoice = "runout",      -- played only when the squall is recognised (trial "recast"); sound = false keeps the prediction silent
          src = WIN, n = 24,
          act = { ALL = T("向外跑，离首领20码以上", "Run outward. Be at least 20 yards from the boss when the channel ends") } },
        -- no voice of its own: the squall it ends has just said "run out"
        { key = "smash", spell = 1304936, zh = "暴怒打击", en = "Furious Smash", kind = "list",
          times = { { 41.1, 55.5, true }, { 92.1, 106.6, true }, { 143.0, 157.7, true }, { 191.0, 205.2, true } }, bar = true, text = true, sound = false, sev = 1,
          src = WIN, n = 23,
          act = { ALL = T("站在20码外，避开积雪", "Stay outside 20 yards and off the Snowdrift") } },
    },
})

-- 3485 Torment of the Sayaad (Ravus and Darlissa). Passion Nova and Ravish run on a clock of each boss: slot 1 is the boss that cast it first.
-- Love Crazed and Heartbreak are what a missed Primal Attraction leads to: no alert of their own.
ns.Boss({
    id = 3485, map = MAP, zh = "萨亚德的折磨", en = "Torment of the Sayaad",
    recog = {
        quietGuess = true,
        drives = { "nova", "nova2", "ravish", "ravish2" },
        novaDur = { 1.7, 2.4 }, novaGap = { 17.0, 23.6 }, nova2Gap = { 17.8, 24.4 },        -- measured: cast time 1.94 to 2.18 s; start to the next start of the same boss
        ravishDur = { 0.0, 0.3 }, ravishGap = { 10.5, 18.3 }, ravish2Gap = { 10.5, 18.3 },    -- measured: start and success of Ravish in the same moment (the client may show no event at all: to be checked in the game)
        joinWindow = 0.25,                 -- engineering: a cast on target or focus is the one a name plate reported when it starts within this; two name plates are two casts
        slotMin = { nova = 15.0, ravish = 9.0 },     -- engineering: the same boss does not cast it again sooner
        horizon = 120,                     -- engineering: long tables planned again often: only the rounds of the next two minutes are handed over, the rest follows by itself
    },
    brief = {
        TANK = {
            T("两名首领分开拉，相距 30 码以上，避免队友同时受到两次激情新星。", "Hold the two bosses at least 30 yards apart so that nobody takes two Passion Novas at once."),
            T("每名首领约每 14 秒对当前坦克放一次迷醉，重击，提前开减伤。", "Each boss hits its tank with Ravish about every 14 seconds. Use a defensive before it."),
            T("队友被魅惑走向首领时，带首领远离，碰到首领的队友会被处死。", "Move the boss away from charmed players who walk towards it. A charmed player who reaches the boss is killed."),
        },
        HEALER = {
            T("激情新星打首领 30 码内的人，两名首领各约 20 秒一次，提前抬满。", "Passion Nova hits everyone within 30 yards of its boss, about every 20 seconds for each boss. Top the raid off before it."),
            T("爆炸谢幕每 30 秒点两人，约 6 秒后爆炸，爆炸后先抬点名者附近的人。", "Out With a Bang marks two players every 30 seconds and explodes about 6 seconds later. Heal the players near them first."),
            T("被魅惑的队友会被打，盯住血量，不要让人倒下。", "Charmed teammates are being attacked to free them. Watch their health and keep them alive."),
        },
        DAMAGER = {
            T("爆炸谢幕点到自己时跑到空地，离其他人 15 码以上，爆炸后离开地上的池子。", "When Out With a Bang marks you, run to open ground at least 15 yards from others and leave the pool after it explodes."),
            T("原始吸引每 40 秒魅惑两人走向首领，立刻攻击被魅惑的队友直到解除（按记录推断）。", "Primal Attraction charms two players every 40 seconds. Attack a charmed teammate at once until the charm ends (inferred from the records)."),
            T("远程站在两名首领 30 码外。", "Ranged players stand more than 30 yards from both bosses."),
        },
    },
    mechs = {
        { key = "curtain", spell = 1292397, zh = "爆炸谢幕", en = "Out With a Bang", kind = "list",
          times = { { 15.3, 16.2 }, { 45.5, 46.6 }, { 75.7, 77.3 }, { 106.0, 107.7 }, { 136.2, 138.4 }, { 166.4, 169.3 }, { 196.6, 199.7 }, { 227.7, 230.2 }, { 258.0, 260.6 }, { 288.2, 291.0 }, { 318.5, 321.5 }, { 348.8, 352.2 }, { 379.0, 382.3 }, { 409.3, 412.8 }, { 439.4, 443.2 }, { 471.7, 473.6 }, { 504.0, 504.1, true }, { 534.4, 534.5, true }, { 564.9, 565.0, true }, { 595.3, 595.4, true } }, bar = true, text = true, sound = true, sev = 2, voice = "scattersoon",
          src = WIN, n = 18,
          act = { ALL = T("点名者跑到15码外，其余让开", "Marked players move 15 yards away, others make room"), HEALER = T("爆炸后抬点名者附近的人", "Heal the players near the explosion") } },
        { key = "attraction", spell = 1292375, zh = "原始吸引", en = "Primal Attraction", kind = "list",
          times = { { 25.0, 26.0 }, { 65.3, 67.2 }, { 105.4, 107.9 }, { 145.5, 149.1 }, { 185.7, 190.2 }, { 225.8, 230.2 }, { 265.9, 271.4 }, { 306.1, 312.5 }, { 346.2, 353.7 }, { 386.5, 394.9 }, { 426.8, 435.9 }, { 466.8, 468.8 }, { 508.8, 508.9, true }, { 549.1, 549.2, true }, { 589.2, 589.3, true } }, bar = true, text = true, sound = true, sev = 3, say = { TANK = "findmc", DAMAGER = "findmc" },
          src = WIN, n = 18,
          act = { TANK = T("带首领远离被魅惑的队友", "Move the boss away from charmed teammates"), HEALER = T("盯住被魅惑的队友", "Watch the charmed teammates"),
                  DAMAGER = T("攻击被魅惑的队友直到解除", "Attack charmed teammates until the charm ends") } },
        { key = "nova", spell = 1293180, ownName = true, zh = "激情新星 1", en = "Passion Nova 1", kind = "list",
          times = { { 15.8, 20.3 }, { 35.2, 39.3 }, { 53.4, 60.8 }, { 71.5, 81.7 }, { 89.7, 101.9, true }, { 110.3, 124.3, true }, { 128.4, 145.0, true }, { 146.6, 164.5, true }, { 167.1, 185.1, true }, { 190.1, 205.2, true }, { 212.0, 224.0 }, { 233.7, 244.7 }, { 251.5, 264.2, true }, { 269.8, 286.0, true }, { 288.1, 307.9, true }, { 306.3, 328.5, true }, { 324.6, 346.8, true }, { 344.0, 367.5, true }, { 362.3, 386.9, true }, { 392.7, 407.6, true }, { 411.0, 427.1, true }, { 431.6, 445.6, true }, { 452.2, 466.3, true }, { 471.7, 488.2, true }, { 506.4, 506.5, true }, { 525.9, 526.0, true }, { 547.8, 547.9, true }, { 568.5, 568.6, true }, { 589.4, 589.5, true } }, bar = true, text = false, sound = true, sev = 2, say = { HEALER = "aesoon" },
          src = WIN, n = 18,
          act = { HEALER = T("提前抬满", "Top the raid off"), ALL = T("离首领30码以上", "Stay 30 yards from the boss") } },
        { key = "nova2", spell = 1293180, ownName = true, zh = "激情新星 2", en = "Passion Nova 2", kind = "list",
          times = { { 16.0, 20.8 }, { 36.5, 42.5 }, { 54.7, 63.2 }, { 72.9, 83.8 }, { 94.8, 105.7 }, { 113.2, 127.5, true }, { 132.6, 149.3, true }, { 154.3, 171.2, true }, { 173.9, 191.4, true }, { 193.4, 210.8, true }, { 213.8, 230.2, true }, { 232.3, 250.9, true }, { 251.7, 273.9, true }, { 273.6, 293.2, true }, { 294.2, 312.5, true }, { 312.4, 331.9, true }, { 331.9, 353.7, true }, { 352.5, 371.9, true }, { 373.4, 390.0, true }, { 394.1, 411.8, true }, { 416.0, 433.5, true }, { 435.5, 452.8, true }, { 453.7, 463.9 }, { 475.6, 483.4, true }, { 504.0, 504.1, true }, { 522.3, 522.4, true }, { 543.0, 543.1, true }, { 562.4, 562.5, true }, { 583.1, 583.2, true } }, bar = true, text = false, sound = true, sev = 2, say = { HEALER = "aesoon" },
          src = WIN, n = 18,
          act = { HEALER = T("提前抬满", "Top the raid off"), ALL = T("离首领30码以上", "Stay 30 yards from the boss") } },
        { key = "ravish", spell = 1292465, ownName = true, zh = "迷醉 1", en = "Ravish 1", kind = "list",
          times = { { 10.5, 14.5 }, { 22.7, 26.9 }, { 33.7, 41.3 }, { 47.1, 54.7 }, { 58.4, 69.4 }, { 71.2, 84.1, true }, { 83.6, 97.3, true }, { 97.4, 110.8, true }, { 110.0, 124.3, true }, { 123.4, 138.3, true }, { 138.5, 152.9, true }, { 149.7, 166.3, true }, { 161.9, 179.2, true }, { 176.5, 194.9, true }, { 187.4, 208.2, true }, { 202.0, 218.8, true }, { 214.2, 232.2, true }, { 228.8, 245.5, true }, { 241.0, 261.3, true }, { 254.4, 273.5, true }, { 265.3, 286.9, true }, { 277.5, 301.5, true }, { 290.9, 313.7, true }, { 304.3, 327.2, true }, { 315.3, 341.8, true }, { 328.7, 352.7, true }, { 340.9, 366.2, true }, { 351.8, 380.8, true }, { 366.4, 393.0, true }, { 381.0, 407.6, true }, { 392.0, 423.4, true }, { 405.3, 438.0, true }, { 420.0, 450.2, true }, { 434.6, 462.3, true }, { 449.7, 474.5, true }, { 461.4, 489.0, true }, { 473.5, 473.6, true }, { 486.9, 487.0, true }, { 501.5, 501.6, true }, { 516.2, 516.3, true }, { 528.3, 528.4, true }, { 539.3, 539.4, true }, { 551.5, 551.6, true }, { 562.4, 562.5, true }, { 573.4, 573.5, true }, { 588.0, 588.1, true } }, bar = true, text = false, sound = true, sev = 1, say = { TANK = "slamincoming" }, role = { TANK = true, HEALER = true },
          src = WIN, n = 18,
          act = { TANK = T("开减伤", "Use a defensive"), HEALER = T("抬满坦克", "Top the tanks off") } },
        { key = "ravish2", spell = 1292465, ownName = true, zh = "迷醉 2", en = "Ravish 2", kind = "list",
          times = { { 11.1, 15.7 }, { 23.0, 30.3 }, { 35.2, 43.7 }, { 48.1, 61.0, true }, { 59.0, 75.6, true }, { 71.2, 87.8, true }, { 84.5, 103.6, true }, { 99.1, 119.4, true }, { 111.2, 134.4, true }, { 125.8, 147.4, true }, { 139.8, 162.0, true }, { 152.0, 177.7, true }, { 164.1, 188.7, true }, { 176.2, 202.1, true }, { 189.6, 219.1, true }, { 205.3, 232.5, true }, { 218.6, 247.1, true }, { 232.1, 260.6, true }, { 244.1, 275.6, true }, { 256.2, 287.4, true }, { 270.7, 300.8, true }, { 284.1, 311.7, true }, { 296.2, 323.9, true }, { 312.0, 337.3, true }, { 322.9, 350.0, true }, { 337.4, 363.4, true }, { 350.7, 375.5, true }, { 364.1, 387.2, true }, { 376.1, 401.8, true }, { 394.8, 414.0, true }, { 406.8, 427.4, true }, { 420.1, 439.5, true }, { 435.8, 450.5, true }, { 447.8, 462.7, true }, { 461.6, 474.3, true }, { 478.0, 488.2, true }, { 490.2, 499.2, true }, { 513.7, 513.8, true }, { 527.1, 527.2, true }, { 541.7, 541.8, true }, { 555.1, 555.2, true }, { 569.7, 569.8, true }, { 580.7, 580.8, true }, { 595.3, 595.4, true } }, bar = true, text = false, sound = true, sev = 1, say = { TANK = "slamincoming" }, role = { TANK = true, HEALER = true },
          src = WIN, n = 18,
          act = { TANK = T("开减伤", "Use a defensive"), HEALER = T("抬满坦克", "Top the tanks off") } },
    },
})

-- 3487 Del'lynar Songwood. Arcane Orb (3.5 s) is the only cast the addon can read; it comes in pairs. Which orb of the pair a cast is follows from the gap to
-- the one before (recog.gaps, 方案 1.6.6 section 9 B2). Time Stop and Open Portal belong to the end of the fight: no alert.
ns.Boss({
    id = 3487, map = MAP, zh = "德利纳尔·歌木", en = "Del'lynar Songwood",
    recog = {
        quietGuess = true,
        drives = { "orb", "advance", "tempest", "cascade" },
        orbDur = { 3.2, 3.9 }, orbDedupe = 8.0,          -- measured: cast time 3.48 to 3.52 s
        -- engineering, from the measured gaps: { orb before ("pull": the start of the fight, "x": not known), from, to, this orb }
        gaps = { { "pull", 0, 30, "1" }, { "pull", 38, 45, "2" }, { "1", 19.5, 30, "2" }, { "1", 48, 66, "1" }, { "2", 30, 45, "1" }, { "2", 53.5, 66, "2" }, { "x", 19.5, 30, "2" }, { "x", 30, 45, "1" } },
        after = {          -- measured: the starts after the first and the second orb of a pair
            ["1"] = { orb = { { 20.5, 23.2 }, { 49.8, 64.4, false, 0 }, { 70.5, 74.0, false, 0 } }, advance = { { 21.8, 35.1, false, 0 } },
                      tempest = { { 5.7, 9.8 }, { 27.8, 29.2, false, 0 }, { 57.1, 72.9, false, 0 } }, cascade = { { 6.7, 9.6 }, { 27.7, 30.2 }, { 36.2, 49.6, false, 0 }, { 56.9, 71.4, false, 0 } } },
            ["2"] = { orb = { { 33.8, 41.4 }, { 54.7, 63.3 } }, advance = { { 6.0, 12.2 }, { 58.2, 74.1, false, 0 } },
                      tempest = { { 6.0, 6.2, false, 0 }, { 41.0, 49.8 }, { 64.1, 64.5, false, 0 } }, cascade = { { 7.0, 7.2 }, { 20.0, 26.6 }, { 41.3, 48.5 }, { 62.8, 74.1 } } },
        },
        nextUnknown = { { 20.5, 23.2 }, { 33.8, 41.4 } },      -- the orb that was cast is not known: either of these is next
    },
    brief = {
        TANK = {
            T("奥术宝珠追当前坦克，队友先拦截几层，自己接最后一层；命中后有奥术易伤，另一名坦克立刻嘲讽。", "Arcane Orb flies at the current tank. Teammates absorb charges first and the tank takes the last one. It leaves Arcane Vulnerability, so the other tank taunts at once."),
            T("无情推进时首领和幻像列队冲过场地，提前把首领拉到空地边。", "During Inexorable Advance the boss and its images charge across the room. Bring the boss next to open ground beforehand."),
            T("首领拉离幻像 8 码以上，幻像不受伤害，不用打。", "Keep the boss more than 8 yards from the images. They are immune to damage."),
        },
        HEALER = {
            T("宝珠到达坦克时按剩余层数打全团，落地前抬满。", "When the orb reaches the tank it hits the whole raid for each charge left. Top the raid off before that."),
            T("符文风暴点名者每秒掉血约 12 秒，盯住他们。", "Runic Tempest targets lose health every second for about 12 seconds. Watch them."),
            T("自己有奥术易伤时不要再接宝珠。", "Do not touch another orb while you have Arcane Vulnerability."),
        },
        DAMAGER = {
            T("轮流站到宝珠和坦克之间拦截，每次碰撞减一层；有奥术易伤的人避开（人数安排按技能说明推断）。", "Take turns standing between the orb and the tank. Each hit removes one charge. Players with Arcane Vulnerability stay clear (the rotation is inferred from the spell text)."),
            T("符文风暴点到自己时离其他人 5 码以上。", "When Runic Tempest marks you, stay at least 5 yards from others."),
            T("离幻像 8 码以上；无情推进时让开冲锋路线，离开地上的溢出法力。", "Stay more than 8 yards from the images. Clear the charge lanes during Inexorable Advance and leave Overflowing Mana on the ground."),
        },
    },
    mechs = {
        { key = "orb", spell = 1295752, zh = "奥术宝珠", en = "Arcane Orb", kind = "list",
          times = { { 18.3, 20.7 }, { 39.5, 73.1, true }, { 74.5, 122.9, true }, { 95.2, 144.9, true }, { 129.1, 180.1, true }, { 150.9, 202.1, true }, { 186.6, 238.6, true }, { 207.3, 288.4, true }, { 242.6, 309.1, true }, { 264.3, 344.3, true }, { 302.4, 313.1, true }, { 322.9, 334.3, true } }, bar = true, text = true, sound = true, sev = 3, say = { TANK = "swapsoon", ALL = "watchorb" },
          src = WIN, n = 18,
          act = { TANK = T("接最后一层，准备换坦", "Take the last charge, prepare to swap"), HEALER = T("落地前抬满全团", "Top the raid off before it lands"), DAMAGER = T("轮流拦截，有易伤者避开", "Take turns absorbing it, not with the vulnerability") } },
        { key = "advance", spell = 1296945, zh = "无情推进", en = "Inexorable Advance", kind = "list",
          times = { { 42.6, 54.9, true }, { 94.9, 117.6, true }, { 150.9, 170.1, true }, { 208.1, 232.8, true }, { 260.4, 288.5, true }, { 315.1, 340.4, true } }, bar = true, text = true, sound = true, sev = 3, voice = "chargemove",
          src = WIN, n = 18,
          act = { ALL = T("让开冲锋路线", "Clear the charge lanes") } },
        { key = "tempest", spell = 1296873, zh = "符文风暴", en = "Runic Tempest", kind = "list",
          times = { { 25.1, 28.1 }, { 48.3, 85.0, true }, { 89.6, 143.4, true }, { 111.5, 199.6, true }, { 154.0, 256.4, true }, { 226.7, 311.9, true }, { 269.0, 319.2, true } }, bar = true, text = true, sound = false, sev = 2,
          src = WIN, n = 18,
          act = { ALL = T("点名者离人5码以上", "Marked players stay 5 yards from others"), HEALER = T("盯住点名者", "Watch the marked players") } },
        { key = "cascade", spell = 1295636, zh = "奥术瀑流", en = "Arcane Cascade", kind = "list",
          times = { { 4.0, 5.1 }, { 25.4, 27.8 }, { 47.1, 62.9, true }, { 60.4, 84.9, true }, { 83.1, 119.6, true }, { 104.5, 143.8, true }, { 117.9, 176.4, true }, { 141.0, 198.2, true }, { 171.1, 226.9, true }, { 184.4, 250.1, true }, { 206.3, 282.8, true }, { 228.3, 290.0, true }, { 241.7, 297.2, true }, { 263.6, 320.1, true }, { 285.4, 329.5, true }, { 298.6, 354.8, true } }, bar = true, text = true, sound = true, sev = 1, voice = "watchstep",
          src = WIN, n = 18,
          act = { ALL = T("离幻像8码以上", "Stay 8 yards from the images") } },
    },
})

-- 3488 Umbrinoth, the hidden last boss. 17 public pulls of two guilds, all wipes, all with one tank: windows and advice are estimates.
-- Hellhounds and felguards of the second and third rift were seen in one pull each: no alert of their own. Phase Explosion of the imps starts 34 to 62 s after
-- the rift: it is in the sentence of the imps.
ns.Boss({
    id = 3488, map = MAP, zh = "翁布里诺斯", en = "Umbrinoth",
    recog = {
        quietGuess = true,
        drives = { "slash", "rain", "imps" },
        long = { { key = "riftnow", after = 2.0, dedupe = 20 } },      -- engineering: the two other casts last 0.5 and 1.5 s
        casts = {
            { key = "rain", dur = { 0.4, 0.8 }, gap = { 30.6, 35.3 } },          -- measured: cast time 0.5 s, start to the next start
            { key = "slash", dur = { 1.3, 1.8 }, gap = { 16.8, 34.1 } },        -- measured: 1.5 s
            { key = "rift", dur = { 2.7, 3.4 }, between = { { 60, 180 } },          -- measured: 3.0 s; only the first rift brings imps
              append = { { key = "imps", offs = { { 9.7, 10.2 }, { 14.7, 15.2 } } }, { key = "rift", offs = {}, adopt = true } } },
        },
    },
    brief = {
        TANK = {
            T("狱火挥砍由正面的人分摊，朝向保持固定，让分摊的队友站得进来。", "Infernal Slash is split between the players in front. Keep the boss facing one way so that they can stand in it."),
            T("每次挥砍给中招者叠易伤 20 秒，层数高时开减伤。", "Each slash leaves a 20 second vulnerability that stacks. Use a defensive at high stacks."),
            T("首领拉离地狱火、地面火焰和传送门小怪。", "Keep the boss away from infernals, fire on the ground and the rift adds."),
        },
        HEALER = {
            T("末日印记 10 秒内必须驱散，驱散时会炸到 5 码内的人，等点名者离开人群再驱散。", "Mark of Doom must be dispelled within 10 seconds. The dispel hits everyone within 5 yards, so wait until the player has left the group."),
            T("混乱之雨持续 6 秒，占承伤约一半，提前开团队减伤。", "Rain of Chaos lasts 6 seconds and is about half of the damage taken. Use raid cooldowns before it."),
            T("传送门开启约 10 秒后出现小鬼，注意被追的队友。", "Imps appear about 10 seconds after a rift opens. Watch the players they chase."),
        },
        DAMAGER = {
            T("狱火挥砍前分组站到首领正面分摊，有易伤的人换下（分组方式按技能说明推断）。", "Groups stand in front of the boss to split Infernal Slash. Players with the vulnerability rotate out (the rotation is inferred from the spell text)."),
            T("末日印记和混沌标记点到自己时离开人群；混沌标记会一路留火并召来地狱火，沿边缘走。", "Leave the group when Mark of Doom or Mark of Chaos is on you. Mark of Chaos leaves fire behind and calls an infernal, so walk along the edge."),
            T("约 90 到 130 秒出现传送门，转火传送门和小鬼，打断小鬼的相位爆炸。", "A rift opens at about 90 to 130 seconds. Switch to the rift and the imps and interrupt their Phase Explosion."),
        },
    },
    mechs = {
        { key = "slash", spell = 1295903, zh = "狱火挥砍", en = "Infernal Slash", kind = "list", guess = true,
          times = { { 10.0, 11.3 }, { 27.8, 38.5 }, { 44.8, 59.9, true }, { 68.9, 79.1 }, { 87.2, 105.8, true }, { 105.4, 132.5, true }, { 127.5, 151.8, true }, { 148.1, 171.3, true }, { 168.7, 195.6, true }, { 187.0, 213.7, true }, { 206.4, 230.6, true }, { 232.8, 232.9, true }, { 253.4, 253.5, true }, { 272.8, 272.9, true }, { 294.8, 294.9, true }, { 316.6, 316.7, true }, { 333.6, 333.7, true }, { 359.1, 359.2, true }, { 378.5, 378.6, true }, { 400.3, 400.4, true }, { 423.3, 423.4, true }, { 441.5, 441.6, true } }, bar = true, text = true, sound = true, sev = 2, voice = "gathershare",
          src = WIN, n = 17,
          act = { ALL = T("到首领正面分摊，有易伤者换下", "Split it in front of the boss, rotate out with the vulnerability"), TANK = T("固定朝向，开减伤", "Keep the boss facing one way, use a defensive") } },
        { key = "marks", spell = 1296016, zh = "军团印记", en = "Marks of the Legion", kind = "list", guess = true,
          times = { { 15.4, 16.2 }, { 55.5, 58.3 }, { 100.2, 105.9 }, { 141.8, 146.0 }, { 183.2, 186.0 }, { 226.8, 231.6 }, { 271.6, 271.7, true }, { 311.7, 311.8, true }, { 357.8, 357.9, true }, { 399.0, 399.1, true }, { 439.1, 439.2, true } }, bar = true, text = true, sound = true, sev = 2, voice = "scattersoon",
          src = WIN, n = 17,
          act = { ALL = T("点名者离开人群", "Marked players leave the group"), HEALER = T("离群后再驱散，10秒内完成", "Dispel after they leave the group, within 10 seconds") },
          follow = {
              { key = "infernal", spell = 1295816, zh = "地狱火呼唤", en = "Infernal Call", off = { 2.2, 12.9 }, guess = true,
                bar = false, text = true, sound = false, sev = 1, src = WIN, n = 17,
                act = { ALL = T("离开地狱火10码", "Stay 10 yards from the infernal") } },
          } },
        { key = "rain", spell = 1295719, zh = "混乱之雨", en = "Rain of Chaos", kind = "list", guess = true,
          times = { { 30.1, 31.5 }, { 60.9, 63.1 }, { 93.0, 97.2 }, { 124.4, 130.0 }, { 155.9, 161.6 }, { 188.0, 193.2 }, { 219.5, 224.3 }, { 255.8, 255.9, true }, { 287.4, 287.5, true }, { 319.0, 319.1, true }, { 350.6, 350.7, true }, { 384.5, 384.6, true }, { 416.0, 416.1, true }, { 447.6, 447.7, true } }, bar = true, text = true, sound = true, sev = 3, say = { HEALER = "aesoon", ALL = "watchstep" },
          src = WIN, n = 17,
          act = { ALL = T("离开火雨，开个人减伤", "Leave the fire, use a personal defensive"), HEALER = T("开团队减伤，连续群疗6秒", "Raid cooldowns, heal the group for 6 seconds") } },
        { key = "rift", spell = 1295984, zh = "虚空撕裂", en = "Nether Tear", kind = "list", guess = true,
          times = { { 90.8, 132.9, true }, { 220.6, 220.7, true }, { 380.9, 381.0, true } }, bar = true, text = true, sound = false, sev = 1,
          src = WIN, n = 12,
          act = { ALL = T("传送门即将开启", "A rift is about to open") } },
        { key = "riftnow", spell = 1295984, zh = "虚空撕裂", en = "Nether Tear", kind = "live", guess = true,
          text = true, sound = true, sev = 3, voice = "newportal", src = WIN, n = 12,
          act = { TANK = T("准备接小怪", "Get ready for the adds"), HEALER = T("留意小怪仇恨", "Watch who the adds attack"), DAMAGER = T("转火传送门", "Switch to the rift") } },
        { key = "imps", spell = 1296562, zh = "召唤小鬼", en = "Imp Summon", kind = "list", times = {}, guess = true,
          bar = true, text = true, sound = true, sev = 2, say = { TANK = "killmob", DAMAGER = "killmob" }, src = WIN, n = 12,
          act = { TANK = T("收拢小鬼", "Gather the imps"), HEALER = T("照看被追的队友", "Look after the players they chase"), DAMAGER = T("击杀小鬼，打断相位爆炸", "Kill the imps, interrupt Phase Explosion") } },
    },
})

-- 3490 Sonya Darkhallow. Enveloping Shadows (3.0 s, at about 75, 50 and 25 percent health) starts every clock again. Shadow Barrage has the same cast time: the
-- module of Recog.lua tells them apart (方案 1.6.6 sections 9 to 13). Forceful Kick is always followed by Shadow Strike 1.2 s later, Blink by Fan of Knives 0.5 s
-- later: one alert for each pair.
ns.Boss({
    id = 3490, map = MAP, zh = "索尼娅·暗影之谷", en = "Sonya Darkhallow",
    recog = {
        quietGuess = true,
        drives = { "shroud", "barrage", "kick", "knives", "raven", "avatar" },
        longAfter = 1.0,                   -- engineering: a cast still running after this is a 3.0 s cast (the others last 0.5 s)
        halfDur = { 0.35, 0.85 },          -- measured: 0.5 s (Kick, Strike, Fan of Knives)
        pair = { 0.6, 1.7 },               -- Kick to Strike: 0.8 to 1.6 s
        first = 35.0,                      -- engineering: no Enveloping Shadows before this (earliest 40.9)
        tentative = 25.0, sure = 58.0,     -- engineering: a new one this long after an unconfirmed / a confirmed one (shortest real gap 61.6)
        seq = { { 6.0, 8.0 }, { 12.6, 15.3 }, { 18.7, 21.3 } },        -- the three Barrages after it (measured 6.3 to 7.7, 12.9 to 15.0, 19.0 to 21.0)
        raven1 = { 35.5, 38.8 },           -- the first Mark of the Raven after it (measured 36.5 to 37.8): the caster is an effigy
        kickOk = { 39.5, 42.5 }, kickShift = { 31.5, 35.5 }, kickMid = 40.7, shiftPad = 0.7,       -- the first Kick after it (measured 40.0 to 41.4); in the second range the first Barrage was taken for it
        after = {          -- measured: starts after the start of Enveloping Shadows
            barrage = { { 6.3, 7.7 }, { 12.9, 15.0 }, { 19.0, 21.0 } },
            kick = { { 40.0, 41.4 }, { 60.6, 62.9 }, { 81.3, 83.8 }, { 102.0, 104.8 }, { 122.7, 123.8 }, { 143.8, 143.9, true, 0 } },
            knives = { { 45.5, 46.8 }, { 75.7, 77.8 }, { 106.3, 108.2 }, { 137.0, 137.2, true, 0 } },
            raven = { { 36.5, 37.8 }, { 61.8, 65.9 }, { 87.2, 91.1 }, { 112.6, 116.2 }, { 139.2, 141.8, true, 0 } },
        },
        shroudNext = { 61.6, 127.6 }, phases = 3,
        kickGap0 = { 15.6, 16.7 }, kickGap = { 20.4, 22.7 },      -- measured: Kick to the next Kick before the first and after any Enveloping Shadows
        avatarAfter = { 30.1, 31.3 }, avatarEarly = { 22.4, 31.3 }, avatarCheck = 22.2,        -- measured after the third one; the early window holds while the anchor is not confirmed
    },
    brief = {
        TANK = {
            T("强力踢击会击退，背靠墙站；紧接着暗影打击破甲 95%，另一名坦克立刻嘲讽。", "Forceful Kick knocks back, so stand against a wall. Shadow Strike follows at once and removes 95% of armour, so the other tank taunts immediately."),
            T("笼罩之影期间首领隐身约 22 秒，结束后重新接住。", "During Enveloping Shadows the boss is hidden for about 22 seconds. Pick it up again afterwards."),
            T("约 25% 血量后出现复仇化身，一名坦克接化身，贴近它承接暗影法球。", "After about 25% health the Avatar of Vengeance appears. One tank takes it and stays close to take the Shadow Spheres."),
        },
        HEALER = {
            T("笼罩之影期间全团每秒受伤约 22 秒，占承伤约三分之一，留团队冷却。", "Enveloping Shadows hurts the whole raid every second for about 22 seconds, about a third of all damage taken. Save raid cooldowns for it."),
            T("刀扇会留 15 秒流血，盯住首领闪现位置附近的人。", "Fan of Knives leaves a 15 second bleed. Watch the players near the spot the boss blinks to."),
            T("化身阶段暗影法球打最近的人，是样本里最多的死因，重点抬承接的坦克。", "During the Avatar, Shadow Spheres hit the closest player. They are the most common cause of death in the records. Focus the tank who takes them."),
        },
        DAMAGER = {
            T("笼罩之影期间躲开三次暗影弹幕和地上的暗影之池，避开会定身的黑夜陷阱。", "During Enveloping Shadows avoid the three Shadow Barrages, the pools they leave and the traps that root you."),
            T("首领闪现后马上离开它的落点，随后是刀扇。", "Move away from the spot the boss blinks to. Fan of Knives follows."),
            T("守卫雕像盯住你时躲到它看不见的地方；化身在场时首领减伤 99%，只打化身。", "When a Guardian Effigy watches you, break its line of sight. While the Avatar is up the boss takes 99% less damage, so attack only the Avatar."),
        },
    },
    mechs = {
        { key = "shroud", spell = 1292989, zh = "笼罩之影", en = "Enveloping Shadows", kind = "list",
          times = { { 40.9, 76.3, true }, { 105.1, 165.6, true }, { 170.4, 286.5, true } }, bar = true, text = true, sound = true, sev = 3, say = { HEALER = "aesoon", ALL = "phasechange" },
          src = WIN, n = 22,
          act = { TANK = T("首领隐身，准备重新接住", "The boss hides, get ready to pick it up again"), HEALER = T("开团队冷却", "Use raid cooldowns"), DAMAGER = T("分散，躲三次弹幕", "Spread out, avoid three Barrages") } },
        { key = "barrage", spell = 1305053, zh = "暗影弹幕", en = "Shadow Barrage", kind = "list", times = {},
          bar = true, text = true, sound = true, sev = 2, voice = "watchstep", src = WIN, n = 22,
          act = { ALL = T("离开落点和暗影之池", "Leave the impact and the pool") } },
        { key = "kick", spell = 1292753, zh = "强力踢击", en = "Forceful Kick", kind = "list",
          times = { { 15.3, 16.1 }, { 31.1, 32.5 }, { 46.8, 47.6 }, { 62.8, 63.0, true }, { 81.1, 81.2, true }, { 84.6, 86.2 }, { 89.8, 146.3, true }, { 111.0, 166.9, true }, { 136.0, 211.5, true }, { 161.1, 232.1, true }, { 182.0, 252.7, true }, { 221.1, 273.3, true }, { 247.3, 299.8, true }, { 268.2, 320.4, true }, { 290.9, 327.6, true } }, bar = true, text = true, sound = true, sev = 2, say = { TANK = "slamincoming" }, role = { TANK = true, HEALER = true },
          src = WIN, n = 22,
          act = { TANK = T("背靠墙，暗影打击后换坦", "Back to a wall, swap after Shadow Strike"), HEALER = T("盯住坦克，暗影打击破甲", "Watch the tank, Shadow Strike removes armour") } },
        { key = "knives", spell = 1292396, zh = "刀扇", en = "Fan of Knives", kind = "list",
          times = { { 20.7, 21.4 }, { 41.3, 42.0 }, { 62.1, 62.2, true }, { 87.6, 122.7, true }, { 121.8, 175.4, true }, { 165.2, 218.1, true }, { 202.0, 251.2, true }, { 232.4, 314.8, true }, { 282.7, 321.9, true }, { 313.1, 329.7, true } }, bar = true, text = true, sound = true, sev = 2, say = { HEALER = "aesoon" },
          src = WIN, n = 22,
          act = { ALL = T("首领闪现后离开落点", "Leave the spot the boss blinks to"), HEALER = T("抬住流血的人", "Heal the bleeding players") } },
        { key = "raven", spell = 1308915, zh = "渡鸦印记", en = "Mark of the Raven", kind = "list", times = {},
          bar = true, text = true, sound = true, sev = 2, voice = "breaklos", src = WIN, n = 22,
          act = { ALL = T("躲到雕像看不见的地方", "Break line of sight to the effigy") } },
        { key = "avatar", spell = 1292836, zh = "复仇化身", en = "Avatar of Vengeance", kind = "list", times = {},
          bar = true, text = true, sound = true, sev = 3, say = { TANK = "killmob", HEALER = "aesoon", DAMAGER = "killmob" }, src = WIN, n = 17,
          act = { TANK = T("接住化身，贴近承接法球", "Take the Avatar and stay close to take the spheres"), HEALER = T("重点抬化身坦克", "Focus the tank on the Avatar"), DAMAGER = T("停手首领，只打化身", "Stop on the boss, attack only the Avatar") } },
    },
})

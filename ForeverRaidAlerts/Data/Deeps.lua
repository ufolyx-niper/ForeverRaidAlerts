local _, ns = ...
-- Barrow Deeps (map 3052), five encounters with data: 3483, 3484, 3486, 3489, 3491. 3485, 3487 and 3490 have no data and no
-- script; only the recorder, the sounds for debuffs on you, the raid cast display and the debuff icon bars run there.
-- brief: briefing card, three lines per role, from 证据/机制表/<id>.md section 2 (根据 证据/调查/首领技能应对.md).
-- mechs: the windows come from tools/fit_cycles.py (证据/调查/时间表-深穴-1.3.5.md) under the same rules as Hyjal.lua: a cycle
-- needs at least 8 fights, 95 percent of the casts inside the windows and a narrow window at round 6; otherwise a list of
-- fixed opening moments (each seen in at least 90 percent of the fights that reached it, at most 12 s wide); otherwise no
-- bar. Windows are rounded outward to 0.1 s. Plan 1.3.5 section 2: Hydraulic Press, Chain Lightning and Dreadful Pierce keep
-- only the leading items that are at most 6.0 s wide (the later ones are routine casts with windows of 7 to 11 s).
-- No bar: 3483 Violent Swell (driven by deaths), 3486 Totemic Resurgence and the two totem abilities, 3489 Coiled Gallows and
-- Fixate (first cast on the pull, the debuff on the player already has fixateyou), 3491 Snowdrift.
-- src names the evidence file; n is the number of fights in the fit (public kills plus local pulls).
-- sev is 2 for every voiced mechanism: two voice requests less than 2.0 s apart with the same severity play only the first.
-- Names: Chinese names come from the local combat log of 2026-12-10 only. 3489 and 3491 have none, so zh is the English name.
-- recog (1.6.0, read by Recog.lua): every number of the in-fight recognition of an encounter. "Measured" values are ranges of the
-- evidence (tools/recog_fit.py computes them, --check compares them with this file); "engineering" values are thresholds chosen
-- with a margin to the measured ranges (证据/调查/识别数值-1.6.0.md).
local function T(zh, en) return { zh = zh, en = en } end
local FIT = "时间表-深穴-1.3.5.md"
local TAIL = "尾项窗口-1.6.5.json"
local MAP = 3052

-- 3483 Well of Sorrow. Power Overwhelming and Summon Tears run on cycles, Merciless Flood on three opening moments.
ns.Boss({
    id = 3483, map = MAP, zh = "悲伤之井", en = "Well of Sorrow",
    recog = {
        drives = { "flood" },              -- keys of the mechanisms this recognition re-plans (the settings window says so on their rows)
        floodNext = { 23.0, 34.0 },        -- measured (tools/tail_windows.py): the next Merciless Flood cast start after a hit (1.6.5: all intervals up to 60 s, 63 samples)
        floodCast = 2.0,                   -- measured: the frost damage comes at the success of the 2.0 s cast, the gap of floodNext counts from the cast start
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
        { key = "power", spell = 1311134, zh = "势不可挡", en = "Power Overwhelming", kind = "cycle",
          first = { 10.5, 11.8 }, gap = { 30.3, 30.5 }, bar = true, text = true, sound = true, sev = 2, voice = "scatter",
          src = FIT, n = 17,
          act = { ALL = T("全团分散，离人8码以上", "Spread out and stay 8 yards from others"),
                  TANK = T("留在首领近战范围", "Stay in the boss's melee range") } },
        { key = "tears", spell = 1293400, zh = "召唤眼泪", en = "Summon Tears", kind = "cycle",
          first = { 30.0, 31.5 }, gap = { 40.0, 40.1 }, bar = true, text = true, sound = true, sev = 2, voice = "mobsoon",
          role = { TANK = true, DAMAGER = true },
          src = FIT, n = 17,
          act = { TANK = T("拉住腐化之泪", "Pick up the Corrupted Tears"), DAMAGER = T("顺劈击杀腐化之泪", "Cleave the Corrupted Tears down") } },
        { key = "flood", spell = 1293569, zh = "无情洪水", en = "Merciless Flood", kind = "list",
          times = { { 20.4, 25.6 }, { 47.1, 53.0 }, { 74.7, 85.8 }, { 99.5, 113.7 }, { 128.7, 141.6 }, { 151.8, 173.1 }, { 177.3, 182.3 } }, bar = true, text = true, sound = true, sev = 2, voice = "aesoon",
          src = TAIL, n = 14,
          act = { ALL = T("团队伤害，残血开减伤", "Unavoidable raid damage. Low players use a defensive"),
                  HEALER = T("读条前抬满全团", "Top the raid off before the cast ends") } },
        { key = "press", spell = 1293599, zh = "水流重压", en = "Hydraulic Press", kind = "list",
          times = { { 15.5, 20.4 }, { 32.3, 38.9 }, { 51.8, 57.2 }, { 69.0, 79.1 }, { 87.2, 98.5 }, { 106.4, 119.2 }, { 124.5, 139.8 }, { 140.3, 152.6 }, { 157.2, 169.6 }, { 177.3, 186.6 } }, bar = true, text = false, sound = false, sev = 1,
          role = { TANK = true, HEALER = true },
          src = TAIL, n = 14,
          act = { HEALER = T("保持坦克血量", "Keep the tank's health high") } },
    },
})

-- 3484 Amethrax. The values include the local wipe of 2026-12-10 22:44, which casts Attunement and the first Crystal Breaker
-- later than the other fights (first of Attunement up to 32.4, Breaker up to 43.3) and gives Geode Pulse a third cast in round 1,
-- so Geode Pulse keeps two list items. Jagged Wounds (1303673) has a tank swap sound in AuraList.lua.
ns.Boss({
    id = 3484, map = MAP, zh = "阿梅斯拉克斯", en = "Amethrax",
    recog = {
        drives = { "attune", "expulsion", "breaker", "geode" },
        -- measured (tools/recog_fit.py)
        attuneGap = { 60.2, 61.2 }, expulsionGap = { 60.3, 60.9 },     -- start to start of the same long cast
        breakerFirst = { 5.8, 8.0 },       -- end of Attunement to the first Crystal Breaker start
        geodeFirst = { 5.9, 6.8 },         -- end of Expulsion to the first Geode Pulse start
        breakerGap = { 9.5, 9.9 }, geodeGap = { 12.1, 12.9 },          -- start to start
        bands = { breaker = { 0.7, 1.45 }, geode = { 1.45, 2.5 }, long = { 2.5, 3.5 } },     -- cast duration classes, seconds [lo, hi)
        -- engineering
        slack = 1.0, minDur = 0.5, maxWidth = 6.0, chainRounds = 5,
        breakerPad = 1.1, geodePad = 2.0,  -- a planned Breaker (Geode) whose upper edge plus this reaches the next Expulsion (Attunement) is dropped
    },
    brief = {
        TANK = {
            T("水晶破坏者连续三次，每次命中后另一名坦克立刻嘲讽。", "Crystal Breaker comes three times in a row. The other tank taunts right after each hit."),
            T("背靠墙站，水晶破坏者会强力击退，第三次开减伤。", "Stand against a wall because Crystal Breaker knocks back hard, and use a defensive for the third hit."),
            T("锯齿创伤每层使水晶破坏者伤害增加 50%，靠换坦避免叠层。", "Each Jagged Wounds stack adds 50% to Crystal Breaker damage. Swap tanks to avoid stacking."),
        },
        HEALER = {
            T("晶簇脉冲连续两次，两次之间把全团抬满。", "Geode Pulse comes twice in a row. Top the raid off between the two."),
            T("水晶破坏者每次之前给坦克套盾，命中后抬血。", "Shield the tank before every Crystal Breaker and heal after it lands."),
            T("紫水晶爆发后全团顺时针移动，移动期间保持治疗。", "After Amethyst Expulsion the raid moves clockwise. Keep healing while moving."),
        },
        DAMAGER = {
            T("始终站在首领背后或侧面，水晶破坏者是前方锥形。", "Stay behind or beside the boss because Crystal Breaker hits a frontal cone."),
            T("紫晶调和之后准备顺时针移动。", "After Amethyst Attunement, get ready to move clockwise."),
            T("紫水晶爆发形成水晶后立刻离开，沿房间顺时针移动，之后再回来输出。", "When Amethyst Expulsion forms crystals, leave at once and move clockwise around the room, then return to deal damage."),
        },
    },
    mechs = {
        { key = "geode", spell = 1305867, zh = "晶簇脉冲", en = "Geode Pulse", kind = "list",
          times = { { 5.6, 6.1 }, { 17.7, 18.2 } }, bar = true, text = true, sound = true, sev = 2, voice = "aesoon",
          role = { HEALER = true },
          src = FIT, n = 16,
          act = { HEALER = T("两次之间抬满全团", "Top the raid off between the two hits") } },
        { key = "attune", spell = 1304518, zh = "紫晶调和", en = "Amethyst Attunement", kind = "cycle",
          first = { 29.9, 32.4 }, gap = { 60.7, 60.8 }, bar = true, text = true, sound = false, sev = 1,
          src = FIT, n = 16,
          act = { ALL = T("准备顺时针移动", "Prepare to move clockwise") } },
        { key = "breaker", spell = 1322304, zh = "水晶破坏者", en = "Crystal Breaker", kind = "list",
          times = { { 39.0, 43.3 }, { 48.8, 53.1 } }, bar = true, text = true, sound = true, sev = 2, voice = "defensive",
          role = { TANK = true, HEALER = true },
          src = FIT, n = 16,
          act = { TANK = T("背靠墙并开减伤", "Stand against a wall and use a defensive"),
                  HEALER = T("套盾，命中后抬血", "Shield the tank and heal after the hit") } },
        { key = "expulsion", spell = 1305127, zh = "紫水晶爆发", en = "Amethyst Expulsion", kind = "cycle",
          first = { 60.2, 61.1 }, gap = { 60.6, 60.7 }, bar = true, text = true, sound = true, sev = 2, voice = "keepmove",
          src = FIT, n = 16,
          act = { ALL = T("沿房间顺时针移动", "Move clockwise around the room") } },
    },
})

-- 3486 Elder Tangleclaw. The second Summon Totem window is 10.9 s wide: the clip plays at its start as an early notice.
ns.Boss({
    id = 3486, map = MAP, zh = "长者纠爪", en = "Elder Tangleclaw",
    recog = {
        drives = { "chain" },
        chainGap = { 12.1, 15.9 },         -- measured: Chain Lightning start to the next start
        chainDedupe = 4.0,                 -- engineering: a second cast start within this is the same cast
        fireSize = 10,                     -- engineering: the Fire Totem prompt is for the 10 player instance only (size of the encounter)
        fireSchool = 4, fireDedupe = 4.0, firePrompt = 20,             -- Fire Totem: fire damage on members, no second prompt within 20 s
        -- recorded only (no prompt, no re-plan)
        frostSchool = 16, waterGap = 8,    -- Water Totem: frost damage on members after this long without any
        summonWindow = 0.3,                -- Summon Totem: the second matching nameplate within this
        windDedupe = 5,                    -- Wind Totem: a channel start of a hostile unit that is not boss level
        maxWidth = 6.0,
        -- 1.6.5: Summon Totem casts come 43 to 115 s apart: the four rounds of the fixed table are all there is (the last two are wide, an exception)
    },
    brief = {
        TANK = {
            T("狂暴突袭让首领每次近战命中叠一层攻击速度，层数高时开减伤。", "Furious Assault adds attack speed on each melee hit. Use a defensive when the stacks are high."),
            T("暴怒奔岩者由大地图腾召唤，坦克负责拉住。", "Raging Rumblers come from the Earth Totem. The tank holds them."),
            T("约 30% 血量时图腾复苏补齐四种图腾，留最大减伤到这一刻。", "Around 30% health Totemic Resurgence restores all four totems. Save your strongest defensive for it."),
        },
        HEALER = {
            T("火焰图腾每次脉冲叠烈焰层，使烈焰新星更痛，期间把全团抬满。", "Each Fire Totem pulse stacks Kindling Flame and makes Flame Nova hit harder. Keep the raid topped off during that time."),
            T("轻风图腾在场时盯住坦克。", "Watch the tank while the Wind Totem is up."),
            T("图腾复苏时留团队冷却；被怒涛碾压困住的治疗，队友先打破水泡。", "Save raid cooldowns for Totemic Resurgence. If a healer is trapped by Crushing Waters, teammates break the bubble first."),
        },
        DAMAGER = {
            T("图腾一出现就转火，图腾只受单体技能伤害。", "Switch to totems as they appear. Totems only take single-target damage."),
            T("击杀顺序：火焰图腾，轻风图腾，水之图腾，大地图腾，最后首领。", "Kill order: Fire Totem, Wind Totem, Water Totem, Earth Totem, then the boss."),
            T("指定一名远程立刻打破怒涛碾压水泡，水泡里是治疗或近战时优先。", "One assigned ranged player breaks Crushing Waters bubbles at once, first when a healer or melee player is inside."),
        },
    },
    mechs = {
        { key = "totem", spell = 1298801, zh = "召唤图腾", en = "Summon Totem", kind = "list",
          times = { { 13.0, 14.7 }, { 55.9, 68.2 }, { 103.3, 181.5 }, { 201.8, 212.2 } }, bar = true, text = true, sound = true, sev = 2, voice = "attacktotem",
          role = { DAMAGER = true },
          src = TAIL, n = 14,
          act = { DAMAGER = T("图腾即将出现，出现后转火", "Totems are about to appear. Switch to them once they appear") } },
        { key = "chain", spell = 1302131, zh = "闪电链", en = "Chain Lightning", kind = "list",
          times = { { 4.5, 6.1 }, { 17.9, 20.9 }, { 31.6, 36.3 } }, bar = true, text = false, sound = false, sev = 1,
          src = FIT, n = 16,
          act = { ALL = T("互相保持5码以上间距", "Chain Lightning jumps up to 5 times. Stay at least 5 yards apart") } },
        -- 1.6.0: never predicted. Shown when group members take fire damage (trial "reraid"); the large text and the voice come from the
        -- recognition, so there is no bar. The Chinese text is a placeholder until the wording is final.
        { key = "firetotem", spell = 1298794, zh = "火焰图腾", en = "Fire Totem", kind = "live",
          text = true, sound = true, sev = 2, voice = "attacktotem", role = { DAMAGER = true },
          liveText = T("火焰图腾在场", "Fire Totem is up") },
    },
})

-- 3489 Khalith the Dreadspinner (with Broodweaver Arrax, who casts both mechanisms). No Chinese names are documented.
ns.Boss({
    id = 3489, map = MAP, zh = "Khalith the Dreadspinner", en = "Khalith the Dreadspinner",
    recog = {
        drives = { "pierce" },
        pierceDur = { 1.8, 2.3 },          -- measured: Dreadful Pierce cast time (1.6.5: a success inside it rolls the table, advance)
        pierceGap = { 12.1, 17.2 },            -- measured (tools/tail_windows.py): the start of a cast to the next start, 151 samples
        pierceDedupe = 8.0,                -- engineering: starts less than this apart on two tokens are one cast
        minDur = 0.5,
    },
    brief = {
        TANK = {
            T("一名坦克只拉 Broodweaver Arrax，Khalith 追人不用坦。", "One tank holds Broodweaver Arrax only. Khalith chases players and is not tanked."),
            T("Dreadful Pierce 约每 15 秒一次，每次开减伤或药水。", "Dreadful Pierce comes about every 15 seconds. Use a defensive or potion each time."),
            T("先死的一方会让另一方狂暴，两个首领要同时击杀。", "Whichever boss dies first enrages the other. Kill both at the same time."),
        },
        HEALER = {
            T("Dreadful Pierce 读条前给坦克套盾，命中后重点治疗。", "Shield the tank before Dreadful Pierce finishes and focus the tank after it lands."),
            T("Ruinous Blight 全团自然伤害并中毒，占承伤约 60%，留一名治疗专门盯坦克，不要所有人去解毒。", "Ruinous Blight deals raid-wide nature damage and poison, about 60% of damage taken. Keep one healer on the tank and do not send every healer to cleanse."),
            T("解毒职业优先解血量最低的人。", "Cleansers target the lowest players first."),
        },
        DAMAGER = {
            T("被 Fixate 锁定时绕着 Arrax 跑圈，不被追上；近战在 Fixate 结束时离开 Khalith。", "When fixated, run circles around Arrax and do not get caught. Melee players leave Khalith when the fixate ends."),
            T("单体打 Arrax，顺劈带 Khalith，让两者血量同步。", "Single-target Arrax and cleave Khalith to keep their health even."),
            T("队友被网裹住时立刻打破网或茧，避开地上的网。", "When a teammate is webbed, break the web or cocoon at once. Do not step on webs on the ground."),
        },
    },
    mechs = {
        { key = "blight", spell = 1292328, zh = "Ruinous Blight", en = "Ruinous Blight", kind = "cycle",
          first = { 20.3, 22.2 }, gap = { 25.5, 25.6 }, bar = true, text = true, sound = true, sev = 2, voice = "aesoon",
          role = { HEALER = true },
          src = FIT, n = 14,
          act = { HEALER = T("一人盯坦，能解毒者解毒", "One healer stays on the tank. Those who can cleanse do so") } },
        { key = "pierce", spell = 1292327, zh = "Dreadful Pierce", en = "Dreadful Pierce", kind = "list",
          times = { { 10.1, 11.2 }, { 24.1, 28.1 }, { 38.0, 44.8 }, { 52.1, 60.6 }, { 65.4, 74.5 }, { 82.2, 91.5 }, { 95.8, 104.9 }, { 110.4, 120.7 }, { 125.0, 136.1 }, { 138.3, 149.9 }, { 151.7, 166.2 }, { 167.9, 183.2 }, { 182.9, 200.2 }, { 198.7, 205.0 } }, bar = true, text = true, sound = true, sev = 2, voice = "defensive",
          role = { TANK = true, HEALER = true },
          src = TAIL, n = 14,
          act = { TANK = T("开减伤或药水", "Use a defensive or a potion"), HEALER = T("读条前给坦克套盾", "Shield the tank before the cast ends") } },
    },
})

-- 3491 Chillhowl. Every cycle fails the round 6 width rule (the first Frigid Squall floats between 31 and 45 s), so only the
-- opening moments get bars. Frigid Squall and Furious Smash windows are 11.5 s wide: text only, no sound.
ns.Boss({
    id = 3491, map = MAP, zh = "Chillhowl", en = "Chillhowl",
    recog = {
        drives = { "squall", "smash", "snowlder", "rime", "stalagmite" },
        -- 1.6.5: a 1.0 s cast of the boss that succeeds is Furious Smash when it starts 9 to 11 s after a squall start, otherwise Rime Slam (public
        -- fights: 0.85 to 1.18 s); Rime Slam rolls its table (advance). Rime Slam is never cast from the next squall to noCast seconds after it.
        bands = { cast1 = { 0.8, 1.25 } }, minDur = 0.5, smashAfter = { 9.0, 11.0 }, noCast = 11.0, rimeGap = { 9.0, 13.4 },
        -- the rounds after every squall (cast start of the squall + offset), public ranges of all squalls together, not cut; true: seen in fewer than three fights
        rimeAfter = { { 11.0, 13.5 }, { 20.7, 24.4 }, { 30.4, 34.1 }, { 41.3, 46.3 } },
        stalagmiteAfter = { { 11.8, 13.5 }, { 20.6, 24.4 }, { 29.2, 35.4 }, { 38.9, 46.3 }, { 48.7, 48.8, true } },
        squallGap = { 50.1, 51.2 },        -- measured: Frigid Squall start to the next start
        smashOff = { 9.9, 10.1 },          -- measured: Furious Smash cast start after the squall start
        snowlderOff = { 18.2, 20.5 },      -- measured: first Snowlder Toss cast start after the squall start (the first of snowlderAfter; kept for tools/recog_fit.py)
        snowlderAfter = { { 18.2, 20.5 }, { 38.9, 44.8 } },      -- measured: both Snowlder Toss casts after a squall (cast start of the squall + offset, public ranges of all squalls)
        visWindow = 15.0,                  -- engineering: the boss must have been seen casting this recently to trust a first squall start
        dedupe = 20, kMax = 3, slack = 1.0, maxWidth = 6.0,
    },
    brief = {
        TANK = {
            T("Rime Slam 每次叠一层 Bitter Cold，整场不消失，两名坦克保持层数接近。", "Each Rime Slam adds a Bitter Cold stack that never fades. Keep both tanks' stacks close."),
            T("Frigid Squall 引导期间向外跑，结束时离首领 20 码以上。", "Run outward during Frigid Squall and be at least 20 yards from the boss when it ends."),
            T("Furious Smash 之后把首领拉到干净地面，沿房间边缘按约定方向移动。", "After Furious Smash, move the boss to clean ground and along the room edge in the agreed direction."),
        },
        HEALER = {
            T("Rime Slam 命中后重点治疗当前坦克。", "Focus the current tank after each Rime Slam."),
            T("Stalagmite Upheaval 占承伤约 36%，保持全团高血量。", "Stalagmite Upheaval is about 36% of damage taken. Keep the raid's health high."),
            T("Frigid Squall 伴随的 Blizzard 每 2 秒伤害首领周围约 35 码，准备群疗。", "The Blizzard from Frigid Squall hits everyone within about 35 yards of the boss every 2 seconds. Prepare group healing."),
        },
        DAMAGER = {
            T("始终与其他人保持 5 码以上间距，远程 8 码。", "Keep at least 5 yards from others, 8 yards for ranged."),
            T("Snowlder Toss 的目标离开原位 5 码以上，其他人离开地上的阴影。", "The Snowlder Toss target moves at least 5 yards away and everyone else leaves the shadow on the ground."),
            T("Furious Smash 打 20 码内并留下 Snowdrift，所有人在 20 码外，不站在 Snowdrift 上。", "Furious Smash hits within 20 yards and leaves Snowdrift. Stay outside 20 yards and off Snowdrift."),
        },
    },
    mechs = {
        { key = "rime", spell = 1302623, zh = "Rime Slam", en = "Rime Slam", kind = "list",
          times = { { 8.1, 9.0 }, { 17.8, 18.7 }, { 27.1, 28.5 }, { 36.4, 39.3 } }, bar = true, text = true, sound = true, sev = 2, voice = "slamincoming",
          role = { TANK = true, HEALER = true },
          src = TAIL, n = 14,
          act = { TANK = T("两坦克层数保持接近", "Keep both tanks' Bitter Cold stacks close"), HEALER = T("命中后重点治疗坦克", "Focus the tank after the hit") } },
        { key = "snowlder", spell = 1302770, zh = "Snowlder Toss", en = "Snowlder Toss", kind = "list",
          times = { { 15.0, 16.2 }, { 36.3, 41.6 } }, bar = true, text = false, sound = false, sev = 1,
          src = TAIL, n = 14,
          act = { ALL = T("点名者走开，其余离开阴影", "The targeted player moves away and everyone else leaves the shadow") } },
        { key = "stalagmite", spell = 1302987, zh = "Stalagmite Upheaval", en = "Stalagmite Upheaval", kind = "list",
          times = { { 10.7, 12.6 }, { 19.2, 22.4 }, { 28.8, 32.7 }, { 37.8, 42.5 } }, bar = true, text = false, sound = false, sev = 1,
          src = TAIL, n = 14,
          act = { ALL = T("保持5码以上间距", "Stay at least 5 yards apart, 8 yards for ranged") } },
        { key = "squall", spell = 1302882, zh = "Frigid Squall", en = "Frigid Squall", kind = "list",
          times = { { 34.0, 45.5 }, { 85.1, 96.6 } }, bar = true, text = true, sound = false, sev = 1,
          liveVoice = "runout",      -- 1.6.0: played only when the squall is recognised (trial "recast"); sound = false keeps the prediction silent
          src = FIT, n = 14,
          act = { ALL = T("向外跑，离首领20码以上", "Run outward. Be at least 20 yards from the boss when the channel ends") } },
        { key = "smash", spell = 1304936, zh = "Furious Smash", en = "Furious Smash", kind = "list",
          times = { { 44.0, 55.5 }, { 95.1, 106.6 } }, bar = true, text = true, sound = false, sev = 1,
          src = FIT, n = 14,
          act = { ALL = T("站在20码外，避开积雪", "Stay outside 20 yards and off the Snowdrift") } },
    },
})

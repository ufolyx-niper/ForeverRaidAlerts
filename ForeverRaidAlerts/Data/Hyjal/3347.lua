local _, ns = ...
ns.DefineBoss(3347, function()
    local function T(zh, en) return { zh = zh, en = en } end
    local FIT = "时间表重算-1.3.4.md"
    local TAIL = "尾项窗口-1.6.5.json"
    local COV = "海加尔窗口-1.6.4.json"
    local MAP = 2981

    -- 3347 Council of Thorns. Pure pull clock, each druid has its own cycle or list of windows. Berserk has no cast event.
    return {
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
    }
end)

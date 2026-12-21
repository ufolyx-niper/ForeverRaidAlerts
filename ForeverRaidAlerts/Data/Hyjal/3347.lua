local _, ns = ...
ns.DefineBoss(3347, function()
    local function T(zh, en, npc) return { zh = zh, en = en, npc = npc } end
    local FIT = "时间表重算-1.3.4.md"
    local FIELD = "2026-12-16" -- 1.60.1 after the Hurricane and Force of Nature hotfix
    local COV = "海加尔窗口-1.6.4.json"
    local MAP = 2981

    -- 3347 Council of Thorns. Pure pull clock, each druid has its own cycle or list of windows. Tiger's Fury is a separate dispellable buff, not a second cat form.
    return {
        -- Local casts and sources, 2026-12-11 to 17. Public signals only.
        observe={spell=1280634,npc=250085,key="tranq",interrupt=true,lock=15,span=1.5,interval={20.5,23.1}},
        id = 3347, map = MAP, zh = "荆棘议会", en = "Council of Thorns",
        -- Stable roster order. Creature IDs from the local raid log, 2026-12-16.
        roster = {
            T("长者森达瑞尔", "Elder Sendariel", 250082), T("星歌夫人", "Lady Starsong", 250083),
            T("贝林·灰叶", "Baelin Ashleaf", 250084), T("梅芙·语风", "Mave Whisperwind", 250085),
        },
        targets = { identity = { 1289136, 1289137, 1289238 }, guard = { "bark", 1289128 }, burst = { "stun", 1289143, voice = "dpshard" } },
        brief = {
            TANK = {
                T("四个德鲁伊的坦克分配和站位按团队约定，首领之间分开站；森达瑞尔的坦克带他远离团队。", "Tank assignments and positions for the four druids follow your raid's plan, and the bosses stand apart. The tank on Sendariel takes him away from the raid."),
                T("贝林变豹后连续撕咬三次，变熊后约每 6 秒重殴一次。注意奥术虚弱，轮流开减伤。", "Baelin bites three times in cat form and mauls every 6 seconds in bear form. Watch Arcane Weakness and rotate defensives."),
                T("飓风开始读条就出圈。贝林获得猛虎之怒时，让猎人用宁神射击。", "Move out as Hurricane starts. Have a hunter remove Tiger's Fury from Baelin."),
            },
            HEALER = {
                T("吃重殴的坦克要留直接治疗，团队跑飓风时也不要离开坦克的治疗范围。", "Keep direct heals on the tank taking Maul. Even while the raid runs from Hurricane, stay within healing range of the tank."),
                T("群体虫群约每 47 秒一次，优先解毒。", "Prioritize curing Mass Insect Swarm about every 47 seconds."),
                T("飓风约每 48.5 秒一次，团队要跑出圈，提前把全团抬满。", "Hurricane comes about every 48.5 seconds. The raid runs out of the circle. Raise the whole raid to full health in advance."),
            },
            DAMAGER = {
                T("梅芙·语风的宁静每约 22 秒一次，每次都必须打断，不断则议会回血。", "Mave Whisperwind casts Tranquility about every 22 seconds. Every cast must be interrupted or the council heals."),
                T("飓风读条开始就跑出圈，先出圈再输出。", "Run out of the Hurricane circle as the cast starts, and deal damage only after leaving it."),
                T("树人出现就集火。猎人看到贝林·灰叶的猛虎之怒时，用宁神射击。", "Focus the Treants. Hunters, use Tranquilizing Shot when Tiger's Fury appears on Baelin Ashleaf."),
            },
        },
        mechs = {
            { key = "tranq", spell = 1280634, zh = "宁静", en = "Tranquility", kind = "list", repeatEvery = 21.8, times = { { 20.2, 20.9 }, { 40.9, 43.8 }, { 61.6, 65.9 }, { 82.3, 88.6 }, { 103.0, 111.6 }, { 124.6, 133.4 }, { 145.2, 155.2 }, { 165.8, 177.1 }, { 186.4, 199.5 }, { 207.0, 221.3 }, { 227.9, 243.2 }, { 248.6, 265.0 }, { 274.1, 286.8 }, { 294.7, 307.5 }, { 315.3, 325.2 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "kickcast", src = FIELD, n = 22,
              act = { ALL = T("梅芙开始读宁静时打断", "Interrupt Mave as Tranquility starts") } },
            -- First cast is unchanged. Subsequent casts are 15 seconds farther apart after the hotfix.
            { key = "hurricane", spell = 1289129, zh = "飓风", en = "Hurricane", kind = "cycle", first = { 30.0, 31.2 }, gap = { 48.5, 48.5 },
              bar = true, text = true, sound = true, sev = 2, voice = "runout", src = FIELD, n = 8,
              act = { ALL = T("跑出飓风范围", "Run out of the Hurricane area"), HEALER = T("抬满全团", "Raise the raid to full health") } },
            { key = "swarm", spell = 1289133, zh = "群体虫群", en = "Mass Insect Swarm", kind = "list", repeatEvery = 47.0, times = { { 44.9, 50.7 }, { 91.8, 99.4 }, { 137.9, 146.7 }, { 184.0, 196.4 }, { 230.1, 245.2 }, { 277.0, 292.4 }, { 322.0, 341.0 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, role = { HEALER = true }, voice = "aesoon", src = FIELD, n = 22,
              act = { HEALER = T("准备解毒", "Get ready to cure the poison") } },
            { key = "treants", spell = 1281765, zh = "自然之力", en = "Force of Nature", kind = "cycle", first = { 15.3, 17.3 }, gap = { 35.2, 35.2 },
              bar = true, text = true, sound = true, sev = 2, lead = 25, say = { TANK = "mobsoon", DAMAGER = "mobsoon" }, src = FIELD, n = 8,
              act = { TANK = T("接住树人", "Pick up the Treants"), DAMAGER = T("转火击杀树人", "Switch to the Treants and kill them") } },
            { key = "roar", spell = 1289145, zh = "强化咆哮", en = "Empowering Roar", kind = "cycle", first = { 60.7, 62.0 }, gap = { 70.5, 70.6 },
              bar = true, text = true, sound = true, sev = 2, role = { TANK = true }, voice = "moveboss", src = FIT, n = 14,
              act = { TANK = T("拉开首领间距", "Keep the bosses apart") } },
            -- 19 local and 63 public applications. Aim just after the observed onset so the hunter can check the buff.
            { key = "tiger", spell = 1289238, zh = "猛虎之怒", en = "Tiger's Fury", kind = "cycle", first = { 22.25, 22.65 }, gap = { 70.4, 70.4 },
              actionClass = "HUNTER", actionRole = "DAMAGER", barRoles = { TANK = true, HEALER = true },
              audience = T("仅猎人提醒，坦克和治疗只看条", "Hunters only. Bars for tanks and healers."),
              bar = true, text = true, sound = true, lead = 10, emphasize = 3, sev = 3, say = { DAMAGER = "dispelboss" }, src = FIELD, n = 8,
              act = { DAMAGER = T("贝林·灰叶，有增益再用宁神射击", "Check Baelin for the buff before using Tranquilizing Shot") } },
            { key = "cat", spell = 1289136, zh = "猎豹形态", en = "Cheetah Form", kind = "cycle", first = { 5.1, 6.6 }, gap = { 70.4, 70.4 },
              bar = true, text = true, sound = true, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "phasechange" }, src = FIELD, n = 8,
              act = { TANK = T("留好减伤", "Keep a defensive ready"), HEALER = T("重点抬坦", "Focus the tank") },
              follow = {
                  -- public offset from the cat cast
                  { key = "bite", spell = 1289142, zh = "凶猛撕咬", en = "Ferocious Bite", off = { 6.0, 6.8 },
                    bar = true, text = true, sound = true, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "slamincoming" }, src = COV, n = 14,
                    act = { TANK = T("连续三次撕咬，留好减伤", "Prepare defensives for three bites"), HEALER = T("连续三次撕咬，照看坦克", "Keep the tank healthy through three bites") } },
              } },
            { key = "bearform", spell = 1289137, zh = "巨熊形态", en = "Bear Form", kind = "cycle", first = { 35.1, 36.5 }, gap = { 70.4, 70.4 },
              bar = true, text = true, sound = false, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, src = FIELD, n = 8,
              act = { TANK = T("留好减伤", "Keep a defensive ready"), HEALER = T("重点抬坦", "Focus the tank") },
              follow = {
                  -- public offset; later Mauls every 6.1 s are the same response
                  { key = "maul", spell = 1289144, zh = "重殴", en = "Maul", off = { 3.9, 5.6 },
                    bar = true, text = true, sound = true, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "slamincoming" }, src = COV, n = 14,
                    act = { TANK = T("连续重击，轮流减伤", "Repeated hits, take turns on defensives"), HEALER = T("连续抬满坦克", "Keep the tank topped up") } },
              } },
            { key = "rip", spell = 1289141, zh = "割裂", en = "Rip", kind = "cycle", first = { 15.7, 17.3 }, gap = { 70.4, 70.4 },
              bar = true, text = true, sound = false, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, src = FIELD, n = 8,
              act = { TANK = T("流血，开减伤", "Bleeding, use a defensive"), HEALER = T("持续抬坦", "Keep the tank up") } },
            { key = "bark", spell = 1289128, zh = "树皮术", en = "Barkskin", kind = "list", repeatEvery = 20.6, times = { { 10.5, 11.2 }, { 31.1, 34.2 }, { 51.7, 54.9 }, { 72.3, 76.4 }, { 92.9, 97.1 }, { 113.5, 117.7 }, { 136.5, 139.6 }, { 157.1, 160.2 }, { 177.8, 180.8 }, { 198.4, 203.9 }, { 219.0, 224.6 }, { 239.6, 245.2 }, { 260.3, 262.0 }, { 280.9, 282.7 }, { 301.9, 306.2 }, { 322.6, 326.9 } },
              bar = true, text = true, sound = false, sev = 2, lead = 25, role = { DAMAGER = true }, src = COV, n = 14,
              act = { DAMAGER = T("只换掉有树皮的目标，树人也会中", "Only leave a target with Barkskin. Treants may get it.") } },
            { key = "stun", spell = 1289143, caution = 0, prepareRole = "DAMAGER", prepare = T("贝林将昏迷，先看树皮再开爆发", "Baelin stunned. Check Barkskin before burst."), zh = "昏迷", en = "Stun", kind = "cycle", first = { 65.1, 66.5 }, gap = { 70.4, 70.4 },
              bar = true, text = true, sound = true, sev = 2, lead = 25, say = { DAMAGER = "dpshard" }, src = FIELD, n = 8,
              act = { TANK = T("贝林昏迷，稳住位置", "Baelin is stunned, hold your position"), HEALER = T("趁机补满全团", "Top up the raid now"), DAMAGER = T("贝林将昏迷，先看树皮再开爆发", "Baelin stunned. Check Barkskin before burst.") } },
        },
    }
end)

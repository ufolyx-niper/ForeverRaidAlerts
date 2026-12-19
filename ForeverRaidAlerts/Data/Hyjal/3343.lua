local _, ns = ...
ns.DefineBoss(3343, function()
    local function T(zh, en) return { zh = zh, en = en } end
    local FIT = "时间表重算-1.3.4.md"
    local TAIL = "尾项窗口-1.6.5.json"
    local COV = "海加尔窗口-1.6.4.json"
    local MAP = 2981

    -- 3343 Tracker Stillwind. Pure pull clock; Enrage comes at about 15% health and is a preparation cue for tanks and healers.
    return {
        id = 3343, map = MAP, zh = "追踪者静风", en = "Tracker Stillwind",
        milestones = {
            [1] = { npc = 250074, solo = true, { 15, "enrage", T("狂怒", "Enrage soon"), TANK = T("准备减伤", "Prep defence"), HEALER = T("准备群疗", "Prep healing") } },
        },
        brief = {
            TANK = {
                T("Pierce Armor 后是否换坦按团队约定，不要让首领朝向团队。", "Whether to swap tanks after Pierce Armor follows your raid's plan. Do not let the boss face the raid."),
                T("首领放在平台中间，坦克不要把他拉到陷阱上。", "Keep the boss in the middle of the platform and do not pull him over traps."),
                T("Howling Wind 前回到场地中间，不要站在边缘或入口。", "Return to the middle before Howling Wind. Do not stand at the edge or the entrance."),
            },
            HEALER = {
                T("Serrated Barb 点名后立刻抬血并顶住流血。", "After Serrated Barb marks a player, raise their health at once and cover the bleed."),
                T("多重射击后，优先补满被击中的队友。", "After Multi-Shot, top up everyone who was hit."),
                T("被 Freezing Trap 冻住的人，在下一次 Multi-Shot 前抬满。", "Raise anyone frozen by a Freezing Trap to full health before the next Multi-Shot."),
            },
            DAMAGER = {
                T("Multi-Shot 锥形里的人横向走出，远程站得靠近首领。", "Players inside the Multi-Shot cone step out sideways. Ranged players stand close to the boss."),
                T("Freezing Arrow 点名后，把落点丢到场边，不要丢在中间。", "After Freezing Arrow marks you, drop the landing spot at the edge and not in the middle."),
                T("狂风读条时回到中间，别被吹下平台。", "Howling Wind: return to the middle and stay on the platform."),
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
            { key = "enrage", spell = 1288972, zh = "狂怒", en = "Enrage", caution = 0, prepare = T("留好减伤，等首领狂怒", "Save defensives for Enrage"), kind = "list", times = { { 170.0, 230.0 } },
              stage = "prepare", bar = false, text = true, sound = true, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "slamincoming", HEALER = "aesoon" }, src = COV, n = 14, guess = true,
              act = { TANK = T("轮流减伤", "Take turns on defensives"), HEALER = T("留好团队减伤", "Save raid defensives") } },
        },
    }
end)

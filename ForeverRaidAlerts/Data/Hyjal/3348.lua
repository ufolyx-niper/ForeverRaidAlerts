local _, ns = ...
ns.DefineBoss(3348, function()
    local function T(zh, en) return { zh = zh, en = en } end
    local TAIL = "尾项窗口-1.6.5.json"
    local COV = "海加尔窗口-1.6.4.json"
    local MAP = 2981

    -- 3348 Nythus the Dreambound. Windows come from the coverage file; the dream and the waking are live prompts from the long cast recognition.
    return {
        -- Local casts and sources, 2026-12-11 to 17. Public signals only.
        observe={spell=1334278,npc=257210,key="bramble",lock=35,instant=true,interval={50,53.7}},
        id = 3348, map = MAP, zh = "缚梦者尼苏斯", en = "Nythus the Dreambound",
        targets = { burst = { "waking", 1270648 } },
        -- 1.6.4: a boss level cast still running 3.3 s after its start is Unstable Dream: the prompt now, and the Dreamless Waking comes 34.9 to
        -- 35.1 s after the cast start. A boss level thorn or huntress with a long cast would be taken for the dream too.
        recog = {
            drives = { "waking", "lightning", "decay" },
            -- 1.6.5: Emerald Lightning (2.0 s cast) and Breath of Decay (3.0 s) are named at their success and roll their tables (advance); the dream
            -- (a 5.0 s cast, taken at 3.3 s) clears both tables and plans every round counted from the start of the dream (public fights, not cut).
            casts = {
                { key = "lightning", dur = { 1.8, 2.2 }, gap = { 13.3, 25.1 } },
                -- A 31-34 s gap can span two breaths. Count by the ordinary rhythm; the dream has its own reset.
                { key = "decay", dur = { 2.8, 3.2 }, gap = { 13.5, 22.4 } },
            },
            long = { { key = "dreamnow", after = 3.3, dedupe = 5.0, plan = { { key = "waking", off = { 34.9, 35.1 } } },
                       reset = { { key = "lightning", phase = "dream", offs = { { 8.4, 13.4 }, { 21.8, 29.2 }, { 45.0, 49.8 }, { 58.6, 67.6 }, { 75.3, 87.4 }, { 89.7, 106.9 }, { 105.5, 119.9 } } },
                                 { key = "decay", phase = "dream", offs = { { 13.3, 16.2 }, { 31.5, 48.6 }, { 45.0, 66.0 }, { 63.0, 84.2 }, { 80.9, 103.6 }, { 98.2, 110.3 }, { 116.1, 119.5 } } } } } },
        },
        brief = {
            TANK = {
                T("凋零吐息会叠层，换坦层数按团队约定。", "Breath of Decay stacks. Swap tanks at the stack count your raid agreed on."),
                T("把首领拉到房间一侧，背对团队。", "Pull the boss to one side of the room, facing away from the raid."),
                T("与分散的两三人小组保持距离。", "Keep your distance from the spread out groups of two or three players."),
            },
            HEALER = {
                T("缠根痛楚是持续的全团伤害，用持续群疗，不要单补。", "Rootbound Agony is steady damage on the whole raid. Use group healing over time and do not single target."),
                T("翡翠闪电读条前把全团抬满，残血的人会死在后面的跳跃里。", "Raise the whole raid to full health before Emerald Lightning is cast. Players at low health die to the later jumps."),
                T("约 50 秒时不稳定的梦境开始，放开大治疗，不用省蓝。", "Unstable Dream starts at about 50 seconds. Use big heals and do not save mana."),
            },
            DAMAGER = {
                T("两三人一组，组与组之间拉开，近战不要站在两组之间。", "Stay in groups of two or three and keep the groups apart. Melee players do not stand between two groups."),
                T("荆棘无法被击晕，出现后马上打掉，救出队友。", "Brambles cannot be stunned. Kill them immediately to free trapped players."),
                T("梦结束后的爆发时机按团队约定。", "Use burst cooldowns after the dream ends as your raid agreed."),
            },
        },
        mechs = {
            { key = "lightning", spell = 1296416, zh = "翡翠闪电", en = "Emerald Lightning", kind = "list", times = { { 8.3, 10.6 }, { 21.6, 26.6 }, { 36.3, 43.6 }, { 58.1, 64.1 }, { 71.6, 79.8 }, { 94.4, 103.2 }, { 108.1, 121.4 }, { 125.0, 138.4 }, { 139.1, 157.4 }, { 152.7, 174.4 }, { 169.7, 193.1 }, { 186.6, 210.8 }, { 200.0, 227.3 }, { 214.5, 244.3 }, { 230.3, 262.5 }, { 244.8, 279.4 }, { 261.8, 280.9 }, { 277.5, 292.2 }, { 294.5, 306.7 }, { 311.9, 324.1 }, { 330.5, 335.9 }, { 345.8, 345.9 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "scatter", src = TAIL, n = 14, guess = true,
              act = { ALL = T("拉开和他人的距离", "Keep your distance from others"), HEALER = T("抬满全团", "Raise the raid to full health") } },
            { key = "decay", spell = 1315237, zh = "凋零吐息", en = "Breath of Decay", kind = "list", times = { { 12.5, 15.0 }, { 29.5, 33.9 }, { 46.1, 65.2 }, { 64.7, 83.6 }, { 84.0, 102.9 }, { 99.4, 120.3 }, { 116.9, 138.5 }, { 133.9, 157.9 }, { 152.9, 174.9 }, { 169.9, 195.5 }, { 188.1, 213.7 }, { 205.2, 231.9 }, { 222.2, 249.1 }, { 240.5, 268.5 }, { 258.7, 286.8 }, { 275.7, 301.1 }, { 308.2, 320.5 }, { 326.4, 332.3 }, { 348.3, 348.4 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "breathsoon", src = TAIL, n = 14, guess = true,
              act = { TANK = T("首领背对团队，准备换坦", "Face away, get ready to swap"), HEALER = T("抬满高层坦克", "Top up the tank with stacks"), ALL = T("离开首领正面", "Leave the front of the boss") } },
            { key = "bramble", repeatEvery=51, spell = 1334278, zh = "碾压荆棘", en = "Crushing Brambles", kind = "list", times = { { 30.0, 34.3 }, { 80.1, 87.8 }, { 131.1, 140.9 }, { 182.0, 193.1 }, { 233.0, 247.7 }, { 284.0, 295.5 }, { 335.0, 348.0 } },
              bar = true, text = true, sound = true, sev = 3, lead = 25, say = { TANK = "killmob", DAMAGER = "killmob", HEALER = "aesoon" }, src = TAIL, n = 14,
              act = { TANK = T("帮忙击杀荆棘", "Help kill the brambles"), HEALER = T("抬满被困目标", "Top up the trapped player"), DAMAGER = T("打掉荆棘，救出队友", "Kill the brambles to free allies") } },
            { key = "dream", confirmDelay = 4, spell = 1270643, zh = "不稳定的梦境", en = "Unstable Dream", merge = "dream", kind = "list", times = { { 47.1, 54.4 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "phasechange", src = COV, n = 14,
              act = { TANK = T("稳住位置", "Hold your position"), HEALER = T("全力治疗", "Heal with everything"), DAMAGER = T("集中输出", "Focus your damage") } },
            { key = "dreamnow", spell = 1270643, zh = "不稳定的梦境", en = "Unstable Dream", merge = "dream", kind = "live",
              text = true, sound = true, sev = 2, voice = "phasechange", src = COV, n = 14,
              act = { TANK = T("稳住位置", "Hold your position"), HEALER = T("全力治疗", "Heal with everything"), DAMAGER = T("集中输出", "Focus your damage") } },
            { key = "waking", spell = 1270648, zh = "无梦苏醒", en = "Dreamless Waking", kind = "list", times = { { 82.1, 89.4 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, say = { DAMAGER = "dpshard" }, src = COV, n = 14,
              act = { TANK = T("保持朝向", "Keep facing the boss"), HEALER = T("补满全团", "Top up the raid"), DAMAGER = T("开爆发打易伤", "Burst the vulnerable boss") } },
        },
    }
end)

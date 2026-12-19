local _, ns = ...
ns.DefineBoss(3340, function()
    local function T(zh, en) return { zh = zh, en = en } end
    local TAIL = "尾项窗口-1.6.5.json"
    local COV = "海加尔窗口-1.6.4.json"
    local MAP = 2981

    -- 3340 Sylvestris Dusksong. Two health thresholds (about 79% and 59%). Charged Shot has a live prompt (chargednow) from the long cast recognition.
    return {
        id = 3340, map = MAP, zh = "希尔维斯翠丝·暮歌", en = "Sylvestris Dusksong",
        milestones = {
            [1] = { npc = 257638, { 80, "phase2", T("双首领", "Two bosses") } },
            [2] = { npc = 250071, { 60, "aura", T("闪电光环", "Lightning due") } },
        },
        roster = { { zh = "希尔维斯翠丝·暮歌", en = "Sylvestris Dusksong" }, { zh = "风暴怨灵", en = "Stormwraith" } },
        targets = { guard = { "phase2", 1272794, 1272804 } },
        -- 1.6.4: a boss level cast still running 2.3 s after its start is Charged Shot (a four second cast; the other casts end sooner).
        -- 1.6.5: the casts are named at their success by duration (Charged Shot 4.0 s, Ricochet 2.0 s, public fights 3.98 to 4.03 and 1.97 to 2.05 s) and
        -- roll their own table (advance, gap = the start of a successful cast to the next start). Before the second boss joins only the next round is
        -- planned (openRounds = 0). Two boss level nameplates at once inside [from, to] are the second boss: Charged Shot and Ricochet are cleared (they
        -- are not cast while both bosses are up) and Ruination and Storm Leap take the rounds counted from that moment (the rounds of the fixed table are
        -- taken over by index). The first success after the silence (quiet seconds, or the clear above) starts the third phase by itself.
        recog = {
            -- In both local pulls the second yell followed the aura by about 0.2 s. This is a trial, not a spell ID.
            yellPair = { key = "aura", afterTwin = { 0, 2.5 }, second = { 90, 155 }, gap = { 45, 82 } },
            drives = { "aura", "charged", "ricochet", "ruin", "leap" },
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
            { key = "charged", spell = 1272771, zh = "Charged Shot", en = "Charged Shot", textSlot = "charged", kind = "list", times = { { 10.5, 14.8 }, { 27.6, 33.0 }, { 43.7, 48.8 }, { 60.5, 60.6 } },
              bar = true, text = true, sound = true, sev = 2, role = { TANK = true, HEALER = true }, say = { TANK = "slamincoming" }, src = TAIL, n = 14,
              act = { TANK = T("开减伤，防击退", "Use a defensive, brace for the knockback"), HEALER = T("抬满坦克", "Top up the tank") } },
            { key = "chargednow", spell = 1272771, zh = "Charged Shot", en = "Charged Shot", textSlot = "charged", kind = "live",
              text = true, sound = true, sev = 2, role = { TANK = true, HEALER = true }, say = { TANK = "defensive" }, src = COV, n = 14,
              act = { TANK = T("开减伤，防击退", "Use a defensive, brace for the knockback"), HEALER = T("抬满坦克", "Top up the tank") } },
            { key = "ricochet", spell = 1272758, zh = "弹射", en = "Ricochet", kind = "list", times = { { 8.7, 16.7 }, { 18.4, 26.4 }, { 28.8, 37.4 }, { 38.5, 51.0 }, { 49.8, 58.2 }, { 61.7, 61.8 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "scatter", src = TAIL, n = 14,
              act = { HEALER = T("分散，准备群疗", "Spread out, ready group heals"), ALL = T("分散站位", "Spread out") } },
            -- public first events 49.9 to 67.9 s
            { key = "phase2", spell = 1272794, ownName = true, zh = "双首领", en = "Two bosses", caution = 0, prepare = T("准备应对两名首领", "Prepare for two bosses"), kind = "list", times = { { 49.9, 67.9 } },
              stage = "prepare", bar = false, text = true, sound = true, sev = 2, lead = 25, voice = "phasechange", src = COV, n = 14, guess = true,
              act = { TANK = T("接住另一名首领", "Pick up the other boss"), HEALER = T("转看新坦克", "Watch the new tank"), DAMAGER = T("转火无盾目标", "Attack the target without a shield") } },
            -- WCL 2026-12-15: offsets from the second boss joining (10.9-17.0, 35.2-42.5, 58.3-70.4, 83.8-95.9, 106.8-122.2) added to the two boss window 49.9 to 67.9; overlaps cut at the middle
            { key = "ruin", spell = 1272973, zh = "毁灭诅咒", en = "Ruination", kind = "list", times = { { 63.2, 80.0 }, { 88.7, 104.4 }, { 112.5, 130.1 }, { 137.3, 155.6 }, { 161.0, 182.3 }, { 185.3, 207.8 }, { 210.0, 234.5 }, { 235.0, 257.6 }, { 263.0, 281.9 }, { 288.5, 305.0 }, { 314.1, 328.0 }, { 338.5, 338.6 } },
              bar = true, text = true, sound = false, sev = 2, lead = 25, role = { HEALER = true }, src = TAIL, n = 14, guess = true,
              act = { HEALER = T("准备解除诅咒", "Get ready to remove curses") } },
            { key = "leap", spell = 1272959, zh = "风暴之跃", en = "Storm Leap", caution = 8, prepare = T("留出间距，观察落点", "Leave space and watch the landing spot"), kind = "list", times = { { 60.6, 82.5 }, { 77.6, 97.1 }, { 92.4, 114.1 }, { 109.4, 130.3 }, { 125.1, 146.8 }, { 140.9, 164.1 }, { 155.5, 181.1 }, { 172.4, 196.9 }, { 189.4, 211.5 }, { 205.1, 227.1 }, { 222.1, 243.1 }, { 238.2, 260.1 }, { 260.6, 277.1 }, { 278.8, 292.8 }, { 294.6, 308.6 }, { 309.3, 325.6 }, { 326.3, 335.4 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "scatter", src = TAIL, n = 14, guess = true,
              act = { HEALER = T("分散，准备群疗", "Spread out, ready group heals"), ALL = T("分散站位", "Spread out") } },
            -- public 99.5 to 138.3 s
            { key = "aura", spell = 1307007, zh = "闪电光环", en = "Lightning Aura", onSignal = true, liveText = T("闪电光环，保持分散", "Lightning Aura, stay spread"), caution = 0, prepare = T("留意光环，准备分散", "Watch for the aura and prepare to spread"), kind = "list", times = { { 99.0, 139.0 } },
              stage = "prepare", bar = false, text = true, sound = true, sev = 2, lead = 25, voice = "scatter", src = COV, n = 14, guess = true,
              act = { HEALER = T("持续群疗", "Keep group healing"), ALL = T("分散站位", "Spread out") } },
        },
    }
end)

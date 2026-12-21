local _, ns = ...
ns.DefineBoss(3341, function()
    local function T(zh, en) return { zh = zh, en = en } end
    local FIT = "时间表重算-1.3.4.md"
    local TAIL = "尾项窗口-1.6.5.json"
    local MAP = 2981

    -- 3341 Anara Chillwind. Windows come from the coverage file (tools/cover_windows.py); the marks and fires have one window per public round.
    return {
        raidList={ids={1270650,1270651}, tankCandidate=true, possible={includeDispelTypes={Magic=true},isFromPlayerOrPlayerPet=false}},
        -- Local casts and sources, 2026-12-11 to 17. Public signals only.
        ticks={spell=1288388,npc=249787,remaining={2/3,1/3}},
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
              act = { HEALER = T("等队友到外圈再驱散", "Wait until they reach the edge to dispel"), ALL = T("被点到就去外圈", "Marked, go to the edge") } },
            { key = "lfire", spell = 1270650, zh = "月光之火", en = "Lunar Fire", kind = "list", times = { { 8.0, 11.1 }, { 40.0, 43.5 }, { 149.4, 152.9 }, { 180.9, 185.4 } },
              bar = true, text = true, sound = true, sev = 3, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "swapsoon" }, src = TAIL, n = 14,
              act = { TANK = T("换坦，中火者跑远", "Swap tanks, the burned tank runs away"), HEALER = T("先别驱散，等坦克跑远", "Hold the dispel until the tank is far") } },
            { key = "starfall", spell = 1286114, zh = "星辰坠落", en = "Starfall", kind = "list", times = { { 15.3, 19.1 }, { 33.5, 37.6 }, { 51.7, 55.9 }, { 157.3, 161.4 }, { 175.5, 177.5 }, { 193.7, 195.7 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "keepmove", src = TAIL, n = 14,
              act = { HEALER = T("抬满，读完移开三码", "Top up, move three yards after the cast"), ALL = T("读条结束移开三码", "Move three yards after the cast") } },
            { key = "umark", spell = 1271352, zh = "晦暗印记", en = "Umbral Mark", kind = "list", times = { { 80.2, 82.6 }, { 111.7, 114.9 }, { 222.3, 223.4 }, { 253.9, 255.0 } },
              bar = true, text = true, sound = false, sev = 2, lead = 25, src = TAIL, n = 14,
              act = { HEALER = T("等队友到外圈再驱散", "Wait until they reach the edge to dispel"), ALL = T("被点到就去外圈", "Marked, go to the edge") } },
            { key = "ufire", spell = 1270651, zh = "黯影之火", en = "Umbral Fire", kind = "list", times = { { 89.9, 92.9 }, { 121.4, 125.0 }, { 232.0, 233.1 }, { 263.6, 264.7 } },
              bar = true, text = true, sound = true, sev = 3, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "swapsoon" }, src = TAIL, n = 14,
              act = { TANK = T("换坦，中火者跑远", "Swap tanks, the burned tank runs away"), HEALER = T("先别驱散，等坦克跑远", "Hold the dispel until the tank is far") } },
            { key = "singularity", spell = 1293989, zh = "奇点", en = "Singularity", kind = "list", times = { { 138.4, 140.8 }, { 280.0, 281.4 } },
              bar = true, text = true, sound = true, sev = 3, lead = 25, voice = "runout", src = TAIL, n = 14,
              act = { HEALER = T("持续向外跑，边跑边治疗", "Run outward and heal on the move"), ALL = T("持续向外跑", "Keep running outward") } },
        },
    }
end)

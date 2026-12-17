local _, ns = ...
ns.DefineBoss(3349, function()
    local function T(zh, en) return { zh = zh, en = en } end
    local COV = "海加尔窗口-1.6.4.json"
    local MAP = 2981

    -- 3349 The Wild King. Windows come from the coverage file; the health driven events (Dreamfall, Convoke the Spirits, Wild Form) are live prompts or planned after one.
    return {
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
            { key = "dreamfall", spell = 1269045, zh = "梦境陨落", en = "Dreamfall", caution = 0, prepare = T("留好团队减伤", "Save raid defensives"), kind = "list", times = { { 47.0, 94.1 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, role = { HEALER = true }, voice = "aesoon", src = COV, n = 14, guess = true,
              act = { HEALER = T("大团伤，留好减伤", "Big raid damage, save defensives") } },
            -- public first events 112.5 to 142.6 s
            { key = "convoke", spell = 1269047, zh = "召唤众灵", en = "Convoke the Spirits", caution = 0, prepare = T("等灵魂出现再转火", "Wait for spirits before switching"), kind = "list", times = { { 112.5, 142.6 } },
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
    }
end)

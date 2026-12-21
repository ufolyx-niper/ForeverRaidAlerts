local _, ns = ...
ns.DefineBoss(3349, function()
    local function T(zh, en) return { zh = zh, en = en } end
    local COV = "海加尔窗口-1.6.4.json"
    local MAP = 2981
    local FIELD = "2026-12-17" -- Retain earlier samples and include the first local pull.

    -- 3349 The Wild King. Windows come from the coverage file; the health driven events (Dreamfall, Convoke the Spirits, Wild Form) are live prompts or planned after one.
    return {
        -- Local casts and sources, 2026-12-11 to 17. Public signals only.
        observe={spell=1269868,npc=250079,key="slam",lock=5,span=3},
        id = 3349, map = MAP, zh = "荒野之王", en = "The Wild King",
        milestones = {
            [1] = { npc = 250079, solo = true, { 85, "dreamfall", T("梦境陨落", "Dreamfall"), HEALER = T("准备群疗", "Prep healing") },
                { 65, "convoke", T("留意召唤", "Spirits soon") },
                { 45, "wildformnow", T("野性形态", "Wild form due") } },
        },
        roster = { { zh = "瓦尔德鲁斯·黑棘", en = "Valdrus Blackthorne" } },
        -- 1.6.4: a boss level cast still running 3.3 s after its start is Wild Form, recognised once per fight; the green pool follows 15.7 to 21.9 s later.
        recog = {
            drives = { "pool" },
            long = { { key = "wildformnow", after = 3.3, dedupe = 5.0, once = true, plan = { { key = "pool", off = { 15.7, 21.9 } } } } },
        },
        brief = {
            TANK = {
                T("重度撕裂会流血，按团队安排换坦。遇到渡鸦防恐惧。", "Swap as assigned for Dire Laceration. Prepare for fear in raven form."),
                T("不要让首领站在绿色水池里，池子会给首领回血。", "Do not let the boss stand in the green pools. They heal the boss."),
                T("雷霆蜥蜴形态会放闪电链，把首领带离人群，避免连跳。", "In thunder lizard form, tank away from the group to limit Chain Lightning jumps."),
            },
            HEALER = {
                T("梦境陨落会持续伤害全团，提前补满血。雷霆蜥蜴形态分散防闪电链。", "Top up the raid before Dreamfall. Spread for Chain Lightning in thunder lizard form."),
                T("留蓝，约 44% 进入第三阶段，治疗压力最大。", "Save mana. At about 44% the third phase starts and healing pressure is highest."),
                T("恶毒侵染要立刻解毒，不要硬奶。", "Remove Malignancy with a poison dispel at once and do not heal through it."),
            },
            DAMAGER = {
                T("野性之灵到达目标会爆炸，在靠近前击杀。", "A Wild Spirit explodes when it reaches its target. Kill it before it gets close."),
                T("雷霆蜥蜴会放闪电链，远离坦克并互相分散。蜘蛛出茧就打，渡鸦要防恐惧。", "Thunder lizard: spread away from the tank and each other. Break spider cocoons and watch for fear in raven form."),
                T("看到绿色水池立刻走出，哪怕还能打到首领。", "Leave a green pool at once, even if you could still reach the boss."),
            },
        },
        mechs = {
            { key="slam", spell=1269868, zh="野蛮猛击", en="Savage Slam", kind="live",
              text=true, sound=true, sev=3, voice="watchstep", src=FIELD, n=1,
              act={ ALL=T("躲开野蛮猛击","Dodge Savage Slam") } },
            { key = "shift", spell = 1268815, zh = "变形", en = "Shape Shift", kind = "list", times = { { 20.2, 22.2 }, { 55.5, 58.7 }, { 100.5, 106.0 }, { 136.4, 142.0 }, { 173.3, 186.4 }, { 217.5, 221.2 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "phasechange", src = FIELD, n = 15,
              act = { TANK = T("准备换坦，变蜥蜴就拉离人群", "Prepare to swap. Tank the lizard away from the group"), HEALER = T("准备群疗，变蜥蜴就分散", "Prepare group heals. Spread for the lizard"), ALL = T("看形态，变蜥蜴就分散防闪电链", "Check form. Spread for Chain Lightning if lizard") },
              follow = {
                  { key = "formskill", spell = 1269904, ownName = true, zh = "形态技能", en = "Form ability", off = { 8.0, 18.2 },
                    bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "specialsoon", src = FIELD, n = 15, guess = true,
                    act = { TANK = T("蜥蜴拉远防闪电链，渡鸦防恐惧", "Tank the lizard away. Watch for raven fear"), HEALER = T("蜥蜴分散防闪电链，渡鸦解恐惧", "Spread for lizard lightning. Dispel raven fear"), DAMAGER = T("蜥蜴分散防闪电链，蜘蛛打茧，渡鸦防恐惧", "Lizard: spread. Spider: break cocoons. Raven: fear") } },
              } },
            -- The first local Dreamfall landed at 40.394 s. Give the team time to prepare.
            { key = "dreamfall", spell = 1269045, zh = "梦境陨落", en = "Dreamfall", caution = 0, prepare = T("全团会持续掉血，留好减伤", "Sustained raid damage. Save defensives"), kind = "list", times = { { 35.0, 94.1 } },
              stage = "prepare", bar = false, text = true, sound = true, sev = 2, lead = 25, voice = "aesoon", src = FIELD, n = 15, guess = true,
              act = { ALL = T("全团会持续掉血，留好减伤", "Sustained raid damage. Save defensives") } },
            -- First local cast at 110.67 s, spirits from 118.71 s.
            { key = "convoke", spell = 1269047, zh = "召唤众灵", en = "Convoke the Spirits", caution = 0, prepare = T("等灵魂出现再转火", "Wait for spirits before switching"), kind = "list", times = { { 105.0, 142.6 } },
              stage = "prepare", bar = false, text = true, sound = true, sev = 2, lead = 25, voice = "ghostsoon", src = FIELD, n = 15, guess = true,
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

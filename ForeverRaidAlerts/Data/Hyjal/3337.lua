local _, ns = ...
ns.DefineBoss(3337, function()
    -- Times from the 2026-12-11 kill log (WoWCombatLog-121126_210430.txt), seconds since ENCOUNTER_START.
    -- Force of Nature: cast success 20.62 / 81.37 / 142.13 (gaps 60.74, 60.76). Roots cast start 46.2 / 106.9 / 167.6.
    -- Heaven's Wrath cast start 49.8 / 110.5 / 171.3. Values are rounded outward to 0.1 s (one pull).
    -- brief: briefing card lines (证据/机制表/3337.md section 2). act: one action sentence per audience, only where it holds for the
    -- whole role (section 4); the predicted large text uses the one for the player's role, else ALL.
    local function T(zh, en) return { zh = zh, en = en } end
    local LOG = "WoWCombatLog-121126_210430.txt"
    local COV = "海加尔窗口-1.6.4.json"
    return {
        raidList={ids={1250387}, possible={excludeDispelTypes={Magic=true},isFromPlayerOrPlayerPet=false,maxDuration=6.1}},
        id = 3337, map = 2981, zh = "班达拉尔", en = "Bandalar", resync = "fon",
        roster = { { zh = "班达拉尔，巅峰守卫", en = "Bandalar, Summit Guardian" } },
        brief = {
            TANK = {
                T("让首领背对团队，狂野挥砍只打正面锥形。", "Face the boss away from the raid. Wild Slash only hits the cone in front of him."),
                T("副坦每分钟拉住一波七个树人，带到首领脚下。", "The off-tank picks up each wave of seven Treants every minute and brings them to the boss."),
                T("主坦不必换坦：我方 10 次挥砍都落在同一人身上。", "The main tank does not need to swap. All 10 slashes in our log landed on the same player."),
            },
            HEALER = {
                T("纠缠根须每轮定身五人，驱散魔法优先处理。", "Entangling Roots holds five players each round. Dispel magic first."),
                T("苍穹之怒六秒后爆炸，爆炸后立刻补团血。", "Heaven's Wrath explodes after six seconds. Heal the raid right after the blast."),
                T("提前与队友分散站位，不站在被点名者旁。", "Spread out from others in advance and do not stand next to a marked player."),
            },
            DAMAGER = {
                T("树人出现就转火清完，下一波一分钟后到。", "Switch to the Treants as soon as they appear and kill them all. The next wave comes a minute later."),
                T("被点名苍穹之怒，立刻跑出人群。", "If marked by Heaven's Wrath, run out of the group at once."),
                T("站首领侧面或背后；荆棘光环反伤，血量低时停手。", "Stand at the side or back of the boss. Thorn Aura reflects damage, so stop attacking at low health."),
            },
        },
        mechs = {
            { key = "fon", spell = 1250316, zh = "自然之力", en = "Force of Nature", kind = "cycle", first = { 20.6, 20.7 }, gap = { 60.7, 60.8 },
              bar = true, text = true, sound = true, sev = 2, say = { TANK = "mobsoon", DAMAGER = "mobsoon" }, src = LOG, n = "local log",
              act = { TANK = T("接住树人", "Pick up the Treants"), HEALER = T("留意副坦", "Watch the off-tank"), DAMAGER = T("转火击杀树人", "Kill the Treants") },
              follow = {
                  { key = "roots", spell = 1250381, zh = "纠缠根须", en = "Entangling Roots", off = { 23.8, 25.6 },
                    bar = true, text = true, sound = true, sev = 2, say = { HEALER = "dispelnow" }, src = LOG, n = "local log",
                    act = { HEALER = T("先驱散爆炸目标", "Dispel the blast target first"), ALL = T("被定身等驱散", "Rooted, wait for a dispel") } },
                  { key = "wrath", spell = 1250387, zh = "苍穹之怒", en = "Heaven's Wrath", off = { 27.5, 29.2 },
                    bar = true, text = true, sound = true, sev = 2, voice = "scatter", src = LOG, n = "local log",
                    act = { HEALER = T("分散，准备群疗", "Spread out, ready group heals"), ALL = T("分散站位", "Spread out") } },
              } },
            { key = "slash", spell = 1250494, zh = "狂野挥砍", en = "Wild Slash", kind = "list", times = { { 10.7, 16.0 }, { 31.2, 36.3 }, { 51.0, 56.8 }, { 68.8, 76.6 }, { 91.8, 98.1 }, { 111.8, 118.7 }, { 129.9, 135.7 }, { 152.6, 155.7 }, { 173.1, 175.1 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, say = { TANK = "slamincoming" }, src = COV, n = 14,      -- 1.6.5: Wild Slash hits the tank only: the voice is for the tank
              act = { TANK = T("首领背对团队，开减伤", "Face away, use a defensive"), HEALER = T("抬满坦克", "Top up the tank"), ALL = T("离开首领正面", "Leave the front of the boss") } },
        },
    }
end)

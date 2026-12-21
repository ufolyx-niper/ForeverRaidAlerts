local _, ns = ...
ns.DefineBoss(3337, function()
    -- Times from the 2026-12-11 kill log (WoWCombatLog-121126_210430.txt), seconds since ENCOUNTER_START.
    -- Force of Nature: cast success 20.62 / 81.37 / 142.13 (gaps 60.74, 60.76). Roots cast start 46.2 / 106.9 / 167.6.
    -- Heaven's Wrath cast start 49.8 / 110.5 / 171.3. Values are rounded outward to 0.1 s (one pull).
    -- act: one action sentence per audience, only where it holds for the
    -- whole role (section 4); the predicted large text uses the one for the player's role, else ALL.
    local function T(zh, en) return { zh = zh, en = en } end
    local LOG = "WoWCombatLog-121126_210430.txt"
    local COV = "海加尔窗口-1.6.4.json"
    return {
        raidList={ids={1250387}, possible={excludeDispelTypes={Magic=true},isFromPlayerOrPlayerPet=false,maxDuration=6.1}},
        id = 3337, map = 2981, zh = "班达拉尔", en = "Bandalar", resync = "fon",
        roster = { { zh = "班达拉尔，巅峰守卫", en = "Bandalar, Summit Guardian" } },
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

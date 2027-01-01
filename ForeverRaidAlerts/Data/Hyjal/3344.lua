local _, ns = ...
ns.DefineBoss(3344, function(lib)
    -- Times from 11 pulls on 2026-12-11. Putrefaction = boss SPELL_AURA_APPLIED 1258974: first 23.642-28.916, gaps 48.43-53.39.
    -- Rounded outward to 0.1 s. Rotting Breath cast success: first 15.42-15.88, second 32.84-37.29.
    -- act: see 3337.lua (source 证据/机制表/3344.md section 4).
    local function T(zh, en) return { zh = zh, en = en } end
    local LOG = "WoWCombatLog-121126_210430.txt"
    local COV = "海加尔窗口-1.6.4.json"
    local boss = {
        teamRoute="team",
        raidList={ids={1258971}, possible={includeDispelTypes={Disease=true}}},
        id = 3344, map = 2981, zh = "腐朽古树", en = "Ancient of Decay", resync = "putre",
        -- 1.6.5: the boss channels at the start of every Putrefaction (first boss level CHANNEL_START, 30 s dedupe): the rounds of the three keys of that
        -- corruption are planned from it (offsets from the channel start, public fights, all corruptions pooled, not cut; true: seen in fewer than three fights).
        recog = {
            drives = { "strike", "mycosis", "breath" },
            anchorDedupe = 30.0,
            rounds = { strike = { { 7.9, 10.4 }, { 18.8, 25.4 }, { 30.6, 40.0 }, { 42.6, 48.1 } },
                       mycosis = { { 8.3, 10.4 }, { 17.2, 23.8 }, { 26.1, 37.0 }, { 37.0, 48.1 }, { 46.8, 47.6, true, barOnly=true } },
                       breath = { { 7.9, 16.4 }, { 23.7, 34.6 }, { 40.7, 48.0 } } },
        },
        mechs = {
            { key = "putre", oncePerRound = true, spell = 1258974, zh = "腐化", en = "Putrefaction", kind = "cycle", first = { 23.6, 29.0 }, gap = { 48.4, 53.4 },
              bar = true, text = true, sound = true, sev = 2, voice = "watchstep", src = LOG, n = "local log",
              act = { TANK = T("拉离蘑菇", "Pull boss off mushrooms"), HEALER = T("躲蘑菇，准备群疗", "Avoid mushrooms, prep raid heals"), ALL = T("躲蘑菇", "Leave mushrooms") },
              follow = {
                  { key = "spore", warnBefore = 2.8, oncePerRound = true, preCue={TANK="pullSpore", ALL="sporeSoon"}, spell = 1315458, zh = "孢子爆炸", en = "Spore Explosion", off = { 5.8, 13.1 },
                    bar = true, text = true, sound = true, sev = 2, voice = "runout", src = LOG, n = "local log",
                    act = { TANK = T("拉离蘑菇", "Pull boss off mushrooms"), HEALER = T("躲蘑菇，准备群疗", "Avoid mushrooms, prep raid heals"), ALL = T("躲蘑菇", "Leave mushrooms") } },
              } },
            { key = "strike", spell = 1258277, zh = "腐烂打击", en = "Putrid Strike", kind = "list", times = { { 5.1, 11.0 }, { 17.1, 27.0 }, { 29.1, 43.0 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "slamincoming" }, src = COV, n = 14, guess = true,
              act = { TANK = T("开减伤", "Use defensive"), HEALER = T("抬满坦克", "Top tank") } },
            { key = "mycosis", spell = 1258747, zh = "真菌感染", en = "Mycosis", kind = "list", times = { { 8.7, 14.6 }, { 19.0, 25.5 }, { 33.5, 54.6 } },
              bar = true, text = true, sound = false, sev = 2, lead = 25, src = "2026-12-29", n = 14, guess = true,
              act = { HEALER = T("到位再解疾病", "Cure disease at dispel side"), ALL = T("中招去驱散侧", "Infected, go dispel side first") } },
            { key = "breath", spell = 1258572, zh = "腐烂吐息", en = "Rotting Breath", kind = "list", times = { { 15.3, 16.1 }, { 32.8, 36.5 }, { 49.5, 55.8 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "breathsoon", src = COV, n = 14,
              act = { TANK = T("背对人群，准备换坦", "Face away, prep swap"), HEALER = T("抬满高层坦", "Top stacked tank"), ALL = T("躲正面", "Avoid frontal") } },
        },
    }
    -- First boss channel anchors the phase. The cycle still owns Putrefaction
    -- and its spore follow-up; shared round planning only drives the other three.
    return boss, lib.channelRounds({ name="3344", trial="recast" }, { "strike", "mycosis", "breath" }, "c")
end)

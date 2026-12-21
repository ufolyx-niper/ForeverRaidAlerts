local _, ns = ...
ns.DefineBoss(3344, function(lib)
    -- Times from 11 pulls on 2026-12-11. Putrefaction = boss SPELL_AURA_APPLIED 1258974: first 23.642-28.916, gaps 48.43-53.39.
    -- Rounded outward to 0.1 s. Rotting Breath cast success: first 15.42-15.88, second 32.84-37.29.
    -- act: see 3337.lua (source 证据/机制表/3344.md section 4).
    local function T(zh, en) return { zh = zh, en = en } end
    local LOG = "WoWCombatLog-121126_210430.txt"
    local COV = "海加尔窗口-1.6.4.json"
    local boss = {
        raidList={ids={1258971}, possible={includeDispelTypes={Disease=true}}},
        id = 3344, map = 2981, zh = "腐朽古树", en = "Ancient of Decay", resync = "putre",
        -- 1.6.5: the boss channels at the start of every Putrefaction (first boss level CHANNEL_START, 30 s dedupe): the rounds of the three keys of that
        -- corruption are planned from it (offsets from the channel start, public fights, all corruptions pooled, not cut; true: seen in fewer than three fights).
        recog = {
            drives = { "strike", "mycosis", "breath" },
            anchorDedupe = 30.0,
            rounds = { strike = { { 7.9, 10.4 }, { 18.8, 25.4 }, { 30.6, 40.0 }, { 42.6, 48.1 } },
                       mycosis = { { 8.3, 10.4 }, { 17.2, 23.8 }, { 26.1, 37.0 }, { 37.0, 48.1 }, { 46.8, 47.6, true } },
                       breath = { { 7.9, 16.4 }, { 23.7, 34.6 }, { 40.7, 48.0 } } },
        },
        mechs = {
            { key = "putre", spell = 1258974, zh = "腐化", en = "Putrefaction", kind = "cycle", first = { 23.6, 29.0 }, gap = { 48.4, 53.4 },
              bar = true, text = true, sound = true, sev = 2, voice = "watchstep", src = LOG, n = "local log",
              act = { TANK = T("带首领离开蘑菇", "Take the boss away from the mushrooms"), HEALER = T("躲开蘑菇，准备群疗", "Avoid the mushrooms, ready group heals"), ALL = T("离开蘑菇范围", "Leave the mushroom area") },
              follow = {
                  { key = "spore", spell = 1315458, zh = "孢子爆炸", en = "Spore Explosion", off = { 5.8, 13.1 },
                    bar = true, text = true, sound = true, sev = 2, voice = "runout", src = LOG, n = "local log",
                    act = { TANK = T("带首领离开蘑菇", "Take the boss away from the mushrooms"), HEALER = T("躲开蘑菇，准备群疗", "Avoid the mushrooms, ready group heals"), ALL = T("离开蘑菇范围", "Leave the mushroom area") } },
              } },
            { key = "strike", spell = 1258277, zh = "腐烂打击", en = "Putrid Strike", kind = "list", times = { { 5.1, 11.0 }, { 17.1, 27.0 }, { 29.1, 43.0 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "slamincoming" }, src = COV, n = 14, guess = true,
              act = { TANK = T("开减伤", "Use a defensive"), HEALER = T("抬满坦克", "Top up the tank") } },
            { key = "mycosis", spell = 1258747, zh = "真菌感染", en = "Mycosis", kind = "list", times = { { 8.7, 14.6 }, { 22.7, 34.6 }, { 36.7, 54.6 } },
              bar = true, text = true, sound = false, sev = 2, lead = 25, src = COV, n = 14, guess = true,
              act = { HEALER = T("到驱散侧再解疾病", "Cure the disease at the dispel side"), ALL = T("中感染先去驱散侧", "Infected, go to the dispel side first") } },
            { key = "breath", spell = 1258572, zh = "腐烂吐息", en = "Rotting Breath", kind = "list", times = { { 15.3, 16.1 }, { 32.8, 36.5 }, { 49.5, 55.8 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "breathsoon", src = COV, n = 14,
              act = { TANK = T("首领背对团队，准备换坦", "Face away, get ready to swap"), HEALER = T("抬满高层坦克", "Top up the tank with stacks"), ALL = T("离开首领正面", "Leave the front of the boss") } },
        },
    }
    local EPS, bossLevel, qAppend = lib.EPS, lib.bossLevel, lib.qAppend

    -- 3344 Ancient of Decay (1.6.5). The putrefaction cycle and the spore follow-up stay as they are. Three small adds that begin a cast within
    -- burst.window seconds of each other are one wave of spores: the corruption it belongs to is told by the cycle windows of Putrefaction (when it
    -- cannot be told, the time is only recorded), and the rounds of Putrid Strike, Mycosis and Rotting Breath of that corruption are added by offset
    -- from the first start (burst.lead seconds earlier at the lower edge). The first corruption takes over the fixed rounds of the keys by index.

    local R3344 = { name = "3344", trial = "recast" }
    local mod3344 = {}
    local KEYS3344 = { "strike", "mycosis", "breath" }

    function mod3344.init(r) r.s = { last = nil, n = 0 } end

    -- 1.6.5: the boss itself channels at the start of every Putrefaction (the first channel of the boss in the records, 4 of 4 fights). The first boss
    -- level CHANNEL_START (30 s dedupe over all unit tokens) plans the rounds of strike, mycosis and breath of that corruption by offset. Putrefaction
    -- and the spores are not touched here: the cycle and the resync keep them.
    function mod3344.cast(r, short, unit, guid, hostile, level)
        local st, rc = r.s, r.rc
        if short ~= "CHANNEL_START" then return end
        if not bossLevel(r, short, hostile, level) then return end
        local t = ns.Now()
        if st.last ~= nil and t - st.last < rc.anchorDedupe - EPS then return end
        st.last = t
        st.n = st.n + 1
        local ph = "c" .. st.n
        for _, key in ipairs(KEYS3344) do
            qAppend(r, R3344, key, "anchor", ph, t, rc.rounds[key] or {}, { adopt = (st.n == 1) and "0" or nil, drop = "c" })
        end
    end

    return boss, mod3344
end)

local _, ns = ...
ns.DefineBoss(3483, function(lib)
    local function T(zh, en) return { zh = zh, en = en } end
    local WIN = "深穴窗口-1.6.6.json"
    local MAP = 3052

    -- 3483 Well of Sorrow
    local boss = {
        raidList={ids={1293537}, stackControl="well", personalFallback=true},
        id = 3483, map = MAP, zh = "悲伤之井", en = "Well of Sorrow",
        recog = {
            quietGuess = true,
            drives = { "flood" },              -- keys of the mechanisms this recognition re-plans (the settings window says so on their rows)
            floodNext = { 23.0, 34.0 },         -- measured: the next Merciless Flood cast start after a cast start
            floodCast = 2.0,                   -- measured: the frost damage comes at the success of the 2.0 s cast, floodNext counts from the cast start
            floodNeed = 6,                     -- engineering: members hit by frost damage in one frame (Flood hits 7 to 10 while at least 6 are alive; see 识别数值-1.6.0.md for the other frost sources)
            floodSize = 10,                    -- engineering: the rule is for the 10 player instance only
            floodDedupe = 20, floodEarliest = 15,
            frostSchool = 16,                  -- damage type of frost in UNIT_COMBAT
        },
        mechs = {
            { key = "power", spell = 1311134, zh = "势不可挡", en = "Power Overwhelming", kind = "list",
              times = { { 9.9, 11.3 }, { 39.9, 42.5 }, { 70.3, 72.8 }, { 100.7, 104.2 }, { 131.3, 133.6 }, { 161.5, 164.2 }, { 191.7, 194.6 }, { 222.8, 224.6, true }, { 252.0, 256.0, true }, { 282.0, 287.0, true }, { 312.0, 318.0, true } }, bar = true, text = true, sound = true, sev = 2, voice = "scatter",
              src = WIN, n = 24,
              act = { ALL = T("全团分散，离人8码以上", "Spread out and stay 8 yards from others"),
                      TANK = T("留在首领近战范围", "Stay in the boss's melee range") } },
            { key = "tears", spell = 1293400, zh = "召唤眼泪", en = "Summon Tears", kind = "list",
              times = { { 30.0, 31.2 }, { 68.0, 74.7 }, { 110.1, 115.7 }, { 150.1, 156.8 }, { 189.4, 199.1 }, { 230.3, 240.0, true }, { 270.3, 281.0, true }, { 310.3, 323.0, true } }, bar = true, text = true, sound = true, sev = 2, voice = "mobsoon",
              role = { TANK = true, DAMAGER = true },
              src = WIN, n = 24,
              act = { TANK = T("拉住腐化之泪", "Pick up the Corrupted Tears"), DAMAGER = T("顺劈击杀腐化之泪", "Cleave the Corrupted Tears down") } },
            { key = "flood", spell = 1293569, windowCountdown = true, zh = "无情洪水", en = "Merciless Flood", kind = "list",
              times = { { 20.4, 25.6 }, { 44.7, 54.8 }, { 70.1, 85.8, true }, { 95.6, 113.7, true }, { 118.6, 143.9, true }, { 147.7, 174.3, true }, { 171.9, 202.2, true }, { 206.6, 228.7, true }, { 232.0, 254.0, true }, { 255.0, 280.0, true }, { 280.0, 306.0, true }, { 306.0, 332.0, true } }, bar = true, text = true, sound = true, sev = 2, voice = "aesoon",
              src = WIN, n = 24,
              act = { ALL = T("准备团伤，看到洪水读条再开减伤", "Merciless Flood, raid damage. Use defensives on cast"),
                      HEALER = T("读条前抬满全团", "Top the raid off before the cast ends") } },
            { key = "press", spell = 1293599, zh = "水流重压", en = "Hydraulic Press", kind = "list",
              times = { { 15.5, 20.5 }, { 32.3, 44.5, true }, { 49.2, 64.5 }, { 64.9, 82.7, true }, { 83.9, 100.0, true }, { 99.7, 120.5, true }, { 117.9, 141.1, true }, { 137.4, 158.0, true }, { 154.4, 177.3, true }, { 172.7, 199.7, true }, { 189.7, 206.2, true }, { 208.0, 224.0, true }, { 227.5, 244.2, true }, { 245.0, 264.0, true }, { 264.0, 285.0, true }, { 285.0, 307.0, true }, { 307.0, 329.0, true } }, bar = true, text = false, sound = false, sev = 1,
              role = { TANK = true, HEALER = true },
              src = WIN, n = 24,
              act = { TANK = T("血量低时用治疗药水", "Use a health potion when health is low"), HEALER = T("保持坦克血量", "Keep the tank's health high") } },
            -- 16 December hotfix adds 60 seconds to the one recorded enrage
            { key = "enrage", spell = 1335469, zh = "狂暴", en = "Berserk", kind = "list", lead = 30, guess = true,
              times = { { 300.8, 300.9, true } }, bar = true, text = false, sound = false, sev = 2,
              src = "2026-12-16 +60", n = 1,
              act = { ALL = T("在此之前击杀首领", "Kill the boss before this") } },
        },
    }
    local EPS, memberOf, note, qAdvance = lib.EPS, lib.memberOf, lib.note, lib.qAdvance

    -- 3483 Well of Sorrow. Merciless Flood hits `need` or more group members with frost damage in one frame (a frame is one GetTime value).

    local R3483 = { name = "3483", trial = "reraid" }
    local mod3483 = {}

    function mod3483.init(r)
        r.s = { frameT = nil, frameId = 0, frameN = 0, seen = {}, lastFlood = nil }
    end

    function mod3483.combat(r, unit, school)
        local rc, st = r.rc, r.s
        local now = GetTime()
        local idx = memberOf(r, unit, now)
        if idx == nil then return end
        if now ~= st.frameT then st.frameT = now; st.frameId = st.frameId + 1; st.frameN = 0 end
        if st.seen[idx] == st.frameId then return end
        st.seen[idx] = st.frameId
        st.frameN = st.frameN + 1
        if st.frameN ~= rc.floodNeed then return end
        local h = ns.Now()
        if h < rc.floodEarliest - EPS then return end
        if st.lastFlood ~= nil and h - st.lastFlood < rc.floodDedupe - EPS then return end
        st.lastFlood = h
        if r.size == nil then note(r, R3483, "flood", "size_unreadable", h); return end
        if r.size ~= rc.floodSize then note(r, R3483, "flood", "size_" .. tostring(r.size), h); return end
        qAdvance(r, R3483, "flood", "hit", h - rc.floodCast, rc.floodNext)
    end
    return boss, mod3483
end)

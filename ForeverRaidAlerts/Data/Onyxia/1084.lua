local _, ns = ...
ns.DefineBoss(1084, function()
    -- Health markers are preparation only. Local pulls still had airborne casts below 40%.
    -- Keep Fireball and Roar as the independent anchors for the guard timers.
    -- Deep Breath is announced from the arrival of the
    -- boss emote line (the text is never read), with the boss cast that is still running 3.3 s after its start as the fallback; the first Fireball
    -- (a 3.0 s cast that succeeds) confirms the fireball phase and plans the lair guards (Ignite Weapon, Shock Nova) from that cast, bars and text only
    -- (证据/调查/奥妮克希亚-20261215/结论.md: one fight of 470 s plus five fireball phases of the older logs).
    -- The sound for the fear on you is in Data/AuraList.lua (22686, DBM-Raids-Vanilla).
    local ONY = "奥妮克希亚-20261215/结论.md"
    local function T(zh, en) return { zh = zh, en = en } end
    return {
        phaseTimers = {
            [1297517]={key="breath",npc=10184,event="START",slot="ring",label="breath",priority=4,danger=true,color={1,.56,.18}},
        },
        teamRoute="separate",
        id = 1084, map = 249, zh = "奥妮克希亚", en = "Onyxia",
        milestones = {
            [1] = { npc = 10184, solo = true,
                { 65, false, T("准备升空", "Takeoff prep"), TANK = T("升空备接怪", "Prep for adds"),
                  HEALER = T("准备升空", "Takeoff prep"), DAMAGER = T("准备升空", "Takeoff prep") },
                { 40, false, T("准备落地", "Landing prep"), TANK = T("落地接首领", "Prep for boss"),
                  HEALER = T("落地防恐", "Fear prep"), DAMAGER = T("落地看仇恨", "Watch threat") } },
        },
        recog = {
            drives = { "guard", "shock" },
            emote = { key = "breath", dedupe = 30.0 },
            long = { { key = "breath", after = 3.3, dedupe = 30.0 } },
            -- the Fireball is a 3.0 s cast (2.99 to 3.01 s in the records); the guard rounds count from its start: ignite weapons 7 to 9 s later, then about
            -- 27 s later, then every 23 s (the rounds after the second are a guess); Shock Nova 26 to 28 s later (once)
            casts = {
                { key = "fireball", dur = { 2.8, 3.2 }, once = true, append = {
                    { key = "guard", phase = "fire", offs = { { 7.2, 8.5 }, { 33.9, 35.3 }, { 57.0, 58.4 }, { 80.1, 81.5 }, { 103.2, 104.5 }, { 127.3, 127.6 }, { 150.3, 150.7 }, { 172.4, 174.7, true }, { 195.4, 197.8, true }, { 218.8, 220.9, true } } },
                    { key = "shock", phase = "fire", offs = { { 26.6, 28.0 }, { 68.0, 69.3 }, { 114.1, 116.7 }, { 161.3, 161.6 }, { 206.6, 208.7, true } } } } },
                -- the 1.5 s cast after she lands (Bellowing Roar): the air phase is over, and with it the rounds of the guards. Her other casts are 1, 2, 3 and 5 s.
                { key = "roar", dur = { 1.35, 1.7 }, clear = { "guard", "shock" } },
            },
        },
        mechs = {
            -- Deep Breath: move to the side of the line of fire; no fight measured it yet
            { key = "breath", spell = 1297517, ownName = true, zh = "深呼吸", en = "Deep Breath", kind = "live",
              text = true, sound = true, sev = 3, voice = "breathsoon", src = ONY, n = "local log",
              act = { ALL = T("横移", "Sidestep") } },
            { key = "guard", zh = "守卫点燃武器", en = "Guards ignite weapons", kind = "list", times = {},
              bar = true, text = true, sound = false, sev = 1, lead = 25, src = ONY, n = "local log", guess = true,
              act = { ALL = T("守卫点火", "Guards ignite weapons") } },
            { key = "shock", zh = "守卫冲击新星", en = "Guards Shock Nova", kind = "list", times = {},
              bar = true, text = true, sound = false, sev = 1, lead = 25, src = ONY, n = "local log", guess = true,
              act = { ALL = T("守卫新星", "Guards cast Shock Nova") } },
        },
    }
end)

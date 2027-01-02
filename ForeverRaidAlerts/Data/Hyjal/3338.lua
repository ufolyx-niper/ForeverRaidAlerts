local _, ns = ...
ns.DefineBoss(3338, function()
    local function T(zh, en) return { zh = zh, en = en } end
    local FIT = "时间表重算-1.3.4.md"
    local TAIL = "尾项窗口-1.6.5.json"
    local COV = "海加尔窗口-1.6.4.json"
    local MAP = 2981

    -- 3338 Old Gloomlurker. Chinese encounter names follow the zhCN achievement wording (cross-checked against two sources;
    -- 3337, 3339 and 3344 also against local combat logs).
    return {
        -- Local casts and sources, 2026-12-11 to 17. Public signals only.
        observe={spell=1315307,npc=250070,key="beseech",lock=30,span=3},
        teamRoute="exclude",
        id = 3338, map = MAP, zh = "老暮暗潜伏者", en = "Old Gloomlurker",
        -- 1.6.5: Gruesome Wail is recognised from the group: physical damage (school 1) on 7 members in one frame, at most once in 10 s. The next
        -- wail is rolled on (advance, gap measured as the start of a wail to the next start, at most 30 s). The windows of the list are the whole fixed
        -- table, one per round, as measured in 14 public fights (the last one has 2 fights: a guess).
        recog = {
            drives = { "gruesome" },
            -- All 19 boss starts in five pulls were Beseech. Calibrate only
            -- the next cycle; keep the original alert and follower.
            anonymousStart="beseech", startGap={43,44.3},
            hit = { school = 1, need = 7, dedupe = 10.0, key = "gruesome", gap = { 13.7, 25.0 } },
        },
        mechs = {
            { key = "beseech", spell = 1315307, preCue={TANK="horrorSoon",DAMAGER="horrorSoon"}, onCue={TANK="horrorSoon",DAMAGER="horrorSoon"}, zh = "祈求迷雾", en = "Beseech the Mists", kind = "cycle", first = { 29.2, 31.3 }, gap = { 43.6, 43.7 },
              bar = true, text = true, sound = true, sev = 2, say = { TANK = "mobsoon", DAMAGER = "mobsoon", HEALER = "aesoon" }, src = FIT, n = 17,
              act = { TANK = T("首领远离恐魔", "Keep the boss away from the Horror"), HEALER = T("持续团伤", "Steady damage during adds"), DAMAGER = T("准备转火恐魔", "Get ready to fight the Horror") },
              follow = {
                  -- guess: follows beseech
                  { key = "fog", spell = 1289927, zh = "复苏之雾", en = "Revitalizing Mist", off = { 3.0, 5.0 },
                    bar = false, text = true, sound = false, sev = 2, lead = 25, role = { TANK = true }, src = COV, n = 14, guess = true,      -- 1.6.5: the mist does not come every time: text only
                    act = { TANK = T("首领远离恐魔", "Keep the boss away from the Horror") } },
              } },
            { key = "mournful", spell = 1306438, zh = "悲哀之击", en = "Mournful Blow", kind = "cycle", first = { 35.0, 37.0 }, gap = { 35.1, 35.2 },
              bar = true, text = true, sound = true, sev = 2, role = { TANK = true, HEALER = true }, say = { TANK = "pushbackincoming" }, src = FIT, n = 17,
              act = { TANK = T("防击退，接怪", "Brace knockback, prep add pickup"), HEALER = T("抬满坦克", "Top tank") } },
            { key = "gruesome", spell = 1271848, zh = "阴森哀嚎", en = "Gruesome Wail", kind = "list", times = { { 15.6, 20.3 }, { 33.9, 57.7 }, { 49.8, 92.1 }, { 69.2, 110.1 }, { 88.6, 128.3 }, { 106.7, 159.0 }, { 126.7, 197.7 }, { 147.8, 187.7 }, { 164.8, 193.2 }, { 185.4, 195.3 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, role = { HEALER = true }, voice = "aesoon", src = TAIL, n = 14, guess = true,
              act = { HEALER = T("抬满全团", "Top raid") } },
        },
    }
end)

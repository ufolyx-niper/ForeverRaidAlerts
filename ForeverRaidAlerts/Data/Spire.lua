local _, ns = ...
-- 1.6.1 Upper Blackrock Spire (map 229, shared with Lower Blackrock Spire). Five encounters: the bosses 3068 and 3069 are listed in the
-- five-man group and carry a recognition rule (Recog.lua); 3063 only records the duration of Gyth's Breath of Fire; 3062 and 3070 have
-- no rule at all (the recorder and the research capture run there, nothing else). All of it is untested in a real fight: the value
-- of this version is the recording and the comparison, not the prompts. No briefing cards, no spell id entries (readability of spell
-- ids in a five-man is not assumed).
-- Numbers: the two combat logs of 2026-11-27 and 11-28 (证据/调查/识别数值-1.6.1.md, tools/recog_fit.py computes them and --check
-- compares them with this file). "Measured" values are ranges of the logs; "engineering" values have a margin to them.
local MAP = 229

-- 3069 General Drakkisath. Flamestrike is the only hostile cast of the fight: a prompt at the cast start. Thunderclap is the only nature
-- damage source on the group: a prompt when a group member takes nature damage.
ns.Boss({
    id = 3069, map = MAP, zh = "达基萨斯将军", en = "General Drakkisath", dungeon = true, spells = {},
    recog = {
        castDur = { 2.4, 2.6 },            -- measured 2.49 to 2.52 s (Flamestrike cast time; recorded as dur_ok or dur_off)
        castDedupe = 5.0,                  -- engineering: a cast start within this of the last counted one is the same cast
        natureSchool = 8,                  -- damage type of nature in UNIT_COMBAT
        hitDedupe = 5.0,                   -- engineering: nature damage on a member within this of the last counted one is the same Thunderclap
        minDur = 0.5,
    },
    mechs = {
        { key = "flamestrike", spell = 16419, zh = "烈焰风暴", en = "Flamestrike", kind = "live",
          text = true, sound = true, sev = 2, voice = "watchstep" },
        { key = "thunderclap", spell = 15588, zh = "雷霆一击", en = "Thunderclap", kind = "live",
          text = true, sound = true, sev = 2, voice = "aesoon" },
    },
})

-- 3068 The Beast. Fireball is the only hostile cast of the fight: when it starts, the next one is planned 9.6 to 14.6 s later (the
-- opening list covers the first one, 8.0 to 13.2 s). It is never a prompt. Flamebreak is a prompt when two or more group members take
-- fire damage in one frame.
ns.Boss({
    id = 3068, map = MAP, zh = "比斯巨兽", en = "The Beast", dungeon = true, spells = {},
    recog = {
        drives = { "fireball" },
        castDur = { 2.9, 3.1 },            -- measured 2.99 to 3.02 s (Fireball cast time)
        fireballNext = { 9.6, 14.6 },      -- measured: start to start of two counted Fireballs 9.65 to 14.58
        castDedupe = 5.0,                  -- engineering: a start within this of the last counted one is a repeat (a cancelled cast is read again 3.6 s later)
        fireSchool = 4,                    -- damage type of fire in UNIT_COMBAT
        burstNeed = 2, burstDedupe = 3.0,  -- engineering: members hit by fire damage in one frame, and the prompt dedupe
        minDur = 0.5,
    },
    mechs = {
        { key = "fireball", spell = 16788, zh = "火球术", en = "Fireball", kind = "list",
          times = { { 8.0, 13.2 } }, bar = true, text = true, sound = false, sev = 1 },
        { key = "burst", spell = 16785, zh = "火焰突变", en = "Flamebreak", kind = "live",
          text = true, sound = true, sev = 2, voice = "scatter" },
    },
})

-- 3063 Warchief Rend Blackhand (the encounter is Gyth's): Breath of Fire is recorded only, nothing is planned or shown.
ns.Boss({
    id = 3063, map = MAP, zh = "大酋长雷德·黑手", en = "Warchief Rend Blackhand", dungeon = true, hidden = true, spells = {},
    recog = {
        castDur = { 1.95, 2.08 },          -- measured 2.00 to 2.02 s (Breath of Fire cast time)
        minDur = 0.5,
    },
})

-- 3062 and 3070: no rule, record and capture only.
ns.Boss({ id = 3062, map = MAP, zh = "烈焰卫士艾博希尔", en = "Pyroguard Emberseer", dungeon = true, hidden = true, spells = {} })
ns.Boss({ id = 3070, map = MAP, zh = "瓦塔拉克公爵", en = "Lord Valthalak", dungeon = true, hidden = true, spells = {} })

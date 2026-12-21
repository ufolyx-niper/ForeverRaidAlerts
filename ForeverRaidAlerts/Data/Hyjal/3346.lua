local _, ns = ...
ns.DefineBoss(3346, function(lib)
    local function T(zh, en) return { zh = zh, en = en } end
    local FIT = "时间表重算-1.3.4.md"
    local TAIL = "尾项窗口-1.6.5.json"
    local COV = "海加尔窗口-1.6.4.json"
    local MAP = 2981

    -- 3346 Kathris the Haunted. The opening casts are lists; Shriek is replanned after the soul bind is recognised. The Soul Tether itself is
    -- recognised from the shape of its events (pattern), not predicted: the "tether" event shows text, voice and a 30 s bar, followed by souls and plague.
    -- shadow: what is only written to the recording (the first Haunt after the channel, 0.6 to 9.6 s after it ends).
    local boss = {
        raidList={ids={1269555,1286298,1286299}, possible={isFromPlayerOrPlayerPet=false,maxDuration=5.1}},
        -- Local casts and sources, 2026-12-11 to 17. Public signals only.
        ticks={spell=1269872,npc=250077,remaining={4/5,3/5,2/5,1/5}},
        id = 3346, map = MAP, zh = "鬼影缠身的卡斯里斯", en = "Kathris the Haunted",
        milestones = {
            [1] = { npc = 250077, solo = true, { 30, "tether", T("灵魂束缚", "Soul Tether"), DAMAGER = T("准备打灵魂", "Souls inbound") },
                { 20, "tether", T("灵魂束缚", "Soul Tether"), DAMAGER = T("准备打灵魂", "Souls inbound") },
                { 10, "tether", T("灵魂束缚", "Soul Tether"), DAMAGER = T("准备打灵魂", "Souls inbound") } },
        },
        roster = { { zh = "卡斯里斯", en = "Kathris" } },
        lateRecog = true,
        pattern = { expire = 3.5, lock = 20, cancelAt = "hauntAt", key = "tether", yell = { -0.3, 0.6 }, channelAt = { 2.7, 3.3 } },
        -- 1.6.3: Haunt (a 1.5 s cast that turns into a channel) and Soul Tether (a 3.0 s cast that turns into a channel) are told apart by how old the
        -- cast is when the channel starts (证据/调查/识别数值-1.6.3.md, tools/recog_fit.py --check). Haunt: a prompt now and the next Haunt is planned;
        -- Soul Tether: the next Haunt is planned (the tether itself is shown by the shape recognition above).
        recog = {
            drives = { "haunt", "shriek", "bolt", "mind", "nexttether" },
            nextAfter = { 43.6, 81.6 },       -- Soul Tether start to the next one (28 public gaps); the first one is the table of nexttether
            hauntAt = { 1.35, 1.70 },          -- age of the cast at the channel start: Haunt (measured 1.49 to 1.55 s)
            tetherAt = { 2.70, 3.30 },         -- Soul Tether (measured 3.00 to 3.03 s); older than this: channel_off, the candidate is dropped
            hauntNext = { 26.6, 34.0 },        -- Haunt start to the next Haunt start while no Soul Tether is between
            tetherNext = { 33.6, 42.6 },       -- Soul Tether start to the next Haunt start
            hauntDedupe = 5.0, tetherDedupe = 20.0,      -- engineering: the same channel arriving on another unit token
            -- 1.6.4: Shriek after a Soul Tether: cast start of the tether to the window of each of the next four Shrieks (public range of each round,
            -- overlaps cut at the middle of the overlap)
            -- 1.6.5: the rounds of every Tether period (cast start of the tether + offset): the public range of each round over all periods, not cut
            -- (the overlap is cut only when the list is shown); a round seen in fewer than three fights is marked true. Shrouding Bolt after Haunt: the
            -- first bolt that is still to come is corrected from the start of the Haunt (public range, 47 bolts).
            tetherRounds = { haunt = { { 33.6, 42.6 }, { 60.6, 71.6 } },
                             shriek = { { 32.9, 45.0 }, { 43.7, 58.3 }, { 52.1, 72.2 }, { 64.6, 73.0, true } },
                             bolt = { { 32.9, 52.2, false, 0.97 }, { 49.7, 74.1, false, 0.65 }, { 69.2, 69.3, true, 0.25 } },
                             mind = { { 32.9, 55.9 } } },
            boltAfterHaunt = { 6.8, 20.6 },
            maxWidth = 9.0,
        },
        brief = {
            TANK = {
                T("开战前把首领拉到房间边缘，她传送到中央时离团队远。", "Before the pull, drag the boss to the edge of the room so that she is far from the raid when she teleports to the middle."),
                T("笼罩之箭读条 1.5 秒，读条时开减伤；叠层后换坦与否按团队约定。", "Shrouding Bolt is a 1.5 second cast. Use a defensive cooldown during it. Whether to swap tanks on stacks follows the raid's agreement."),
                T("被恐惧时首领会冲进人群，主坦先找牧师套防恐惧结界。", "When feared the boss runs into the group. The main tank first asks a priest for Fear Ward."),
            },
            HEALER = {
                T("尖啸必须有人打断，不断则全团沉默 6 秒，治疗也无法施法。", "Someone must interrupt Shriek. Otherwise the whole raid is silenced for 6 seconds and healers cannot cast."),
                T("每次灵魂束缚结束前准备团队冷却，灵魂到达首领会叠疾病，最多 10 层。", "Prepare raid cooldowns before each Soul Tether ends. Souls that reach the boss stack Malady, up to 10 stacks."),
                T("鬼影缠身与疾病重叠时最危险，提前开群疗。", "Haunt overlapping with Malady is the most dangerous. Use group healing in advance."),
            },
            DAMAGER = {
                T("灵魂出现后立刻转火，优先打最靠近首领的灵魂。", "Switch to the souls as soon as they appear. Hit the ones closest to the boss first."),
                T("点到夺魂，朝同一方向分开跑出去，不要叠水池。", "If marked by Soul Rip, run out in the same direction as the others, spread apart, and do not stack the pools."),
                T("可打断的人排好轮次，每次尖啸都打断；可解诅咒的人解受折磨的心智。", "Interrupters set a rotation and interrupt every Shriek. Players who can remove curses remove Tortured Mind."),
            },
        },
        mechs = {
            { key = "bolt", spell = 1269404, zh = "笼罩之箭", en = "Shrouding Bolt", kind = "list", times = { { 4.4, 5.8 }, { 27.7, 37.6 } },
              bar = true, text = true, sound = true, sev = 2, role = { TANK = true, HEALER = true }, say = { TANK = "slamincoming" }, src = FIT, n = 20,
              act = { TANK = T("开减伤", "Use a defensive"), HEALER = T("抬满坦克", "Top up the tank") } },
            -- round 4 added by hand (before the first tether); widened to 36.0 to 44.8 s because two local casts (36.1 and 44.6 s) lay outside 36.3 to 41.3
            { key = "shriek", spell = 1269546, zh = "尖啸", en = "Shriek", kind = "list", times = { { 6.6, 8.2 }, { 14.3, 19.1 }, { 27.1, 34.8 }, { 36.0, 44.8 } },
              bar = true, text = true, sound = true, sev = 2, voice = "kickcast", src = FIT, n = 20,
              act = { HEALER = T("准备群疗", "Get ready for group heals"), ALL = T("看到尖啸读条就打断", "Interrupt Shriek when the cast starts") } },
            -- keep
            { key = "haunt", spell = 1269872, zh = "鬼影缠身", en = "Haunt", kind = "list", times = { { 20.3, 26.4 } },
              bar = true, text = false, sound = false, sev = 2, src = FIT, n = 20 },
            -- guess: public first events 15.4 to 33.7 s
            { key = "mind", spell = 1289435, zh = "受折磨的心智", en = "Tortured Mind", kind = "list", times = { { 15.4, 33.7 } },
              bar = true, text = true, sound = false, sev = 2, lead = 25, role = { HEALER = true }, src = COV, n = 14, guess = true,
              act = { HEALER = T("准备解除诅咒", "Get ready to remove curses") } },
            { key = "hauntnow", spell = 1269872, zh = "鬼影缠身", en = "Haunt", kind = "live",
              text = true, sound = true, sev = 2, voice = "aesoon", src = COV, n = 14,
              act = { ALL = T("全团受伤，抬血", "Raid damage, heal the raid") } },
            -- the Shattered Souls appear 8.0 to 8.1 s after the cast starts; the shape is recognised 2.7 to 3.3 s after it (证据/机制表/3346.md)
            { key = "tether", spell = 1270498, zh = "灵魂束缚", en = "Soul Tether", kind = "event", dur = 30.0,
              bar = true, text = true, sound = true, sev = 3, voice = "ghostsoon",
              src = FIT, n = 11,
              act = { ALL = T("灵魂即将出现", "The souls are about to appear") },
              follow = {
                  { key = "souls", zh = "破碎之魂", en = "Shattered Souls", off = { 4.7, 5.4 },
                    bar = true, text = true, sound = true, sev = 3, say = { TANK = "killspirit", DAMAGER = "killspirit" }, src = FIT, n = 11,
                    act = { ALL = T("转火破碎之魂", "Switch to the Shattered Souls"), DAMAGER = T("转火灵魂，阻止首领吸收", "Kill the souls so the boss cannot absorb them") } },
                  -- follows the soul tether recognition, same time as the souls
                  -- 1.6.5: the Malady (the shattered souls reach the boss) comes 17.7 to 34.5 s after the cast starts; the event runs about 3.0 s after the start
                  { key = "plague", spell = 1270427, ownName = true, zh = "疾病风险", en = "Malady risk", off = { 14.7, 31.5 },
                    bar = true, text = true, sound = true, sev = 3, lead = 25, say = { TANK = "killspirit", DAMAGER = "killspirit", HEALER = "aesoon" }, src = COV, n = 14, guess = true,
                    -- for every role: in the three fights of 2026-12-15 most deaths came 1 to 5 s after the souls reached the boss
                    act = { TANK = T("灵魂将到首领，留减伤", "Souls are reaching the boss, save defensives"), HEALER = T("灵魂爆炸叠疾病，留减伤", "Souls stack disease, save defensives"), DAMAGER = T("立刻击杀剩余灵魂", "Kill the remaining souls now") } },
              },
              shadow = { { key = "haunt2", spell = 1269872, off = { 0.6, 9.6 } } } },
            -- 1.6.5: the next Soul Tether (planned by the recognition of one; bar and text, no voice)
            { key = "nexttether", spell = 1270498, ownName = true, zh = "下一次灵魂束缚", en = "Next Soul Tether", kind = "list", times = { { 34.2, 51.1 } },
              stage = "marker", bar = false, text = true, sound = false, sev = 1, lead = 25, src = TAIL, n = 14,
              act = { ALL = T("灵魂束缚即将到来", "Soul Tether is coming") } },
        },
    }
    local EPS, JOIN_WINDOW, STOP_GRACE, bossLevel, counts = lib.EPS, lib.JOIN_WINDOW, lib.STOP_GRACE, lib.bossLevel, lib.counts
    local emit, note, qAdvance, qAppend, qClear = lib.emit, lib.note, lib.qAdvance, lib.qAppend, lib.qClear
    local qRefine, row = lib.qRefine, lib.row

    -- 3346 Kathris the Haunted (1.6.3). Haunt (a 1.5 s cast) and Soul Tether (a 3.0 s cast) both turn into a channel. A boss level hostile
    -- unit's cast start is the candidate; the age of the candidate when CHANNEL_START arrives names the cast. Only event types, hostile,
    -- level and GetTime are read. All numbers are in boss.recog.
    --   age < hauntAt[1]            channel_early;<age>: the candidate stays (a channel of another ability, or an early start)
    --   hauntAt                     Haunt: the prompt "hauntnow" now, the next Haunt is rolled on (advance), the first Shrouding Bolt that is
    --                               still to come is corrected from this Haunt (refine, nothing new is made)
    --   hauntAt[2] < age < tetherAt[1]   stays, nothing written
    --   tetherAt                    Soul Tether: 1.6.5 every Tether starts a period: the haunt, shriek, bolt and mind of the period before are
    --                               cleared (whether or not the shape recognition is on), and the rounds of the new period are added by offset
    --                               (rc.tetherRounds, the public range of each round of every Tether period, not cut)
    --   age > tetherAt[2]           channel_off;<age>, the candidate is dropped
    -- STOP, SUCCEEDED and INTERRUPTED drop the candidate; CHANNEL_STOP is not one of them (a channel that ends is not the end of a cast).
    -- A START with a candidate younger than JOIN_WINDOW is the same cast on another token; a later one replaces the candidate.

    local R3346 = { name = "3346", trial = "recast" }
    local mod3346 = {}
    local KEYS3346 = { "haunt", "shriek", "bolt", "mind", "nexttether" }

    function mod3346.init(r) r.s = { c = nil, lastHaunt = nil, lastTether = nil, tethers = 0 } end

    function mod3346.cast(r, short, unit, guid, hostile, level)
        local rc, st = r.rc, r.s
        if short ~= "START" and short ~= "CHANNEL_START" and short ~= "STOP" and short ~= "SUCCEEDED" and short ~= "INTERRUPTED" then return end
        if not bossLevel(r, short, hostile, level) then return end
        local now = GetTime()
        if short == "START" then
            if st.c and (now - st.c.t < JOIN_WINDOW or (st.c.units[unit] and now - st.c.t < rc.tetherAt[2])) then      -- the same cast (see REPEAT_MAX)
                -- the repeat arrives on every token the unit has: the first of them is the alternative
                if now - st.c.t >= STOP_GRACE and not (st.c.alt and now - st.c.alt.t < JOIN_WINDOW) then st.c.alt = { t = now, s = ns.Now(), units = st.c.units } end
                st.c.units[unit] = true
                return
            end
            st.c = { t = now, s = ns.Now(), units = { [unit] = true } }
        elseif short == "CHANNEL_START" then
            local c = st.c
            if not c then return end
            local age = now - c.t
            local function fits(a) return (a >= rc.hauntAt[1] - EPS and a <= rc.hauntAt[2] + EPS) or (a >= rc.tetherAt[1] - EPS and a <= rc.tetherAt[2] + EPS) end
            if c.alt and not fits(age) and fits(now - c.alt.t) then st.c = c.alt; c = st.c; age = now - c.t end      -- the first start belongs to a cast that was given up
            if age < rc.hauntAt[1] - EPS then
                note(r, R3346, "haunt", string.format("channel_early;%.2f", age), c.s)
            elseif age <= rc.hauntAt[2] + EPS then
                st.c = nil
                if counts(st, "lastHaunt", c.s, rc.hauntDedupe) then
                    emit(r, R3346, "hauntnow", "haunt", nil, "live", c.s)
                    qAdvance(r, R3346, "haunt", "haunt", c.s, rc.hauntNext, { free = true, maxFirst = rc.maxWidth, maxW = rc.maxWidth })
                    local b = rc.boltAfterHaunt
                    if b then qRefine(r, R3346, "bolt", "haunt", nil, c.s + b[1], c.s + b[2], c.s) end
                end
            elseif age < rc.tetherAt[1] - EPS then
                return
            elseif age <= rc.tetherAt[2] + EPS then
                st.c = nil
                if counts(st, "lastTether", c.s, rc.tetherDedupe) then
                    st.tethers = st.tethers + 1
                    -- 1.6.5: the cast is registered first; when the shape did not confirm it the event runs from here (only with the shape switch and
                    -- this one on: with the shape off nothing is triggered from here, with this one off only the rows are written)
                    if ns.CastClaim(c.t) and ns.TrialOn("pattern") and ns.TrialOn("recast") then
                        row(r, "tether_event", "3346", string.format("%.3f", c.s))
                        pcall(ns.TimelineEvent, r.boss, "tether")
                    end
                    local ph = "t" .. st.tethers
                    for _, k in ipairs(KEYS3346) do qClear(r, R3346, k, "tether", c.s) end
                    for _, k in ipairs(KEYS3346) do
                        local offs = rc.tetherRounds[k]
                        if offs then qAppend(r, R3346, k, "tether", ph, c.s, offs) end
                    end
                    -- the next Soul Tether: 43.6 to 81.6 s after this one (the first one of the fight is the fixed table of the key)
                    qAppend(r, R3346, "nexttether", "tether", ph, c.s, { rc.nextAfter })
                end
            else
                st.c = nil
                note(r, R3346, "haunt", string.format("channel_off;%.2f", age), c.s)
            end
        else
            st.c = nil
        end
    end
    return boss, mod3346
end)

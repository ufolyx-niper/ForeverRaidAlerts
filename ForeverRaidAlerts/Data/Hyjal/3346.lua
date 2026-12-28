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
        -- Local casts and sources, 2026-12-11 to 17. Public signals only.
        ticks={spell=1269872,npc=250077,remaining={4/5,3/5,2/5,1/5}},
        castSource={main=250077},
        teamRoute="team",
        raidList={ids={1269555,1286298,1286299,1289435}, possible={isFromPlayerOrPlayerPet=false,maxDuration=5.1}},
        id = 3346, map = MAP, zh = "鬼影缠身的卡斯里斯", en = "Kathris the Haunted",
        milestones = {
            [1] = { npc = 250077, solo = true, { 30, "tether", T("灵魂束缚", "Soul Tether"), DAMAGER = T("准备打灵魂", "Souls inbound") },
                { 20, "tether", T("灵魂束缚", "Soul Tether"), DAMAGER = T("准备打灵魂", "Souls inbound") },
                { 10, "tether", T("灵魂束缚", "Soul Tether"), DAMAGER = T("准备打灵魂", "Souls inbound") } },
        },
        roster = { { zh = "卡斯里斯", en = "Kathris" } },
        lateRecog = true,
        pattern = { spell=1270498, expire = 3.5, lock = 20, cancelAt = "hauntAt", key = "tether", yell = { -0.3, 0.6 }, channelAt = { 2.7, 3.3 } },
        -- 1.6.3: Haunt (a 1.5 s cast that turns into a channel) and Soul Tether (a 3.0 s cast that turns into a channel) are told apart by how old the
        -- cast is when the channel starts (证据/调查/识别数值-1.6.3.md, tools/recog_fit.py --check). Haunt: a prompt now and the next Haunt is planned;
        -- Soul Tether: the next Haunt is planned (the tether itself is shown by the shape recognition above).
        recog = {
            -- Sampling only. The two clocks share a cast. Neither confirms a kick.
            compareClocks = { key="shriek", npc=250077, source=1270498, target=1269546,
                start=33, channel=30, jitter=0.18, scan={28,46}, exclude={[1269404]=true,[1269872]=true} },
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
                             shriek = { { 32.9, 45.0 }, { 43.7, 58.3 }, { 52.1, 72.2 }, { 64.6, 73.0, true, barOnly=true } },
                             bolt = { { 32.9, 52.2, false, 0.97 }, { 49.7, 74.1, false, 0.65 }, { 69.2, 69.3, true, 0.25 } },
                             mind = { { 32.9, 55.9 } } },
            boltAfterHaunt = { 6.8, 20.6 },
            maxWidth = 9.0,
        },
        mechs = {
            { key = "bolt", spell = 1269404, zh = "笼罩之箭", en = "Shrouding Bolt", kind = "list", times = { { 4.4, 5.8 }, { 27.7, 37.6 } },
              bar = true, text = true, sound = true, sev = 2, role = { TANK = true, HEALER = true }, say = { TANK = "slamincoming" }, src = FIT, n = 20,
              act = { TANK = T("开减伤", "Use defensive"), HEALER = T("抬满坦克", "Top tank") } },
            -- round 4 added by hand (before the first tether); widened to 36.0 to 44.8 s because two local casts (36.1 and 44.6 s) lay outside 36.3 to 41.3
            { key = "shriek", spell = 1269546, zh = "尖啸", en = "Shriek", kind = "list", times = { { 6.6, 8.2 }, { 14.3, 19.1 }, { 27.1, 34.8 }, { 36.0, 44.8 } },
              bar = true, text = true, sound = true, sev = 2, castOnly = true, voice = "kickcast", src = FIT, n = 20,
              act = { HEALER = T("准备群疗", "Prep raid heals"), ALL = T("见读条再打断", "Kick on cast") } },
            -- keep
            { key = "haunt", spell = 1269872, zh = "鬼影缠身", en = "Haunt", kind = "list", times = { { 20.3, 26.4 } },
              bar = true, text = false, sound = false, sev = 2, src = FIT, n = 20 },
            -- guess: public first events 15.4 to 33.7 s
            { key = "mind", spell = 1289435, zh = "受折磨的心智", en = "Tortured Mind", kind = "list", times = { { 15.4, 33.7 } },
              bar = true, text = true, sound = false, sev = 2, lead = 25, role = { HEALER = true }, src = COV, n = 14, guess = true,
              act = { HEALER = T("准备解咒", "Prep decurse") } },
            { key = "hauntnow", spell = 1269872, zh = "鬼影缠身", en = "Haunt", kind = "live",
              text = true, sound = true, sev = 2, voice = "aesoon", src = COV, n = 14,
              act = { ALL = T("群疗", "Heal raid") } },
            -- the Shattered Souls appear 8.0 to 8.1 s after the cast starts; the shape is recognised 2.7 to 3.3 s after it (证据/机制表/3346.md)
            { key = "tether", voiceDelay = 1.3, spell = 1270498, zh = "灵魂束缚", en = "Soul Tether", kind = "event", dur = 30.0,
              bar = true, text = true, sound = true, sev = 3, voice = "ghostsoon",
              src = FIT, n = 11,
              act = { ALL = T("准备灵魂", "Souls soon") },
              follow = {
                  { key = "souls", zh = "破碎之魂", en = "Shattered Souls", off = { 4.7, 5.4 },
                    bar = true, text = true, sound = true, sev = 3, say = { TANK = "killspirit", DAMAGER = "killspirit" }, src = FIT, n = 11,
                    act = { ALL = T("打灵魂", "Kill souls"), DAMAGER = T("打灵魂", "Kill souls") } },
                  -- follows the soul tether recognition, same time as the souls
                  -- 1.6.5: the Malady (the shattered souls reach the boss) comes 17.7 to 34.5 s after the cast starts; the event runs about 3.0 s after the start
                  { key = "plague", spell = 1270427, ownName = true, zh = "疾病风险", en = "Malady risk", off = { 14.7, 31.5 },
                    bar = true, text = true, sound = true, sev = 3, lead = 25, say = { TANK = "killspirit", DAMAGER = "killspirit", HEALER = "aesoon" }, src = COV, n = 14, guess = true,
                    -- for every role: in the three fights of 2026-12-15 most deaths came 1 to 5 s after the souls reached the boss
                    act = { TANK = T("留减伤", "Souls reaching boss, save defensives"), HEALER = T("留减伤防爆炸", "Souls stack disease, save defensives"), DAMAGER = T("清掉灵魂", "Kill remaining souls now") } },
              },
              shadow = { { key = "haunt2", spell = 1269872, off = { 0.6, 9.6 } } } },
            -- 1.6.5: the next Soul Tether (planned by the recognition of one; bar and text, no voice)
            { key = "nexttether", spell = 1270498, ownName = true, zh = "下一次灵魂束缚", en = "Next Soul Tether", kind = "list", times = { { 34.2, 51.1 } },
              stage = "marker", bar = false, text = true, sound = false, sev = 1, lead = 25, src = TAIL, n = 14,
              act = { ALL = T("准备灵魂", "Soul Tether soon") } },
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
    -- A matched success in a named band can precede the channel. It cannot
    -- extend the band or displace the next cast.
    -- A START with a candidate younger than JOIN_WINDOW is the same cast on another token; a later one replaces the candidate.

    local R3346 = { name = "3346", trial = "recast" }
    local mod3346 = {}
    local KEYS3346 = { "haunt", "shriek", "bolt", "mind", "nexttether" }

    function mod3346.init(r) r.s = { c = nil, lastHaunt = nil, lastTether = nil, tethers = 0 } end

    -- The cast cue has its own identity. It never claims a Tether or
    -- Haunt candidate. Bar ids are local to a unit, GUIDs can span aliases.
    local function finishShriek(r,u,g,spell,bar)
        local c=r.s.shriek
        if not c or c.ended or spell==false or spell and spell~=boss.byKey.shriek.spell then return end
        if lib.sameCast(c,g,bar,u) then
            c.ended=true
            ns.WithdrawForecast(c)
        end
    end

    local function startShriek(r,u,g,bar)
        if not lib.studyToken(u) or lib.query(UnitIsPlayer,u)~=false then return end
        local npc=lib.query(ns.PublicCreature,u)
        if npc and npc~=boss.castSource.main then return end
        local now=ns.Now()
        local prior=r.s.shriek
        if prior and (now-prior.at<2 or g and prior.guid==g) then
            if not prior.ended and now-prior.at<JOIN_WINDOW and lib.sameCast(prior,g,bar,u)~=false then
                prior.guid=prior.guid or g
                if bar then prior.bars[u]=bar end
            end
            return
        end
        local c={at=now,guid=g,bars={[u]=bar}}
        r.s.shriek=c
        if not ns.TrialOn("recast") then note(r,R3346,"shriek","public",now);return end
        ns.Rec("rule","public","shriek","confirmed")
        ns.TimelineCastOnly(boss,"shriek",now,c,2)
    end

    function mod3346.tokenGone(r,unit)
        if r.s.shriek then r.s.shriek.bars[unit]=nil end
        pcall(lib.dropStudy,r,unit)
        lib.candGone(r,unit)
    end
    function mod3346.failure(r,unit,guid,spell,bar)
        finishShriek(r,unit,guid,spell,bar)
        local c=r.s.c
        if c and c.finished and c.units[unit] and lib.sameCast(c,guid,bar)~=false then r.s.c=nil end
    end
    function mod3346.cast(r, short, unit, guid, hostile, level, spell, bar)
        local rc, st = r.rc, r.s
        if short=="INTERRUPTED" or short=="STOP" or short=="SUCCEEDED" then
            finishShriek(r,unit,guid,spell,bar)
        end
        if short=="INTERRUPTED" then pcall(lib.dropStudy,r,unit,guid) end
        if short ~= "START" and short ~= "CHANNEL_START" and short ~= "STOP" and short ~= "SUCCEEDED" and short ~= "INTERRUPTED" then return end
        if not bossLevel(r, short, hostile, level) then return end
        local now = GetTime()
        if short == "START" then
            if spell==boss.byKey.shriek.spell then startShriek(r,unit,guid,bar) end
            if st.c and not st.c.finished and (now - st.c.t < JOIN_WINDOW or (st.c.units[unit] and now - st.c.t < rc.tetherAt[2])) then      -- the same cast (see REPEAT_MAX)
                -- the repeat arrives on every token the unit has: the first of them is the alternative
                if now - st.c.t >= STOP_GRACE and not (st.c.alt and now - st.c.alt.t < JOIN_WINDOW) then
                    st.c.alt = { t = now, s = ns.Now(), units = st.c.units, spell=spell }
                    pcall(lib.clockStart,r,st.c.alt,unit,guid,spell)
                end
                st.c.units[unit] = true
                return
            end
            st.c = { t = now, s = ns.Now(), units = { [unit] = true }, guid=guid, spell=spell,bar=bar }
            pcall(lib.clockStart,r,st.c,unit,guid,spell)
        elseif short == "CHANNEL_START" then
            local kept=st.c
            if spell==false or kept and kept.spell==false then return end
            if kept and kept.finished then
                if not lib.within(now-kept.t,kept.finished) then st.c=nil;return end
                if not kept.units[unit] or not lib.studySource(unit,rc.compareClocks)
                    or spell and spell~=kept.expected then return end
            end
            local c, age = lib.channelAge(st, now, rc.hauntAt, rc.tetherAt)
            if c and c.spell==false then return end
            if not c then
                if r.awaitChannel then pcall(lib.clockChannel,r,nil,unit,guid,spell) end
                return
            end
            if age < rc.hauntAt[1] - EPS then
                note(r, R3346, "haunt", string.format("channel_early;%.2f", age), c.s)
            elseif age <= rc.hauntAt[2] + EPS then
                if (c.spell and c.spell~=boss.ticks.spell) or (spell and spell~=boss.ticks.spell) then return end
                st.c = nil
                if counts(st, "lastHaunt", c.s, rc.hauntDedupe) then
                    local ticks=r.boss.ticks
                    if ns.RecognizedTicks and ns.TrialOn("recast") and c.units[unit] and (not c.spell or c.spell==ticks.spell)
                        and (not spell or spell==ticks.spell) and lib.studySource(unit,ticks) then
                        pcall(ns.RecognizedTicks,unit,guid,ticks.spell)
                    end
                    emit(r, R3346, "hauntnow", "haunt", nil, "live", c.s)
                    qAdvance(r, R3346, "haunt", "haunt", c.s, rc.hauntNext, { free = true, maxFirst = rc.maxWidth, maxW = rc.maxWidth })
                    local b = rc.boltAfterHaunt
                    if b then qRefine(r, R3346, "bolt", "haunt", nil, c.s + b[1], c.s + b[2], c.s) end
                end
            elseif age < rc.tetherAt[1] - EPS then
                return
            elseif age <= rc.tetherAt[2] + EPS then
                if (c.spell and c.spell~=rc.compareClocks.source) or (spell and spell~=rc.compareClocks.source) then return end
                st.c = nil
                if counts(st, "lastTether", c.s, rc.tetherDedupe) then
                    st.tethers = st.tethers + 1
                    pcall(lib.clockChannel,r,c,unit,guid,spell)
                    -- 1.6.5: the cast is registered first; when the shape did not confirm it the event runs from here (only with the shape switch and
                    -- this one on: with the shape off nothing is triggered from here, with this one off only the rows are written)
                    if ns.CastClaim(c.t) and ns.TrialOn("pattern") and ns.TrialOn("recast") then
                        row(r, "tether_event", "3346", string.format("%.3f", c.s))
                        ns.Checked("recogError","tether",ns.TimelineEvent, r.boss, "tether", "recast")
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
        elseif st.c and st.c.units[unit] then
            local c=st.c
            if lib.sameCast(c,guid,bar)==false then return end
            local band=lib.within(now-c.t,rc.hauntAt) and rc.hauntAt or lib.within(now-c.t,rc.tetherAt) and rc.tetherAt
            if short=="SUCCEEDED" and band and lib.studySource(unit,rc.compareClocks) then
                local id=band==rc.hauntAt and boss.ticks.spell or rc.compareClocks.source
                if (spell and spell~=id) or (c.spell and c.spell~=id) then st.c=nil;return end
                c.finished,c.expected=band,id
            elseif short~="STOP" or not c.finished then st.c=nil end
        end
    end
    return boss, mod3346
end)

local _, ns = ...
ns.DefineBoss(3491, function(lib)
    local function T(zh, en) return { zh = zh, en = en } end
    local WIN = "深穴窗口-1.6.6.json"
    local MAP = 3052

    -- 3491 Chillhowl
    local boss = {
        auditAuras={1311628,1300329,1305338},
        -- The only boss channel. Ten seconds is an estimate, never a new
        -- full-length timer when a late observation fails the anchor test.
        phaseEvidence={spell=1302882,channel=true,estimate=10},
        phaseTimers = {
            [1302882]={key="squall",npc=259867,event="CHANNEL_START",slot="ring",label="out",priority=4,danger=true},
        },
        teamRoute="separate",
        id = 3491, map = MAP, zh = "寒嚎", en = "Chillhowl",
        recog = {
            quietGuess = true,
            drives = { "squall", "smash", "snowlder", "rime", "stalagmite" },
            -- a 1.0 s cast of the boss that succeeds is Furious Smash when it starts 6.5 to 11 s after a squall start, otherwise Rime Slam (public
            -- fights: 0.85 to 1.18 s); Rime Slam rolls its table (advance). Rime Slam is never cast from the next squall to noCast seconds after it.
            bands = { cast1 = { 0.8, 1.25 } }, minDur = 0.5, smashAfter = { 6.5, 11.0 }, noCast = 11.0, rimeGap = { 9.0, 13.4 },
            -- a cast of the boss still running this long after its start is Snowlder Toss (1.45 to 1.58 s; every other cast ends by 1.18 s)
            snowAt = 1.25, snowDedupe = 8.0,
            -- the rounds after every squall (cast start of the squall + offset)
            rimeAfter = { { 11.0, 13.5 }, { 20.5, 24.4 }, { 29.7, 34.1 }, { 39.8, 46.3 } },
            stalagmiteAfter = { { 11.8, 13.5 }, { 20.6, 24.4 }, { 29.0, 35.4 }, { 37.6, 46.3 }, { 47.3, 50.0 } },
            squallGap = { 50.0, 51.2 },        -- measured: Frigid Squall start to the next start
            smashOff = { 6.5, 10.3 },       -- measured: Furious Smash cast start after the squall start (two of the fourth round came at 6.9 and 8.2 s)
            snowlderOff = { 17.7, 22.3 }, -- the first of snowlderAfter; kept for tools/recog_fit.py
            snowlderAfter = { { 17.7, 22.3 }, { 38.7, 46.0 } },
            visWindow = 15.0,                  -- engineering: the boss must have been seen casting this recently to trust a first squall start
            dedupe = 20, kMax = 3, slack = 1.0, maxWidth = 6.0,
        },
        mechs = {
            { key = "rime", spell = 1302623, zh = "白霜猛击", en = "Rime Slam", kind = "list",
              times = { { 8.1, 9.3 }, { 17.8, 20.3 }, { 27.1, 30.0 }, { 36.4, 52.4, true }, { 50.4, 62.1 }, { 60.1, 71.9 }, { 70.4, 82.8, true }, { 80.2, 102.3, true }, { 101.3, 112.9 }, { 111.0, 122.6 }, { 120.6, 134.8, true }, { 131.5, 153.0, true }, { 151.3, 162.8 }, { 160.5, 171.6 }, { 169.7, 179.5 }, { 179.9, 189.1, true }, { 207.2, 207.3, true }, { 216.9, 217.0, true } }, bar = true, text = true, sound = true, sev = 2, voice = "slamincoming",
              role = { TANK = true, HEALER = true },
              src = WIN, n = 24,
              act = { TANK = T("双坦平衡层数", "Keep tank stacks close"), HEALER = T("命中后抬坦", "Focus tank after hit") } },
            { key = "snowlder", spell = 1302770, zh = "雪球投掷", en = "Snowlder Toss", kind = "list",
              times = { { 15.0, 16.6 }, { 36.3, 59.3, true }, { 57.2, 82.4, true }, { 80.3, 110.3, true }, { 108.3, 132.2, true }, { 134.6, 161.4, true }, { 163.5, 180.6, true }, { 184.9, 186.7, true }, { 213.3, 213.4, true }, { 231.0, 242.0, true } }, bar = true, text = false, sound = false, sev = 1,
              src = WIN, n = 24,
              act = { ALL = T("点名跑，其余躲阴影", "Target out, others leave shadow") } },
            -- the name of the target is drawn by the game on the boss cast display ("ability -> target")
            { key = "snownow", spell = 1302770, zh = "雪球投掷", en = "Snowlder Toss", kind = "live",
              text = true, sound = true, sev = 2, voice = "watchstep", src = WIN, n = 24,
              act = { ALL = T("点名跑，其余躲阴影", "Target out, others leave shadow") } },
            { key = "stalagmite", spell = 1302987, zh = "石笋隆起", en = "Stalagmite Upheaval", kind = "list",
              times = { { 10.4, 13.1 }, { 19.2, 22.9 }, { 28.8, 43.3, true }, { 37.6, 53.0, true }, { 52.1, 62.7 }, { 60.6, 74.9, true }, { 70.3, 94.3, true }, { 80.0, 103.3, true }, { 94.0, 114.4, true }, { 109.0, 124.2, true }, { 118.7, 133.6, true }, { 128.4, 152.8, true }, { 136.9, 162.1, true }, { 151.4, 171.8, true }, { 161.2, 181.2, true }, { 170.8, 182.9, true }, { 183.0, 190.3, true }, { 208.4, 208.5, true }, { 214.0, 226.0, true }, { 226.0, 242.0, true } }, bar = true, text = false, sound = false, sev = 1,
              src = WIN, n = 24,
              act = { ALL = T("分散5码，远程8码", "Stay at least 5 yards apart, ranged 8") } },
            { key = "squall", onCue="avoidBoss", spell = 1302882, zh = "寒冷风暴", en = "Frigid Squall", kind = "list",
              times = { { 30.4, 45.5, true }, { 82.0, 96.6, true }, { 133.0, 147.7, true }, { 184.1, 195.2 } }, bar = true, text = true, sound = false, sev = 1,
              liveVoice = "runout",      -- played only when the squall is recognised (trial "recast"); sound = false keeps the prediction silent
              src = WIN, n = 24,
              act = { ALL = T("跑到20码外", "Run 20+ yards from boss") } },
            -- no voice of its own: the squall it ends has just said "run out"
            { key = "smash", spell = 1304936, zh = "暴怒打击", en = "Furious Smash", kind = "list",
              times = { { 41.1, 55.5, true }, { 92.1, 106.6, true }, { 143.0, 157.7, true }, { 191.0, 205.2, true } }, bar = true, text = true, sound = false, sev = 1,
              src = WIN, n = 23,
              act = { ALL = T("退到20码外，避开积雪", "Stay 20+ yards out, off Snowdrift") } },
        },
    }
    local EPS, REPLACE, after, bossLevel, candGone = lib.EPS, lib.REPLACE, lib.after, lib.bossLevel, lib.candGone
    local castStep, emit, isCastEvent, note, qAdvance = lib.castStep, lib.emit, lib.isCastEvent, lib.note, lib.qAdvance
    local qAppend, within = lib.qAppend, lib.within

    -- 3491 Chillhowl. Frigid Squall is the only channel of the boss: it is recognised at once (a prompt), and when its start can be trusted as an anchor every other
    -- table is counted from it. A cast that still runs after snowAt seconds is Snowlder Toss (a prompt).

    local R3491 = { name = "3491", trial = "recast", resumeAnchor = "squall" }
    local mod3491 = {}

    function mod3491.init(r)
        r.s = { c = nil, lastRecog = nil, unsure = nil, lastBossCast = nil, anchor = nil, nsq = 0, lastSnow = nil }
        -- 1.6.5: Rime Slam is never cast from the next Frigid Squall to noCast seconds after it (the zone is cut out of the whole table of the key)
        r.forbid.rime = function(rr)
            local st, rc = rr.s, rr.rc
            if st.anchor == nil then return nil end
            return { { st.anchor + rc.squallGap[1], st.anchor + rc.squallGap[2] + rc.noCast } }
        end
    end

    local function squall3491(r, t)
        local rc, st = r.rc, r.s
        emit(r, R3491, "squall", "channel", nil, "live", t)
        local g, why = rc.squallGap, nil
        if st.anchor == nil then
            -- the start may be a repeat sent while the channel runs: trust it only when the boss was seen casting just before
            if st.lastBossCast == nil or t - st.lastBossCast > rc.visWindow then why = "novis" end
        else
            why = "inconsistent"
            for k = 1, rc.kMax do if within(t - st.anchor, { g[1] * k - rc.slack, g[2] * k + rc.slack }) then why = nil; break end end
        end
        -- a start that cannot be trusted moves nothing: the tables that are there stay (1.6.6; they were voided before)
        st.unsure = why and t or nil
        if why then st.anchor = nil; note(r, R3491, "squall", "anchor_rejected|" .. why, t); return end
        st.anchor = t
        st.nsq = st.nsq + 1
        local ph = "sq" .. st.nsq
        qAppend(r, R3491, "rime", "squall", ph, t, rc.rimeAfter, REPLACE)
        qAppend(r, R3491, "stalagmite", "squall", ph, t, rc.stalagmiteAfter, REPLACE)
        qAppend(r, R3491, "snowlder", "squall", ph, t, rc.snowlderAfter, REPLACE)
        local squalls, smashes = {}, { rc.smashOff }
        for k = 1, rc.kMax do
            squalls[k] = { g[1] * k, g[2] * k }
            smashes[k + 1] = { g[1] * k + rc.smashOff[1], g[2] * k + rc.smashOff[2] }
        end
        qAppend(r, R3491, "squall", "squall", ph, t, squalls, REPLACE)
        qAppend(r, R3491, "smash", "squall", ph, t, smashes, REPLACE)
        return true
    end

    function mod3491.cast(r, short, unit, guid, hostile, level)
        local rc, st = r.rc, r.s
        if not bossLevel(r, short, hostile, level) then return end
        local t = ns.Now()
        if isCastEvent(short) then
            local c, what, d = castStep(r, short, unit, guid)
            if what == "start" then
                after(r, c, rc.snowAt, function(rr, cc)
                    local s2 = rr.s
                    if s2.lastSnow ~= nil and cc.s - s2.lastSnow < rc.snowDedupe - EPS then return end
                    s2.lastSnow = cc.s
                    emit(rr, R3491, "snownow", "long", nil, "live", cc.s)
                end)
            elseif what == "done" and d >= rc.bands.cast1[1] and d < rc.bands.cast1[2] then
                -- the channel was seen late or does not fit: a short cast soon after it can be either of the two, so it names nothing
                if st.unsure and c.s - st.unsure < rc.smashAfter[2] + EPS then note(r, R3491, "smash", "ambiguous", c.s)
                elseif st.lastRecog and within(c.s - st.lastRecog, rc.smashAfter) then note(r, R3491, "smash", "named", c.s)
                else qAdvance(r, R3491, "rime", "named", c.s, rc.rimeGap) end
            end
        end
        if short == "CHANNEL_START" and lib.counts(st, "lastRecog", t, rc.dedupe) then
            local trusted=squall3491(r,t)
            if ns.TrialOn(R3491.trial) and not r.suppressed.squall then
                ns.AcceptPhase(r.boss,unit,guid,t,trusted)
            end
        end
        st.lastBossCast = t       -- after the decision: "seen before" means before this event
    end
    mod3491.tokenGone = candGone
    return boss, mod3491
end)

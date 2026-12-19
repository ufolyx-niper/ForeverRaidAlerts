local _, ns = ...
ns.DefineBoss(3345, function(lib)
    local function T(zh, en) return { zh = zh, en = en } end
    local TAIL = "尾项窗口-1.6.5.json"
    local COV = "海加尔窗口-1.6.4.json"
    local MAP = 2981

    -- 3345 Gharalis the Abyssal. Gharalis falls at 54 to 68 s and Kathris takes over for about 35 s. Possession and Piercing Wail are planned after the
    -- recognised health events (empty lists until then); the arrival of Kathris is a live prompt.
    local boss = {
        id = 3345, map = MAP, zh = "深渊者加拉里斯", en = "Gharalis the Abyssal",
        milestones = {
            [2] = { npc = 254472, { 40, "wail", T("留意哀嚎", "Piercing Wail"), HEALER = T("准备群疗", "Prep healing") } },
        },
        roster = { { zh = "深渊者加拉里斯", en = "Gharalis the Abyssal" }, { zh = "卡斯里斯", en = "Kathris" } },
        targets = { burst = { "possess", 1287664 } },
        recog = {
            drives = { "spit", "scream", "miasma", "bite", "possess", "wail" },
            -- 1.6.5: the rounds of the second part, as offsets from the revive window (exit + possessAfter), public fights (a round seen in fewer than
            -- three fights is marked true: it is widened by 3 s on both sides when it is planned)
            revive = { spit = { { 2.3, 7.0 }, { 18.9, 26.3 }, { 37.5, 45.3 }, { 54.2, 62.2 }, { 79.1, 79.2, true } },
                       scream = { { 2.7, 8.5 }, { 23.3, 43.3 }, { 41.5, 56.1 }, { 65.5, 65.6, true } },
                       miasma = { { 2.3, 10.5 }, { 20.5, 30.8 }, { 38.4, 48.1 }, { 60.9, 61.0, true }, { 83.1, 83.2, true } },
                       bite = { { 2.7, 10.5 }, { 22.1, 31.1 }, { 46.3, 52.1 }, { 71.8, 71.9, true }, { 91.6, 91.7, true } } },
            spitGap = { 15.3, 20.7 },          -- measured (tools/tail_windows.py): Rotting Spit start to the next start (the whole fight; the second part alone gives the same)
            screamGap = { 18.1, 43.8 },        -- Boiling Scream start to the next start (second part: one round ahead only, the later rounds stay as they were planned)
            bands = { scream = { 1.7, 2.5 }, spit = { 2.5, 3.5 } },       -- cast duration classes, seconds [lo, hi)
            minDur = 0.5, maxWidth = 6.0,
            -- 1.6.4: the boss leaves twice, at least 10 s apart (Kathris takes over, then Gharalis comes back). First exit: Kathris appears and Possession
            -- is planned; second exit: Piercing Wail is planned.
            exitGap = 10.0, possessAfter = { 33.0, 37.0 }, wailAfter = { 17.0, 26.0 },
        },
        brief = {
            TANK = {
                T("凶猛撕咬留下 20 秒流血，换坦时机按团队约定。", "Vicious Bite leaves a 20 second bleed. Swap tanks as your raid agreed."),
                T("加拉里斯倒下后，空闲的坦克接住卡斯里斯。", "After Gharalis falls, the free tank picks up Kathris."),
                T("首领背对团队，沿圈慢走，避开地上的酸液池。", "Face the boss away from the raid, walk slowly in a circle and avoid the acid pools on the ground."),
            },
            HEALER = {
                T("每次沸腾尖啸后全团有 30 秒流血，按次序排好团队减伤。", "After each Boiling Scream the raid bleeds for 30 seconds. Line up raid cooldowns in order."),
                T("恶臭瘴气不可驱散，不要浪费驱散。", "Reeking Miasma cannot be dispelled. Do not waste dispels on it."),
                T("刺耳哀嚎会晕全团，晕之前把流血和坦克抬满。", "Piercing Wail stuns the whole raid. Before it, raise the bleeds and the tank to full health."),
            },
            DAMAGER = {
                T("点到恶臭瘴气，立刻离开人群。", "If marked by Reeking Miasma, leave the group at once."),
                T("加拉里斯到 0% 后转火卡斯里斯，约 35 秒后加拉里斯复活。", "When Gharalis reaches 0%, switch to Kathris. Gharalis revives about 35 seconds later."),
                T("加拉里斯倒下后约 35 秒复活，爆发时机按团队约定；深渊护盾未证实，先打破再输出。", "Gharalis revives about 35 seconds after falling. Use burst cooldowns as your raid agreed. The Abyssal shield is not confirmed: break it first if it appears."),
            },
        },
        mechs = {
            -- keep
            { key = "spit", spell = 1263726, zh = "腐烂喷吐", en = "Rotting Spit", kind = "list", times = { { 8.0, 8.9 }, { 24.2, 28.3 }, { 41.1, 48.4 }, { 59.1, 61.9 } },
              bar = true, text = true, sound = true, sev = 2, voice = "watchstep", src = TAIL, n = 14,
              act = { ALL = T("走出紫色酸液", "Move out of the purple acid"), TANK = T("让首领背对团队", "Face the boss away from the raid") } },
            { key = "scream", spell = 1263086, zh = "沸腾尖啸", en = "Boiling Scream", kind = "list", times = { { 11.0, 12.5 }, { 32.7, 48.4 }, { 52.1, 52.2 } },
              bar = true, text = true, sound = true, sev = 2, say = { HEALER = "aesoon", TANK = "defensive" }, src = TAIL, n = 14,
              act = { TANK = T("开减伤", "Use a defensive"), HEALER = T("抬满全团", "Top up the raid") } },
            { key = "miasma", spell = 1298627, zh = "恶臭瘴气", en = "Reeking Miasma", kind = "list", times = { { 14.2, 16.0 }, { 30.2, 35.2 }, { 47.1, 54.5 } },
              bar = true, text = true, sound = false, sev = 2, lead = 25, src = TAIL, n = 14,
              act = { HEALER = T("不要驱散", "Do not dispel"), ALL = T("点名远离，清水洗掉", "Marked, move away, wash it off") } },
            { key = "bite", spell = 1263129, zh = "恶毒之咬", en = "Vicious Bite", kind = "list", times = { { 20.3, 21.0 }, { 38.5, 45.1 }, { 60.4, 65.5 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "slamincoming" }, src = TAIL, n = 14,
              act = { TANK = T("流血，开减伤", "Bleeding, use a defensive"), HEALER = T("抬满流血坦克", "Top up the bleeding tank") } },
            { key = "kathris", zh = "卡斯里斯出现", en = "Kathris appears", kind = "live",
              text = true, sound = true, sev = 2, voice = "phasechange", src = COV, n = 14,
              act = { TANK = T("接住卡斯里斯", "Pick up Kathris"), DAMAGER = T("转火卡斯里斯", "Switch to Kathris") } },
            { key = "possess", spell = 1287664, ownName = true, zh = "首领复活", en = "Gharalis revives", kind = "list", times = {},
              bar = true, text = true, sound = true, sev = 2, lead = 25, say = { TANK = "swapsoon", DAMAGER = "dpshard" }, src = COV, n = 14,
              act = { TANK = T("接住首领", "Pick up the boss"), HEALER = T("集中抬坦", "Focus the tank"), DAMAGER = T("首领易伤，开爆发", "The boss is vulnerable, burst") } },
            { key = "wail", spell = 1287735, zh = "穿透哀嚎", en = "Piercing Wail", kind = "list", times = {},
              bar = true, text = true, sound = true, sev = 2, lead = 25, say = { ALL = "stunsoon", HEALER = "aesoon" }, src = COV, n = 14,
              act = { TANK = T("提前开减伤", "Use a defensive early"), HEALER = T("眩晕前抬满", "Top up before the stun"), ALL = T("即将眩晕，准备自保", "Stun soon, get ready") } },
        },
    }
    local EPS, bossLevel, emit, friendlyToken, isSecret = lib.EPS, lib.bossLevel, lib.emit, lib.friendlyToken, lib.isSecret
    local newPair, note, pairStep, qAdvance, qAppend = lib.newPair, lib.note, lib.pairStep, lib.qAdvance, lib.qAppend
    local qClear, query = lib.qClear, lib.query

    -- 3345 Gharalis the Abyssal. Rotting Spit (long) and Boiling Scream (short) by duration. Before the first exit a spit plans the next spit; the
    -- boss leaves twice (targetable changes and it cannot be attacked). 1.6.5: the first exit clears the four repeating keys and plans every round
    -- of the second part from the revive window (exit + possessAfter) plus the offsets of each round (rc.revive, public fights); in that part a spit
    -- and a scream are rolled on (advance). The second exit clears the four keys again and plans Piercing Wail; the recognition of casts stops there.
    -- The second part is recognised from the first revive, the rounds are told by the table, see qAdvance.

    local R3345 = { name = "3345", trial = "recast" }
    local mod3345 = {}
    local KEYS3345 = { "spit", "scream", "miasma", "bite" }

    function mod3345.init(r)
        r.s = { p = newPair(), exited = 0, lastExit = nil }
    end

    function mod3345.cast(r, short, unit, guid, hostile, level)
        local rc, st = r.rc, r.s
        if st.exited >= 2 then return end
        if short ~= "START" and short ~= "SUCCEEDED" and short ~= "STOP" and short ~= "INTERRUPTED" then return end
        if not bossLevel(r, short, hostile, level) then return end
        local name, s = pairStep(r, st.p, rc, rc.bands, short, guid)
        if name == "spit" then
            qAdvance(r, R3345, "spit", "named", s, rc.spitGap, { maxFirst = rc.maxWidth, maxW = rc.maxWidth })
        elseif name == "scream" then
            if st.exited == 1 and rc.screamGap then qAdvance(r, R3345, "scream", "named", s, rc.screamGap, { rounds = 0 })
            else note(r, R3345, "scream", "named", s) end
        end
    end

    -- 1.6.4: the exits are counted. The first one clears the repeating keys, announces Kathris and plans Possession and every round of the second
    -- part; the second one clears them again and plans Piercing Wail. A second event less than exitGap seconds after the one before is the same exit
    -- (another unit token).
    function mod3345.targetable(r, unit)
        local rc, st = r.rc, r.s
        if st.exited >= 2 then return end
        if isSecret(unit) or type(unit) ~= "string" or friendlyToken(unit) then return end
        local level = query(UnitLevel, unit)
        local attackable = query(UnitCanAttack, "player", unit)
        if level ~= -1 or attackable ~= false then return end
        local t = ns.Now()
        if st.lastExit ~= nil and t - st.lastExit < (rc.exitGap or 10.0) - EPS then return end
        st.lastExit = t
        st.exited = st.exited + 1
        st.p.has = false
        for _, k in ipairs(KEYS3345) do qClear(r, R3345, k, "exit", t) end
        if st.exited == 1 then
            emit(r, R3345, "kathris", "exit", nil, "live", t)
            local g = rc.possessAfter
            emit(r, R3345, "possess", "exit1", { { t + g[1], t + g[2] } }, "plan", t)
            for _, k in ipairs(KEYS3345) do
                local offs = {}
                for i, o in ipairs(rc.revive[k] or {}) do offs[i] = { g[1] + o[1], g[2] + o[2], o[3] } end
                qAppend(r, R3345, k, "exit1", "revive", t, offs)
            end
        else
            local g = rc.wailAfter
            emit(r, R3345, "wail", "exit2", { { t + g[1], t + g[2] } }, "plan", t)
        end
    end
    return boss, mod3345
end)

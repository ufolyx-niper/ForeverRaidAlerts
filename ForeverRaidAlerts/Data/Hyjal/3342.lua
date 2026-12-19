local _, ns = ...
ns.DefineBoss(3342, function(lib)
    local function T(zh, en) return { zh = zh, en = en } end
    local TAIL = "尾项窗口-1.6.5.json"
    local COV = "海加尔窗口-1.6.4.json"
    local MAP = 2981

    -- 3342 Elder Minderel. Phase 1 is planned from the pull; phase 2 from the first Cyclone, recognised below (empty lists until then).
    local boss = {
        id = 3342, map = MAP, zh = "长者敏德雷尔", en = "Elder Minderel",
        milestones = {
            [2] = { npc = 254160, { 50, "rage", T("月神之怒", "Lunar Rage") } },
            [3] = { npc = 254161, { 50, "rage", T("月神之怒", "Lunar Rage") } },
        },
        roster = { { zh = "长者敏德雷尔", en = "Elder Minderel" }, { zh = "女猎手阿兰德拉", en = "Huntress Aelandra" }, { zh = "女猎手希兰德里斯", en = "Huntress Sylandris" } },
        -- 1.6.4: the first boss level cast of 1.85 to 2.15 s that ends with a success is the anchor of phase 2 (in the public fights it is the first
        -- Cyclone). Everything of phase 2 is planned from its start. A later 2 s cast less than cycloneMin after the last
        -- Cyclone is Prismatic Affliction (prismnow), any other a Cyclone (cyclonenow, announced at its start).
        recog = {
            drives = { "rage", "cyclone", "ffire", "moonfire", "crystal" },
            castDur = { 1.85, 2.15 }, minDur = 0.5, cycloneMin = 21.9,
            -- offsets from the start of the anchor (the first Cyclone) in the 14 public fights (tools/cover_check.py data, WCL 2026-12-15)
            ffire = { { 3.2, 4.1 }, { 40.4, 41.4 }, { 71.5, 73.8 }, { 101.8, 104.2 }, { 132.1, 134.5 }, { 162.4, 165.2 }, { 194.0, 196.0 }, { 224.1, 226.1 } },
            -- 1.6.5: every round after the anchor (the last two of ffire have 4 and 2 samples, so they are widened to 2 s; the 8th is a guess). The first Moonfire
            -- may be cast before the anchor is recognised (0.9 s before to 4.1 s after the start), so only its part still to come is planned
            moonfire = { { 2.1, 4.1 }, { 20.7, 27.6 }, { 42.9, 52.2 }, { 63.5, 76.4 }, { 86.4, 100.7 }, { 111.9, 131.4 }, { 134.9, 155.8 }, { 157.9, 187.4 }, { 187.3, 221.4 }, { 210.4, 244.0 }, { 233.6, 267.0 } },
            -- the keys of the first phase that never come again after the anchor (14 fights, 0 casts); claw does (37 casts) and keeps its fixed times
            voidAfterAnchor = { "glaive", "beam", "debil", "rage" },
            -- the 2nd to the 8th Cyclone; the 8th ranges over 15 s in the records, so it is the median 161.2 s plus and minus 3 s (a hand window)
            cyclone = { { 22.2, 25.5 }, { 45.1, 49.7 }, { 68.0, 72.9 }, { 91.3, 96.0 }, { 114.4, 119.1 }, { 137.4, 143.1 }, { 158.2, 164.2 } },
            cycloneNext = { 22.1, 26.7 },
            crystal = { { 30.4, 31.4 }, { 75.4, 76.4 }, { 120.4, 121.4 }, { 165.4, 166.4 }, { 210.4, 211.4 } },
        },
        brief = {
            TANK = {
                T("两名坦克分别拉住一个女猎手，保持距离。第三名坦克把其余小怪拉到一起。", "Two tanks each pick up one Huntress and keep them apart. The third gathers the other adds for cleave."),
                T("不要把小怪拉进边缘的水里，会重置。", "Do not pull adds into the water at the edge. It resets them."),
                T("精灵之火降低当前坦克护甲，落到身上时开减伤。", "Faerie Fire reduces the armor of the current tank. Use a defensive when it lands on you."),
            },
            HEALER = {
                T("第一阶段要把阿拉罗的生命值加满，才能进入第二阶段。", "In phase 1 heal the friendly Ala'ro to full health. Only then does phase 2 start."),
                T("月火术会让全团持续掉血，旋风前先补满血。", "Moonfire damages the whole raid over time. Raise raid health before Cyclone."),
                T("棱彩苦痛会带来诅咒、中毒和疾病，提前分好谁来驱散。中了辉光射线的人需要治疗。", "Prismatic Affliction is a curse, a poison or a disease. Assign who removes each before the pull. Heal through Lucent Beam."),
            },
            DAMAGER = {
                T("第一阶段分散站位躲飞刃，先打小怪，不打首领。", "In phase 1 do not attack Minderel. Kill the adds. The glaives keep coming in phase 1, so stay spread out."),
                T("利爪德鲁伊出现后，立即控制并集火，别让它靠近治疗。小怪也会施放精灵之火和增益。", "Focus and control Druid of the Claw as soon as it appears. Keep it away from healers. The adds also cast Faerie Fire and a strength buff."),
                T("旋风会从首领正面飞出再返回。往侧面躲，等它回来再归位。", "Cyclone flies in the direction the boss faces. Watch the facing and step sideways out of the line."),
            },
        },
        mechs = {
            { key = "glaive", spell = 1288471, zh = "飞刃", en = "Glaive", kind = "list", times = { { 5.2, 6.4 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "scatter", src = TAIL, n = 14,
              act = { ALL = T("分散站位", "Spread out") } },
            { key = "beam", spell = 1288490, zh = "辉光射线", en = "Lucent Beam", kind = "list", times = { { 15.3, 16.2 }, { 47.2, 52.2 }, { 78.9, 95.9, true }, { 110.6, 128.8, true } },
              bar = true, text = true, sound = false, sev = 2, lead = 25, role = { HEALER = true }, src = TAIL, n = 14,
              act = { HEALER = T("治疗被辉光射线击中的队员", "Heal players hit by Lucent Beam") } },
            { key = "debil", spell = 1307882, zh = "衰弱", en = "Debilitate", kind = "list", times = { { 34.7, 36.0 }, { 64.8, 66.0 }, { 94.7, 96.7 }, { 124.8, 126.0 }, { 154.9, 155.7 }, { 184.9, 185.9 }, { 214.8, 215.8 }, { 244.8, 245.8 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, role = { HEALER = true }, voice = "aesoon", src = COV, n = 14,
              act = { HEALER = T("奶满友方目标", "Heal the friendly target to full") } },
            { key = "rage", spell = 1306794, zh = "月神之怒", en = "Lunar Rage", kind = "list", times = { { 22, 45, true }, { 55, 135, true } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "runaway", src = "2026-12-16", n = 4, guess = true,
              liveText = T("预计 · 月神之怒，远离女猎手", "Expected Lunar Rage. Move away from the huntress"),
              act = { ALL = T("远离女猎手", "Stay away from the huntress") } },
            -- One warning per wave, not a timer for each individual add's enrage.
            { key = "claw", spell = 1331089, ownName = true, zh = "利爪德鲁伊出现", en = "Druid of the Claw wave", kind = "cycle", first = { 65, 89 }, gap = { 60, 60 },
              bar = true, text = true, sound = true, sev = 2, lead = 25, say = { TANK = "bigmobsoon", DAMAGER = "bigmobsoon" }, src = "2026-12-16", n = 4, guess = true,
              act = { TANK = T("准备接怪", "Pick up the add"), HEALER = T("留意坦克血量", "Watch the tank"), DAMAGER = T("准备集火利爪德鲁伊", "Prepare to focus the Druid of the Claw") } },
            { key = "cyclonenow", merge = "cyclone", spell = 1289916, zh = "旋风", en = "Cyclone", kind = "live",
              text = true, sound = true, sev = 2, voice = "runaway", src = COV, n = 14,
              act = { TANK = T("首领背对团队，横向躲开", "Face away, step sideways"), ALL = T("横向躲开往返旋风", "Step sideways out of the cyclone") } },
            -- anchor + seven windows (the 2nd to the 8th Cyclone minus the first; the 8th is a hand window: median 161.2 +- 3 s)
            { key = "cyclone", merge = "cyclone", spell = 1289916, zh = "旋风", en = "Cyclone", kind = "list", times = {},
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "wwsoon", liveText = T("预计 · 旋风，横向躲开", "Expected Cyclone. Sidestep"), src = COV, n = 14,
              act = { TANK = T("首领背对团队，横向躲开", "Face away, step sideways"), ALL = T("横向躲开往返旋风", "Step sideways out of the cyclone") } },
            { key = "prismnow", spell = 1286043, zh = "棱彩苦痛", en = "Prismatic Affliction", kind = "live",
              text = true, sound = true, sev = 2, say = { HEALER = "dispelnow" }, src = COV, n = 14,
              act = { HEALER = T("解诅咒、解毒、驱疾病", "Remove the curse, poison and disease"), ALL = T("中减益等待驱散", "Afflicted, wait for a dispel") } },
            -- anchor + {3.2, 4.1}, {40.4, 41.4}, {71.5, 73.7}
            { key = "ffire", spell = 1288561, zh = "精灵之火", en = "Faerie Fire", kind = "list", times = {},
              bar = true, text = true, sound = true, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "slamincoming" }, src = COV, n = 14,
              act = { TANK = T("护甲降低，开减伤", "Armor is reduced, use a defensive"), HEALER = T("抬满坦克", "Top up the tank") } },
            -- anchor + {2.1, 4.1}
            { key = "moonfire", spell = 1331079, zh = "月火术", en = "Moonfire", kind = "list", times = {},
              bar = true, text = true, sound = true, sev = 2, lead = 25, role = { HEALER = true }, voice = "aesoon", src = COV, n = 14,
              act = { HEALER = T("全团持续掉血", "Steady raid damage") } },
            -- anchor + {30.4, 31.4}, {75.4, 76.4}, {120.4, 121.4}, {165.4, 166.4}
            { key = "crystal", spell = 1293889, zh = "晶化", en = "Crystal", kind = "list", times = {},
              bar = true, text = true, sound = true, sev = 2, lead = 25, say = { DAMAGER = "dpshard" }, src = COV, n = 14,
              act = { HEALER = T("补满全团", "Top up the raid"), DAMAGER = T("用火焰技能集中攻击首领", "Use fire spells on the vulnerable boss") } },
        },
    }
    local EPS, bossLevel, candEnd, candStart, emit = lib.EPS, lib.bossLevel, lib.candEnd, lib.candStart, lib.emit
    local isCastEvent = lib.isCastEvent

    -- 3342 Elder Minderel (1.6.4, WCL 2026-12-15). The anchor is the first boss level cast of castDur seconds that ends with a success (the first Cyclone of phase 2
    -- in the public fights); everything of phase 2 is planned from its start. Cyclone and Prismatic Affliction are both 2 s casts. Two Cyclones
    -- are never closer than 22 s (103 public gaps), so a cast less than cycloneMin after the last Cyclone is Prismatic Affliction and a later
    -- one is taken for a Cyclone (the few Prismatic Afflictions that come just before a late Cyclone are announced as Cyclone, see the replay
    -- report). A Cyclone is announced at its start and plans the next one at its success. The success of a unit seen at the start counts even when the cast ids are unreadable.

    local R3342 = { name = "3342", trial = "recast" }
    local mod3342 = {}

    function mod3342.init(r) r.s = { tok = {}, rages = 0 } end
    function mod3342.tokenGone(r, unit) r.s.tok[unit] = nil end

    local function barOnly(a, b, id)
        return { a, b, id = id, quiet = { text = true, sound = true } }
    end

    -- Only the arrival is observable. This is a hint, never a phase change on its own.
    function mod3342.yell(r)
        local st, t = r.s, ns.Now()
        if st.anchor or st.hint or t < 90 then return end
        st.hint = t
        emit(r, R3342, "crystal", "hint", { barOnly(t + 3.2, t + 4, "opening") }, "plan", t)
        emit(r, R3342, "cyclone", "hint", { barOnly(t + 12, t + 16, "opening") }, "plan", t)
    end

    local function rage(r, t, start)
        local st = r.s
        -- Compare cast starts, not the time of the sound. Distinct huntresses can be only 10.1 s apart.
        if st.hint or st.anchor or st.rages >= 2 or (st.lastRage and start - st.lastRage < 8) then return end
        st.lastRage, st.rages = start, st.rages + 1
        emit(r, R3342, "rage", "avoid", nil, "live", t)
        -- Retain the second bar even if the first warning arrived on the channel.
        local nextBars = st.rages == 1 and start <= 46 and { barOnly(math.max(41.5, start + 8), 135, "second") } or {}
        emit(r, R3342, "rage", "consume", nextBars, "plan", t)
    end

    -- Is a 2 s cast that started at s a Cyclone? (after the anchor only)
    local function isCyclone(st, rc, s)
        return s - st.lastCyc >= rc.cycloneMin - EPS
    end

    local function setAnchor3342(r, c)
        local st, rc = r.s, r.rc
        st.anchor, st.tok = c.s, {}
        st.lastCyc = c.s
        local fw, cw, xw = {}, {}, {}
        for i, w in ipairs(rc.ffire) do fw[i] = { c.s + w[1], c.s + w[2] } end
        for i, w in ipairs(rc.cyclone) do cw[i] = { c.s + w[1], c.s + w[2] } end
        for i, w in ipairs(rc.crystal) do xw[i] = { c.s + w[1], c.s + w[2] } end
        st.base = cw
        emit(r, R3342, "ffire", "anchor", fw, "plan", c.s)
        local mw = {}
        for i, w in ipairs(rc.moonfire) do mw[i] = { c.s + w[1], c.s + w[2] } end
        emit(r, R3342, "moonfire", "anchor", mw, "plan", c.s)
        for _, k in ipairs(rc.voidAfterAnchor or {}) do
            if r.boss.byKey and r.boss.byKey[k] then emit(r, R3342, k, "anchor_void", nil, "void", c.s) end
        end
        emit(r, R3342, "cyclone", "anchor", cw, "plan", c.s)
        emit(r, R3342, "crystal", "anchor", xw, "plan", c.s)
    end

    -- Two huntresses can overlap. Pair starts and ends on the same token, never across enemies.
    local function opening(r, short, unit, guid, hostile, level)
        local st, t = r.s, ns.Now()
        local c = st.tok[unit]
        if short == "STOP" or short == "INTERRUPTED" then
            if c and (not guid or not c.guid or c.guid == guid) then st.tok[unit] = nil end
            return
        end
        if not bossLevel(r, short, hostile, level) then return end
        if short == "CHANNEL_START" then
            if (st.rages == 0 and t >= 27 and t <= 51) or (c and math.abs(t - c.s - 5) <= 0.3) then rage(r, t, t - 5) end
            st.tok[unit] = nil
        elseif short == "START" then
            c = lib.tokenStart(r, unit, guid, 5.4)
            if not c then return end
            if st.hint then
                if not st.first and t - st.hint >= 12 and t - st.hint <= 16 then
                    st.first = true
                    emit(r, R3342, "cyclone", "first", nil, "live", t)
                end
            elseif t >= 22 and t <= 135 then
                -- Before 45 s the only other boss cast in the pulls was a one-second beam.
                -- One plate disappeared after 1.47 s. Later, also wait out the two-second phase anchor.
                lib.later(r, t <= 45 and 1.35 or 2.4, function(rr)
                    if rr.s.tok[unit] == c and ns.Now() - t < 5.3 then rage(rr, ns.Now(), t) end
                end)
            end
        elseif short == "SUCCEEDED" and c and (not guid or not c.guid or c.guid == guid) then
            local elapsed = GetTime() - c.t
            if elapsed < r.rc.castDur[1] - EPS then
                if math.abs(elapsed - 1) <= 0.12 then st.tok[unit] = nil end -- beam
                return
            end
            st.tok[unit] = nil
            -- Never use a repeated start as the anchor. Five seconds minus a repeat at three also looks like two.
            -- The earliest first Cyclone in the 14 recorded fights is 109.5 s. A partial Rage must not start phase two early.
            if c.s >= 90 and lib.within(elapsed, r.rc.castDur) then setAnchor3342(r, c) end
        end
    end

    function mod3342.cast(r, short, unit, guid, hostile, level)
        if not r.s.anchor then return opening(r, short, unit, guid, hostile, level) end
        local st, rc = r.s, r.rc
        if not isCastEvent(short) then return end
        if not bossLevel(r, short, hostile, level) then return end
        local now = GetTime()
        if short == "START" then
            local c, new = candStart(r, st, guid, unit, now)
            if new and st.anchor and isCyclone(st, rc, c.s) then
                c.cyc = true
                emit(r, R3342, "cyclonenow", "start", nil, "live", c.s)
            end
        else
            -- with unreadable ids a success before the cast can be over is an instant ability of the same unit: the candidate stays
            local p = st.c
            if p and short == "SUCCEEDED" and (guid == nil or p.guid == nil) and now - p.t < rc.castDur[1] - EPS then return end
            local c = candEnd(st, short, guid, unit, now, true)
            if c and short == "SUCCEEDED" then
                local d = now - c.t
                if d >= rc.castDur[1] - EPS and d <= rc.castDur[2] + EPS then
                    if isCyclone(st, rc, c.s) then
                        st.lastCyc = c.s
                        if not c.cyc then emit(r, R3342, "cyclonenow", "success", nil, "live", c.s) end
                        -- re-plan the next Cyclone from this cast; the windows planned from the anchor that lie later stay, and every
                        -- window planned so far keeps counting for the test above (a later Cyclone must not be taken for Prismatic Affliction)
                        local g = rc.cycloneNext
                        local w = { { c.s + g[1], c.s + g[2] } }
                        for _, b in ipairs(st.base) do if b[1] > w[1][2] + 1.0 then w[#w + 1] = b end end
                        emit(r, R3342, "cyclone", "cyclone", w, "plan", c.s)
                    else
                        emit(r, R3342, "prismnow", "success", nil, "live", c.s)
                    end
                end
            end
        end
    end
    return boss, mod3342
end)

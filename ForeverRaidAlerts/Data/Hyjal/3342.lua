local _, ns = ...
ns.DefineBoss(3342, function(lib)
    local function T(zh, en) return { zh = zh, en = en } end
    local TAIL = "尾项窗口-1.6.5.json"
    local COV = "海加尔窗口-1.6.4.json"
    local MAP = 2981

    -- 3342 Elder Minderel. Phase 1 is planned from the pull; phase 2 from the first Cyclone, recognised below (empty lists until then).
    local boss = {
        id = 3342, map = MAP, zh = "长者敏德雷尔", en = "Elder Minderel",
        -- 1.6.4: the first boss level cast of 1.85 to 2.15 s that ends with a success is the anchor of phase 2 (in the public fights it is the first
        -- Cyclone). Everything of phase 2 is planned from its start. A later 2 s cast less than cycloneMin after the last
        -- Cyclone is Prismatic Affliction (prismnow), any other a Cyclone (cyclonenow, announced at its start).
        recog = {
            drives = { "cyclone", "ffire", "moonfire", "crystal" },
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
                T("两个坦克各拉一个 Huntress 并分开，第三个收其余小怪集中顺劈。", "Two tanks each pick up one Huntress and keep them apart. The third gathers the other adds for cleave."),
                T("不要把小怪拉进边缘的水里，会重置。", "Do not pull adds into the water at the edge. It resets them."),
                T("精灵之火降低当前坦克护甲，落到身上时开减伤。", "Faerie Fire reduces the armor of the current tank. Use a defensive when it lands on you."),
            },
            HEALER = {
                T("阶段 1 把友方野神 Ala'ro 奶满，才能进入阶段 2。", "In phase 1 heal the friendly Ala'ro to full health. Only then does phase 2 start."),
                T("Moonfire 全团持续受伤，Cyclone 之前把团血抬高。", "Moonfire damages the whole raid over time. Raise raid health before Cyclone."),
                T("棱彩折磨分诅咒、毒、疾病三种，开怪前分配解除的人。辉光射线靠抬血。", "Prismatic Affliction is a curse, a poison or a disease. Assign who removes each before the pull. Heal through Lucent Beam."),
            },
            DAMAGER = {
                T("阶段 1 不要打 Minderel，去杀小怪。第一阶段飞刃持续不断，保持分散。", "In phase 1 do not attack Minderel. Kill the adds. The glaives keep coming in phase 1, so stay spread out."),
                T("Druid of the Claw 一出现就集火并控制，不让它靠近治疗；小怪也会放精灵之火和增益。", "Focus and control Druid of the Claw as soon as it appears. Keep it away from healers. The adds also cast Faerie Fire and a strength buff."),
                T("Cyclone 沿首领面朝方向飞出，看朝向，横向离开直线。", "Cyclone flies in the direction the boss faces. Watch the facing and step sideways out of the line."),
            },
        },
        mechs = {
            { key = "glaive", spell = 1288471, zh = "飞刃", en = "Glaive", kind = "list", times = { { 5.2, 6.4 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "scatter", src = TAIL, n = 14,
              act = { ALL = T("分散站位", "Spread out") } },
            { key = "beam", spell = 1288490, zh = "辉光射线", en = "Lucent Beam", kind = "list", times = { { 15.3, 16.2 }, { 47.2, 52.2 }, { 78.9, 95.9, true }, { 110.6, 128.8, true } },
              bar = true, text = true, sound = false, sev = 2, lead = 25, role = { HEALER = true }, src = TAIL, n = 14,
              act = { HEALER = T("抬满被点名的人", "Top up the marked player") } },
            { key = "debil", spell = 1307882, zh = "衰弱", en = "Debilitate", kind = "list", times = { { 34.7, 36.0 }, { 64.8, 66.0 }, { 94.7, 96.7 }, { 124.8, 126.0 }, { 154.9, 155.7 }, { 184.9, 185.9 }, { 214.8, 215.8 }, { 244.8, 245.8 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, role = { HEALER = true }, voice = "aesoon", src = COV, n = 14,
              act = { HEALER = T("奶满友方目标", "Heal the friendly target to full") } },
            { key = "rage", spell = 1306794, zh = "月之怒", en = "Lunar Rage", kind = "list", times = { { 23.5, 41.6 }, { 41.7, 85.2 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "runout", src = COV, n = 14, guess = true,
              act = { ALL = T("远离女猎手", "Stay away from the huntress") } },
            { key = "claw", spell = 1331089, ownName = true, zh = "利爪德鲁伊狂暴", en = "Druid of the Claw enrages", kind = "list", times = { { 70.0, 78.6 }, { 129.9, 136.3 }, { 190.4, 197.5 }, { 249.9, 256.2 }, { 309.9, 316.0 }, { 370.6, 379.3 }, { 429.9, 435.9 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, say = { TANK = "slamincoming", DAMAGER = "killmob" }, src = TAIL, n = 14, guess = true,
              act = { TANK = T("开减伤", "Use a defensive"), HEALER = T("抬满坦克", "Top up the tank"), DAMAGER = T("集火利爪德鲁伊", "Focus the Druid of the Claw") } },
            { key = "cyclonenow", spell = 1289916, zh = "龙卷风", en = "Cyclone", kind = "live",
              text = true, sound = true, sev = 2, voice = "frontal", src = COV, n = 14,
              act = { TANK = T("首领背对团队，横向躲开", "Face away, step sideways"), ALL = T("横向躲开往返旋风", "Step sideways out of the cyclone") } },
            -- anchor + seven windows (the 2nd to the 8th Cyclone minus the first; the 8th is a hand window: median 161.2 +- 3 s)
            { key = "cyclone", spell = 1289916, zh = "龙卷风", en = "Cyclone", kind = "list", times = {},
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "frontal", src = COV, n = 14,
              act = { TANK = T("首领背对团队，横向躲开", "Face away, step sideways"), ALL = T("横向躲开往返旋风", "Step sideways out of the cyclone") } },
            { key = "prismnow", spell = 1286043, zh = "棱彩折磨", en = "Prismatic Affliction", kind = "live",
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
            { key = "crystal", spell = 1293889, zh = "结晶", en = "Crystal", kind = "list", times = {},
              bar = true, text = true, sound = true, sev = 2, lead = 25, say = { DAMAGER = "dpshard" }, src = COV, n = 14,
              act = { HEALER = T("补满全团", "Top up the raid"), DAMAGER = T("火焰技能打易伤", "Use fire spells on the vulnerable boss") } },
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

    function mod3342.init(r) r.s = { c = nil, anchor = nil, lastCyc = nil } end

    -- Is a 2 s cast that started at s a Cyclone? (after the anchor only)
    local function isCyclone(st, rc, s)
        return s - st.lastCyc >= rc.cycloneMin - EPS
    end

    local function setAnchor3342(r, c)
        local st, rc = r.s, r.rc
        st.anchor = c.s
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

    function mod3342.cast(r, short, unit, guid, hostile, level)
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
                    if not st.anchor then
                        setAnchor3342(r, c)
                    elseif isCyclone(st, rc, c.s) then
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

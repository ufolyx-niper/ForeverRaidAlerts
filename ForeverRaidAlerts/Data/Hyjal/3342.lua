local _, ns = ...
ns.DefineBoss(3342, function(lib)
    local function T(zh, en) return { zh = zh, en = en } end
    local TAIL = "尾项窗口-1.6.5.json"
    local COV = "海加尔窗口-1.6.4.json"
    local MAP = 2981

    -- 3342 Elder Minderel. Phase 1 is planned from the pull; phase 2 from the first Cyclone, recognised below (empty lists until then).
    local boss = {
        addWait={key="claw",source="crystal",maxGap=.5,limit=.6},
        study={target=true,groups=32,opening=10,reserveAfter=90000},
        -- Reserve samples at the real re-planned windows; not a live trigger.
        phaseStudy={spell=1293889, code="flags", slack=.5},
        phaseTimers = {
            [1293889]={key="crystal",npc=253861,event="SUCCEEDED",slot="ring",label="fire",role="DAMAGER",duration=10,lock=12,color={1,.52,.19}},
        },
        castSource={main=253861,others={[254160]=true,[254161]=true}},
        teamRoute="team",
        raidList={ids={1300821}},
        id = 3342, map = MAP, zh = "长者敏德雷尔", en = "Elder Minderel",
        milestones = {
            [2] = { npc = 254160, { 50, "rage", T("月神之怒", "Lunar Rage") } },
            [3] = { npc = 254161, { 50, "rage", T("月神之怒", "Lunar Rage") } },
        },
        roster = { { zh = "长者敏德雷尔", en = "Elder Minderel" }, { zh = "女猎手阿兰德拉", en = "Huntress Aelandra" }, { zh = "女猎手希兰德里斯", en = "Huntress Sylandris" } },
        -- 1.6.4: the first boss level cast of 1.85 to 2.15 s that ends with a success is the anchor of phase 2 (in the public fights it is the first
        -- Cyclone). Everything of phase 2 is planned from its start. A later 2 s cast less than cycloneMin after the last
        -- Cyclone is Prismatic Affliction (prismnow), long-cycle conflicts remain uncertain.
        recog = {
            drives = { "rage", "cyclone", "ffire", "moonfire", "crystal" },
            cycleSpell=1289916,prismSpell=1286043,overlap=23.3,
            castDur = { 1.85, 2.15 }, minDur = 0.5, cycloneMin = 21.9, longCycle = {40,44.5},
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
        mechs = {
            { key = "glaive", spell = 1288471, zh = "飞刃", en = "Glaive", kind = "list", times = { { 5.2, 6.4 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "scatter", src = TAIL, n = 14,
              act = { ALL = T("分散", "Spread") } },
            { key = "beam", spell = 1288490, zh = "辉光射线", en = "Lucent Beam", kind = "list", times = { { 15.3, 16.2 }, { 47.2, 52.2 }, { 78.9, 95.9, true }, { 110.6, 128.8, true } },
              bar = true, text = true, sound = false, sev = 2, lead = 25, role = { HEALER = true }, src = TAIL, n = 14,
              act = { HEALER = T("抬中招队友", "Heal Lucent Beam targets") } },
            { key = "debil", spell = 1307882, zh = "衰弱", en = "Debilitate", kind = "list", times = { { 34.7, 36.0 }, { 64.8, 66.0 }, { 94.7, 96.7 }, { 124.8, 126.0 }, { 154.9, 155.7 }, { 184.9, 185.9 }, { 214.8, 215.8 }, { 244.8, 245.8 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, role = { HEALER = true }, voice = "aesoon", src = COV, n = 14,
              act = { HEALER = T("奶满友方", "Top friendly target") } },
            { key = "rage", onCue="avoidHuntress", spell = 1306794, zh = "月神之怒", en = "Lunar Rage", kind = "list", times = { { 22, 45, true }, { 55, 135, true } },
              stage = "marker", bar = false, text = true, sound = true, sev = 2, lead = 25, voice = "runaway", src = "2026-12-16", n = 4, guess = true,
              liveText = T("月神之怒，远离女猎手", "Lunar Rage, avoid huntress"),
              act = { ALL = T("远离女猎手", "Avoid huntress") } },
            -- One warning per wave, not a timer for each individual add's enrage.
            { key = "claw", spell = 1331089, ownName = true, zh = "利爪德鲁伊出现", en = "Druid of the Claw wave", kind = "cycle", first = { 65, 89 }, gap = { 60, 60 },
              bar = true, text = true, sound = true, sev = 2, lead = 25, say = { TANK = "bigmobsoon", DAMAGER = "bigmobsoon" }, src = "2026-12-16", n = 4, guess = true,
              act = { TANK = T("准备接怪", "Prep add pickup"), HEALER = T("盯坦克", "Watch tank"), DAMAGER = T("准备转火利爪", "Prep to focus Druid") } },
            { key = "cyclonenow", onCue={TANK="tankCyclone", ALL="sideCyclone"}, merge = "cyclone", spell = 1289916, zh = "旋风", en = "Cyclone", kind = "live",
              text = true, sound = true, sev = 2, voice = "runaway", src = COV, n = 14,
              act = { TANK = T("背对人群，横移", "Tank, face away, sidestep"), ALL = T("横移", "Sidestep") } },
            -- anchor + seven windows (the 2nd to the 8th Cyclone minus the first; the 8th is a hand window: median 161.2 +- 3 s)
            { key = "cyclone", onCue={TANK="tankCyclone", ALL="sideCyclone"}, merge = "cyclone", spell = 1289916, zh = "旋风", en = "Cyclone", kind = "list", times = {},
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "wwsoon", liveText = T("旋风，横移", "Cyclone, sidestep"), src = COV, n = 14,
              act = { TANK = T("背对人群，横移", "Tank, face away, sidestep"), ALL = T("横移", "Sidestep") } },
            { key = "prismnow", spell = 1286043, zh = "棱彩苦痛", en = "Prismatic Affliction", kind = "live",
              text = true, sound = true, sev = 2, say = { HEALER = "dispelnow" }, src = COV, n = 14,
              act = { HEALER = T("解咒、毒、疾病", "Cleanse curses, poisons, diseases"), ALL = T("等驱散", "Afflicted, await dispel") } },
            -- anchor + {3.2, 4.1}, {40.4, 41.4}, {71.5, 73.7}
            { key = "ffire", spell = 1288561, forecastTone="slamincoming", voicePriority=22, preCue={TANK="armorSoon"}, zh = "精灵之火", en = "Faerie Fire", kind = "list", times = {},
              bar = true, text = true, sound = true, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "slamincoming" }, src = COV, n = 14,
              act = { TANK = T("防备减甲", "Armor drop soon"), HEALER = T("抬满坦克", "Top tank") } },
            -- anchor + {2.1, 4.1}
            { key = "moonfire", spell = 1331079, zh = "月火术", en = "Moonfire", kind = "list", times = {},
              bar = true, text = true, sound = true, sev = 2, lead = 25, role = { HEALER = true }, voice = "aesoon", src = COV, n = 14,
              act = { HEALER = T("持续团伤", "Steady raid damage") } },
            -- anchor + {30.4, 31.4}, {75.4, 76.4}, {120.4, 121.4}, {165.4, 166.4}
            { key = "crystal", preCue={DAMAGER="crystalBurstIf"}, spell = 1293889, zh = "晶化", en = "Crystal", kind = "list", times = {},
              bar = true, text = true, sound = true, sev = 2, lead = 25, say = { DAMAGER = "dpshard" }, src = COV, n = 14,
              act = { HEALER = T("补满全团", "Top raid"), DAMAGER = T("火焰易伤", "Fire vulnerability") } },
        },
    }
    local EPS, bossLevel, candEnd, candStart, emit = lib.EPS, lib.bossLevel, lib.candEnd, lib.candStart, lib.emit
    local isCastEvent = lib.isCastEvent

    -- 3342 Elder Minderel (1.6.4, WCL 2026-12-15). The anchor is the first boss level cast of castDur seconds that ends with a success (the first Cyclone of phase 2
    -- in the public fights); both casts take 2 s. Public identity can override the timing estimate. Two Cyclones
    -- were never closer than 22 s (103 public gaps). Anonymous starts in the overlap keep the previous clock until settled. A later
    -- one can be ambiguous. 12/22: two 42-44s gaps then a Prism at +23.29.
    -- Never infer a dispel from merely failing the longer Cyclone test.

    local R3342 = { name = "3342", trial = "recast" }
    local mod3342 = {}

    function mod3342.init(r) r.s = { tok = {}, rages = 0 } end
    function mod3342.tokenGone(r,unit)
        r.s.tok[unit]=nil
        if r.s.c and r.s.c.keys then r.s.c.keys[unit]=nil end
        lib.candGone(r,unit)
    end
    function mod3342.discardPending(r)
        r.s.pendingCyc,r.s.otherCyc,r.s.c=nil,nil,nil
        r.s.tok={}
        r.s.early,r.s.previewAt=nil,nil
    end

    local function barOnly(a, b, id)
        return { a, b, id = id, quiet = { text = true, sound = true } }
    end

    local function preview(r,t,why)
        emit(r, R3342, "crystal", why, { barOnly(t + 3.2, t + 4, "opening") }, "plan", t)
        emit(r, R3342, "cyclone", why, { barOnly(t + 12, t + 16, "opening") }, "plan", t)
    end

    -- Dec 29: a yell at 79.100 between two huntresses and a new boss
    -- plate at 80.482. Never use this estimate to authorize a live cue.
    function mod3342.plate(r,u)
        local st=r.s
        if not st.early or st.hint or st.anchor or st.previewAt or not ns.TrialOn("recast")
            or lib.isSecret(u) or type(u)~="string" or not u:match("^nameplate%d+$")
            or not lib.within(ns.Now()-st.early,{.5,2.5}) then return end
        local npc=lib.query(ns.PublicCreature,u)
        if npc and npc~=boss.castSource.main or lib.query(UnitLevel,u)~=-1 or lib.query(UnitIsPlayer,u)~=false
            or lib.query(UnitCanAttack,"player",u)~=true or lib.query(UnitAffectingCombat,u)~=true then return end
        st.previewAt=st.early
        preview(r,st.previewAt,"arrival")
    end
    function mod3342.yell(r)
        local st, t = r.s, ns.Now()
        if st.anchor or st.hint then return end
        if t<90 then
            if t>=75 and st.rages==2 and ns.TrialOn("recast") then st.early=t end
            return
        end
        for _,c in pairs(st.tok) do
            if not c.other and not c.conflict and t>=c.s and t-c.s<=.5 and
                (c.spell==r.rc.cycleSpell or not c.spell and st.previewAt and lib.within(c.s-st.previewAt,{12,16})) then
                lib.note(r,R3342,"cyclone","duringCast",t)
                return
            end
        end
        st.hint = t
        preview(r,t,"hint")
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

    -- Public identity, when attributable, takes precedence over cadence.
    -- Nothing here reads the optional research history.
    local function classify(st,rc,s,spell)
        if spell==rc.cycleSpell then return "cyclone" end
        if spell==rc.prismSpell then return "prism" end
        if spell then return "conflict" end
        local pending=st.pendingCyc
        if pending and s<=pending.deadline+EPS then return "overlap" end
        local gap=s-st.lastCyc
        if st.otherCyc and gap<rc.cycloneMin-EPS and s-st.otherCyc>=rc.cycloneMin-EPS then return "unknown" end
        if gap < rc.cycloneMin - EPS then return "prism" end
        if st.long and gap < rc.longCycle[1] then return "unknown" end
        if not st.long and (gap<=rc.overlap+EPS or gap>rc.cycloneNext[2] and gap<rc.longCycle[1]) then
            return "overlap"
        end
        return "cyclone"
    end

    local function schedule(r,first,last,why)
        local st,rc=r.s,r.rc
        local g=rc.cycloneNext
        local w={{first+g[1],last+g[2]}}
        for _,b in ipairs(st.base) do if b[1]>w[1][2]+1 then w[#w+1]=b end end
        emit(r,R3342,"cyclone",why,w,"plan",first)
    end

    -- An anonymous 2 s completion inside the overlap must not evict the
    -- previous anchor until the remainder of this forecast has been seen.
    local function resolve(r,p)
        local st=r.s
        if st.pendingCyc~=p then return end
        local wait=p.waitUntil and p.waitUntil-ns.Now()
        if wait and wait>EPS then
            lib.later(r,wait,function(rr) resolve(rr,p) end)
            return
        end
        st.pendingCyc=nil
        if r.reopened and r.reopened.recast and p.first<=r.reopened.recast then return end
        -- An unresolved second start can widen the forecast, never
        -- commit a second success or establish a long cadence.
        local last=p.last
        if st.c and st.c==p.second and not st.c.conflict and not st.c.spell then
            last=math.max(last,st.c.s)
        end
        st.otherCyc=last~=p.first and p.first or nil
        st.lastCyc=last
        schedule(r,p.first,last,st.otherCyc and "range" or "provisional")
    end
    local function pending(r,start)
        local st=r.s
        local p=st.pendingCyc
        if p then
            p.last=math.max(p.last,start)
            return
        end
        p={first=start,last=start,deadline=math.max(start,st.lastCyc+r.rc.cycloneNext[2])+r.rc.castDur[2]+.05}
        st.pendingCyc=p
        lib.later(r,math.max(.01,p.deadline-ns.Now()),function(rr) resolve(rr,p) end)
    end

    local function spellOf(rc,spell)
        if spell==rc.cycleSpell or spell==rc.prismSpell then return spell end
    end
    -- A late public alias can disambiguate the existing candidate. Never
    -- combine unrelated handles; bar numbers are local to each token.
    local function remember(c,unit,spell,bar)
        c.keys=c.keys or {}
        if spell==false or c.spell and spell and spell~=c.spell then c.conflict=true end
        c.spell=c.spell or spell
        c.keys[unit]=bar or c.keys[unit]
    end
    local function matches(c,unit,guid,bar)
        if not c then return false end
        if c.guid and guid and c.guid~=guid then return false end
        local prev=c.keys and c.keys[unit]
        if prev and bar and prev~=bar then return false end
        return c.units and c.units[unit] or c.guid and guid==c.guid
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
        -- Before the second cast we cannot tell which cadence is active.
        local tentative = {}
        for i,w in ipairs(cw) do tentative[i] = barOnly(w[1],w[2],"probe"..i) end
        emit(r, R3342, "cyclone", "anchor", tentative, "plan", c.s)
        emit(r, R3342, "crystal", "anchor", xw, "plan", c.s)
    end

    -- Two huntresses can overlap. Pair starts and ends on the same token, never across enemies.
    local function opening(r, short, unit, guid, hostile, level,spell,bar,other)
        local st, t = r.s, ns.Now()
        local c = st.tok[unit]
        if short == "STOP" or short == "INTERRUPTED" then
            if c and (not guid or not c.guid or c.guid == guid)
                and not (bar and c.keys and c.keys[unit] and c.keys[unit]~=bar) then st.tok[unit] = nil end
            return
        end
        if not bossLevel(r, short, hostile, level) then return end
        if spell==false then
            if c and (not guid or not c.guid or c.guid==guid) then c.conflict=true end
            return
        end
        if short == "CHANNEL_START" then
            if spell and spell~=r.boss.byKey.rage.spell then return end
            if (st.rages == 0 and t >= 27 and t <= 51) or (c and math.abs(t - c.s - 5) <= 0.3) then rage(r, t, t - 5) end
            st.tok[unit] = nil
        elseif short == "START" then
            if spell and not spellOf(r.rc,spell) and spell~=r.boss.byKey.rage.spell and spell~=r.boss.byKey.beam.spell then
                if c and (not guid or not c.guid or c.guid==guid) then c.conflict=true end
                return
            end
            if c and c.keys and c.keys[unit] and bar and c.keys[unit]~=bar then st.tok[unit]=nil end
            c = lib.tokenStart(r, unit, guid, 5.4)
            if not c then remember(st.tok[unit],unit,spell,bar);return end
            remember(c,unit,spell,bar)
            c.other=other
            if spell==r.rc.prismSpell then return end
            if st.hint then
                if not other and (not spell or spell==r.rc.cycleSpell) and not st.first and t - st.hint >= 12 and t - st.hint <= 16 then
                    st.first = true
                    emit(r, R3342, "cyclone", "first", nil, "live", t)
                end
            elseif (not spell or spell==r.boss.byKey.rage.spell) and t >= 22 and t <= 135 then
                -- Before 45 s the only other boss cast in the pulls was a one-second beam.
                -- One plate disappeared after 1.47 s. Later, also wait out the two-second phase anchor.
                lib.later(r, t <= 45 and 1.35 or 2.4, function(rr)
                    if rr.s.tok[unit] == c and not c.conflict and ns.Now() - t < 5.3 then rage(rr, ns.Now(), t) end
                end)
            end
        elseif short == "SUCCEEDED" and c and (not guid or not c.guid or c.guid == guid) then
            if c.keys and bar and c.keys[unit] and c.keys[unit]~=bar then return end
            if spell and spell~=r.rc.cycleSpell and spell~=c.spell then return end
            local elapsed = GetTime() - c.t
            if elapsed < r.rc.castDur[1] - EPS then
                if math.abs(elapsed - 1) <= 0.12 then st.tok[unit] = nil end -- beam
                return
            end
            st.tok[unit] = nil
            -- Never use a repeated start as the anchor. Five seconds minus a repeat at three also looks like two.
            -- The earliest first Cyclone in the 14 recorded fights is 109.5 s. A partial Rage must not start phase two early.
            if c.s >= 90 and not other and not c.other and not c.conflict
                and (not c.spell or c.spell==r.rc.cycleSpell) and (not spell or spell==r.rc.cycleSpell)
                and lib.within(elapsed, r.rc.castDur) then setAnchor3342(r, c) end
        end
    end

    function mod3342.cast(r,short,unit,guid,hostile,level,spell,bar,npc)
        local st,rc=r.s,r.rc
        local other=npc and npc~=boss.castSource.main
        if not st.anchor then
            if short=="START" and hostile==true and level==-1 and not other then
                pcall(ns.StudyDecision,unit,ns.Now(),"opening","opening")
            end
            return opening(r,short,unit,guid,hostile,level,spell,bar,other)
        end
        if other or not isCastEvent(short) or not bossLevel(r,short,hostile,level) then return end
        local now=GetTime()
        if short=="START" then
            local prev=st.c
            if spell and not spellOf(rc,spell) then
                if prev and matches(prev,unit,guid,bar) then prev.conflict=true end
                return
            end
            if prev and prev.units[unit] and not matches(prev,unit,guid,bar) then
                lib.candGone(r,unit)
            end
            local c=lib.startCandidate(r,st,guid,unit,now)
            local active=c or st.c
            if not active then return end
            remember(active,unit,spell,bar)
            local kind=active.conflict and "conflict" or classify(st,rc,active.s,active.spell)
            pcall(ns.StudyDecision,unit,ns.Now(),kind,st.long and "long" or "short",active.s-st.lastCyc)
            if kind=="overlap" and st.pendingCyc then
                st.pendingCyc.second=active
                st.pendingCyc.waitUntil=active.s+rc.castDur[2]+.05
            end
            if kind=="cyclone" and not active.cyc then
                active.cyc=true
                emit(r,R3342,"cyclonenow","start",nil,"live",active.s)
            elseif kind=="overlap" and not active.caution then
                active.caution=true
                -- The timeline can retry a skipped forecast voice without
                -- confirming the cast or repeating an accepted warning.
                emit(r,R3342,"cyclone","possible",nil,"estimate",active.s,rc.castDur[2])
            end
            return
        end
        local p=st.c
        if short=="SUCCEEDED" and spell and not spellOf(rc,spell) then
            if matches(p,unit,guid,bar) and (guid and p.guid or bar and p.keys[unit]) then p.conflict=true end
            return
        end
        if not matches(p,unit,guid,bar) then return end
        if short=="SUCCEEDED" and now-p.t<rc.castDur[1]-EPS then return end
        local c=candEnd(st,short,guid,unit,now,true)
        if not c or short~="SUCCEEDED" or not lib.within(now-c.t,rc.castDur) then return end
        remember(c,unit,spell,bar)
        if c.conflict then return end
        local kind=classify(st,rc,c.s,c.spell)
        if kind=="overlap" then pending(r,c.s);return end
        if kind=="prism" then
            emit(r,R3342,"prismnow","success",nil,"live",c.s)
            return
        end
        if kind~="cyclone" then return end
        local gap=c.s-st.lastCyc
        if not st.pendingCyc and not st.otherCyc and st.lastCyc==st.anchor and lib.within(gap,rc.longCycle) then st.long=true end
        if c.spell==rc.cycleSpell and gap<rc.longCycle[1] then st.long=nil end
        st.pendingCyc,st.otherCyc=nil,nil
        st.lastCyc=c.s
        if st.long then
            local g=rc.longCycle
            emit(r,R3342,"cyclone","long",{barOnly(c.s+g[1],c.s+g[2],"long")},"plan",c.s)
            return
        end
        if not c.cyc then emit(r,R3342,"cyclonenow","success",nil,"live",c.s) end
        schedule(r,c.s,c.s,"cyclone")
    end
    return boss, mod3342
end)

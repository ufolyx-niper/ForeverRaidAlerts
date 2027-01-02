local _, ns = ...
ns.DefineBoss(3487, function(lib)
    local function T(zh, en) return { zh = zh, en = en } end
    local WIN = "深穴窗口-1.6.6.json"
    local MAP = 3052

    -- 3487 Del'lynar Songwood. Arcane Orb (3.5 s) is the only cast the addon can read; it comes in pairs. Which orb of the pair a cast is follows from the gap to
    -- the one before (recog.gaps, 方案 1.6.6 section 9 B2). Time Stop and Open Portal belong to the end of the fight: no alert.
    local boss = {
        phaseTimers = {
            [1295752]={key="orb",npc=259911,event="START",slot="wave",label="orb",priority=1,color={.86,.54,1}},
            -- Local 12/17: 3 commands, 60 impacts. Five aliases per wave. Stop at the last expected impact.
            [1296945]={key="advance",npc=259911,event="SUCCEEDED",slot="wave",label="walls",priority=3,
                duration=10.25,lock=14,marks={.22,5.28,7.76,10.25},color={1,.65,.2}},
            [1297966]={npc=259911,event="SUCCEEDED",slot="wave",cancel="advance"},
        },
        queryStart=1297971,
        teamRoute="team",
        raidList={ids={1295651}},
        id = 3487, map = MAP, zh = "德利纳尔·歌木", en = "Del'lynar Songwood",
        milestones = {
            [1] = { npc = 259911, solo = true, { 10, false, T("时间停止", "Time stop due") } },
        },
        recog = {
            quietGuess = true,
            drives = { "orb", "advance", "tempest", "cascade" },
            orbDur = { 3.2, 3.9 }, orbDedupe = 8.0,          -- measured: cast time 3.48 to 3.52 s
            pairedGap = { 19.5, 22.5 }, pairedCheck = 0.3, orbEstimate = 3.5,
            -- engineering, from the measured gaps: { orb before ("pull": the start of the fight, "x": not known), from, to, this orb }
            gaps = { { "pull", 0, 30, "1" }, { "pull", 38, 45, "2" }, { "1", 19.5, 30, "2" }, { "1", 48, 66, "1" }, { "2", 30, 47, "1" }, { "2", 53.5, 66, "2" }, { "x", 19.5, 30, "2" }, { "x", 30, 47, "1" } },
            after = {          -- measured: the starts after the first and the second orb of a pair
                ["1"] = { orb = { { 20.1, 23.3 }, { 49.8, 68.3, false, 0 }, { 70.5, 74.0, false, 0 } }, advance = { { 21.8, 35.1, false, 0 } },
                          tempest = { { 5.7, 9.8 }, { 27.8, 29.2, false, 0 }, { 57.1, 72.9, false, 0 } }, cascade = { { 6.1, 9.6 }, { 27.7, 30.2 }, { 36.2, 49.6, false, 0 }, { 56.9, 71.4, false, 0 } } },
                ["2"] = { orb = { { 34.1, 46.1 }, { 54.7, 67.2 } }, advance = { { 5.1, 12.3 }, { 58.2, 74.1, false, 0 } },
                          tempest = { { 6.0, 6.2, false, 0 }, { 41.0, 49.8 }, { 64.1, 64.5, false, 0 } }, cascade = { { 6.3, 7.6 }, { 20.0, 30.3 }, { 41.3, 49.1 }, { 62.8, 74.1 } } },
            },
            nextUnknown = { { 20.1, 23.3 }, { 34.1, 46.1 } },      -- the orb that was cast is not known: either of these is next
        },
        mechs = {
            { key = "orb", preCue={ALL="deepOrder",HEALER="deepOrb"}, onCue={DAMAGER="avoid"}, spell = 1295752, zh = "奥术宝珠", en = "Arcane Orb", kind = "list",
              times = { { 18.3, 20.7 }, { 39.5, 73.1, true }, { 74.5, 122.9, true }, { 95.2, 144.9, true }, { 129.1, 180.1, true }, { 150.9, 202.1, true }, { 186.6, 238.6, true }, { 207.3, 288.4, true }, { 242.6, 309.1, true }, { 264.3, 344.3, true }, { 302.4, 313.1, true }, { 322.9, 334.3, true } }, bar = true, text = true, sound = true, sev = 3, say = { TANK = "swapsoon", ALL = "watchorb" },
              src = WIN, n = 18,
              act = { TANK = T("接末层，准备换坦", "Take last charge, prep swap"), HEALER = T("落地前抬满", "Top raid before landing"), DAMAGER = T("轮流接，有易伤别接", "Rotate soaks unless vulnerable") } },
            { key = "advance", preCue="chargeSoon", spell = 1296945, zh = "无情推进", en = "Inexorable Advance", kind = "list",
              times = { { 42.6, 54.9, true }, { 94.9, 117.6, true }, { 150.9, 170.1, true }, { 208.1, 232.8, true }, { 260.4, 288.5, true }, { 315.1, 340.4, true } }, bar = true, text = true, sound = true, sev = 3, voice = "chargemove",
              caution = 9, prepare = T("没第二球就躲冲锋", "If no second orb, prep dodge"),
              src = WIN, n = 18,
              act = { ALL = T("躲冲锋", "Clear charge lanes") } },
            { key = "tempest", spell = 1296873, zh = "符文风暴", en = "Runic Tempest", kind = "list",
              times = { { 25.1, 28.1 }, { 48.3, 85.0, true }, { 89.6, 143.4, true }, { 111.5, 199.6, true }, { 154.0, 256.4, true }, { 226.7, 311.9, true }, { 269.0, 319.2, true } }, bar = true, text = true, sound = false, sev = 2,
              src = WIN, n = 18,
              act = { ALL = T("点名离人5码以上", "Marked stay 5+ yards away"), HEALER = T("盯住点名者", "Watch marked players") } },
            { key = "cascade", preCue="deepImages", spell = 1295636, zh = "奥术瀑流", en = "Arcane Cascade", kind = "list",
              times = { { 4.0, 5.1 }, { 25.4, 27.8 }, { 47.1, 62.9, true }, { 60.4, 84.9, true }, { 83.1, 119.6, true }, { 104.5, 143.8, true }, { 117.9, 176.4, true }, { 141.0, 198.2, true }, { 171.1, 226.9, true }, { 184.4, 250.1, true }, { 206.3, 282.8, true }, { 228.3, 290.0, true }, { 241.7, 297.2, true }, { 263.6, 320.1, true }, { 285.4, 329.5, true }, { 298.6, 354.8, true } }, bar = true, text = true, sound = true, sev = 1, voice = "watchstep",
              src = WIN, n = 18,
              act = { ALL = T("离幻像8码以上", "Stay 8+ yards from images") } },
        },
    }
    local EPS, REPLACE, bossLevel, candGone, castStep = lib.EPS, lib.REPLACE, lib.bossLevel, lib.candGone, lib.castStep
    local isCastEvent, qAppend, within = lib.isCastEvent, lib.qAppend, lib.within

    -- 3487 Del'lynar Songwood. Arcane Orb is named by its duration; the time since the orb before says whether it is the first or the second of a pair, and every
    -- table is counted from it by offset. When that cannot be told only the orb is planned (both windows, bar only); the other tables stay.

    local R3487 = { name = "3487", trial = "recast" }
    local mod3487 = {}

    function mod3487.init(r) r.s = { c = nil, last = nil, kind = "pull", n = 0 } end

    local function note(key,why)
        if ns.ClockNote then pcall(ns.ClockNote,key,why) end
    end

    local function source(r,unit)
        if lib.query(UnitIsPlayer,unit)~=false or lib.query(UnitCanAttack,"player",unit)~=true then return false end
        local npc=lib.query(ns.PublicCreature,unit)
        if npc then return npc==r.boss.milestones[1].npc end
        return lib.query(UnitLevel,unit)==-1
    end

    -- Read every alias before choosing. A stale alias cannot veto another
    -- token's live cast. A failed draw does not disprove a valid observation.
    local function pairedBar(r,c)
        if not ns.TrialOn(R3487.trial) or r.suppressed.orb then return end
        local id=r.boss.byKey.orb.spell
        local conflict,exact,estimated=false,{},{}
        for u in pairs(c.units) do
            local origin=c.origins[u]
            if origin and source(r,u) then
                local q=ns.ReadPhaseTimes(u,false)
                local same=lib.sameCast(origin,q.guid,q.bar)
                if same==false or (q.id and q.id~=id) or (q.start and not within(q.finish-q.start,r.rc.orbDur)) then
                    conflict=true
                elseif not q.invalid then
                    if q.start and math.abs(q.start-c.t)<.15 then
                        exact[#exact+1]={u,origin.guid or q.guid,origin.bar or q.bar,q.start-ns.enc.t0,q.finish-ns.enc.t0}
                    elseif not q.start and same and (origin.spell==id or q.id==id or lib.query(UnitShouldDisplaySpellTargetName,u)==true) then
                        estimated[#estimated+1]={u,origin.guid or q.guid,origin.bar or q.bar,c.s,c.s+r.rc.orbEstimate}
                    end
                end
            end
        end
        if conflict then note("orb","aliasConflict") end
        for _,list in ipairs({exact,estimated}) do
            table.sort(list,function(a,b) return a[1]<b[1] end)
            for _,v in ipairs(list) do
                if ns.PhaseFromCast(r.boss,"orb",v[1],v[2],v[3],v[4],v[5],list==estimated) then return true end
            end
        end
        return #exact+#estimated>0 or not conflict
    end

    function mod3487.yell(r)
        if r.s.pending and ns.TrialOn(R3487.trial) then r.s.yell=ns.Now() end
    end

    function mod3487.discardPending(r)
        r.s.yell=nil
        if r.s.c then r.s.c.door=nil end
    end

    function mod3487.cast(r, short, unit, guid, hostile, level, spell, bar,npc,linked)
        local rc, st = r.rc, r.s
        if st.finished or not isCastEvent(short) then return end
        -- Time Stop and Open Portal are terminal in all 13 observed kills.
        -- Do not infer the end from a long cast or a missing second orb.
        local success=short=="SUCCEEDED"
        local terminal=success and (spell==1297966 or spell==1297971) or short=="START" and (spell==1297971
            or not spell and linked==boss.queryStart and lib.query(ns.PublicCreature,unit)==boss.milestones[1].npc)
        -- D08: both spell IDs hidden. Only retire forecasts after a successful
        -- five-second cast on the same bar following a late orb and a yell.
        local door=st.c and st.c.door and st.c.units[unit] and st.c.door[unit]
        if success and door then
            local match=lib.sameCast(door,guid,bar)
            if spell~=nil or match==false then st.c.door=nil
            elseif match and within(ns.Now()-st.c.s,{4.85,5.15}) then terminal=true end
        end
        local command=success and spell==r.boss.byKey.advance.spell
        if terminal or command then
            if hostile~=true or not source(r,unit) or not ns.TrialOn(R3487.trial) then return end
            if terminal then
                st.finished,st.pending,st.c=true,nil,nil
                note("advance","terminal")
                for _,key in ipairs(rc.drives) do lib.qClear(r,R3487,key,"terminal",ns.Now()) end
            elseif st.pending or st.unpaired then
                st.pending,st.unpaired=nil,nil
                note("advance","lateAdvance")
                lib.qConsume(r,R3487,"advance","command",ns.Now())
            end
            return
        end
        if not bossLevel(r, short, hostile, level) then return end
        local orb=r.boss.byKey.orb.spell
        local pending=st.c and st.c.origins
        if pending and success then
            if lib.sameCast(pending[unit] or st.c,guid,bar)==false then return end
            if spell and spell~=orb then return end
        end
        local c, what, d = castStep(r, short, unit, guid)
        if short=="START" and st.c then
            if spell~=nil then st.c.door=nil
            elseif what=="start" and st.pending and st.yell and st.yell>st.pending+rc.orbDur[2]
                and within(c.s-st.yell,{0,6.2}) and ns.TrialOn(R3487.trial) then
                c.door={}
            end
            -- A target and a plate can finish in either order. Never
            -- compare a token's bar number against its other alias.
            local group=st.c.door
            if group and ns.Now()-st.c.s<=.15 and (bar or guid) and source(r,unit) then
                local q=ns.ReadPhaseTimes(unit,false)
                local origin={guid=guid,bar=bar}
                if not q.invalid and (not q.id or q.id==boss.queryStart)
                    and lib.sameCast(origin,q.guid,q.bar)~=false then group[unit]=origin end
            end
        end
        if short=="START" and st.pending and st.c and within(st.c.s-st.pending,rc.pairedGap) then
            c=st.c
            c.origins=c.origins or {}
            c.origins[unit]={guid=guid,bar=bar,spell=spell}
            if spell and spell~=orb and not c.notOrb then
                c.notOrb=true
                note("orb","otherCast")
            end
            if what~="start" then return end
            local anchor = st.pending
            lib.later(r, rc.pairedCheck, function(rr)
                if rr.s.pending ~= anchor or rr.s.c ~= c then return end
                rr.s.pending = nil
                if c.notOrb then return end
                local ok,result=pcall(pairedBar,rr,c)
                if not ok then ns.Monitor("phaseError","handler")
                elseif result==false then c.recheck=true;return end
                lib.emit(rr, R3487, "orb", "paired", nil, "live", c.s)
            end)
        end
        if what ~= "done" or c.notOrb then return end
        if not within(d, rc.orbDur) then
            if d > rc.orbDur[2] then st.pending = nil end
            return
        end
        if c.recheck then
            if not source(r,unit) then return end
            note("orb","durationRecovered")
        end
        st.unpaired=nil
        local s = c.s
        if st.last ~= nil and s - st.last < rc.orbDedupe - EPS then return end
        local dt, kind = s - (st.last or 0), nil
        for _, g in ipairs(rc.gaps) do
            if g[1] == st.kind and within(dt, { g[2], g[3] }) then kind = g[4]; break end
        end
        st.last, st.kind, st.n = s, kind or "x", st.n + 1
        local ph = "o" .. st.n
        if st.pending and not c.origins and kind == "2" then lib.emit(r, R3487, "orb", "paired", nil, "live", s) end
        st.pending = nil
        if not kind then
            local offs = {}
            for i, o in ipairs(rc.nextUnknown) do offs[i] = { o[1], o[2], false, 0 } end
            qAppend(r, R3487, "orb", "unknown", ph, s, offs, REPLACE)
            return
        end
        -- Late pairs sometimes lose their second orb. Keep its bar. A real
        -- cast takes precedence over the conditional charge warning.
        if kind == "1" and s >= 120 then
            st.pending = s
            lib.later(r, math.max(0, s + 23.12 - ns.Now()), function(rr)
                if rr.s.pending ~= s or rr.s.c then return end
                rr.s.unpaired=true
                qAppend(rr, R3487, "advance", "unpaired", ph, s, { { 23.25, 35.1 } }, REPLACE)
            end)
        end
        for _, key in ipairs({ "orb", "advance", "tempest", "cascade" }) do
            local offs = rc.after[kind][key]
            if st.pending and key == "orb" then
                offs = { { offs[1][1], offs[1][2], false, 0 }, offs[2], offs[3] }
            end
            qAppend(r, R3487, key, "orb" .. kind, ph, s, offs, REPLACE)
        end
    end
    mod3487.tokenGone = candGone
    return boss, mod3487
end)

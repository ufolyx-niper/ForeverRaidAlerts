local _, ns = ...
ns.DefineBoss(3339, function(lib)
    local function T(zh, en) return { zh = zh, en = en } end
    local TAIL = "尾项窗口-1.6.5.json"
    local COV = "海加尔窗口-1.6.4.json"
    local MAP = 2981

    -- 3339 Time-Lost Battalion. Three bosses swap by health; their abilities count from the moment each one enters. The add wave is a cycle from the
    -- recorded yells; Avalanche Wave and Boulder Toss are planned by the yell recognition (RecogYell) and are empty lists until it fires.
    local join, leave = { 50, false, T("留意援军", "Boss joining") }, { 40, false, T("即将退场", "Boss leaving") }
    local late = { 10, false, T("或有援军", "Boss joining?") }
    local boss = {
        queryStart=1290729,
        auditAuras={1290729},
        addWait={key="bear",window="avalanche",hold=.1,limit=.2},
        teamRoute="team",
        raidList={ids={1290729,1313330,1313152,1294208}, possible={includeDispelTypes={Curse=true,Magic=true,Poison=true}}},
        id = 3339, map = MAP, zh = "迷时军团", en = "Time-Lost Battalion",
        milestones = {
            [1] = { npc = 250080, join, leave, late },
            [2] = { npc = 250081, join, leave, late },
            [3] = { npc = 261790, join, leave },
        },
        roster = { { zh = "巴萨图斯", en = "Basaltus" }, { zh = "瓦洛里安", en = "Vaelorian" }, { zh = "阿斯特蕾亚", en = "Astraea" } },
        targets = { shield = { "aegisnow", 1291148, 1291149 }, paired = "aegis" },
        -- 1.6.4: Boulder Toss and Avalanche Wave are told apart by when the monster yell arrives (only the arrival time is used, never the text).
        -- A yell 0.24 to 0.42 s before the cast start: Boulder Toss. A yell 0.06 to 0.27 s after the start: Avalanche Wave; with no yell, a cast
        -- still pending 3.3 s later also needs a recent confirmed rock-phase cast. The offsets are cast start to the next cast start (public fights).
        recog = {
            drives = { "kindling", "avalanche", "boulder", "curse", "meta", "metaend", "aegis" },
            yellBefore = { 0.24, 0.42 }, yellAfter = { 0.06, 0.27 }, fallback = 3.3, phaseProof = 34,
            -- 1.6.5: a boss level cast that succeeds after 1.5 s is Fel Kindling, after 3.0 s Metamorphosis (public fights: 1.49 to 1.53 and 2.98 to 3.02 s).
            -- Fel Kindling corrects the first Metamorphosis that is still to come (offset from the cast start, WCL 2026-12-15); Metamorphosis plans the end
            -- of the form from the cast start (the end of the form is a key of its own).
            aegisDedupe = 25.0, aegisCycle = 70.0, aegisAfter = { { 41.2, 55.0 }, { 145.6, 168.0 }, { 129.7, 220.0 } },
            kindDur = { 1.35, 1.7 }, metaDur = { 2.9, 3.15 }, metaAfterKindling = { 10.8, 35.2 }, metaEnd = { 14.4, 23.2 },
            -- The Boulder Toss START is not its display/effect ID 1291084.
            rockNPC = 250080,
            -- Opening casts through 20.312; repeat casts from 65.266 in local logs.
            kindNPC = 250081, repeatKindFrom = 65,
            rockSpells = { [1291080]="boulder", [1291107]="avalanche", [1291138]="avalanche", [1291139]="avalanche" },
            lastWave = 1291139,
            avalancheNext = { 25.4, 34.1 },
            boulderAfterAvalanche = { 6.5, 17.4 }, boulderAfterBoulder = { 15.7, 33.1 },
            -- 1.6.5: cast start to the next Mountain's Curse (public: 50 of 61 and 26 of 33 inside); the first curse after the second and later Fel Kindling
            curseAfterBoulder = { 4.2, 13.4 }, curseAfterAvalanche = { 5.1, 14.7 }, curseAfterKindling = { 31.5, 63.1 },
        },
        mechs = {
            -- first 19.9 to 20.5 s; recorded yells are 59.64 to 60.36 s apart (7 recorder fights)
            { key = "bear", spell = 1294092, ownName = true, zh = "小怪波次", en = "Add wave", kind = "cycle", first = { 19.9, 20.5 }, gap = { 60.0, 60.0 },
              bar = true, text = true, sound = true, sev = 2, say = { TANK = "mobsoon", DAMAGER = "mobsoon" }, src = "WoWCombatLog-121226_211157.txt", n = "local log",
              act = { TANK = T("接小怪", "Pick up adds"), HEALER = T("盯副坦，准备解毒", "Watch off-tank, prep poison cleanse"), DAMAGER = T("小怪优先，断弓手", "Kill adds, kick archers") } },
            { key = "kindling", spell = 1290729, zh = "邪能薪火", en = "Fel Kindling", onSignal = true, caution = 8, prepare = T("准备分散", "Watch marks, prep spread"), kind = "list", times = { { 10.9, 17.4 }, { 155.4, 241.3 } },
              bar = true, text = true, sound = true, sev = 2, say = { HEALER = "dispelnow", ALL = "scatter" }, src = TAIL, n = 14,
              act = { HEALER = T("出魔法再驱散", "Dispel after magic appears"), ALL = T("分散", "Spread") } },
            { key = "meta", spell = 1291019, zh = "恶魔变形", en = "Metamorphosis", onSignal = true, caution = 0, prepare = T("留减伤，准备分散", "Save defensives, prep spread"), kind = "list", times = { { 30.0, 52.6 }, { 178.5, 263.2 } },
              bar = true, text = true, sound = true, sev = 2, say = { HEALER = "aesoon", ALL = "scatter" }, src = TAIL, n = 14,
              act = { TANK = T("分散，开减伤", "Spread, use defensive"), HEALER = T("分散，群疗", "Spread, raid heals"), ALL = T("分散", "Spread") } },
            -- 1.6.5: the end of the form is its own key (it was a follow-up of Metamorphosis, which put its start at the lower edge of a window that is
            -- 22 s wide, long before the form began). Fixed table: the end of the form from the pull, public fights; the recognition of the cast of
            -- Metamorphosis corrects the round that is still to come.
            { key = "metaend", spell = 1291019, ownName = true, zh = "变形结束", en = "Metamorphosis ends", caution = 12, prepare = T("注意仇恨", "Watch threat after form"), kind = "list", times = { { 46.5, 61.5 }, { 182.9, 276.1 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, role = { TANK = true }, voice = "swapsoon", src = TAIL, n = 14,
              act = { TANK = T("清仇恨后接怪", "Pick up after threat reset") } },
            -- public 36.2 to 50.6 s, local log 48.2 to 55.5 s
            { key = "basaltus", zh = "巴萨图斯上场", en = "Basaltus enters", caution = 0, prepare = T("准备接战", "Watch for new boss"), kind = "list", times = { { 36.2, 55.5 } },
              stage = "prepare", bar = false, text = true, sound = true, sev = 2, lead = 25, say = { TANK = "swapsoon", DAMAGER = "phasechange" }, src = COV, n = 14, guess = true,
              act = { TANK = T("准备接怪", "Prep to grab new boss"), HEALER = T("准备解咒", "Prep decurse"), DAMAGER = T("按约定转火", "Swap as assigned") } },
            -- 1.6.5: a mechanism of its own (it was a follow-up of Basaltus enters, which gave one curse a fight of the 7 to 8 there are). The first one is counted
            -- from the pull; the next ones come after every Boulder Toss and Avalanche Wave that is recognised, the first one of the later cycle after the Fel Kindling
            { key = "curse", spell = 1313152, zh = "山脉诅咒", en = "Mountain's Curse", kind = "list", times = { { 39.0, 64.4 } },
              bar = true, text = true, sound = false, sev = 2, lead = 25, role = { HEALER = true }, src = COV, n = 14,
              act = { HEALER = T("先解巨石路线上的人", "Decurse boulder path first") } },
            -- public 87.9 to 128.7 s, local log 121.8 to 151.3 s
            { key = "astraea", zh = "阿斯特蕾亚上场", en = "Astraea enters", caution = 0, prepare = T("准备接战", "Watch for new boss"), kind = "list", times = { { 87.9, 151.3 } },
              stage = "prepare", bar = false, text = true, sound = true, sev = 2, lead = 25, say = { TANK = "swapsoon" }, src = COV, n = 14, guess = true,
              act = { TANK = T("准备接怪", "Prep to grab new boss"), HEALER = T("留减伤，准备群疗", "Save defensives, prep raid heals"), DAMAGER = T("准备打盾", "Prep to break shield") } },
            { key = "aegis", spell = 1291148, zh = "棱彩神盾", en = "Prismatic Aegis", textSlot = "aegis", caution = 0, prepare = T("出盾再打", "Wait for shield, then swap"), kind = "list", times = { { 114.5, 160.3 }, { 157.1, 248.8 }, { 335.8, 362.6 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, say = { DAMAGER = "attackshield", HEALER = "aesoon", TANK = "attackshield" }, src = TAIL, n = 14, guess = true,
              act = { TANK = T("稳住，躲圈", "Hold boss, avoid ground"), HEALER = T("群疗，躲圈", "Raid heals, avoid ground"), DAMAGER = T("打盾", "Break shield") } },
            -- public 143.2 to 227.3 s, local log 201.1 to 246.0 s
            { key = "return", zh = "瓦洛里安回场", en = "Vaelorian returns", caution = 0, prepare = T("准备接战", "Watch for boss return"), kind = "list", times = { { 143.2, 246.0 } },
              stage = "prepare", bar = false, text = true, sound = true, sev = 2, lead = 25, say = { TANK = "swapsoon" }, src = COV, n = 14, guess = true,
              act = { TANK = T("准备接怪", "Prep to retake boss"), HEALER = T("留意新坦克", "Watch new tank"), DAMAGER = T("接稳再打", "Wait for tank threat") } },
            { key = "bouldernow", onCue={TANK="faceAway", ALL="sideBoulder"}, spell = 1291084, zh = "投掷巨石", en = "Boulder Toss", kind = "live",
              text = true, sound = true, sev = 3, voice = "frontal", src = COV, n = 14,
              act = { TANK = T("背对人群", "Face boss away"), ALL = T("横移", "Sidestep") } },
            { key = "avalanchenow", spell = 1291107, zh = "雪崩之浪", en = "Avalanche Wave", kind = "live",
              text = true, sound = true, sev = 3, voice = "pushbackincoming", src = COV, n = 14,
              act = { HEALER = T("防击飞，准备群疗", "Knockback soon, prep raid heals"), ALL = T("防击飞", "Knockback soon, hold position") } },
            -- Same phase: 14 public first-to-second intervals, 25.456 to 34.032 s.
            { key = "avalanche", spell = 1291107, ownName = true, zh = "下一次雪崩", en = "Next avalanche", kind = "list", times = {},
              bar = true, text = false, sound = false, sev = 2, lead = 25, src = COV, n = 14 },
            -- planned after a recognition: after an avalanche {6.5, 17.4}, after a boulder {15.7, 33.1}
            { key = "boulder", spell = 1291084, ownName = true, zh = "下一次巨石", en = "Next boulder", kind = "list", times = {},
              bar = true, text = false, sound = false, sev = 2, lead = 25, role = { TANK = true }, src = COV, n = 14 },
            -- 1.6.5: the channel of the boss (first valid arrival, 25 s dedupe); the voice is the one of aegis
            { key = "aegisnow", spell = 1291148, ownName = true, zh = "棱彩神盾", en = "Prismatic Aegis", textSlot = "aegis", kind = "live",
              text = true, sound = true, sev = 3, say = { DAMAGER = "attackshield", HEALER = "aesoon", TANK = "attackshield" }, src = TAIL, n = "local log",
              act = { TANK = T("稳住，躲圈", "Hold boss, avoid ground"), HEALER = T("群疗，躲圈", "Raid heals, avoid ground"), DAMAGER = T("打盾", "Break shield") } },
        },
    }
    local EPS, after, bossLevel, candEnd, candStart = lib.EPS, lib.after, lib.bossLevel, lib.candEnd, lib.candStart
    local emit, isCastEvent, plan1, qAppend, qClear = lib.emit, lib.isCastEvent, lib.plan1, lib.qAppend, lib.qClear
    local qConsume, qRefine = lib.qConsume, lib.qRefine

    -- 3339 Time-Lost Battalion. Boulder Toss and Avalanche Wave are told apart by the arrival time of the monster yell (CHAT_MSG_MONSTER_YELL,
    -- ns.RecogYell: the time only, never the text). A yell yellBefore seconds before a cast start: Boulder Toss. A yell yellAfter seconds after
    -- the start: Avalanche Wave. A pending cast only gets a fallback within a proven rock phase. A candidate that is named is never
    -- named again.

    local R3339 = { name = "3339", trial = "recast" }
    local mod3339 = {}

    function mod3339.init(r)
        r.s = { c = nil, yells = {} }
        r.qopt.meta = { nofollow = true }          -- 1.6.5: no follow-up of a Metamorphosis window (the end of the form is a key of its own)
    end

    local function named3339(r, c, kind, why)
        if c.kind or c.rockConflict then return end
        local rc = r.rc
        c.kind = kind
        if why ~= "fallback" then r.s.rockAt = c.s end
        if kind == "boulder" then
            emit(r, R3339, "bouldernow", why, nil, "live", c.s)
            plan1(r, R3339, "boulder", why, c, rc.boulderAfterBoulder)
            plan1(r, R3339, "curse", why, c, rc.curseAfterBoulder)
        else
            emit(r, R3339, "avalanchenow", why, nil, "live", c.s)
            if c.rockID==rc.lastWave then qClear(r, R3339, "avalanche", "last", c.s)
            else plan1(r, R3339, "avalanche", why, c, rc.avalancheNext) end
            plan1(r, R3339, "boulder", why, c, rc.boulderAfterAvalanche)
            plan1(r, R3339, "curse", why, c, rc.curseAfterAvalanche)
        end
    end

    function mod3339.yell(r, now)
        local st, rc = r.s, r.rc
        lib.rememberYell(st.yells, now, 4)
        local c = st.c
        if c and not c.kind then
            local d = now - c.t
            if d >= rc.yellAfter[1] - EPS and d <= rc.yellAfter[2] + EPS then named3339(r, c, "avalanche", "yell_after") end
        end
    end

    -- 1.6.5: Prismatic Aegis is a channel of the boss (CHANNEL_START, 4 of 4 fights); the same channel arrives again on other tokens 6 to 16 s later, so
    -- the first valid arrival counts and the 25 s after it are the same one (an ignored repeat does not move the start). At most two a cycle: more than 70 s
    -- after the one before (or the first of the fight) is the first of the cycle and the next one is expected aegisAfter[1] later, otherwise it is the second
    -- and the next one comes aegisAfter[2] later. Every recognition replaces all the windows of aegis that are still to come.
    local function aegis3339(r, short, hostile, level)
        local st, rc = r.s, r.rc
        if not bossLevel(r, short, hostile, level) then return end
        local t = ns.Now()
        if st.aegisAt ~= nil and t - st.aegisAt < rc.aegisDedupe - EPS then return end
        local first = st.aegisLast == nil or t - st.aegisLast > rc.aegisCycle
        st.rockAt = nil
        st.aegisAt, st.aegisLast = t, t
        st.aegisN = (st.aegisN or 0) + 1
        emit(r, R3339, "aegisnow", "channel", nil, "live", t)
        local offs = first and { rc.aegisAfter[1], rc.aegisAfter[3] } or { rc.aegisAfter[2] }      -- some cycles have only one Aegis
        st.aegisFirst = first and t or nil
        qClear(r, R3339, "aegis", "aegisnow", t)
        qAppend(r, R3339, "aegis", first and "first" or "second", "g" .. st.aegisN, t, offs)
    end

    -- A bar number can be reused after a token change. Only the
    -- supplemental evidence belongs to this particular token lifetime.
    function mod3339.tokenGone(r,u)
        local c=r.s.c
        if c and c.queried and c.queried.unit==u then c.queried=nil end
    end
    function mod3339.discardPending(r)
        if r.s.c then r.s.c.queried=nil end
    end
    function mod3339.failure(r,u)
        mod3339.tokenGone(r,u)
    end

    function mod3339.cast(r, short, unit, guid, hostile, level, spell,bar,source,linked)
        local st, rc = r.s, r.rc
        if short == "CHANNEL_START" then aegis3339(r, short, hostile, level); return end
        if not isCastEvent(short) then return end
        local rock=short=="START" and rc.rockSpells[spell]
        local npc=short=="START" and lib.query(ns.PublicCreature,unit)
        if not (rock and npc==rc.rockNPC and hostile==true and level==nil)
            and not bossLevel(r, short, hostile, level) then return end
        local now = GetTime()
        if short == "START" then
            local c = lib.startCandidate(r, st, guid, unit, now)
            local owner = c or st.c
            if owner and owner.units[unit] then
                if c and not spell and linked==boss.queryStart and npc==rc.kindNPC and ns.TrialOn(R3339.trial)
                    and lib.query(UnitIsPlayer,unit)==false then
                    owner.queried={unit=unit,bar=bar,guid=guid}
                end
                if spell == boss.byKey.kindling.spell or owner.queried then
                    if spell==boss.byKey.kindling.spell then owner.felStart=true end
                    owner.rockConflict=true
                end
                if (spell and spell ~= boss.byKey.kindling.spell) or (npc and npc ~= rc.kindNPC) then
                    owner.felConflict=true
                end
            end
            if rock and not c then c=st.c end
            if not c then return end
            if (npc and npc~=rc.rockNPC) or (spell and not rock) then c.rockConflict=true; return end
            if rock then
                c.rockID=spell
                named3339(r,c,rock,"public")
                return
            end
            if lib.yellCast(st.yells, now, rc.yellBefore) then
                named3339(r, c, "boulder", "yell_before")
                return
            end
            -- A stale token after Metamorphosis is not evidence of a four-second cast.
            -- A fallback never extends the phase proof by itself.
            if st.rockAt and c.s-st.rockAt <= rc.phaseProof then
                after(r, c, rc.fallback, function(rr, cc) named3339(rr, cc, "avalanche", "fallback") end)
            end
        else
            -- 1.6.5: a cast of the boss that ends with a success is a Fel Kindling (a 1.5 s cast) or a Metamorphosis (3.0 s) by its duration. The same
            -- candidate as the boulder and the avalanche: one that is named already is never named again, and the earlier rules go first.
            local c0 = st.c
            if short == "SUCCEEDED" and c0 and not c0.kind and rc.kindDur then
                local d = now - c0.t
                local kind
                if d >= rc.kindDur[1] - EPS and d <= rc.kindDur[2] + EPS then kind = "kindling"
                elseif d >= rc.metaDur[1] - EPS and d <= rc.metaDur[2] + EPS then kind = "meta" end
                if kind then
                    -- A different instant success can arrive during the cast. Only a
                    -- matching public cast GUID proves that it ends this candidate.
                    if kind=="kindling" then
                        if c0.felConflict then
                            local ended=candEnd(st,short,guid,unit,now,true)
                            pcall(ns.RaidTrace,"kind","castConflict",unit,ended~=nil)
                            return
                        end
                        local source=lib.query(ns.PublicCreature,unit)
                        if spell and spell~=boss.byKey.kindling.spell or source and source~=rc.kindNPC then
                            if guid and guid==c0.guid then candEnd(st,short,guid,unit,now,true) end
                            pcall(ns.RaidTrace,"kind",guid and guid==c0.guid and "sameCast" or "unpaired",unit,
                                spell and spell~=boss.byKey.kindling.spell,source and source~=rc.kindNPC)
                            return
                        end
                    end
                    local c = candEnd(st, short, guid, unit, now, true)
                    if c then
                        c.kind = kind
                        st.rockAt = nil
                        -- A known later cast can precede the entire remaining forecast.
                        -- Unknown IDs retain the existing duration-only window.
                        local proof=c.queried
                        local linkedStart=proof and proof.unit==unit and
                            not (proof.guid and guid and proof.guid~=guid or proof.bar and bar and proof.bar~=bar)
                            and (proof.guid and proof.guid~="" and guid==proof.guid or proof.bar and proof.bar==bar)
                        local exact = kind=="kindling" and c.s>=rc.repeatKindFrom and (c.felStart or linkedStart)
                            and spell==boss.byKey.kindling.spell
                            and c.units[unit] and hostile==true and level==-1
                        if kind=="kindling" then
                            if exact and not c.felStart then lib.note(r,R3339,"kindling","linkedStart",c.s) end
                            pcall(ns.RaidTrace,"kind",exact and "eligible" or (c.s>=150 and c.s<=250) and "window"
                                or c.s>=rc.repeatKindFrom and "adjusted" or "early",unit,
                                math.floor(c.s*1000+.5),c.felStart==true,spell~=nil,ns.TrialOn(R3339.trial))
                        end
                        if (kind == "kindling" and (exact or (c.s >= 150 and c.s <= 250)))
                            or (kind == "meta" and (lib.within(c.s, { 29, 54 }) or lib.within(c.s, { 175, 268 }))) then
                            if not st[kind] or c.s - st[kind] > 5 then
                                st[kind] = c.s
                                if kind == "kindling" then
                                    qConsume(r,R3339,kind,"cast_end",c.s,exact and 2 or nil)
                                end
                                emit(r, R3339, kind, "cast", nil, "live", c.s)
                            end
                        end
                        if kind == "kindling" then
                            -- the first Metamorphosis that is still to come comes metaAfterKindling after this cast
                            local g = rc.metaAfterKindling
                            qRefine(r, R3339, "meta", "kindling", nil, c.s + g[1], c.s + g[2], c.s)
                            if c.s > 100 then plan1(r, R3339, "curse", "kindling", c, rc.curseAfterKindling) end      -- the first cycle has its own table
                            -- the end of that form cannot come before the latest Metamorphosis plus its offset: the round of the table before
                            -- that (it starts before the form has even begun) is moved there, so no end of the form is announced early; the
                            -- Metamorphosis itself puts it in its place from its own start
                            if st.aegisFirst then      -- a new cycle: the prediction of a second Aegis in the old one is over
                                qClear(r, R3339, "aegis", "kindling", c.s)
                                qAppend(r, R3339, "aegis", "next", "g" .. st.aegisN .. "n", st.aegisFirst, { rc.aegisAfter[3] })
                                st.aegisFirst = nil
                            end
                            local e = rc.metaEnd
                            if e then qRefine(r, R3339, "metaend", "kindling", nil, c.s + g[2] + e[1], c.s + g[2] + e[2], c.s) end
                        else
                            -- the end of this form: from the start of the cast, merged with the round of the fixed table of the end
                            local g = rc.metaEnd
                            qRefine(r, R3339, "metaend", "meta", nil, c.s + g[1], c.s + g[2], c.s)
                            qConsume(r, R3339, "meta", "meta", c.s)      -- the form has begun: its own bar is over
                        end
                        return
                    end
                end
            end
            candEnd(st, short, guid, unit, now, false)
        end
    end
    return boss, mod3339
end)

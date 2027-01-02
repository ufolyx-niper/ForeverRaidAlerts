local _, ns = ...
ns.DefineBoss(3486, function(lib)
    local function T(zh, en) return { zh = zh, en = en } end
    local WIN = "深穴窗口-1.6.6.json"
    local MAP = 3052

    -- 3486 Elder Tangleclaw. Totemic Resurgence comes at about 30 percent health (92 to 198 s in the records): no bar, a prompt when its totems appear.
    local boss = {
        teamRoute="team",
        raidList={ids={1301177}},
        id = 3486, map = MAP, zh = "长者纠爪", en = "Elder Tangleclaw",
        milestones = {
            [1] = { npc = 259904, solo = true, { 30, "resurgence", T("图腾复苏", "Totems soon"), TANK = T("准备减伤", "Prep defence"), HEALER = T("准备群疗", "Prep healing") } },
        },
        recog = {
            quietGuess = true,
            drives = { "chain", "totem" },
            -- Ordinary to ordinary (50 public intervals + local casts);
            -- revival to ordinary (17 public intervals + 60.644 s local).
            totemGap = { 42.4, 55.2 }, revivalGap = { 60, 68.6 },
            chainGap = { 12.0, 16.2 },          -- measured: Chain Lightning start to the next start
            chainDedupe = 4.0,                 -- engineering: a second cast start within this is the same cast
            fireSize = 10,                     -- engineering: the prompts from damage are for the 10 player instance only (size of the encounter)
            fireSchool = 4, fireDedupe = 4.0, firePrompt = 20,             -- Fire Totem: fire damage on members, no second prompt within 20 s
            frostSchool = 16, waterGap = 8, waterPrompt = 20,              -- Water Totem: frost damage on members after this long without any
            windDedupe = 5, windPrompt = 20,   -- Wind Totem: a channel start of a hostile unit that is not boss level
            -- totems: name plates of hostile units out of combat that are not boss level, counted for plateSettle seconds from the first one
            plateWindow = 0.3, plateSettle = 0.4, plateLost = 1.5, totemDedupe = 30,
            resNeed = 3, resSecond = 10.0, resFrom = 65,                   -- Resurgence: this many plates at once, or a second group this soon after a group (the shortest Summon Totem gap is 42.4 s)
            maxWidth = 6.0,
        },
        mechs = {
            { key = "totem", preCue={DAMAGER="prepareTotem"}, spell = 1298801, zh = "召唤图腾", en = "Summon Totem", textSlot = "totem", caution = 0, prepare = T("图腾出现再打", "Wait for totems"), kind = "list",
              times = { { 12.9, 15.3 }, { 55.9, 69.0, true }, { 100.7, 181.5, true }, { 147.1, 223.7, true }, { 191.8, 268.7, true }, { 246.0, 305.3, true }, { 306.0, 359.0, true }, { 359.0, 415.0, true } }, bar = true, text = true, sound = true, sev = 2, voice = "attacktotem",
              role = { DAMAGER = true },
              src = WIN, n = 26,
              act = { DAMAGER = T("图腾出现再打", "Totems soon, swap once up") } },
            { key = "chain", spell = 1302131, zh = "闪电链", en = "Chain Lightning", kind = "list",
              times = { { 4.4, 6.9 }, { 17.9, 21.7 }, { 31.2, 37.1 }, { 44.7, 52.1 }, { 58.2, 65.4 }, { 72.6, 80.0 }, { 86.3, 94.4 }, { 99.7, 109.1 }, { 113.0, 123.4 }, { 126.4, 137.9 }, { 139.7, 152.0, true }, { 154.3, 165.5 }, { 168.9, 180.0 }, { 182.6, 193.4 }, { 196.9, 207.9 }, { 210.3, 220.0 }, { 225.4, 234.5 }, { 238.7, 249.2 }, { 253.3, 263.7 }, { 266.6, 276.9 }, { 281.1, 289.3 }, { 295.7, 298.0, true } }, bar = true, text = false, sound = false, sev = 1,
              src = WIN, n = 26,
              act = { ALL = T("分散5码以上", "Stay 5+ yards apart") } },
            -- never predicted: the large text and the voice come from a recognition, so there is no bar
            { key = "firetotem", onCue={DAMAGER="totem"}, spell = 1298794, zh = "召唤火图腾", en = "Summon Fire Totem", kind = "live",
              text = true, sound = true, sev = 2, voice = "attacktotem", role = { DAMAGER = true },
              liveText = T("火图腾在场", "Fire Totem up") },
            { key = "totemnow", onCue={DAMAGER="totem"}, spell = 1298801, ownName = true, zh = "图腾出现", en = "Totems appeared", textSlot = "totem", kind = "live",
              text = true, sound = true, sev = 2, voice = "attacktotem", role = { DAMAGER = true },
              act = { DAMAGER = T("先打火图腾", "Swap to totems, Fire first") } },
            { key = "resurgence", onCue={TANK="deepWall",HEALER="deepRaid",DAMAGER="deepFire"}, spell = 1302496, zh = "图腾复苏", en = "Totemic Resurgence", kind = "live",
              text = true, sound = true, sev = 3, say = { TANK = "defensive", HEALER = "aesoon", DAMAGER = "attacktotem" },
              act = { TANK = T("开最大减伤", "Use strongest defensive"), HEALER = T("开团队冷却", "Use raid cooldowns"), DAMAGER = T("先打火图腾", "Swap to totems, Fire first") } },
            { key = "watertotem", spell = 1298797, zh = "召唤水之图腾", en = "Summon Water Totem", kind = "live",
              text = true, sound = false, sev = 1, role = { HEALER = true, DAMAGER = true },
              act = { ALL = T("有人被困再破泡", "Break bubbles to free trapped allies") } },
            { key = "windtotem", onCue={TANK="deepDef",HEALER="deepTank",DAMAGER="deepWind"}, spell = 1298799, zh = "召唤风之图腾", en = "Summon Wind Totem", kind = "live",
              text = true, sound = true, sev = 2, say = { TANK = "defensive" },
              act = { TANK = T("开减伤", "Use defensive"), HEALER = T("盯住坦克", "Watch tank"), DAMAGER = T("打风图腾", "Swap to Wind Totem") } },
        },
    }
    local EPS, emit, isSecret, memberOf = lib.EPS, lib.emit, lib.isSecret, lib.memberOf
    local note, qAdvance, query, unreadable = lib.note, lib.qAdvance, lib.query, lib.unreadable

    -- 3486 Elder Tangleclaw. Chain Lightning (the only cast of the boss body) plans the next one. Prompts: the Fire Totem from the fire damage members take, the Water
    -- Totem from frost damage, the Wind Totem from its channel, Summon Totem and Totemic Resurgence from the name plates that appear together.

    local R3486c = { name = "3486", trial = "recast" }
    local R3486f = { name = "3486", trial = "reraid" }
    local mod3486 = {}

    -- Whether a prompt of the key is sure to reach the player: its recognition switch and its large text are on for this role (a voice alone can be dropped for the
    -- one before it). A result that nobody sees must not hold back the prompt of the other switch.
    local function speaks(r, rule, key)
        local m = r.boss.byKey[key]
        return ns.TrialOn(rule.trial) and ns.db.enabled and m ~= nil and ns.RoleOK(m) and ns.MechOn(r.boss, m, "text") or false
    end

    function mod3486.init(r)
        r.s = { lastChain = nil, lastFire = nil, lastPrompt = nil, lastWater = nil, waterPrompt = nil, lastWind = nil, windPrompt = nil,
            inView = {}, reported = {}, plates = {}, lost = {}, grp = nil, lastGroup = nil, lastTotem = nil, res = nil, resAt = nil }
    end

    -- A plate cluster can be a camera turn. Only use an ordinary pair
    -- inside the opening windows, before revival is possible by this rule.
    local function nextTotem(r,t,revival,plates)
        local st,rc=r.s,r.rc
        if plates then
            if t>=rc.resFrom or st.revivalAt then return end
            local times=r.boss.byKey.totem.times
            if not (lib.within(t,times[1]) or lib.within(t,times[2])) then return end
        end
        if revival then
            if st.revivalAt then return end
            st.revivalAt=t
        else
            if st.ordinaryAt and t-st.ordinaryAt<rc.totemDedupe then return end
            st.ordinaryAt=t
        end
        local gap=revival and rc.revivalGap or rc.totemGap
        st.wave=(st.wave or 0)+1
        lib.qAppend(r,R3486c,"totem",revival and "revived" or plates and "pair" or "summon",
            "t"..st.wave,t,{{gap[1],gap[2],barOnly=true}},lib.REPLACE)
    end

    -- The ten-player Wind check can corroborate the ordinary plate
    -- counter, but never adds a fighting token to that counter.
    local totemIDs = { [267484]=true, [267487]=true, [267488]=true, [267489]=true }
    local function totemPlate(unit,fighting)
        if query(UnitIsPlayer,unit)~=false or query(UnitCanAttack,"player",unit)~=true
            or query(UnitLevel,unit)~=60 or query(UnitClassification,unit)~="normal"
            or type(fighting)~="boolean" then return false end
        local id=query(ns.PublicCreature,unit)
        return not id or totemIDs[id]
    end
    local function reject(r,why)
        local st=r.s
        st.batch=nil
        if not st.reported[why] then
            st.reported[why]=true
            note(r,R3486c,"resurgence",why,ns.Now())
        end
    end
    function mod3486.discardPending(r) r.s.batch=nil end

    local function track(r,unit,fighting)
        local st,rc,t=r.s,r.rc,ns.Now()
        if r.size~=10 or (st.res and st.revivalAt) or not unit:match("^nameplate%d+$") then return end
        local seen=st.inView[unit]
        st.inView[unit]=nil
        if not totemPlate(unit,fighting) then
            if st.batch and st.batch.units[unit] then reject(r,"changed") end
            return
        end
        st.inView[unit]=true
        if seen then st.moved=t;reject(r,"duplicate");return end
        if not ns.db.enabled or not ns.TrialOn("recast") or t<rc.resFrom then return end
        -- Do not count a camera pan as four fresh spawns. Include returns
        -- beyond the ordinary 1.5s lost-plate guard.
        -- D05: three new plates plus Wind between ordinary waves. A recent
        -- removal is not enough to reject a different, independently timed group.
        local between=not st.res and st.lastTotem and lib.within(st.lastTotem,r.boss.byKey.totem.times[2])
            and t-st.lastTotem>rc.resSecond and t-st.lastTotem<rc.totemGap[1]
        if st.moved and t-st.moved<=5 and (not between or t-st.moved<=rc.plateLost
            or st.gone==unit or (st.previousRemoval and t-st.previousRemoval<=5)) then
            reject(r,"returning");return
        end
        local g=st.batch
        if not g or t-g.t>3+EPS then
            g={t=t,n=0,units={},between=between,combat=0}
            st.batch=g
        end
        if t-g.t>rc.plateWindow+EPS or g.n>=4 then
            st.moved=t;reject(r,"mixed");return
        end
        g.n=g.n+1
        g.units[unit]=true
        if fighting then g.combat=g.combat+1 end
    end

    local function checkWind(r,unit,spell)
        local st,rc,t=r.s,r.rc,ns.Now()
        local g=st.batch
        if not g or not g.units[unit] then return end
        if (st.res and st.revivalAt) or not ns.db.enabled or not ns.TrialOn("recast")
            or g.t<=(ns.enc.reserveSince or -1)
            or g.t<=(r.reopened and r.reopened.recast or -1) then return reject(r,"invalidated") end
        -- Idle plates can already have prompted at settlement. Require a
        -- same-group Wind before changing the longer post-revival clock.
        local prompted=st.resAt and math.abs(st.resAt-g.t)<=rc.plateWindow+EPS
        if st.res and not prompted then return reject(r,"again") end
        local full=g.n==4 and (g.combat==4 or prompted)
        if not (full or (g.between and g.n==3)) or t-g.t<rc.plateSettle-EPS or t-g.t>3+EPS then return reject(r,"outside") end
        local id=query(ns.PublicCreature,unit)
        if (spell and spell~=1298962) or (id and id~=267489) then return reject(r,"conflict") end
        local kinds={}
        for u in pairs(g.units) do
            if not st.inView[u] or not totemPlate(u,query(UnitAffectingCombat,u)) then return reject(r,"changed") end
            local npc=query(ns.PublicCreature,u)
            if npc then
                if kinds[npc] then return reject(r,"duplicateNPC") end
                kinds[npc]=true
            end
        end
        st.batch=nil
        nextTotem(r,g.t,true,false)
        if prompted then return end
        st.res,st.resAt,st.lastTotem="strong",g.t,g.t
        local m=r.boss.byKey.resurgence
        -- A target or focus notification may already have played the tank
        -- defensive. Keep the live text without asking for the same clip twice.
        if ns.Role()=="TANK" and (ns.VoiceGapFrom(0,"windtotem") or 0)>0 then
            note(r,R3486c,"resurgence","windAlias",g.t)
            if speaks(r,R3486c,"resurgence") then
                local cue=ns.db.actionText and ns.ResponseText(m.onCue.TANK) or nil
                local shown=ns.Text(ns.SpellName(m),m.sev,m.key,nil,m.spell,cue)
                ns.Out(m.key,1,"text",shown and "show" or "skipped","recog","-")
            end
        else
            emit(r,R3486c,"resurgence","windBatch",nil,"live",g.t)
        end
        if speaks(r,R3486c,"resurgence") then st.lastPrompt=t end
    end

    function mod3486.cast(r, short, unit, guid, hostile, level, spell)
        local rc, st = r.rc, r.s
        if short=="SUCCEEDED" and (spell==r.boss.byKey.totem.spell or spell==r.boss.byKey.resurgence.spell) then
            local npc=query(ns.PublicCreature,unit)
            if hostile==true and query(UnitIsPlayer,unit)==false
                and (npc==r.boss.milestones[1].npc or (not npc and level==-1)) then
                nextTotem(r,ns.Now(),spell==r.boss.byKey.resurgence.spell,false)
            end
        elseif short == "START" then
            local t = lib.sourceEvent(r, st, short, hostile, level, true, "lastChain", rc.chainDedupe)
            if not t then return end
            -- 1.6.5: the rolling table: this cast is a round of the fixed table or follows the one before; the next two rounds are projected, the rest stays
            qAdvance(r, R3486c, "chain", "cast", t, rc.chainGap, { free = true, maxFirst = rc.maxWidth, maxW = rc.maxWidth })
        elseif short == "CHANNEL_START" then
            if hostile==true and level==60 then checkWind(r,unit,spell) end
            local t = lib.sourceEvent(r, st, short, hostile, level, false, "lastWind", rc.windDedupe)
            if not t then return end
            if st.windPrompt ~= nil and t - st.windPrompt < rc.windPrompt - EPS then return end
            st.windPrompt = t
            emit(r, R3486c, "windtotem", "channel", nil, "live", t)
        end
    end

    -- A prompt from damage, in the 10 player instance only.
    local function sized(r, key, verdict, t)
        if r.size == nil then note(r, R3486f, key, "size_unreadable", t)
        elseif r.size ~= r.rc.fireSize then note(r, R3486f, key, "size_" .. tostring(r.size), t)
        else emit(r, R3486f, key, verdict, nil, "live", t) end
    end

    function mod3486.combat(r, unit, school)
        local rc, st = r.rc, r.s
        if memberOf(r, unit, GetTime()) == nil then return end
        local t = ns.Now()
        if school == rc.fireSchool then
            local gapOK = st.lastFire == nil or t - st.lastFire >= rc.fireDedupe - EPS
            st.lastFire = t
            if gapOK and (st.lastPrompt == nil or t - st.lastPrompt >= rc.firePrompt - EPS) then
                st.lastPrompt = t
                sized(r, "firetotem", "fire", t)
            end
        elseif school == rc.frostSchool then
            local gapOK = st.lastWater == nil or t - st.lastWater >= rc.waterGap - EPS
            st.lastWater = t
            if gapOK and (st.waterPrompt == nil or t - st.waterPrompt >= rc.waterPrompt - EPS) then
                st.waterPrompt = t
                sized(r, "watertotem", "frost", t)
            end
        end
    end

    -- The plates of a group are counted plateSettle seconds after the first one. Plates that were taken away just before (a turn of the camera) are not new.
    local function settle3486(r, g)
        local rc, st = r.rc, r.s
        local n = g.n - g.lost
        if n < 2 then return end
        local second = st.lastGroup ~= nil and g.t - st.lastGroup <= rc.resSecond + EPS
        st.lastGroup = g.t
        -- a second group counts only while enough plates stand together: two plates that left for a while and come back are no new totems
        local strong = n >= rc.resNeed
        if second and not strong then
            local stand = 0
            for _ in pairs(st.plates) do stand = stand + 1 end
            second = stand >= rc.resNeed
        end
        if (strong or second) and g.t >= rc.resFrom - EPS then
            -- worked out from two groups: three or more plates at once, later, are still prompted
            if st.res == "strong" or (st.res and not strong) or (st.res and g.t - st.resAt <= rc.resSecond) then note(r, R3486c, "resurgence", "again", g.t); return end
            st.res, st.resAt, st.lastTotem = strong and "strong" or "second", g.t, g.t
            if speaks(r, R3486c, "resurgence") then st.lastPrompt = g.t end        -- the sentence names the Fire Totem: no prompt of its own right after it
            emit(r, R3486c, "resurgence", "plates", nil, "live", g.t)
        elseif st.lastTotem == nil or g.t - st.lastTotem >= rc.totemDedupe - EPS then
            st.lastTotem = g.t
            if speaks(r, R3486c, "totemnow") then st.lastPrompt = g.t end
            emit(r, R3486c, "totemnow", "plates", nil, "live", g.t)
            if n==2 then nextTotem(r,g.t,false,true) end
        end
    end

    function mod3486.plate(r, unit)
        local rc, st = r.rc, r.s
        if isSecret(unit) or type(unit) ~= "string" then unreadable(r, "NAME_PLATE_UNIT_ADDED"); return end
        local hostile = query(UnitCanAttack, "player", unit)
        local level = query(UnitLevel, unit)
        local fighting = query(UnitAffectingCombat, unit)
        track(r,unit,fighting)
        st.plates[unit] = nil
        if hostile == nil or type(level) ~= "number" or fighting == nil then unreadable(r, "NAME_PLATE_UNIT_ADDED"); return end
        if hostile ~= true or level == -1 or fighting ~= false then return end
        lib.plateAdd(r, st, unit, ns.Now(), rc, settle3486)
    end

    function mod3486.tokenGone(r, unit)
        local st=r.s
        if st.inView[unit] then
            st.inView[unit]=nil
            -- Tokens can be recycled on a camera pan. Two removals
            -- within five seconds veto the group even under new names.
            st.previousRemoval,st.removed=st.removed,ns.Now()
            st.moved,st.gone=st.removed,unit
            if st.batch and st.batch.units[unit] then reject(r,"removed") end
        end
        lib.plateGone(r.s, unit)
    end
    return boss, mod3486
end)

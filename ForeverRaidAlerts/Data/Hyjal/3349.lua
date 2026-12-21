local _, ns = ...
ns.DefineBoss(3349, function(lib)
    local function T(zh, en) return { zh = zh, en = en } end
    local COV = "海加尔窗口-1.6.4.json"
    local MAP = 2981
    local FIELD = "2026-12-17" -- Retain earlier samples and include the first local pull.

    -- Keep the original window provenance and widen for 62 additional WCL
    -- pulls (December 17-21). The opening timers are conditional fallbacks.
    local boss = {
        -- Local casts and sources, 2026-12-11 to 17. Public signals only.
        observe={spell=1269868,npc=250079,key="slam",lock=5,span=3},
        id = 3349, map = MAP, zh = "荒野之王", en = "The Wild King",
        milestones = {
            [1] = { npc = 250079, solo = true, { 85, "dreamfall", T("梦境陨落", "Dreamfall"), HEALER = T("准备群疗", "Prep healing") },
                { 65, "convoke", T("留意召唤", "Spirits soon") },
                { 45, "wildformnow", T("野性形态", "Wild form due") } },
        },
        roster = { { zh = "瓦尔德鲁斯·黑棘", en = "Valdrus Blackthorne" } },
        -- Wild Form lasts 15 s. A missing end before the last phase left
        -- up to 8.48 s of silence, so the old 3.3 s test fired prematurely.
        recog = {
            drives = { "pool", "shift", "formskill", "dreamfall", "convoke" },
            earliest=85, longAfter=9, quiet=4.5, cut=41, untilTime=225,
            pool={13.4,16.5},
        },
        brief = {
            TANK = {
                T("重度撕裂会流血，按团队安排换坦。遇到渡鸦防恐惧。", "Swap as assigned for Dire Laceration. Prepare for fear in raven form."),
                T("不要让首领站在绿色水池里，池子会给首领回血。", "Do not let the boss stand in the green pools. They heal the boss."),
                T("变雷霆蜥蜴就拉离人群，防闪电链，躲野蛮猛击。", "When the boss turns lizard, pull it away from the group at once to avoid Chain Lightning. Dodge Savage Slam"),
            },
            HEALER = {
                T("85% 前抬满全团。变雷霆蜥蜴就分散，别等猛击。", "Top up the raid before about 85%. When the boss turns lizard, spread at once. Do not wait for Savage Slam"),
                T("留蓝，约 44% 进入第三阶段，治疗压力最大。", "Save mana. At about 44% the third phase starts and healing pressure is highest."),
                T("恶毒侵染要立刻解毒，不要硬奶。", "Remove Malignancy with a poison dispel at once and do not heal through it."),
            },
            DAMAGER = {
                T("野性之灵到达目标会爆炸，在靠近前击杀。", "A Wild Spirit explodes when it reaches its target. Kill it before it gets close."),
                T("变雷霆蜥蜴就分散防闪电链，别等猛击。蜘蛛打茧，渡鸦防恐惧。", "When the boss turns lizard, spread at once for Chain Lightning. Do not wait for Savage Slam. Break cocoons on spider and prepare for fear on raven"),
                T("看到绿色水池立刻走出，哪怕还能打到首领。", "Leave a green pool at once, even if you could still reach the boss."),
            },
        },
        mechs = {
            { key="slam", spell=1269868, zh="野蛮猛击", en="Savage Slam", kind="live",
              text=true, sound=true, sev=3, voice="watchstep", src=FIELD, n=1,
              act={ ALL=T("躲开野蛮猛击","Dodge Savage Slam") } },
            { key = "shift", spell = 1268815, ownName = true, zh = "变形", en = "Shapeshift", kind = "list", warnBefore = 5,
              times = { { 20.1, 22.2 }, { 55.5, 60.5 }, { 100.5, 106.0 }, { 136.4, 142.0 }, { 173.3, 186.4 }, { 217.5, 221.2 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "phasechange", src = FIELD, n = 15,
              act = { TANK = T("准备变形，若是蜥蜴就拉离人群", "Prepare for Shapeshift. If Lizard, pull it away from the group"), HEALER = T("准备变形，若是蜥蜴就分散", "Prepare for Shapeshift. If Lizard, spread out"), ALL = T("准备变形，若是蜥蜴就分散防闪电链", "Prepare for Shapeshift. If Lizard, spread out for Chain Lightning") },
              follow = {
                  { key = "formskill", spell = 1269904, ownName = true, zh = "形态技能", en = "Form ability", off = { 8.0, 18.2 },
                    bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "specialsoon", src = FIELD, n = 15, guess = true,
                    act = { TANK = T("蜥蜴拉远防闪电链，躲猛击，渡鸦防恐惧", "Lizard, keep it away from the group for Chain Lightning, dodge Slam. Raven, prepare for fear."), HEALER = T("蜥蜴分散防闪电链，躲猛击，渡鸦解恐惧", "Lizard, spread for Chain Lightning, dodge Slam. Raven, dispel fear."), DAMAGER = T("蜥蜴分散防闪电链，躲猛击，蜘蛛打茧，渡鸦防恐惧", "Lizard, spread for Chain Lightning, dodge Slam. Spider, break cocoons. Raven, prepare for fear.") } },
              } },
            -- The first local Dreamfall landed at 40.394 s. Give the team time to prepare.
            { key = "dreamfall", spell = 1269045, zh = "梦境陨落", en = "Dreamfall", caution = 0, prepare = T("85% 前准备团减，抬满全团", "Have raid cooldowns ready before 85%"), kind = "list", threshold=85, lostUntil=53, times = { { 23.0, 94.1 } },
              stage = "prepare", bar = false, text = true, sound = true, sev = 2, lead = 25, voice = "aesoon", src = FIELD, n = 15, guess = true,
              act = { ALL = T("85% 前准备团减，抬满全团", "Have raid cooldowns ready before 85%") } },
            -- First local cast at 110.67 s, spirits from 118.71 s.
            { key = "convoke", spell = 1269047, zh = "召唤众灵", en = "Convoke the Spirits", caution = 0, prepare = T("65% 留意灵魂，出现再转火", "Watch for spirits near 65%. Swap once they appear"), kind = "list", threshold=65, lostUntil=118, times = { { 59.0, 142.6 } },
              stage = "prepare", bar = false, text = true, sound = true, sev = 2, lead = 25, voice = "ghostsoon", src = FIELD, n = 15, guess = true,
              act = { TANK = T("留出风筝路线", "Leave a kiting route"), HEALER = T("抬满被追的人", "Top up the chased player"), DAMAGER = T("立即转火灵魂", "Switch to the spirits now") } },
            { key = "wildformnow", spell = 1269150, zh = "野性形态", en = "Wild Form", kind = "live",
              text = true, sound = true, sev = 3, voice = "phasechange", src = COV, n = 14,
              act = { TANK = T("准备连续换坦", "Get ready to swap repeatedly"), HEALER = T("抬满全团", "Top up the raid"), DAMAGER = T("准备爆发", "Get ready to burst") } },
            -- Pool preparation from the Wild Form start, not its recognition.
            { key = "pool", spell = 1269048, zh = "同化", en = "Assimilation", kind = "list", times = {},
              bar = true, text = true, sound = true, sev = 2, lead = 25, say = { TANK = "moveboss", DAMAGER = "watchstep", HEALER = "watchstep" }, src = COV, n = 14,
              act = { TANK = T("准备拉首领离开绿池", "Green pool soon. Get ready to move boss"), ALL = T("准备避开绿池", "Green pool soon. Get ready to avoid it") } },
        },
    }
    -- Keep the clock until a verified public sample can improve it. A lost
    -- source never turns into zero health or into a second preparation.
    local rule = {name="3349",trial="recast"}
    local mod = {tokenGone=lib.candGone}
    local units = {"boss1","target","focus"}
    local function health()
        if not (CurveConstants and CurveConstants.ScaleTo100 and UnitHealthPercent) then return end
        for _,u in ipairs(units) do
            if lib.query(UnitExists,u)==true and lib.query(UnitCanAttack,"player",u)==true
                and lib.query(ns.PublicCreature,u)==boss.observe.npc then
                local hp=lib.query(UnitHealthPercent,u,false,CurveConstants.ScaleTo100)
                if type(hp)=="number" and hp>0 and hp<=100 then return hp end
            end
        end
    end
    local function endForms(r,why,t)
        if r.s.ended then return end
        for _,key in ipairs({"shift","formskill","dreamfall","convoke"}) do
            lib.emit(r,rule,key,why,nil,"void",t)
        end
        r.s.ended=true
    end
    local function prepare(r,key,hp,t)
        local st=r.s[key]
        if st.done then return end
        local m=boss.byKey[key]
        local clock=m.times[1][1]
        if not st.held and t>=clock then st.done=true;return end
        if not ns.TrialOn(rule.trial) or r.suppressed[key] then
            if st.held then st.done=true end
            return
        end
        if hp then
            st.missing=nil
            if hp<m.threshold then
                -- Do not replay a preparation after a jump past its phase.
                lib.emit(r,rule,key,"passed",nil,"void",t)
                st.done=true
                return
            end
            if hp>m.threshold+3 then
                if not st.held and t>=clock-1 then
                    lib.emit(r,rule,key,"hold",nil,"void",t)
                    st.held=true
                end
                return
            end
        elseif not st.held then
            return
        else
            st.missing=st.missing or t
            if t-st.missing<.8-lib.EPS then return end
            if t+.1>=m.lostUntil then st.done=true;return end
        end
        -- listCue requires a future start. Both are barless preparations.
        lib.emit(r,rule,key,hp and "prepare" or "fallback",{{t+.1,t+4.1}},"plan",t)
        st.done=true
    end
    local function sample(r)
        local t=ns.Now()
        if r.s.ended or t>r.rc.untilTime then return end
        local ok,hp=pcall(health)
        if not ok then hp=nil end
        if hp and hp<=r.rc.cut and t>=r.rc.earliest and ns.TrialOn(rule.trial) then
            endForms(r,"low",t)
            return
        end
        prepare(r,"dreamfall",hp,t)
        prepare(r,"convoke",hp,t)
        lib.later(r,.4,sample)
    end
    function mod.init(r)
        r.s={dreamfall={},convoke={}}
        lib.later(r,.4,sample)
    end

    -- A confirmed different spell or an explicitly empty cast is negative
    -- evidence. An inaccessible field is never compared to a spell or time.
    local function currentStart(c)
        local unknown=false
        for unit in pairs(c.units) do
            local ok,name,_,_,startMS,endMS,_,_,_,spell=pcall(UnitCastingInfo,unit)
            if not ok then
                unknown=true
            else
                local id=ns.pub(spell)
                local first,last=ns.pub(startMS),ns.pub(endMS)
                if id==nil or id==1269150 then
                    if type(first)=="number" and type(last)=="number" then
                        if last-first>=9000 and last>GetTime()*1000 and first/1000>=c.t-.5
                            and first/1000<=GetTime() then return c.s+(first/1000-c.t) end
                    elseif ns.readable(name) or lib.isSecret(name) then
                        unknown=true
                    end
                end
            end
        end
        if unknown then return c.s end
    end
    local function checkLong(r,c)
        if r.s.wild then return end
        local t=ns.Now()
        local start=c.s
        if c.repeated then
            local wait=c.repeated+r.rc.quiet-GetTime()
            if wait>lib.EPS then lib.after(r,c,wait,checkLong);return end
            start=currentStart(c)
            if not start then r.s.c=nil;return end
            local remain=start+r.rc.longAfter-t
            if remain>lib.EPS then lib.after(r,c,remain,checkLong);return end
        end
        if t-start>=15 then r.s.c=nil;return end
        r.s.wild=true
        endForms(r,"long",start)
        lib.emit(r,rule,"wildformnow","long",nil,"live",start)
        local cue=math.max(start+r.rc.pool[1],t+.1)
        if cue<start+15.38 then
            lib.emit(r,rule,"pool","long",{{cue,start+r.rc.pool[2]}},"plan",start)
        end
    end
    function mod.cast(r,short,unit,guid,hostile,level)
        local st=r.s
        if st.wild or not lib.isCastEvent(short) then return end
        local now=GetTime()
        if short~="START" then
            lib.candEnd(st,short,guid,unit,now,false)
            return
        end
        if ns.Now()<r.rc.earliest or not lib.bossLevel(r,short,hostile,level) then return end
        local id=lib.query(ns.PublicCreature,unit)
        if id and id~=boss.observe.npc then return end
        -- Anonymous duplicate starts on target, boss or a plate can be more
        -- than 4.3 s apart during this 15 s cast. Never move the first start.
        local c=st.c
        if c and (not guid or not c.guid) and now-c.t<r.rc.longAfter then
            c.units[unit]=true
            if now-c.t>lib.JOIN_WINDOW then c.repeated=now end
            return
        end
        local candidate,new=lib.candStart(r,st,guid,unit,now)
        if new then lib.after(r,candidate,r.rc.longAfter,checkLong) end
    end
    return boss,mod
end)

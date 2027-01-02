local _, ns = ...
ns.DefineBoss(3349, function(lib)
    local function T(zh, en) return { zh = zh, en = en } end
    local COV = "海加尔窗口-1.6.4.json"
    local MAP = 2981
    local FIELD = "2026-12-17" -- Retain earlier samples and include the first local pull.

    -- Keep the original window provenance and widen for 62 additional WCL
    -- pulls (December 17-21). The opening timers are conditional fallbacks.
    local boss = {
        study={limit=48,earlyCode="beforePhase",earlyLimit=8,aggregate={hiddenSuccess=true},codes={beforePhase=true,hiddenSuccess=true,disabled=true,
            suppressed=true,stale=true,badUnit=true,sourceMissing=true,sourceConflict=true,phaseAge=true,
            duplicate=true,anchor=true,noAnchor=true,early=true,late=true,scheduled=true,declined=true}},
        -- Local casts and sources, 2026-12-11 to 17. Public signals only.
        observe={spell=1269868,npc=250079,key="slam",lock=5,span=3},
        teamRoute="team",
        raidList={ids={1327369}},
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
            drives = { "chain", "pool", "shift", "formskill", "dreamfall", "convoke" },
            -- Local repeats reached 12.139 s. The public replay also has
            -- 34.084 -> 47.271 (13.187 s). Keep the original 30 s form limit.
            slamWindow={first={12,17},gap={8,13.2},duration={2.8,3.2},limit=30},
            earliest=85, longAfter=9, quiet=4.5, cut=41, untilTime=225,
            pool={13.4,16.5}, chain={26.5,32}, yellGap={5.9,6.25}, yellLag=.5,
            -- A confirmed phase can supply three silent estimates.
            -- Only an identified chain success can recalibrate the next bar.
            sampleSpells={1269603,1269624},
            repeatBar={key="chain",phaseSpell=1269150,spell=1269904,phaseAge={12,18},
                       phaseCast={14.75,15.25},reserve={{23,32},{35.9,45.8},{47.9,56.7}},
                       first=10,after=26,limit=180,gap={10,17},label=T("~闪电链","~Chain Lightning")},
            formHints={
                [1268815]={zh="蜘蛛形态",en="Spider Form"},
                [1268774]={zh="恐惧渡鸦形态",en="Dread Raven Form",voice="fearsoon",action=true},
                [1268826]={zh="雷霆蜥蜴形态",en="Thunder Lizard Form",voice="scattersoon",tank="moveboss",action=true},
            },
            forms={
                [1268815]={ALL=T("打茧", "Break cocoons")},
                [1268774]={ALL=T("准备防恐惧", "Prep for fear")},
                [1268826]={TANK=T("拉离人群", "Pull boss from raid"),ALL=T("分散", "Spread")},
            },
        },
        mechs = {
            { key="slam", spell=1269868, zh="野蛮猛击", en="Savage Slam", kind="list", times={}, bar=true,
              text=true, sound=true, sev=3, voice="watchstep", src=FIELD, n=1,
              act={ ALL=T("躲开", "Dodge Slam") } },
            { key = "shift", tone = "info", noAlertIcon = true, spell = 1268815, ownName = true, zh = "变形", en = "Shapeshift", kind = "list", warnBefore = 5,
              times = { { 20.1, 22.2 }, { 55.5, 60.5 }, { 100.5, 106.0 }, { 136.4, 142.0 }, { 173.3, 186.4 }, { 217.5, 221.2 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "phasechange", src = FIELD, n = 15,
              act = { TANK = T("蜥蜴拉远", "If Lizard, move boss out"), HEALER = T("蜥蜴就分散", "If Lizard, spread"), ALL = T("蜥蜴就分散", "If Lizard, spread") },
              follow = {
                  { key = "formskill", noAlertIcon = true, spell = 1269904, ownName = true, zh = "形态技能", en = "Form ability", off = { 8.0, 18.2 },
                    bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "specialsoon", src = FIELD, n = 15, guess = true,
                    act = { TANK = T("先看形态", "Unknown form, check"), HEALER = T("先看形态", "Unknown form, check"), DAMAGER = T("先看形态", "Unknown form, check") } },
              } },
            -- The first local Dreamfall landed at 40.394 s. Give the team time to prepare.
            { key = "dreamfall", spell = 1269045, zh = "梦境陨落", en = "Dreamfall", caution = 0, prepare = T("85%前备团减、抬满", "Prep raid CDs before 85%"), kind = "list", threshold=85, lostUntil=53, times = { { 23.0, 94.1 } },
              stage = "prepare", bar = false, text = true, sound = true, sev = 2, lead = 25, voice = "aesoon", src = FIELD, n = 15, guess = true,
              act = { ALL = T("85%前备团减、抬满", "Prep raid CDs before 85%") } },
            -- First local cast at 110.67 s, spirits from 118.71 s.
            { key = "convoke", spell = 1269047, zh = "召唤众灵", en = "Convoke the Spirits", caution = 0, prepare = T("65%出灵魂再转火", "Swap only when spirits spawn at 65%"), kind = "list", threshold=65, lostUntil=118, times = { { 59.0, 142.6 } },
              stage = "prepare", bar = false, text = true, sound = true, sev = 2, lead = 25, voice = "ghostsoon", src = FIELD, n = 15, guess = true,
              act = { TANK = T("留风筝路线", "Leave kiting path"), HEALER = T("抬满被追者", "Top chased player"), DAMAGER = T("打灵魂", "Swap to spirits now") } },
            { key = "wildformnow", spell = 1269150, zh = "野性形态", en = "Wild Form", kind = "live",
              text = true, sound = true, sev = 3, voice = "phasechange", src = COV, n = 14,
              act = { TANK = T("准备连续换坦", "Prep repeated swaps"), HEALER = T("抬满全团", "Top raid"), DAMAGER = T("准备爆发", "Prep burst") } },
            -- 75 public pulls, 17-21 Dec. No repeat without another anchor.
            { key="chain", spell=1269904, ownName=true, zh="首次闪电链", en="First Chain Lightning soon",
              kind="list", times={}, warnBefore=3, bar=true, text=true, sound=true, sev=2,
              voice="scatter", lead=25, src="2026-12-21", n=75, guess=true,
              act={ALL=T("分散，留意灵魂", "Spread, watch spirits")} },
            -- Pool preparation from the Wild Form start, not its recognition.
            { key = "pool", spell = 1269048, zh = "同化", en = "Assimilation", kind = "list", times = {},
              bar = true, text = true, sound = true, sev = 2, lead = 25, say = { TANK = "moveboss", DAMAGER = "watchstep", HEALER = "watchstep" }, src = COV, n = 14,
              act = { TANK = T("拉出绿池，防恐惧", "Boss off green pool, prep for fear"), ALL = T("躲绿池，防恐惧", "Avoid green pool, prep for fear") } },
        },
    }
    -- Keep the clock until a verified public sample can improve it. A lost
    -- source never turns into zero health or into a second preparation.
    local rule = {name="3349",trial="recast"}
    local mod = {}
    function mod.tokenGone(r,unit)
        lib.candGone(r,unit)
        local c=r.s.c
        if c and c.aliasBars then c.aliasBars[unit]=nil end
        if r.s.sources[4]==unit then r.s.sources[4]=nil end
        if r.s.strikes then lib.candGone(r,unit,r.s.strikes) end
    end
    function mod.plate(r,unit)
        if not lib.isSecret(unit) and type(unit)=="string" and unit:match("^nameplate%d+$")
            and lib.query(ns.PublicCreature,unit)==boss.observe.npc then r.s.sources[4]=unit end
    end
    local function endForms(r,why,t)
        if r.s.ended then return end
        for _,key in ipairs({"shift","formskill","dreamfall","convoke"}) do
            lib.emit(r,rule,key,why,nil,"void",t)
        end
        if r.s.shape then ns.TimelineVoid(boss,"slam") end
        ns.enc.formAction=nil;ns.enc.pendingForm=nil
        r.s.ended=true
    end
    local function bands(r,hp,why)
        for _,key in ipairs({"dreamfall","convoke"}) do
            local limit=boss.byKey[key].threshold
            ns.HPTrace(key,why or (r.s[key].done and "ended") or
                (not hp and "missing") or (hp<limit and "passed") or (hp>limit+3 and "above") or "near")
        end
    end
    local function sample(r)
        local t=ns.Now()
        if r.s.ended or t>r.rc.untilTime then pcall(bands,r,nil,r.s.ended and "ended" or "expired");return end
        local ok,hp=pcall(lib.readHP,r.s.sources,boss.observe.npc)
        if not ok then ns.Monitor("recogError","healthRead");hp=nil end
        if hp and hp<=r.rc.cut and t>=r.rc.earliest and ns.TrialOn(rule.trial) then
            pcall(bands,r,nil,"halted")
            endForms(r,"low",t)
            return
        end
        pcall(bands,r,hp,not ok and "failed" or nil)
        lib.prepareHealth(r,rule,"dreamfall",hp,t,3,.8)
        lib.prepareHealth(r,rule,"convoke",hp,t,3,.8)
        lib.later(r,.4,sample)
    end
    function mod.init(r)
        r.s={dreamfall={},convoke={},sources={"target","focus","boss1"}}
        lib.later(r,.4,sample)
    end

    -- A confirmed different spell or an explicitly empty cast is negative
    -- evidence. An inaccessible field is never compared to a spell or time.
    local function currentStart(c)
        local unknown,failed=false,false
        for unit in pairs(c.units) do
            local ok,name,_,_,startMS,endMS,_,_,_,spell=pcall(UnitCastingInfo,unit)
            if not ok then failed=true;ns.Monitor("recogError","castRead") end
            if ok then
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
        return nil,failed
    end
    local function confirm(r,start,t,why)
        if r.s.wild or not ns.TrialOn(rule.trial) then return end
        if r.reopened and r.reopened.recast and start<=r.reopened.recast then return end
        r.s.wild=true
        r.s.wildStart=start
        endForms(r,why,start)
        local cue=math.max(start+r.rc.pool[1],t+.1)
        local planned
        if cue<start+15.38 then
            planned=lib.emit(r,rule,"pool",why,{{cue,start+r.rc.pool[2]}},"plan",start)
        end
        local chain=r.rc.chain
        lib.emit(r,rule,"chain",why,{{start+chain[1],start+chain[2]}},"plan",start)
        lib.emit(r,rule,"wildformnow",why,nil,"live",start,planned and "pool" or nil)
    end
    -- A failed event may belong to another spell on the same unit.
    -- Only after such an event do we need positive evidence at the decision.
    local function failureNote(c,why)
        if not c[why] and ns.ClockNote then
            c[why]=true
            pcall(ns.ClockNote,"wildformnow",why)
        end
    end
    -- Use a token's own handle only after its public clock matched the original.
    local function sameFormCast(c,unit,guid,bar)
        local alias=c.aliasBars and c.aliasBars[unit]
        if alias then return lib.sameCast({guid=c.guid,bar=alias},guid,bar) end
        return lib.sameCast(c,guid,bar)
    end
    local function originalStillActive(r,c)
        if not c.uncertain then return true end
        for u in pairs(c.units) do
            local q=ns.ReadPhaseTimes(u,false)
            local same=sameFormCast(c,u,q.guid,q.bar)
            local npc=lib.query(ns.PublicCreature,u)
            if not q.invalid and (not npc or npc==boss.observe.npc)
                and (not q.id or q.id==r.rc.repeatBar.phaseSpell) and same~=false
                and (not q.start or math.abs(q.start-c.t)<=.5 and q.finish-q.start>=r.rc.longAfter)
                and (same or q.start or q.id==r.rc.repeatBar.phaseSpell) then
                failureNote(c,"wildFailLive")
                return true
            end
        end
        failureNote(c,"wildFailUnclear")
        return false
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
        if t-start>=15 or not originalStillActive(r,c) then r.s.c=nil;return end
        confirm(r,start,t,"long")
    end

    -- Distinct from the existing permissive long-cast fallback. A public
    -- spell alone cannot move a phase before the ordinary confirmation.
    local function exactStart(r,c)
        local u=c.origin
        if r.s.wild or r.s.c~=c or c.repeated or c.uncertain or not c.units[u]
            or not ns.TrialOn(rule.trial) or lib.query(ns.PublicCreature,u)~=boss.observe.npc
            or lib.query(UnitIsPlayer,u)~=false or lib.query(UnitCanAttack,"player",u)~=true then return end
        local q=ns.ReadPhaseTimes(u,false)
        if q.id==r.rc.repeatBar.phaseSpell and q.start and math.abs(q.start-c.t)<=.15
            and lib.within(q.finish-q.start,{14.75,15.25}) and lib.sameCast(c,q.guid,q.bar)==true then
            confirm(r,c.s,ns.Now(),"verified")
        end
    end
    local function early(r,c,why)
        if r.s.wild or r.s.c~=c or not ns.TrialOn(rule.trial) then return end
        local id=lib.query(ns.PublicCreature,c.origin)
        if id and id~=boss.observe.npc then r.s.c=nil;return end
        if why=="public" and not lib.sameSource(r.s.sources,c.origin,boss.observe.npc) then return end
        if not c.units[c.origin] or c.repeated or not originalStillActive(r,c) then return end
        local start,failed=currentStart({units={[c.origin]=true},s=c.s,t=c.t})
        if failed then return end -- keep the independent long-cast check
        if not start or math.abs(start-c.s)>.5 then r.s.c=nil;return end
        confirm(r,start,ns.Now(),why)
    end
    function mod.yell(r,now)
        local st=r.s
        if st.wild or not ns.TrialOn(rule.trial) then return end
        local prev=st.yell
        st.yell=now
        local gap=r.rc.yellGap
        local c=st.c
        if r.reopened and r.reopened.recast and c and c.s<=r.reopened.recast then return end
        if not prev or not c or now-prev<gap[1] or now-prev>gap[2] then return end
        if c.middle==prev then
            early(r,c,"yells")
        elseif now>=c.t and now-c.t<=r.rc.yellLag then
            c.middle=now
            -- Let a pending third yell settle inside the existing follow window.
            ns.enc.pendingForm={mech=boss.byKey.formskill,untilTime=ns.Now()+gap[2]+.1}
        end
    end
    -- A three-second shift alone does not identify the animal. Only a
    -- lizard or a second three-second cast in its attack band predicts a bar.
    local function slamTiming(r,short,unit,guid,hostile,level,spell)
        local st,w=r.s,r.rc.slamWindow
        if st.ended or not ns.TrialOn(rule.trial) or not lib.bossLevel(r,short,hostile,level) then return end
        local id=lib.query(ns.PublicCreature,unit)
        if id and id~=boss.observe.npc then return end
        st.strikes=st.strikes or {}
        local c,what,d=lib.castStep(r,short,unit,guid,st.strikes)
        if what=="start" then c.ability=spell;return end
        if what~="done" or not lib.within(d,w.duration) or c.ability and spell and c.ability~=spell then return end
        local t,ability=c.s,spell or c.ability
        if r.reopened and r.reopened.recast and t<=r.reopened.recast then return end
        local shifts=ns.ListTimes(boss.byKey.shift)
        local first=ability==1268826 and t>shifts[#shifts][2]
        for _,band in ipairs(shifts) do
            if lib.within(t,band) then first=true;break end
        end
        local gap
        -- A late first slam can still fall within the fifth shift band.
        if st.shape and not (r.reopened and r.reopened.recast and st.shape<=r.reopened.recast)
            and lib.within(t-st.shape,w.first) and (not ability or ability==1269868) then
            gap=w.gap
        elseif first and (not ability or r.rc.forms[ability]) then
            -- A positively identified Lizard can start after the last
            -- fixed band (262.336 s). Anonymous late casts stay unassigned.
            st.shape=(not ability or ability==1268826) and t or nil
            if ability==1268826 then gap=w.first end
        end
        -- A paired three-second shift or slam is not the 15-second Wild
        -- Form. With no cast GUID a SUCCEEDED may be the only end we get.
        if (gap or first and (not ability or r.rc.forms[ability])) and st.c and st.c.s==t
            and st.c.units[unit] and not st.c.repeated then st.c=nil end
        if gap and t+gap[1]<st.shape+w.limit then
            lib.emit(r,rule,"slam","shape",{{t+gap[1],math.min(t+gap[2],st.shape+w.limit),
                id="slam:"..t,barOnly=true,quiet={text=true,sound=true},nofollow=true,
                barLabel="~"..ns.LT({zh="野蛮猛击",en="Savage Slam"})}},"plan",t)
        end
    end
    function mod.failure(r,unit,guid,spell,bar,stopped)
        local c=r.s.c
        if not c or not c.units[unit] then return end
        local same=sameFormCast(c,unit,guid,bar)
        if same==false or spell and spell~=r.rc.repeatBar.phaseSpell then
            if not stopped then failureNote(c,"wildFailOther") end
        elseif stopped or same or spell then
            if not stopped then failureNote(c,"wildFailMatch") end
            r.s.c=nil
        else
            c.uncertain=true
            c.failedAt=GetTime()
            failureNote(c,"wildFailCheck")
        end
    end
    function mod.cast(r,short,unit,guid,hostile,level,spell,bar)
        local st=r.s
        if hostile==true and (short=="START" or short=="SUCCEEDED") then mod.plate(r,unit) end
        if level==nil and hostile==true and lib.sameSource(st.sources,unit,boss.observe.npc) then level=-1 end
        if not st.wild and short=="SUCCEEDED" and spell==r.rc.repeatBar.spell then
            pcall(ns.StudyReason,"beforePhase")
        end
        if st.wild then
            local c,spec=st.c,r.rc.repeatBar
            if short=="INTERRUPTED" or short=="STOP" then mod.failure(r,unit,guid,spell,bar,true) end
            if short=="START" and c and c.units[unit] and (sameFormCast(c,unit,guid,bar)==false or spell and spell~=spec.phaseSpell) then st.c=nil end
            if short=="SUCCEEDED" then
                local paired=not spell and c and c.units[unit] and sameFormCast(c,unit,guid,bar)~=false
                    and lib.within(ns.Now()-st.wildStart,spec.phaseCast)
                lib.observedNext(r,rule,spec,st.wildStart,boss.observe.npc,unit,hostile,level,spell,paired)
            end
            return
        end
        if not lib.isCastEvent(short) then return end
        slamTiming(r,short,unit,guid,hostile,level,spell)
        if st.c and r.reopened and r.reopened.recast and st.c.s<=r.reopened.recast then st.c=nil end
        local now=GetTime()
        if short~="START" then
            if short=="SUCCEEDED" then
                lib.recordForm(r,rule,spell,unit,hostile,level,boss.observe.npc,"shift","formskill",8,12)
            end
            lib.candEnd(st,short,guid,unit,now,false)
            return
        end
        if not ns.TrialOn(rule.trial) or ns.Now()<r.rc.earliest or not lib.bossLevel(r,short,hostile,level) then return end
        local id=lib.query(ns.PublicCreature,unit)
        if id and id~=boss.observe.npc then return end
        if spell and spell~=1269150 then
            if st.c and st.c.units[unit] then st.c=nil end
            return
        end
        -- Anonymous duplicate starts on target, boss or a plate can be more
        -- than 4.3 s apart during this 15 s cast. Never move the first start.
        local c=st.c
        -- After an unpaired failure, a separate start gets its own clock.
        local anchor
        if c and c.uncertain then
            local same=sameFormCast(c,unit,guid,bar)
            local q=ns.ReadPhaseTimes(unit,false)
            local timed=q.start and q.start<=now and q.finish-q.start>=r.rc.longAfter
                and (not q.id or q.id==r.rc.repeatBar.phaseSpell)
                and not (guid and q.guid and guid~=q.guid or bar and q.bar and bar~=q.bar)
            if timed and math.abs(q.start-c.t)<=.5 and not (c.guid and (guid or q.guid)
                and c.guid~=(guid or q.guid)) and (unit~=c.origin or lib.sameCast(c,guid or q.guid,bar or q.bar)~=false) then
                c.units[unit]=true
                if unit~=c.origin and (bar or q.bar) then
                    c.aliasBars=c.aliasBars or {}
                    c.aliasBars[unit]=bar or q.bar
                end
                failureNote(c,"wildFailKeep")
                return
            end
            if timed and not same and q.start>=c.failedAt and q.start>c.t+.5 then
                anchor=q.start
                failureNote(c,"wildFailNew")
            elseif same==nil then
                failureNote(c,now-c.t>=lib.JOIN_WINDOW and "wildFailLate" or "wildFailNear")
            end
            if anchor or same==false or not same and now-c.t>=lib.JOIN_WINDOW then
                st.c,c=nil,nil
            end
        end
        if c and (not guid or not c.guid) and now-c.t<r.rc.longAfter then
            c.units[unit]=true
            if now-c.t>lib.JOIN_WINDOW then c.repeated=now end
            return
        end
        local candidate,new=lib.candStart(r,st,guid,unit,now)
        if new then
            local elapsed=anchor and now-anchor or 0
            if anchor then candidate.t,candidate.s=anchor,candidate.s-elapsed end
            candidate.origin,candidate.bar=unit,bar
            if spell==1269150 and lib.sameSource(st.sources,unit,boss.observe.npc) then
                if not anchor and (guid and guid~="" or bar) then lib.after(r,candidate,.25,exactStart) end
                lib.after(r,candidate,math.max(0,3-elapsed),function(rr,cc) early(rr,cc,"public") end)
            end
            lib.after(r,candidate,math.max(0,r.rc.longAfter-elapsed),checkLong)
        end
    end
    return boss,mod
end)

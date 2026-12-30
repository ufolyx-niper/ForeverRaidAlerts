local _, ns = ...

-- 1.5.1 research capture. Record only: nothing here shows, plays or decides anything. In the three raid maps and in Blackrock Spire (1.6.1) an encounter writes
-- extra rows into session.xrows (never into session.rows) and a status table into session.xcap. Row formats (after the time column):
--   <t>|grp|<seq>|<rows>|<hp members, comma separated>|<school>=<members>;<school>=<members>     one segment of one frame
--   <t>|np+|<seq>|<rows>|<unit>|<hostile>|<level>|<class>|<in combat>
--   <t>|np-|<seq>|<rows>|<unit>
--   <t>|tgt|<seq>|<rows>|<exists>|<hostile>|<level>|<class>        (foc: the same for the focus)
--   <t>|roster|<seq>|<rows>|<group size>
-- seq counts in order of arrival within the encounter; rows is the length of session.rows at that moment, so that a row can be
-- placed among the old rows. Group members are numbered inside the encounter (raidN gives N, the player alone gives 0), never named.
-- Values of events and of Unit calls are checked with issecretvalue before they are read; the amount of UNIT_COMBAT is never touched.

local MAX_GRP, MAX_OTHER, KEEP_SESSIONS = 6000, 1500, 30
local RAID_MAPS = { [2981] = true, [3052] = true, [249] = true, [229] = true }     -- 1.6.1: 229 is Blackrock Spire (the upper encounters; the map number is shared with the lower dungeon)

local regFail = 0   -- handlers that ns.On refused to register at load time (written into xcap.regFail at the start of an encounter)
local S      -- capture state of the encounter being recorded, nil when this encounter is not captured

local function isSecret(v) return issecretvalue ~= nil and issecretvalue(v) end

-- Separate, bounded raid history. No references to the transient lookup tables
-- enter SavedVariables. A failure here cannot stop the ordinary xrows capture.
local sample
local function closeSample(why)
    local state = sample
    sample = nil
    if state then
        state.data.stop = why
        state.data.dur = math.min(86400, math.max(0, math.floor(ns.Now()*1000+.5)/1000))
    end
end
local function bump(s, name)
    local counts = s.data.counts
    counts[name] = math.min(999999, (counts[name] or 0)+1)
end
local function validID(id)
    return type(id)=="number" and id>=1 and id<=99999999 and id%1==0
end
-- Raid observations are independent of combat routing and of all existing row budgets.
-- Registration is confined to a pull. Don't use the shared dispatcher for optional events.
local observeFrame, observing
local observations = {
    UNIT_SPELLCAST_FAILED_QUIET="quiet", UNIT_SPELLCAST_INTERRUPTIBLE="yeskick",
    UNIT_SPELLCAST_NOT_INTERRUPTIBLE="nokick", UNIT_SPELLCAST_DELAYED="delay",
    UNIT_SPELLCAST_CHANNEL_UPDATE="update", UNIT_SPELLCAST_FAILED="failed",
    UNIT_MODEL_CHANGED="model", UNIT_FACTION="faction", UNIT_FLAGS="flags",
    UNIT_TARGETABLE_CHANGED="select", UNIT_DISPLAYPOWER="power",
    UNIT_POWER_BAR_SHOW="show", UNIT_POWER_BAR_HIDE="hide",
    UNIT_SPELLCAST_START="cast", UNIT_SPELLCAST_CHANNEL_START="channel",
    UNIT_SPELLCAST_SUCCEEDED="success",
}
local discover = {cast=true,channel=true,success=true}
local castID = {failed=true,quiet=true,delay=true,update=true}
local classes = {normal=1,elite=2,rare=3,rareelite=4,worldboss=5,trivial=6,minus=7}
local function observationEnd(reason)
    local o = observing
    observing = nil
    if o then o.data.stop = reason end
    if observeFrame then pcall(observeFrame.UnregisterAllEvents,observeFrame) end
end
local function field(v,kind)
    if isSecret(v) then return "?" end
    if v==nil then return "-" end
    if kind=="bool" then
        if v==true then return 1 elseif v==false then return 0 end
    elseif kind=="class" then
        if type(v)=="string" then return classes[v] or "x" end
    elseif kind=="spell" then
        if validID(v) then return v end
    elseif type(v)=="number" and v>=-1 and v<=2147483647 and v%1==0 then return v end
    return "x"
end
local function readField(kind,fn,...)
    if not fn then return "na" end
    local ok,value=pcall(fn,...)
    if not ok then return "err" end
    return field(value,kind)
end
local function addCount(c,k)
    c[k]=math.min(999999,(c[k] or 0)+1)
end
local function observe(o,code,c,u,_,rawSpell)
    if isSecret(u) then addCount(c,"secret");return end
    if type(u)~="string" or not (u=="target" or u=="focus" or
        u:match("^boss[1-9]%d?$") or u:match("^nameplate[1-9]%d?$")) then
        addCount(c,"skip");return
    end
    local exploratory=discover[code]
    local spell="-"
    if exploratory or castID[code] then
        spell=field(rawSpell,"spell")
        if spell=="?" then addCount(c,"hiddenID") end
        if exploratory then
            if type(spell)~="number" then addCount(c,"noID");return end
            if o.known[spell] then addCount(c,"listed");return end
        end
    end
    if c.saved >= (exploratory and 24 or 12) then addCount(c,"cut");return end
    local player=readField("bool",UnitIsPlayer,u)
    if player~=0 then o.last[u]=nil; addCount(c,player==1 and "skip" or "identity");return end
    local exists=readField("bool",UnitExists,u)
    if exists~=1 then o.last[u]=nil; addCount(c,exists==0 and "gone" or "identity");return end
    local hostile=readField("bool",UnitCanAttack,"player",u)
    if hostile==0 and (exploratory or castID[code] or code=="yeskick" or code=="nokick") then
        addCount(c,"skip");return
    end
    if exploratory and o.seen[spell] and o.seen[spell]>=3 then addCount(c,"repeatID");return end
    local ms=math.floor(ns.Now()*1000+.5)
    -- Partition the existing twelve slots, even when a phase has not yet
    -- been anchored. Ambient units cannot use the late boss reserve.
    local boss=o.encounter.boss
    local spec=boss.phaseStudy
    local bucket,round
    local level=readField("num",UnitLevel,u)
    if spec and spec.code==code then
        local rule=boss.phaseTimers[spec.spell]
        local npc=ns.PublicCreature(u)
        if hostile==1 and (npc==rule.npc or (not npc and level==-1)) then
            round=ns.PhaseWindow(boss,rule.key,ms/1000,spec.slack)
            bucket=round and "window" or "control"
            -- Multiple unit aliases during one hit must leave room for later hits.
            if round and round==o.lastRound and o.thisRound>=2 then addCount(c,"windowCut");return end
        else bucket="other" end
        if (c[bucket] or 0)>=(bucket=="window" and 6 or 3) then
            addCount(c,bucket.."Cut");return
        end
    end
    local key=u
    local bar=code=="power" or code=="show" or code=="hide"
    -- Codes are fixed. Bar fields are read only on power events.
    local body=table.concat({u,spell,exists,hostile,readField("bool",UnitIsVisible,u),
        readField("bool",UnitIsDead,u),level,readField("class",UnitClassification,u),
        readField("num",UnitPowerType,u),bar and readField("num",UnitPowerBarID,u) or "-",
        bar and readField("num",UnitPower,u,10) or "-",bar and readField("num",UnitPowerMax,u,10) or "-"},"|")
    local last=o.last[key]
    if last and last.code==code and last.body==body and ms>=last.ms and ms-last.ms<100 then addCount(c,"dup");return end
    o.last[key]={ms=ms,body=body,code=code}
    if exploratory then addCount(o.seen,spell) end
    local rows=o.data.rows
    rows[#rows+1]=ms.."|"..code.."|"..body
    if round then
        o.thisRound=round==o.lastRound and o.thisRound+1 or 1
        o.lastRound=round
    end
    if bucket then addCount(c,bucket) end
    addCount(c,"saved")
end
local function receive(_,event,...)
    local o=observing
    if not o or not S or S.dead or ns.enc~=o.encounter or ns.db.xcap==false then return end
    local code=observations[event]
    local c=o.data.events[code]
    if not c then return end
    addCount(c,"received")
    if not pcall(observe,o,code,c,...) then addCount(c,"fault") end
end
local function observationStart(session)
    local e=ns.enc
    local b=e.boss
    if not b or b.hidden or b.shared or b.dungeon or b.map~=e.map or b.id~=e.id or b.map==229 then return end
    local data={v=1,events={},rows={},stop="error"}
    session.observations=data
    local o={data=data,encounter=e,known={},seen={},last={}}
    local function declare(id) if validID(id) then o.known[id]=true end end
    for _,m in pairs(b.byKey) do declare(m.spell) end
    for id in pairs(b.recog and b.recog.rockSpells or {}) do declare(id) end
    local repeatBar=b.recog and b.recog.repeatBar
    if repeatBar then declare(repeatBar.spell);declare(repeatBar.phaseSpell) end
    for id in pairs(b.extraObservations or {}) do declare(id) end
    if b.observe then declare(b.observe.spell) end
    if b.phaseEvidence then declare(b.phaseEvidence.spell) end
    for id in pairs(b.phaseTimers or {}) do declare(id) end
    for _,id in ipairs(b.recog and b.recog.sampleSpells or {}) do declare(id) end
    if not observeFrame then observeFrame=CreateFrame("Frame") end
    observeFrame:SetScript("OnEvent",receive)
    for event,code in pairs(observations) do
        local ok,result=pcall(observeFrame.RegisterEvent,observeFrame,event)
        local state=readField("bool",observeFrame.IsEventRegistered,observeFrame,event)
        if not ok then state="err" elseif ns.pub(result)==false then state=0 end
        data.events[code]={reg=state,received=0,saved=0}
    end
    data.stop="active"
    observing=o
end

local function startSample(session)
    local e = ns.enc
    local b = e.boss
    if not b or b.hidden or b.shared or b.dungeon or b.map~=e.map or b.id~=e.id
        or not RAID_MAPS[b.map] or b.map==229 then return end
    local data = { v=1, enc=b.id, map=b.map, version=ns.version, role=session.role,
        wall=session.wall, stop="active", rows={}, counts={}, review={v=1,compare={},voice={}} }
    local s = { data=data, encounter=e, ids={}, guids={}, serial=0, known=0, unknown=0, other=0, notes=0,
        bars={},barCount=0,anon={} }
    local total = 0
    local function add(id)
        if not validID(id) or s.ids[id] then return end
        if total>=64 then bump(s,"idCut"); return end
        total = total+1
        s.ids[id] = 0
    end
    for _,m in pairs(b.byKey) do add(m.spell) end
    for id in pairs(b.phaseTimers or {}) do add(id) end
    for _,id in ipairs(b.recog and b.recog.sampleSpells or {}) do add(id) end
    local history = ns.db.raidSamples
    if type(history)~="table" then history={}; ns.db.raidSamples=history end
    if #history>=40 then
        local latest = {}
        for i=#history-38,#history do latest[#latest+1]=history[i] end
        history=latest
        ns.db.raidSamples=history
    end
    history[#history+1]=data
    sample=s
end
local events = { START=true, CHANNEL_START=true, SUCCEEDED=true, INTERRUPTED=true,
    STOP=true, CHANNEL_STOP=true, FAILED=true }
-- Event and query handles share an encounter-local dictionary, distinct
-- from cast ordinals. Never serialize handles or use them as spell ids.
local function publicBar(v)
    if not isSecret(v) and ((type(v)=="string" and #v>0 and #v<=128)
        or (type(v)=="number" and v>0 and v%1==0)) then return v end
end
local function barOrdinal(s,v)
    if not publicBar(v) then return "?" end
    if not s.bars[v] then
        if s.barCount>=128 then bump(s,"barCut");return "?" end
        s.barCount=s.barCount+1;s.bars[v]=s.barCount
    end
    return s.bars[v]
end
local function sameUnit(a,b)
    local ok,value=pcall(UnitIsUnit,a,b)
    return ok and not isSecret(value) and value==true
end
local function duplicateBar(s,prev,unit,e,q)
    if not prev or prev.unit==unit then return end
    local bar=not isSecret(e) and e or not isSecret(q) and q
    bump(s,not (bar and prev.bar) and "barUnknown" or bar==prev.bar and "barSame" or "barChanged")
end
local function castSample(s,ms,short,unit,guid,hostile,level,spell,read,detail,dur,eventBar,queryBar)
    if not events[short] or type(unit)~="string" or hostile==false then return end
    local token = unit:match("^boss%d+$") and "boss" or unit:match("^nameplate%d+$") and "plate"
        or (unit=="target" or unit=="focus") and unit or "other"
    local id = validID(spell) and spell or nil
    local known = id and s.ids[id]
    local code = known and id or id and "-" or "?"
    bump(s,known and "expected" or id and "other" or "missing")
    if type(guid)~="string" or guid=="" or #guid>128 then guid=nil end
    local pair = guid and s.guids[guid]
    if pair and pair[short] and pair[short].code==code then
        duplicateBar(s,pair[short],unit,eventBar,queryBar)
        bump(s,"duplicate");return
    end
    local anonymous=not guid and token~="other"
    local prior=anonymous and s.anon[unit]
    -- An unrelated FAILED may interrupt the recording of a continuing
    -- cast. Only a matching event handle can end its anonymous group.
    if short=="FAILED" and prior then
        if prior.bar and prior.bar==publicBar(eventBar) and not (id and prior.id and id~=prior.id)
            and ms-prior.ms<=120000 then
            for u,g in pairs(s.anon) do if g==prior then s.anon[u]=nil end end
        else prior=nil end
    end
    local last=s.last
    if anonymous and last and last.unit~=unit and last.short==short and last.code==code
        and ms-last.ms<=80 and sameUnit(last.unit,unit) then
        duplicateBar(s,last,unit,eventBar,queryBar)
        if short~="FAILED" then s.anon[unit]=s.anon[last.unit] end
        bump(s,"alias");return
    end
    if short=="START" or guid and short~="FAILED" then s.anon[unit]=nil;prior=nil end
    if prior and (ms-prior.ms>120000 or (id and prior.id and prior.id~=id)) then prior=nil;s.anon[unit]=nil end
    -- Leave room for declared spells even after a flood of unrelated successes.
    -- A hidden end can share an ordinal, never a spell ID, with a public start.
    local bucket = known and id or pair and pair.id
    if bucket then
        if s.known>=96 or s.ids[bucket]>=48 then bump(s,"castCut");return end
        s.known=s.known+1
        s.ids[bucket]=s.ids[bucket]+1
    else
        -- Pace anonymous traffic through minute four. Reserve eight places
        -- for rare failures and interruptions even during long pulls.
        local limit = math.min(40, 5+5*math.floor(ms/30000))
        if short=="FAILED" or short=="INTERRUPTED" then limit=limit+8
        elseif short~="START" and (prior or pair and (pair.START or pair.CHANNEL_START)) then
            limit=math.min(40,limit+2)
        end
        if s.unknown>=limit or (id and s.other>=8) then bump(s,"castCut");return end
        s.unknown=s.unknown+1
        if id then s.other=s.other+1 end
    end
    if guid and not pair then
        if s.serial<128 then
            s.serial=s.serial+1
            pair={n=s.serial}
            s.guids[guid]=pair
        else bump(s,"guidCut") end
    end
    local seen={ms=ms,short=short,unit=unit,code=code,bar=not isSecret(eventBar) and eventBar or not isSecret(queryBar) and queryBar}
    if pair then
        pair[short]=seen
        if known then pair.id=id end
    end
    local npc = ns.pub(ns.PublicCreature(unit))
    local rows = s.data.rows
    local row={ms,"C",short,token,hostile==true and "1" or "?",
        level==-1 and "1" or type(level)=="number" and "0" or "?",
        code,validID(npc) and npc or "?",pair and pair.n or "?"}
    if read=="read" or read=="noapi" or read=="error" then
        if read=="read" then
            if issecretvalue and issecretvalue(detail) then read="restricted"
            elseif detail==nil then read="empty"
            elseif validID(detail) then read=s.ids[detail] and detail or "-"
            else read="invalid" end
        end
        row[10]=read
        row[11]=type(dur)=="number" and dur>0 and dur<=120 and math.floor(dur*1000+.5) or "?"
    end
    local group
    if anonymous then
        if short=="START" or short=="CHANNEL_START" and not prior then
            prior={ms=ms,n=#rows+1,id=id,bar=publicBar(eventBar)}
            s.anon[unit]=prior
        end
        group=prior and prior.n
        if short=="INTERRUPTED" or short=="CHANNEL_STOP" or short=="STOP" then
            s.anon[unit]=nil
        end
    end
    s.last=anonymous and seen or nil
    local e,q=barOrdinal(s,eventBar),barOrdinal(s,queryBar)
    if group or e~="?" or q~="?" then
        local n=#row
        row[n+1],row[n+2],row[n+3]=e,q,group or "?"
    end
    rows[#rows+1]=table.concat(row,"|")
end
local reasons = { next=true, duplicate=true, unverified=true, longhold=true, longkeep=true, longsource=true,
    tranqFocus=true,tranqBoss=true,tranqBar=true,tranqOther=true,
    phaseEmpty=true,phaseNoReturn=true,phaseInactive=true,
    longexpire=true, longabort=true, longrestore=true, longnewer=true }
-- Keep the rows understood by older readers separate. Both lists consume
-- the same per-encounter budget, including repeated notes.
local extraReasons={
    wildFailMatch="wildformnow",wildFailOther="wildformnow",wildFailCheck="wildformnow",
    wildFailLive="wildformnow",wildFailUnclear="wildformnow",
    wildFailKeep="wildformnow",wildFailNew="wildformnow",wildFailNear="wildformnow",wildFailLate="wildformnow",
    tranqBarLocal="tranq",tranqBarCross="tranq",
    tranqRetry="tranq",tranqSame="tranq",tranqUnclear="tranq",
    aliasConflict="orb",durationRecovered="orb",otherCast="orb",terminal="advance",lateAdvance="advance",
}
local function noteSample(s,ms,key,reason)
    if isSecret(reason) or isSecret(key) or type(key)~="string" or not s.encounter.boss.byKey[key]
        or #key>48 or not key:match("^[%w_]+$") then return end
    local b=s.encounter.boss
    local extra=extraReasons[reason]
    if not reasons[reason] and extra~=key then return end
    if reason:match("^tranq") and (not b.observe or not b.observe.endMatch or b.observe.key~=key) then return end
    if reason:match("^phase") then
        local found
        for _,r in pairs(b.phaseTimers or {}) do if r.key==key then found=true;break end end
        if not found then return end
    end
    if s.notes>=48 then bump(s,"noteCut");return end
    s.notes=s.notes+1
    local rows=s.data.rows
    if extra then
        s.data.extraNotes=s.data.extraNotes or {}
        rows=s.data.extraNotes
    end
    rows[#rows+1]=table.concat({ms,"N",key,reason},"|")
end
local function captureSample(s,fn,...)
    if ns.db.xcap==false then closeSample("off");return end
    if not S or S.dead or ns.enc~=s.encounter or not ns.Recording() or ns.enc.closing then return end
    fn(s, math.min(86400000,math.max(0,math.floor(ns.Now()*1000+.5))), ...)
end
-- Optional research is not an input to recognition. No unit token, target identity
-- or cast handle is persisted. Transient watches belong to exactly one encounter.
local study, studyFrame
local function stampStudy()
    return math.max(0,math.min(86400000,math.floor(ns.Now()*1000+.5)))
end
local function limited(s,k)
    addCount(s.data,"cut")
    if not s.data.firstCut then s.data.firstCut=stampStudy() end
    addCount(s.data.counts,k)
end
local function current(s)
    return s and s==study and ns.enc==s.enc and not s.enc.closing and ns.db.xcap~=false
end
local function finishWatch(s,u,why)
    local c=s.live[u]
    if not c then return end
    s.live[u]=nil
    c.row.stop,c.row.ended=why,stampStudy()
    if c.timer then pcall(function() c.timer:Cancel() end) end
end
local function endStudy(reason)
    local s=study
    study=nil
    if not s then return end
    if studyFrame then
        pcall(studyFrame.UnregisterAllEvents,studyFrame)
        pcall(studyFrame.SetScript,studyFrame,"OnEvent",nil)
    end
    s.data.stop=reason
    for u in pairs(s.live) do finishWatch(s,u,reason) end
end
local function entry(u)
    if isSecret(u) or type(u)~="string" then return end
    if u=="target" or u=="focus" then return u end
    if u:match("^nameplate[1-9]%d?$") then return "plate" end
    if u:match("^boss[1-9]%d?$") then return "boss" end
end
local function presence(u)
    local ex=readField("bool",UnitExists,u)
    if ex~=1 then return ex==0 and "gone" or ex end
    return readField("bool",UnitExists,u.."target")
end
local function continuous(c,u)
    local q=ns.ReadPhaseTimes(u,false)
    if q.invalid or (q.id and c.spell and q.id~=c.spell)
        or (q.bar and c.bar and q.bar~=c.bar) or (q.guid and c.guid and q.guid~=c.guid) then return false end
    if q.start and math.abs(q.start-c.start)>.05 then return false end
    return q.start~=nil or q.bar and q.bar==c.bar or q.guid and q.guid==c.guid
end
local function point(c,u,ms,check)
    if c.uncertain and not continuous(c,u) then
        c.row.unclear=c.row.unclear or ms
        if check then finishWatch(c.study,u,"uncertain") end
        return
    end
    local value=presence(u)
    local r=c.row
    if check then
        r.at,r.check=ms,value
    else
        addCount(r,"events")
    end
    if value~=c.last then
        r.change=r.change or ms
        if value==0 then r.absent=r.absent or ms end
        if value==1 and r.absent then r.back=r.back or ms end
        if value~=1 and value~=0 then r.unclear=r.unclear or ms end
        c.last=value
    end
    if value=="gone" then finishWatch(c.study,u,"gone") end
end
local function checkTarget(s,u,c)
    if not current(s) or s.live[u]~=c then return end
    c.timer=nil
    local ms=stampStudy()
    if ms-c.row.ms>750 then
        c.row.at=ms
        finishWatch(s,u,"late")
    else
        point(c,u,ms,true)
    end
end
local function studyEvent(s,event,u,rawGuid,_,rawBar)
    local kind=entry(u)
    if event=="INSTANCE_ENCOUNTER_ENGAGE_UNIT" then
        for token,c in pairs(s.live) do if c.row.kind=="boss" then finishWatch(s,token,"changed") end end
    elseif event=="PLAYER_TARGET_CHANGED" then finishWatch(s,"target","changed")
    elseif event=="PLAYER_FOCUS_CHANGED" then finishWatch(s,"focus","changed")
    elseif not kind then
        if isSecret(u) then addCount(s.data.counts,"hiddenUnit") end
    elseif event=="NAME_PLATE_UNIT_REMOVED" or event=="NAME_PLATE_UNIT_ADDED" then
        finishWatch(s,u,"changed")
    elseif event=="UNIT_SPELLCAST_FAILED_QUIET" then
        local c=s.live[u]
        local g,b=ns.pub(rawGuid),publicBar(rawBar)
        if c and not (c.guid and g and g~=c.guid or b and c.bar and b~=c.bar) then finishWatch(s,u,"quiet") end
    elseif event=="UNIT_TARGET" then
        local c=s.live[u]
        if not c or c.row.at then return end
        local ms=stampStudy()
        if ms-c.row.ms<=500 then point(c,u,ms,false) end
    end
end
local function startStudy(session)
    local boss=ns.enc.boss
    local cfg=boss and boss.study
    if not cfg or boss.map~=ns.enc.map or boss.id~=ns.enc.id then return end
    local data={v=1,stop="active",counts={},rows={}}
    session.study=data
    local s={data=data,enc=ns.enc,cfg=cfg,live={},plates={},seq=0,groups=0}
    study=s
    if not cfg.target then return end
    if not studyFrame then studyFrame=CreateFrame("Frame") end
    studyFrame:SetScript("OnEvent",function(_,event,...)
        if current(s) and not pcall(studyEvent,s,event,...) then addCount(data.counts,"fault") end
    end)
    data.reg={}
    for _,event in ipairs({"UNIT_TARGET","PLAYER_TARGET_CHANGED","PLAYER_FOCUS_CHANGED",
            "NAME_PLATE_UNIT_ADDED","NAME_PLATE_UNIT_REMOVED","INSTANCE_ENCOUNTER_ENGAGE_UNIT","UNIT_SPELLCAST_FAILED_QUIET"}) do
        local ok,res=pcall(studyFrame.RegisterEvent,studyFrame,event)
        local state=readField("bool",studyFrame.IsEventRegistered,studyFrame,event)
        if not ok then state="err" elseif ns.pub(res)==false then state=0 end
        data.reg[event]=state
        if state=="err" or state==0 then addCount(data.counts,"regFail") end
    end
end
local function watch(s,short,u,guid,hostile,level,spell,read,detail,dur,bar,queryBar,eligible,basis,npc)
    local kind=entry(u)
    if not kind then return end
    bar=publicBar(bar)
    local old=s.live[u]
    local mismatch=old and (guid and old.guid and guid~=old.guid or bar and old.bar and bar~=old.bar)
    if short~="START" then
        if old and not mismatch and events[short] then
            local linked=guid and old.guid or bar and old.bar
            if short=="SUCCEEDED" and spell and old.spell and spell~=old.spell then
                addCount(s.data.counts,"differentSuccess");return
            end
            if not linked then
                old.row.unpaired=true
                if short=="SUCCEEDED" and not old.row.at and stampStudy()-old.row.ms<500 then
                    old.uncertain=true
                    old.row.doubt=old.row.doubt or stampStudy()
                    return
                end
            end
            finishWatch(s,u,short)
        end
        return
    end
    if old and not mismatch and not (old.spell and spell and old.spell~=spell) and (guid and old.guid or bar and old.bar) and stampStudy()-old.row.ms<500 then
        addCount(s.data.counts,"repeatStart")
        return
    end
    finishWatch(s,u,"replaced")
    if basis=="foreign" or npc and npc~=s.enc.boss.castSource.main then
        addCount(s.data.counts,"differentSource");return
    end
    if hostile~=true or (eligible or level)~=-1 then
        if hostile==nil or level==nil then addCount(s.data.counts,"unknownSource") end
        return
    end
    local ms=stampStudy()
    -- A short batch bounds storage only. Even simultaneous, unrelated tokens
    -- get distinct serials; only a shared public cast GUID proves an alias.
    if not s.batch or ms-s.batch>80 then
        if s.groups>=s.cfg.groups or (ms<s.cfg.reserveAfter and s.groups>=s.cfg.opening) then
            limited(s,"groupCut");return
        end
        s.groups=s.groups+1
        s.batch,s.members=ms,0
    end
    if s.members>=4 then limited(s,"entryCut");return end
    s.members=s.members+1
    local rows=s.data.rows
    local r={ms=ms,kind=kind,group=s.groups,first=presence(u),events=0,owner=basis=="owner"}
    if guid then
        for _,v in pairs(s.live) do
            if v.guid==guid and ms-v.row.ms<=80 then r.link=v.row.link or v.index;break end
        end
    end
    rows[#rows+1]=r
    local c={study=s,row=r,index=#rows,guid=guid,bar=bar,last=r.first,spell=spell,start=GetTime()}
    s.live[u]=c
    if r.first=="gone" then finishWatch(s,u,"gone");return end
    local ok,timer=pcall(C_Timer.NewTimer,.5,function()
        if not pcall(checkTarget,s,u,c) then addCount(s.data.counts,"fault") end
    end)
    if ok and timer then c.timer=timer else finishWatch(s,u,"timer") end
end

-- Only fixed codes selected in the encounter declaration can be persisted.
function ns.StudyReason(code)
    local s=study
    if not current(s) or not s.cfg.codes or isSecret(code) or not s.cfg.codes[code] then return end
    addCount(s.data.counts,code)
    if s.cfg.aggregate and s.cfg.aggregate[code] then return end
    local rows=s.data.rows
    if #rows>=s.cfg.limit or (s.cfg.earlyCode==code and s.data.counts[code]>s.cfg.earlyLimit) then
        limited(s,"reasonCut");return
    end
    rows[#rows+1]={ms=stampStudy(),code=code}
end
function ns.StudyDecision(unit,start,decision,phase,gap)
    local s=study
    if not current(s) or not s.cfg.target or not entry(unit) then return end
    local c=s.live[unit]
    if not c then addCount(s.data.counts,"notWatching");return end
    if math.abs(c.row.ms-start*1000)>2 then addCount(s.data.counts,"unlinked");return end
    c.row.decision=decision
    c.row.phase=phase
    if gap then c.row.gap=math.floor(gap*1000+.5) end
end

-- Use the actual recognition inputs, even when the generic xrows budget is full.
function ns.StudyPlate(action,u,hostile,level)
    local s=study
    if not current(s) or not s.cfg.plates then return end
    local d=s.data
    local ms=stampStudy()
    if action=="lock" then d.lock=ms;return end
    if d.lock then return end
    if action=="scan" then d.scan=ms;return end
    if entry(u)~="plate" then return end
    local p=s.plates
    local id=p[u]
    local eligible=hostile==true and level==-1
    if action=="remove" or not eligible then
        if not id then
            if action=="add" and (hostile==nil or level==nil) then addCount(d.counts,"unknownSource") end
            return
        end
        if action~="remove" then
            action=(hostile==false or level and level~=-1) and "disqualified" or "uncertain"
        end
        p[u]=nil
    else
        if id and action~="add" then return end
        if id then ns.StudyPlate("remove",u) end
        s.seq=s.seq+1
        id=s.seq
        p[u]=id
    end
    local n=0
    for _ in pairs(p) do n=n+1 end
    if n<2 then s.since=nil
    elseif not s.since then
        s.since=ms
        d.first=d.first or ms
    end
    if not d.lock then d.since=s.since end
    if #d.rows>=s.cfg.plates then limited(s,"plateCut");return end
    d.rows[#d.rows+1]={ms=ms,code=action,id=id,n=n}
end

function ns.ClockCast(...)
    pcall(ns.CastProof,...)
    local s=study
    if current(s) and s.cfg.target and not pcall(watch,s,...) then addCount(s.data.counts,"fault") end
    if sample and not pcall(captureSample,sample,castSample,...) then pcall(closeSample,"error") end
end
function ns.ClockNote(...)
    if sample and not pcall(captureSample,sample,noteSample,...) then pcall(closeSample,"error") end
end

-- These optional records never use a cast or clock-note slot. Only the
-- metadata of an actual scheduler decision goes in voice, not a forecast.
local targetCodes = {afree=true,anear=true,agap=true,acancel=true,aretry=true,
    awould=true,ashort=true,anodata=true}
local clockCodes = {bmatch=true,bconflict=true,bunknown=true,bexclude=true,bpublic=true,banon=true}
local floorCodes = {cwindow=true,copen=true,cphase=true,cskip=true,cexpired=true,cnewer=true,cconflict=true,cunpaired=true}
local voiceCodes = {blocked=true,replace=true,stop=true,stopfail=true}
local function sampleKey(b,key,voice)
    if isSecret(key) then return end
    if voice and key==nil then return "?" end
    if type(key)~="string" or #key>48 then return end
    if voice and key=="@target" and b.targets and b.targets.burst and b.targets.burst.voice then return key end
    if key:match("^[%w_]+$") and b.byKey[key] then return key end
end
local function millis(v,signed)
    if isSecret(v) or type(v)~="number" or v~=v or v>86400 or v<(signed and -86400 or 0) then return "?" end
    if v<0 then return -math.floor(-v*1000+.5) end
    return math.floor(v*1000+.5)
end
local function reviewRow(s,ms,lane,key,reason,a,b)
    local review,boss = s.data.review,s.encounter.boss
    local voice = lane=="voice"
    key=sampleKey(boss,key,voice)
    if not key or isSecret(reason) or type(reason)~="string" then return end
    if voice then
        if not voiceCodes[reason] then return end
        b=sampleKey(boss,b,true)
        if not b then return end
    else
        local burst=boss.targets and boss.targets.burst
        local rc=boss.recog
        if not (targetCodes[reason] and burst and burst.voice and burst[1]==key
            or clockCodes[reason] and rc and rc.compareClocks and rc.compareClocks.key==key
            or (reason=="plateFirst" or reason=="plateGroup") and rc and rc.plateBatch and rc.plateBatch.key==key
            or floorCodes[reason] and rc and rc.compareFloor and rc.compareFloor.key==key) then return end
    end
    local rows=review[lane]
    if #rows>=32 then
        local cut=lane.."Cut"
        review[cut]=math.min(999999,(review[cut] or 0)+1)
        return
    end
    if voice then
        rows[#rows+1]=table.concat({ms,key,b,reason,millis(a,false)},"|")
    else
        rows[#rows+1]=table.concat({ms,key,reason,millis(a,true),millis(b,true)},"|")
    end
end
local function runReview(s,lane,...)
    if not s.data.review[lane.."Error"] then captureSample(s,reviewRow,lane,...) end
end
local function markReviewError(s,lane)
    s.data.review[lane.."Error"]=true
end
local function reviewSample(lane,...)
    local s=sample
    if s and not pcall(runReview,s,lane,...) then pcall(markReviewError,s,lane) end
end
function ns.CompareNote(key,reason,a,b)
    reviewSample("compare",key,reason,a,b)
end
-- Compare an incoming cluster with the local forecast, never with player
-- identity. This diagnostic cannot rebase the wave or play the rescue cue.
-- Isolated from recognition and from the 32 comparison rows. Track the
-- same recent-loss counterexample as plateGone/plateAdd without sharing
-- their mutable tables or their action-producing callbacks.
local function plateNote(code) pcall(ns.Monitor,"plateEvent",code) end
local function plateLost(unit)
    local s=sample
    if not s or not s.presence or ns.db.xcap==false then return end
    if isSecret(unit) or type(unit)~="string" then
        s.uncertain=GetTime();plateNote("unknown");return
    end
    if s.presence[unit] then
        s.presence[unit]=nil
        s.losses[unit]=GetTime()
        if s.cluster and s.cluster.seen[unit] then s.cluster.loss=true end
    elseif unit:match("^nameplate%d+$") then plateNote("unmatched") end
end
local function finishBatch(s,g,spec)
    if s~=sample or not S or S.dead or ns.enc~=s.encounter or ns.db.xcap==false then return end
    if g.unknown then plateNote("unknown")
    elseif g.n==1 then plateNote("single")
    elseif g.n<spec.min then plateNote("partial")
    elseif g.loss or g.lost>=g.n then plateNote("returned")
    elseif g.lost>0 then plateNote("mixed")
    else plateNote("cluster") end
end
local function plateSample(s,ms,spec,unit)
    if isSecret(unit) or type(unit)~="string" or not unit:match("^nameplate[1-9]%d?$") then return end
    if ns.pub(UnitCanAttack("player",unit))~=true or ns.pub(UnitIsPlayer(unit))~=false
        or ns.pub(UnitLevel(unit))~=spec.level or not UnitPowerType
        or ns.pub(UnitPowerType(unit))~=spec.power then return end
    local now=GetTime()
    if not s.presence then s.presence,s.losses={},{} end
    if s.presence[unit] then plateNote("duplicate");return end
    s.presence[unit]=true
    local t=ms/1000
    local group=s.cluster
    if not group or t-group.at>spec.span then
        local m=s.encounter.boss.byKey[spec.key]
        for _,w in ipairs(ns.ListTimes(m)) do
            if t>=w[1]-spec.margin and t<=w[2]+spec.margin then
                local lost=0
                for token,when in pairs(s.losses) do
                    if now-when<=spec.lostSpan then lost=lost+1 else s.losses[token]=nil end
                end
                group={at=t,seen={},n=0,window=w,lost=lost,unknown=s.uncertain and now-s.uncertain<=spec.lostSpan}
                s.cluster=group
                ns.After(spec.span+.01,function()
                    if not pcall(finishBatch,s,group,spec) then plateNote("failed") end
                end,"plateSample")
                break
            end
        end
        if group~=s.cluster or not group or t-group.at>spec.span then return end
    end
    if group.seen[unit] then plateNote("duplicate");return end
    group.seen[unit]=true
    group.n=group.n+1
    if group.n==1 or group.n==spec.min then
        reviewRow(s,ms,"compare",spec.key,group.n==1 and "plateFirst" or "plateGroup",
            t-group.window[1],t-group.at)
    end
end
function ns.PlateSample(spec,unit)
    local s=sample
    if s and not s.data.review.compareError and not pcall(captureSample,s,plateSample,spec,unit) then
        plateNote("failed")
        pcall(markReviewError,s,"compare")
    end
end
function ns.VoiceSample(key,other,why,delta)
    reviewSample("voice",key,why,delta,other)
end

local function stamp() return string.format("%.3f", ns.Now()) end

-- Calls a Unit* or group function and encodes the result: "na" when missing, "err" when it raises, "?" when protected.
local function safe(fn, ...)
    if not fn then return "na" end
    local ok, v = pcall(fn, ...)
    if not ok then return "err" end
    return ns.Enc(v)
end

-- true (raid), false (not a raid) or nil (unknown: the call is missing, raises or returns a protected value). Unknown is never
-- treated as "not a raid": group member events are skipped while it lasts (counted in xcap.raidUnknown).
local function isRaid()
    if not IsInRaid then return nil end
    local ok, v = pcall(IsInRaid)
    if not ok or isSecret(v) then return nil end
    if v == true or v == 1 then return true end
    if v == false or v == 0 or v == nil then return false end
    return nil
end

-- Member number of a unit token: only raidN in a raid; outside a raid player (0) and partyN. nil for everything else.
local function memberOf(unit)
    if S.raid == true then
        local n = unit:match("^raid([1-9]%d*)$")
        return n and tonumber(n) or nil
    end
    if unit == "player" then return 0 end
    local n = unit:match("^party([1-9]%d*)$")
    return n and tonumber(n) or nil
end

local function sortedKeys(set)
    local out = {}
    for k in pairs(set) do out[#out + 1] = k end
    table.sort(out)
    return out
end

local function schoolKeys(dmg)
    local out = {}
    for k in pairs(dmg) do out[#out + 1] = k end
    table.sort(out, function(a, b)
        local na, nb = tonumber(a), tonumber(b)
        if na and nb then return na < nb end
        if na then return true end
        if nb then return false end
        return a < b
    end)
    return out
end

local function segLine(seg)
    local hp = sortedKeys(seg.hp)
    local hpText = #hp > 0 and table.concat(hp, ",") or "-"
    local parts = {}
    for _, k in ipairs(schoolKeys(seg.dmg)) do
        parts[#parts + 1] = k .. "=" .. table.concat(sortedKeys(seg.dmg[k]), ",")
    end
    local dmgText = #parts > 0 and table.concat(parts, ";") or "-"
    return table.concat({ seg.t, "grp", seg.seq, seg.rows, hpText, dmgText }, "|")
end

-- The frame in memory is written as a whole or not at all: at least one WOUND, or at least 3 different members with a health change.
-- A frame that does not fit into the rest of the grp limit is dropped entirely and the capture of grp stops for this encounter.
local function flush()
    local b = S.buf
    S.buf = nil
    if not b or #b.segs == 0 or S.grpStopped then return end
    if not (b.wound or b.nhp >= 3) then return end
    local x = S.x
    if x.grp + #b.segs > MAX_GRP then
        ns.Monitor("captureError","groupCut")
        x.grpCut = b.segs[1].t
        S.grpStopped = true
        return
    end
    local xr = S.xrows
    for i = 1, #b.segs do
        xr[#xr + 1] = segLine(b.segs[i])
        x.grp = x.grp + 1
    end
end

local function seal(st,why)
    if st and st.trace and not st.trace.closed then
        st.trace.closed=why
        st.maps,st.previous,st.epoch,st.checks=nil,nil,nil,nil
    end
end
local function die(reason)
    pcall(endStudy,reason=="off" and "off" or "error")
    observationEnd(reason=="off" and "off" or "error")
    pcall(closeSample,reason=="off" and "off" or "error")
    if not S or S.dead then return end
    ns.Monitor("capture",reason)
    ns.Checked("captureError","flush",flush)
    S.buf = nil
    S.dead = true
    seal(S,reason)
    if not S.x.stop then S.x.stop = reason end
end

-- Handlers are wrapped: a failure ends the capture of this encounter and nothing else (the other handlers of the same event are
-- separate functions in Signals.lua and Core.lua and are not touched).
local function guarded(fn)
    return function(...)
        local st = S
        if not st or st.dead or not ns.enc then return end
        if ns.db.xcap == false then die("off"); return end
        local t0
        if debugprofilestop then
            local okT, v = pcall(debugprofilestop)
            if okT and type(v) == "number" then t0 = v end
        end
        local x = st.x
        x.events = x.events + 1
        local ok = pcall(fn, ...)
        if not ok then die("error") end
        if t0 then
            -- a failing timer only costs the figures, never the capture
            local okT, v = pcall(function()
                local d = debugprofilestop() - t0
                x.ms = (x.ms or 0) + d
                if d > (x.maxMs or 0) then x.maxMs = d end
            end)
            if not okT then t0 = nil end
        end
    end
end

-- A frame ends when an event with another GetTime value arrives.
local function advance(now)
    if S.buf and S.buf.t ~= now then flush() end
end

-- The segment the next member event belongs to: a new one when there is none, the last one was closed by another new row, or
-- session.rows has grown since it started.
local function segment(now)
    local b = S.buf
    if not b then
        b = { t = now, segs = {}, hp = {}, nhp = 0, wound = false }
        S.buf = b
    end
    local rows = #S.session.rows
    local s = b.segs[#b.segs]
    if not s or s.sealed or s.rows ~= rows then
        S.seq = S.seq + 1
        s = { seq = S.seq, rows = rows, t = stamp(), hp = {}, dmg = {} }
        b.segs[#b.segs + 1] = s
    end
    return b, s
end

-- A readable member number, or nil. Counts a protected token.
local function member(unit, now)
    if isSecret(unit) then S.x.uSecret = S.x.uSecret + 1; return nil end
    if type(unit) ~= "string" then return nil end
    if S.raidT ~= now then S.raid = isRaid(); S.raidT = now end
    if S.raid == nil then S.x.raidUnknown = S.x.raidUnknown + 1; return nil end
    return memberOf(unit)
end

local function onHealth(_, unit)
    if S.grpStopped then return end        -- nothing more is written for grp: no field is looked at
    local now = GetTime()
    local idx = member(unit, now)
    if not idx then return end
    advance(now)
    if S.grpStopped then return end
    local b, s = segment(now)
    s.hp[idx] = true
    if not b.hp[idx] then b.hp[idx] = true; b.nhp = b.nhp + 1 end
end

-- UNIT_COMBAT: unit, action, flag text, amount, school. The amount is never read.
local function onCombat(_, unit, action, _, _, school)
    if S.grpStopped then return end
    local now = GetTime()
    local idx = member(unit, now)
    if not idx then return end
    advance(now)
    if isSecret(action) then S.x.aSecret = S.x.aSecret + 1; return end
    if action ~= "WOUND" then return end
    if S.grpStopped then return end
    local typ
    if isSecret(school) then typ = "?"; S.x.sSecret = S.x.sSecret + 1
    elseif type(school) == "number" then typ = tostring(school)
    else typ = "?" end
    local b, s = segment(now)
    b.wound = true
    local set = s.dmg[typ]
    if not set then set = {}; s.dmg[typ] = set end
    set[idx] = true
end

-- A row that is not a member segment. It ends the segment in progress, so that the order of arrival can be read back.
local function other(kind, ...)
    local now = GetTime()
    advance(now)
    local b = S.buf
    if b then
        local s = b.segs[#b.segs]
        if s then s.sealed = true end
    end
    local x = S.x
    if x.other >= MAX_OTHER then
        if not x.otherCut then ns.Monitor("captureError","otherCut");x.otherCut = stamp() end
        return
    end
    S.seq = S.seq + 1
    local line = { stamp(), kind, S.seq, #S.session.rows, ... }
    local xr = S.xrows
    xr[#xr + 1] = table.concat(line, "|")
    x.other = x.other + 1
end

local function unitToken(unit)
    if isSecret(unit) then S.x.uSecret = S.x.uSecret + 1; return nil end
    if type(unit) ~= "string" then return nil end
    return unit
end

-- Once the other rows are full no Unit function is called any more; the segment in progress is still closed (order semantics).
local function otherFull() return S.x.other >= MAX_OTHER end

local function onPlateAdded(_, unit)
    if observing and not isSecret(unit) and type(unit)=="string" then observing.last[unit]=nil end
    if otherFull() then return other("np+") end
    unit = unitToken(unit)
    if not unit then return end
    other("np+", unit, safe(UnitCanAttack, "player", unit), safe(UnitLevel, unit), safe(UnitClassification, unit), safe(UnitAffectingCombat, unit))
end

local function forget(unit)
    if observing and not isSecret(unit) and type(unit)=="string" then observing.last[unit]=nil end
    if not sample or isSecret(unit) or type(unit)~="string" then return end
    sample.anon[unit]=nil
    if sample.last and sample.last.unit==unit then sample.last=nil end
end
local function onPlateRemoved(_, unit)
    if not pcall(plateLost,unit) then plateNote("failed") end
    forget(unit)
    if otherFull() then return other("np-") end
    unit = unitToken(unit)
    if not unit then return end
    other("np-", unit)
end

local function unitRow(kind, unit)
    if otherFull() then return other(kind) end
    local ok, ex = pcall(UnitExists, unit)
    if not ok then other(kind, "err", "-", "-", "-"); return end
    if isSecret(ex) then other(kind, "?", "-", "-", "-"); return end
    if not ex then other(kind, "0", "-", "-", "-"); return end
    other(kind, "1", safe(UnitCanAttack, "player", unit), safe(UnitLevel, unit), safe(UnitClassification, unit))
end

local function onTarget() forget("target");unitRow("tgt", "target") end
local function onFocus() forget("focus");unitRow("foc", "focus") end

local function onRoster()
    S.raid = isRaid(); S.raidT = nil
    if otherFull() then return other("roster") end
    other("roster", safe(GetNumGroupMembers))
end

local function register(event, fn)
    local h = guarded(fn)
    local ok = pcall(ns.On, event, h)
    if not ok then regFail = regFail + 1 end
end
register("UNIT_HEALTH", onHealth)

do
-- Small decision receipts, separate from the recorder's ordinary row budget.
local limits={twin=16,pair=16,slot=128,busy=128,link=144,stop=128,life=12,hp=24,
    begin=240,success=240,finish=240,breaks=96,edge=320,model=80,traits=120,
    state=48,control=96,self=96,well=120,kind=48,notice=96,match=96,reject=128,foreignPlate=16,
    pctTarget=96,pctFocus=64,pctBoss=96,pctPlate=160}
local words={}
for w in ("plate yell yes no unknown absent inactive disabled stale same foreign identical wait accepted locked first second outside paired already before after start replace repeat occupied gone retain noAlias mismatch notTimed noSpell noHandle channel off player friendly level identity npc qualification clock changed error linked cast other target focus dead alive unghost enrage dreamfall convoke missing above near passed halted role closed expired failed notRun timed unproved boss main add skip raid timeout reset ended retarget disabled unit_gone STOP SUCCEEDED INTERRUPTED CHANNEL_STOP encounter"):gmatch("%S+") do words[w]=true end
for w in ("switched_off START CHANNEL_START FAILED read noapi restricted err na x flags faction select added removed model lostControl gainControl roster member present below observed inaccessible invalid noTicket noMatch removedText window late ignored castConflict endConflict sameCast unpaired adjusted eligible early ordinary expiredAura blocked superseded thresholdOff incomplete empty noScan"):gmatch("%S+") do words[w]=true end
words.public=true;words.health=true
local function value(v)
    if isSecret(v) then return "?" end
    if v==nil then return "-" end
    if type(v)=="boolean" then return v and "1" or "0" end
    if type(v)=="number" and v>=0 and v<=99999999 and v%1==0 then return tostring(v) end
    if type(v)=="string" then
        if words[v] then return v end
        local n=v:match("^nameplate([1-9]%d?)$")
        if n then return "p"..n end
        n=v:match("^boss([1-9]%d?)$")
        if n then return "b"..n end
    end
    return "?"
end
local function receipt(s,k,...)
    local a=s.trace
    local reason=ns.pub((select(1,...)))
    if isSecret(k) or not limits[k] or not words[reason] then addCount(a.loss,"code");return end
    local extended=k=="begin" or k=="success" or k=="finish" or k=="breaks" or k=="edge" or k=="model" or k=="traits"
    if select("#",...)>(extended and 16 or 10) then addCount(a.loss,"fields");return end
    if k=="twin" and reason=="foreign" and ns.pub((select(2,...)))=="plate" and ns.pub((select(3,...)))==nil then
        k="foreignPlate"
    end
    local g=a[k]
    if not g then g={};a[k]=g end
    local ms=math.floor(ns.Now()*1000+.5)
    -- One pair entry is always reserved for the single lock.
    if k=="pair" and reason=="locked" then s.hasLock=true end
    if k=="twin" and reason=="accepted" then s.hasEarly=true end
    local reserve=(k=="pair" and not s.hasLock) or (k=="twin" and not s.hasEarly)
    if #g>=limits[k]-(reserve and 1 or 0) then
        g.cut=g.cut or ms
        g.lost=math.min(999999,(g.lost or 0)+1)
        return
    end
    local row={value(ms)}
    for i=1,select("#",...) do row[i+1]=value((select(i,...))) end
    local line=table.concat(row,"|")
    if #line>(extended and 160 or 96) then addCount(a.loss,"length");return end
    g[#g+1]=line
end
local function activeTrace()
    local s=S
    if s and s.trace and not s.trace.closed and not s.dead and s.traceEncounter==ns.enc and ns.db.xcap~=false and ns.RecSession()==s.session then return s end
end
function ns.RaidTrace(k,...)
    local s=activeTrace()
    if s and not pcall(receipt,s,k,...) then s.trace.fault=true end
end
local function origin(n,rule)
    if not n then return "unknown" end
    if n==rule.main then return "main" end
    return rule.others[n] and "add" or "other"
end
function ns.TwinTrace(reason,yell,candidate,same,x,y)
    local s=activeTrace()
    if not s or s.session.enc~=3340 then return end
    local p=current(study) and not study.data.lock and study.plates
    local a,b=candidate and candidate.a,candidate and candidate.b
    local src=ns.enc.boss.castSource
    local checked=reason=="accepted" or reason=="same" or reason=="foreign" or reason=="identical" or reason=="wait"
    ns.RaidTrace("twin",reason,yell and "yell" or "plate",candidate and math.floor(candidate.at*1000+.5),
        a,b,p and p[a] or nil,p and p[b] or nil,
        checked and (same==true and "yes" or same==false and "no" or "unknown") or "notRun",
        checked and origin(x,src) or "notRun",checked and origin(y,src) or "notRun")
end
function ns.SlotTrace(k,why,old,u,ch,id,prio)
    if not activeTrace() then return end
    ns.RaidTrace(k,why,old and old.serial,old and old.unit,old and old.channel,old and old.id~=nil,
        old and old.priority,u,ch,id~=nil,prio)
end
function ns.HPTrace(key,state)
    local s=activeTrace()
    if not s or s.bands[key]==state then return end
    s.bands[key]=state
    ns.RaidTrace("hp",key,state)
end
-- All dictionaries below live only until the encounter closes. The trace
-- contains ordinals, never API handles. Bar ordinals are local to a token
-- lifetime, unlike a public cast GUID that can join different aliases.
local function token(u)
    return not isSecret(u) and type(u)=="string" and (u=="target" or u=="focus"
        or u:match("^boss[1-9]%d?$") or u:match("^nameplate[1-9]%d?$"))
end
local function ordinal(s,k,v,u)
    if isSecret(v) or not publicBar(v) then return end
    local map=s.maps[k]
    if u then
        if not map[u] then map[u]={} end
        map=map[u]
    end
    if not map[v] then
        if s.traceSeq[k]>=512 then addCount(s.trace.loss,k);return end
        s.traceSeq[k]=s.traceSeq[k]+1
        map[v]=s.traceSeq[k]
    end
    return map[v]
end
local function ms(v)
    if not isSecret(v) and type(v)=="number" and v>=0 and v<99999999 then return math.floor(v+.5) end
end
local function skipFull(s,k)
    local rows=s.trace[k]
    if rows and #rows>=limits[k] then
        rows.cut=rows.cut or ms(ns.Now()*1000)
        rows.lost=math.min(999999,(rows.lost or 0)+1)
        return true
    end
end
local function changed(s,k,key,...)
    local state={}
    for i=1,select("#",...) do state[i]=value((select(i,...))) end
    local t=table.concat(state,"|")
    if s.previous[key]==t then return end
    s.previous[key]=t
    receipt(s,k,...)
end
-- Diagnostic only. Sample public API result types, never the values or
-- appearance of widgets. A restricted result cannot drive a phase.
local locales={enUS=true,enGB=true,zhCN=true,zhTW=true}
local function percentStatus(u,scaled)
    if not issecretvalue or not UnitHealthPercent then return "noapi" end
    local ok,v
    if scaled then
        local curve=CurveConstants and CurveConstants.ScaleTo100
        if isSecret(curve) or curve==nil then return "noapi" end
        ok,v=pcall(UnitHealthPercent,u,false,curve)
    else
        ok,v=pcall(UnitHealthPercent,u,false)
    end
    if not ok then return "error" end
    if isSecret(v) then return "restricted" end
    if v==nil then return "missing" end
    if type(v)~="number" or not (v>=0 and v<=(scaled and 100 or 1)) then return "invalid" end
    return "public"
end
local function percentage(s,u,why)
    if not token(u) then return end
    local lane=u=="target" and "pctTarget" or u=="focus" and "pctFocus"
        or u:match("^boss") and "pctBoss" or "pctPlate"
    local epoch=s.epoch[u] or 0
    local old=s.checks[u]
    local now=ns.Now()
    if old and old.epoch==epoch and now-old.at<(why=="cast" and .25 or 2) then return end
    if not old or old.epoch~=epoch then old={epoch=epoch};s.checks[u]=old end
    old.at=now
    if skipFull(s,lane) or readField("bool",UnitExists,u)~=1 or readField("bool",UnitIsPlayer,u)~=0 then return end
    local level=readField("num",UnitLevel,u)
    local attack=readField("bool",UnitCanAttack,"player",u)
    if attack~=1 or type(level)=="number" and level~=-1 then return end
    local npc=ns.PublicCreature(u)
    if not npc and level~=-1 then return end
    local a,b=percentStatus(u,false),percentStatus(u,true)
    if old.a==a and old.b==b and old.npc==npc and old.level==level
        and not (why=="cast" and now-old.last>=5) then return end
    old.a,old.b,old.npc,old.level,old.last=a,b,npc,level,now
    receipt(s,lane,why,u,epoch,npc,level==-1 and "boss" or "unknown",attack,a,b)
end

local function castProof(s,short,u,guid,hostile,level,spell,read,detail,dur,bar,qbar,eligible,basis,npc,startMS,qguid)
    if not token(u) or not events[short] or hostile==false then return end
    local begin=short=="START" or short=="CHANNEL_START"
    local k=begin and "begin" or short=="SUCCEEDED" and "success" or
        (short=="FAILED" or short=="INTERRUPTED") and "breaks" or "finish"
    if skipFull(s,k) then return end
    local source=npc or ns.PublicCreature(u)
    local start=type(startMS)=="number" and ms(startMS-s.traceEncounter.t0*1000) or nil
    if read=="read" and isSecret(detail) then read="restricted" end
    local queried=ns.pub(detail)
    queried=validID(queried) and queried or nil
    spell=validID(spell) and spell or nil
    receipt(s,k,short,u,source,level==-1 and "boss" or level==nil and "unknown" or "other",
        hostile,spell,ordinal(s,"guid",guid),ordinal(s,"bar",bar,u),
        read,queried,ordinal(s,"guid",qguid),ordinal(s,"bar",qbar,u),start,
        type(dur)=="number" and ms(dur*1000) or nil,s.epoch[u] or 0,begin and presence(u) or nil)
end

local function unitProof(s,why,u)
    if why=="bossReset" then
        for i=1,5 do unitProof(s,"retarget","boss"..i) end
        return
    end
    if not token(u) then return end
    local edge=why=="added" or why=="removed" or why=="retarget"
    if edge then
        s.maps.bar[u]=nil
        s.epoch[u]=(s.epoch[u] or 0)+1
        if why~="removed" and not pcall(percentage,s,u,why) then s.trace.fault=true end
    end
    local k=edge and "edge" or why=="model" and "model" or "traits"
    if skipFull(s,k) then return end
    if why=="removed" then receipt(s,k,why,u,s.epoch[u]);return end
    if readField("bool",UnitIsPlayer,u)==1 then return end
    receipt(s,k,why,u,s.epoch[u] or 0,ns.PublicCreature(u),readField("bool",UnitExists,u),
        readField("bool",UnitCanAttack,"player",u),readField("num",UnitPowerType,u),
        readField("num",UnitLevel,u)==-1 and "boss" or "unknown",
        readField("bool",UnitIsUnit,u,"target"),readField("bool",UnitIsUnit,u,"focus"),
        s.epoch.target or 0,s.epoch.focus or 0)
end
local function lifeProof(s,why)
    changed(s,"state","state",why,readField("bool",UnitIsDead,"player"),
        readField("bool",UnitIsGhost,"player"),readField("bool",UnitIsDeadOrGhost,"player"),
        readField("bool",UnitIsCharmed,"player"),readField("bool",HasFullControl))
end
local function controlProof(s,u)
    if not s.traceEncounter.boss.auditControl or isSecret(u) or type(u)~="string" then return end
    local seat=u=="player" and 0 or tonumber(u:match("^raid([1-9]%d?)$"))
    if not seat or seat>10 then return end
    if skipFull(s,"control") then return end
    changed(s,"control","member"..seat,"member",s.roster,seat,readField("bool",UnitExists,u),
        readField("bool",UnitIsPlayer,u),readField("bool",UnitIsUnit,u,"player"),
        readField("bool",UnitIsCharmed,u),readField("bool",UnitCanAttack,"player",u))
end
local function observeAura(s,id)
    local fn=C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID
    if not fn or not issecretvalue or not canaccesstable then return "noapi" end
    local ok,a=pcall(fn,id)
    if not ok then return "error" end
    if isSecret(a) then return "restricted" end
    if a==nil then
        local all=readField("bool",C_Secrets and C_Secrets.ShouldAurasBeSecret)
        local one=readField("bool",C_Secrets and C_Secrets.ShouldSpellAuraBeSecret,id)
        if all==0 and one==0 then return "absent" end
        if all==1 or one==1 then return "restricted" end
        if all=="err" or one=="err" then return "error" end
        return "unknown"
    end
    if type(a)~="table" or ns.pub(canaccesstable(a))~=true then return "restricted" end
    if ns.pub(a.spellId)~=id or ns.pub(a.isHarmful)~=true then return "unknown" end
    local inst=ns.pub(a.auraInstanceID)
    return "present",validID(inst) and ordinal(s,"aura",inst) or nil,field(a.applications,"num")
end
local function auraProof(s)
    local ids=s.trace.declared
    if not ids[1] or skipFull(s,"self") then return end
    for _,id in ipairs(ids) do
        local ok,why,instance,count=pcall(observeAura,s,id)
        changed(s,"self","a"..id,ok and why or "error",id,instance,count)
    end
end
local function eventProof(s,event,u)
    if event=="UNIT_HEALTH" then percentage(s,u,"health")
    elseif event=="UNIT_AURA" then
        if ns.pub(u)=="player" then auraProof(s) end
    elseif event=="UNIT_FLAGS" or event=="UNIT_FACTION" then
        controlProof(s,u)
        if ns.pub(u)=="player" then lifeProof(s,"flags") end
        unitProof(s,event=="UNIT_FLAGS" and "flags" or "faction",u)
    elseif event=="GROUP_ROSTER_UPDATE" then
        s.roster=math.min(999999,s.roster+1)
        if s.traceEncounter.boss.auditControl then receipt(s,"control","roster",s.roster) end
    elseif event=="PLAYER_CONTROL_LOST" then lifeProof(s,"lostControl")
    elseif event=="PLAYER_CONTROL_GAINED" then lifeProof(s,"gainControl")
    elseif event=="PLAYER_TARGET_CHANGED" then unitProof(s,"retarget","target")
    elseif event=="PLAYER_FOCUS_CHANGED" then unitProof(s,"retarget","focus")
    elseif event=="INSTANCE_ENCOUNTER_ENGAGE_UNIT" then unitProof(s,"bossReset")
    elseif event=="UNIT_MODEL_CHANGED" then unitProof(s,"model",u)
    elseif event=="UNIT_TARGETABLE_CHANGED" then unitProof(s,"select",u)
    elseif event=="NAME_PLATE_UNIT_ADDED" then unitProof(s,"added",u)
    elseif event=="NAME_PLATE_UNIT_REMOVED" then unitProof(s,"removed",u) end
end
local function attempt(fn,...)
    local s=activeTrace()
    if s and not pcall(fn,s,...) then s.trace.fault=true end
end
function ns.CastProof(short,u,...)
    attempt(castProof,short,u,...)
    if short=="START" or short=="CHANNEL_START" then attempt(percentage,u,"cast") end
end
function ns.WellProof(why,seat,count)
    local s=activeTrace()
    if s and s.traceEncounter.boss.raidList and s.traceEncounter.boss.raidList.stackControl then
        attempt(changed,"well","well"..tostring(seat or "-"),why,s.roster,seat,count,ns.db.raidWellMin)
    end
end
local eventReg={}
local function bind(name)
    local function tap(event,u) pcall(attempt,eventProof,event,u) end
    -- Check actual registration even if another subscriber already tried.
    local ok=pcall(ns.On,name,tap)
    local valid,on=pcall(ns.EventRegistered,name)
    eventReg[name]=ok and valid and on==true
end
for _,name in ipairs({"UNIT_HEALTH","UNIT_AURA","UNIT_FLAGS","UNIT_FACTION","UNIT_MODEL_CHANGED","UNIT_TARGETABLE_CHANGED",
    "GROUP_ROSTER_UPDATE","NAME_PLATE_UNIT_ADDED","NAME_PLATE_UNIT_REMOVED","PLAYER_TARGET_CHANGED",
    "PLAYER_FOCUS_CHANGED","PLAYER_CONTROL_LOST","PLAYER_CONTROL_GAINED","INSTANCE_ENCOUNTER_ENGAGE_UNIT"}) do bind(name) end

local lifeReg={}
local function registerLife(event,code)
    local function onEvent() pcall(ns.RaidTrace,"life",code);pcall(attempt,lifeProof,code) end
    local ok=pcall(ns.On,event,onEvent)
    local valid,on=pcall(ns.EventRegistered,event)
    lifeReg[code]=ok and valid and on==true
end
registerLife("PLAYER_DEAD","dead")
registerLife("PLAYER_ALIVE","alive")
registerLife("PLAYER_UNGHOST","unghost")
function ns.BeginRaidTrace(s,e)
    local b=e and e.boss
    if not b or not (e.map==2981 and e.size==20 or e.map==3052 and e.size==10) or b.map~=e.map or b.id~=e.id or b.dungeon or b.hidden or b.shared then return end
    local trace={v=2,loss={},events={},reg={dead=lifeReg.dead,alive=lifeReg.alive,unghost=lifeReg.unghost}}
    s.trace,s.traceEncounter,s.bands=trace,e,{}
    s.session.raidTrace=trace
    trace.declared={}
    for i,id in ipairs(b.auditAuras or {}) do
        if i>4 or not validID(id) then error("invalid aura definition") end
        trace.declared[i]=id
    end
    s.traceSeq={guid=0,bar=0,aura=0}
    s.maps={guid={},bar={},aura={}}
    s.epoch,s.previous,s.roster={},{},1
    s.checks={}
    local ok,lang=pcall(GetLocale)
    trace.locale=ok and not isSecret(lang) and locales[lang] and lang or "unknown"
    trace.pctVersion=1
    for k,v in pairs(eventReg) do trace.events[k]=v end
    for _,name in ipairs({"START","CHANNEL_START","STOP","CHANNEL_STOP","INTERRUPTED","SUCCEEDED","FAILED"}) do
        local ok,on=pcall(ns.EventRegistered,"UNIT_SPELLCAST_"..name)
        trace.events[name]=ok and on==true
    end
    for _,u in ipairs({"target","focus","boss1","boss2","boss3","boss4","boss5"}) do
        attempt(percentage,u,"start")
    end
    attempt(lifeProof,"start")
    attempt(auraProof)
    if b.auditControl then
        attempt(controlProof,"player")
        for i=1,10 do attempt(controlProof,"raid"..i) end
    end
end

end

register("UNIT_COMBAT", onCombat)
register("NAME_PLATE_UNIT_ADDED", onPlateAdded)
register("NAME_PLATE_UNIT_REMOVED", onPlateRemoved)
register("PLAYER_TARGET_CHANGED", onTarget)
register("PLAYER_FOCUS_CHANGED", onFocus)
register("GROUP_ROSTER_UPDATE", onRoster)

-- Called by the recorder when a session starts (the new session is already in ns.db.sessions). Prepares the capture, then trims
-- the xrows of the oldest sessions: only the newest KEEP_SESSIONS sessions that have xrows keep them.
function ns.CaptureStart(session)
    seal(S,"restart")
    pcall(endStudy,"error")
    observationEnd("error")
    S = nil
    sample = nil
    local map = ns.enc and ns.enc.map
    if type(map) == "number" and RAID_MAPS[map] then
        local x = { on = ns.db.xcap ~= false, grp = 0, other = 0, events = 0, uSecret = 0, aSecret = 0, sSecret = 0, raidUnknown = 0, regFail = regFail }
        session.xcap = x
        ns.Monitor("capture",x.on and "active" or "off")
        if x.on and regFail>0 then ns.Monitor("captureError","registration") end
        if x.on then
            session.xrows = {}
            S = { session = session, x = x, xrows = session.xrows, seq = 0 }
            if not pcall(ns.BeginRaidTrace,S,ns.enc) then x.traceError=true;S.trace=nil end
            pcall(startSample,session)
            if not pcall(startStudy,session) then pcall(endStudy,"error") end
            if not pcall(observationStart,session) then observationEnd("error") end
        end
    end
    local kept = 0
    local list = ns.db.sessions
    for i = #list, 1, -1 do
        local s = list[i]
        if type(s) == "table" and s.xrows ~= nil then
            kept = kept + 1
            if kept > KEEP_SESSIONS then s.xrows = nil end
        end
    end
end

-- Called by the recorder before the session closes: the frame in memory is written, then the capture stops.
function ns.CaptureEnd()
    pcall(endStudy,"closed")
    observationEnd("closed")
    pcall(closeSample,"closed")
    local st = S
    if not st then return end
    if not st.dead then
        local ok = pcall(flush)
        if not ok then ns.Monitor("captureError","flush") end
        ns.Monitor("capture",ok and "closed" or "error")
        if not ok and not st.x.stop then st.x.stop = "error" end
        if not st.x.stop then st.x.stop = "end" end
    end
    seal(st,st.x.stop or "error")
    S = nil
end

-- The switch was turned off during the encounter: the frame in memory is written and the capture of this encounter stops for good.
function ns.CaptureOff()
    die("off")
end

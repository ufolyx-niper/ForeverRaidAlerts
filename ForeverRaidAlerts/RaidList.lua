local _,ns=...
-- Only public aura fields may feed ranking. Never inspect native output,
-- visibility, positions or sizes. Native layers and the plain list are exclusive.
local groups,personal,preview,plain,mode={},{},nil,nil,nil
local rankHeight,headHeight=20,22
local dirty,idle=true,0
local publicEmpty
-- Fixed diagnostic labels refer to setup or route selection, never visible auras.
local function record(g,reason)
    g.issue=reason
    g.issues=g.issues or {}
    g.issues[reason]=true
    if ns.enc and ns.enc.boss and ns.enc.boss.raidList==g.rule then
        ns.Diag(g.personal and "wellError" or "listError",reason)
    end
    if ns.enc and ns.enc.boss and ns.enc.boss.raidList==g.rule then ns.Count("list:"..reason) end
end
function ns.RaidListDiagnostics()
    local e=ns.enc
    if not (e and e.boss and e.boss.raidList) then return end
    local function report(g,prefix)
        local key=prefix=="list:setup:" and "native" or "fallback"
        ns.Diag(key,not g and "absent" or g.failed and "failed" or not g.ready and "inactive" or g.possible and "candidate" or "exact")
        if not g then ns.Count(prefix.."absent");return end
        for issue in pairs(g.issues or {}) do ns.Diag(g.personal and "wellError" or "listError",issue,true) end
        ns.Count(prefix..(g.failed and "failed" or not g.ready and "inactive" or g.possible and "candidate" or "exact"))
        if g.rebuilt then ns.Count(prefix.."rebuilt") end
        if g.issue then ns.Count(prefix..g.issue) end
    end
    report(groups[e.id],"list:setup:")
    if e.boss.raidList.personalFallback then report(personal[e.id],"list:well:") end
end
local listener=CreateFrame("Frame")
listener:SetScript("OnEvent",function(_,_,unit)
    if not ns.enc or not ns.enc.listListening then return end
    local token=ns.pub(unit)
    if type(token)~="string" or token=="player" or token:match("^raid%d+$") then dirty=true end
end)
local function listen(enable)
    if listener.UnregisterEvent then pcall(listener.UnregisterEvent,listener,"UNIT_AURA") end
    dirty,idle=false,0
    if enable and ns.enc then ns.enc.listListening=pcall(listener.RegisterEvent,listener,"UNIT_AURA") end
end
local function fontHeight(size)
    if GetPhysicalScreenSize then
        local w,h=GetPhysicalScreenSize()
        w,h=ns.pub(w),ns.pub(h)
        if type(w)=="number" and type(h)=="number" and w>0 and h>0 then
            local k=math.min(w/1920,h/1080)*ns.db.anchors.raidlist.scale
            return math.max(size,math.min(19,math.ceil(9/k)))
        end
    end
    return size
end
local W,H,limit=246,24,6
local function label(parent,x,width,size,height)
    local f=parent:CreateFontString(nil,"OVERLAY")
    f:SetFont(ns.FontPath(),fontHeight(size),"OUTLINE")
    f:SetPoint("LEFT",parent,"LEFT",x,0)
    f:SetSize(width,height or H)
    f:SetWordWrap(false)
    f:SetMaxLines(1)
    f:SetJustifyH("LEFT")
    return f
end
local function accessible(t)
    t=ns.pub(t)
    if type(t)=="table" and canaccesstable and ns.pub(canaccesstable(t))==true then return t end
end
local function component(value)
    value=ns.pub(value)
    if type(value)=="number" and value>=0 and value<=1 then return value end
end
local function classRGB(unit,example)
    local class=example
    if unit then class=ns.pub(select(2,UnitClass(unit))) end
    if type(class)~="string" then return end
    local palette=accessible(RAID_CLASS_COLORS)
    local c=palette and accessible(palette[class])
    if c then return component(c.r),component(c.g),component(c.b) end
end
local function tint(name,unit,example)
    local ok,r,g,b=pcall(classRGB,unit,example)
    if ok and r and g and b and pcall(name.SetTextColor,name,r,g,b) then return r,g,b end
    -- A replacement in the same raid slot must never inherit the previous colour.
    pcall(name.SetTextColor,name,1,1,1)
    return 1,1,1
end
local function displayMember(r)
    ns.DisplayUnitTitle(r)
    return tint(r.name,r.unit)
end

local function backdrop(b)
    local bg=b:CreateTexture(nil,"BACKGROUND")
    bg:SetAllPoints(b)
    bg:SetColorTexture(.035,.055,.085,.64)
end
-- Never measure the text of a unit or aura. Reserve the candidate warning
-- before the spell, including on every preallocated native button.
local function positionCall(r,possible)
    local tagWidth=ns.chinese and 40 or 54
    local start=27+(possible and tagWidth or 0)
    local arrow=possible and 135 or 117
    local function slot(f,x,w)
        f:ClearAllPoints()
        f:SetPoint("LEFT",r.button,"LEFT",x,0)
        f:SetWidth(w)
    end
    r.tag:SetText(possible and ns.L.rl_candidate or "")
    slot(r.tag,26,tagWidth)
    slot(r.spell,start,arrow-start-1)
    slot(r.arrow,arrow,12)
    slot(r.name,arrow+14,211-arrow-14)
end
local function warningFont(tag)
    -- Keep the full warning in its reserved slot even at small UI scales.
    local size=ns.chinese and fontHeight(11) or 11
    tag:SetFont(ns.FontPath(),size,"OUTLINE")
end
local function face(b,possible)
    backdrop(b)
    local icon=b:CreateTexture(nil,"ARTWORK")
    icon:SetPoint("LEFT",b,"LEFT",1,0)
    icon:SetSize(22,22)
    local r={button=b,icon=icon,tag=label(b,26,32,11),name=label(b,0,1,13),
        spell=label(b,0,1,12),time=label(b,213,31,13),arrow=label(b,0,1,12)}
    warningFont(r.tag)
    r.tag:SetTextColor(1,.8,.32)
    r.arrow:SetText(">")
    r.arrow:SetTextColor(.67,.77,.82)
    r.spell:SetTextColor(.94,.96,1)
    r.time:SetJustifyH("RIGHT")
    positionCall(r,possible)
    return r
end
local function numberLabel(b)
    local f=label(b,0,23,12)
    f:SetJustifyH("RIGHT")
    f:SetJustifyV("BOTTOM")
    f:SetTextColor(1,.94,.68)
    return f
end

-- Optional native accent for the *displayed* effect, never an input to
-- filtering. The client owns the bar value and visibility.
local function accent(row,minimum)
    if not row.accent and minimum<=0 then return end
    local b=row.button
    local bar=row.accent
    if not bar then
        bar=CreateFrame("StatusBar",nil,b,"DisableUntrustedLayoutScriptsTemplate")
        bar:EnableMouse(false)
        bar:SetSize(216,2)
        bar:SetPoint("BOTTOMLEFT",b,"BOTTOMLEFT",26,0)
        bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
        bar:SetStatusBarColor(1,.8,.26)
        local bg=bar:CreateTexture(nil,"BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(.95,.52,.16,.85)
        row.accent=bar
    end
    bar:SetAlpha(0)
    if minimum>0 then
        b:SetApplicationBar(bar,{minApplications=minimum,maxApplications=minimum+1})
        bar:SetAlpha(1)
    end
end

local function bindTime(b,time)
    local binding=C_DurationUtil.CreateDurationTextBinding()
    binding:SetFontString(time)
    local fmt=C_StringUtil.CreateNumericRuleFormatter()
    fmt:SetBreakpoints({{threshold=.01,format=""},{threshold=.011,format="%d"}})
    binding:SetFormatter(fmt)
    b:SetDurationText(time,{binding=binding})
end
-- Keep the public label only in this live UI, never in the recorder.
local generation,rosterChanged,namesChanged=0,0,{}
local function stamp(r) return math.max(rosterChanged,namesChanged[r.unit] or 0) end
local function identity(u)
    local name,realm=UnitName(u)
    if not ns.readable(name) or type(name)~="string" or name=="" then return end
    if issecretvalue and issecretvalue(realm) then return end
    if realm~=nil and type(realm)~="string" then return end
    return name,realm or ""
end
local function writeLabel(f,name)
    f.name:SetText(name)
    tint(f.name,f.unit)
end
local function guarded(fn,...)
    local prev=ns.raidConfiguring
    ns.raidConfiguring=true
    local ok=pcall(fn,...)
    local denied=ns.raidConfiguring=="denied"
    ns.raidConfiguring=prev
    return ok and not denied
end
local function report(g,key,value)
    if ns.enc and ns.enc.boss and ns.enc.boss.raidList==g.rule then ns.Diag(key,value) end
end
local function debt(t)
    t.delay=math.min(8,(t.delay or .5)*2)
    t.retry=GetTime()+t.delay
end
local function panel(g,on)
    if (g.visible==true)==on and not g.uncertain then return true end
    if on and g.retry then
        if GetTime()<g.retry then return false end
        report(g,"listRetry","retrying")
    end
    local requested=on
    local p=g.panel
    local ok=guarded(p.SetAlpha,p,on and 1 or 0)
    if not ok then
        record(g,on and "panelShowFailed" or "panelHideFailed")
        debt(g)
        g.uncertain=true
        if not guarded(p.Hide,p) then
            record(g,"panelMaskFailed");report(g,"listPanel","unknown");return false
        end
        g.masked=true
        on=false
    elseif on and g.masked then
        if not guarded(p.Show,p) then
            record(g,"panelRestoreFailed");debt(g);g.uncertain=true;return false
        end
        g.masked=nil
    end
    g.visible,g.uncertain=on,nil
    report(g,"listPanel",on and "show" or "hidden")
    if not ok then report(g,"listRetry","waiting") end
    if ok and on and g.retry then
        g.delay,g.retry=nil,nil
        report(g,"listRetry","recovered")
    end
    return ok or not requested
end
local function hideOthers(keep)
    local ok=true
    for _,pool in ipairs({groups,personal}) do
        for _,g in pairs(pool) do
            if g~=keep and not panel(g,false) then ok=false end
        end
    end
    return ok
end
local function eligible(r,tanks)
    local exists=ns.pub(UnitExists(r.unit))
    if exists~=true or not tanks then return exists end
    local role=ns.pub(UnitGroupRolesAssigned(r.unit))
    if type(role)=="string" then return role=="TANK" end
end
local function gate(g,r,on)
    if r.paused==(not on) and not r.uncertain then return true end
    local ok=guarded(r.host.SetAuraGroupEnabled,r.host,"Targets",on)
    if not ok then
        record(g,on and "groupStartFailed" or "groupStopFailed")
        r.uncertain=true
        return false
    end
    r.paused,r.uncertain=not on,nil
    return true
end
local function pause(g,r,reason)
    if reason~="changed" and reason~="waitingIdentity" and (reason~="staleRoster" or reason~=r.reason) then
        record(g,reason)
    end
    r.reason=reason
    if not gate(g,r,false) then
        if not r.retry or GetTime()>=r.retry then debt(r) end
        return false,false
    end
    return false,true
end
local function syncRow(g,r,writable)
    local tick=stamp(r)
    if r.retry and GetTime()<r.retry and tick==r.attempt then return false,r.paused and not r.uncertain end
    if r.retry and not r.tried then r.tried=true;report(g,"listRetry","retrying") end
    r.attempt=tick
    local ok,exists=pcall(eligible,r,g.tanks)
    if not ok then debt(r);return pause(g,r,"memberFailed") end
    if exists==false then return pause(g,r,"staleRoster") end
    local got,name,realm=pcall(identity,r.unit)
    if not got then debt(r);return pause(g,r,"identityFailed") end
    local dirty=r.stamp~=tick
    if name and (r.title~=name or r.realm~=realm) and exists~=true then
        return pause(g,r,"changed")
    end
    if exists~=true or not name then
        if dirty or r.invalid or r.paused or not r.title or r.reason then return pause(g,r,"waitingIdentity") end
        return true,true,"unknown"
    end
    local changed=r.title~=name or r.realm~=realm
    local restyle=dirty and (namesChanged[r.unit] or 0)>(r.stamp or 0)
    if changed or r.invalid or (restyle and writable) then
        if not writable then return pause(g,r,r.invalid and "waitingIdentity" or "changed") end
        if #r.faces>0 then
            r.invalid=true
            for _,f in ipairs(r.faces) do
                if not guarded(writeLabel,f,name) then debt(r);return pause(g,r,"nameFailed") end
            end
        end
        r.invalid=nil
        r.title,r.realm=name,realm
    end
    r.stamp=tick
    if r.paused or r.uncertain then
        if not gate(g,r,true) then debt(r);return false,false end
    end
    local recovered=r.reason or r.retry
    r.retry,r.delay,r.reason,r.tried=nil,nil,nil,nil
    return true,true,recovered and "recovered" or (changed and "rebind" or "unchanged")
end
local function syncRows(g,preparing)
    local ok,secret=pcall(C_Secrets and C_Secrets.ShouldAurasBeSecret)
    local writable=ok and ns.pub(secret)==false
    local any,safe,paused,missing,changed,recovered,rebind=false,true,false,false,false,false,false
    for _,r in pairs(g.rows) do
        if r.active then
            local active,isolated,status=syncRow(g,r,writable)
            any=any or active
            safe=safe and isolated
            paused=paused or not active
            missing=missing or status=="unknown" or r.reason=="waitingIdentity"
            changed=changed or r.reason=="changed"
            recovered=recovered or status=="recovered"
            rebind=rebind or status=="rebind"
        end
    end
    if not preparing then
        if any and not paused and g.hadPause then recovered=true end
        g.hadPause=paused
        report(g,"listRoster",changed and "changed" or missing and "waitingIdentity" or paused and "partial" or "ready")
        report(g,"listLabels",not writable and "restricted" or rebind and "rebind" or "prebound")
        report(g,"listGroup",not safe and "failed" or paused and (any and "partial" or "paused") or "ready")
        if recovered and not paused then report(g,"listRetry","recovered")
        elseif paused then report(g,"listRetry","waiting") end
    end
    return safe and any
end


local function bind(g,r,b)
    b:SetMouseClickEnabled(false)
    b:SetMouseMotionEnabled(false)
    b:SetSize(W,H)
    local row=face(b,g.possible)
    row.unit=r.unit
    local time=row.time
    if not pcall(b.SetIcon,b,row.icon) then record(g,"iconFailed");error("icon") end
    if not pcall(b.SetSpellName,b,row.spell) then record(g,"spellFailed");error("spell") end
    if not pcall(bindTime,b,time) then record(g,"timerFailed") end
    row.count=numberLabel(b)
    if not pcall(function() b:SetApplicationCount(row.count,{}) end) then record(g,"countFailed") end
    if g.rule.stackControl then pcall(accent,row,ns.db.raidWellMin) end
    if g.personal then
        row.name:SetText(ns.L.rl_self)
    else
        local ok,name,realm=pcall(identity,r.unit)
        if not ok or not name or not guarded(writeLabel,row,name) then
            r.invalid=true
            record(g,not ok and "identityFailed" or not name and "waitingIdentity" or "nameFailed")
        elseif #r.faces==0 then
            r.title,r.realm,r.stamp=name,realm,stamp(r)
        elseif r.title~=name or r.realm~=realm then r.invalid=true end
    end
    r.faces[#r.faces+1]=row
end

local function locked()
    local ok,v=pcall(ns.AuraRestricted)
    return not ok or ns.pub(v)~=false
end
local function selected(rule)
    local ids={}
    local never=Enum and Enum.SecrecyLevel and Enum.SecrecyLevel.NeverSecret
    for _,id in ipairs(rule.ids) do
        local fn=C_Secrets and C_Secrets.GetSpellAuraSecrecy
        local ok,v=pcall(fn,id)
        if not ok or never==nil or ns.pub(v)~=never then
            if ns.db.raidCandidates and rule.possible then return ns.copy(rule.possible),true end
            return
        end
        ids[id]=true
    end
    return {includeSpellIDs=ids},false
end
local function member(u,tanks)
    if ns.pub(UnitExists(u))~=true then return false end
    return not tanks or ns.pub(UnitGroupRolesAssigned(u))=="TANK"
end
-- The player can switch off every other icon bar. Do not depend on
-- another module having loaded the native template or its policy enum.
local function loadNative()
    local api=C_AddOns
    if not api then return false end
    local ok,loaded=pcall(api.IsAddOnLoaded,"Blizzard_AuraContainer")
    if not ok or ns.pub(loaded)~=true then
        ok,loaded=pcall(api.LoadAddOn,"Blizzard_AuraContainer")
        if not ok or ns.pub(loaded)~=true then return false end
    end
    return CustomAuraContainerAuraProcessingPolicy~=nil and not locked()
end
local function makeHost(g,r)
    local c=CreateFrame("AuraContainer",nil,g.panel,"CustomAuraContainerTemplate, DisableUntrustedLayoutScriptsTemplate")
    r.host=c
    g.initializing=true
    c:SetEnabled(false)
    c:EnableMouse(false)
    c:SetSize(W,1) -- empty stride until native flow takes over
    c:SetAuraProcessingPolicy(CustomAuraContainerAuraProcessingPolicy.None)
    if not pcall(c.SetUnit,c,r.unit) then record(g,"unitFailed");error("unit") end
    c:SetFlowLayoutAxis(AnchorUtil.FlowLayoutAxis.Vertical)
    c:SetFlowLayoutAnchorPoint("TOPLEFT")
    c:SetFlowLayoutGrowthDirection(AnchorUtil.FlowDirection.Right,AnchorUtil.FlowDirection.Down)
    c:SetFlowLayoutMaximumLineSize(1000)
    g.initializing=nil
    return c
end
local function retire(g)
    local clean=panel(g,false)
    g.ready=false
    for _,r in pairs(g.rows) do
        if r.host then
            if not guarded(r.host.SetEnabled,r.host,false) then record(g,"hostStopFailed");clean=false end
            if not guarded(r.host.Hide,r.host) then record(g,"hostHideFailed");clean=false end
        end
        r.active=false
    end
    g.retiring=not clean
    return clean
end
local function setup(g,filters,possible)
    if filters and not loadNative() then
        g.prep="nativeMissing";record(g,"nativeMissing")
        panel(g,false)
        g.ready=false
        return
    end
    local tanks=possible and g.rule.tankCandidate
    -- One member may hold both marks or two different effects with the
    -- same name. Keep short-duration fallback rows narrow as before.
    local capacity=math.min(4,#g.rule.ids)
    if g.personal then capacity=limit
    elseif possible then capacity=filters.includeDispelTypes and math.min(2,capacity) or 1 end
    local slots={}
    if g.personal then slots[1]=1
    else
        for i=1,40 do
            local ok,present=pcall(member,"raid"..i,tanks)
            if not ok then record(g,"memberFailed")
            elseif present then slots[#slots+1]=i end
        end
    end
    local gap=ns.db.raidGap
    local key=table.concat(slots,",").."/"..gap.."/"..tostring(possible).."/"..tostring(g.rule.stackControl and ns.db.raidWellMin or 0)
    g.prep=not filters and "noFilter" or #slots==0 and "noMembers" or nil
    if g.ready and g.key==key and filters then return end
    if not retire(g) then return end
    if g.failed or not filters or #slots==0 then return end
    g.tanks=tanks
    g.possible=possible
    -- A native empty flow occupies one unit. Include that unit in the
    -- occupied stride and subtract it once at each edge, never in Lua reads.
    local prev
    g.panel:SetSize(W,limit*(H+gap)-gap)
    for _,i in ipairs(slots) do
        local r=g.rows[i] or {unit=g.personal and "player" or "raid"..i,faces={}}
        g.rows[i]=r
        local c=r.host or makeHost(g,r)
        c:ClearAllPoints()
        if prev then c:SetPoint("TOPLEFT",prev,"BOTTOMLEFT",0,1)
        else c:SetPoint("TOPLEFT",g.panel,"TOPLEFT",0,0) end
        prev=c
        local layout={elementWidth=W,elementHeight=H+gap+1,elementSpacing=-1,lineSpacing=0}
        if not r.added then
            g.initializing=true
            c:AddAuraGroup("Targets","HARMFUL",{candidateFilters=filters,maxFrameCount=capacity,layout=layout,
                initializeFrame=function(b)
                    if not pcall(bind,g,r,b) then
                        g.failed=true
                        panel(g,false)
                        record(g,"bindFailed")
                    end
                end})
            g.initializing=nil
            if g.failed then error("native bind failed") end
            r.added=true
        else
            if r.capacity~=capacity then c:SetAuraGroupMaxFrameCount("Targets",capacity) end
            c:SetAuraGroupCandidateFilters("Targets",filters)
            c:SetAuraGroupLayout("Targets",layout)
            if g.rule.stackControl then
                for _,cell in ipairs(r.faces) do pcall(accent,cell,ns.db.raidWellMin) end
            end
            if r.possible~=possible then
                for _,row in ipairs(r.faces) do positionCall(row,possible) end
            end
        end
        r.possible,r.capacity=possible,capacity
        if not guarded(c.Show,c) or not guarded(c.SetEnabled,c,true) then
            record(g,"hostStartFailed");retire(g);return
        end
        if g.failed or ns.raidConfiguring=="denied" then error("raid list unavailable") end
        r.active=true
    end
    g.key,g.ready=key,true
    g.minimum=ns.db.raidWellMin
end
local function configure(b,selfOnly)
    local pool=selfOnly and personal or groups
    local g=pool[b.id]
    -- AddAuraGroup preallocates buttons. Updating filters cannot re-run
    -- a failed initializer. Allow one fresh group per boss and pool per login.
    if g and g.failed then
        if g.rebuilt or not loadNative() then return end
        ns.raidConfiguring=true
        local clean=retire(g)
        local denied=ns.raidConfiguring=="denied"
        ns.raidConfiguring=nil
        if denied then record(g,"denied");return end
        if not clean then return end
        g.rebuilt=true
    end
    if not g or g.failed then
        local panel=CreateFrame("Frame",nil,ns.Anchor("raidlist"))
        if not guarded(panel.SetAlpha,panel,0) then
            ns.Diag(selfOnly and "wellError" or "listError","panelHideFailed")
            return
        end
        panel:EnableMouse(false)
        panel:SetPoint("TOPLEFT")
        panel:SetClipsChildren(true)
        g={rule=b.raidList,panel=panel,rows={},personal=selfOnly,rebuilt=g and g.rebuilt,issue=g and g.issue,issues=g and g.issues}
        pool[b.id]=g
    end
    ns.raidConfiguring=true
    local ok=pcall(function()
        if selfOnly then
            -- The Well fallback may overlap an all-source personal bar. Let the client
            -- show actual names; never label a generic effect as the boss spell.
            setup(g,{isFromPlayerOrPlayerPet=true},true)
        else
            setup(g,selected(g.rule))
            if g.ready then syncRows(g,true) end
        end
    end)
    if not ok or ns.raidConfiguring=="denied" then
        if ns.raidConfiguring=="denied" then record(g,"denied")
        elseif not g.failed then record(g,"setupFailed") end
        if g.initializing then g.failed=true;g.initializing=nil end
        pcall(retire,g)
    end
    ns.raidConfiguring=nil
end
local function clearPlain()
    if plain then
        plain:Hide()
        plain.ranks:Hide()
        for _,c in ipairs(plain.items) do c.frame:Hide();c.unit=nil;c.name:SetText("") end
    end
end
local function dim()
    mode=nil
    hideOthers(nil)
    clearPlain()
end

-- While the recorder is still attached, capture any failed final mask.
function ns.RaidListClose()
    hideOthers(nil)
end

local function selfWanted()
    return ns.db.raidWellSelf and ns.db.auraBar.self~=false and ns.PersonalMode()=="standard"
end

-- A plain, unprotected frame, populated exclusively from a complete public
-- sample. Never infer a match from what a native container is displaying.
local function directRow(parent,possible)
    local b=CreateFrame("Frame",nil,parent)
    b:EnableMouse(false)
    b:SetSize(W,H)
    local r=face(b,possible)
    r.frame,r.count=b,numberLabel(b)
    b:Hide()
    return r
end
local function place(frame,parent,y)
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT",parent,"TOPLEFT",0,-y)
end
local function countdown(row,expires)
    local left=expires and expires-GetTime()
    if left and left>0 then
        row.time:SetText(math.ceil(left))
        if left<=2 then row.time:SetTextColor(1,.42,.29)
        else row.time:SetTextColor(1,1,1) end
    else row.time:SetText("") end
end

-- Only the fully readable ranked path uses this panel. Native rows keep
-- their own icon, real title and stack binding even if all look alike.
local function rankPanel(parent,capacity)
    local p=CreateFrame("Frame",nil,parent)
    p:Hide()
    p:EnableMouse(false)
    p.owner=parent
    p:SetSize(W,headHeight)
    backdrop(p)
    p.icon=p:CreateTexture(nil,"ARTWORK")
    p.icon:SetSize(20,20)
    p.icon:SetPoint("LEFT",1,0)
    p.title=label(p,27,162,13,headHeight)
    p.more=label(p,190,50,12,headHeight)
    p.more:SetJustifyH("RIGHT")
    p.more:SetTextColor(.76,.86,.91)
    p.items={}
    for i=1,capacity do
        local b=CreateFrame("Frame",nil,p)
        b:EnableMouse(false)
        b:SetSize(W,rankHeight)
        backdrop(b)
        local fill=b:CreateTexture(nil,"BORDER")
        fill:SetPoint("LEFT")
        local row={frame=b,fill=fill,name=label(b,7,135,13,rankHeight),
            time=label(b,144,36,12,rankHeight),count=label(b,181,59,16,rankHeight)}
        row.time:SetJustifyH("RIGHT")
        row.count:SetJustifyH("RIGHT")
        row.count:SetTextColor(1,.88,.66)
        p.items[i]=row
    end
    return p
end
local function layoutRanks(p,y)
    place(p,p.owner,y)
    p.title:SetFont(ns.FontPath(),fontHeight(13),"OUTLINE")
    p.more:SetFont(ns.FontPath(),fontHeight(12),"OUTLINE")
    for i,row in ipairs(p.items) do
        place(row.frame,p,headHeight+(i-1)*rankHeight+i*ns.db.raidGap)
        row.name:SetFont(ns.FontPath(),fontHeight(13),"OUTLINE")
        row.time:SetFont(ns.FontPath(),fontHeight(12),"OUTLINE")
        row.count:SetFont(ns.FontPath(),fontHeight(16),"OUTLINE")
    end
end
local function showRanks(p,rows,title,icon)
    p.title:SetText(title)
    p.icon:SetTexture(icon)
    p.more:SetText(#rows>#p.items and ("+"..(#rows-#p.items)) or "")
    for i,row in ipairs(p.items) do
        local data=rows[i]
        row.frame:Hide()
        row.name:SetText("")
        row.unit=nil
        if data then
            local r,g,b
            if data.sample then
                row.name:SetText(data.sample)
                r,g,b=tint(row.name,nil,data.class)
            else
                row.unit=data.unit
                r,g,b=displayMember(row)
            end
            row.count:SetText(data.n)
            row.fill:SetSize(math.max(1,W*(data.n/rows[1].n)),rankHeight)
            row.fill:SetColorTexture(r,g,b,.22)
            countdown(row,data.expires)
            row.frame:Show()
        end
    end
    p:Show()
end
local function plainRows()
    if not plain then
        local p=CreateFrame("Frame",nil,ns.Anchor("raidlist"))
        p:Hide()
        p:EnableMouse(false)
        p:SetAllPoints()
        p.items={}
        for i=1,limit do p.items[i]=directRow(p) end
        p.ranks=rankPanel(p,limit)
        layoutRanks(p.ranks,0)
        plain=p
    end
    return plain.items
end
local function publicAllowed(rule)
    if not C_Secrets or not C_Secrets.ShouldSpellAuraBeSecret or not C_UnitAuras
        or not C_UnitAuras.GetUnitAuras or not canaccesstable or not issecretvalue or not C_Secrets.ShouldAurasBeSecret then
        ns.Diag("access","apiMissing");return false
    end
    local all=ns.pub(C_Secrets.ShouldAurasBeSecret())
    if all~=false then ns.Diag("access",all==true and "globalSecret" or "globalUnknown");return false end
    for _,id in ipairs(rule.ids) do
        local v=ns.pub(C_Secrets.ShouldSpellAuraBeSecret(id))
        if v~=false then ns.Diag("access",v==true and "spellSecret" or "spellUnknown");return false end
    end
    ns.Diag("access","public")
    return true
end
local function matches(rule,id)
    for _,s in ipairs(rule.ids) do if id==s then return true end end
    return false
end
local function inspect(u,rule,seat)
    if ns.db.perfEnabled and ns.enc then ns.Count("list:member") end
    if ns.pub(UnitExists(u))~=true or ns.pub(UnitIsConnected(u))~=true
        or ns.pub(UnitIsVisible(u))~=true then return false end
    local list=accessible(C_UnitAuras.GetUnitAuras(u,"HARMFUL"))
    if not list then return false end
    local byID={}
    local count,last=0,0
    for index,raw in pairs(list) do
        index=ns.pub(index)
        if type(index)~="number" or index<1 or index>4096 or index~=math.floor(index) then return false end
        count=count+1
        last=math.max(last,index)
        local a=accessible(raw)
        if not a then return false end
        local id=ns.pub(a.spellId)
        if type(id)~="number" or id<=0 then return false end
        if matches(rule,id) then
            local n=ns.pub(a.applications)
            if type(n)~="number" or not (n>=0 and n<math.huge and n==math.floor(n)) then
                if rule.stackControl then pcall(ns.WellProof,"inaccessible",seat) end
                return false
            end
            local exp=ns.pub(a.expirationTime)
            if type(exp)=="number" and exp>0 and exp<=GetTime() then
                if rule.stackControl then pcall(ns.WellProof,"expiredAura",seat) end
                return false
            end
            local expires=type(exp)=="number" and exp>0 and exp<math.huge and exp or nil
            local prev=byID[id]
            if not prev or n>prev.n or (n==prev.n and (expires or 0)>(prev.expires or 0)) then
                byID[id]={n=n,unit=u,seat=seat,id=id,expires=expires}
            end
        end
    end
    if count~=last then return false end
    if not rule.stackControl then return true,nil,byID end
    local best
    for _,id in ipairs(rule.ids) do
        local item=byID[id]
        if item and (not best or item.n>best.n) then best=item end
    end
    return true,best,byID
end
local function collect(rule,minimum)
    local n=ns.pub(GetNumGroupMembers())
    if type(n)~="number" or not (n>=1 and n<=40 and n==math.floor(n)) or ns.pub(IsInRaid())~=true then return end
    local rows={}
    for i=1,n do
        local ok,item,byID=inspect("raid"..i,rule,i)
        if not ok then return end
        if rule.stackControl then
            pcall(ns.WellProof,not item and "empty" or item.n<minimum and "below" or "observed",i,item and item.n)
            if item and item.n>=minimum then rows[#rows+1]=item end
        else
            for _,id in ipairs(rule.ids) do
                if byID[id] then rows[#rows+1]=byID[id] end
            end
        end
    end
    if ns.pub(GetNumGroupMembers())~=n then return end
    if rule.stackControl then
        table.sort(rows,function(a,b)
            if a.n==b.n then return a.seat<b.seat end
            return a.n>b.n
        end)
    end
    return rows
end
local function drawPublic(rows,how)
    local cells=plainRows()
    plain.ranks:Hide()
    local ranked=how=="ranked"
    if ranked and rows[1] then
        local id=rows[1].id
        local title=ns.pub(C_Spell.GetSpellName(id))
        local texture=ns.pub(C_Spell.GetSpellTexture(id))
        if type(title)~="string" or title=="" or not texture then return false end
        showRanks(plain.ranks,rows,title,texture)
    end
    for i,c in ipairs(cells) do
        local data=not ranked and rows[i]
        local b=c.frame
        b:Hide()
        c.name:SetText("")
        c.unit=nil
        if data then
            local title=ns.pub(C_Spell.GetSpellName(data.id))
            local texture=ns.pub(C_Spell.GetSpellTexture(data.id))
            if type(title)~="string" or title=="" or not texture then return false end
            c.spell:SetText(title)
            c.icon:SetTexture(texture)
            c.unit=data.unit
            if how=="self" then c.name:SetText(ns.L.rl_self);tint(c.name,"player")
            else displayMember(c) end
            c.count:SetText(data.n>1 and data.n or "")
            if how=="self" and ns.db.raidWellMin>0 and data.n>=ns.db.raidWellMin then
                c.count:SetTextColor(1,.55,.18)
            else c.count:SetTextColor(1,.94,.68) end
            countdown(c,data.expires)
            place(b,plain,(H+ns.db.raidGap)*(i-1))
            b:Show()
        end
    end
    if not hideOthers(nil) then return false end
    mode=how
    plain:Show()
    return true
end
local function tryDirect(rule,minimum)
    if not publicAllowed(rule) then pcall(ns.WellProof,"restricted");ns.Diag("scan","restricted");ns.Count("list:restricted");return false end
    local rows=collect(rule,minimum)
    if rows and rule.stackControl then pcall(ns.WellProof,"observed") end
    if not rows then pcall(ns.WellProof,"incomplete");ns.Diag("scan","incomplete");ns.Count("list:incomplete");return false end
    if #rows==0 then
        publicEmpty=true
        ns.Diag("scan","empty");ns.Count("list:empty")
        mode="empty"
        -- A complete empty sample is authoritative for the Well threshold.
        -- Else keep native updates visible between scans.
        return rule.stackControl~=nil
    end
    ns.Diag("scan","matched")
    return drawPublic(rows,rule.stackControl and "ranked" or "public")
end
local function trySelf(rule)
    if not publicAllowed(rule) then return false end
    local ok,item=inspect("player",rule,0)
    if not ok then return false end
    if not item then mode="selfEmpty";return true end
    return drawPublic({item},"self")
end
local function showGroup(g)
    if not g or g.failed or not g.ready or (g.possible and not ns.db.raidCandidates) then
        ns.Diag("listPrep",not g and (locked() and "restricted" or "absent") or g.failed and "failed"
            or not g.ready and (g.prep or g.issue or "inactive") or "disabled")
        return false
    end
    if g.rule.stackControl and g.minimum~=ns.db.raidWellMin then ns.Diag("listPrep","changed");return false end
    ns.Diag("listPrep","ready")
    if not syncRows(g,false) or not hideOthers(g) or not panel(g,true) then
        mode=nil
        return false
    end
    mode=g.possible and "candidate" or "ordered"
    return true
end
local function choose()
    mode=nil
    clearPlain()
    publicEmpty=false
    local e=ns.enc
    local rule=e and e.boss and e.boss.raidList
    if not rule then return end
    if not ns.db.enabled or not ns.db.raidList or ns.unlocked then pcall(ns.WellProof,"disabled");ns.Diag("scan","disabled");return end
    if ns.CurrentMap()~=e.map then ns.Diag("scan","mapMismatch");return end
    local minimum=rule.stackControl and ns.db.raidWellMin or 0
    if (not rule.stackControl or minimum>0) and ns.pub(IsInRaid())==true then
        local ok,done=pcall(tryDirect,rule,minimum)
        if ok and done then return end
        if not ok then pcall(ns.WellProof,"error");ns.Diag("listError","scanFailed");ns.Count("list:scanFailed") end
        local ready,shown=pcall(showGroup,groups[e.id])
        if not ready then mode=nil;ns.Diag("listError","panelFailed");ns.Count("list:panelFailed") end
        if ready and shown then return end
    else
        if rule.stackControl then pcall(ns.WellProof,minimum<=0 and "thresholdOff" or "noScan") end
        ns.Diag("scan",rule.stackControl and minimum<=0 and "thresholdOff" or "notRaid")
    end
    if rule.personalFallback and selfWanted() then
        local ok,done=pcall(trySelf,rule)
        if not ok then ns.Diag("wellError","scanFailed") end
        if ok and done then return end
        local g=personal[e.id]
        if g and g.ready and not g.failed and g.minimum==ns.db.raidWellMin then
            if hideOthers(g) and panel(g,true) then mode="personalCandidate" end
        end
    end
end

local function present()
    choose()
    if not mode or mode=="empty" or mode=="selfEmpty" then hideOthers(nil) end
end
local function prepare(b,pool,want,selfOnly)
    if want then
        local ok=pcall(configure,b,selfOnly)
        if not ok then
            ns.raidConfiguring=nil
            if pool[b.id] then pool[b.id].ready=false end
        end
    elseif pool[b.id] and (pool[b.id].ready or pool[b.id].retiring) then
        ns.raidConfiguring=true
        pcall(retire,pool[b.id])
        ns.raidConfiguring=nil
    end
end
local function refresh(why)
    if not ns.db then return end
    if why=="PLAYER_REGEN_DISABLED" and ns.unlocked and preview and preview:IsShown() then ns.SetUnlocked(false) end
    if why=="end" then listen(false) end
    if ns.enc or not ns.db.enabled or not ns.db.raidList or why=="PLAYER_REGEN_DISABLED" then
        if preview then preview:Hide() end
    end
    if ns.enc then return present() end
    if why=="settings" then ns.RaidListPosition() end
    dim()
    if locked() or ns.unlocked then return end
    local map=ns.db.enabled and ns.db.raidList and ns.CurrentMap()
    for _,b in pairs(ns.bosses) do
        local rule=b.raidList
        if rule then
            local here=map==b.map
            prepare(b,groups,here and ns.pub(IsInRaid())==true and (not rule.stackControl or ns.db.raidWellMin>0),false)
            if rule.personalFallback then
                prepare(b,personal,here and selfWanted(),true)
            end
        end
    end
end
function ns.RaidListRefresh(why)
    local before=mode
    idle,dirty=0,false
    local e=ns.enc
    local measuring=ns.db and ns.db.perfEnabled and ns.db.raidList and ns.db.enabled
        and e and e.boss and e.boss.raidList and ns.RecSession()
    local start=measuring and ns.PerfClock()
    local counts=measuring and measuring.counts
    local members=counts and (counts["list:member"] or 0)
    if not pcall(refresh,why) then ns.raidConfiguring=nil;pcall(dim);ns.Diag("listError","refreshFailed");ns.Count("list:refreshFailed") end
    if e and e.boss and e.boss.raidList then
        ns.Diag("team",ns.db.raidList and "on" or "off")
        ns.Diag("candidates",ns.db.raidCandidates and "on" or "off")
        ns.Diag("wellSelf",ns.db.raidWellSelf and "on" or "off")
        ns.Diag("route",mode or (ns.db.enabled and ns.db.raidList and "unavailable" or "off"))
    end
    if e and e.boss and e.boss.raidList and (why=="ENCOUNTER_START" or before~=mode) then
        ns.Count("list:route:"..(mode or (ns.db.enabled and ns.db.raidList and "unavailable" or "off")))
    end
    if counts and (counts["list:member"] or 0)>members then
        ns.Count("list:batch")
        local finish=start and ns.PerfClock()
        if finish and finish>=start then
            local us=math.floor((finish-start)*1000000+.5)
            counts["list:peakUs"]=math.max(counts["list:peakUs"] or 0,us)
        end
    end
    if (why~="sample" or before~=mode) and ns.OptionsShown then
        local ok,visible=pcall(ns.OptionsShown)
        if ok and visible then pcall(ns.OptionsRefresh) end
    end
end
local function modeText()
    local L=ns.L
    if mode=="personalCandidate" then return L.rl_self.." · "..L.rl_candidate end
    if mode=="candidate" then return L.rl_candidate.." · "..L.rl_ordered end
    if mode=="empty" then return L.rl_empty end
    if mode=="selfEmpty" then return L.rl_selfEmpty end
    if mode=="self" then return L.rl_self end
    if mode=="ordered" then return L.rl_ordered end
    if mode=="public" then return L.rl_public end
    if mode=="ranked" then return L.rl_ranked end
end
function ns.RaidListStatus()
    if not ns.db.enabled or not ns.db.raidList then return ns.L.ab_off end
    if ns.enc then return modeText() or ns.L.rl_unavailable end
    if locked() then return ns.L.rl_waiting end
    local m=ns.CurrentMap()
    for _,b in pairs(ns.bosses) do
        if b.map==m and b.raidList then
            local g=groups[b.id]
            if g and g.ready and not g.failed then return g.possible and ns.L.rl_candidate or ns.L.rl_exact end
            local s=personal[b.id]
            if s and s.ready and not s.failed and selfWanted() then return ns.L.rl_self end
        end
    end
    return ns.L.rl_trial
end
function ns.RaidListReport()
    local L=ns.L
    print(L.rl_roster.." "..ns.version.." · "..ns.RaidListStatus())
    local session=ns.db.perfEnabled and ns.RecSession()
    local counts=session and session.counts
    if counts and counts["list:peakUs"] then
        print(L.rl_cost:format(counts["list:batch"],counts["list:member"],counts["list:peakUs"]/1000))
    end
    local rule=ns.enc and ns.enc.boss and ns.enc.boss.raidList
    if rule then
        for _,id in ipairs(rule.ids) do
            local ok,v=pcall(C_Secrets and C_Secrets.GetSpellAuraSecrecy,id)
            local live,secret=pcall(C_Secrets and C_Secrets.ShouldSpellAuraBeSecret,id)
            local level=ok and ns.pub(v) or nil
            print(L.rl_check,id,type(level)=="number" and level or "?",
                "ShouldSpellAuraBeSecret",live and type(ns.pub(secret))=="boolean" and tostring(secret) or "?")
        end
    end
    print(L.rl_candidates.." "..(ns.db.raidCandidates and "+" or "-").." / "..L.rl_well.." "..ns.db.raidWellMin
        .." / "..L.rl_self.." "..(selfWanted() and "+" or "-"))
end
local function restyle(r)
    if not r.name then return end
    r.name:SetFont(ns.FontPath(),fontHeight(13),"OUTLINE")
    r.spell:SetFont(ns.FontPath(),fontHeight(12),"OUTLINE")
    r.time:SetFont(ns.FontPath(),fontHeight(13),"OUTLINE")
    r.arrow:SetFont(ns.FontPath(),fontHeight(12),"OUTLINE")
    warningFont(r.tag)
    if r.count then r.count:SetFont(ns.FontPath(),fontHeight(12),"OUTLINE") end
end
local function draw()
    for i,row in ipairs(preview.rows) do
        restyle(row)
        tint(row.name,nil,i==1 and "HUNTER" or "MAGE")
        place(row.frame,preview,(i-1)*(H+ns.db.raidGap))
    end
    layoutRanks(preview.ranks,#preview.rows*(H+ns.db.raidGap))
end
function ns.RaidListPosition()
    if preview then draw() end
    if ns.enc or locked() then return end
    if plain then
        for _,cell in ipairs(plain.items) do restyle(cell) end
        layoutRanks(plain.ranks,0)
    end
    for _,pool in ipairs({groups,personal}) do
        for _,g in pairs(pool) do
            for _,r in pairs(g.rows) do
                for _,cell in ipairs(r.faces) do restyle(cell) end
            end
        end
    end
end
function ns.RaidListPreview(on)
    if preview then preview:Hide() end
    if not on or ns.enc or not ns.db.enabled or not ns.db.raidList or ns.pub(InCombatLockdown())~=false then return end
    if not preview then
        local samples,rankID={}
        for _,b in pairs(ns.bosses) do
            local rule=b.raidList
            if rule and rule.stackControl then rankID=rule.ids[1]
            elseif rule then
                for _,id in ipairs(rule.ids) do table.insert(samples,id) end
            end
        end
        table.sort(samples)
        local function sample(id)
            local info=id and C_Spell and C_Spell.GetSpellInfo and C_Spell.GetSpellInfo(id)
            info=accessible(info) or {}
            return ns.pub(info.name) or ("#"..(id or 1)),ns.pub(info.iconID) or 134400
        end
        local p=CreateFrame("Frame",nil,ns.Anchor("raidlist"))
        p:Hide()
        p:EnableMouse(false)
        p:SetAllPoints()
        p.rows={}
        for i=1,2 do
            local row=directRow(p,i==2)
            local title,texture=sample(samples[i])
            row.icon:SetTexture(texture)
            row.spell:SetText(title)
            row.name:SetText(ns.L.rl_sample.." "..i)
            countdown(row,GetTime()+(i==1 and 2 or 5))
            row.frame:Show()
            p.rows[i]=row
        end
        p.ranks=rankPanel(p,3)
        showRanks(p.ranks,{
            {n=36,sample=ns.L.rl_sample.." 3",class="DRUID"},
            {n=24,sample=ns.L.rl_sample.." 4",class="WARRIOR"},
            {n=12,sample=ns.L.rl_sample.." 1",class="HUNTER"},
        },sample(rankID))
        preview=p
    end
    draw()
    preview:Show()
end
function ns.RaidListPreviewing() return preview and preview:IsShown() or false end
local deferred
for _,event in ipairs({"ENCOUNTER_START","PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","GROUP_ROSTER_UPDATE",
    "PLAYER_ROLES_ASSIGNED","UNIT_NAME_UPDATE","ZONE_CHANGED_NEW_AREA","ADDON_RESTRICTION_STATE_CHANGED"}) do
    pcall(ns.On,event,function(_,unit)
        if event=="ADDON_RESTRICTION_STATE_CHANGED" then
            if not deferred then
                deferred=true
                C_Timer.After(0,function()
                    deferred=nil
                    ns.RaidListRefresh("restriction")
                    if not ns.enc then pcall(ns.RaidListPosition) end
                end)
            end
            return
        end
        if event=="UNIT_NAME_UPDATE" then
            unit=ns.pub(unit)
            if type(unit)~="string" or not unit:match("^raid%d+$") then return end
            namesChanged[unit]=generation+1
            generation=generation+1
        elseif event=="GROUP_ROSTER_UPDATE" then
            generation=generation+1
            rosterChanged=generation
        end
        ns.RaidListRefresh(event)
        if event=="ENCOUNTER_START" then
            local encounter=ns.enc
            if not (encounter and encounter.boss and encounter.boss.raidList) then return end
            listen(true)
            local function poll()
                if ns.enc~=encounter then return end
                -- The game already refreshes native rows. Revisit the public
                -- path when readable, or when leaving a previous public result.
                if ns.db.enabled and ns.db.raidList then
                    local ok,allowed=pcall(publicAllowed,encounter.boss.raidList)
                    if not ok then ns.Diag("access","unknown") end
                    if publicEmpty and ok and allowed and not dirty and idle<2 and encounter.listListening then
                        idle=idle+1
                    elseif mode=="candidate" or mode=="ordered" or publicEmpty or not mode or (ok and allowed) or mode=="ranked" or mode=="public" or mode=="self"
                        or mode=="empty" or mode=="selfEmpty" then
                        ns.RaidListRefresh("sample")
                    end
                end
                ns.After(.4,poll,"list")
            end
            ns.After(.4,poll,"list")
        end
    end)
end

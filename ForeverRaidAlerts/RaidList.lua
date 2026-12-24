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
        if not pcall(displayMember,row) then record(g,"nameFailed") end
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
    c:SetEnabled(false)
    c:EnableMouse(false)
    c:SetSize(W,1) -- empty stride until native flow takes over
    c:SetAuraProcessingPolicy(CustomAuraContainerAuraProcessingPolicy.None)
    if not pcall(c.SetUnit,c,r.unit) then record(g,"unitFailed");error("unit") end
    c:SetFlowLayoutAxis(AnchorUtil.FlowLayoutAxis.Vertical)
    c:SetFlowLayoutAnchorPoint("TOPLEFT")
    c:SetFlowLayoutGrowthDirection(AnchorUtil.FlowDirection.Right,AnchorUtil.FlowDirection.Down)
    c:SetFlowLayoutMaximumLineSize(1000)
    return c
end
local function retire(g)
    g.panel:SetAlpha(0)
    g.ready=false
    for _,r in pairs(g.rows) do
        if r.host then
            local off=pcall(r.host.SetEnabled,r.host,false)
            local hidden=pcall(r.host.Hide,r.host)
            if not off or not hidden then g.failed=true end
        end
        r.active=false
    end
end
local function setup(g,filters,possible)
    if filters and not loadNative() then
        record(g,"nativeMissing")
        g.panel:SetAlpha(0)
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
            if member("raid"..i,tanks) then slots[#slots+1]=i end
        end
    end
    local gap=ns.db.raidGap
    local key=table.concat(slots,",").."/"..gap.."/"..tostring(possible).."/"..tostring(g.rule.stackControl and ns.db.raidWellMin or 0)
    if g.ready and g.key==key then return end
    retire(g)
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
            c:AddAuraGroup("Targets","HARMFUL",{candidateFilters=filters,maxFrameCount=capacity,layout=layout,
                initializeFrame=function(b)
                    if not pcall(bind,g,r,b) then
                        g.failed=true
                        pcall(g.panel.SetAlpha,g.panel,0)
                        record(g,"bindFailed")
                    end
                end})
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
        c:Show()
        c:SetEnabled(true)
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
        retire(g)
        local denied=ns.raidConfiguring=="denied"
        ns.raidConfiguring=nil
        if denied then record(g,"denied");return end
        g.rebuilt=true
    end
    if not g or g.failed then
        local panel=CreateFrame("Frame",nil,ns.Anchor("raidlist"))
        panel:SetAlpha(0)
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
        else setup(g,selected(g.rule)) end
    end)
    if not ok or ns.raidConfiguring=="denied" then
        if ns.raidConfiguring=="denied" then record(g,"denied")
        elseif not g.failed then record(g,"setupFailed") end
        g.failed=true;pcall(retire,g)
    end
    ns.raidConfiguring=nil
end
local function dim()
    mode=nil
    if plain then
        plain:Hide()
        plain.ranks:Hide()
        for _,c in ipairs(plain.items) do c.frame:Hide();c.unit=nil;c.name:SetText("") end
    end
    for _,g in pairs(groups) do g.panel:SetAlpha(0) end
    for _,g in pairs(personal) do g.panel:SetAlpha(0) end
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
            if type(n)~="number" or not (n>=0 and n<math.huge and n==math.floor(n)) then return false end
            local exp=ns.pub(a.expirationTime)
            if type(exp)=="number" and exp>0 and exp<=GetTime() then return false end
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
    mode=how
    plain:Show()
    return true
end
local function tryDirect(rule,minimum)
    if not publicAllowed(rule) then ns.Diag("scan","restricted");ns.Count("list:restricted");return false end
    local rows=collect(rule,minimum)
    if not rows then ns.Diag("scan","incomplete");ns.Count("list:incomplete");return false end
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
    if not g or g.failed or not g.ready or (g.possible and not ns.db.raidCandidates) then return false end
    if g.rule.stackControl and g.minimum~=ns.db.raidWellMin then return false end
    for _,r in pairs(g.rows) do
        if r.active then
            if not member(r.unit,g.tanks) then ns.Diag("listError","staleRoster");ns.Count("list:staleRoster");return false end
            for _,f in ipairs(r.faces) do
                f.name:SetText("")
                if not pcall(displayMember,f) then record(g,"nameFailed");return false end
            end
        end
    end
    g.panel:SetAlpha(1)
    mode=g.possible and "candidate" or "ordered"
    return true
end
local function present()
    dim()
    publicEmpty=false
    local e=ns.enc
    local rule=e and e.boss and e.boss.raidList
    if not rule then return end
    if not ns.db.enabled or not ns.db.raidList or ns.unlocked then ns.Diag("scan","disabled");return end
    if ns.CurrentMap()~=e.map then ns.Diag("scan","mapMismatch");return end
    local minimum=rule.stackControl and ns.db.raidWellMin or 0
    if (not rule.stackControl or minimum>0) and ns.pub(IsInRaid())==true then
        local ok,done=pcall(tryDirect,rule,minimum)
        if ok and done then return end
        if not ok then ns.Diag("listError","scanFailed");ns.Count("list:scanFailed") end
        local ready,shown=pcall(showGroup,groups[e.id])
        if not ready then ns.Diag("listError","panelFailed");ns.Count("list:panelFailed") end
        if ready and shown then return end
    else
        ns.Diag("scan",rule.stackControl and minimum<=0 and "thresholdOff" or "notRaid")
    end
    if rule.personalFallback and selfWanted() then
        local ok,done=pcall(trySelf,rule)
        if not ok then ns.Diag("wellError","scanFailed") end
        if ok and done then return end
        local g=personal[e.id]
        if g and g.ready and not g.failed and g.minimum==ns.db.raidWellMin then
            g.panel:SetAlpha(1)
            mode="personalCandidate"
        end
    end
end

local function prepare(b,pool,want,selfOnly)
    if want then
        local ok=pcall(configure,b,selfOnly)
        if not ok then
            ns.raidConfiguring=nil
            if pool[b.id] then pool[b.id].ready=false end
        end
    elseif pool[b.id] and pool[b.id].ready then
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
            if not ns.enc or type(unit)~="string" or not unit:match("^raid%d+$") then return end
        end
        ns.RaidListRefresh(event)
        if event=="ENCOUNTER_START" then
            local encounter=ns.enc
            if not (encounter and encounter.boss and encounter.boss.raidList
                and C_UnitAuras and C_UnitAuras.GetUnitAuras) then return end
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
                    elseif publicEmpty or not mode or (ok and allowed) or mode=="ranked" or mode=="public" or mode=="self"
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

local _,ns=...
-- Only public aura fields may feed ranking. Never inspect native output,
-- visibility, positions or sizes. Native layers and the plain list are exclusive.
local groups,personal,preview,plain,mode={},{},nil,nil,nil
local samples={}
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
local function label(parent,x,width,size)
    local f=parent:CreateFontString(nil,"OVERLAY")
    f:SetFont(ns.FontPath(),fontHeight(size),"OUTLINE")
    f:SetPoint("LEFT",parent,"LEFT",x,0)
    f:SetSize(width,H)
    f:SetWordWrap(false)
    f:SetMaxLines(1)
    f:SetJustifyH("LEFT")
    return f
end
-- Keep the warning only on possible matches. Both name slots end at x=139.
local function nameSlot(possible)
    if possible then return ns.L.rl_candidate,63,76 end
    return "",28,111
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
    if ok and r and g and b and pcall(name.SetTextColor,name,r,g,b) then return end
    -- A replacement in the same raid slot must never inherit the previous colour.
    pcall(name.SetTextColor,name,1,1,1)
end
local function displayMember(r)
    ns.DisplayUnitTitle(r)
    tint(r.name,r.unit)
end

local function face(b,possible)
    local bg=b:CreateTexture(nil,"BACKGROUND")
    bg:SetAllPoints(b)
    bg:SetColorTexture(.035,.055,.085,.92)
    local icon=b:CreateTexture(nil,"ARTWORK")
    icon:SetPoint("LEFT",b,"LEFT",1,0)
    icon:SetSize(22,22)
    local tag=label(b,26,36,11)
    local text,x,width=nameSlot(possible)
    tag:SetText(text)
    tag:SetTextColor(1,.8,.32)
    local name=label(b,x,width,12)
    local spell=label(b,141,70,11)
    spell:SetTextColor(.7,.88,1)
    local time=label(b,212,31,12)
    time:SetJustifyH("RIGHT")
    return icon,name,spell,time,tag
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

local function bind(g,r,b)
    b:SetMouseClickEnabled(false)
    b:SetMouseMotionEnabled(false)
    b:SetSize(W,H)
    local icon,name,spell,time,tag=face(b,g.possible)
    -- The provider pre-allocates a batch even with maxFrameCount=1.
    local row={tag=tag,spell=spell,time=time,button=b,unit=r.unit,name=name}
    b:SetIcon(icon)
    b:SetSpellName(spell)
    local binding=C_DurationUtil.CreateDurationTextBinding()
    binding:SetFontString(time)
    local fmt=C_StringUtil.CreateNumericRuleFormatter()
    fmt:SetBreakpoints({{threshold=.01,format=""},{threshold=.011,format="%d"}})
    binding:SetFormatter(fmt)
    b:SetDurationText(time,{binding=binding})
    row.count=numberLabel(b)
    pcall(function() b:SetApplicationCount(row.count,{}) end)
    if g.rule.stackControl then pcall(accent,row,ns.db.raidWellMin) end
    if g.personal then
        name:SetText(ns.L.rl_self)
    else
        displayMember(row)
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
    c:SetAuraProcessingPolicy(CustomAuraContainerAuraProcessingPolicy.None)
    c:SetUnit(r.unit)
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
        g.panel:SetAlpha(0)
        g.ready=false
        return
    end
    local tanks=possible and g.rule.tankCandidate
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
            c:AddAuraGroup("Targets","HARMFUL",{candidateFilters=filters,maxFrameCount=g.personal and limit or 1,layout=layout,
                initializeFrame=function(b)
                    if not pcall(bind,g,r,b) then
                        g.failed=true
                        pcall(g.panel.SetAlpha,g.panel,0)
                    end
                end})
            r.added=true
        else
            c:SetAuraGroupCandidateFilters("Targets",filters)
            c:SetAuraGroupLayout("Targets",layout)
            if g.rule.stackControl then
                for _,cell in ipairs(r.faces) do pcall(accent,cell,ns.db.raidWellMin) end
            end
            if r.possible~=possible then
                local text,x,width=nameSlot(possible)
                for _,faceRow in ipairs(r.faces) do
                    faceRow.tag:SetText(text)
                    faceRow.name:ClearAllPoints()
                    faceRow.name:SetPoint("LEFT",faceRow.button,"LEFT",x,0)
                    faceRow.name:SetWidth(width)
                end
            end
        end
        r.possible=possible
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
    if not g then
        local panel=CreateFrame("Frame",nil,ns.Anchor("raidlist"))
        panel:SetAlpha(0)
        panel:EnableMouse(false)
        panel:SetPoint("TOPLEFT")
        panel:SetClipsChildren(true)
        g={rule=b.raidList,panel=panel,rows={},personal=selfOnly}
        pool[b.id]=g
    end
    ns.raidConfiguring=true
    local ok=pcall(function()
        if selfOnly then
            -- The normal personal bar excludes this source. Let the client
            -- show actual names; never label a generic effect as the boss spell.
            setup(g,{isFromPlayerOrPlayerPet=true},true)
        else setup(g,selected(g.rule)) end
    end)
    if not ok or ns.raidConfiguring=="denied" then g.failed=true;pcall(retire,g) end
    ns.raidConfiguring=nil
end
local function dim()
    mode=nil
    if plain then plain:Hide() end
    for _,g in pairs(groups) do g.panel:SetAlpha(0) end
    for _,g in pairs(personal) do g.panel:SetAlpha(0) end
end

local function selfWanted()
    return ns.db.raidWellSelf and ns.db.auraBar.self~=false and ns.PersonalMode()=="standard"
end

-- A plain, unprotected frame, populated exclusively from a complete public
-- sample. Never infer a match from what a native container is displaying.
local function directRow(parent)
    local b=CreateFrame("Frame",nil,parent)
    b:EnableMouse(false)
    b:SetSize(W,H)
    local icon,name,spell,time,tag=face(b,false)
    b:Hide()
    return {frame=b,icon=icon,name=name,spell=spell,time=time,tag=tag,count=numberLabel(b)}
end
local function plainRows()
    if not plain then
        local p=CreateFrame("Frame",nil,ns.Anchor("raidlist"))
        p:Hide()
        p:EnableMouse(false)
        p:SetAllPoints()
        p.items={}
        for i=1,limit do p.items[i]=directRow(p) end
        plain=p
    end
    return plain.items
end
local function publicAllowed(rule)
    if not C_Secrets or not C_Secrets.ShouldSpellAuraBeSecret or not C_UnitAuras
        or not C_UnitAuras.GetUnitAuras or not canaccesstable or not issecretvalue then return false end
    if not C_Secrets.ShouldAurasBeSecret or ns.pub(C_Secrets.ShouldAurasBeSecret())~=false then return false end
    for _,id in ipairs(rule.ids) do
        if ns.pub(C_Secrets.ShouldSpellAuraBeSecret(id))~=false then return false end
    end
    return true
end
local function matches(rule,id)
    for _,s in ipairs(rule.ids) do if id==s then return true end end
    return false
end
local function inspect(u,rule,seat)
    if ns.pub(UnitExists(u))~=true or ns.pub(UnitIsConnected(u))~=true
        or ns.pub(UnitIsVisible(u))~=true then return false end
    local list=accessible(C_UnitAuras.GetUnitAuras(u,"HARMFUL"))
    if not list then return false end
    local best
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
            if not best or n>best.n then
                if type(exp)=="number" and exp>0 and exp<=GetTime() then return false end
                best={n=n,unit=u,seat=seat,id=id,expires=type(exp)=="number" and exp>0 and exp or nil}
            end
        end
    end
    if count~=last then return false end
    return true,best
end
local function collect(rule,minimum)
    local n=ns.pub(GetNumGroupMembers())
    if type(n)~="number" or not (n>=1 and n<=40 and n==math.floor(n)) or ns.pub(IsInRaid())~=true then return end
    local rows={}
    for i=1,n do
        local ok,item=inspect("raid"..i,rule,i)
        if not ok then return end
        if item and item.n>=minimum then rows[#rows+1]=item end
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
    for i,c in ipairs(cells) do
        local data=rows[i]
        local b=c.frame
        b:Hide()
        c.name:SetText("")
        c.unit=nil
        if data then
            local title=ns.pub(C_Spell.GetSpellName(data.id))
            local texture=ns.pub(C_Spell.GetSpellTexture(data.id))
            if type(title)~="string" or not texture then return false end
            c.spell:SetText(title)
            c.icon:SetTexture(texture)
            c.unit=data.unit
            if how=="self" then c.name:SetText(ns.L.rl_self);tint(c.name,"player")
            else displayMember(c) end
            c.count:SetText(data.n>1 and data.n or "")
            if how=="ranked" or (how=="self" and ns.db.raidWellMin>0 and data.n>=ns.db.raidWellMin) then
                c.count:SetTextColor(1,.55,.18)
            else c.count:SetTextColor(1,.94,.68) end
            local left=data.expires and data.expires-GetTime()
            c.time:SetText(left and left>0 and math.ceil(left) or "")
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT",plain,"TOPLEFT",0,-(H+ns.db.raidGap)*(i-1))
            b:Show()
        end
    end
    mode=how
    plain:Show()
    return true
end
local function tryDirect(rule,minimum)
    if not publicAllowed(rule) then return false end
    local rows=collect(rule,minimum)
    return rows and drawPublic(rows,rule.stackControl and "ranked" or "public")
end
local function trySelf(rule)
    if not publicAllowed(rule) then return false end
    local ok,item=inspect("player",rule,0)
    if not ok then return false end
    if not item then mode="self";return true end
    return drawPublic({item},"self")
end
local function showGroup(g)
    if not g or g.failed or not g.ready or (g.possible and not ns.db.raidCandidates) then return false end
    if g.rule.stackControl and g.minimum~=ns.db.raidWellMin then return false end
    for _,r in pairs(g.rows) do
        if r.active then
            if not member(r.unit,g.tanks) then return false end
            for _,f in ipairs(r.faces) do f.name:SetText("");displayMember(f) end
        end
    end
    g.panel:SetAlpha(1)
    mode=g.possible and "candidate" or "ordered"
    return true
end
local function present()
    dim()
    local e=ns.enc
    local rule=e and e.boss and e.boss.raidList
    if not rule or not ns.db.enabled or not ns.db.raidList or ns.unlocked
        or ns.CurrentMap()~=e.map or ns.BriefState().shown then return end
    local minimum=rule.stackControl and ns.db.raidWellMin or 0
    if (not rule.stackControl or minimum>0) and ns.pub(IsInRaid())==true then
        local ok,done=pcall(tryDirect,rule,minimum)
        if ok and done then return end
        local ready,shown=pcall(showGroup,groups[e.id])
        if ready and shown then return end
    end
    if rule.personalFallback and selfWanted() then
        local ok,done=pcall(trySelf,rule)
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
    if ns.enc or not ns.db.enabled or not ns.db.raidList or why=="PLAYER_REGEN_DISABLED" then
        if preview then preview:Hide() end
    end
    if why=="brief" and preview and ns.BriefState().shown then preview:Hide() end
    if why=="brief" or ns.enc then return present() end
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
    if not pcall(refresh,why) then ns.raidConfiguring=nil;pcall(dim) end
    if why~="sample" and ns.OptionsShown then
        local ok,visible=pcall(ns.OptionsShown)
        if ok and visible then pcall(ns.OptionsRefresh) end
    end
end
local function modeText()
    local L=ns.L
    if mode=="personalCandidate" then return L.rl_self.." · "..L.rl_candidate end
    if mode=="candidate" then return L.rl_candidate.." · "..L.rl_ordered end
    if mode=="self" then return L.rl_self end
    if mode=="ordered" then return L.rl_ordered end
    if mode=="public" then return L.rl_public end
    if mode=="ranked" then return L.rl_ranked end
end
function ns.RaidListStatus()
    if not ns.db.enabled or not ns.db.raidList then return ns.L.ab_off end
    if ns.enc then return modeText() or ns.L.rl_noMatch end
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
    r.name:SetFont(ns.FontPath(),fontHeight(12),"OUTLINE")
    r.spell:SetFont(ns.FontPath(),fontHeight(11),"OUTLINE")
    r.time:SetFont(ns.FontPath(),fontHeight(12),"OUTLINE")
    r.tag:SetFont(ns.FontPath(),fontHeight(11),"OUTLINE")
    if r.count then r.count:SetFont(ns.FontPath(),fontHeight(12),"OUTLINE") end
end
local sampleClasses={"HUNTER","MAGE","PALADIN","ROGUE","DRUID","WARLOCK"}
local function draw()
    for i,b in ipairs(preview.rows) do
        restyle(b)
        tint(b.name,nil,sampleClasses[i])
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT",preview,"TOPLEFT",0,-(i-1)*(H+ns.db.raidGap))
    end
end
function ns.RaidListPosition()
    if preview then draw() end
    if ns.enc or locked() then return end
    if plain then for _,cell in ipairs(plain.items) do restyle(cell) end end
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
    ns.BriefPreview(false)
    if ns.BriefState().shown then ns.BriefClose() end
    if #samples==0 then
        for _,b in pairs(ns.bosses) do
            if b.raidList then for _,id in ipairs(b.raidList.ids) do table.insert(samples,id) end end
        end
        table.sort(samples)
        if #samples==0 then samples[1]=1 end
    end
    if not preview then
        preview=CreateFrame("Frame",nil,ns.Anchor("raidlist"))
        preview:Hide()
        preview:EnableMouse(false)
        preview:SetAllPoints()
        preview.rows={}
        for i=1,limit do
            local b=CreateFrame("Frame",nil,preview)
            b:EnableMouse(false);b:SetSize(W,H)
            local icon,name,spell,time,tag=face(b,i==limit)
            b.count=numberLabel(b)
            b.count:SetText(i==1 and "36" or i==2 and "12" or "")
            b.name,b.spell,b.time,b.tag=name,spell,time,tag
            local id=samples[(i-1)%#samples+1]
            local info=C_Spell and C_Spell.GetSpellInfo and C_Spell.GetSpellInfo(id)
            if not ns.readable(info) or (canaccesstable and not canaccesstable(info)) then info={} end
            icon:SetTexture(ns.pub(info.iconID) or 134400)
            name:SetText(ns.L.rl_sample.." "..i)
            spell:SetText(ns.pub(info.name) or ("#"..id))
            time:SetText(tostring(i+2))
            preview.rows[i]=b
        end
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
            local function poll()
                if ns.enc~=encounter then return end
                -- The game already refreshes native rows. Revisit the public
                -- path when readable, or when leaving a previous public result.
                if ns.db.enabled and ns.db.raidList then
                    local ok,allowed=pcall(publicAllowed,encounter.boss.raidList)
                    if (ok and allowed) or mode=="ranked" or mode=="public" or mode=="self" then
                        ns.RaidListRefresh("sample")
                    end
                end
                ns.After(.4,poll,"list")
            end
            ns.After(.4,poll,"list")
        end
    end)
end

local _,ns=...
-- Independent, non-interactive raid list. Never inspect an aura, its presence,
-- a native button's visibility, or the size/position of a native container.
local groups,preview={},nil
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
local function bind(g,r,b)
    b:SetMouseClickEnabled(false)
    b:SetMouseMotionEnabled(false)
    b:SetSize(W,H)
    local icon,name,spell,time,tag=face(b,g.possible)
    r.tag,r.spell,r.time,r.button=tag,spell,time,b
    b:SetIcon(icon)
    b:SetSpellName(spell)
    local binding=C_DurationUtil.CreateDurationTextBinding()
    binding:SetFontString(time)
    local fmt=C_StringUtil.CreateNumericRuleFormatter()
    fmt:SetBreakpoints({{threshold=.01,format=""},{threshold=.011,format="%d"}})
    binding:SetFormatter(fmt)
    b:SetDurationText(time,{binding=binding})
    r.name=name
    displayMember(r)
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
        if not fn or never==nil or ns.pub(fn(id))~=never then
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
    for i=1,40 do
        if member("raid"..i,tanks) then slots[#slots+1]=i end
    end
    local gap=ns.db.raidGap
    local key=table.concat(slots,",").."/"..gap.."/"..tostring(possible)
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
        local r=g.rows[i] or {unit="raid"..i}
        g.rows[i]=r
        local c=r.host or makeHost(g,r)
        c:ClearAllPoints()
        if prev then c:SetPoint("TOPLEFT",prev,"BOTTOMLEFT",0,1)
        else c:SetPoint("TOPLEFT",g.panel,"TOPLEFT",0,0) end
        prev=c
        local layout={elementWidth=W,elementHeight=H+gap+1,elementSpacing=-1,lineSpacing=0}
        if not r.added then
            c:AddAuraGroup("Targets","HARMFUL",{candidateFilters=filters,maxFrameCount=1,layout=layout,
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
            if r.name and r.possible~=possible then
                local text,x,width=nameSlot(possible)
                r.tag:SetText(text)
                r.name:ClearAllPoints()
                r.name:SetPoint("LEFT",r.button,"LEFT",x,0)
                r.name:SetWidth(width)
            end
        end
        r.possible=possible
        c:Show()
        c:SetEnabled(true)
        if g.failed or ns.raidConfiguring=="denied" then error("raid list unavailable") end
        r.active=true
    end
    g.key,g.ready=key,true
end
local function configure(b)
    local g=groups[b.id]
    if not g then
        local panel=CreateFrame("Frame",nil,ns.Anchor("raidlist"))
        panel:SetAlpha(0)
        panel:EnableMouse(false)
        panel:SetPoint("TOPLEFT")
        panel:SetClipsChildren(true)
        g={rule=b.raidList,panel=panel,rows={}}
        groups[b.id]=g
    end
    ns.raidConfiguring=true
    local ok=pcall(function() setup(g,selected(g.rule)) end)
    if not ok or ns.raidConfiguring=="denied" then g.failed=true;pcall(retire,g) end
    ns.raidConfiguring=nil
end
local function dim()
    for _,g in pairs(groups) do g.panel:SetAlpha(0) end
end
local function present()
    dim()
    local e=ns.enc
    if not e or not e.boss or not ns.db.enabled or not ns.db.raidList or ns.unlocked then return end
    local g=groups[e.id]
    if not g or not g.ready or g.failed or (g.possible and not ns.db.raidCandidates) then return end
    if ns.CurrentMap()~=e.map or ns.pub(IsInRaid())~=true or ns.BriefState().shown then return end
    for _,r in pairs(g.rows) do
        if r.active then
            if not member(r.unit,g.tanks) then return end
            if r.name then r.name:SetText("");displayMember(r) end
        end
    end
    g.panel:SetAlpha(1)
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
    local map=ns.db.enabled and ns.db.raidList and ns.pub(IsInRaid())==true and ns.CurrentMap()
    for _,b in pairs(ns.bosses) do
        if b.raidList then
            if map==b.map then configure(b)
            elseif groups[b.id] and groups[b.id].ready then
                ns.raidConfiguring=true
                pcall(retire,groups[b.id])
                ns.raidConfiguring=nil
            end
        end
    end
end
function ns.RaidListRefresh(why)
    if not pcall(refresh,why) then ns.raidConfiguring=nil;pcall(dim) end
end
function ns.RaidListStatus()
    if not ns.db.enabled or not ns.db.raidList then return ns.L.ab_off end
    local g=ns.enc and groups[ns.enc.id]
    if g and g.ready and not g.failed then return g.possible and ns.L.rl_candidate or ns.L.rl_exact end
    if g and (g.failed or not g.ready) then return ns.L.rl_unavailable end
    if not ns.enc and next(groups) then
        local modes={}
        for _,set in pairs(groups) do
            if set.ready and not set.failed then modes[set.possible and "candidate" or "exact"]=true end
        end
        if modes.candidate then return ns.L.rl_candidate end
        if modes.exact then return ns.L.rl_exact end
        return ns.L.rl_unavailable
    end
    if locked() then return ns.L.rl_waiting end
    return ns.L.rl_trial
end
local function restyle(r)
    if not r.name then return end
    r.name:SetFont(ns.FontPath(),fontHeight(12),"OUTLINE")
    r.spell:SetFont(ns.FontPath(),fontHeight(11),"OUTLINE")
    r.time:SetFont(ns.FontPath(),fontHeight(12),"OUTLINE")
    r.tag:SetFont(ns.FontPath(),fontHeight(11),"OUTLINE")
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
    if ns.enc or not next(groups) or locked() then return end
    for _,g in pairs(groups) do
        for _,r in pairs(g.rows) do
            restyle(r)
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
            local icon,name,spell,time,tag=face(b,false)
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
    end)
end

local _, ns = ...
local S, L = ns.Skin, ns.L.frames
local root, preview, pending, signature
local rows, last, budget = {}, {}, 24
local function locked() return ns.pub(InCombatLockdown()) ~= false end
local function read(fn, ...)
    local ok,v = pcall(fn,...)
    if ok then return ns.pub(v) end
end

-- Frame status only. Public aura samples are isolated in Probe.lua.
local layoutFailed
local function frameFault(step)
    if ns.db and ns.db.targetProbe~=false then ns.Monitor("frameError",step) end
end
function ns.FrameDiagnostics()
    local d=ns.db
    ns.Monitor("frames",d.targetProbe==false and "disabled" or (not d.enabled or not d.bossFrames.on) and "off" or
        not RegisterStateDriver and "noapi" or pending and "pending" or layoutFailed and "failed" or signature and "ready" or "inactive")
end
local function note(key,value)
    if not ns.db.enabled or not ns.db.bossFrames.on or ns.db.targetProbe == false then return end
    if key=="watch" and value=="failed" then frameFault("observation") end
    if last[key]==value then return end
    last[key]=value
    if key=="watch" and (value=="failed" or value=="resumed" or value=="denied") then
        ns.Monitor("watch",value)
    elseif key=="icons" and value=="denied" then frameFault("denied") end
    local s=ns.RecSession()
    if s then
        if value=="bar" or value=="requested" or value=="bound" then return end
        local critical=value=="denied" or value=="failed"
        if budget<=(critical and 0 or 6) or #s.rows>=5600 then return end
        budget=budget-1
        ns.Rec("probe","frames",key,value)
    else
        local list=ns.db.frameProbes
        if type(list)~="table" then list={}; ns.db.frameProbes=list end
        if #list>=24 then table.remove(list,1) end
        list[#list+1]=table.concat({time(),key,value},"|")
    end
end
-- A summary survives detail churn without consuming recorder rows.
local function sampling()
    if ns.db.targetProbe==false or not ns.db.enabled or not ns.db.bossFrames.on then return end
    local s=ns.RecSession()
    if s and #s.rows<5600 then return s.counts end
end
local function flag(key)
    local counts=sampling()
    if counts and not counts[key] then ns.Count(key) end
end
local function detail(key,value)
    if last[key]==value or last[key..":done"] then return end
    if last[key]~=nil then last[key..":done"]=true end
    note(key,value)
end
local function colour(f,layer,r,g,b,a)
    local t=f:CreateTexture(nil,layer)
    t:SetColorTexture(r,g,b,a); t:SetAllPoints()
    return t
end
local function make(parent,live)
    local b=CreateFrame("Button",nil,parent,live and "SecureUnitButtonTemplate" or nil)
    b:Hide()
    local r={button=b}
    colour(b,"BACKGROUND",0.025,0.03,0.04,0.98)
    local bar=CreateFrame("StatusBar",nil,b)
    r.bar=bar
    bar:SetPoint("TOPLEFT",2,-2); bar:SetPoint("BOTTOMRIGHT",-2,2)
    bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    bar:SetMinMaxValues(0,1); bar:SetValue(0); bar:EnableMouse(false)
    colour(bar,"BACKGROUND",0.086,0.10,0.12,1)
    r.edge=colour(bar,"OVERLAY",0.2,0.78,0.72,1)
    r.edge:ClearAllPoints(); r.edge:SetPoint("TOPLEFT"); r.edge:SetPoint("BOTTOMLEFT"); r.edge:SetWidth(3)
    r.mark=bar:CreateTexture(nil,"OVERLAY")
    r.mark:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
    r.mark:SetSize(18,18); r.mark:Hide()
    r.name=S.Text(bar,""); S.OneLine(r.name)
    r.name:SetPoint("TOPLEFT",12,-3)
    r.source=S.Text(bar,""); S.OneLine(r.source)
    r.source:SetPoint("BOTTOMLEFT",12,3); r.source:SetTextColor(0.84,0.91,0.94)
    r.pct=S.Text(bar,"",66,nil,"RIGHT")
    b:SetHighlightTexture("Interface\\Buttons\\WHITE8X8")
    b:GetHighlightTexture():SetVertexColor(0.75,1,1,0.14)
    for j=1,2 do
        local host=CreateFrame("Frame",nil,b)
        host:EnableMouse(false); host:SetSize(150,36)
        r[j]={host=host}
    end
    return r
end

local function stride(p)
    local extras=(p.mine or ns.db.auraBar.enemy) and p.icon+6 or 0
    if ns.db.joint then
        extras=(p.mine and p.icon+4 or 0)+(ns.db.auraBar.enemy and p.icon+4 or 0)
        if (p.mine and not ns.db.auraBar.enemy) or (not p.mine and ns.db.auraBar.enemy) then extras=extras-1 end
    elseif p.mine and ns.db.auraBar.enemy and p.width<8.4*p.icon+6 then extras=extras*2 end
    return (p.height+p.gap+extras)*(p.reverse and 1 or -1)
end
-- Health may be display-only. A step curve is evaluated by the client and
-- goes straight to the two regions, never back into encounter logic.
local curves = {}
local function alphaCurve(pct,lead)
    local key=pct*10+lead
    if not curves[key] then
        local c=C_CurveUtil.CreateCurve()
        c:SetType(Enum.LuaCurveType.Step)
        c:AddPoint(0,0); c:AddPoint(pct/100,1); c:AddPoint((pct+lead)/100+0.000001,0)
        curves[key]=c
    end
    return curves[key]
end
local function clearStage(m)
    m.line:Hide(); m.text:SetAlpha(0); m.glow:SetAlpha(0); m.spec=nil
end
local function clearStages(r)
    r.static=nil
    if not r.active then return end
    for _,m in ipairs(r.stages) do clearStage(m) end
    r.active=nil
end
local function setupStages(r,p)
    if not r.stages then
        local stages={}
        for i=1,4 do
            local line=r.bar:CreateTexture(nil,"OVERLAY")
            line:SetColorTexture(1,.83,.43,1); line:SetSize(2,6)
            local glow=r.bar:CreateTexture(nil,"OVERLAY")
            glow:SetColorTexture(1,.65,.12,1); glow:SetHeight(3)
            glow:SetPoint("TOPLEFT"); glow:SetPoint("TOPRIGHT")
            local text=S.Text(r.bar,"",nil,nil,"RIGHT"); S.OneLine(text)
            text:SetTextColor(1,.84,.40); text:SetPoint("BOTTOMRIGHT",-8,3)
            stages[i]={line=line,glow=glow,text=text}
            clearStage(stages[i])
        end
        r.stages=stages
    end
    r.inner=p.width-4
    for _,m in ipairs(r.stages) do
        m.text:SetWidth(p.width-110); m.text:SetFont(ns.FontPath(),p.width<240 and 11 or 12,"OUTLINE")
    end
end
local function stageLabel(r,m,spec,role)
    if m.spec==spec and m.role==role then return end
    r.active=true
    m.line:ClearAllPoints()
    m.line:SetPoint("BOTTOMLEFT",r.bar,"BOTTOMLEFT",r.inner*spec[1]/100-1,-2)
    m.text:SetText(L.expectedHP..spec[1].."% "..ns.LT(spec[role] or spec[3]))
    m.line:Show()
    m.spec,m.role=spec,role
end
local function stageAlpha(m,alpha)
    m.text:SetAlpha(alpha); m.glow:SetAlpha(alpha)
end
local function highlight(m,unit,pct,lead)
    stageAlpha(m,UnitHealthPercent(unit,false,alphaCurve(pct,lead)))
end
local updateStages,healthFlag
local function style(r,parent,i,title,focus)
    local p=ns.db.bossFrames
    r.button:SetSize(p.width,p.height); r.button:ClearAllPoints()
    r.button:SetPoint("CENTER",parent,"CENTER",0,(i-1)*stride(p))
    local _,kind=GetInstanceInfo()
    local staged=p.stages and (parent==preview or ns.pub(kind)=="raid")
    clearStages(r)
    if staged then staged=pcall(setupStages,r,p) end
    r.stageReady=staged
    r.mark:ClearAllPoints(); r.pct:ClearAllPoints()
    if staged then
        r.mark:SetPoint("TOPRIGHT",-69,-2); r.pct:SetPoint("TOPRIGHT",-9,-3)
    else
        r.mark:SetPoint("RIGHT",-69,0); r.pct:SetPoint("RIGHT",-9,0)
    end
    r.name:SetWidth(p.width-108); r.source:SetWidth(staged and 84 or p.width-96)
    r.name:SetFont(ns.FontPath(),math.min(p.font,p.height-22),"OUTLINE")
    r.source:SetFont(ns.FontPath(),11,"OUTLINE"); r.source:SetText(title)
    r.pct:SetFont(ns.FontPath(),math.min(p.font,16),"OUTLINE")
    if focus then
        r.bar:SetStatusBarColor(0.23,0.30,0.49); r.edge:SetColorTexture(0.56,0.72,1,1)
    else
        r.bar:SetStatusBarColor(0.065,0.36,0.35); r.edge:SetColorTexture(0.20,0.83,0.74,1)
    end
    for j=1,2 do
        local host=r[j].host
        host:ClearAllPoints(); host:SetScale(p.icon/36)
        local top=(j==1)~=p.flip
        if ns.db.joint then
            host:SetPoint(top and "BOTTOMLEFT" or "TOPLEFT",r.button,top and "TOPLEFT" or "BOTTOMLEFT",0,(top and 3 or -3)*36/p.icon)
        else
            host:SetPoint(top and "BOTTOMRIGHT" or "TOPLEFT",r.button,top and "TOPRIGHT" or "BOTTOMLEFT",0,top and 4 or -4)
        end
    end
end

local function health(r)
    local value=UnitHealthPercent(r.unit,false)
    r.bar:SetValue(value)
    return issecretvalue and issecretvalue(value) and "secret" or "public"
end
local function percent(r)
    r.pct:SetFormattedText("%.0f%%",UnitHealthPercent(r.unit,false,CurveConstants.ScaleTo100))
end
local function title(r)
    r.name:SetText((UnitName(r.unit)))
end
ns.DisplayUnitTitle=title
local function paint(r)
    local e=ns.enc
    if e and not e.framePaint and ns.db.targetProbe~=false then
        e.framePaint=true
        ns.Monitor("framePaint","request")
    end
    if not pcall(title,r) then frameFault("title");r.name:SetText("") end
    local ok,state=pcall(health,r)
    if not ok then frameFault("health");r.bar:SetValue(0) end
    if not ok or not pcall(percent,r) then if ok then frameFault("percent") end;r.pct:SetText("") end
    local mark=read(GetRaidTargetIndex,r.unit)
    if type(mark)=="number" and mark>=1 and mark<=8 and pcall(SetRaidTargetIconTexture,r.mark,mark) then
        r.mark:Show()
    else r.mark:Hide() end
    if ns.enc and ns.db.targetProbe~=false then healthFlag(r,ok and state or "failed") end
    if r.stageReady and not pcall(updateStages,r,ok) then
        frameFault("stages");pcall(clearStages,r); healthFlag(r,"error")
    end
    if r.slot then return end
    note(r.unit,ok and "bar" or "nohp")
    if read(r.button.IsMouseOver,r.button) then
        local same=read(UnitIsUnit,"mouseover",r.unit)
        note("hover-"..r.unit,same==true and "match" or same==false and "different" or "?")
    end
end
local function refresh(r)
    if not r.unit then return end
    local visible=read(r.button.IsVisible,r.button)
    for j=1,2 do
        local slot=r[j]
        slot.visible=visible
        if slot.enabled and visible then
            local ok=ns.RequestIcons(slot)
            note("icons"..j.."-"..r.unit,ok and "requested" or "off")
            if not ok then pending=true end
        else ns.HideEnemyIcons(slot) end
    end
    if visible then r.name:SetText(""); paint(r) end
end
function ns.FrameDenied()
    for _,r in ipairs(rows) do
        for j=1,2 do ns.HideEnemyIcons(r[j]) end
    end
    pending=true; note("icons","denied")
end
function ns.FrameHasBuffs(unit)
    local r=rows[unit=="target" and 1 or 2]
    return r and r.unit==unit and r[1].enabled and r[1].visible and not r[1].failed
end

-- A read-only layer. Never reassign a secure click to a discovered unit.
local watch, viewing, board, page = {}, nil, nil, 0
local pull, members, encounterTitle
local function rosterFor(e)
    return e and e==pull and members or nil
end
local locale=GetLocale()
local tw=locale=="zhTW"
ns.RosterLocale=ns.chinese or locale=="enUS" or locale=="enGB"
local retryAt,failures,denied=nil,0,false
local function clearView(r)
    clearStages(r)
    r.unit=nil; r.slot=nil; r.plate=nil; r.hidden=nil
    for _,icon in ipairs(r) do icon.visible=false; ns.HideEnemyIcons(icon) end
    r.mark:Hide(); r.name:SetText(""); r.pct:SetText(""); r.bar:SetValue(0)
    r.button:SetAlpha(0)
end
local function stopView()
    if board then board:SetAlpha(0) end
    if viewing then
        for _,r in ipairs(watch) do clearView(r) end
    end
    viewing=nil
end
function ns.WatchActive() return viewing~=nil end
function ns.WatchDenied()
    denied=true
    retryAt=nil
    if viewing then flag("frames:denied") end
    for _,r in ipairs(watch) do for _,icon in ipairs(r) do ns.HideEnemyIcons(icon) end end
    pcall(stopView)
    pending=true; note("watch","denied")
end
local function invalidate(u)
    if not viewing then return end
    for _,r in ipairs(watch) do if not u or r.unit==u then clearView(r) end end
end

-- Never save the value or compare a protected result.
local function public(fn,u)
    if not fn then return nil,"absent" end
    local ok,v=pcall(fn,u)
    if not ok then return nil,"error" end
    if issecretvalue and issecretvalue(v) then return nil,"secret" end
    if v==nil or v=="" then return nil,"empty" end
    return v,"read"
end
local function creature(u)
    local id,state=public(UnitCreatureID,u)
    if type(id)=="number" and id>0 then return id,"direct" end
    local guid,why=public(UnitGUID,u)
    if type(guid)=="string" then
        local kind,number=guid:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")
        if kind=="Creature" or kind=="Vehicle" then id=tonumber(number) end
        if id and id>0 then return id,"guid" end
    end
    return nil,state.."/"..why
end
ns.PublicCreature=creature
local function tri(v) return v==true and "yes" or v==false and "no" or "?" end
local lang=ns.chinese and "zh" or "en"
local function eligible(u)
    return read(UnitExists,u) and read(UnitIsPlayer,u)==false and read(UnitCanAttack,"player",u)==true
        and read(UnitIsDeadOrGhost,u)==false
end
local function identity(u,roster,boss,title)
    local id,how
    if tw or roster[1].npc then id,how=creature(u) end
    local name,state=public(UnitName,u)
    local known=type(name)=="string"
    for i,m in ipairs(roster) do
        local npc=m.npc
        if tw and not npc then
            local group=boss.milestones and boss.milestones[i]
            npc=(group and group.npc) or ns.twRosterNPC[m.en]
        end
        if id and id==npc then return i,"npc",state,how end
        if not tw and not id and known and name==m[lang] then return i,"name",state,how end
        -- Never use display translations as identity evidence. Without an ID
        -- only the native encounter title can identify a single TW boss.
        if tw and #roster==1 and known and name==title and (not id or not npc) then
            return 1,"name",state,how
        end
    end
    if not tw and not id and known and #roster==1 and (name==title or name==boss[lang]) then return 1,"name",state,how end
    return nil,(id or known) and "other" or "unknown",state,how
end

-- Never cache a name, GUID or nameplate token across pulls. Only an unchanged
-- target/focus can carry a public out-of-combat roster match into this pull.
local prepared,prior,claimed={},{},{}
-- A plate's position is not proof of identity. Public IDs win, then
-- public names, then an unchanged target or focus selected before combat.
local function stageGroup(r,boss)
    local u,groups=r.unit,boss.milestones
    if not eligible(u) then return end
    local npc=creature(u)
    if npc then
        for _,group in pairs(groups) do if npc==group.npc then return group end end
        return
    end
    local slot,via=identity(u,members,boss,encounterTitle)
    if slot then return groups[slot] end
    if via=="other" then return end
    local pin=prior[u]
    if pin and pin.enc==boss.id and pin.map==pull.map then return groups[pin.slot] end
    if r.slot and r.slot>0 then return groups[r.slot] end
    if #members==1 and groups[1] and groups[1].solo and read(UnitIsBossMob,u)==true then return groups[1] end
end
healthFlag=function(r,state)
    if ns.db.targetProbe==false or not ns.enc or not ns.db.enabled or not ns.Recording() then return end
    local source=r.slot and "watch" or r.unit:match("^boss%d") and "boss" or r.unit
    if source~="watch" and source~="target" and source~="focus" and source~="boss" then return end
    local k="hp:"..source..":"..state
    if not last[k] then flag(k); last[k]=true end
end
updateStages=function(r,healthy)
    local p=ns.db.bossFrames
    if not healthy or not p.stages or not p.on or not p.raid or not ns.db.enabled
        or not pull or ns.enc~=pull or pull.stagesOver or not pull.boss.milestones
        or (not r.slot and r.unit:find("target$") and r.unit~="target") then return clearStages(r) end
    local boss=pull.boss
    local group=stageGroup(r,boss)
    if not group then clearStages(r); healthFlag(r,"unmatched"); return end
    if r.static and r.static~=group then r.static=nil end
    local lead=p.stageLead
    if type(lead)~="number" or lead<1 or lead>5 or lead%1~=0 then lead=3 end
    local role=ns.Role()
    local status
    for i,m in ipairs(r.stages) do
        local spec=group[i]
        local mech=spec and spec[2] and boss.byKey[spec[2]]
        if spec and (not spec[2] or mech and ns.MechOn(boss,mech,"text") and ns.RoleOK(mech)) then
            stageLabel(r,m,spec,role)
            if r.static or not pcall(highlight,m,r.unit,spec[1],lead) then
                if not r.static then
                    for _,other in ipairs(r.stages) do stageAlpha(other,0) end
                    r.static=group
                end
                status="static"
            else status="curve" end
        elseif m.spec then clearStage(m) end
    end
    if status then healthFlag(r,status) end
end
local function remember(u)
    prepared[u],prior[u]=nil,nil
    if not ns.RosterLocale or ns.enc or locked() or not ns.db or not eligible(u) then return end
    local map=ns.CurrentMap()
    if not map or not ns.zones[map] then return end
    -- The same public name can be in different encounters on this map.
    local npc=creature(u)
    for _,b in pairs(ns.bosses) do
        if b.map==map and (b.milestones or b.roster and #b.roster>1) then
            local slot=identity(u,b.roster or {b},b)
            local group=b.milestones and b.milestones[slot]
            if slot and (not npc or not group or group.npc==npc) then
                prepared[u]=prepared[u] or {}
                prepared[u][b.id]={map=map,enc=b.id,slot=slot}
            end
        end
    end
end

local function identify(u,roster,plate,target,focus)
    if not eligible(u) then prior[u]=nil; return end
    local key=plate and "src-plate" or u=="target" and "src-target" or u=="focus" and "src-focus"
    local log=sampling()
    if log and not log["frames:candidate"] then ns.Count("frames:candidate") end
    local probe=log and key and not last[key..":done"] and budget>6
    local slot,via,state,how=identity(u,roster,pull.boss,encounterTitle)
    local pin=prior[u]
    if pin then
        if pin.map~=pull.map or pin.enc~=pull.id or via=="other" or (slot and slot~=pin.slot) then
            prior[u]=nil
        elseif not slot then slot,via=pin.slot,"prior" end
    end
    local unknown=via=="unknown"
    local sameTarget,sameFocus,boss
    if plate and (probe or unknown) then
        if probe or target then sameTarget=read(UnitIsUnit,u,"target") end
        if probe or focus then sameFocus=read(UnitIsUnit,u,"focus") end
        if unknown then
            if target and sameTarget==true then slot,via=target,"target"
            elseif focus and sameFocus==true then slot,via=focus,"focus" end
        end
    end
    local anonymous=plate and not slot and (unknown or (not how and #roster==1 and not encounterTitle and not roster[1][lang]))
    if probe or anonymous then boss=read(UnitIsBossMob,u) end
    if probe then
        local pair=plate and tri(sameTarget).."/"..tri(sameFocus) or tri(read(UnitIsUnit,"target","focus"))
        detail(key,table.concat({state,how or "-",tri(boss),pair,slot and "match" or "none"},","))
    end
    if anonymous and boss==true then slot,via=0,"anonymous" end
    if pull.samples and ns.db.targetProbe~=false then pcall(ns.ProbeMember,u,slot,via,state,how) end
    return slot
end

-- Also collect when the native boss buttons take precedence or the UI is off.
local function sampleDirect()
    if pull~=ns.enc or not pull or not pull.samples or ns.db.targetProbe==false then return end
    identify("target",members); identify("focus",members)
    for i=1,4 do identify("boss"..i,members) end
    ns.After(5,sampleDirect)
end
-- Keep the observation binding, order and icon state through target swaps.
-- Unknown comparisons, missing rows and hidden action buttons never hide data.
local function duplicate(u)
    for i=1,2 do
        local r=rows[i]
        if r.unit and read(r.button.IsVisible,r.button)==true and read(UnitIsUnit,u,r.unit)==true then return true end
    end
    return false
end
local function observe()
    local e=ns.enc
    local roster=rosterFor(e)
    if not roster or not board or not board.ready or #roster==0 or #roster>board.capacity
        or e.map~=board.map or not ns.db.enabled or not ns.db.bossFrames.on
        or not ns.db.bossFrames.roster then return stopView() end
    for i=5,8 do
        if rows[i].unit and read(rows[i].button.IsVisible,rows[i].button)~=false then return stopView() end
    end
    if viewing~=e then
        stopView(); viewing=e; page=0
        flag("frames:scan")
        local available=0
        for i,r in ipairs(watch) do
            if i<=#roster and r[2].enabled then available=available+1 end
        end
        note("watch-icons",available)
    end
    local chosen,plates={},{}
    local function add(u,id,plate)
        if id==0 then plates[#plates+1]=u
        elseif id and (not chosen[id] or plate) then chosen[id]=u end
    end
    -- Recheck existing plates against the same direct evidence as new ones.
    local target,focus=identify("target",roster),identify("focus",roster)
    add("target",target); add("focus",focus)
    local checked={target=true,focus=true}
    local function consider(u,plate)
        if not checked[u] then
            checked[u]=true
            add(u,identify(u,roster,plate,target,focus),plate)
        end
    end
    for _,r in ipairs(watch) do if r.unit then consider(r.unit,r.plate) end end
    -- Keep a confirmed plate until it actually changes. With all seats
    -- filled from plates there is no reason to poll the rest of the group.
    local filled=#plates
    for _,u in pairs(chosen) do if u:match("^nameplate") then filled=filled+1 end end
    if filled<#roster then
        consider("pettarget"); consider("targettarget")
        local raid=read(IsInRaid)
        local count=raid and math.min(40,read(GetNumGroupMembers) or 0) or 4
        for n=page*10+1,page*10+10 do
            consider("nameplate"..n,true)
            if n<=count then consider((raid and "raid" or "party")..n.."target") end
        end
        page=(page+1)%4
    end
    -- A named target is stronger evidence than an anonymous plate. Only keep
    -- the latter if distinct. Do not compact surviving anonymous rows on loss.
    local vacant,used={},{}
    for _,u in ipairs(plates) do
        local separate=true
        for _,v in pairs(chosen) do
            if not v:match("^nameplate") and read(UnitIsUnit,u,v)~=false then separate=false; break end
        end
        if separate then vacant[u]=true end
    end
    for i=1,#roster do
        local r=watch[i]
        if chosen[i] and #roster>1 then claimed[i]=true end
        if not claimed[i] and r.slot==0 and vacant[r.unit] then
            used[i]=r.unit; vacant[r.unit]=nil
        end
    end
    local nextPlate,live=1,0
    for i=1,#roster do
        local r=watch[i]
        local u,id=chosen[i],i
        if not u and not claimed[i] then
            u,id=used[i],0
            while not u and plates[nextPlate] do
                local p=plates[nextPlate]; nextPlate=nextPlate+1
                if vacant[p] then u=p end
            end
        end
        if r.unit~=u or (u and r.slot~=id) then
            clearView(r)
            if u then
                r.unit,r.slot,r.plate=u,id,u:match("^nameplate")~=nil
                r.source:SetText(L.observe)
                for j=2,1,-1 do
                    local icon=r[j]
                    if icon.enabled then
                        icon.visible=true
                        if not ns.RequestIcons(icon,u) then pending=true end
                        -- A native binding can synchronously revoke the entire view.
                        if denied or viewing~=e then return stopView() end
                    end
                end
            end
        end
        if u then
            live=live+1
            local hidden=duplicate(u)
            if not hidden then paint(r) end
            if r.hidden~=hidden then r.button:SetAlpha(hidden and 0 or 1); r.hidden=hidden end
        end
    end
    if live>0 then flag("frames:live") end
    if sampling() then detail("watch-count",live) end
    board:SetAlpha(live>0 and 1 or 0)
end
local function prepareWatch(anchor,offset,capacity)
    local p=ns.db.bossFrames
    if not board then
        board=CreateFrame("Frame",nil,UIParent)
        -- Never toggle an ancestor of native aura controls in combat.
        board:SetAlpha(0); board:SetSize(1,1); board:EnableMouse(false)
        board:Show()
    end
    board:SetScale(anchor.scale)
    board:ClearAllPoints(); board:SetPoint("CENTER",UIParent,"CENTER",anchor.x,anchor.y)
    board.capacity=capacity
    for i=1,capacity do
        local r=watch[i] or make(board,false)
        watch[i]=r
        r.button:EnableMouse(false); r.button:SetAlpha(0); r.button:Show()
        style(r,board,offset+i,L.observe,false)
        clearView(r)
        r[1].watch,r[2].watch=true,true
        r[2].enabled=p.mine and read(ns.FrameIcons,r[2],"target","HARMFUL|PLAYER")==true
        r[1].enabled=ns.db.auraBar.enemy and read(ns.FrameIcons,r[1],"target","HELPFUL")==true
    end
    board.map=ns.CurrentMap()
    denied=false
    board.ready=true
end
local function releaseWatch()
    stopView()
    if board then board.ready=false end
    for _,r in ipairs(watch) do
        r.button:SetAlpha(0)
        for _,s in ipairs(r) do
            if s.bound then pcall(function() s.container:SetEnabled(false) end) end
            s.enabled=false
        end
    end
end

local function release()
    signature=nil
    releaseWatch()
    if not root then return end
    root:Hide()
    for _,r in ipairs(rows) do
        clearStages(r)
        local b=r.button
        if r.unit then UnregisterStateDriver(b,"visibility") end
        b:Hide(); b:SetAttribute("unit",nil); b:SetAttribute("type1",nil)
        b:SetAttribute("type2",nil); b:SetAttribute("shift-type2",nil); b:SetAttribute("shift-macrotext2",nil)
        r.unit=nil
        for j=1,2 do
            local slot=r[j]
            ns.HideEnemyIcons(slot)
            slot.enabled,slot.failed=nil,nil
            if slot.bound then pcall(function() slot.container:SetEnabled(false) end) end
        end
    end
end
local function tick(f,dt)
    f.elapsed=(f.elapsed or 0)+dt
    if f.elapsed<0.25 then return end
    f.elapsed=0
    if board and board.ready and (viewing or rosterFor(ns.enc)) then
        if not denied and (not retryAt or GetTime()>=retryAt) then
            if not pcall(observe) then
                pcall(stopView)
                failures=failures+1
                note("watch","failed")
                if failures<=3 and not denied then
                    retryAt=GetTime()+.5*2^(failures-1)
                else
                    board.ready=false; pending=true; retryAt=nil
                    if ns.db.targetProbe~=false then ns.Monitor("watch","stopped") end
                end
            elseif retryAt then
                retryAt=nil
                note("watch","resumed")
            end
        end
    end
    for _,r in ipairs(rows) do
        if r.unit and read(r.button.IsVisible,r.button) and not pcall(paint,r) then frameFault("paint") end
    end
end
local function bind(r,u)
    local p=ns.db.bossFrames
    r.unit=u
    local b=r.button
    b:SetAttribute("unit",u)
    b:SetAttribute("type1",p.click and "target" or nil)
    -- No wildcard modifiers. Only the actual focus bar can clear focus.
    b:SetAttribute("type2",p.rightFocus and "focus" or nil)
    local clear=p.rightFocus and u=="focus"
    b:SetAttribute("shift-type2",clear and "macro" or nil)
    b:SetAttribute("shift-macrotext2",clear and "/clearfocus" or nil)
    if p.click and p.rightFocus then b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    elseif p.click then b:RegisterForClicks("LeftButtonUp")
    elseif p.rightFocus then b:RegisterForClicks("RightButtonUp") end
    b:SetMouseClickEnabled(p.click or p.rightFocus); b:SetMouseMotionEnabled(true)
    for j,filter in ipairs({"HELPFUL","HARMFUL|PLAYER"}) do
        if (j==1 and ns.db.auraBar.enemy) or (j==2 and p.mine) then
            r[j].enabled=read(ns.FrameIcons,r[j],u,filter)==true
            note("bind"..j.."-"..u,r[j].enabled and "bound" or "off")
        end
    end
    RegisterStateDriver(b,"visibility","[@"..u..",harm,nodead] show; hide")
end

-- Slots stay put throughout combat, including while another slot is empty.
local function configure(force)
    local p=ns.db.bossFrames
    local _,kind=GetInstanceInfo()
    kind=ns.pub(kind)
    local raid=kind=="raid"
    local world=kind=="none"
    if not ns.db.enabled or not p.on or not (raid and p.raid or kind=="party" and p.party or world and p.world) then
        if signature then release() end
        return
    end
    local units,labels={},{}
    if p.target then units[1],labels[1]="target",L.target end
    if p.focus then units[2],labels[2]="focus",L.focus end
    if not world and p.bossRows then
        for i=1,4 do units[i+4],labels[i+4]="boss"..i,L.boss.." "..i end
    end
    if p.tankRows and not world then
        local team=read(IsInRaid)
        local nextIndex=3
        for i=1,team and (read(GetNumGroupMembers) or 0) or 4 do
            local u=(team and "raid" or "party")..i
            if read(UnitGroupRolesAssigned,u)=="TANK" and read(UnitIsUnit,u,"player")==false then
                units[nextIndex]=u.."target"
                labels[nextIndex]=(team and L.team or L.group)..i..L.of
                nextIndex=nextIndex+1
                if nextIndex>4 then break end
            end
        end
    end
    local map,capacity=ns.CurrentMap(),0
    if (raid or kind=="party") and p.roster and ns.RosterLocale and map and ns.zones[map] then
        for _,def in pairs(ns.bosses) do
            if def.map==map then capacity=math.max(capacity,def.roster and #def.roster or 1) end
        end
        capacity=math.min(capacity,4)
    end
    local sig=table.concat({map or 0,capacity,kind,units[3] or "-",units[4] or "-"},"/")
    if signature==sig and not force then return end
    release()
    if not root then
        root=CreateFrame("Frame",nil,UIParent)
        root:Hide(); root:SetFrameStrata("MEDIUM"); root:SetSize(1,1)
        root:SetScript("OnUpdate",tick)
    end
    local n=0
    for i=1,4 do if units[i] then n=n+1 end end
    local offsetRows=n
    n=n+(units[5] and 4 or capacity)
    if n==0 then return end
    -- Keep the entire stack inside the screen, not just the first row.
    local ux,uy=UIParent:GetCenter()
    local half=math.abs(stride(p))*(n-1)/2
    local k=ns.DesignScale()
    local scale=math.min(k,uy/(half+p.height/2+p.icon+5))
    if scale<=0 then scale=1 end
    root:SetScale(scale)
    local limit=math.max(0,uy/scale-half-p.height/2-p.icon-5)
    local dx=math.max(0,ux/scale-p.width/2)
    local offset=p.reverse and half or -half
    root:ClearAllPoints()
    local x=math.max(-dx,math.min(dx,p.x*k/scale))
    local y=math.max(-limit,math.min(limit,p.y*k/scale+offset))-offset
    root:SetPoint("CENTER",UIParent,"CENTER",x,y)
    local ix=0
    for i=1,8 do
        local r=rows[i]
        if not r then
            r=make(root,true); rows[i]=r
            local function change()
                if i>=5 and viewing then stopView() end
                ns.Try("frames",i,refresh,r)
            end
            r.button:HookScript("OnShow",change); r.button:HookScript("OnHide",change)
            r.button:HookScript("PostClick",function(b,button)
                button=ns.pub(button)
                if not r.unit or not button or ns.db.targetProbe==false then return end
                local action=read(SecureButton_GetModifiedAttribute,b,"type",button)
                if button=="LeftButton" and action=="target" then note("left-"..r.unit,"attempt")
                elseif button=="RightButton" and action=="focus" then note("right-"..r.unit,"attempt")
                elseif button=="RightButton" and action=="macro" and r.unit=="focus" then note("clear-focus","attempt") end
            end)
        end
        if units[i] then
            ix=ix+1
            style(r,root,ix,labels[i],i==2)
            bind(r,units[i])
        end
    end
    if capacity>0 and not pcall(prepareWatch,{scale=scale,x=x,y=y},offsetRows,capacity) then
        releaseWatch(); note("watch","failed")
    end
    signature=sig
    root:Show()
end

local function cancel()
    if preview and preview:IsShown() then
        preview:StopMovingOrSizing(); preview:Hide()
    end
end
ns.CancelFramePreview=cancel
function ns.FrameRefresh(force)
    if not ns.db or not RegisterStateDriver then return end
    if force==true then cancel() end
    if locked() then
        if force==true and not pending then print(L.pending) end
        pending=true
        ns.FrameDiagnostics()
        return
    end
    pending=false
    layoutFailed=not pcall(configure,force)
    if layoutFailed then
        frameFault("layout")
        if root then root:Hide(); pcall(release) end
        signature=nil
        note("layout","failed")
        print(L.failed)
    end
    ns.FrameDiagnostics()
end
local function swap(_,unit)
    unit=ns.pub(unit)
    invalidate(unit)
    for _,r in ipairs(rows) do
        if r.unit and (not unit or r.unit==unit) then refresh(r) end
    end
end
ns.On("PLAYER_TARGET_CHANGED",function() remember("target"); invalidate("targettarget"); swap(nil,"target") end)
ns.On("UNIT_PET",function(_,owner) if ns.pub(owner)=="player" then invalidate("pettarget") end end)
ns.On("PLAYER_FOCUS_CHANGED",function() remember("focus"); swap(nil,"focus") end)
ns.On("UNIT_TARGET",function(_,u)
    u=ns.pub(u)
    if not signature then return end
    if type(u)=="string" then
        invalidate(u.."target")
        for i=3,4 do if rows[i].unit==u.."target" then refresh(rows[i]) end end
    else invalidate(); refresh(rows[3]); refresh(rows[4]) end
end)
ns.On("NAME_PLATE_UNIT_REMOVED",function(_,u) invalidate(ns.pub(u)) end)
ns.On("NAME_PLATE_UNIT_ADDED",function(_,u) invalidate(ns.pub(u)) end)
ns.On("INSTANCE_ENCOUNTER_ENGAGE_UNIT",function() for i=1,4 do swap(nil,"boss"..i) end end)
local function clearPull()
    retryAt,failures=nil,0
    for _,list in ipairs({rows,watch}) do
        for _,r in ipairs(list) do clearStages(r) end
    end
    prepared,prior,claimed={},{},{}
    pull,members,encounterTitle=nil,nil,nil
    stopView()
end
ns.On("PLAYER_LEAVING_WORLD",clearPull)
ns.On("PLAYER_ENTERING_WORLD",function()
    clearPull(); cancel(); ns.FrameRefresh("zone")
    remember("target"); remember("focus")
end)
ns.On("PLAYER_REGEN_DISABLED",cancel)
ns.On("ENCOUNTER_START",function(event,id,name)
    cancel()
    local before=not pull and prepared or {}
    clearPull(); last,budget={},24
    local e=ns.enc
    if ns.RosterLocale and e and e.boss then
        pull=e; members=e.boss.roster or {e.boss}
        for u,candidates in pairs(before) do prior[u]=candidates[e.id] end
        if #members>1 then
            if ns.db.targetProbe~=false and ns.Recording() and #ns.RecSession().rows<5600 then
                e.samples={extra=0,possible=0}
                ns.Rec("probe","prepared",prior.target and prior.target.enc==e.id and prior.target.slot or "-",
                    prior.focus and prior.focus.enc==e.id and prior.focus.slot or "-")
                ns.After(0.4,sampleDirect)
            end
        end
        name=ns.pub(name)
        if type(name)=="string" and name~="" then encounterTitle=name end
    end
    swap()
    if signature then
        local n=0
        for _,r in ipairs(rows) do
            if r.unit and r[2].enabled then n=n+1 end
        end
        note("frame-debuff-slots",n)
    end
end)
ns.On("ENCOUNTER_END",function() if not ns.enc then clearPull(); last={} end end)
ns.On("PLAYER_REGEN_ENABLED",function() if pending then ns.FrameRefresh(true) end end)
for _,ev in ipairs({"GROUP_ROSTER_UPDATE","PLAYER_ROLES_ASSIGNED"}) do
    ns.On(ev,function()
        if viewing then
            for _,r in ipairs(watch) do
                if r.unit and (r.unit:match("^raid") or r.unit:match("^party")) then clearView(r) end
            end
        end
        ns.FrameRefresh(false)
    end)
end

-- An independent, unprotected preview. Dragging never moves a real unit button.
function ns.FramePreview()
    if not ns.db.enabled then print(L.disabled); return false end
    if locked() then print(L.hint2); return false end
    if ns.unlocked then ns.SetUnlocked(false) end
    if not preview then
        preview=CreateFrame("Frame",nil,UIParent)
        preview:SetFrameStrata("DIALOG"); preview:SetMovable(true); preview:SetClampedToScreen(true)
        preview:EnableMouse(true); preview:RegisterForDrag("LeftButton")
        preview:SetScript("OnDragStart",function(f) if not locked() then f:StartMoving() end end)
        preview:SetScript("OnDragStop",function(f) f:StopMovingOrSizing() end)
        preview.samples={}
        for i=1,2 do
            local r=make(preview,false)
            preview.samples[i]=r
            r.button:EnableMouse(false); r.button:Show()
            r.name:SetText(L["sample"..i])
            for j,tex in ipairs({135940,132204}) do
                local t=r[j].host:CreateTexture(nil,"ARTWORK")
                t:SetTexture(tex); t:SetSize(36,36)
                r[j].icon=t
            end
        end
        preview.save=S.Button(preview,L.done,154,function()
            if locked() then cancel();return end
            local x,y=preview:GetCenter()
            local ux,uy=UIParent:GetCenter()
            local p=ns.db.bossFrames
            local k=ns.DesignScale()
            p.x,p.y=x-ux/k,y-uy/k-stride(p)/2
            cancel(); ns.FrameRefresh(true); ns.OpenOptions()
        end)
    end
    local p=ns.db.bossFrames
    preview:SetScale(ns.DesignScale())
    preview:SetSize(p.width,p.height+math.abs(stride(p)))
    preview:ClearAllPoints(); preview:SetPoint("CENTER",UIParent,"CENTER",p.x,p.y+stride(p)/2)
    for i,r in ipairs(preview.samples) do
        style(r,preview,i,i==1 and L.target or L.focus,i==2)
        r.pct:SetText(i==1 and "81%" or "54%"); r.bar:SetValue(i==1 and .81 or .54)
        if r.stageReady then
            for j,x in ipairs({25,50,80}) do
                local m=r.stages[j]
                stageLabel(r,m,{x,false,L.sampleHP},"NONE")
                stageAlpha(m,i==1 and j==3 and 1 or 0)
            end
        end
        r.button:ClearAllPoints()
        r.button:SetPoint("CENTER",preview,"CENTER",0,(i-1.5)*stride(p))
        for j,slot in ipairs(r) do
            slot.icon:ClearAllPoints()
            slot.icon:SetPoint(not ns.db.joint and ((j==1)~=p.flip) and "RIGHT" or "LEFT")
            slot.host:SetAlpha(((j==1 and ns.db.auraBar.enemy) or (j==2 and p.mine)) and 1 or 0)
        end
    end
    preview:SetClampRectInsets(0,0,p.icon+8,-p.icon-40)
    preview.save:ClearAllPoints(); preview.save:SetPoint("TOP",preview,"BOTTOM",0,-p.icon-10)
    preview:Show()
    return true
end

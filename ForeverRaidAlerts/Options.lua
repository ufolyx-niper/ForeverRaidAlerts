local _, ns = ...
local L = ns.L

local function text(parent, font, value, x, y, width)
    local f = parent:CreateFontString(nil, "OVERLAY", font)
    f:SetPoint("TOPLEFT", x, -y)
    f:SetJustifyH("LEFT")
    if width then f:SetWidth(width) end
    f:SetText(value)
    return f
end

local function button(parent, title, width, click)
    local b = CreateFrame("Button",nil,parent,"UIPanelButtonTemplate")
    b:SetSize(width,24)
    b:SetText(title)
    b:SetScript("OnClick",click)
    return b
end

-- Each pane recycles its rows as the selected raid, boss or search changes.
local function pane(parent, left, top, width)
    local sc = CreateFrame("ScrollFrame",nil,parent,"UIPanelScrollFrameTemplate")
    sc:SetPoint("TOPLEFT",left,-top)
    sc:SetPoint("BOTTOMLEFT",left,52)
    sc:SetWidth(width)
    local content = CreateFrame("Frame",nil,sc)
    content:SetSize(width,1)
    sc:SetScrollChild(content)
    local pools,counts={},{}
    local p={scroll=sc,width=width,content=content}
    function p:begin()
        for _,pool in pairs(pools) do for _,item in ipairs(pool) do item:Hide() end end
        counts={}
    end
    function p:item(kind,x,y,w,title,click,checked)
        local pool=pools[kind] or {}
        pools[kind]=pool
        local n=(counts[kind] or 0)+1
        counts[kind]=n
        local item=pool[n]
        if not item then
            if kind=="check" then item=CreateFrame("CheckButton",nil,content,"UICheckButtonTemplate")
            elseif kind=="button" then item=button(content,"",w,nil)
            elseif kind=="raid" or kind=="boss" then
                item=CreateFrame("Button",nil,content)
                item.fill=item:CreateTexture(nil,"BACKGROUND")
                item.fill:SetAllPoints()
                local hover=item:CreateTexture(nil,"HIGHLIGHT")
                hover:SetAllPoints(); hover:SetColorTexture(.35,.41,.49,.32)
                item.caption=text(item,kind=="raid" and "GameFontNormal" or "GameFontHighlightSmall","",7,5,w-12)
            else item=content:CreateFontString(nil,"OVERLAY",kind=="heading" and "GameFontNormal" or "GameFontHighlightSmall")
                item:SetJustifyH("LEFT")
            end
            pool[n]=item
        end
        item:ClearAllPoints()
        item:SetPoint("TOPLEFT",content,"TOPLEFT",x,-y)
        if kind=="check" then
            item:SetSize(24,24); item:SetHitRectInsets(0,24-w,0,0)
            item.Text:SetWidth(w-30); item.Text:SetJustifyH("LEFT"); item.Text:SetText(title); item:SetChecked(checked)
            item:SetScript("OnClick",function(self) click(self:GetChecked() and true or false) end)
        elseif kind=="raid" or kind=="boss" then
            item:SetSize(w,24); item.caption:SetText(title)
            if checked then item.fill:SetColorTexture(.32,.25,.11,.85)
            elseif kind=="raid" then item.fill:SetColorTexture(.11,.14,.18,1)
            else item.fill:SetColorTexture(.06,.08,.10,.9) end
            item:SetScript("OnClick",click)
        elseif kind=="button" then
            item:SetSize(w,24); item:SetText(title); item:SetScript("OnClick",click)
            item:SetEnabled(click~=nil)
        else
            item:SetWidth(w); item:SetText(title)
        end
        item:Show()
        return item
    end
    return p
end

function ns.InitOptions()
    local db=ForeverRaidAlertsDB
    local win=CreateFrame("Frame","ForeverRaidAlertsWindow",UIParent,"BackdropTemplate")
    win:Hide()
    win:SetFrameStrata("DIALOG")
    win:SetSize(790,520); win:SetClampedToScreen(true); win:SetMovable(true); win:EnableMouse(true)
    win:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8", edgeFile="Interface\\Buttons\\WHITE8X8", edgeSize=1})
    win:SetBackdropColor(.045,.056,.073,.98); win:SetBackdropBorderColor(.36,.40,.46,1)
    table.insert(UISpecialFrames,"ForeverRaidAlertsWindow")
    local drag=CreateFrame("Frame",nil,win)
    drag:SetPoint("TOPLEFT",1,-1); drag:SetHeight(42)
    drag:EnableMouse(true); drag:RegisterForDrag("LeftButton")
    drag:SetScript("OnDragStart",function() win:StartMoving() end)
    drag:SetScript("OnDragStop",function()
        win:StopMovingOrSizing()
        local x,y=win:GetCenter()
        if x and y then
            local s=win:GetScale()
            db.windowX=x*s-UIParent:GetWidth()/2
            db.windowY=y*s-UIParent:GetHeight()/2
        end
    end)
    text(drag,"GameFontNormalLarge",L.title,16,12)
    local close=CreateFrame("Button",nil,win,"UIPanelCloseButton")
    close:SetPoint("TOPRIGHT",-4,-4)
    local search=CreateFrame("EditBox",nil,win,"InputBoxTemplate")
    search:SetSize(208,25); search:SetPoint("TOPLEFT",24,-66); search:SetAutoFocus(false)
    text(win,"GameFontNormalSmall",L.search,20,47)
    search:SetScript("OnEscapePressed",function(self) self:SetText(""); self:ClearFocus() end)

    local nav=pane(win,16,98,214)
    local detail=pane(win,278,92,464)
    local heading=text(win,"GameFontNormalLarge","",278,52,460)
    local soundStatus=win:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    soundStatus:SetPoint("BOTTOMLEFT",278,19)
    soundStatus:SetWidth(315)
    soundStatus:SetJustifyH("LEFT")
    ns.InitLayout(win)
    local layoutButton=button(win,L.layoutEdit,145,function()
        if not ns.OpenLayout() then soundStatus:SetText(L.layoutLocked) end
    end)
    layoutButton:SetPoint("TOPRIGHT",-44,-8)
    drag:SetPoint("TOPRIGHT",layoutButton,"TOPLEFT",-8,7)
    local function listen(action)
        local mode=ns.Listen(action)
        soundStatus:SetText(mode=="voice" and L.packSound:format(DBM.Options.ChosenVoicePack2) or L[mode])
    end
    local selected=ns.ordered[1]
    for _,boss in ipairs(ns.ordered) do if boss.id==db.lastBoss then selected=boss end end
    local expanded=selected.raid.map
    local refreshDetail, refreshNav
    local function choose(boss)
        selected=boss; expanded=boss.raid.map; db.lastBoss=boss.id
        detail.scroll:SetVerticalScroll(0); refreshNav(); refreshDetail()
    end
    refreshNav=function()
        nav:begin()
        local q=string.lower(search:GetText() or "")
        local y,prev=0,nil
        for _,entry in ipairs(ns.ordered) do
            local boss=entry
            local raid=boss.raid
            local match=q=="" or string.lower(raid.name.." "..boss.name):find(q,1,true)
            if match then
                if prev~=raid then
                    local open=q~="" or expanded==raid.map
                    nav:item("raid",0,y,209,(open and "− " or "+ ")..raid.name,function()
                        if q~="" then
                            expanded=raid.map
                            search:SetText("")
                        elseif expanded==raid.map then expanded=nil else expanded=raid.map end
                        refreshNav()
                    end)
                    prev=raid; y=y+28
                end
                if q~="" or expanded==raid.map then
                    nav:item("boss",12,y,197,boss.name,function() choose(boss) end,boss==selected)
                    y=y+26
                end
            end
        end
        if y==0 then nav:item("text",4,8,201,L.noResults); y=40 end
        nav.content:SetHeight(math.max(1,y))
    end
    local lastConflict
    refreshDetail=function()
        detail:begin()
        local b=selected
        heading:SetText(b.name)
        local y=0
        local function paragraph(value,kind)
            local f=detail:item(kind or "text",0,y,451,value)
            y=y+math.max(18,f:GetStringHeight())+6
        end
        lastConflict=ns.ConflictText(b.raid.map)
        if lastConflict then
            paragraph(L.vanillaTitle,"heading")
            paragraph(lastConflict)
        end
        detail:item("check",0,y,448,L.enabled,function(val) ns.SetEnabled(b,val); refreshDetail() end,ns.Enabled(b))
        y=y+34
        if ns.targetAuditSpells[b.id] then
            detail:item("check",0,y,448,L.auditEnable,function(val) ns.SetTargetAudit(b.id,val);refreshDetail() end,ns.TargetAuditEnabled(b.id))
            y=y+27
            detail:item("button",0,y,230,L.auditTitle,function() ns.PrintTargetAudit() end)
            y=y+27
        end
        if b.id==3486 then
            paragraph(L.priority,"heading")
            detail:item("check",0,y,448,L.mark,function(val)
                ns.SetTotemMarking(val)
                refreshDetail()
            end,db.markTotems)
            y=y+27
            detail:item("button",0,y,210,L.historyTitle,ns.PrintElderHistory)
            y=y+27
            paragraph(L.markHelp)
            paragraph(L[ns.MarkStatus()])
            local order=db.order
            for i=1,4 do
                local rank=i
                detail:item("text",8,y+5,225,rank..". "..L[order[rank]])
                local function move(delta)
                    local n=rank+delta
                    order[n],order[rank]=order[rank],order[n]
                    refreshDetail()
                end
                detail:item("button",280,y,78,L.up,rank>1 and function() move(-1) end or nil)
                detail:item("button",366,y,78,L.down,rank<4 and function() move(1) end or nil)
                y=y+28
            end
        end
        if ns.tactics[b.id] then paragraph(L.notes,"heading"); paragraph(L[ns.tactics[b.id]]) end
        if b.personalAlerts then paragraph(L.personalAlerts,"heading") end
        for _,aura in ipairs(b.personalAlerts or {}) do
            local heading=detail:item("heading",0,y+4,172,aura.title or L[aura.label])
            local personalEnabled=ns.WarningEnabled(b,aura)
            detail:item("check",180,y,175,L.personal,function(val) db[aura.setting]=val; ns.SyncFixate(); refreshDetail() end,personalEnabled)
            detail:item("button",364,y,84,L.preview,function() listen(aura) end)
            y=y+math.max(27,(heading:GetStringHeight() or 16)+8)
            if personalEnabled then
                local owner=ns.Owner(b,aura)
                if owner~="local" then paragraph(owner=="upstream" and L.upstream or L.unknown) end
                if owner=="local" and ns.Map()==b.raid.map and not ns.PersonalArmed(aura) then paragraph(L.personalPending) end
            end
        end
        if #b.actions==0 then paragraph(L.pending) end
        local function actionRow(action)
            local name=action.duration and L.enrage or ns.SpellName(action)
            if action.presence then
                local titles=ns.chinese and {[11262]="雏龙",[267197]="巢穴守卫"}
                    or {[11262]="Whelps",[267197]="Lair guards"}
                name=titles[action.presence] or name
            end
            paragraph(name,"heading")
            local source=ns.Owner(b,action)
            if source~="local" then paragraph(source=="upstream" and L.upstream or L.unknown) end
            local barMode=action.policy and action.policy.barMode
            if barMode then
                detail:item("check",0,y,145,action.policy.barAudience=="tankHealer" and L.tankHealBar or L[barMode],function(val) ns.SetChannel(b,action,"bar",val) end,ns.BarEnabled(b,action))
            end
            if not action.timerOnly then
                detail:item("check",barMode and 150 or 0,y,194,ns.AlertLabel(action.kind) or L.warning,function(val) ns.SetChannel(b,action,"warning",val) end,ns.WarningEnabled(b,action))
            end
            if ns.SoundPolicy(action)~="text" then
                detail:item("button",364,y,84,L.preview,function() listen(action) end)
            end
            y=y+38
        end
        for _,section in ipairs({"roleAlerts","raidAlerts"}) do
            local started=false
            for _,action in ipairs(b.actions) do
                local group=ns.RoleAlert(action) and "roleAlerts" or "raidAlerts"
                if group==section then
                    if not started then paragraph(L[section],"heading");started=true end
                    actionRow(action)
                end
            end
        end
        detail.content:SetHeight(math.max(1,y))
    end
    search:SetScript("OnTextChanged",function() nav.scroll:SetVerticalScroll(0); refreshNav() end)
    local elapsed,previous=0,nil
    win:SetScript("OnUpdate",function(_,dt)
        elapsed=elapsed+dt
        if elapsed<0.5 then return end
        elapsed=0
        local status=selected.id==3486 and ns.markState
        if previous~=status or (not InCombatLockdown() and ns.ConflictText(selected.raid.map)~=lastConflict) then
            previous=status
            refreshDetail()
        end
    end)
    local reset=button(win,L.reset,145,function()
        db.muted[selected.id]=nil; db.hiddenBars[selected.id]=nil
        for _,aura in ipairs(selected.personalAlerts or {}) do
            db[aura.setting]=aura.policy and aura.policy.warning or false
        end
        if ns.targetAuditSpells[selected.id] then ns.SetTargetAudit(selected.id,true) end
        if selected.id==3486 then ns.SetTotemMarking(false); ns.ResetOrder() end
        ns.SetEnabled(selected,true); refreshDetail()
    end)
    reset:SetPoint("BOTTOMRIGHT",-20,13)
    local testBar=button(win,L.testBar,160,ns.TestBar)
    testBar:SetPoint("BOTTOMLEFT",16,13)
    local pullStatus=button(win,L.statusButton,88,function() print(L.title.."  "..ns.FieldStatus()) end)
    pullStatus:SetPoint("LEFT",testBar,"RIGHT",6,0)
    local function open()
        ns.LockLayout()
        soundStatus:SetText(DBM:IsNoneValue(DBM.Options.ChosenVoicePack2) and L.defaultSound or "")
        local s=math.min(1,(UIParent:GetWidth()-12)/790,(UIParent:GetHeight()-12)/520)
        win:SetScale(math.max(.1,s))
        win:ClearAllPoints(); win:SetPoint("CENTER",UIParent,"CENTER",(tonumber(db.windowX) or 0)/win:GetScale(),(tonumber(db.windowY) or 0)/win:GetScale())
        local map=ns.Map()
        if ns.raids[map] and selected.raid.map~=map then
            for _,b in ipairs(ns.ordered) do if b.raid.map==map then selected=b; break end end
        end
        expanded=selected.raid.map
        search:SetText(""); nav.scroll:SetVerticalScroll(0); detail.scroll:SetVerticalScroll(0)
        refreshNav(); win:Show(); refreshDetail(); win:Raise()
    end
    local launcher=CreateFrame("Frame")
    launcher.name=L.title
    local launch=button(launcher,L.open,190,function()
        if SettingsPanel and SettingsPanel:IsShown() then HideUIPanel(SettingsPanel) end
        open()
    end)
    launch:SetPoint("TOPLEFT",16,-16)
    Settings.RegisterAddOnCategory(Settings.RegisterCanvasLayoutCategory(launcher,L.title))
    launcher:Hide()
    SLASH_FOREVERRAIDALERTS1="/fra"
    SlashCmdList.FOREVERRAIDALERTS=function(message)
        local command=(message or ""):lower():match("^%s*(%S+)%s*$")
        if command=="targets" then ns.PrintTargetAudit();return end
        local targetIndex=(message or ""):lower():match("^%s*targets%s+(%d+)%s*$")
        if targetIndex then ns.PrintTargetAudit(tonumber(targetIndex));return end
        if command=="marks" then ns.PrintElderHistory();return end
        if command=="bar" then ns.TestBar();return end
        if command=="status" then print(L.title.."  "..ns.FieldStatus());return end
        local audit=(message or ""):lower():match("^%s*status%s+(%S+)%s*$")
        if audit then
            local id=audit:match("^%d+$") and tonumber(audit)
            print(L.title.."  "..((audit=="list" or id) and ns.FieldStatus(id or "list") or L.auditUsage))
            return
        end
        if (message or ""):lower():match("^%s*layout%s*$") then
            if not ns.OpenLayout() then print(L.title.."  "..L.layoutLocked) end
            return
        end
        local count=(message or ""):match("^%s*totems%s+([24])%s*$")
        if count then ns.BeginTotemWave(tonumber(count)) else open() end
    end
end

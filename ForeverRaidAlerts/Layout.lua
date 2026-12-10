local _, ns = ...
local L=ns.L
local anchors={}
local toolbar, settings, useCustom, previewJob
local previewGeneration=0
local editing, returnToSettings=false,false
local defaults={action=.16, follow=-.18}

local function bounded(value, low, high, fallback)
    if type(value)~="number" or value~=value or value==math.huge or value==-math.huge then return fallback end
    return math.max(low, math.min(value, high))
end

local function config()
    local db=ForeverRaidAlertsDB
    if type(db.layout)~="table" then db.layout={} end
    return db.layout
end

local function locked()
    return InCombatLockdown() or ns.engagedID or
        (C_InstanceEncounter and C_InstanceEncounter.IsEncounterInProgress and C_InstanceEncounter.IsEncounterInProgress())
end

local function place(box)
    local layout=config()
    local opts=layout[box.slot]
    if type(opts)~="table" then opts={}; layout[box.slot]=opts end
    opts.scale=bounded(opts.scale,.7,1.5,1)
    opts.x=bounded(opts.x,-.5,.5,0)
    opts.y=bounded(opts.y,-.5,.5,defaults[box.slot])
    box:SetScale(opts.scale)
    box:ClearAllPoints()
    box:SetPoint("CENTER",UIParent,"CENTER",opts.x*UIParent:GetWidth()/opts.scale,opts.y*UIParent:GetHeight()/opts.scale)
end

local function stopDrag(box)
    if not box.dragging then return end
    box:StopMovingOrSizing()
    box.dragging=false
    local x,y=box:GetCenter()
    local cx,cy=UIParent:GetCenter()
    if x and cx then
        local factor=box:GetScale()
        local opts=config()[box.slot]
        opts.x=(x*factor-cx)/UIParent:GetWidth()
        opts.y=(y*factor-cy)/UIParent:GetHeight()
    end
    place(box)
end

local function cancel(box)
    if box.expiry then box.expiry:Cancel(); box.expiry=nil end
    box.serial=box.serial+1
    box.action=nil
end

local function paint(box,spell,message)
    local texture=C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(spell)
    box.icon:SetTexture(texture or 134400)
    box.label:SetText(message)
    box:Show()
end

local function sample(box)
    paint(box,box.slot=="action" and 1297517 or 22191,L[box.slot=="action" and "layoutAction" or "layoutFollow"])
end

local function display(box,spell,message,action)
    cancel(box)
    box.action=action
    paint(box,spell,message)
    local serial=box.serial
    local duration=3
    if action and spell==action.spell and action.step.seconds then duration=math.min(duration,action.step.seconds) end
    box.expiry=C_Timer.NewTimer(duration,function()
        if serial~=box.serial then return end
        box.expiry=nil
        box.action=nil
        if editing then sample(box) else box:Hide() end
    end)
end

-- Only public mechanic cues enter this renderer. Protected targets and native
-- personal aura audio continue through their original DBM paths.
function ns.ShowAnchored(action,ground)
    if not toolbar or not action.step or config().enabled==false then return false end
    local follow=ground or action.kind=="info"
    local opts=DBM.Options
    if not opts.HideDBMWarnings and not (follow and opts.DontShowBossAnnounces)
        and not (not follow and opts.DontShowSpecialWarningText) then
        local box=follow and anchors.follow or anchors.action
        display(box,ground and 22191 or action.spell,ground and L.heatedGround or ns.WarningText(action),action)
    end
    return true
end

function ns.ClearAnchors(action)
    for _,box in pairs(anchors) do
        if not action or box.action==action then
            cancel(box)
            if not editing then box:Hide() end
        end
    end
end

local function cancelPreview()
    previewGeneration=previewGeneration+1
    if previewJob then previewJob:Cancel(); previewJob=nil end
end

function ns.LockLayout()
    returnToSettings=false
    if editing then toolbar:Hide() end
end

local function button(parent,label,width)
    local b=CreateFrame("Button",nil,parent,"UIPanelButtonTemplate")
    b:SetSize(width,24)
    b:SetText(label)
    return b
end

local function makeBox(slot)
    local box=CreateFrame("Frame",nil,UIParent,"BackdropTemplate")
    box.slot,box.serial=slot,0
    box:SetFrameStrata("HIGH")
    box:SetSize(350,54)
    box:SetClampedToScreen(true)
    box:SetMovable(true)
    box:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"})
    box:SetBackdropColor(.045,.055,.07,.9)
    box.icon=box:CreateTexture(nil,"ARTWORK")
    box.icon:SetSize(40,40)
    box.icon:SetPoint("LEFT",7,0)
    box.label=box:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
    box.label:SetPoint("LEFT",box.icon,"RIGHT",9,0)
    box.label:SetWidth(282)
    box.label:SetJustifyH("LEFT")
    box.label:SetTextColor(1,slot=="action" and .79 or 1,slot=="action" and .32 or 1)
    box:RegisterForDrag("LeftButton")
    box:SetScript("OnDragStart",function()
        if editing and not locked() then box:StartMoving(); box.dragging=true end
    end)
    box:SetScript("OnDragStop",stopDrag)
    box.adjust={}
    for i,delta in ipairs({-.1,.1}) do
        local b=button(box,delta<0 and "-" or "+",26)
        b:SetPoint("RIGHT",box,"RIGHT",i==1 and -33 or -5,0)
        b:SetScript("OnClick",function()
            if editing and not locked() then
                local opts=config()[slot]
                opts.scale=opts.scale+delta
                place(box)
            end
        end)
        box.adjust[i]=b
        b:Hide()
    end
    place(box)
    box:EnableMouse(false)
    box:Hide()
    return box
end

function ns.InitLayout(window)
    settings=window or settings
    if toolbar or not settings or locked() then return end
    anchors.action=makeBox("action")
    anchors.follow=makeBox("follow")
    toolbar=CreateFrame("Frame","ForeverRaidAlertsLayoutEditor",UIParent,"BackdropTemplate")
    toolbar:Hide()
    toolbar:SetSize(500,90)
    toolbar:SetFrameStrata("DIALOG")
    toolbar:SetClampedToScreen(true)
    toolbar:EnableMouse(true)
    toolbar:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"})
    toolbar:SetBackdropColor(.05,.06,.08,.96)
    toolbar:SetPoint("TOP",UIParent,"TOP",0,-36)
    table.insert(UISpecialFrames,"ForeverRaidAlertsLayoutEditor")
    local hint=toolbar:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    hint:SetPoint("TOP",0,-8)
    hint:SetText(L.layoutHint)
    useCustom=CreateFrame("CheckButton",nil,toolbar,"UICheckButtonTemplate")
    useCustom:SetPoint("TOPLEFT",8,-25)
    useCustom.Text:SetText(L.layoutCustom)
    useCustom:SetScript("OnClick",function(self) config().enabled=self:GetChecked() and true or false end)
    local preview=button(toolbar,L.layoutPreview,150)
    preview:SetPoint("BOTTOMLEFT",10,6)
    preview:SetScript("OnClick",function()
        if not editing or locked() then return end
        cancelPreview()
        local generation=previewGeneration
        cancel(anchors.follow)
        sample(anchors.follow)
        local boss=ns.raids[249].bosses[1084]
        for _,a in ipairs(boss.actions) do
            if a.spell==1297517 then display(anchors.action,a.spell,ns.WarningText(a),a); break end
        end
        previewJob=C_Timer.NewTimer(2,function()
            if generation~=previewGeneration then return end
            previewJob=nil
            if editing and not locked() then display(anchors.follow,22191,L.heatedGround) end
        end)
    end)
    local reset=button(toolbar,L.layoutReset,175)
    reset:SetPoint("LEFT",preview,"RIGHT",6,0)
    reset:SetScript("OnClick",function()
        cancelPreview()
        local db=config()
        db.enabled=true
        useCustom:SetChecked(true)
        for slot,box in pairs(anchors) do
            stopDrag(box)
            db[slot]=nil
            cancel(box); place(box); sample(box)
        end
    end)
    local done=button(toolbar,L.layoutDone,92)
    done:SetPoint("BOTTOMRIGHT",-10,6)
    done:SetScript("OnClick",function() toolbar:Hide() end)
    toolbar:SetScript("OnHide",function()
        editing=false
        cancelPreview()
        for _,box in pairs(anchors) do
            stopDrag(box)
            box:EnableMouse(false)
            box.label:SetWidth(282)
            for _,b in ipairs(box.adjust) do b:Hide() end
        end
        ns.ClearAnchors()
        if returnToSettings and not locked() then settings:Show() end
        returnToSettings=false
    end)
    toolbar:RegisterEvent("UI_SCALE_CHANGED")
    toolbar:RegisterEvent("DISPLAY_SIZE_CHANGED")
    toolbar:SetScript("OnEvent",function()
        for _,box in pairs(anchors) do if not box.dragging then place(box) end end
        toolbar:SetScale(math.min(1,UIParent:GetWidth()/510))
    end)
end

function ns.OpenLayout()
    if locked() then return false end
    if editing then return true end
    ns.InitLayout()
    if not toolbar then return false end
    ns.ClearAnchors()
    returnToSettings=settings:IsShown()
    settings:Hide()
    editing=true
    toolbar:SetScale(math.min(1,UIParent:GetWidth()/510))
    useCustom:SetChecked(config().enabled~=false)
    toolbar:Show()
    for _,box in pairs(anchors) do
        box:EnableMouse(true)
        box.label:SetWidth(216)
        for _,b in ipairs(box.adjust) do b:Show() end
        sample(box)
    end
    return true
end

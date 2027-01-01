local _, ns = ...

local BAR_H, GAP = 24, 2
local LINE_H = 4        -- minimum thickness, independent of the full row height
local ACCENT = ns.Skin.C.accent      -- the one accent colour of the 1.5.0 look (Skin.lua is loaded before this file)
local MAX = { bars = 8, emph = 2 }
local anchors = {}
local pool = {}
local active = {}      -- id -> bar frame
local every = {}       -- every bar frame ever created, for ns.ApplyStyle
local layout, refreshSamples

-- Font and texture from the saved choice. Unknown values and missing client globals fall back to the standard ones.
local TEXTURES = {
    classic = "Interface\\TargetingFrame\\UI-StatusBar",
    flat = "Interface\\Buttons\\WHITE8x8",
    smooth = "Interface\\RaidFrame\\Raid-Bar-Hp-Fill",
}
function ns.FontPath()
    local key = ns.db and ns.db.font
    if key == "name" then return UNIT_NAME_FONT or STANDARD_TEXT_FONT end
    if key == "damage" then return DAMAGE_TEXT_FONT or STANDARD_TEXT_FONT end
    return STANDARD_TEXT_FONT
end
local function texturePath(big)
    return TEXTURES[ns.db and ns.db[big and "emphTexture" or "texture"] or "classic"] or TEXTURES.classic
end

-- "solid" (default) or "line". A missing or unknown value is "solid".
local function barStyle(big)
    return (ns.db and ns.db[big and "emphStyle" or "barStyle"] == "line") and "line" or "solid"
end

-- Draws a bar in the saved style from the slot values the bar keeps itself (slotAnchor, slotY, slotH; set by setSlot).
-- Nothing is read back from any frame. The slot (offset and height) is the same in both styles: only the drawing differs.
--   solid: the bar fills the slot, name left and time right inside it, a 1 pixel black edge and a 2 high accent line at the bottom.
--   line:  the bar is LINE_H high at the bottom of the slot, name and time above it, the icon as high as the slot.
local function shape(b)
    local line = not (b.direct and ns.db.castSolid) and barStyle(b.big) == "line"
    local h = b.slotH
    b:SetHeight(line and math.max(LINE_H, math.floor(h/6)) or h)
    b.icon:SetSize(h, h)
    b.icon:ClearAllPoints()
    b.name:ClearAllPoints()
    b.time:ClearAllPoints()
    if line then
        b.icon:SetPoint("BOTTOMRIGHT", b, "BOTTOMLEFT", -2, 0)
        b.name:SetPoint("BOTTOMLEFT", b, "TOPLEFT", 2, 3)
        b.time:SetPoint("BOTTOMRIGHT", b, "TOPRIGHT", -2, 3)
    else
        b.icon:SetPoint("RIGHT", b, "LEFT", -2, 0)
        b.name:SetPoint("LEFT", 4, 0)
        b.time:SetPoint("RIGHT", -4, 0)
    end
    for _, t in ipairs(b.edges) do if line then t:Hide() else t:Show() end end
    if line then b.accent:Hide() else b.accent:Show() end
    local anchor = b.slotAnchor
    if anchor then
        b:ClearAllPoints()
        if line then
            b:SetPoint("BOTTOMLEFT", anchor, "TOPLEFT", 0, -(b.slotY + h))
        else
            b:SetPoint("TOPLEFT", anchor, "TOPLEFT", 0, -b.slotY)
        end
    end
end

-- The live target cast is independent and may contain protected text.
local function styleBar(b)
    local font,h = ns.FontPath(), b.slotH
    b:SetStatusBarTexture(texturePath(b.big))
    shape(b)
    local label = math.min(b.big and 21 or 18, math.floor(h*.3+7))
    local digits = b.big and math.min(h-11,b.urgent and 27 or 23) or label
    if ns.db.joint then label=b.big and 14 or b.direct and 14 or 11;digits=b.big and 17 or b.direct and 15 or 11 end
    b.name:SetFont(font,label,"OUTLINE")
    b.time:SetFont(font,b.waiting and 13 or digits,"OUTLINE")
    if b.slotWidth then
        -- The English wait label can be wider than the countdown digits.
        local reserve = b.waiting and (b.windowCountdown and 105 or 82) or b.wide and 68 or b.big and 85 or 53
        if ns.db.joint then reserve=b.waiting and (b.windowCountdown and 80 or 60) or b.direct and 99 or b.big and 46 or 44 end
        if b.groupClock then reserve=math.max(reserve,64) end
        b.time:SetWidth(reserve)
        b.time:SetJustifyH("RIGHT")
        ns.Skin.OneLine(b.time)
        b.name:SetWidth(math.max(26,b.slotWidth-reserve-12))
        ns.Skin.OneLine(b.name)
    end
    if b.shield and b.shield.text then
        b.shield:ClearAllPoints()
        if ns.db.castSolid then
            b.shield:SetSize(68,h);b.shield:SetPoint("RIGHT",b,"RIGHT",-30,0)
            b.shield.text:SetFont(font,11,"OUTLINE")
            b.shield.text:SetWidth(68);ns.Skin.OneLine(b.shield.text)
            b.name:SetWidth(math.max(26,b:GetWidth()-108));ns.Skin.OneLine(b.name)
        else
            b.shield:SetSize(84,BAR_H);b.shield:SetPoint("BOTTOMLEFT",b,"BOTTOMRIGHT",4,0)
            b.shield.text:SetFont(font,14,"OUTLINE");b.shield.text:SetWidth(84)
            b.name:SetWidth(math.max(26,b:GetWidth()-12))
        end
    end
    if b.line then b.line:SetFont(font, 26, "OUTLINE") end
end

-- Player-facing layout edits must not reset protected bindings while locked.
function ns.LayoutLocked()
    if ns.enc then return true end
    if not InCombatLockdown then return false end
    local ok, locked = pcall(InCombatLockdown)
    return not ok or ns.pub(locked) ~= false
end

local function makeAnchor(name, w, h)
    local f = CreateFrame("Frame", "FRA2Anchor_" .. name, UIParent, "BackdropTemplate")
    f:SetSize(w, h)
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self)
        if self.unlocked then self.moving = true; self:StartMoving() end
    end)
    -- Ends a drag: stop moving, convert to a saved position, snap to the centre line. Also used when the
    -- positions are locked in the middle of a drag. The caller applies the layout.
    f.finishDrag = function(self)
        self:StopMovingOrSizing()
        self.moving = false
        local cx, cy = self:GetCenter()
        local ux, uy = UIParent:GetCenter()
        local s = self:GetScale()
        local a = ns.db.anchors[name]
        if ns.db.joint or name=="raidlist" or name=="ring" or name=="wave" then
            local k=ns.designK or 1
            a.x,a.y=(cx*s-ux)/k,(cy*s-uy)/k
            if ns.db.snap and math.abs(a.x)<=12 then a.x=0 end
            return
        end
        a.x = math.floor(cx * s - ux + 0.5)
        a.y = math.floor(cy * s - uy + 0.5)
        if ns.db.snap and math.abs(a.x) <= 12 then a.x = 0 end
    end
    f:SetScript("OnDragStop", function(self)
        if not (self.moving or self.unlocked) then return end     -- already finished by a lock
        self:finishDrag()
        ns.ApplyLayout()
    end)
    f.label = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.label:SetPoint("CENTER")
    f.label:Hide()
    f:EnableMouse(false)
    anchors[name] = f
    return f
end

function ns.Anchor(name) return anchors[name] end

-- The block frames show the blue marker only while unlocked. The emphasized-bar anchor takes part
-- only when it is a group of its own.
local function paintAnchors()
    for name, f in pairs(anchors) do
        local live = (ns.unlocked and (name ~= "emph" or ns.db.emphSeparate == true)) and true or false
        if ns.db.joint and ((name=="cotank" and ns.Role()~="TANK") or (name=="advice" and ns.Role()~="DAMAGER")) then live=false end
        f.unlocked = live
        f:EnableMouse(live)
        if live then
            f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
            f:SetBackdropColor(0, 0.6, 1, 0.35)
            local label = ns.L["anchor_" .. name]
            if name == "advice" then label = label .. "\n" .. ns.L.advice.target .. "   /   " .. ns.L.advice.focus end
            f.label:SetText(label)
            f.label:Show()
        else
            f:SetBackdrop(nil)
            f.label:Hide()
        end
    end
end

local castBar, castShown = nil, false
local castSample = nil

local function castGeometry(b)
    b.direct=true
    b.slotH=ns.db.castSolid and 26 or BAR_H
    b:SetWidth(ns.db.castSolid and 184 or ns.db.barWidth)
    styleBar(b)
    if b.line then if ns.db.castSolid then b.line:Hide() else b.line:Show() end end
end
local function viewport()
    local w,h=UIParent:GetWidth(),UIParent:GetHeight()
    if not w or not h or w<=0 or h<=0 then return end
    ns.designK=math.min(w/1920,h/1080)
    if ns.db.jointPending then
        ns.db.jointPending=nil;ns.JointPreset(true)
    end
end
function ns.ApplyLayout()
    viewport()
    if not anchors.bars then
        makeAnchor("bars", 280, BAR_H)
        makeAnchor("emph", 280, BAR_H)
        makeAnchor("text", 600, 110)
        makeAnchor("ring",112,94)
        makeAnchor("wave",260,36)
        makeAnchor("cast", 280, BAR_H)
        makeAnchor("advice", 322, 100)
        makeAnchor("aura", 302, 36)        -- debuff icon bars: fixed size, 8 icons of 36 with gaps of 2
        makeAnchor("raidlist",246,174)
        makeAnchor("cotank", 302, 74)      -- two rows
        ns.TextInit(anchors.text, anchors.cast)
    end
    local locked = ns.LayoutLocked()
    local function placeAnchor(name, f)
        if locked and (name=="raidlist" or name=="aura" or name=="cotank" or name=="advice") then
            ns.resizeDue=true
            return
        end
        local a = ns.db.anchors[name]
        local k=ns.DesignScale()
        if name=="raidlist" or name=="ring" or name=="wave" then k=ns.designK or 1 end
        local mult=a.scale
        if name=="ring" then
            if a.compact then f:SetSize(146,48) else f:SetSize(112,94) end
        elseif name=="wave" then
            if a.compact then f:SetSize(212,26) else f:SetSize(260,36) end
        elseif name=="aura" then
            if ns.db.joint then
                local size,gap=ns.db.personalSize,ns.db.personalGap
                f:SetSize(size*2+gap,size*3+gap*2)
            else f:SetSize(302,36) end
        elseif name=="cast" then f:SetSize(ns.db.castSolid and 184 or ns.db.barWidth,ns.db.castSolid and 26 or BAR_H)
        elseif name=="emph" then f:SetSize(ns.db.emphWidth,ns.db.emphHeight)
        elseif name=="bars" then f:SetWidth(ns.db.barWidth);f:SetHeight(ns.db.barHeight) end
        local x,y=a.x*k,a.y*k
        if ns.db.joint or name=="raidlist" or name=="ring" or name=="wave" then
            local w,h=UIParent:GetWidth()/2-12*k,UIParent:GetHeight()/2-12*k
            local l,r,t,b=f:GetWidth()/2,f:GetWidth()/2,f:GetHeight()/2,f:GetHeight()/2
            if name=="bars" then
                l=l+ns.db.barHeight+2;b=b+10*(ns.db.barHeight+2)
                if not ns.db.emphSeparate then
                    l=l+ns.db.emphHeight+4;r=math.max(r,ns.db.emphWidth-ns.db.barWidth/2)
                    b=b+2*math.max(0,ns.db.emphHeight+5-ns.db.barHeight-2)
                end
            elseif name=="emph" then l=l+ns.db.emphHeight*1.12+2;t=t+ns.db.emphHeight+8
            elseif name=="cast" then l=l+t*2+2 end
            if w>0 and h>0 then
                mult=math.min(mult,2*w/(k*(l+r)),2*h/(k*(t+b)))
                x=math.max(l*k*mult-w,math.min(w-r*k*mult,x))
                y=math.max(b*k*mult-h,math.min(h-t*k*mult,y))
            end
        end
        local scale=k*mult
        f:SetScale(scale);f:ClearAllPoints()
        f:SetPoint("CENTER",UIParent,"CENTER",x/scale,y/scale)
    end
    for name, f in pairs(anchors) do placeAnchor(name, f) end
    if ns.RaidListPosition then ns.Try("raid-list-layout",nil,ns.RaidListPosition) end
    if castBar then castGeometry(castBar);ns.ChannelTicks(castBar.fractions) end
    if castSample then castGeometry(castSample) end
    if ns.unlocked then paintAnchors();ns.PhaseClock.CheckPosition() end
    if not locked then ns.PhaseClock.Refresh() end
    layout()
end

local function newBar()
    local b = CreateFrame("StatusBar", nil, UIParent)
    b:SetHeight(BAR_H)
    b.bg = b:CreateTexture(nil, "BACKGROUND")
    b.bg:SetAllPoints()
    b.bg:SetColorTexture(0, 0, 0, 0.55)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetSize(BAR_H, BAR_H)
    local font = ns.FontPath()
    b.name = b:CreateFontString(nil, "OVERLAY")
    b.name:SetFont(font, 14, "OUTLINE")
    b.name:SetJustifyH("LEFT")
    b.time = b:CreateFontString(nil, "OVERLAY")
    b.time:SetFont(font, 14, "OUTLINE")
    -- 1 pixel black edge (solid style) and the accent line under the fill
    b.edges = {}
    for i, pts in ipairs({ { "TOPLEFT", "TOPRIGHT", "h" }, { "BOTTOMLEFT", "BOTTOMRIGHT", "h" },
                           { "TOPLEFT", "BOTTOMLEFT", "v" }, { "TOPRIGHT", "BOTTOMRIGHT", "v" } }) do
        local t = b:CreateTexture(nil, "OVERLAY")
        t:SetColorTexture(0, 0, 0, 1)
        t:SetPoint(pts[1], b, pts[1], 0, 0)
        t:SetPoint(pts[2], b, pts[2], 0, 0)
        if pts[3] == "h" then t:SetHeight(1) else t:SetWidth(1) end
        b.edges[i] = t
    end
    b.accent = b:CreateTexture(nil, "OVERLAY")
    b.accent:SetColorTexture(ACCENT[1], ACCENT[2], ACCENT[3], 1)
    b.accent:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 1, 1)
    b.accent:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -1, 1)
    b.accent:SetHeight(2)
    b:SetStatusBarTexture(texturePath())
    b.slotY, b.slotH = 0, BAR_H
    shape(b)
    every[#every + 1] = b
    return b
end

-- Puts a bar into a slot of an anchor block: parent, offset from the top of the block and height of the slot. What the bar looks like
-- inside the slot is up to shape().
local function setSlot(b, anchor, y, h, big, urgent, width)
    if b.slotAnchor==anchor and b.slotY==y and b.slotH==h and b.big==big and b.urgent==urgent and b.slotWidth==width then return end
    b:SetParent(anchor)
    b:SetScale(1)
    b.slotAnchor, b.slotY, b.slotH = anchor, y, h
    b.big,b.urgent,b.slotWidth=big,urgent,width
    if width then b:SetWidth(width) end
    styleBar(b)
end

local function paintTimer(b,waiting)
    if b.cast then b:SetStatusBarColor(1,.3,.2)
    elseif b.urgent then b:SetStatusBarColor(.92,.20,.08)
    elseif b.big then b:SetStatusBarColor(.96,.58,.08)
    elseif waiting then b:SetStatusBarColor(.82,.53,.14)
    elseif b.wide then b:SetStatusBarColor(.34,.47,.62)
    else b:SetStatusBarColor(.25,.55,.95) end
    if b.urgent then b.time:SetTextColor(1,.86,.4)
    else b.time:SetTextColor(1,1,1) end
end

-- Dedicated bar for the cast of the current target. It lives outside the timer pool and the refresh loop
-- below never touches it, because its name, icon and timer may be protected values owned by the client.
-- Fractions are measured from the empty end of a remaining-time bar.
function ns.ChannelTicks(fractions)
    local b=castBar
    if not b then return end
    b.dividers=b.dividers or {}
    for _,t in ipairs(b.dividers) do t:Hide() end
    for i,x in ipairs(fractions or {}) do
        local t=b.dividers[i] or b:CreateTexture(nil,"ARTWORK")
        b.dividers[i]=t
        t:SetColorTexture(1,.87,.55,.95)
        t:SetSize(2,7)
        t:ClearAllPoints()
        t:SetPoint("BOTTOM",b,"BOTTOMLEFT",b:GetWidth()*x,0)
        t:Show()
    end
    b.fractions=fractions
end
function ns.CastBarShow()
    if not anchors.cast then return nil end
    if not castBar then
        castBar = newBar()
        setSlot(castBar, anchors.cast, 0, BAR_H)
        castBar.shield = CreateFrame("Frame", nil, castBar)
        castBar.shield:SetSize(84, BAR_H)
        castBar.shield:SetPoint("BOTTOMLEFT", castBar, "BOTTOMRIGHT", 4, 0)       -- at the foot of the slot in either style
        castBar.shield.text = castBar.shield:CreateFontString(nil, "OVERLAY")
        castBar.shield.text:SetFont(ns.FontPath(), 14, "OUTLINE")
        castBar.shield.text:SetPoint("LEFT", 0, 0)
        castBar.shield.text:SetText(ns.L.noKick)
    end
    local b = castBar
    ns.ChannelTicks()
    -- back to the unnamed state first; each protected item is applied afterwards by the caller
    castGeometry(b)
    b.name:SetText(ns.L.genericCast)
    b.time:SetText("")
    b.icon:Hide()
    b.shield:SetAlpha(0)
    b:SetMinMaxValues(0, 1)
    b:SetValue(1)
    if ns.db.castSolid then b:SetStatusBarColor(.55,.21,.18) else b:SetStatusBarColor(1, 0.3, 0.2) end
    b:Show()
    castShown = true
    refreshSamples()
    return b
end
function ns.CastBarHide()
    if castBar then ns.ChannelTicks();castBar:Hide() end
    castShown = false
    refreshSamples()
end
function ns.CastBarShown() return castShown end

-- Unlock samples. They are plain frames of their own: not in `active`, not counted, not recorded.
local samples = nil
local SAMPLE_VALUES = { 0.35, 0.6, 0.9 }
local SAMPLE_TIMES = { "4.0", "12", "25" }

local function ensureSamples()
    if samples then return end
    samples = {}
    for i = 1, 3 do
        local b = newBar()
        b:SetMinMaxValues(0, 1)
        b:SetValue(SAMPLE_VALUES[i])
        b:SetStatusBarColor(0.25, 0.55, 0.95)
        b.name:SetText(ns.L.pvSample)
        b.time:SetText(SAMPLE_TIMES[i])
        b.icon:Hide()
        b:Hide()
        samples[i] = b
    end
    castSample = newBar()
    setSlot(castSample, anchors.cast, 0, BAR_H)
    castSample:SetWidth(ns.db.barWidth)
    castSample:SetMinMaxValues(0, 1)
    castSample:SetValue(0.6)
    castSample:SetStatusBarColor(1, 0.3, 0.2)
    castSample.name:SetText(ns.L.pvCastSample)
    castSample.time:SetText("")
    castSample.icon:Hide()
    castSample.line = castSample:CreateFontString(nil, "OVERLAY")
    castSample.line:SetFont(ns.FontPath(), 26, "OUTLINE")
    castSample.line:SetPoint("BOTTOM", anchors.cast, "TOP", 0, 6)
    castSample.line:SetTextColor(1, 0.5, 0.1)
    castSample.line:SetText(ns.L.pvCastText)
    castGeometry(castSample)
    castSample:Hide()
end

-- Unlock samples of the debuff icon bars: plain frames, no container. One row of three for "aura", two for "cotank".
local auraSamples = nil
local auraSamplesFailed = false      -- one failed construction is not repeated
local AURA_SAMPLE_ICON, AURA_SAMPLE_COUNTS = 136243, { "1", "3", "12" }

-- Built in a local table and published only when complete. A failure hides whatever was made and leaves no samples.
local function ensureAuraSamples()
    if auraSamples and ns.db.joint and #auraSamples.frames==9 then
        for _,f in ipairs(auraSamples.frames) do f:Hide() end
        auraSamples.label:Hide();auraSamples=nil
    end
    if auraSamples or auraSamplesFailed then return end
    local built = { frames = {}, fonts = {} }
    local made = {}
    local okb = pcall(function()
        local font = ns.FontPath()
        local function text(parent, size, point, rel, x, y, str)
            local fs = parent:CreateFontString(nil, "OVERLAY")
            fs:SetFont(font, size, "OUTLINE")
            fs:SetPoint(point, parent, rel, x, y)
            fs:SetText(str)
            built.fonts[#built.fonts + 1] = { fs = fs, size = size }
        end
        local function row(anchor, y)
            for i = 1, 3 do
                local f = CreateFrame("Frame", nil, anchor)
                made[#made + 1] = f
                f:SetSize(36, 36)
                f:SetPoint("TOPLEFT", anchor, "TOPLEFT", (i - 1) * 38, y)
                local t = f:CreateTexture(nil, "ARTWORK")
                t:SetAllPoints(f)
                t:SetTexture(AURA_SAMPLE_ICON)
                text(f, 14, "BOTTOMRIGHT", "BOTTOMRIGHT", -1, 1, AURA_SAMPLE_COUNTS[i])
                text(f, 13, "CENTER", "CENTER", 0, 0, "8")
                f:Hide()
                built.frames[#built.frames + 1] = f
            end
        end
        row(anchors.aura, 0)
        row(anchors.cotank, 0)
        row(anchors.cotank, -38)
        if ns.db.joint then row(anchors.aura,0) end
        local label = anchors.cotank:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        made[#made + 1] = label
        label:SetPoint("BOTTOMLEFT", anchors.cotank, "TOPLEFT", 0, 4)
        label:SetText(ns.L.pvOtherTank)
        label:Hide()
        built.label = label
    end)
    if okb and built.label then
        auraSamples = built
    else
        auraSamplesFailed = true
        for _, f in ipairs(made) do pcall(f.Hide, f) end
    end
end

-- Nothing from the samples may reach the lock, the layout or the start of an encounter.
local function refreshAuraSamples()
    pcall(function()
        if not ns.unlocked then
            if auraSamples then
                for _, f in ipairs(auraSamples.frames) do f:Hide() end
                auraSamples.label:Hide()
            end
            return
        end
        if not anchors.aura then return end
        ensureAuraSamples()
        if not auraSamples then return end
        local d=ns.db
        local showTank=not d.joint or ns.Role()=="TANK"
        for i,f in ipairs(auraSamples.frames) do
            if i<=3 or i>9 then
                local j=i>9 and i-6 or i
                f:ClearAllPoints()
                if d.joint then
                    f:SetScale(d.personalSize/36)
                    local pitch=36+36*d.personalGap/d.personalSize
                    f:SetPoint("BOTTOMLEFT",anchors.aura,"BOTTOMLEFT",(j-1)%2*pitch,math.floor((j-1)/2)*pitch)
                else
                    local x=i==3 and ns.PreviewBonus() and ns.IndependentBonusX() or (i-1)*38
                    f:SetScale(1);f:SetPoint("TOPLEFT",anchors.aura,"TOPLEFT",x,0)
                end
            end
            if i<=3 or (i>9 and d.joint) or (i>3 and i<=9 and showTank) then f:Show() else f:Hide() end
        end
        if showTank then auraSamples.label:Show() else auraSamples.label:Hide() end
    end)
end

local function anyPreview()
    for _, b in pairs(active) do
        if b.preview then return true end
    end
    return false
end

refreshSamples = function()
    refreshAuraSamples()
    if not ns.unlocked then
        if samples then
            for i = 1, 3 do samples[i]:Hide() end
            castSample:Hide()
        end
        return
    end
    if not anchors.bars then return end
    ensureSamples()
    local merged = ns.db.emphSeparate ~= true
    local show = not anyPreview()
    local y = 0
    for i = 1, 3 do
        local b = samples[i]
        local big=i==1
        local h=big and ns.db.emphHeight or ns.db.barHeight
        local split=big and not merged
        setSlot(b,split and anchors.emph or anchors.bars,y,h,big,false,big and ns.db.emphWidth or ns.db.barWidth)
        paintTimer(b,false)
        if not split then y=y+h+GAP end
        if show then b:Show() else b:Hide() end
    end
    if castShown then castSample:Hide() else castSample:Show() end
end

local function icon(spell)
    if not spell then return nil end
    if C_Spell and C_Spell.GetSpellTexture then
        local ok, tex = pcall(C_Spell.GetSpellTexture, spell)
        if ok then return ns.pub(tex) end
    elseif GetSpellTexture then
        return GetSpellTexture(spell)
    end
end

local function settle(b)
    if not b.flashStart then return end
    b.flashStart=nil
    b.icon:SetSize(b.slotH,b.slotH)
    if b.icon.SetVertexColor then b.icon:SetVertexColor(1,1,1) end
    for _,v in ipairs(b.edges) do v:SetColorTexture(0,0,0,1) end
    shape(b)
end
local function pulse(b,now)
    if not b.big or not ns.db.entryFlash then settle(b);return end
    if not b.entered then b.entered=true;b.flashStart=now end
    if not b.flashStart then return end
    local left=math.min(1,1-(now-b.flashStart-.08)/.24)
    if left<=0 then settle(b);return end
    local p=left^1.5
    local size=b.slotH*(1+.12*p)
    b.icon:ClearAllPoints()
    b.icon:SetPoint("CENTER",b,"LEFT",-2-b.slotH/2,barStyle(true)=="line" and (b.slotH-b:GetHeight())/2 or 0)
    b.icon:SetSize(size,size)
    if b.icon.SetVertexColor then b.icon:SetVertexColor(1+.6*p,1+.6*p,1+.6*p) end
    for _,v in ipairs(b.edges) do v:SetColorTexture(p,.88*p,.61*p,1) end
end
local function place(b, anchor, y, h, big, now)
    local rem=b.e-now
    local waiting=rem<=0
    if b.waiting~=waiting then b.waiting=waiting; b.slotWidth=nil end
    setSlot(b,anchor,y,h,big,big and rem<=2 and not waiting,big and ns.db.emphWidth or ns.db.barWidth)
    paintTimer(b,waiting)
    if big and not ns.db.entryFlash then b.entered=true end
    pulse(b,now)
    if not waiting then
        b:SetMinMaxValues(0,b.big and math.min(b.total,b.emphasize or ns.db.emphasize,ns.db.emphasize) or b.total)
        b:SetValue(rem)
        if b.groupClock then
            local sec=math.max(1,math.ceil(rem-.00001))
            b.time:SetText(string.format("%d:%02d",math.floor(sec/60),sec%60))
        else
            b.time:SetText(b.open and "" or b.wide and ("~"..math.ceil(rem)) or string.format(rem<10 and "%.1f" or "%d",rem))
        end
    elseif b.l>b.e then
        b:SetMinMaxValues(0,1)
        b:SetValue(b.windowCountdown and math.max(0,(b.l-now)/(b.l-b.e)) or 1)
        local hint = b.wide and b.waitMech and ns.db.actionText and ns.enc
            and ns.MechOn(ns.enc.boss,b.waitMech,"text") and ns.ResponseText(b.waitMech.waitCue)
        b.time:SetText(b.windowCountdown and (ns.L.anyMoment.." "..math.max(0,math.ceil(b.l-now))) or hint or ns.L.anyMoment)
    else
        b:SetValue(0); b.time:SetText("")
    end
    b:Show()
end

-- Two tables reused by every layout pass (cleared at the start of each call): the emphasized group and the normal group.
local emphList, barList = {}, {}
local function clearList(t)
    for i = #t, 1, -1 do t[i] = nil end
end
local function byTime(a, c)
    if a.e ~= c.e then return a.e < c.e end
    return a.id < c.id
end
-- Which bars win the emphasized slots: higher severity first, then the earlier one, then the id.
local function byRank(a, c)
    if a.sev ~= c.sev then return a.sev > c.sev end
    return byTime(a, c)
end

-- A bar inside the emphasis window takes one of MAX.emph slots by rank. A candidate that finds no slot is shown in the normal
-- group instead of being hidden. Overflow keeps the previous capacity.
layout = function()
    clearList(emphList); clearList(barList)
    local now,near = GetTime(),0
    for _, b in pairs(active) do
        local rem = b.e - now
        local close = not b.cast and rem <= ns.db.emphasize and (not b.emphasize or rem <= b.emphasize)
        if close then near=near+1 end
        if close and ns.db.emphasize>0 and not b.wide then
            emphList[#emphList + 1] = b
        else
            barList[#barList + 1] = b
        end
    end
    table.sort(emphList, byRank)
    for i = #emphList, MAX.emph + 1, -1 do
        barList[#barList + 1] = emphList[i]
        emphList[i] = nil
    end
    table.sort(emphList, byTime)
    table.sort(barList, byTime)
    local separate = ns.db.emphSeparate == true
    local eAnchor = separate and anchors.emph or anchors.bars
    local eh,bh=ns.db.emphHeight,ns.db.barHeight
    -- Keep room for the previous three near slots even if a broad estimate stays small.
    local normal=MAX.bars+math.min(3,near)-#emphList
    local overflow=#barList>normal
    if ns.enc and ns.enc.barOverflow~=overflow then
        ns.enc.barOverflow=overflow
        ns.Monitor("bars",overflow and "overflow" or "ready")
    end
    local step=eh+((ns.db.joint or ns.db.entryFlash) and math.max(5,math.ceil(eh*.12)+1) or GAP)
    local shown = 0
    for i, b in ipairs(emphList) do
        place(b, eAnchor, (i - 1) * step * (separate and ns.db.joint and -1 or 1), eh, true, now)
        shown = i
    end
    local base = (not separate and shown > 0) and shown * step or 0
    for i, b in ipairs(barList) do
        if i <= normal then
            place(b, anchors.bars, base + (i - 1) * (bh + GAP), bh, false, now)
        else
            settle(b); b:Hide()
        end
    end
    refreshSamples()
end

local ticker = CreateFrame("Frame")
ticker:Hide()
ticker.acc = 0
ticker:SetScript("OnUpdate", function(self, dt)
    self.acc = self.acc + dt
    if self.acc < 0.05 then return end
    self.acc = 0
    local now = GetTime()
    local any = false
    for id, b in pairs(active) do
        any = true
        if now > b.l then
            if b.preview then ns.BarStop(id, "elapsed")
            elseif b.cast then
                if ns.BarStop(id, "elapsed") then ns.Out(id, 0, "bar", "end", "-", "timeout") end
            end
        end
    end
    layout()
    if not any then self:Hide() end
end)

-- info: id, label, spell, e, l (GetTime-based), cast, open, preview, sev (1 to 3, default 2: who wins an emphasized slot)
function ns.BarStart(info)
    local b = active[info.id]
    if not b then
        b = table.remove(pool) or newBar()
        active[info.id] = b
    end
    local now = GetTime()
    b.id, b.e, b.l, b.cast, b.open, b.preview = info.id, info.e, info.l, info.cast, info.open, info.preview
    b.groupClock=info.groupClock
    b.owner, b.windowCountdown, b.waitMech = info.owner, info.windowCountdown, info.waitMech
    b.emphasize = info.emphasize
    b.sev = info.sev or 2      -- set on every start, so a frame taken from the pool or updated in place never keeps an old value
    b.total = math.max(info.e - now, 0.1)
    b.wide=not info.cast and info.l-info.e>ns.VOICE_WIDE+1e-6
    b.slotWidth=nil -- refresh measurement when the same pooled object gets a different label
    b.name:SetText(info.label or "?")
    local tex = icon(info.spell)
    if info.spell and not tex and not info.preview then ns.Monitor("barError","texture") end
    if tex then b.icon:SetTexture(tex); b.icon:Show() else b.icon:Hide() end
    ticker:Show()
    layout()
end

-- Returns true when a bar with this id was showing.
function ns.BarStop(id, reason, owner)
    local b = active[id]
    if not b or (owner and b.owner ~= owner) then return false end
    active[id] = nil
    settle(b);b.entered=nil
    b:Hide()
    table.insert(pool, b)
    refreshSamples()      -- the samples come back when the last preview bar is gone
    return true
end

function ns.BarsClear(reason)
    local ids = {}
    for id in pairs(active) do ids[#ids + 1] = id end
    for _, id in ipairs(ids) do
        ns.Try("bar-end", id, ns.BarStop, id, reason)
        ns.Try("bar-record", id, ns.Out, id, 0, "bar", "cancel", "-", reason)
    end
end

-- Stops every bar whose id starts with prefix; returns how many were showing.
function ns.BarsStopPrefix(prefix, reason)
    local ids = {}
    for id in pairs(active) do if id:sub(1, #prefix) == prefix then ids[#ids + 1] = id end end
    for _, id in ipairs(ids) do ns.BarStop(id, reason) end
    return #ids
end

function ns.BarCount()
    local n = 0
    for _ in pairs(active) do n = n + 1 end
    return n
end
function ns.BarActive(id) return active[id] end

function ns.CenterAnchor(name)
    local a = ns.db.anchors[name]
    if not a then return end
    a.x = 0
    ns.ApplyLayout()
end

-- Unlocking is refused while alerts are off or an encounter is running; locking always works.
-- Returns whether the call did what was asked.
function ns.SetUnlocked(on)
    on = on and true or false
    if on then ns.GroupStop("unlock") end
    if on then
        if not ns.db.enabled then print(ns.L.title .. ": " .. ns.L.collectBlocked); return false end
        if ns.enc or (InCombatLockdown and ns.pub(InCombatLockdown())~=false) then print(ns.L.title .. ": " .. ns.L.unlockBlocked); return false end
    else
        for _, f in pairs(anchors) do
            if f.moving then f:finishDrag() end      -- a drag in progress is saved first
        end
    end
    -- 1.3.8: the settings window and the unlocked state never show together; the toolbar keeps the positions as they were
    if on and ns.CancelFramePreview then ns.CancelFramePreview() end
    if on and not ns.unlocked and ns.EditBarEnter then ns.EditBarEnter() end
    if not on and ns.RaidListPreview then ns.RaidListPreview(false) end
    ns.unlocked = on
    ns.Checked("targetError","preview",ns.AdvicePreview,false)
    ns.PhaseClock.Edit(on)
    paintAnchors()
    if on then
        layout()
    else
        refreshSamples()
        ns.ApplyLayout()
    end
    if ns.AuraBarRefresh then ns.AuraBarRefresh("unlock") end     -- containers hide while the samples show, and come back at a lock
    if ns.OptionsRefresh then ns.OptionsRefresh() end     -- the unlock button in the settings window follows every change
    if ns.EditBarRefresh then ns.EditBarRefresh() end     -- the toolbar follows ns.unlocked and nothing else
    return true
end

-- Applies the saved font, bar texture and bar style to everything that exists. Only SetFont, SetStatusBarTexture and the
-- geometry of shape() are called.
function ns.ApplyStyle()
    if not ns.db then return end
    if ns.RaidListPosition then ns.Try("raid-list-style",nil,ns.RaidListPosition) end
    if ns.TextStyle then ns.TextStyle(ns.FontPath()) end
    for _, b in ipairs(every) do if not ns.db.entryFlash then settle(b) end;styleBar(b) end
    if auraSamples then
        for _, t in ipairs(auraSamples.fonts) do pcall(t.fs.SetFont, t.fs, ns.FontPath(), t.size, "OUTLINE") end
    end
end

function ns.Preview()
    if ns.enc then return end
    if not ns.db.enabled then print(ns.L.title .. ": " .. ns.L.collectBlocked); return end
    local now = GetTime()
    ns.PhaseClock.Preview()
    if not ns.unlocked then ns.Checked("targetError","preview",ns.AdvicePreview,true) end
    ns.BarStop("pv1","preview")
    ns.BarStart({ id = "pv1", label = ns.L.pvBar1, e = now + 4, l = now + 4, preview = true })
    ns.BarStart({ id = "pv2", label = ns.L.pvBar2, e = now + 12, l = now + 17, preview = true })
    ns.BarStart({ id = "pv3", label = ns.L.pvBar3, e = now + 25, l = now + 25, preview = true })
    ns.BarStart({ id = "cast:pv", label = ns.L.pvCast, e = now + 3, l = now + 3, cast = true, preview = true })
    ns.Text(ns.L.pvText, 2, nil, nil, 1297517, ns.ResponseText("preview"))
    if ns.CastSound() == "off" then ns.Sound(2) end     -- the cast sound as configured; the plain sound when that is off
    -- voice sample: the clip of a timer sound, only when timer voice is on and the pack in use has it
    local function voiceReady()
        local pack = ns.VoiceCurrent()
        return ns.db.timerVoice ~= false and ns.HasClip(pack, "mobsoon")
    end
    if voiceReady() then
        C_Timer.After(1.5, function()
            -- the conditions are checked again when the timer fires: a pull may have started, or the switches changed
            if ns.enc or not ns.db.enabled or not voiceReady() then return end
            ns.Voice("mobsoon", 2, true)
        end)
    end
end

local function reflow()
    if not ns.db or UIParent:GetWidth()<=0 or UIParent:GetHeight()<=0 then return end
    if InCombatLockdown and InCombatLockdown() then ns.resizeDue=true;return end
    ns.resizeDue=nil
    ns.ApplyLayout()
    if ns.FrameRefresh then ns.FrameRefresh(true) end
    if ns.AuraBarRefresh then ns.AuraBarRefresh("resize") end
end
ns.On("PLAYER_ENTERING_WORLD",function() if ns.db and ns.db.jointPending then reflow() end end)
ns.On("DISPLAY_SIZE_CHANGED",reflow)
ns.On("UI_SCALE_CHANGED",reflow)
local function deferredLayout()
    if ns.resizeDue and not ns.LayoutLocked() then reflow() end
end
ns.On("PLAYER_REGEN_ENABLED", deferredLayout)
ns.On("ENCOUNTER_END", deferredLayout)

-- A single independent segmented progress bar; absolute offsets, never a chain of timers.
do
local Wave={};ns.SegmentedBar=Wave
local frame,track,fill,title,number,round,bg,badge
local marks={}
local function build()
    frame=CreateFrame("Frame",nil,ns.Anchor("wave"))
    frame:SetAllPoints(ns.Anchor("wave"));frame:EnableMouse(false)
    bg=frame:CreateTexture(nil,"BACKGROUND")
    bg:SetColorTexture(.022,.035,.054,.92)
    badge=frame:CreateTexture(nil,"BACKGROUND")
    badge:SetSize(26,26);badge:SetPoint("LEFT",frame,"LEFT",0,0)
    track=frame:CreateTexture(nil,"BORDER");track:SetColorTexture(.15,.2,.26,1)
    fill=frame:CreateTexture(nil,"ARTWORK");fill:SetPoint("LEFT",track,"LEFT")
    title=frame:CreateFontString(nil,"OVERLAY")
    round=frame:CreateFontString(nil,"OVERLAY")
    number=frame:CreateFontString(nil,"OVERLAY")
    ns.Skin.OneLine(title)
end
local function position(state,compact,width)
    bg:ClearAllPoints();track:ClearAllPoints()
    title:ClearAllPoints();round:ClearAllPoints();number:ClearAllPoints()
    local edge=compact and 28 or 0
    bg:SetPoint("TOPLEFT",frame,"TOPLEFT",edge,0)
    bg:SetPoint("BOTTOMRIGHT",frame,"BOTTOMRIGHT",0,0)
    track:SetSize(width,compact and 5 or 9)
    track:SetPoint("BOTTOM",bg,"BOTTOM",0,compact and 1 or 4)
    title:SetPoint("TOPLEFT",bg,"TOPLEFT",5,compact and -1 or -3)
    number:SetPoint("TOPRIGHT",bg,"TOPRIGHT",-5,compact and -1 or -3)
    if compact then
        badge:SetColorTexture(.04,.1,.16,.94)
        if not state.rule.marks then
            local tex=icon(state.m and state.m.spell)
            if tex then badge:SetTexture(tex) end
        end
        badge:Show();round:SetPoint("CENTER",badge,"CENTER",0,0)
    else
        badge:Hide();round:SetPoint("TOPRIGHT",frame,"TOPRIGHT",-67,-3)
    end
end
function Wave.Hide()
    if frame then frame.token=nil;frame:Hide() end
end
function Wave.Draw(state,left)
    if not frame then build() end
    local steps=state.rule.marks
    local compact=ns.db.anchors.wave.compact==true
    local width=compact and 182 or 252
    local font=ns.FontPath()
    local change=not frame:IsShown() or frame.token~=state or frame.compact~=compact or frame.phaseFont~=font
    if change then
        position(state,compact,width)
        frame.token,frame.compact,frame.phaseFont=state,compact,font
        ns.PhaseClock.Label(title,state.label,compact and 123 or 141,14)
        fill:SetColorTexture(unpack(state.color))
        for i=1,math.max(#marks,steps and #steps or 0) do
            local t=marks[i]
            if steps and steps[i] then
                if not t then t=frame:CreateTexture(nil,"OVERLAY");marks[i]=t end
                t:ClearAllPoints();t:SetSize(2,compact and 7 or 13)
                t:SetPoint("CENTER",track,"LEFT",math.min(width-1,width*steps[i]/state.duration),0)
                t:Show()
            else t:Hide() end
        end
    end
    fill:SetSize(math.max(.1,width*(1-left/state.duration)),compact and 5 or 9)
    if change or frame.passed~=state.passed then
        frame.passed=state.passed
        if steps then
            for i=1,#steps do
                if i<=state.passed then marks[i]:SetColorTexture(.14,.18,.25,1)
                else marks[i]:SetColorTexture(1,1,1,1) end
            end
            ns.PhaseClock.Label(round,math.min(#steps,1+state.passed).."/"..#steps,compact and 24 or 42,compact and 13 or 14)
        else ns.PhaseClock.Label(round,"",42,14) end
    end
    local text=ns.PhaseClock.Seconds(left)
    if change or text~=frame.seconds then
        frame.seconds=text;ns.PhaseClock.Label(number,text,compact and 48 or 55,compact and 17 or 16)
    end
    frame:Show()
end
end

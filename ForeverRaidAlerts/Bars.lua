local _, ns = ...

local BAR_H, GAP = 20, 2
local MAX = { bars = 8, emph = 3 }
local anchors = {}
local pool = {}
local active = {}      -- id -> bar frame
local preview = false

local function makeAnchor(name, w, h)
    local f = CreateFrame("Frame", "FRA2Anchor_" .. name, UIParent, "BackdropTemplate")
    f:SetSize(w, h)
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) if self.unlocked then self:StartMoving() end end)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local cx, cy = self:GetCenter()
        local ux, uy = UIParent:GetCenter()
        local s = self:GetScale()
        local a = ns.db.anchors[name]
        a.x = math.floor(cx * s - ux + 0.5)
        a.y = math.floor(cy * s - uy + 0.5)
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

function ns.ApplyLayout()
    if not anchors.bars then
        makeAnchor("bars", 220, BAR_H)
        makeAnchor("emph", 220, BAR_H)
        makeAnchor("text", 600, 60)
        makeAnchor("brief", 300, 40)       -- fixed width, never follows barWidth
        ns.TextInit(anchors.text)
    end
    for name, f in pairs(anchors) do
        local a = ns.db.anchors[name]
        f:SetScale(a.scale)
        f:ClearAllPoints()
        f:SetPoint("CENTER", UIParent, "CENTER", a.x / a.scale, a.y / a.scale)
        if name ~= "text" and name ~= "brief" then f:SetWidth(ns.db.barWidth) end
    end
end

function ns.SetUnlocked(on)
    for name, f in pairs(anchors) do
        f.unlocked = on
        f:EnableMouse(on)
        if on then
            f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
            f:SetBackdropColor(0, 0.6, 1, 0.35)
            f.label:SetText(ns.L["anchor_" .. name])
            f.label:Show()
        else
            f:SetBackdrop(nil)
            f.label:Hide()
        end
    end
    ns.unlocked = on
    if ns.BriefPreview then ns.BriefPreview(on) end
end

local function newBar()
    local b = CreateFrame("StatusBar", nil, UIParent)
    b:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    b:SetHeight(BAR_H)
    b.bg = b:CreateTexture(nil, "BACKGROUND")
    b.bg:SetAllPoints()
    b.bg:SetColorTexture(0, 0, 0, 0.55)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetSize(BAR_H, BAR_H)
    b.icon:SetPoint("RIGHT", b, "LEFT", -2, 0)
    b.name = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b.name:SetPoint("LEFT", 4, 0)
    b.name:SetJustifyH("LEFT")
    b.time = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b.time:SetPoint("RIGHT", -4, 0)
    return b
end

-- Dedicated bar for the cast of the current target. It lives outside the timer pool and the refresh loop
-- below never touches it, because its name, icon and timer may be protected values owned by the client.
local castBar, castShown = nil, false
function ns.CastBarShow()
    if not anchors.text then return nil end
    if not castBar then
        castBar = newBar()
        castBar:SetParent(anchors.text)
        castBar:ClearAllPoints()
        castBar:SetPoint("TOP", anchors.text, "TOP", 0, -4 * 34 - 6)
        castBar.shield = CreateFrame("Frame", nil, castBar)
        castBar.shield:SetSize(70, BAR_H)
        castBar.shield:SetPoint("LEFT", castBar, "RIGHT", 4, 0)
        castBar.shield.text = castBar.shield:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        castBar.shield.text:SetPoint("LEFT", 0, 0)
        castBar.shield.text:SetText(ns.L.noKick)
    end
    local b = castBar
    -- back to the unnamed state first; each protected item is applied afterwards by the caller
    b:SetWidth(ns.db.barWidth)
    b.name:SetText(ns.L.genericCast)
    b.time:SetText("")
    b.icon:Hide()
    b.shield:SetAlpha(0)
    b:SetMinMaxValues(0, 1)
    b:SetValue(1)
    b:SetStatusBarColor(1, 0.3, 0.2)
    b:Show()
    castShown = true
    return b
end
function ns.CastBarHide()
    if castBar then castBar:Hide() end
    castShown = false
end
function ns.CastBarShown() return castShown end

local function icon(spell)
    if not spell then return nil end
    if C_Spell and C_Spell.GetSpellTexture then
        local ok, tex = pcall(C_Spell.GetSpellTexture, spell)
        if ok then return ns.pub(tex) end
    elseif GetSpellTexture then
        return GetSpellTexture(spell)
    end
end

local function layout()
    local list = { bars = {}, emph = {} }
    local now = GetTime()
    for _, b in pairs(active) do
        local rem = b.e - now
        local group = (not b.cast and rem <= ns.db.emphasize) and "emph" or "bars"
        table.insert(list[group], b)
    end
    for group, items in pairs(list) do
        table.sort(items, function(a, c) if a.e ~= c.e then return a.e < c.e end return a.id < c.id end)
        local anchor = anchors[group]
        for i, b in ipairs(items) do
            if i <= MAX[group] then
                b:SetParent(anchor)
                b:SetScale(1)
                b:ClearAllPoints()
                b:SetPoint("TOPLEFT", anchor, "TOPLEFT", 0, -(i - 1) * (BAR_H + GAP))
                b:SetWidth(ns.db.barWidth)
                b:Show()
            else
                b:Hide()
            end
        end
    end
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
        local rem = b.e - now
        if rem > 0 then
            b:SetMinMaxValues(0, b.total)
            b:SetValue(rem)
            b.time:SetText(b.open and "" or string.format(rem < 10 and "%.1f" or "%d", rem))
            if b.cast then b:SetStatusBarColor(1, 0.3, 0.2) else b:SetStatusBarColor(0.25, 0.55, 0.95) end
        elseif now <= b.l then
            b:SetMinMaxValues(0, 1)
            b:SetValue(1)
            b:SetStatusBarColor(0.95, 0.6, 0.1)
            b.time:SetText(ns.L.anyMoment)
        else
            if b.preview then ns.BarStop(id, "elapsed")
            elseif b.cast then
                if ns.BarStop(id, "elapsed") then ns.Out(id, 0, "bar", "end", "-", "timeout") end
            end
        end
    end
    layout()
    if not any then self:Hide() end
end)

-- info: id, label, spell, e, l (GetTime-based), cast, open, preview
function ns.BarStart(info)
    local b = active[info.id]
    if not b then
        b = table.remove(pool) or newBar()
        active[info.id] = b
    end
    local now = GetTime()
    b.id, b.e, b.l, b.cast, b.open, b.preview = info.id, info.e, info.l, info.cast, info.open, info.preview
    b.total = math.max(info.e - now, 0.1)
    local label = info.label or "?"
    if info.l - info.e >= 0.5 then
        label = ns.L.rangeFmt:format(label, info.l - info.e)
    end
    b.name:SetText(label)
    local tex = icon(info.spell)
    if tex then b.icon:SetTexture(tex); b.icon:Show() else b.icon:Hide() end
    ticker:Show()
    layout()
end

-- Returns true when a bar with this id was showing.
function ns.BarStop(id, reason)
    local b = active[id]
    if not b then return false end
    active[id] = nil
    b:Hide()
    table.insert(pool, b)
    return true
end

function ns.BarsClear(reason)
    local ids = {}
    for id in pairs(active) do ids[#ids + 1] = id end
    for _, id in ipairs(ids) do
        ns.BarStop(id, reason)
        ns.Out(id, 0, "bar", "cancel", "-", reason)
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

function ns.Preview()
    if ns.enc then return end
    if not ns.db.enabled then print(ns.L.title .. ": " .. ns.L.collectBlocked); return end
    local now = GetTime()
    ns.BarStart({ id = "pv1", label = ns.L.pvBar1, e = now + 4, l = now + 4, preview = true })
    ns.BarStart({ id = "pv2", label = ns.L.pvBar2, e = now + 12, l = now + 17, preview = true })
    ns.BarStart({ id = "pv3", label = ns.L.pvBar3, e = now + 25, l = now + 25, preview = true })
    ns.BarStart({ id = "cast:pv", label = ns.L.pvCast, e = now + 3, l = now + 3, cast = true, preview = true })
    ns.Text(ns.L.pvText, 2)
    if ns.CastSound() == "off" then ns.Sound(2) end     -- the cast sound as configured; the plain sound when that is off
end

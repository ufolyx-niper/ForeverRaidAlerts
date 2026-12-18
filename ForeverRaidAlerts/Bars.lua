local _, ns = ...

local BAR_H, GAP, EMPH_H = 24, 2, 30
local LINE_H = 4        -- height of the bar itself in the "line" style; the slot keeps its own height
local ACCENT = ns.Skin.C.accent      -- the one accent colour of the 1.5.0 look (Skin.lua is loaded before this file)
local MAX = { bars = 8, emph = 3 }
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
local function texturePath()
    return TEXTURES[ns.db and ns.db.texture or "classic"] or TEXTURES.classic
end

-- "solid" (default) or "line". A missing or unknown value is "solid".
local function barStyle()
    return (ns.db and ns.db.barStyle == "line") and "line" or "solid"
end

-- Draws a bar in the saved style from the slot values the bar keeps itself (slotAnchor, slotY, slotH; set by setSlot).
-- Nothing is read back from any frame. The slot (offset and height) is the same in both styles: only the drawing differs.
--   solid: the bar fills the slot, name left and time right inside it, a 1 pixel black edge and a 2 high accent line at the bottom.
--   line:  the bar is LINE_H high at the bottom of the slot, name and time above it, the icon as high as the slot.
local function shape(b)
    local line = barStyle() == "line"
    local h = b.slotH
    b:SetHeight(line and LINE_H or h)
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

-- Only SetFont, SetStatusBarTexture and the geometry of shape() are applied here; nothing is read back from any frame.
local function styleBar(b)
    local font = ns.FontPath()
    b:SetStatusBarTexture(texturePath())
    shape(b)
    b.name:SetFont(font, 14, "OUTLINE")
    b.time:SetFont(font, 14, "OUTLINE")
    if b.shield and b.shield.text then b.shield.text:SetFont(font, 14, "OUTLINE") end
    if b.line then b.line:SetFont(font, 26, "OUTLINE") end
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

function ns.ApplyLayout()
    if not anchors.bars then
        makeAnchor("bars", 280, BAR_H)
        makeAnchor("emph", 280, BAR_H)
        makeAnchor("text", 600, 60)
        makeAnchor("brief", 300, 40)       -- fixed width, never follows barWidth
        makeAnchor("cast", 280, BAR_H)
        makeAnchor("advice", 322, 100)
        makeAnchor("aura", 302, 36)        -- debuff icon bars: fixed size, 8 icons of 36 with gaps of 2
        makeAnchor("cotank", 302, 74)      -- two rows
        ns.TextInit(anchors.text, anchors.cast)
    end
    for name, f in pairs(anchors) do
        local a = ns.db.anchors[name]
        f:SetScale(a.scale)
        f:ClearAllPoints()
        f:SetPoint("CENTER", UIParent, "CENTER", a.x / a.scale, a.y / a.scale)
        if name ~= "text" and name ~= "brief" and name ~= "aura" and name ~= "cotank" and name ~= "advice" then f:SetWidth(ns.db.barWidth) end
    end
    if castBar then castBar:SetWidth(ns.db.barWidth) end
    if castSample then castSample:SetWidth(ns.db.barWidth) end
    if ns.unlocked then paintAnchors() end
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
local function setSlot(b, anchor, y, h)
    b:SetParent(anchor)
    b:SetScale(1)
    b.slotAnchor, b.slotY, b.slotH = anchor, y, h
    shape(b)
end

-- Dedicated bar for the cast of the current target. It lives outside the timer pool and the refresh loop
-- below never touches it, because its name, icon and timer may be protected values owned by the client.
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
    refreshSamples()
    return b
end
function ns.CastBarHide()
    if castBar then castBar:Hide() end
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
    castSample:Hide()
end

-- Unlock samples of the debuff icon bars: plain frames, no container. One row of three for "aura", two for "cotank".
local auraSamples = nil
local auraSamplesFailed = false      -- one failed construction is not repeated
local AURA_SAMPLE_ICON, AURA_SAMPLE_COUNTS = 136243, { "1", "3", "12" }

-- Built in a local table and published only when complete. A failure hides whatever was made and leaves no samples.
local function ensureAuraSamples()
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
        for _, f in ipairs(auraSamples.frames) do f:Show() end
        auraSamples.label:Show()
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
        local h = (merged and i == 1) and EMPH_H or BAR_H
        setSlot(b, anchors.bars, y, h)
        b:SetWidth(ns.db.barWidth)
        y = y + h + GAP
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

local function place(b, anchor, y, h)
    setSlot(b, anchor, y, h)
    b:SetWidth(ns.db.barWidth)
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
-- group instead of being hidden. Only the normal group is cut at MAX.bars.
layout = function()
    clearList(emphList); clearList(barList)
    local now = GetTime()
    for _, b in pairs(active) do
        local rem = b.e - now
        if not b.cast and rem <= ns.db.emphasize and (not b.emphasize or rem <= b.emphasize) then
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
    local eh = separate and BAR_H or EMPH_H
    local shown = 0
    for i, b in ipairs(emphList) do
        place(b, eAnchor, (i - 1) * (eh + GAP), eh)
        shown = i
    end
    local base = (not separate and shown > 0) and shown * (EMPH_H + GAP) or 0
    for i, b in ipairs(barList) do
        if i <= MAX.bars then
            place(b, anchors.bars, base + (i - 1) * (BAR_H + GAP), BAR_H)
        else
            b:Hide()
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
        local rem = b.e - now
        if rem > 0 then
            b:SetMinMaxValues(0, b.total)
            b:SetValue(rem)
            b.time:SetText(b.open and "" or string.format(rem < 10 and "%.1f" or "%d", rem))
            if b.cast then b:SetStatusBarColor(1, 0.3, 0.2) else b:SetStatusBarColor(0.25, 0.55, 0.95) end
        elseif now <= b.l then
            b:SetMinMaxValues(0, 1)
            b:SetValue(b.windowCountdown and (b.l - now) / (b.l - b.e) or 1)
            b:SetStatusBarColor(0.95, 0.6, 0.1)
            b.time:SetText(b.windowCountdown and (ns.L.anyMoment .. " " .. math.ceil(b.l - now)) or ns.L.anyMoment)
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

-- info: id, label, spell, e, l (GetTime-based), cast, open, preview, sev (1 to 3, default 2: who wins an emphasized slot)
function ns.BarStart(info)
    local b = active[info.id]
    if not b then
        b = table.remove(pool) or newBar()
        active[info.id] = b
    end
    local now = GetTime()
    b.id, b.e, b.l, b.cast, b.open, b.preview = info.id, info.e, info.l, info.cast, info.open, info.preview
    b.owner, b.windowCountdown = info.owner, info.windowCountdown
    b.emphasize = info.emphasize
    b.sev = info.sev or 2      -- set on every start, so a frame taken from the pool or updated in place never keeps an old value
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
function ns.BarStop(id, reason, owner)
    local b = active[id]
    if not b or (owner and b.owner ~= owner) then return false end
    active[id] = nil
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
    if on then
        if not ns.db.enabled then print(ns.L.title .. ": " .. ns.L.collectBlocked); return false end
        if ns.enc then print(ns.L.title .. ": " .. ns.L.unlockBlocked); return false end
    else
        for _, f in pairs(anchors) do
            if f.moving then f:finishDrag() end      -- a drag in progress is saved first
        end
    end
    -- 1.3.8: the settings window and the unlocked state never show together; the toolbar keeps the positions as they were
    if on and ns.CancelFramePreview then ns.CancelFramePreview() end
    if on and not ns.unlocked and ns.EditBarEnter then ns.EditBarEnter() end
    ns.unlocked = on
    paintAnchors()
    if ns.BriefPreview then ns.BriefPreview(on) end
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
    if ns.TextStyle then ns.TextStyle(ns.FontPath()) end
    for _, b in ipairs(every) do styleBar(b) end
    if auraSamples then
        for _, t in ipairs(auraSamples.fonts) do pcall(t.fs.SetFont, t.fs, ns.FontPath(), t.size, "OUTLINE") end
    end
end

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
    -- voice sample: the clip of a timer sound, only when timer voice is on and the pack in use has it
    local function voiceReady()
        local pack = ns.VoiceCurrent()
        return ns.db.timerVoice ~= false and pack and ns.voiceOK and ns.voiceOK[pack] and ns.voiceOK[pack].mobsoon
    end
    if voiceReady() then
        C_Timer.After(1.5, function()
            -- the conditions are checked again when the timer fires: a pull may have started, or the switches changed
            if ns.enc or not ns.db.enabled or not voiceReady() then return end
            ns.Voice("mobsoon", 2, true)
        end)
    end
end

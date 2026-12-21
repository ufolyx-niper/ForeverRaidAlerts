local _, ns = ...
-- Encounter briefing card: static text only, three lines per role, taken from boss.brief.
-- Core.lua calls ns.BriefOnStart and ns.BriefOnEnd; this file listens to no encounter event.
-- Timers use C_Timer.After with a serial of their own, because ns.After stops working once the encounter is over.

local WIDTH, INSET = 300, 8
local ROLES = { "TANK", "HEALER", "DAMAGER" }

local serial = 0          -- bumped by every show and every hide; a timer acts only while its serial is current
local mode = nil          -- "auto", "manual" or nil
local shownBoss = nil     -- boss of the card that is showing
local lastBoss = nil      -- most recent encounter that has a briefing
local previewOn = false   -- anchors unlocked: sample lines
local card
local pools = { title = {}, sub = {}, line = {} }
local texts = {}          -- texts of the lines currently laid out (read by tests)

local FONT = { title = "GameFontNormal", sub = "GameFontNormalSmall", line = "GameFontHighlightSmall" }

local function ensureCard()
    if card then return card end
    local anchor = ns.Anchor and ns.Anchor("brief")
    if not anchor then return nil end
    card = CreateFrame("Frame", "FRA2BriefCard", anchor)
    card:SetFrameStrata("MEDIUM")
    card.bg = card:CreateTexture(nil, "BACKGROUND")
    card.bg:SetAllPoints()
    card.bg:SetColorTexture(0, 0, 0, 0.7)
    card:EnableMouse(true)
    card:SetScript("OnMouseUp", function() ns.BriefClose() end)
    card:Hide()
    return card
end

local function take(kind)
    local fs
    local pool = pools[kind]
    pool.used = (pool.used or 0) + 1
    fs = pool[pool.used]
    if not fs then
        fs = card:CreateFontString(nil, "OVERLAY", FONT[kind])
        fs:SetWidth(WIDTH - 2 * INSET)
        fs:SetJustifyH("LEFT")
        pool[pool.used] = fs
    end
    return fs
end

-- Lays the items out top to bottom. The card's lower right corner follows the last line,
-- so the background and the click area fit the text without measuring it.
local function layout(items)
    for _, pool in pairs(pools) do
        for i = 1, #pool do pool[i]:Hide() end
        pool.used = 0
    end
    for i = #texts, 1, -1 do texts[i] = nil end
    local prev
    for _, it in ipairs(items) do
        local fs = take(it.kind)
        fs:ClearAllPoints()
        if prev then
            fs:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, it.kind == "line" and -3 or -6)
        else
            fs:SetPoint("TOPLEFT", ns.Anchor("brief"), "TOPLEFT", INSET, -INSET)   -- not the card: the card is sized from the last line
        end
        fs:SetText(it.text)
        fs:Show()
        texts[#texts + 1] = it.text
        prev = fs
    end
    card:ClearAllPoints()
    card:SetPoint("TOPLEFT", ns.Anchor("brief"), "TOPLEFT", 0, 0)
    if prev then card:SetPoint("BOTTOMRIGHT", prev, "BOTTOMRIGHT", INSET, -INSET) end
end

local function content(boss)
    local items = {}
    local brief = boss.brief or {}
    items[#items + 1] = { kind = "title", text = ns.BossName(boss) }
    local role = ns.BriefRole()
    local groups = (role == "TANK" or role == "HEALER" or role == "DAMAGER") and { role } or ROLES
    for _, r in ipairs(groups) do
        if #groups > 1 then items[#items + 1] = { kind = "sub", text = ns.L["role_" .. r] } end
        for _, line in ipairs(brief[r] or {}) do
            local text = ns.LT(line)
            if text then items[#items + 1] = { kind = "line", text = text } end
        end
    end
    return items
end

local function sample()
    return {
        { kind = "title", text = ns.L.pvBrief },
        { kind = "line", text = ns.L.pvBrief1 },
        { kind = "line", text = ns.L.pvBrief2 },
        { kind = "line", text = ns.L.pvBrief3 },
    }
end

local function render()
    if not ensureCard() then return end
    if previewOn then
        layout(sample())
        card:EnableMouse(false)      -- the anchor underneath takes the drag
        card:Show()
    elseif mode and shownBoss then
        layout(content(shownBoss))
        card:EnableMouse(true)
        card:Show()
    else
        card:Hide()
    end
    if ns.RaidListRefresh then ns.RaidListRefresh("brief") end
end

local function hide()
    serial = serial + 1
    mode, shownBoss = nil, nil
    render()
end

local function show(boss, how, seconds)
    serial = serial + 1
    mode, shownBoss = how, boss
    render()
    if seconds then
        local mine = serial
        C_Timer.After(seconds, function()
            if serial == mine then hide() end
        end)
    end
end

-- Precondition of the automatic display (after a wipe). A pull shows nothing.
local function eligible(boss)
    return ns.db ~= nil and ns.db.enabled == true and ns.db.briefWipe == true and boss ~= nil and boss.brief ~= nil
end

function ns.BriefRole() return ns.Role() end

-- A pull closes every card and voids its timer, and remembers the boss for /fra brief. It shows nothing.
function ns.BriefOnStart(boss)
    hide()
    if boss and boss.brief then lastBoss = boss end
end

-- A clear wipe shows the card until it is clicked or the next pull starts.
function ns.BriefOnEnd(boss, reason, success)
    if boss and boss.brief then lastBoss = boss end
    if not eligible(boss) then return end
    if reason ~= "encounter_end" then return end
    success = ns.pub(success)
    if type(success) ~= "number" or success ~= 0 then return end   -- only a clear wipe; unreadable or a kill shows nothing
    show(boss, "auto", nil)
end

-- /fra brief: the latest encounter that has a briefing, until the card is clicked.
-- With a boss (the settings window): the card of that encounter. lastBoss stays as it is.
function ns.BriefManual(boss)
    if not ns.db.enabled then print(ns.L.title .. ": " .. ns.L.collectBlocked); return false end
    local target = lastBoss
    if boss ~= nil then
        if type(boss) ~= "table" or not boss.brief then return false end
        target = boss
    elseif not lastBoss then
        print(ns.L.title .. "：" .. ns.L.briefNone)
        return false
    end
    -- the unlock sample would sit in front of the card; lock first so the card is what appears
    if boss ~= nil and ns.unlocked then ns.SetUnlocked(false) end
    show(target, "manual", nil)
    return true
end

function ns.BriefClose() hide() end

-- The master switch went off (collect-only): every card goes, the unlock sample too.
function ns.BriefMasterOff()
    previewOn = false
    hide()
end

-- Role or language changed while a card is showing: draw it again.
function ns.BriefRefresh() render() end

function ns.BriefPreview(on)
    previewOn = (on and ns.db.enabled) and true or false
    render()
end

-- State for tests and diagnostics.
function ns.BriefState()
    return { shown = card ~= nil and card:IsShown() or false, mode = mode, boss = shownBoss, texts = texts, preview = previewOn }
end
function ns.BriefCard() return card end

ns.On("PLAYER_ENTERING_WORLD", function() hide() end)

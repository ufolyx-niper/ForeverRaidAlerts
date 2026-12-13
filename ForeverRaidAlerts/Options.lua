local ADDON, ns = ...

local win, logWin
local refreshers = {}
local suppressLock = false     -- the settings window is hidden because the positions were unlocked: no lock follows

local function button(parent, text, w, fn)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(w or 120, 22)
    b:SetText(text)
    b:SetScript("OnClick", fn)
    return b
end

-- Check box with a text to its right. lw is the width of the text (it wraps inside it). 1.4.0: the text is part of the click
-- area: the hit rectangle reaches lw + 2 to the right (the width of the text we set ourselves when lw is not given). A box without
-- text keeps its own 24 x 24 area.
local function check(parent, text, get, set, lw)
    local c = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    c:SetSize(24, 24)
    c.label = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    c.label:SetPoint("LEFT", c, "RIGHT", 2, 0)
    if lw then c.label:SetWidth(lw); c.label:SetJustifyH("LEFT") end
    c.label:SetText(text or "")
    if text and text ~= "" then
        local w = lw or c.label:GetStringWidth()
        if type(w) == "number" then c:SetHitRectInsets(0, -(w + 2), 0, 0) end
    end
    c:SetScript("OnClick", function(self) set(self:GetChecked() and true or false); ns.OptionsRefresh() end)
    table.insert(refreshers, function() c:SetChecked(get() and true or false) end)
    return c
end

local function header(parent, text, w)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    if w then fs:SetWidth(w); fs:SetJustifyH("LEFT") end
    fs:SetText(text)
    return fs
end

local function label(parent, text, w)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    if w then fs:SetWidth(w) end
    fs:SetText(text or "")
    fs:SetJustifyH("LEFT")
    return fs
end

-- One line label for a status: longer text is cut and the whole text shows in a tooltip.
local function statusLabel(parent, w)
    local fs = label(parent, "", w)
    pcall(fs.SetWordWrap, fs, false)
    pcall(fs.SetMaxLines, fs, 1)
    local tip = CreateFrame("Frame", nil, parent)
    tip:SetSize(w, 20)
    tip:SetPoint("LEFT", fs, "LEFT", 0, 0)
    tip:EnableMouse(true)
    tip:SetScript("OnEnter", function(self)
        local text = fs:GetText()
        if GameTooltip and text and text ~= "" then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(text, 1, 1, 1, 1, true)
            GameTooltip:Show()
        end
    end)
    tip:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    fs.tip = tip
    return fs
end

-- label  [-] value [+]   (the controls start cx units from the left edge of the row)
local function stepper(parent, text, get, set, step, lo, hi, fmt, cx)
    cx = cx or 330
    local row = CreateFrame("Frame", nil, parent)
    row:SetSize(520, 24)
    local l = label(row, text, cx - 8); l:SetPoint("LEFT", row, "LEFT", 0, 0)
    local value = label(row, "")
    local function apply(d)
        local v = math.max(lo, math.min(hi, get() + d))
        v = math.floor(v / step + 0.5) * step
        set(v); ns.OptionsRefresh()
    end
    local minus = button(row, "-", 24, function() apply(-step) end)
    local plus = button(row, "+", 24, function() apply(step) end)
    minus:SetPoint("LEFT", row, "LEFT", cx, 0)
    value:SetPoint("LEFT", minus, "RIGHT", 8, 0)
    value:SetWidth(44); value:SetJustifyH("CENTER")
    plus:SetPoint("LEFT", value, "RIGHT", 8, 0)
    table.insert(refreshers, function() value:SetText(string.format(fmt or "%g", get())) end)
    row.minus, row.plus, row.value = minus, plus, value
    return row
end

-- label  [button that steps through the values]. Returns the row and the button.
local function cycle(parent, text, values, get, set, show, w)
    local row = CreateFrame("Frame", nil, parent)
    row:SetSize(520, 28)
    local l = label(row, text, 320); l:SetPoint("LEFT", row, "LEFT", 0, 0)
    local bt = button(row, "", w or 170, function()
        local list = values()
        local i = 0
        for k, v in ipairs(list) do if v == get() then i = k end end
        set(list[i % #list + 1]); ns.OptionsRefresh()
    end)
    bt:SetPoint("LEFT", row, "LEFT", 330, 0)
    table.insert(refreshers, function() bt:SetText(show(get())) end)
    return row, bt
end

-- Number of characters of a UTF-8 text (about, for the height of a wrapped line block).
local function nchars(str) return (select(2, str:gsub("[^\128-\191]", ""))) end

-- 1.4.0: the line under the role selector says which role is in effect. It only reads ns.Role(): nothing is recorded and no
-- role filter runs from here.
local function roleNowText()
    local role = ns.Role()
    if role == "TANK" or role == "HEALER" or role == "DAMAGER" then
        local set = ns.db.role
        local manual = set == "TANK" or set == "HEALER" or set == "DAMAGER"
        return (manual and ns.L.roleNowManual or ns.L.roleNowGroup):format(ns.L["role_" .. role])
    end
    return ns.L.roleNowNone
end

-- 1.4.0: the button asks for a confirmation; nothing is reset until the dialog is accepted. When the client cannot show the
-- dialog nothing is reset either and one line says so.
local function resetAllClick()
    local shown = false
    if type(StaticPopupDialogs) == "table" and StaticPopupDialogs.FRA2_RESET_ALL and type(StaticPopup_Show) == "function" then
        local ok, r = pcall(StaticPopup_Show, "FRA2_RESET_ALL")
        shown = ok and r ~= nil
    end
    if not shown then print(ns.L.title .. ": " .. ns.L.resetAllNoDialog) end
end

function ns.OptionsRefresh()
    if not win then return end
    for i = 1, #refreshers do refreshers[i]() end
end

local function showLog()
    if not logWin then
        logWin = CreateFrame("Frame", "FRA2LogWindow", UIParent, "BackdropTemplate")
        logWin:SetSize(700, 460)
        logWin:SetPoint("CENTER")
        logWin:SetFrameStrata("DIALOG")
        logWin:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
        logWin:SetBackdropColor(0, 0, 0, 0.92)
        logWin:EnableMouse(true)
        local t = header(logWin, ns.L.logTitle); t:SetPoint("TOPLEFT", 12, -10)
        local close = CreateFrame("Button", nil, logWin, "UIPanelCloseButton"); close:SetSize(32, 32); close:SetPoint("TOPRIGHT", 0, 0)
        local sc = CreateFrame("ScrollFrame", nil, logWin, "UIPanelScrollFrameTemplate")
        sc:SetPoint("TOPLEFT", 12, -32); sc:SetPoint("BOTTOMRIGHT", -30, 12)
        local eb = CreateFrame("EditBox", nil, sc)
        eb:SetMultiLine(true); eb:SetAutoFocus(false); eb:SetFontObject(ChatFontNormal); eb:SetWidth(640)
        eb:SetScript("OnEscapePressed", function() logWin:Hide() end)
        sc:SetScrollChild(eb)
        logWin.eb = eb
    end
    local s = ns.LastSession()
    logWin.eb:SetText(s and ns.SessionText(s) or ns.L.noLog)
    logWin:Show()
    logWin.eb:SetFocus()
    logWin.eb:HighlightText()
end
ns.ShowLog = showLog

-- 1.3.8: position edit toolbar. It shows exactly while ns.unlocked is true (ns.SetUnlocked calls ns.EditBarRefresh) and is not saved
-- or registered as a special frame. edit.snap is a copy of db.anchors taken when the unlock began, edit.fromWindow says the
-- settings window was open then. Both are dropped at every lock, whichever way it came.
local bar, edit = nil, { snap = nil, fromWindow = false }

local function reopenAfterEdit()
    ns.OpenOptions()
    if ns.optWidgets and ns.optWidgets.showPage then ns.optWidgets.showPage("look") end
end

-- Called by ns.SetUnlocked(true) once the unlock is allowed, before ns.unlocked changes.
function ns.EditBarEnter()
    edit.snap = ns.copy(ns.db.anchors)
    edit.fromWindow = false
    if win and win:IsShown() then
        edit.fromWindow = true
        suppressLock = true
        win:Hide()
        suppressLock = false
    end
end

local function editDone()
    local back = edit.fromWindow and not ns.enc
    ns.SetUnlocked(false)
    if back then reopenAfterEdit() end
end

local function editCancel()
    if edit.snap then
        for name, a in pairs(edit.snap) do ns.db.anchors[name] = ns.copy(a) end
    end
    editDone()
end

local function editReset()
    for name, a in pairs(ns.defaults.anchors) do ns.db.anchors[name] = ns.copy(a) end    -- positions and scale only
    ns.ApplyLayout()
    ns.OptionsRefresh()
end

local function buildBar()
    bar = CreateFrame("Frame", "FRA2EditBar", UIParent, "BackdropTemplate")
    bar:SetSize(420, 56)
    bar:SetPoint("TOP", UIParent, "TOP", 0, -60)
    bar:SetFrameStrata("HIGH")
    bar:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    bar:SetBackdropColor(0.05, 0.05, 0.07, 0.95)
    bar:EnableMouse(true); bar:SetMovable(true); bar:RegisterForDrag("LeftButton")
    -- the position is not kept: the client must not save it in its layout cache (StartMoving marks a frame as user placed)
    bar:SetScript("OnDragStart", bar.StartMoving)
    bar:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        if self.SetUserPlaced then self:SetUserPlaced(false) end
    end)
    bar.hint = label(bar, ns.L.editHint, 400)
    bar.hint:SetPoint("TOPLEFT", bar, "TOPLEFT", 10, -8)
    bar.done = button(bar, ns.L.editDone, 90, editDone)
    bar.done:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", 10, 8)
    bar.cancel = button(bar, ns.L.editCancel, 90, editCancel)
    bar.cancel:SetPoint("LEFT", bar.done, "RIGHT", 8, 0)
    bar.reset = button(bar, ns.L.editReset, 150, editReset)
    bar.reset:SetPoint("LEFT", bar.cancel, "RIGHT", 8, 0)
    ns.editBar = bar
end

function ns.EditBarRefresh()
    if ns.unlocked then
        if not bar then buildBar() end
        bar:Show()
    else
        if bar then bar:Hide() end
        edit.snap, edit.fromWindow = nil, false
    end
end

local PAGES = { "home", "boss", "look", "sound", "data" }
local PAGE_KEY = { home = "pageHome", boss = "pageBoss", look = "pageLook", sound = "pageSound", data = "pageData" }
local ANCHORS = { "text", "bars", "cast", "brief", "aura", "cotank" }     -- "emph" follows "bars" while it has its own group

-- Mechanism rows of one encounter: each mechanism followed by its followers, then the spells.
local parentOf = {}
local function expand(b)
    local list = {}
    for _, m in ipairs(b.mechs or {}) do
        list[#list + 1] = m
        for _, f in ipairs(m.follow or {}) do list[#list + 1] = f; parentOf[f] = m end
    end
    for _, m in ipairs(b.spells or {}) do list[#list + 1] = m end
    return list
end

-- Grey line under a mechanism row: how far the data covers the fight (generated from the data).
function ns.CoverText(m)
    local parent = parentOf[m]
    if parent then return ns.L.coverFollow:format(ns.SpellName(parent)) end
    if m.kind == "list" then return ns.L.coverList:format(#(m.times or {})) end
    if m.kind == "cycle" then return ns.L.coverCycle end
    if m.kind == "event" then return ns.L.coverEvent end
    if m.on then return ns.L.coverSpell end         -- dungeon spell entries
    return ""
end

-- Text of the audition result from the three return values of ns.Voice. ns.Voice only knows whether the client accepted a play
-- request, not whether anything was heard; trace is "<voice attempt>/<built-in attempt>" and "missing" covers both a pack that
-- is not on the checked list and a clip the list does not have.
function ns.AuditionResult(res, why, trace)
    local voiceTrace = type(trace) == "string" and trace:match("^([^/]*)/") or nil
    local k
    if res == "voice" then k = "voice"
    elseif res == "voice_fallback" and voiceTrace == "missing" then k = "missing"
    elseif res == "voice_fallback" and voiceTrace == "refused" then k = "refused"
    elseif res == "play" and why == "nopack" then k = "nopack"
    elseif res == "play" and why == "muted" then k = "muted"
    elseif res == "failed" then k = "failed" end
    if k then return ns.L["audRes_" .. k] end
    return tostring(res)
end

local function build()
    win = CreateFrame("Frame", "FRA2Options", UIParent, "BackdropTemplate")
    win:SetSize(760, 520)
    win:SetPoint("CENTER")
    win:SetFrameStrata("HIGH")
    win:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    win:SetBackdropColor(0.05, 0.05, 0.07, 0.95)
    win:EnableMouse(true); win:SetMovable(true); win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving); win:SetScript("OnDragStop", win.StopMovingOrSizing)
    win:SetScript("OnHide", function() if ns.unlocked and not suppressLock then ns.SetUnlocked(false) end end)
    if UISpecialFrames then
        local have = false
        for _, n in ipairs(UISpecialFrames) do if n == "FRA2Options" then have = true end end
        if not have then table.insert(UISpecialFrames, "FRA2Options") end
    end
    local title = header(win, ns.L.title .. "  " .. ns.version); title:SetPoint("TOPLEFT", 14, -12)
    local close = CreateFrame("Button", nil, win, "UIPanelCloseButton"); close:SetSize(32, 32); close:SetPoint("TOPRIGHT", 0, 0)
    local divider = win:CreateTexture(nil, "ARTWORK")
    divider:SetColorTexture(1, 1, 1, 0.15)
    divider:SetSize(1, 460)
    divider:SetPoint("TOPLEFT", win, "TOPLEFT", 160, -40)

    -- 1.4.0: the confirmation for "Reset everything". Without a dialog table nothing is registered and the button says so.
    if type(StaticPopupDialogs) == "table" then
        StaticPopupDialogs.FRA2_RESET_ALL = {
            text = ns.L.resetAllConfirm,
            button1 = ns.L.resetAllDo,
            button2 = ns.L.resetAllCancel,
            OnAccept = function() ns.ResetAll() end,
            timeout = 0,
            whileDead = true,
            hideOnEscape = true,
            preferredIndex = 3,
        }
    end

    ns.optPages, ns.optPageFrames, ns.optWidgets = {}, {}, {}
    local W = ns.optWidgets
    W.check = check          -- 1.4.0: for the test of the check box without a given text width
    local pages = {}

    -- A page: its own scroll frame and a content frame. Items are laid out top to bottom; an item
    -- with a visible() function is shown only while that returns true, and the rest closes the gap.
    -- plain: the page frame is a plain Frame that does not scroll (1.4.0, the encounters page has two scroll frames of its own); it
    -- is its own content and lays out nothing.
    local function newPage(key, plain)
        local sf, c
        if plain then
            sf = CreateFrame("Frame", nil, win)
            sf:SetSize(540, 466)
            sf:SetPoint("TOPLEFT", win, "TOPLEFT", 170, -40)
            c = sf
        else
            sf = CreateFrame("ScrollFrame", nil, win, "UIPanelScrollFrameTemplate")
            sf:SetSize(540, 466)
            sf:SetPoint("TOPLEFT", win, "TOPLEFT", 170, -40)
            c = CreateFrame("Frame", nil, sf)
            c:SetSize(530, 400)
            sf:SetScrollChild(c)
        end
        sf:Hide()
        local pg = { key = key, frame = sf, content = c, items = {} }
        function pg.add(obj, x, h, vis)
            pg.items[#pg.items + 1] = { obj = obj, x = x or 0, h = h or 26, vis = vis }
            return obj
        end
        function pg.layout()
            if plain then return end
            local y = -4
            for _, it in ipairs(pg.items) do
                if it.vis == nil or it.vis() then
                    it.obj:ClearAllPoints()
                    it.obj:SetPoint("TOPLEFT", c, "TOPLEFT", it.x, y)
                    it.obj:Show()
                    it.y = y          -- 1.4.0: kept so that a test can check that the items do not overlap
                    y = y - it.h
                else
                    it.obj:Hide()
                    it.y = nil
                end
            end
            c:SetHeight(-y + 16)
        end
        pages[key] = pg
        ns.optPageFrames[key] = sf
        return pg
    end

    local function showPage(key)
        if not pages[key] then key = "home" end
        ns.db.ui.page = key
        for k, p in pairs(pages) do
            if k == key then
                p.frame:Show()
                if p.frame.SetVerticalScroll then p.frame:SetVerticalScroll(0) end      -- the encounters page is a plain Frame
            else
                p.frame:Hide()
            end
        end
        for k, b in pairs(ns.optPages) do
            b.selected = (k == key)
            if k == key then b:LockHighlight() else b:UnlockHighlight() end
        end
    end
    W.showPage = showPage

    for i, key in ipairs(PAGES) do
        local b = button(win, ns.L[PAGE_KEY[key]], 140, function() showPage(key) end)
        b:SetSize(140, 30)
        b:SetNormalFontObject(GameFontNormalSmall)
        b:SetHighlightFontObject(GameFontHighlightSmall)
        b:SetPoint("TOPLEFT", win, "TOPLEFT", 10, -44 - (i - 1) * 36)
        ns.optPages[key] = b
    end

    ------------------------------------------------------------------ overview
    do
        local pg = newPage("home")
        local c = pg.content
        -- the sentence is long: height from the number of characters (about 40 per line in Chinese, 75 in English)
        local _, nch = ns.L.statusLine:gsub("[^\128-\191]", "")
        W.statusLineHeight = math.max(56, 16 * math.ceil(nch / (ns.L == ns.locales.zhCN and 40 or 75)) + 8)
        W.statusLine = pg.add(label(c, ns.L.statusLine, 520), 4, W.statusLineHeight)
        W.statusLine:SetTextColor(1, 0.82, 0.2)
        W.testNote = pg.add(label(c, ns.L.testNote:format(ns.version), 520), 4, 24)
        W.enabled = pg.add(check(c, ns.L.enabled, function() return ns.db.enabled end, function(v)
            ns.RecCfg("enabled", v)
            local was = ns.db.enabled
            ns.db.enabled = v
            if not v then ns.MasterOff() end
            if v and not was and ns.enc and ns.enc.boss and ns.TimelineResume then ns.TimelineResume() end     -- 1.3.8
            ns.AuraRefresh("toggle")
            ns.AuraBarRefresh("toggle")
        end, 470), 4, 38)
        W.collectFile = pg.add(label(c, ns.L.collectFile, 500), 28, 44)
        local row, bt = cycle(c, ns.L.role, function() return { "auto", "TANK", "HEALER", "DAMAGER" } end,
            function() return ns.db.role end,
            function(v) ns.RecCfg("roleSet", v); ns.db.role = v; if ns.BriefRefresh then ns.BriefRefresh() end; ns.AuraRefresh("role"); ns.AuraBarRefresh("role") end,
            function(v) return ns.L["role_" .. tostring(v)] or v end)
        pg.add(row, 4, 34)
        ns.optRole = bt
        W.role = bt
        -- 1.4.0: the role in effect. The height is for the longest of the three texts in this language (about 40 characters a line
        -- in Chinese, 75 in English, 16 per line, as for the status line above).
        local rn = 0
        for _, t in ipairs({ ns.L.roleNowNone, ns.L.roleNowManual:format(ns.L.role_DAMAGER), ns.L.roleNowGroup:format(ns.L.role_DAMAGER) }) do
            rn = math.max(rn, nchars(t))
        end
        W.roleNowHeight = 16 * math.ceil(rn / (ns.L == ns.locales.zhCN and 40 or 75)) + 8
        W.roleNow = pg.add(label(c, "", 520), 4, W.roleNowHeight)
        table.insert(refreshers, function() W.roleNow:SetText(roleNowText()) end)
        W.dbm = pg.add(check(c, ns.L.dbmNotice, function() return ns.db.dbmNotice end, function(v) ns.db.dbmNotice = v end, 470), 4, 34)
        local brow = CreateFrame("Frame", nil, c)
        brow:SetSize(520, 26)
        W.preview = button(brow, ns.L.preview, 120, function() ns.Preview() end)
        W.preview:SetPoint("LEFT", brow, "LEFT", 0, 0)
        W.resetAll = button(brow, ns.L.resetAll, 150, resetAllClick)
        W.resetAll:SetPoint("LEFT", W.preview, "RIGHT", 8, 0)
        pg.add(brow, 4, 34)
        W.homeItems = pg.items
        table.insert(refreshers, pg.layout)
    end

    ------------------------------------------------------------------ encounters
    -- 1.4.0: two scroll frames side by side under a page that does not scroll: the encounter buttons on the left (160 wide, its
    -- scroll bar takes 22 more) and the mechanism rows of the selected encounter on the right (320 wide, scroll bar 22), 524 of
    -- the 530 the page offers. Selecting an encounter scrolls only the right one back to the top.
    do
        local pg = newPage("boss", true)
        local page = pg.frame
        local LEFT_W, RIGHT_W, BAR_W = 160, 320, 22
        local COL_TOP = -32                      -- under the check box of the briefing card
        local VIEW_H = 466 + COL_TOP             -- visible height of both columns
        local BTN_W, BTN_H = 150, 22
        local CX = { 160, 212, 264 }             -- the three switches of a row, 24 wide each (right edge 288)
        local TOP = -4
        local sel
        W.briefWipe = check(page, ns.L.briefWipe, function() return ns.db.briefWipe == true end,
            function(v) ns.db.briefWipe = v end, 470)
        W.briefWipe:SetPoint("TOPLEFT", page, "TOPLEFT", 4, -4)

        local left = CreateFrame("ScrollFrame", nil, page, "UIPanelScrollFrameTemplate")
        left:SetSize(LEFT_W, VIEW_H)
        left:SetPoint("TOPLEFT", page, "TOPLEFT", 0, COL_TOP)
        local lc = CreateFrame("Frame", nil, left)
        lc:SetSize(LEFT_W, VIEW_H)
        left:SetScrollChild(lc)
        local right = CreateFrame("ScrollFrame", nil, page, "UIPanelScrollFrameTemplate")
        right:SetSize(RIGHT_W, VIEW_H)
        right:SetPoint("TOPLEFT", page, "TOPLEFT", LEFT_W + BAR_W, COL_TOP)
        local rc = CreateFrame("Frame", nil, right)
        rc:SetSize(RIGHT_W, VIEW_H)
        right:SetScrollChild(rc)
        W.bossLeft, W.bossRight, W.bossLeftContent, W.bossRightContent = left, right, lc, rc
        W.bossViewHeight = VIEW_H

        local listed, hy, de, on, dg = {}, {}, {}, {}, {}
        for id, b in pairs(ns.bosses) do
            if not b.hidden and not b.shared then
                listed[id] = b
                if b.dungeon then dg[#dg + 1] = id
                elseif b.map == 3052 then de[#de + 1] = id
                elseif b.map == 249 then on[#on + 1] = id
                else hy[#hy + 1] = id end        -- a raid encounter on any other map stays in the Hyjal group
            end
        end
        table.sort(hy); table.sort(de); table.sort(on); table.sort(dg)
        W.bossIds = { hyjal = hy, deeps = de, onyxia = on, dungeon = dg }
        W.bossButtons = {}
        W.bossHeaders = {}
        W.bossButtonTops = {}        -- distance of the top of each button from the top of the left content (known when it is made)
        W.bossButtonHeight = BTN_H

        local selectBoss
        local firstId
        local y = TOP
        local function group(key, text, ids, hh)
            local h = header(lc, text, BTN_W); h:SetPoint("TOPLEFT", lc, "TOPLEFT", 4, y)
            W.bossHeaders[key] = h
            y = y - hh
            for _, id in ipairs(ids) do
                local btn = button(lc, ns.BossName(listed[id]), BTN_W, function() selectBoss(id) end)
                btn:SetPoint("TOPLEFT", lc, "TOPLEFT", 4, y)
                W.bossButtons[id] = btn
                W.bossButtonTops[id] = -y
                firstId = firstId or id
                y = y - 24
            end
        end
        group("hyjal", ns.L.zoneHyjal, hy, 22)
        y = y - 8
        group("deeps", ns.L.zoneDeeps, de, 22)
        y = y - 8
        group("onyxia", ns.L.zoneOnyxia, on, 22)
        y = y - 8
        group("dungeon", ns.L.dungeons, dg, 36)
        local leftH = -y + 16
        lc:SetHeight(leftH)
        W.bossLeftHeight = leftH

        -- right column: encounter name, briefing card button, column heads, mechanism rows (a pool, bound on selection)
        W.bossTitle = header(rc, "", 300); W.bossTitle:SetPoint("TOPLEFT", rc, "TOPLEFT", 4, TOP)
        W.showBrief = button(rc, ns.L.showBrief, 160, function() if sel and sel.brief then ns.BriefManual(sel) end end)
        W.showBrief:SetPoint("TOPLEFT", rc, "TOPLEFT", 4, TOP - 24)
        W.colHeads = {}
        for i, key in ipairs({ "colBar", "colText", "colSound" }) do
            local h = label(rc, ns.L[key], 52); h:SetPoint("TOPLEFT", rc, "TOPLEFT", CX[i], TOP - 56)
            W.colHeads[i] = h
        end
        W.noMechs = label(rc, ns.L.noMechs, 300); W.noMechs:SetPoint("TOPLEFT", rc, "TOPLEFT", 4, TOP - 80)
        local most = 0
        for _, b in pairs(listed) do most = math.max(most, #expand(b)) end
        W.mechRows = {}
        W.rowTops = {}               -- distance of the top of each row from the top of the right content; a row is 34 high
        W.rowHeight = 34
        for i = 1, most do
            local ry = TOP - 76 - (i - 1) * 34
            W.rowTops[i] = -ry
            local row = {}
            row.label = label(rc, "", 150); row.label:SetPoint("TOPLEFT", rc, "TOPLEFT", 4, ry - 2)
            row.cover = rc:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
            row.cover:SetWidth(150); row.cover:SetJustifyH("LEFT")
            row.cover:SetPoint("TOPLEFT", rc, "TOPLEFT", 4, ry - 16)
            row.cover:Hide()
            for k, chan in ipairs({ "bar", "text", "sound" }) do
                row[chan] = check(rc, nil, function()
                    return row.b ~= nil and ns.MechOn(row.b, row.m, chan)
                end, function(v)
                    local b, m = row.b, row.m
                    if not b then return end
                    ns.SetMech(b, m, chan, v)
                    if chan == "bar" and not v then
                        if ns.BarStop(m.key, "switched_off") then ns.Out(m.key, 0, "bar", "cancel", "-", "switched_off") end
                        if ns.BarsStopPrefix("cast:" .. m.key .. ":", "switched_off") > 0 then ns.Out(m.key, 0, "bar", "cancel", "-", "switched_off") end
                    end
                    for _, other in pairs(ns.bosses) do
                        if other.shared == b.id then ns.SetMech(other, m, chan, v) end
                    end
                end)
                row[chan]:SetPoint("TOPLEFT", rc, "TOPLEFT", CX[k], ry)
                row[chan]:Hide()
            end
            row.label:Hide()
            W.mechRows[i] = row
        end

        selectBoss = function(id)
            local b = listed[id]
            if not b then return false end
            sel = b
            ns.db.ui.boss = id
            for bid, btn in pairs(W.bossButtons) do
                btn.selected = (bid == id)
                if bid == id then btn:LockHighlight() else btn:UnlockHighlight() end
            end
            W.bossTitle:SetText(ns.BossName(b))
            if b.brief then W.showBrief:Show() else W.showBrief:Hide() end
            local list = expand(b)
            for i, row in ipairs(W.mechRows) do
                local m = list[i]
                row.b, row.m = m and b or nil, m
                if m then
                    row.label:SetText(ns.SpellName(m)); row.label:Show()
                    row.cover:SetText(ns.CoverText(m)); row.cover:Show()
                    for _, chan in ipairs({ "bar", "text", "sound" }) do
                        if b.dungeon and chan == "bar" and m.on ~= "START" then row[chan]:Hide() else row[chan]:Show() end
                    end
                else
                    row.label:Hide(); row.cover:Hide()
                    for _, chan in ipairs({ "bar", "text", "sound" }) do row[chan]:Hide() end
                end
            end
            for _, h in ipairs(W.colHeads) do if #list > 0 then h:Show() else h:Hide() end end
            if #list > 0 then W.noMechs:Hide() else W.noMechs:Show() end
            W.rightHeight = math.max(110, 80 + #list * 34) + 16
            rc:SetHeight(W.rightHeight)
            right:SetVerticalScroll(0)      -- the mechanism rows start at the top of the right column; the left column keeps its place
            ns.OptionsRefresh()
            return true
        end
        W.selectBoss = selectBoss
        -- Brings the button of an encounter into the left column: nothing when it is fully inside already, otherwise the smallest
        -- move that makes it fully visible. The first button goes to the top so that the heading above it shows too. Only
        -- ns.OpenOptions calls this; clicking a button or changing the page never moves the left column. The top of each button
        -- is a number kept when it was made, only the current scroll value is read from our own scroll frame.
        W.revealBoss = function(id)
            local top = W.bossButtonTops[id]
            if not top then return false end
            local target
            if id == firstId then
                target = 0
            else
                local cur = left:GetVerticalScroll()
                local bottom = top + BTN_H
                if top < cur then target = top
                elseif bottom > cur + VIEW_H then target = bottom - VIEW_H
                else return true end
            end
            target = math.max(0, math.min(math.max(0, leftH - VIEW_H), target))
            left:SetVerticalScroll(target)
            return true
        end
        -- which encounter is selected when the window opens
        W.pickBoss = function()
            local e = ns.enc and ns.enc.boss
            if e and listed[e.id] then return e.id end
            local saved = ns.db.ui.boss
            if saved and listed[saved] then return saved end
            return hy[1] or dg[1]
        end
        W.selectedBoss = function() return sel end
    end

    ------------------------------------------------------------------ appearance and positions
    do
        local pg = newPage("look")
        local c = pg.content
        local brow = CreateFrame("Frame", nil, c)
        brow:SetSize(520, 26)
        W.unlock = button(brow, ns.L.unlock, 170, function()
            ns.SetUnlocked(not ns.unlocked)
            ns.OptionsRefresh()
        end)
        W.unlock:SetPoint("LEFT", brow, "LEFT", 0, 0)
        table.insert(refreshers, function() W.unlock:SetText(ns.unlocked and ns.L.lock or ns.L.unlock) end)
        W.resetPage = button(brow, ns.L.resetPage, 200, function()
            local d = ns.defaults
            ns.RecCfg("lead", d.lead)           -- the only setting of this page that the recording lists
            for name, a in pairs(d.anchors) do ns.db.anchors[name] = ns.copy(a) end
            for _, k in ipairs({ "barWidth", "emphSeparate", "snap", "font", "texture", "emphasize", "lead" }) do
                ns.db[k] = d[k]
            end
            ns.db.auraBar = ns.copy(d.auraBar)     -- a nested table, so the loop above does not cover it
            ns.ApplyLayout(); ns.ApplyStyle(); ns.AuraBarRefresh("reset"); ns.OptionsRefresh()
        end)
        W.resetPage:SetPoint("LEFT", W.unlock, "RIGHT", 8, 0)
        pg.add(brow, 4, 36)

        pg.add(header(c, ns.L.secBlocks), 4, 24)
        W.anchorRows = {}
        local function anchorRow(name, vis)
            local row = stepper(c, ns.L["anchor_" .. name] .. " " .. ns.L.scale,
                function() return ns.db.anchors[name].scale end,
                function(v) ns.db.anchors[name].scale = v; ns.ApplyLayout() end, 0.1, 0.6, 2.0, "%.1f", 170)
            row.center = button(row, ns.L.center, 140, function() ns.CenterAnchor(name); ns.OptionsRefresh() end)
            row.center:SetPoint("LEFT", row.plus, "RIGHT", 10, 0)
            row.reset = button(row, ns.L.reset, 80, function() ns.ResetAnchor(name); ns.OptionsRefresh() end)
            row.reset:SetPoint("LEFT", row.center, "RIGHT", 6, 0)
            W.anchorRows[name] = row
            pg.add(row, 4, 28, vis)
        end
        for _, name in ipairs(ANCHORS) do
            anchorRow(name)
            if name == "bars" then anchorRow("emph", function() return ns.db.emphSeparate == true end) end
        end
        W.snap = pg.add(check(c, ns.L.snap, function() return ns.db.snap end, function(v) ns.db.snap = v end, 470), 4, 28)
        W.emphSeparate = pg.add(check(c, ns.L.emphSeparate, function() return ns.db.emphSeparate end,
            function(v) ns.db.emphSeparate = v; ns.ApplyLayout() end, 470), 4, 34)

        pg.add(header(c, ns.L.secAuraBar), 4, 24)
        local function barCheck(key, text, row, cb)
            local box = check(c, text, function() return ns.db.auraBar[key] ~= false end, function(v)
                ns.db.auraBar[key] = v
                ns.AuraBarRefresh("toggle")
            end, row and 330 or 470)
            if row then
                local st = statusLabel(box, 160); st:SetPoint("LEFT", box, "LEFT", 366, 0)
                table.insert(refreshers, function() st:SetText(ns.L["ab_" .. ns.AuraBarStatus(row)] or ns.AuraBarStatus(row)) end)
                W[cb .. "Status"] = st
            end
            W[cb] = box
            return box
        end
        pg.add(barCheck("self", ns.L.auraBarSelf, "self", "auraBarSelf"), 4, 28)
        pg.add(barCheck("cotank", ns.L.auraBarCotank, "cotank", "auraBarCotank"), 4, 28)
        pg.add(barCheck("bossOnly", ns.L.auraBarBossOnly, nil, "auraBarBossOnly"), 4, 46)
        W.auraBarNote = pg.add(label(c, ns.L.auraBarNote, 500), 24, 44)

        pg.add(header(c, ns.L.secStyle), 4, 24)
        local row, bt = cycle(c, ns.L.font, function() return { "standard", "name", "damage" } end,
            function() return ns.db.font end, function(v) ns.db.font = v; ns.ApplyStyle() end,
            function(v) return ns.L["font_" .. tostring(v)] or ns.L.font_standard end)
        pg.add(row, 4, 32); W.font = bt
        row, bt = cycle(c, ns.L.texture, function() return { "classic", "flat", "smooth" } end,
            function() return ns.db.texture end, function(v) ns.db.texture = v; ns.ApplyStyle() end,
            function(v) return ns.L["texture_" .. tostring(v)] or ns.L.texture_classic end)
        pg.add(row, 4, 36); W.texture = bt

        pg.add(header(c, ns.L.secTiming), 4, 24)
        W.barWidth = pg.add(stepper(c, ns.L.barWidth, function() return ns.db.barWidth end,
            function(v) ns.db.barWidth = v; ns.ApplyLayout() end, 10, 140, 400, "%d"), 4, 28)
        W.emphasize = pg.add(stepper(c, ns.L.emphasize, function() return ns.db.emphasize end,
            function(v) ns.db.emphasize = v end, 1, 0, 15, "%d"), 4, 28)
        W.lead = pg.add(stepper(c, ns.L.lead, function() return ns.db.lead end,
            function(v) ns.RecCfg("lead", v); ns.db.lead = v end, 5, 0, 60, "%d"), 4, 28)
        table.insert(refreshers, pg.layout)
    end

    ------------------------------------------------------------------ sounds
    do
        local pg = newPage("sound")
        local c = pg.content
        local channels = { "Master", "SFX", "Dialog" }
        local row, bt = cycle(c, ns.L.channel, function() return channels end,
            function() return ns.db.channel end,
            function(v) ns.RecCfg("channel", v); ns.db.channel = v; ns.AuraRefresh("channel") end,
            function(v) return ns.L["channel_" .. tostring(v)] or tostring(v) end, 120)
        pg.add(row, 4, 34); W.channel = bt
        row, bt = cycle(c, ns.L.voice, function()
                local list = { "auto", "none" }
                for _, v in ipairs(ns.VoicePacks()) do list[#list + 1] = v end
                return list
            end,
            function() return ns.db.voice end, function(v)
                ns.db.voice = v
                if ns.Recording() then ns.RecCfg("voice", v, ns.VoiceCurrent() or 0) end    -- the pack in use after the change
                ns.AuraRefresh("voice")
            end,
            function(v)
                if v == "auto" then return ns.L.voice_auto:format(ns.VoiceCurrent() or ns.L.voice_nonefound) end
                if v == "none" then return ns.L.voice_none end
                return v
            end)
        pg.add(row, 4, 34); ns.optVoice = bt; W.voice = bt
        W.auraVoice = pg.add(check(c, ns.L.auraVoice, function() return ns.db.auraVoice ~= false end,
            function(v) ns.db.auraVoice = v; ns.AuraRefresh("auravoice") end, 470), 4, 34)
        W.timerVoice = pg.add(check(c, ns.L.timerVoice, function() return ns.db.timerVoice ~= false end,
            function(v) ns.RecCfg("timerVoice", v); ns.db.timerVoice = v end, 470), 4, 34)
        W.voiceCount = pg.add(label(c, "", 500), 24, 20)
        table.insert(refreshers, function()
            local v, b = 0, 0
            if ns.AuraModes then v, b = ns.AuraModes() end
            W.voiceCount:SetText(ns.L.voiceCount:format(v, b))
        end)
        row, bt = cycle(c, ns.L.castSound, function() return { "builtin", "off" } end,
            function() return ns.db.castSound == "off" and "off" or "builtin" end, function(v) ns.db.castSound = v end,
            function(v) return ns.L["castSound_" .. (v == "off" and "off" or "builtin")] end)
        pg.add(row, 4, 30); ns.optCastSound = bt; W.castSound = bt
        W.castSoundNote = pg.add(label(c, ns.L.castSoundNote, 500), 24, 56)

        -- 1.3.8: one selector for every voice key and a Play button. The request goes through the preview path of ns.Voice (the gap
        -- state of real alerts is neither read nor written); the result line says what the request did, from the return values.
        local function auditionKeys()
            local list = {}
            for k in pairs(ns.VoiceRule) do list[#list + 1] = k end
            table.sort(list)
            return list
        end
        W.auditionKeys = auditionKeys
        W.auditionKey = auditionKeys()[1]
        row, bt = cycle(c, ns.L.auditionPick, auditionKeys, function() return W.auditionKey end,
            function(v) W.auditionKey = v end, function(v) return ns.L.voiceText[v] or v end)
        pg.add(row, 4, 34); W.auditionPick = bt
        local arow = CreateFrame("Frame", nil, c)
        arow:SetSize(520, 26)
        -- the result line wraps: its row is as high as the longest result of this language needs
        local function chars(str) return (select(2, str:gsub("[^\128-\191]", ""))) end
        local longest, longestKey = 0, 0
        for _, k in ipairs({ "voice", "missing", "refused", "nopack", "muted", "failed" }) do longest = math.max(longest, chars(ns.L["audRes_" .. k])) end
        for _, t in pairs(ns.L.voiceText) do longestKey = math.max(longestKey, chars(t)) end
        local nch = longest + longestKey + chars(ns.L.auditionSep)
        local perLine = ns.L == ns.locales.zhCN and 26 or 58      -- about, for a 420 wide line
        W.auditionHeight = math.max(34, 14 * math.ceil(nch / perLine) + 12)
        W.audition = button(arow, ns.L.audition, 80, function()
            local key = W.auditionKey
            if not ns.db.enabled then      -- collect-only mode plays nothing
                print(ns.L.title .. ": " .. ns.L.collectBlocked)
                W.auditionLabel:SetText(ns.L.collectBlocked)
                return
            end
            local res, why, trace = ns.Voice(key, 2, true)
            W.auditionLabel:SetText((ns.L.voiceText[key] or key) .. ns.L.auditionSep .. ns.AuditionResult(res, why, trace))
        end)
        W.audition:SetPoint("TOPLEFT", arow, "TOPLEFT", 0, 0)
        W.auditionLabel = label(arow, ns.L.auditionNone, 420)
        W.auditionLabel:SetPoint("TOPLEFT", W.audition, "TOPRIGHT", 10, -4)
        pg.add(arow, 4, W.auditionHeight)

        W.auraChecks = {}
        local function auraRow(a)
            local k = ns.AuraKey(a)
            local m = { spell = a.spell }
            local text = ns.SpellName(m) .. " (" .. a.spell .. ")" .. (a.trial and (" [" .. ns.L.unverified .. "]") or "")
            local cb = check(c, text, function() return ns.db.aura[k] ~= false end, function(v)
                if v then ns.db.aura[k] = nil else ns.db.aura[k] = false end
                ns.AuraRefresh("toggle")
            end, 330)
            local st = statusLabel(cb, 160); st:SetPoint("LEFT", cb, "LEFT", 366, 0)
            table.insert(refreshers, function()
                local status = ns.AuraStatus(a)
                local text = ns.L["st_" .. status] or status
                local mode = status == "registered" and ns.AuraMode and ns.AuraMode(a)
                if mode then text = text .. ns.L.modeSep .. ns.L["mode_" .. mode] end
                st:SetText(text)
            end)
            W.auraChecks[k] = { check = cb, status = st }
            pg.add(cb, 4, 26)
        end
        -- Two groups, each under its own heading: debuffs on the player, then swap sounds for another tank.
        pg.add(header(c, ns.L.secAura), 4, 26)
        for _, a in ipairs(ns.auraList) do if a.unit == nil then auraRow(a) end end
        pg.add(header(c, ns.L.secSwap), 4, 26)
        for _, a in ipairs(ns.auraList) do if a.unit == "cotank" then auraRow(a) end end
        table.insert(refreshers, pg.layout)
    end

    ------------------------------------------------------------------ recordings and trial items
    do
        local pg = newPage("data")
        local c = pg.content
        pg.add(header(c, ns.L.secRecord), 4, 26)
        local brow = CreateFrame("Frame", nil, c)
        brow:SetSize(520, 26)
        W.openLog = button(brow, ns.L.openLog, 200, function() ns.ShowLog() end)
        W.openLog:SetPoint("LEFT", brow, "LEFT", 0, 0)
        pg.add(brow, 4, 32)
        W.collectFileData = pg.add(label(c, ns.L.collectFile, 500), 4, 48)

        pg.add(header(c, ns.L.secTrial, 520), 4, 44)
        W.trial = {}
        for _, key in ipairs({ "raidcast", "pattern", "resync", "dgid", "dgcast", "dgaura" }) do
            W.trial[key] = pg.add(check(c, ns.L["trial_" .. key], function() return ns.db.trial[key] == true end, function(v)
                ns.RecCfg("trial:" .. key, v and true or false)
                ns.db.trial[key] = v and true or false
                if key == "dgaura" then ns.AuraRefresh("trial") end
                if key == "pattern" and not v and ns.TimelineCancelEvents then ns.TimelineCancelEvents() end
                if ns.CastEnd and not v then
                    if key == "dgcast" then ns.CastEnd("switched_off", "dungeon")
                    elseif key == "raidcast" then ns.CastEnd("switched_off", "raid") end
                end
            end, 470), 4, 34)
        end
        -- a setting of the cast display trial
        W.castText = pg.add(check(c, ns.L.castText, function() return ns.db.castText end, function(v)
            ns.db.castText = v
            if not v then ns.CastTextHide() end
        end, 450), 24, 30)
        table.insert(refreshers, pg.layout)
    end

    for _, p in pairs(pages) do p.layout() end
    win:Hide()
end

function ns.OpenOptions()
    if ns.unlocked then ns.SetUnlocked(false) end      -- 1.3.8: same as Done in the toolbar, then the window opens
    if not win then build() end
    ns.AuraRefresh("open")
    ns.OptionsRefresh()
    ns.optWidgets.showPage(ns.db.ui.page)
    local id = ns.optWidgets.pickBoss()
    if id then
        ns.optWidgets.selectBoss(id)
        ns.optWidgets.revealBoss(id)      -- 1.4.0: whichever page is showing, so that the button is in view when the page is opened later
    end
    win:Show()
end

-- 1.4.0: the role line follows the group. Refreshing only reads ns.Role(); it records nothing.
local function roleEvent()
    if win and win:IsShown() then ns.OptionsRefresh() end
end
ns.On("GROUP_ROSTER_UPDATE", roleEvent)
ns.On("PLAYER_ROLES_ASSIGNED", roleEvent)

function ns.OptionsInit()
    local launcher = CreateFrame("Frame")
    launcher.name = ns.L.title
    local t = launcher:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    t:SetPoint("TOPLEFT", 16, -16); t:SetText(ns.L.title .. "  " .. ns.version)
    local d = launcher:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    d:SetPoint("TOPLEFT", 16, -44); d:SetText(ns.L.testNote:format(ns.version) .. "  /fra")
    local b = button(launcher, ns.L.openPanel, 180, function() ns.OpenOptions() end)
    b:SetPoint("TOPLEFT", 16, -72)
    if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        Settings.RegisterAddOnCategory(Settings.RegisterCanvasLayoutCategory(launcher, ns.L.title))
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(launcher)
    end
    -- Everything on screen goes: cast display, bars (previews included), large text, briefing cards, unlock samples.
    function ns.MasterOff()
        if ns.CastEnd then ns.CastEnd("disabled") end
        ns.BarsClear("disabled"); ns.TextClear()
        if ns.unlocked then ns.SetUnlocked(false) end
        if ns.BriefMasterOff then ns.BriefMasterOff() end
        if ns.OptionsRefresh then ns.OptionsRefresh() end
    end
    -- Collect-only mode is the master switch turned off: nothing is shown or played, the recorder keeps running.
    function ns.SetCollectOnly(on)
        ns.RecCfg("collect", on and true or false)        -- the same effect on the output as enabled = 0, but written as it was asked for
        local was = ns.db.enabled
        ns.db.enabled = not on
        if on then ns.MasterOff() end
        if not on and not was and ns.enc and ns.enc.boss and ns.TimelineResume then ns.TimelineResume() end     -- 1.3.8
        ns.AuraRefresh("enabled")
        ns.AuraBarRefresh("enabled")
        print(ns.L.title .. ": " .. (on and ns.L.collectOn or ns.L.collectOff))
        if on then print(ns.L.title .. ": " .. ns.L.collectFile) end
    end
    SLASH_FRA1 = "/fra"
    SlashCmdList.FRA = function(msg)
        local rest
        msg, rest = (msg or ""):lower():match("^%s*(%S*)%s*(%S*)")
        if msg == "test" then ns.Preview()
        elseif msg == "log" then showLog()
        elseif msg == "brief" then ns.BriefManual()
        elseif msg == "collect" then ns.SetCollectOnly(not (rest == "off"))
        elseif msg == "unlock" then ns.SetUnlocked(not ns.unlocked)
        else ns.OpenOptions() end
    end
end

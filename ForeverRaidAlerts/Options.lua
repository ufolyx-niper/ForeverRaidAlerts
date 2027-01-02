local ADDON, ns = ...

-- Settings window (1.5.0 look, drawn with Skin.lua). The controls only call the setting functions of Settings.lua; the only saved
-- values this file writes itself are the window's own (ns.db.ui.page and ns.db.ui.boss).
local S = ns.Skin
local C = S.C

local win, logWin
local refreshers = {}
local suppressLock = false     -- the settings window is hidden because the positions were unlocked: no lock follows

local WIN_W, WIN_H = 820, 560
local TOP_H, NAV_W = 36, 160
local PAGE_W, PAGE_H = WIN_W - NAV_W, WIN_H - TOP_H        -- the area of a page: 660 x 524
local CW = 626            -- width of a card
local PX = 14             -- distance of the cards from the left edge of the page
local SWITCH_W = 32       -- width of a switch (Skin.lua)

local function button(parent, text, w, fn)
    return S.Button(parent, text, w or 120, fn, 24)
end

-- Number of characters of a UTF-8 text.
local function nchars(str) return (select(2, str:gsub("[^\128-\191]", ""))) end

-- Number of lines a text takes in a width (about: 13 pixels a character in Chinese, 6.6 in English), for the height of a row.
local function lines(text, width)
    local per = math.max(1, math.floor(width / (ns.chinese and 13 or 6.6)))
    return math.max(1, math.ceil(nchars(text or "") / per))
end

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
local function layoutAllowed()
    if not ns.LayoutLocked() then return true end
    print(ns.L.title .. ": " .. ns.L.rl_waiting)
    return false
end
local function resetAllClick()
    if not layoutAllowed() then return end
    local shown = false
    if type(StaticPopupDialogs) == "table" and StaticPopupDialogs.FRA2_RESET_ALL and type(StaticPopup_Show) == "function" then
        local ok, r = pcall(StaticPopup_Show, "FRA2_RESET_ALL")
        if not ok then ns.Monitor("configError","reset") end
        shown = ok and r ~= nil
    end
    if not shown then print(ns.L.title .. ": " .. ns.L.resetAllNoDialog) end
end
ns.RequestResetAll = resetAllClick

function ns.OptionsRefresh()
    if not win then return end
    for i = 1, #refreshers do refreshers[i]() end
end
S.afterChange = function() ns.OptionsRefresh() end     -- every control: after a change the whole window reads the settings again

-- A window that the title area moves.
local function draggable(frame, handle)
    frame:EnableMouse(true); frame:SetMovable(true)
    handle = handle or frame
    handle:EnableMouse(true); handle:RegisterForDrag("LeftButton")
    handle:SetScript("OnDragStart", function() frame:StartMoving() end)
    handle:SetScript("OnDragStop", function()
        frame:StopMovingOrSizing()
        if frame.SetUserPlaced then pcall(frame.SetUserPlaced, frame, false) end
    end)
end

local function showLog()
    if not logWin then
        logWin = S.Panel(UIParent, "FRA2LogWindow", "window")
        logWin:SetSize(700, 460)
        logWin:SetPoint("CENTER")
        logWin:SetFrameStrata("DIALOG")
        draggable(logWin)
        local t = S.Text(logWin, ns.L.logTitle, 620, "GameFontNormal")
        t:SetPoint("TOPLEFT", logWin, "TOPLEFT", 16, -12)
        S.Paint(t, C.text)
        local close = S.CloseButton(logWin, function() logWin:Hide() end)
        close:SetPoint("TOPRIGHT", logWin, "TOPRIGHT", 0, 0)
        local body = S.Panel(logWin, nil, "field")
        body:SetPoint("TOPLEFT", logWin, "TOPLEFT", 12, -44)
        body:SetPoint("BOTTOMRIGHT", logWin, "BOTTOMRIGHT", -12, 12)
        local sc = S.ScrollArea(body, 664, 396, 650)
        sc:SetPoint("TOPLEFT", body, "TOPLEFT", 6, -4)
        local eb = CreateFrame("EditBox", nil, sc)
        eb:SetMultiLine(true); eb:SetAutoFocus(false); eb:SetFontObject(ChatFontNormal); eb:SetWidth(650)
        eb:SetScript("OnEscapePressed", function() logWin:Hide() end)
        sc:SetScrollChild(eb)
        logWin.eb = eb
    end
    local s = ns.LastSession()
    local log=s and ns.SessionText(s,true) or ""
    local extra=ns.GroupLog()
    if extra~="" then log=log=="" and extra or log.."\n"..extra end
    logWin.eb:SetText(log=="" and ns.L.noLog or log)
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
ns.EditDone = editDone

local function editCancel()
    if edit.snap then
        for name, a in pairs(edit.snap) do ns.db.anchors[name] = ns.copy(a) end
    end
    editDone()
end
ns.EditCancel = editCancel

local function editReset()
    for name in pairs(ns.defaults.anchors) do ns.db.anchors[name] = ns.DefaultAnchor(name) end    -- positions and scale only
    ns.ApplyLayout()
    ns.OptionsRefresh()
end
ns.EditReset = editReset

local function buildBar()
    bar = S.Panel(UIParent, "FRA2EditBar", "window")
    bar:SetSize(440, 70)
    bar:SetPoint("TOP", UIParent, "TOP", 0, -60)
    bar:SetFrameStrata("HIGH")
    -- the position is not kept: the client must not save it in its layout cache (StartMoving marks a frame as user placed)
    draggable(bar)
    bar.hint = S.Text(bar, ns.L.editHint, 416)
    bar.hint:SetPoint("TOPLEFT", bar, "TOPLEFT", 12, -11)
    bar.done = button(bar, ns.L.editDone, 90, editDone)
    bar.done:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", 12, 10)
    bar.cancel = button(bar, ns.L.editCancel, 90, editCancel)
    bar.cancel:SetPoint("LEFT", bar.done, "RIGHT", 8, 0)
    bar.reset = button(bar, ns.L.editReset, 160, editReset)
    bar.reset:SetPoint("LEFT", bar.cancel, "RIGHT", 8, 0)
    ns.editBar = bar
end

function ns.EditBarRefresh()
    if ns.unlocked then
        if not bar then buildBar() end
        bar:Show()
        ns.PhaseClock.CheckPosition()
    else
        if bar then bar:Hide() end
        edit.snap, edit.fromWindow = nil, false
    end
end

local PAGES = { "home", "boss", "frames", "look", "sound", "data" }
local PAGE_KEY = { home = "pageHome", boss = "pageBoss", look = "pageLook", sound = "pageSound", data = "pageData" }
local ANCHORS = { "text", "bars", "cast", "aura", "cotank", "advice", "raidlist", "ring", "wave" }     -- "emph" follows "bars" while it has its own group

-- Text of the audition result from the three return values of ns.Voice. ns.Voice only knows whether the client accepted a play
-- request, not whether anything was heard; trace is "<voice attempt>/<built-in attempt>" and "missing" covers both a pack that
-- is not on the checked list and a clip the list does not have.
function ns.AuditionResult(res, why, trace)
    local voiceTrace = type(trace) == "string" and trace:match("^([^/]*)/") or nil
    local k
    if why == "role" then return ns.L.packRole end
    if res == "voice" then k = "voice"
    elseif res == "voice_fallback" and voiceTrace == "missing" then k = "missing"
    elseif res == "voice_fallback" and voiceTrace == "refused" then k = "refused"
    elseif res == "play" and why == "nopack" then k = "nopack"
    elseif res == "play" and why == "muted" then k = "muted"
    elseif res == "play" and why == "nokey" then k = "nokey"
    elseif res == "failed" then k = "failed" end
    if k then return ns.L["audRes_" .. k] end
    return tostring(res)
end

------------------------------------------------------------------ layout helpers

-- A card: a panel with rows stacked from the top, a thin line between two shown rows. Rows are frames (card.row makes a plain one,
-- card.add takes one that exists); a row with a vis() function shows only while that returns true and the rest closes the gap.
-- The position and the height of every row are kept (it.y, it.h) so that a test can check that the rows do not overlap.
local function newCard(parent)
    local cd = { rows = {}, seps = {} }
    cd.frame = S.Panel(parent, nil, "card")
    cd.frame:SetSize(CW, 20)
    function cd.add(obj, h, vis)
        cd.rows[#cd.rows + 1] = { obj = obj, h = h, vis = vis }
        return obj
    end
    function cd.row(h, vis)
        local r = CreateFrame("Frame", nil, cd.frame)
        r:SetSize(CW, h)
        return cd.add(r, h, vis)
    end
    function cd.layout()
        local y, n, any = -2, 0, false
        for _, it in ipairs(cd.rows) do
            if it.vis == nil or it.vis() then
                if any then
                    n = n + 1
                    local sep = cd.seps[n]
                    if not sep then
                        sep = cd.frame:CreateTexture(nil, "ARTWORK")
                        S.Colour(sep, { 1, 1, 1 }, 0.05)
                        sep:SetHeight(1)
                        cd.seps[n] = sep
                    end
                    sep:ClearAllPoints()
                    sep:SetPoint("TOPLEFT", cd.frame, "TOPLEFT", 12, y)
                    sep:SetPoint("TOPRIGHT", cd.frame, "TOPRIGHT", -12, y)
                    sep:Show()
                end
                it.obj:ClearAllPoints()
                it.obj:SetPoint("TOPLEFT", cd.frame, "TOPLEFT", 0, y)
                it.obj:Show()
                it.y = y
                y = y - it.h
                any = true
            else
                it.obj:Hide()
                it.y = nil
            end
        end
        for i = n + 1, #cd.seps do cd.seps[i]:Hide() end
        cd.h = -y + 2
        cd.frame:SetHeight(cd.h)
    end
    return cd
end

-- A row of a card with a text on the left and a control on the right (dw wide). Returns the row and the text.
local function labelRow(cd, text, dw, minH, vis)
    local lw = CW - 24 - dw - 12
    local h = math.max(minH or 40, 14 * lines(text, lw) + 20)
    local row = cd.row(h, vis)
    local l = S.Text(row, text, lw)
    l:SetPoint("LEFT", row, "LEFT", 12, 0)
    return row, l
end

local function addToggle(cd, text, get, set, o)
    o = o or {}
    local indent = o.indent or 12
    local reserve = o.status and ((o.statusW or 170) + 12) or 0
    local width = CW - (o.playWidth or 0)
    local lw = width - indent - 12 - SWITCH_W - 12 - reserve
    local h = math.max(36, 14 * (lines(text, lw) + (o.playWidth and 2 or 0)) + 20)
    o.labelW = lw
    local b = S.Toggle(cd.frame, text, get, set, width, h, o)
    table.insert(refreshers, b.Update)
    cd.add(b, h, o.vis)
    return b
end

-- label on the left, slider on the right
local function addSlider(cd, text, o, vis)
    local row = labelRow(cd, text, o.w + 8 + 46, 40, vis)
    local c = S.Slider(row, o)
    c:SetPoint("RIGHT", row, "RIGHT", -12, 0)
    table.insert(refreshers, c.Update)
    return c, row
end

-- label on the left, drop-down on the right
local function addDropdown(cd, text, o, vis)
    o.w = o.w or 200
    local row = labelRow(cd, text, o.w, 40, vis)
    local d = S.Dropdown(row, o)
    d:SetPoint("RIGHT", row, "RIGHT", -12, 0)
    table.insert(refreshers, d.Update)
    return d, row
end

-- a grey line of text in the card
local function addNote(cd, text, indent, vis, font)
    indent = indent or 12
    local lw = CW - indent - 12
    local row = cd.row(14 * lines(text, lw) + 16, vis)
    local l = S.Text(row, text, lw, font or "GameFontDisableSmall")
    l:SetPoint("LEFT", row, "LEFT", indent, 0)
    return l, row
end

-- A page: a scroll area (plain: a frame that does not scroll, which lays out nothing itself) at the right of the navigation. Items
-- are laid out top to bottom; an item with a vis() function is shown only while that returns true and the rest closes the gap.
local function newPage(key, plain)
    local pg = { key = key, items = {} }
    if plain then
        pg.frame = CreateFrame("Frame", nil, win)
        pg.frame:SetSize(PAGE_W, PAGE_H)
        pg.content = pg.frame
    else
        pg.scroll = S.ScrollArea(win, PAGE_W, PAGE_H, PAGE_W - 10)
        pg.frame = pg.scroll
        pg.content = pg.scroll.content
    end
    pg.frame:SetPoint("TOPLEFT", win, "TOPLEFT", NAV_W, -TOP_H)
    pg.frame:Hide()
    function pg.add(obj, x, h, vis, dy)
        local it = { obj = obj, x = x or PX, h = h, vis = vis, dy = dy or 0 }
        pg.items[#pg.items + 1] = it
        return it
    end
    -- heading and card of one section
    function pg.section(title, vis)
        local hl = lines(title, CW)
        local t = S.Heading(pg.content, title, CW)
        pg.add(t, PX + 2, 30 + 14 * (hl - 1), vis, -8)
        local cd = newCard(pg.content)
        pg.add(cd.frame, PX, 0, vis).card = cd
        return cd
    end
    function pg.layout()
        if plain then return end
        local c = pg.content
        local y = -6
        for _, it in ipairs(pg.items) do
            if it.vis == nil or it.vis() then
                if it.card then it.card.layout(); it.h = it.card.h + 14 end
                it.obj:ClearAllPoints()
                it.obj:SetPoint("TOPLEFT", c, "TOPLEFT", it.x, y + it.dy)
                it.obj:Show()
                it.y = y
                y = y - it.h
            else
                it.obj:Hide()
                it.y = nil
            end
        end
        c:SetHeight(-y + 10)
        pg.scroll.UpdateBar()
    end
    return pg
end

------------------------------------------------------------------ the pages

local function buildHome(W, pg)
    local c = pg.content
    -- three status cards, read from existing functions only
    local strip = CreateFrame("Frame", nil, c)
    strip:SetSize(CW, 72)
    local cw3 = (CW - 20) / 3
    W.cards = {}
    local function stat(i, title)
        local p = S.Panel(strip, nil, "card")
        p:SetSize(cw3, 72)
        p:SetPoint("TOPLEFT", strip, "TOPLEFT", (i - 1) * (cw3 + 10), 0)
        p.title = S.Text(p, title, cw3 - 24, "GameFontDisableSmall")
        p.title:SetPoint("TOPLEFT", p, "TOPLEFT", 12, -11)
        p.value = S.Text(p, "", cw3 - 24, "GameFontNormal")
        p.value:SetPoint("TOPLEFT", p, "TOPLEFT", 12, -28)
        S.OneLine(p.value)
        p.note = S.Text(p, "", cw3 - 24, "GameFontDisableSmall")
        p.note:SetPoint("TOPLEFT", p, "TOPLEFT", 12, -50)
        S.OneLine(p.note)
        return p
    end
    W.cards.master = stat(1, ns.L.secAlerts)
    W.cards.role = stat(2, ns.L.cardRole)
    W.cards.voice = stat(3, ns.L.voice)
    table.insert(refreshers, function()
        local m, r, v = W.cards.master, W.cards.role, W.cards.voice
        m.value:SetText(ns.db.enabled and ns.L.cardOn or ns.L.cardOff)
        S.Paint(m.value, ns.db.enabled and C.text or C.warn)
        local role = ns.Role()
        if role == "TANK" or role == "HEALER" or role == "DAMAGER" then
            local set = ns.db.role
            local manual = set == "TANK" or set == "HEALER" or set == "DAMAGER"
            r.value:SetText(ns.L["role_" .. role])
            r.note:SetText(manual and ns.L.cardRoleManual or ns.L.cardRoleGroup)
            S.Paint(r.value, C.text)
        else
            r.value:SetText(ns.L.cardRoleNone)
            r.note:SetText("")
            S.Paint(r.value, C.dim)
        end
        local pack = ns.VoiceCurrent()
        if pack then
            v.value:SetText(ns.PackLabel(pack))
            v.note:SetText("")
            S.Paint(v.value, C.text)
        else
            v.value:SetText(ns.db.voice == "none" and ns.L.voice_none or ns.L.voice_nonefound)
            v.note:SetText("")
            S.Paint(v.value, C.dim)
        end
    end)
    pg.add(strip, PX, 86)

    local g=ns.groupText
    local cd=pg.section(g.title)
    W.groupTimers=addToggle(cd,g.enable,function() return ns.db.groupTimers end,function(v) ns.GroupSetting("groupTimers",v) end)
    W.groupSpeak=addToggle(cd,g.voice,function() return ns.db.groupSpeak end,function(v) ns.GroupSetting("groupSpeak",v) end)
    local function timerInput(k,label,min)
        W[k]=addSlider(cd,label,{lo=min,hi=60,step=1,w=240,fmt="%d",scroll=pg.scroll,
            get=function() return ns.db[k] end,set=function(v) ns.GroupSetting(k,v) end})
    end
    timerInput("pullSeconds",g.seconds,3)
    timerInput("breakMinutes",g.minutes,1)
    local function actions(a,b,c,kind)
        local row=cd.row(38)
        local function action(key,x,fn)
            local name="group_"..key
            W[name]=button(row,g[key],190,fn)
            W[name]:SetPoint("LEFT",row,"LEFT",12+x*202,0)
        end
        action(a,0,function() if ns.GroupCommand(kind,"","panel") then win:Hide() end end)
        action(b,1,function() ns.GroupCommand(kind,"0","panel") end)
        action(c,2,function()
            if c=="reset" then ns.GroupSetting("reset")
            elseif ns.GroupCommand("preview",nil,"panel") then win:Hide() end
        end)
    end
    actions("startPull","cancelPull","preview","pull")
    actions("startBreak","cancelBreak","reset","rest")
    addNote(cd,g.hint,12)
    addNote(cd,g.conflict,12,ns.GroupConflict)
    cd = pg.section(ns.L.secNotes)
    local row = cd.row(14 * lines(ns.L.statusLine, CW - 24) + 20)
    W.statusLine = S.Text(row, ns.L.statusLine, CW - 24)
    W.statusLine:SetPoint("LEFT", row, "LEFT", 12, 0)
    S.Paint(W.statusLine, C.warn)
    W.testNote = addNote(cd, ns.L.testNote:format(ns.version), 12, nil, "GameFontHighlightSmall")

    cd = pg.section(ns.L.secAlerts)
    W.enabled = addToggle(cd, ns.L.enabled, function() return ns.db.enabled end, function(v) ns.Set("enabled", v) end)
    W.collectFile = addNote(cd, ns.L.collectFile, 12)
    W.dbm = addToggle(cd, ns.L.dbmNotice, function() return ns.db.dbmNotice end, function(v) ns.Set("dbmNotice", v) end)

    cd = pg.section(ns.L.secRole)
    local dd = addDropdown(cd, ns.L.role, {
        w = 200,
        values = function() return { "auto", "TANK", "HEALER", "DAMAGER" } end,
        get = function() return ns.db.role end,
        set = function(v) ns.Set("role", v) end,
        show = function(v) return ns.L["role_" .. tostring(v)] or v end })
    ns.optRole = dd
    W.role = dd
    -- 1.4.0: the role in effect; the row is as high as the longest of the three texts in this language
    local longest = 0
    for _, t in ipairs({ ns.L.roleNowNone, ns.L.roleNowManual:format(ns.L.role_DAMAGER), ns.L.roleNowGroup:format(ns.L.role_DAMAGER) }) do
        longest = math.max(longest, nchars(t))
    end
    local per = math.max(1, math.floor((CW - 24) / (ns.chinese and 13 or 6.6)))
    row = cd.row(14 * math.ceil(longest / per) + 18)
    W.roleNow = S.Text(row, "", CW - 24, "GameFontDisableSmall")
    W.roleNow:SetPoint("LEFT", row, "LEFT", 12, 0)
    table.insert(refreshers, function() W.roleNow:SetText(roleNowText()) end)

    cd = pg.section(ns.L.secActions)
    row = cd.row(48)
    W.preview = button(row, ns.L.preview, 130, function() ns.Preview() end)
    W.preview:SetPoint("LEFT", row, "LEFT", 12, 0)
    W.resetAll = button(row, ns.L.resetAll, 170, resetAllClick)
    W.resetAll:SetPoint("LEFT", W.preview, "RIGHT", 10, 0)
    table.insert(refreshers, pg.layout)
end

-- 1.5.0: the encounters page does not scroll as a whole. At the left a search box above the list of encounters (its own scroll
-- area); at the right the mechanism rows of the selected encounter (their own scroll area) and under them one fixed place for
-- the result of an audition. Selecting an encounter scrolls only the right one back to the top.
local function buildBoss(W, pg)
    local page = pg.frame
    local TOP = 10
    local LEFT_W, LIST_TOP = 188, TOP + 32
    local VIEW_H = PAGE_H - LIST_TOP - 12            -- visible height of the list
    local BTN_W, BTN_H, STEP = 176, 22, 24
    local RX = PX + LEFT_W + 14
    local RIGHT_W = PAGE_W - RX - PX
    local RES_H = 74
    local RIGHT_H = PAGE_H - TOP - (12 + RES_H + 8)
    local ROW_H = 56
    local personal = {}
    for _, a in ipairs(ns.auraList) do
        if not a.unit and a.trig == 0 then
            local id = a.map .. ":" .. a.spell
            if personal[id] == nil then personal[id] = a else personal[id] = false end
        end
    end
    local CX = { 168, 214, 260, 306 }                -- left edge of the switches of a row (44 wide each); the fourth, "voice when recognised", only on rows with a liveVoice
    local sel

    -- left: search box and list
    local filterText = ""
    local setFilter
    W.search = S.Input(page, LEFT_W, 26, ns.L.searchHint, function(t) setFilter(t) end)
    W.search:SetPoint("TOPLEFT", page, "TOPLEFT", PX, -TOP)
    local left = S.ScrollArea(page, LEFT_W, VIEW_H, LEFT_W - 10)
    left:SetPoint("TOPLEFT", page, "TOPLEFT", PX, -LIST_TOP)
    local lc = left.content
    -- right: rows
    local right = S.ScrollArea(page, RIGHT_W, RIGHT_H, RIGHT_W - 10)
    right:SetPoint("TOPLEFT", page, "TOPLEFT", RX, -TOP)
    local rc = right.content
    W.bossLeft, W.bossRight, W.bossLeftContent, W.bossRightContent = left, right, lc, rc
    W.bossViewHeight = VIEW_H

    local groups = ns.BossGroups()        -- a snapshot taken when the window is built
    local listed = groups.listed
    W.bossIds = { dungeon = groups.dungeon }
    W.bossButtons, W.bossHeaders, W.bossButtonTops = {}, {}, {}
    W.bossButtonHeight = BTN_H
    local order = {}
    for _, zone in ipairs(ns.raidMenu) do
        local key = zone[2]
        W.bossIds[key] = groups[key]
        order[#order + 1] = { key = key, text = ns.L[zone[3]], ids = groups[key], hh = 22 }
    end
    order[#order + 1] = { key = "dungeon", text = ns.L.dungeons, ids = groups.dungeon, hh = 36 }
    local selectBoss
    local firstId
    for _, g in ipairs(order) do
        local h = S.Text(lc, g.text, BTN_W - 4, "GameFontNormalSmall")
        S.Paint(h, C.dim)
        W.bossHeaders[g.key] = h
        g.header = h
        for _, id in ipairs(g.ids) do
            local btn = S.NavButton(lc, ns.BossName(listed[id]), BTN_W, BTN_H, function() selectBoss(id) end)
            W.bossButtons[id] = btn
            firstId = firstId or id
        end
    end
    W.bossNoMatch = S.Text(lc, ns.L.searchNone, BTN_W - 8, "GameFontDisableSmall")
    W.bossNoMatch:SetPoint("TOPLEFT", lc, "TOPLEFT", 6, -8)
    W.bossNoMatch:Hide()

    local function matches(id)
        if filterText == "" then return true end
        return ns.BossName(listed[id]):lower():find(filterText:lower(), 1, true) ~= nil
    end
    -- Positions of the headings and buttons for the current filter. Only the left column changes: the selection stays.
    local function relayout()
        local y, shownAny = -4, false
        for _, g in ipairs(order) do
            local vis = {}
            for _, id in ipairs(g.ids) do
                if matches(id) then vis[#vis + 1] = id else W.bossButtons[id]:Hide(); W.bossButtonTops[id] = nil end
            end
            if #vis > 0 then
                shownAny = true
                g.header:ClearAllPoints()
                g.header:SetPoint("TOPLEFT", lc, "TOPLEFT", 6, y)
                g.header:Show()
                y = y - g.hh
                for _, id in ipairs(vis) do
                    local btn = W.bossButtons[id]
                    btn:ClearAllPoints()
                    btn:SetPoint("TOPLEFT", lc, "TOPLEFT", 0, y)
                    btn:Show()
                    W.bossButtonTops[id] = -y
                    y = y - STEP
                end
                y = y - 8
            else
                g.header:Hide()
            end
        end
        if shownAny then W.bossNoMatch:Hide() else W.bossNoMatch:Show() end
        W.bossLeftHeight = -y + 8
        lc:SetHeight(W.bossLeftHeight)
        left.UpdateBar()
    end
    setFilter = function(text)
        if text == filterText then return end
        filterText = text
        relayout()
        left:SetVerticalScroll(0)
    end
    W.clearSearch = function() W.search.eb:SetText("") end
    relayout()

    -- right column: encounter name, column heads, mechanism rows (a pool, bound on selection)
    -- The card behind the rows is drawn with textures of rc itself (fill in BACKGROUND, edge in BORDER), not as a child frame:
    -- the row texts are font strings of rc, and a child frame would be drawn over them.
    local rowsCard = { edge = {} }
    rowsCard.bg = rc:CreateTexture(nil, "BACKGROUND")
    S.Colour(rowsCard.bg, C.card)
    rowsCard.bg:SetPoint("TOPLEFT", rc, "TOPLEFT", 0, -58)
    rowsCard.bg:SetSize(RIGHT_W - 10, 20)
    for i, pts in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true },
                           { "TOPLEFT", "BOTTOMLEFT", false }, { "TOPRIGHT", "BOTTOMRIGHT", false } }) do
        local t = rc:CreateTexture(nil, "BORDER")
        S.Colour(t, C.edge)
        t:SetPoint(pts[1], rowsCard.bg, pts[1], 0, 0)
        t:SetPoint(pts[2], rowsCard.bg, pts[2], 0, 0)
        if pts[3] then t:SetHeight(1) else t:SetWidth(1) end
        rowsCard.edge[i] = t
    end
    function rowsCard:Show() self.bg:Show(); for _, t in ipairs(self.edge) do t:Show() end end
    function rowsCard:Hide() self.bg:Hide(); for _, t in ipairs(self.edge) do t:Hide() end end
    function rowsCard:SetHeight(h) self.bg:SetHeight(h) end
    W.bossTitle = S.Text(rc, "", RIGHT_W - 24, "GameFontNormal")
    W.bossTitle:SetPoint("TOPLEFT", rc, "TOPLEFT", 6, -13)
    S.Paint(W.bossTitle, C.text)
    S.OneLine(W.bossTitle)
    W.colHeads = {}
    for i, key in ipairs({ "colBar", "colText", "colSound" }) do
        local h = S.Text(rc, ns.L[key], 44, "GameFontDisableSmall", "CENTER")
        h:SetPoint("TOPLEFT", rc, "TOPLEFT", CX[i], -42)
        W.colHeads[i] = h
    end
    -- 1.6.0: head of the fourth column, shown only for an encounter that has a mechanism with a liveVoice (not part of W.colHeads)
    W.colLive = S.Text(rc, ns.L.colLive, 44, "GameFontDisableSmall", "CENTER")
    W.colLive:SetPoint("TOPLEFT", rc, "TOPLEFT", CX[4], -42)
    W.colLive:Hide()
    W.noMechs = S.Text(rc, ns.L.noMechs, RIGHT_W - 40, "GameFontDisableSmall")
    W.noMechs:SetPoint("TOPLEFT", rc, "TOPLEFT", 12, -74)

    local res = S.Panel(page, nil, "card")
    res:SetSize(RIGHT_W, RES_H)
    res:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", RX, 12)
    W.mechResult = S.Text(res, ns.L.auditionNone, RIGHT_W - 24, "GameFontHighlightSmall")
    W.mechResult:SetPoint("LEFT", res, "LEFT", 12, 0)

    local most = 0
    for _, b in pairs(listed) do most = math.max(most, #ns.MechList(b)) end
    W.mechRows = {}
    W.rowTops = {}               -- distance of the top of each row from the top of the right content
    W.rowHeight = ROW_H
    for i = 1, most do
        local holder = CreateFrame("Frame", nil, rc)
        local row = { holder = holder }
        row.label = S.Text(holder, "", 156)
        row.label:SetPoint("TOPLEFT", holder, "TOPLEFT", 10, -6)
        S.OneLine(row.label)
        row.cover = S.Text(holder, "", 156, "GameFontDisableSmall")
        row.cover:SetPoint("TOPLEFT", holder, "TOPLEFT", 10, -21)
        S.OneLine(row.cover)
        row.sep = holder:CreateTexture(nil, "ARTWORK")
        S.Colour(row.sep, { 1, 1, 1 }, 0.05)
        row.sep:SetSize(RIGHT_W - 30, 1)
        for k, chan in ipairs({ "bar", "text", "sound" }) do
            local t = S.Toggle(holder, nil, function() return row.b ~= nil and ns.MechOn(row.b, row.m, chan) end,
                function(v) ns.SetMechSwitch(row.b, row.m, chan, v) end, 44, 38, { noLabel = true })
            t:SetPoint("TOPLEFT", holder, "TOPLEFT", CX[k], 0)
            table.insert(refreshers, t.Update)
            t:Hide()
            row[chan] = t
        end
        row.live = S.Toggle(holder, nil, function() return row.b ~= nil and ns.LiveVoiceOn(row.b, row.m) end,
            function(v) ns.SetMechSwitch(row.b, row.m, "live", v) end, 44, 38, { noLabel = true })
        row.live:SetPoint("TOPLEFT", holder, "TOPLEFT", CX[4], 0)
        table.insert(refreshers, row.live.Update)
        row.live:Hide()
        row.audition = button(holder, ns.L.audition, 64, function()
            if row.b and row.m then W.mechResult:SetText(ns.AuditionMech(row.b, row.m)) end
        end)
        row.audition:SetPoint("TOPLEFT", holder, "TOPLEFT", 352, -7)
        row.audition:Hide()
        row.label:Hide(); row.cover:Hide(); row.sep:Hide()
        row.sample = S.Text(holder, "", 392, "GameFontDisableSmall")
        row.sample:SetPoint("TOPLEFT", holder, "TOPLEFT", 10, -38)
        local own = S.Toggle(holder, nil, function() return row.a and ns.db.aura[ns.AuraKey(row.a)] ~= false end,
            function(v) if row.a then ns.SetAura(ns.AuraKey(row.a), v) end end, 44, 30, { noLabel = true })
        own:SetPoint("TOPLEFT", holder, "TOPLEFT", CX[3], -54)
        row.own = own
        row.personal = S.Text(holder, "", 247, "GameFontHighlightSmall")
        row.personal:SetPoint("TOPLEFT", holder, "TOPLEFT", 10, -62)
        row.listen = button(holder, ns.L.audition, 64, function()
            if row.a then W.mechResult:SetText(ns.SpellName(row.m) .. ns.L.auditionSep .. ns.PersonalSample(row.a, true)) end
        end)
        row.listen:SetPoint("TOPLEFT", holder, "TOPLEFT", 352, -57)
        table.insert(refreshers, function()
            if not win:IsShown() then return end
            if row.m then row.sample:SetText(ns.MechSample(row.m,row.b)) end
            if row.a then own.Update(); row.personal:SetText(ns.PersonalSample(row.a)) end
        end)
        W.mechRows[i] = row
    end

    selectBoss = function(id)
        local b = listed[id]
        if not b then return false end
        sel = b
        ns.db.ui.boss = id
        for bid, btn in pairs(W.bossButtons) do btn:SetSelected(bid == id) end
        W.bossTitle:SetText(ns.BossName(b))
        W.mechResult:SetText(ns.L.auditionNone)
        local list = ns.MechList(b)
        local anyLive, height, total = false, 0, 0
        for i, row in ipairs(W.mechRows) do
            local m = list[i]
            row.b, row.m = m and b or nil, m
            row.a = m and not m.ownName and m.spell and personal[b.map .. ":" .. m.spell] or nil
            W.rowTops[i] = 60 + height
            local h = ROW_H + (row.a and 30 or 0)
            row.holder:ClearAllPoints()
            row.holder:SetPoint("TOPLEFT", rc, "TOPLEFT", 0, -W.rowTops[i])
            row.holder:SetSize(RIGHT_W, h)
            row.sep:ClearAllPoints()
            row.sep:SetPoint("TOPLEFT", row.holder, "TOPLEFT", 10, 1 - h)
            if row.a then row.own:Show(); row.personal:Show(); row.listen:Show()
            else row.own:Hide(); row.personal:Hide(); row.listen:Hide() end
            if m then
                row.holder:Show()
                row.label:SetText(ns.SpellName(m)); row.label:Show()
                row.cover:SetText(ns.CoverText(m)); row.cover:Show()
                row.sep:Show()
                for _, chan in ipairs({ "bar", "text", "sound" }) do
                    -- no bar switch for a five-man item by spell id that is not a cast start (1.6.1: m.on ~= nil, a list mechanism of a five-man encounter keeps its bar switch), nor for a mechanism that is only ever shown when recognised
                    if (b.dungeon and chan == "bar" and m.on ~= nil and m.on ~= "START") or (chan == "bar" and (m.stage or m.kind == "live")) then row[chan]:Hide() else row[chan]:Show() end
                end
                if m.liveVoice then row.live:Show(); anyLive = true else row.live:Hide() end
                row.audition:Show()
            else
                row.holder:Hide()
                row.label:Hide(); row.cover:Hide(); row.sep:Hide()
                for _, chan in ipairs({ "bar", "text", "sound" }) do row[chan]:Hide() end
                row.live:Hide()
                row.audition:Hide()
            end
            height = height + h
            if m then total = height end
        end
        if anyLive then W.colLive:Show() else W.colLive:Hide() end
        for _, h in ipairs(W.colHeads) do if #list > 0 then h:Show() else h:Hide() end end
        if #list > 0 then W.noMechs:Hide(); rowsCard:Show() else W.noMechs:Show(); rowsCard:Hide() end
        rowsCard:SetHeight(total + 6)
        W.rightHeight = math.max(110, 74 + total)
        rc:SetHeight(W.rightHeight)
        right:SetVerticalScroll(0)      -- the mechanism rows start at the top of the right column; the left column keeps its place
        right.UpdateBar()
        ns.OptionsRefresh()
        return true
    end
    W.selectBoss = selectBoss
    -- Brings the button of an encounter into the left column: nothing when it is fully inside already, otherwise the smallest
    -- move that makes it fully visible. The first button goes to the top so that the heading above it shows too. Only
    -- ns.OpenOptions calls this; clicking a button or changing the page never moves the left column. The top of each button
    -- is a number kept when the list was laid out, only the current scroll value is read from our own scroll frame.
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
        target = math.max(0, math.min(math.max(0, W.bossLeftHeight - VIEW_H), target))
        left:SetVerticalScroll(target)
        return true
    end
    -- which encounter is selected when the window opens
    W.pickBoss = function() return ns.PickBoss(groups) end
    W.selectedBoss = function() return sel end
end

local function buildFrames(W, pg)
    local L = ns.L.frames
    local cd = pg.section(L.title)
    local function toggle(k)
        W.frames[k] = addToggle(cd, L[k], function() return ns.db.bossFrames[k] end,
            function(v) ns.SetFrameOption(k,v) end)
    end
    W.frames = {}
    toggle("on")
    local controls = cd.row(42)
    W.frames.preview = button(controls, L.drag, 208, function()
        if ns.FramePreview() then win:Hide() end
    end)
    W.frames.preview:SetPoint("LEFT",12,0)
    W.frames.reset = button(controls, L.reset, 206, function()
        ns.SetFrameOption("reset"); ns.OptionsRefresh()
    end)
    W.frames.reset:SetPoint("RIGHT",-12,0)
    for _, k in ipairs({"raid","party","world"}) do toggle(k) end
    cd = pg.section(L.sources)
    addNote(cd,L.hint,12)
    for _, k in ipairs({"target","focus","bossRows","tankRows","click","rightFocus"}) do toggle(k) end
    addNote(cd,L.focusHint,12)
    if ns.RosterLocale then toggle("roster"); addNote(cd,L.watchHint,12) end
    cd = pg.section(L.style)
    addNote(cd,L.hint2,12)
    W.frames.buffs = addToggle(cd,L.buffs,function() return ns.db.auraBar.enemy end,function(v) ns.SetAuraBar("enemy",v) end)
    for _, k in ipairs({"mine","flip","reverse"}) do toggle(k) end
    local function slider(k, lo, hi, step)
        W.frames[k] = addSlider(cd, L[k], {lo=lo,hi=hi,step=step,w=200,fmt="%d",scroll=pg.scroll,
            get=function() return ns.db.bossFrames[k] end,
            set=function(v) ns.SetFrameOption(k,v) end})
    end
    slider("width",200,360,10); slider("height",34,64,2); slider("font",12,18,1)
    slider("icon",16,30,1); slider("gap",2,20,2)
    cd = pg.section(L.stageTitle)
    toggle("stages")
    slider("stageLead",1,5,1)
    addNote(cd,L.stageHint,12)
    table.insert(refreshers,pg.layout)
end

local function buildLook(W, pg)
    local cd = pg.section(ns.L.secBlocks)
    local brow = cd.row(52)
    W.unlock = button(brow, ns.L.unlock, 190, function()
        ns.SetUnlocked(not ns.unlocked)
        ns.OptionsRefresh()
    end)
    W.unlock:SetPoint("LEFT", brow, "LEFT", 12, 0)
    table.insert(refreshers, function() W.unlock:SetText(ns.unlocked and ns.L.lock or ns.L.unlock) end)
    W.resetPage = button(brow, ns.L.resetPage, 220, function() if layoutAllowed() then ns.ResetLook() end end)
    W.resetPage:SetPoint("LEFT", W.unlock, "RIGHT", 10, 0)

    local function jointToggle(key,label)
        W[key]=addToggle(cd,ns.L["layout_"..label],function() return ns.db[key] end,function(v) ns.SetJointOption(key,v) end)
    end
    jointToggle("joint","joint")
    jointToggle("entryFlash","flash")
    jointToggle("castSolid","solid")
    local alignRow=cd.row(38)
    W.alignTimers=button(alignRow,ns.L.alignTimers,280,function()
        if layoutAllowed() then ns.AlignPhaseTimers() end
    end)
    W.alignTimers:SetPoint("LEFT",alignRow,"LEFT",12,0)
    table.insert(refreshers,function()
        W.alignTimers:SetEnabled(ns.db.joint==true and ns.db.castSolid==true and ns.db.enabled==true)
    end)
    addNote(cd,ns.L.alignNote,12)
    W.anchorRows = {}
    local function anchorRow(name, vis)
        local row = cd.row(40, vis)
        local l = S.Text(row, ns.L["anchor_" .. name] .. " " .. ns.L.scale, 150)
        l:SetPoint("LEFT", row, "LEFT", 12, 0)
        row.scaler = S.Slider(row, { lo = ns.limits.scale[1], hi = ns.limits.scale[2], step = ns.limits.scale[3], w = 130, fmt = "%.1f",
            get = function() return ns.db.anchors[name].scale end,
            set = function(v) ns.SetAnchorScale(name, v) end, scroll = pg.scroll })
        row.scaler:SetPoint("LEFT", row, "LEFT", 172, 0)
        row.slider, row.value = row.scaler.slider, row.scaler.valueText
        table.insert(refreshers, row.scaler.Update)
        row.center = button(row, ns.L.center, 130, function() if layoutAllowed() then ns.CenterAnchor(name); ns.OptionsRefresh() end end)
        row.center:SetPoint("LEFT", row, "LEFT", 372, 0)
        row.reset = button(row, ns.L.reset, 84, function() if layoutAllowed() then ns.ResetAnchor(name); ns.OptionsRefresh() end end)
        row.reset:SetPoint("LEFT", row.center, "RIGHT", 8, 0)
        W.anchorRows[name] = row
    end
    for _, name in ipairs(ANCHORS) do
        anchorRow(name)
        if name == "bars" then anchorRow("emph", function() return ns.db.emphSeparate == true end) end
    end
    W.snap = addToggle(cd, ns.L.snap, function() return ns.db.snap end, function(v) ns.Set("snap", v) end)
    W.actionText = addToggle(cd,ns.L.actionText,function() return ns.db.actionText end,function(v) ns.Set("actionText",v) end)
    W.emphSeparate = addToggle(cd, ns.L.emphSeparate, function() return ns.db.emphSeparate end,
        function(v) ns.Set("emphSeparate", v) end)

    for _,k in ipairs({"ringOn","waveOn","ringCount","ringEnd","waveTones"}) do
        W[k]=addToggle(cd,ns.L[k],function() return ns.db[k] end,function(v) ns.Set(k,v) end)
    end
    addNote(cd,ns.L.phaseNote,12)

    cd = pg.section(ns.L.rl_roster)
    local function raidToggle(key,text)
        W[key]=addToggle(cd,text,function() return ns.db[key] end,function(v)
            ns.SetRaidList(key,v)
        end)
    end
    raidToggle("raidList",ns.L.rl_enable)
    raidToggle("raidCandidates",ns.L.rl_candidates)
    raidToggle("raidWellSelf",ns.L.rl_personal)
    W.raidWellMin=addSlider(cd,ns.L.rl_well.." · "..ns.L.rl_threshold,{lo=0,hi=60,step=1,w=200,fmt="%d",scroll=pg.scroll,
        get=function() return ns.db.raidWellMin end,set=function(v) ns.SetRaidList("raidWellMin",v) end})
    addNote(cd,ns.L.rl_wellNote,12)
    W.raidGap=addSlider(cd,ns.L.rl_spacing,{lo=1,hi=5,step=1,w=200,fmt="%d",scroll=pg.scroll,
        get=function() return ns.db.raidGap end,set=function(v) ns.SetRaidList("raidGap",v) end})
    local actions=cd.row(44)
    W.raidPreview=button(actions,ns.L.rl_preview,162,function()
        if ns.db.raidList and ns.SetUnlocked(true) then ns.RaidListPreview(true) end
    end)
    W.raidPreview:SetPoint("LEFT",12,0)
    W.raidReset=button(actions,ns.L.rl_reset,180,function() ns.SetRaidList("reset") end)
    W.raidReset:SetPoint("LEFT",W.raidPreview,"RIGHT",12,0)
    W.raidState=S.Text(actions,"",176)
    W.raidState:SetPoint("LEFT",W.raidReset,"RIGHT",12,0)
    table.insert(refreshers,function() W.raidState:SetText(ns.RaidListStatus()) end)
    addNote(cd,ns.L.rl_note.." "..ns.L.rl_overlap,12)
    cd = pg.section(ns.L.secAuraBar)
    local function barToggle(key, text, row, field)
        local o = row and { status = true, statusW = 170 } or {}
        local b = addToggle(cd, text, function() return ns.db.auraBar[key] ~= false end, function(v) ns.SetAuraBar(key, v) end, o)
        if row then
            table.insert(refreshers, function() b.status:SetText(ns.L["ab_" .. ns.AuraBarStatus(row)] or ns.AuraBarStatus(row)) end)
            W[field .. "Status"] = b.status
        end
        W[field] = b
        return b
    end
    barToggle("self", ns.L.auraBarSelf, "self", "auraBarSelf")
    barToggle("cotank", ns.L.auraBarCotank, "cotank", "auraBarCotank")
    barToggle("bossOnly", ns.L.layout_tankFilter, nil, "auraBarBossOnly")
    W.personalMode=addDropdown(cd,ns.L.layout_personal,{w=244,values=function() return {"standard","strict","all"} end,
        get=function() return ns.PersonalMode() end,show=function(v) return ns.L["layout_"..v] end,
        set=function(v) ns.SetJointOption("personalMode",v) end})
    W.personalExtra=addToggle(cd,ns.L.layout_extra,function() return ns.db.personalExtra end,
        function(v) ns.SetJointOption("personalExtra",v) end,{status=true,statusW=170})
    table.insert(refreshers,function()
        W.personalExtra.status:SetText(ns.PersonalInclusive() and ns.L.layout_inclusive or "")
    end)
    jointToggle("personalBridge","bridge")
    local function personalSlider(key,label,lo,hi)
        W[key]=addSlider(cd,ns.L["layout_"..label],{lo=lo,hi=hi,step=1,w=200,fmt="%d",scroll=pg.scroll,
            get=function() return ns.db[key] end,set=function(v) ns.SetJointOption(key,v) end},function() return ns.db.joint end)
    end
    personalSlider("personalSize","size",28,80)
    personalSlider("personalGap","gap",2,12)
    personalSlider("personalRed","red",0,10)
    addNote(cd,ns.L.layout_note,12)
    W.auraBarNote = addNote(cd, ns.L.auraBarNote, 12)
    barToggle("enemy", ns.L.targetIcons, nil, "targetIcons")
    addNote(cd, ns.L.targetHint, 12)

    cd = pg.section(ns.L.secStyle)
    W.font = addDropdown(cd, ns.L.font, { w = 200,
        values = function() return { "standard", "name", "damage" } end,
        get = function() return ns.db.font end, set = function(v) ns.Set("font", v) end,
        show = function(v) return ns.L["font_" .. tostring(v)] or ns.L.font_standard end })
    local editing="normal"
    W.barTarget=addDropdown(cd,ns.L.barTarget,{values=function() return {"normal","emph"} end,
        get=function() return editing end, show=function(k) return ns.L["edit_"..k] end,
        set=function(k) editing=k; ns.OptionsRefresh() end})
    local function limitSlider(key, fmt, label, vis)
        local lim = ns.limits[key]
        return (addSlider(cd, label or ns.L[key], { lo = lim[1], hi = lim[2], step = lim[3], w = 200, fmt = fmt,
            get = function() return ns.db[key] end, set = function(v) ns.Set(key, v) end, scroll = pg.scroll },vis))
    end
    local function group(id,width,height,style,texture)
        local function visible() return editing==id end
        W[width]=limitSlider(width,"%d",ns.L.editWidth,visible)
        W[height]=limitSlider(height,"%d",ns.L.editHeight,visible)
        W[style]=addDropdown(cd,ns.L.barStyle,{
            values=function() return {"solid","line"} end,
            get=function() return ns.db[style]=="line" and "line" or "solid" end,
            set=function(v) ns.Set(style,v) end,
            show=function(v) return ns.L["barStyle_"..v] end},visible)
        W[texture]=addDropdown(cd,ns.L.texture,{
            values=function() return {"classic","flat","smooth"} end,
            get=function() return ns.db[texture] end, set=function(v) ns.Set(texture,v) end,
            show=function(v) return ns.L["texture_"..tostring(v)] or ns.L.texture_classic end},visible)
    end
    group("normal","barWidth","barHeight","barStyle","texture")
    group("emph","emphWidth","emphHeight","emphStyle","emphTexture")
    cd = pg.section(ns.L.secTiming)
    W.emphasize = limitSlider("emphasize", "%d")
    W.lead = limitSlider("lead", "%d")
    addNote(cd,ns.L.timingHint,12)
    table.insert(refreshers, pg.layout)
end

local function buildSound(W, pg)
    local cd = pg.section(ns.L.pageSound)
    local channels = { "Master", "SFX", "Dialog" }
    W.channel = addDropdown(cd, ns.L.channel, { w = 200,
        values = function() return channels end,
        get = function() return ns.db.channel end, set = function(v) ns.Set("channel", v) end,
        show = function(v) return ns.L["channel_" .. tostring(v)] or tostring(v) end })
    W.voice = addDropdown(cd, ns.L.voice, { w = 240,
        values = function() return ns.VoiceChoices() end,
        get = function() return ns.db.voice end, set = function(v) ns.Set("voice", v) end,
        show = function(v)
            if v == "none" then return ns.L.voice_none end
            return ns.PackLabel(v)
        end })
    ns.optVoice = W.voice
    addNote(cd, ns.L.packHelp, 12)
    W.auraVoice = addToggle(cd, ns.L.auraVoice, function() return ns.db.auraVoice ~= false end, function(v) ns.Set("auraVoice", v) end)
    W.timerVoice = addToggle(cd, ns.L.timerVoice, function() return ns.db.timerVoice ~= false end, function(v) ns.Set("timerVoice", v) end)
    W.voiceCount = addNote(cd, ns.L.voiceCount:format(99, 99), 12)
    table.insert(refreshers, function()
        local v, b = 0, 0
        if ns.AuraModes then v, b = ns.AuraModes() end
        W.voiceCount:SetText(ns.L.voiceCount:format(v, b))
    end)
    W.castSound = addDropdown(cd, ns.L.castSound, { w = 200,
        values = function() return { "builtin", "off" } end,
        get = function() return ns.db.castSound == "off" and "off" or "builtin" end, set = function(v) ns.Set("castSound", v) end,
        show = function(v) return ns.L["castSound_" .. (v == "off" and "off" or "builtin")] end })
    ns.optCastSound = W.castSound
    W.castSoundNote = addNote(cd, ns.L.castSoundNote, 12)

    -- 1.3.8: one selector for every voice key and a Play button. The request goes through the preview path of ns.Voice (the gap
    -- state of real alerts is neither read nor written); the result line says what the request did, from the return values.
    cd = pg.section(ns.L.secAudition)
    local function auditionKeys() return ns.AuditionKeys() end
    W.auditionKeys = auditionKeys
    W.auditionKey = auditionKeys()[1]
    W.auditionPick = addDropdown(cd, ns.L.auditionPick, { w = 240, maxRows = 10,
        values = auditionKeys, get = function() return W.auditionKey end,
        set = function(v) W.auditionKey = v end, show = function(v) return ns.ClipLabel(v) end })
    -- the result line wraps: its row is as high as the longest result of this language needs
    local longest, longestKey = 0, 0
    for _, k in ipairs({ "voice", "missing", "refused", "nopack", "muted", "nokey", "failed" }) do longest = math.max(longest, nchars(ns.L["audRes_" .. k])) end
    for _, t in pairs(ns.L.voiceText) do longestKey = math.max(longestKey, nchars(t)) end
    local nch = longest + longestKey + nchars(ns.L.auditionSep)
    local per = math.floor(470 / (ns.chinese and 13 or 6.6))
    W.auditionHeight = math.max(48, 14 * math.ceil(nch / per) + 24)
    local arow = cd.row(W.auditionHeight)
    W.audition = button(arow, ns.L.audition, 90, function()
        W.auditionLabel:SetText(ns.Audition(W.auditionKey))
    end)
    W.audition:SetPoint("TOPLEFT", arow, "TOPLEFT", 12, -12)
    W.auditionLabel = S.Text(arow, ns.L.auditionNone, 470)
    W.auditionLabel:SetPoint("TOPLEFT", arow, "TOPLEFT", 112, -16)

    local swapRow = cd.row(44)
    W.swapPreview = button(swapRow, ns.L.swapPreview, 202, function()
        if not ns.db.enabled then W.auditionLabel:SetText(ns.L.collectBlocked); return end
        local played,_,tone = ns.Sound(3,"swap")
        W.auditionLabel:SetText(played and ns.L.tones[tone] or ns.L.sampleFail)
    end)
    W.swapPreview:SetPoint("TOPLEFT",swapRow,"TOPLEFT",12,-5)

    W.auraChecks = {}
    local function auraRow(card, a)
        local k = ns.AuraKey(a)
        local m = { spell = a.spell }
        local trigger = a.unit=="cotank" and (a.trig==0 and ns.L.swapGain or a.trig==1 and ns.L.swapStack)
        local text = ns.SpellName(m) .. (trigger and " · " .. trigger or "") .. " (" .. a.spell .. ")" .. (a.trial and (" [" .. ns.L.unverified .. "]") or "")
        local cb = addToggle(card, text, function() return ns.db.aura[k] ~= false end, function(v) ns.SetAura(k, v) end,
            { status = true, statusW = 190, playWidth = not a.unit and 76 or nil })
        local listen
        if not a.unit then
            listen = button(cb, ns.L.audition, 64, function()
                cb.label:SetText(text .. "\n" .. ns.PersonalSample(a, true))
            end)
            listen:SetPoint("LEFT", cb, "RIGHT", 0, 0)
        end
        table.insert(refreshers, function()
            if listen and win:IsShown() then cb.label:SetText(text .. "\n" .. ns.PersonalSample(a)) end
            local status = ns.AuraStatus(a)
            local t = ns.L["st_" .. status] or status
            local mode = status == "registered" and ns.AuraMode and ns.AuraMode(a)
            if mode then t = t .. ns.L.modeSep .. ns.L["mode_" .. mode] end
            cb.status:SetText(t)
        end)
        W.auraChecks[k] = { check = cb, status = cb.status, listen = listen }
    end
    -- Two groups, each under its own heading: debuffs on the player, then swap sounds for another tank.
    cd = pg.section(ns.L.secAura)
    for _, a in ipairs(ns.auraList) do if a.unit == nil then auraRow(cd, a) end end
    cd = pg.section(ns.L.secSwap)
    for _, a in ipairs(ns.auraList) do if a.unit == "cotank" then auraRow(cd, a) end end
    table.insert(refreshers, pg.layout)
end

local function perfText()
    local l, stats, s = ns.L, ns.perfStats, ns.LastSession()
    if not ns.db.perfEnabled then return l.perfOff end
    local function ms(x) return x and x > 0 and ("%.3f"):format(x) or "-" end
    local function kb(x) return x and ("%.0f"):format(x) or "-" end
    local a,b = stats.outside or {}, stats.instance or {}
    local fight = ns.enc and l.perfPending or l.perfNone
    if not ns.enc and s and s.perf then
        local p = s.perf
        fight = l.perfFight:format(s.enc, p.over5 or "-", p.over10 or "-", ms(p.avgReading),
            ms(p.finish.peak), p.cancelErrors, kb(p.start.cachedKB), kb(p.finish.cachedKB))
    end
    return table.concat({l.perfBoot:format(ms(stats.loadMs),ms(stats.optionsMs)),
        l.perfWorld:format(ms(a.recentMs),kb(a.cachedKB),ms(b.recentMs),kb(b.cachedKB)), fight}, "\n")
end

local function buildData(W, pg)
    local cd = pg.section(ns.L.secRecord)
    local row = cd.row(52)
    W.openLog = button(row, ns.L.openLog, 220, function() ns.ShowLog() end)
    W.openLog:SetPoint("LEFT", row, "LEFT", 12, 0)
    W.collectFileData = addNote(cd, ns.L.collectFile, 12)
    W.targetProbe = addToggle(cd, ns.L.frames.collect, function() return ns.db.targetProbe ~= false end,
        function(v) ns.Set("targetProbe", v) end)
    W.xcap = addToggle(cd, ns.L.xcap, function() return ns.db.xcap ~= false end,
        function(v) ns.Set("xcap", v) end)
    W.xcapNote = addNote(cd, ns.L.xcapNote, 12)

    cd = pg.section(ns.L.perfTitle)
    W.perf = addToggle(cd, ns.L.perfToggle, function() return ns.db.perfEnabled end,
        function(v) ns.Set("perfEnabled", v) end)
    local summary = S.Text(cd.row(148), "", CW-24, "GameFontHighlightSmall")
    summary:SetPoint("LEFT", 12, 0)
    W.perfSummary = summary
    local line, status = labelRow(cd, "", 158, 46)
    W.perfStatus = status
    local function render(message)
        summary:SetText(perfText())
        local a = ns.perfStats
        local stamp = a.manualAt and date("%H:%M:%S", a.manualAt) or "-"
        status:SetText(message or (ns.db.perfEnabled and a.manualKB and ns.L.perfManual:format(stamp,math.floor(a.manualKB+0.5)) or ""))
    end
    ns.PerfDisplay = function()
        if win:IsShown() and pg.frame:IsShown() then ns.Checked("configError","status",render) end
    end
    W.refreshMemory = button(line, ns.L.perfRefresh, 158, function()
        local ok, msg = pcall(ns.PerfRefresh)
        if not ok then ns.Monitor("configError","performance") end
        if not ok then msg = ns.L.perfMissing end
        ns.Checked("configError","status",render,msg)
    end)
    W.refreshMemory:SetPoint("RIGHT", -12, 0)
    addNote(cd, ns.L.perfHint)
    table.insert(refreshers, ns.PerfDisplay)

    cd = pg.section(ns.L.secTrial)
    W.trial = {}
    for _, key in ipairs({ "targetAid", "raidcast", "pattern", "resync", "recast", "reraid", "dgid", "dgcast", "dgaura" }) do
        W.trial[key] = addToggle(cd, ns.L["trial_" .. key], function() return ns.db.trial[key] == true end, function(v) ns.SetTrial(key, v) end)
    end
    -- a setting of the cast display trial
    W.castText = addToggle(cd, ns.L.castText, function() return ns.db.castText end, function(v) ns.Set("castText", v) end, { indent = 28 })
    table.insert(refreshers, pg.layout)
end

------------------------------------------------------------------ the window

local function build()
    win = S.Panel(UIParent, "FRA2Options", "window")
    win:SetSize(WIN_W, WIN_H)
    win:SetPoint("CENTER")
    win:SetFrameStrata("HIGH")
    win:EnableMouse(true); win:SetMovable(true); win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving); win:SetScript("OnDragStop", win.StopMovingOrSizing)
    win:SetScript("OnHide", function()
        S.CloseDropdowns()
        if ns.unlocked and not suppressLock then ns.SetUnlocked(false) end
    end)
    if UISpecialFrames then
        local have = false
        for _, n in ipairs(UISpecialFrames) do if n == "FRA2Options" then have = true end end
        if not have then table.insert(UISpecialFrames, "FRA2Options") end
    end

    -- left column of the navigation, top bar
    local nav = win:CreateTexture(nil, "BORDER")
    S.Colour(nav, C.nav)
    nav:SetPoint("TOPLEFT", win, "TOPLEFT", 1, -TOP_H)
    nav:SetPoint("BOTTOMLEFT", win, "BOTTOMLEFT", 1, 1)
    nav:SetWidth(NAV_W - 1)
    local rule = win:CreateTexture(nil, "ARTWORK")
    S.Colour(rule, { 1, 1, 1 }, 0.07)
    rule:SetPoint("TOPLEFT", win, "TOPLEFT", 1, -TOP_H)
    rule:SetPoint("TOPRIGHT", win, "TOPRIGHT", -1, -TOP_H)
    rule:SetHeight(1)
    local top = CreateFrame("Frame", nil, win)
    top:SetPoint("TOPLEFT", win, "TOPLEFT", 0, 0)
    top:SetPoint("TOPRIGHT", win, "TOPRIGHT", -40, 0)
    top:SetHeight(TOP_H)
    top:EnableMouse(true); top:RegisterForDrag("LeftButton")
    top:SetScript("OnDragStart", function() win:StartMoving() end)
    top:SetScript("OnDragStop", function() win:StopMovingOrSizing() end)
    local title = S.Text(top, ns.L.title, nil, "GameFontNormal")
    title:SetPoint("LEFT", top, "LEFT", 16, 0)
    S.Paint(title, C.text)
    local version = S.Text(top, ns.version, nil, "GameFontDisableSmall")
    version:SetPoint("LEFT", title, "RIGHT", 10, -1)
    local close = S.CloseButton(win, function() win:Hide() end)
    close:SetPoint("TOPRIGHT", win, "TOPRIGHT", -4, -2)
    win.title, win.version, win.close = title, version, close

    -- 1.4.0: the confirmation for "Reset everything". Without a dialog table nothing is registered and the button says so.
    if type(StaticPopupDialogs) == "table" then
        StaticPopupDialogs.FRA2_RESET_ALL = {
            text = ns.L.resetAllConfirm,
            button1 = ns.L.resetAllDo,
            button2 = ns.L.resetAllCancel,
            OnAccept = function() if layoutAllowed() then ns.ResetAll() end end,
            timeout = 0,
            whileDead = true,
            hideOnEscape = true,
            preferredIndex = 3,
        }
    end

    ns.optPages, ns.optPageFrames, ns.optWidgets = {}, {}, {}
    local W = ns.optWidgets
    W.pageItems, W.pageCards = {}, {}
    W.size = { WIN_W, WIN_H }
    local pages = {}
    local function make(key, plain, builder)
        local pg = newPage(key, plain)
        pages[key] = pg
        ns.optPageFrames[key] = pg.frame
        W.pageItems[key] = pg.items
        builder(W, pg)
        return pg
    end
    make("home", false, buildHome)
    make("boss", true, buildBoss)
    make("frames", false, buildFrames)
    make("look", false, buildLook)
    make("sound", false, buildSound)
    make("data", false, buildData)

    local function showPage(key)
        if not pages[key] then key = "home" end
        S.CloseDropdowns()
        ns.db.ui.page = key
        for k, p in pairs(pages) do
            if k == key then
                p.frame:Show()
                if k == "data" then ns.PerfDisplay() end
                if p.scroll then p.scroll:SetVerticalScroll(0); p.scroll.UpdateBar() end      -- the encounters page is a plain Frame
            else
                p.frame:Hide()
            end
        end
        for k, b in pairs(ns.optPages) do b:SetSelected(k == key) end
    end
    W.showPage = showPage

    for i, key in ipairs(PAGES) do
        local b = S.NavButton(win, key == "frames" and ns.L.frames.page or ns.L[PAGE_KEY[key]], NAV_W - 16, 32, function() showPage(key) end)
        b:SetPoint("TOPLEFT", win, "TOPLEFT", 8, -TOP_H - 12 - (i - 1) * 36)
        ns.optPages[key] = b
    end

    for _, p in pairs(pages) do p.layout() end
    win:Hide()
end

function ns.OptionsShown()
    return win ~= nil and win:IsShown()
end

function ns.OpenOptions()
    ns.CancelFramePreview()
    if ns.unlocked then ns.SetUnlocked(false) end      -- 1.3.8: same as Done in the toolbar, then the window opens
    if not win then
        local start = ns.db.perfEnabled and ns.PerfClock()
        build()
        if start then pcall(ns.PerfElapsed, "optionsMs", start) end
    end
    ns.AuraRefresh("open")
    win:Show()
    ns.OptionsRefresh()
    ns.optWidgets.showPage(ns.db.ui.page)
    ns.optWidgets.clearSearch()      -- 1.5.0: a new search each time; the whole list is there for the button to be brought into view
    local id = ns.optWidgets.pickBoss()
    if id then
        ns.optWidgets.selectBoss(id)
        ns.optWidgets.revealBoss(id)      -- 1.4.0: whichever page is showing, so that the button is in view when the page is opened later
    end
    ns.PerfDisplay()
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
    SLASH_FRA1 = "/fra"
    SlashCmdList.FRA = function(msg)
        local cmd,arg=(msg or ""):lower():match("^%s*(%S+)%s*(.-)%s*$")
        if cmd=="pull" or cmd=="break" then
            ns.GroupCommand(cmd=="pull" and "pull" or "rest",arg,"slash")
            return
        end
        local rest
        msg, rest = (msg or ""):lower():match("^%s*(%S*)%s*(%S*)")
        if msg=="list" then ns.RaidListReport()
        elseif msg=="listtest" then
            if not ns.db.raidList then ns.RaidListReport()
            elseif ns.unlocked or ns.SetUnlocked(true) then ns.RaidListPreview(true) end
        elseif msg == "test" then ns.Preview()
        elseif msg == "log" then showLog()
        elseif msg == "collect" then ns.SetCollectOnly(not (rest == "off"))
        elseif msg == "unlock" then ns.SetUnlocked(not ns.unlocked)
        else ns.OpenOptions() end
    end
end

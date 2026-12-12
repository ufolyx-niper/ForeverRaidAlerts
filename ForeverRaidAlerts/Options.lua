local ADDON, ns = ...

local win, logWin
local refreshers = {}

local function button(parent, text, w, fn)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(w or 120, 22)
    b:SetText(text)
    b:SetScript("OnClick", fn)
    return b
end

local function check(parent, text, get, set)
    local c = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    c:SetSize(24, 24)
    c.label = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    c.label:SetPoint("LEFT", c, "RIGHT", 2, 0)
    c.label:SetText(text or "")
    c:SetScript("OnClick", function(self) set(self:GetChecked() and true or false); ns.OptionsRefresh() end)
    table.insert(refreshers, function() c:SetChecked(get() and true or false) end)
    return c
end

local function header(parent, text)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    fs:SetText(text)
    return fs
end

local function label(parent, text)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetText(text or "")
    fs:SetJustifyH("LEFT")
    return fs
end

-- label  [-] value [+]
local function stepper(parent, text, get, set, step, lo, hi, fmt)
    local row = CreateFrame("Frame", nil, parent)
    row:SetSize(520, 24)
    local l = label(row, text); l:SetPoint("LEFT", 0, 0)
    local value = label(row, "")
    local function apply(d)
        local v = math.max(lo, math.min(hi, get() + d))
        v = math.floor(v / step + 0.5) * step
        set(v); ns.OptionsRefresh()
    end
    local minus = button(row, "-", 24, function() apply(-step) end)
    local plus = button(row, "+", 24, function() apply(step) end)
    minus:SetPoint("LEFT", 330, 0)
    value:SetPoint("LEFT", minus, "RIGHT", 8, 0)
    value:SetWidth(44); value:SetJustifyH("CENTER")
    plus:SetPoint("LEFT", value, "RIGHT", 8, 0)
    table.insert(refreshers, function() value:SetText(string.format(fmt or "%g", get())) end)
    row.plus = plus
    return row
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
        local close = CreateFrame("Button", nil, logWin, "UIPanelCloseButton"); close:SetPoint("TOPRIGHT", 0, 0)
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

local function build()
    win = CreateFrame("Frame", "FRA2Options", UIParent, "BackdropTemplate")
    win:SetSize(600, 560)
    win:SetPoint("CENTER")
    win:SetFrameStrata("HIGH")
    win:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    win:SetBackdropColor(0.05, 0.05, 0.07, 0.95)
    win:EnableMouse(true); win:SetMovable(true); win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving); win:SetScript("OnDragStop", win.StopMovingOrSizing)
    win:SetScript("OnHide", function() if ns.unlocked then ns.SetUnlocked(false) end end)
    local title = header(win, ns.L.title .. "  " .. ns.version); title:SetPoint("TOPLEFT", 14, -12)
    local close = CreateFrame("Button", nil, win, "UIPanelCloseButton"); close:SetPoint("TOPRIGHT", 0, 0)

    local sc = CreateFrame("ScrollFrame", nil, win, "UIPanelScrollFrameTemplate")
    sc:SetPoint("TOPLEFT", 12, -36); sc:SetPoint("BOTTOMRIGHT", -30, 12)
    local c = CreateFrame("Frame", nil, sc); c:SetSize(540, 10); sc:SetScrollChild(c)

    local y = -4
    local function place(obj, x, h) obj:SetPoint("TOPLEFT", c, "TOPLEFT", x or 0, y); y = y - (h or 26) end

    -- fixed status line: every alert of this version is untested in real raids
    local status = label(c, ns.L.statusLine)
    status:SetWidth(530); status:SetTextColor(1, 0.82, 0.2)
    place(status, 4, 44)
    place(label(c, ns.L.testNote:format(ns.version)), 4, 20)
    local function cycle(text, values, get, set, show, w, lx)
        local l = label(c, text); l:SetPoint("TOPLEFT", c, "TOPLEFT", lx or 24, y - 4)
        local bt = button(c, "", w or 170, function()
            local list = values()
            local i = 0
            for k, v in ipairs(list) do if v == get() then i = k end end
            set(list[i % #list + 1]); ns.OptionsRefresh()
        end)
        bt:SetPoint("TOPLEFT", c, "TOPLEFT", 334, y)
        table.insert(refreshers, function() bt:SetText(show(get())) end)
        y = y - 28
        return bt
    end
    ns.optRole = cycle(ns.L.role, function() return { "auto", "TANK", "HEALER", "DAMAGER" } end,
        function() return ns.db.role end,
        function(v) ns.db.role = v; if ns.BriefRefresh then ns.BriefRefresh() end end,
        function(v) return ns.L["role_" .. tostring(v)] or v end, nil, 4)
    place(check(c, ns.L.enabled, function() return ns.db.enabled end, function(v)
        ns.db.enabled = v
        if not v then ns.MasterOff() end
        ns.AuraRefresh("toggle")
    end))

    local unlock = button(c, ns.L.unlock, 150, function()
        if ns.db.enabled then ns.SetUnlocked(not ns.unlocked) else print(ns.L.title .. ": " .. ns.L.collectBlocked) end
        ns.OptionsRefresh()
    end)
    table.insert(refreshers, function() unlock:SetText(ns.unlocked and ns.L.lock or ns.L.unlock) end)
    unlock:SetPoint("TOPLEFT", c, "TOPLEFT", 4, y)
    local pv = button(c, ns.L.preview, 80, function() ns.Preview() end); pv:SetPoint("LEFT", unlock, "RIGHT", 6, 0)
    local ra = button(c, ns.L.resetAll, 120, function() ns.ResetAll() end); ra:SetPoint("LEFT", pv, "RIGHT", 6, 0)
    local lg = button(c, ns.L.openLog, 150, showLog); lg:SetPoint("LEFT", ra, "RIGHT", 6, 0)
    y = y - 34

    place(header(c, ns.L.secLayout), 4, 22)
    for _, name in ipairs({ "bars", "emph", "text", "brief" }) do
        local row = stepper(c, ns.L["anchor_" .. name] .. " " .. ns.L.scale,
            function() return ns.db.anchors[name].scale end,
            function(v) ns.db.anchors[name].scale = v; ns.ApplyLayout() end, 0.1, 0.6, 2.0, "%.1f")
        local r = button(row, ns.L.reset, 80, function() ns.ResetAnchor(name); ns.OptionsRefresh() end)
        r:SetPoint("LEFT", row.plus, "RIGHT", 10, 0)
        place(row, 4)
    end
    place(stepper(c, ns.L.barWidth, function() return ns.db.barWidth end, function(v) ns.db.barWidth = v; ns.ApplyLayout() end, 10, 140, 400, "%d"), 4)
    place(stepper(c, ns.L.emphasize, function() return ns.db.emphasize end, function(v) ns.db.emphasize = v end, 1, 0, 15, "%d"), 4)
    place(stepper(c, ns.L.lead, function() return ns.db.lead end, function(v) ns.db.lead = v end, 5, 0, 60, "%d"), 4)
    place(stepper(c, ns.L.briefSeconds, function() return ns.db.briefSeconds end, function(v) ns.db.briefSeconds = v end, 1, 0, 60, "%d"), 4)
    place(check(c, ns.L.dbmNotice, function() return ns.db.dbmNotice end, function(v) ns.db.dbmNotice = v end), 4)
    local channels = { "Master", "SFX", "Dialog" }
    local chLabel = label(c, ns.L.channel); chLabel:SetPoint("TOPLEFT", c, "TOPLEFT", 4, y - 4)
    local ch = button(c, "", 90, function()
        local i = 1
        for k, v in ipairs(channels) do if v == ns.db.channel then i = k end end
        ns.db.channel = channels[i % #channels + 1]
        ns.AuraRefresh("channel"); ns.OptionsRefresh()
    end)
    ch:SetPoint("TOPLEFT", c, "TOPLEFT", 334, y)
    table.insert(refreshers, function() ch:SetText(ns.db.channel) end)
    y = y - 32

    place(header(c, ns.L.secTrial), 4, 22)
    for _, key in ipairs({ "raidcast", "resync", "dgid", "dgcast", "dgaura" }) do
        place(check(c, ns.L["trial_" .. key], function() return ns.db.trial[key] == true end, function(v)
            ns.db.trial[key] = v and true or false
            if key == "dgaura" then ns.AuraRefresh("trial") end
            if ns.CastEnd and not v then
                if key == "dgcast" then ns.CastEnd("switched_off", "dungeon")
                elseif key == "raidcast" then ns.CastEnd("switched_off", "raid") end
            end
        end), 4)
    end
    -- settings that belong to the cast display trial
    place(check(c, ns.L.castText, function() return ns.db.castText end, function(v)
        ns.db.castText = v
        if not v then ns.CastTextHide() end
    end), 20)
    ns.optCastSound = cycle(ns.L.castSound, function() return { "builtin", "kick", "off" } end,
        function() return ns.db.castSound end, function(v) ns.db.castSound = v end,
        function(v) return ns.L["castSound_" .. v] or v end)
    place(label(c, ns.L.castSoundNote), 24, 18)
    ns.optVoice = cycle(ns.L.voice, function()
            local list = { "auto", "none" }
            for _, v in ipairs(ns.VoicePacks()) do list[#list + 1] = v end
            return list
        end,
        function() return ns.db.voice end, function(v) ns.db.voice = v end,
        function(v)
            if v == "auto" then return ns.L.voice_auto:format(ns.VoiceCurrent() or ns.L.voice_nonefound) end
            if v == "none" then return ns.L.voice_none end
            return v
        end)

    place(header(c, ns.L.secMech), 4, 22)
    local hb = label(c, ns.L.colBar); hb:SetPoint("TOPLEFT", c, "TOPLEFT", 330, y + 20)
    local ht = label(c, ns.L.colText); ht:SetPoint("TOPLEFT", c, "TOPLEFT", 390, y + 20)
    local hs = label(c, ns.L.colSound); hs:SetPoint("TOPLEFT", c, "TOPLEFT", 450, y + 20)
    local ids = {}
    for id, b in pairs(ns.bosses) do if not b.hidden and not b.shared then ids[#ids + 1] = id end end
    table.sort(ids, function(a, b2)
        local x, z = ns.bosses[a], ns.bosses[b2]
        if (x.dungeon and 1 or 0) ~= (z.dungeon and 1 or 0) then return not x.dungeon end
        return a < b2
    end)
    for _, id in ipairs(ids) do
        local b = ns.bosses[id]
        place(label(c, "|cffffd100" .. ns.BossName(b) .. "|r" .. (b.dungeon and ("  (" .. ns.L.dungeons .. ")") or "")), 8, 18)
        local list = {}
        for _, m in ipairs(b.mechs or {}) do
            list[#list + 1] = m
            for _, f in ipairs(m.follow or {}) do list[#list + 1] = f end
        end
        for _, m in ipairs(b.spells or {}) do list[#list + 1] = m end
        for _, m in ipairs(list) do
            local l = label(c, ns.SpellName(m)); l:SetPoint("TOPLEFT", c, "TOPLEFT", 20, y - 5)
            local x = 330
            for _, chan in ipairs({ "bar", "text", "sound" }) do
                if not (b.dungeon and chan == "bar" and m.on ~= "START") then
                    local cb = check(c, nil, function() return ns.MechOn(b, m, chan) end, function(v)
                        ns.SetMech(b, m, chan, v)
                        if chan == "bar" and not v then
                            if ns.BarStop(m.key, "switched_off") then ns.Out(m.key, 0, "bar", "cancel", "-", "switched_off") end
                            if ns.BarsStopPrefix("cast:" .. m.key .. ":", "switched_off") > 0 then ns.Out(m.key, 0, "bar", "cancel", "-", "switched_off") end
                        end
                        for _, other in pairs(ns.bosses) do
                            if other.shared == b.id then ns.SetMech(other, m, chan, v) end
                        end
                    end)
                    cb:SetPoint("TOPLEFT", c, "TOPLEFT", x, y)
                end
                x = x + 60
            end
            y = y - 24
        end
    end

    y = y - 6
    place(header(c, ns.L.secAura), 4, 22)
    for _, a in ipairs(ns.auraList) do
        local k = ns.AuraKey(a)
        local m = { spell = a.spell }
        local text = ns.SpellName(m) .. " (" .. a.spell .. ")" .. (a.trial and (" [" .. ns.L.unverified .. "]") or "")
        local cb = check(c, text, function() return ns.db.aura[k] ~= false end, function(v)
            if v then ns.db.aura[k] = nil else ns.db.aura[k] = false end
            ns.AuraRefresh("toggle")
        end)
        cb:SetPoint("TOPLEFT", c, "TOPLEFT", 4, y)
        local st = label(c, ""); st:SetPoint("TOPLEFT", c, "TOPLEFT", 360, y - 5)
        table.insert(refreshers, function() st:SetText(ns.L["st_" .. ns.AuraStatus(a)] or ns.AuraStatus(a)) end)
        y = y - 24
    end
    c:SetHeight(-y + 20)
    win:Hide()
end

function ns.OpenOptions()
    if not win then build() end
    ns.AuraRefresh("open")
    ns.OptionsRefresh()
    win:Show()
end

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
        ns.db.enabled = not on
        if on then ns.MasterOff() end
        ns.AuraRefresh("enabled")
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
        elseif msg == "unlock" then
            if ns.db.enabled then ns.SetUnlocked(not ns.unlocked) else print(ns.L.title .. ": " .. ns.L.collectBlocked) end
        else ns.OpenOptions() end
    end
end

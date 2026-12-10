local _, ns = ...
local function label(en, zh) return ns.chinese and zh or en end
function ns.InitOptions()
    local panel = CreateFrame("Frame")
    panel.name = label("Forever Raid Alerts", "Forever 团本警报")
    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText(label("Raid coverage", "团本警报覆盖"))
    local selector = CreateFrame("DropdownButton", nil, panel, "WowStyle1DropdownTemplate")
    selector:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -16)
    selector:SetWidth(280)
    local selected = ns.ordered[1]
    local toggle = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    toggle:SetPoint("TOPLEFT", selector, "BOTTOMLEFT", 0, -8)
    toggle.Text:SetText(label("Enable encounter alerts", "启用本场扩展警报"))
    local info = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    info:SetPoint("TOPLEFT", toggle, "BOTTOMLEFT", 4, -12)
    info:SetWidth(460)
    info:SetJustifyH("LEFT")
    local actionChecks = {}
    local maxActions = 0
    for _, boss in ipairs(ns.ordered) do maxActions = math.max(maxActions, #boss.actions) end
    for index = 1, maxActions do
        local check = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
        check:SetPoint("TOPLEFT", selector, "BOTTOMLEFT", 0, -135 - (index - 1) * 26)
        check:SetScript("OnClick", function(self)
            ns.SetActionEnabled(selected, selected.actions[index], self:GetChecked())
        end)
        actionChecks[index] = check
    end
    local trial = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    trial:SetPoint("TOPLEFT", selector, "BOTTOMLEFT", 0, -145 - maxActions * 26)
    trial.Text:SetText(label("Field test: personal Fixate sound", "实地测试：本人被小蜘蛛追踪时播音"))
    local function refresh()
        toggle:SetChecked(ns.Enabled(selected))
        trial:SetShown(selected.id == 3489)
        trial:SetChecked(ForeverRaidAlertsDB.fixateTrial)
        for i, check in ipairs(actionChecks) do
            local action = selected.actions[i]
            check:SetShown(action ~= nil)
            if action then
                check.Text:SetText(ns.Label(action))
                check:SetChecked(ns.ActionEnabled(selected, action))
            end
        end
        local lines = {selected.raid.name .. " / " .. selected.name}
        if #selected.actions == 0 then
            table.insert(lines, label("No local mechanic alerts in this build.", "本版尚无这场的扩展机制警报。"))
        end
        for _, action in ipairs(selected.actions) do
            local owner = ns.Owner(selected, action)
            local status = owner == "local" and label("Local", "本扩展")
                or owner == "upstream" and label("DBM module present", "已检测到 DBM 首领模块")
                or label("Unverified DBM version; local alert muted", "DBM 版本待核对，本条静默")
            table.insert(lines, ("%s (%.1f–%.1f s) · %s"):format(ns.Label(action), action.low, action.high, status))
        end
        if selected.id == 3489 and ForeverRaidAlertsDB.fixateTrial then
            table.insert(lines, ns.FixateArmed() and label("Fixate sound registered", "点名音效已注册")
                or label("Fixate sound not registered", "点名音效尚未注册"))
        end
        info:SetText(table.concat(lines, "\n"))
    end
    trial:SetScript("OnClick", function(self)
        ForeverRaidAlertsDB.fixateTrial = self:GetChecked() or nil
        ns.SyncFixate()
        refresh()
    end)
    selector:SetupMenu(function(_, root)
        for _, boss in ipairs(ns.ordered) do
            root:CreateRadio(boss.raid.name .. " / " .. boss.name, function() return selected == boss end,
                function() selected = boss; refresh() end)
        end
    end)
    toggle:SetScript("OnClick", function(self) ns.SetEnabled(selected, self:GetChecked()); refresh() end)
    local function button(text, x, callback)
        local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        b:SetPoint("TOPLEFT", selector, "BOTTOMLEFT", x, -193 - maxActions * 26)
        b:SetSize(145, 26)
        b:SetText(text)
        b:SetScript("OnClick", callback)
    end
    button(label("Preview", "预览与试听"), 0, ns.Preview)
    button(label("Reset to Defaults", "恢复本场默认"), 154, function()
        ForeverRaidAlertsDB.muted[selected.id] = nil
        if selected.id == 3489 then ForeverRaidAlertsDB.fixateTrial = nil end
        ns.SetEnabled(selected, true)
        refresh()
    end)
    panel:SetScript("OnShow", refresh)
    local category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
    Settings.RegisterAddOnCategory(category)
    panel:Hide()
    SLASH_FOREVERRAIDALERTS1 = "/fra"
    SlashCmdList.FOREVERRAIDALERTS = function() Settings.OpenToCategory(category:GetID()) end
end

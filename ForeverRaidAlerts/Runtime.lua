local addon, ns = ...
local frame = CreateFrame("Frame")
local active
local generation, encounterMap = 0, nil
local popupID="FOREVER_RAID_ALERTS_VANILLA_CONFLICT"
local inWorld, visibleConflict=false,nil
local reminded={}

local function hideConflict()
    if visibleConflict then
        reminded[visibleConflict]=nil
        visibleConflict=nil
        if StaticPopup_Hide then StaticPopup_Hide(popupID) end
    end
end

local function checkConflict()
    if not inWorld or not ns.ready or InCombatLockdown() or ns.engagedID
        or (C_InstanceEncounter and C_InstanceEncounter.IsEncounterInProgress and C_InstanceEncounter.IsEncounterInProgress()) then
        hideConflict()
        return
    end
    local map=ns.Map()
    if not ns.raids[map] then
        local _,kind=GetInstanceInfo()
        if kind~="none" then hideConflict();return end
        map=nil
    end
    local message,bossOnly=ns.ConflictText(map)
    local key=message and ((map or "login").."|"..message)
    if visibleConflict~=key then hideConflict() end
    if not key or reminded[key] or not StaticPopupDialogs or not StaticPopup_Show then return end
    StaticPopupDialogs[popupID]={
        text="%s",button1=bossOnly and ns.L.openDBM or ns.L.openAddons,button2=ns.L.later,timeout=0,whileDead=false,hideOnEscape=true,
        OnAccept=function()
            visibleConflict=nil
            if InCombatLockdown() then return end
            if bossOnly then
                if DBM.LoadGUI then DBM:LoadGUI() else print(message) end
                return
            end
            if not AddonList and C_AddOns.LoadAddOn then pcall(C_AddOns.LoadAddOn,"Blizzard_AddOnList") end
            if AddonList and ShowUIPanel then ShowUIPanel(AddonList) else print(message) end
        end,
        OnCancel=function() visibleConflict=nil end,
    }
    if StaticPopup_Show(popupID,"|cffffb026"..ns.L.vanillaTitle.."|r\n\n"..message) then
        visibleConflict=key;reminded[key]=true
    end
end

local function cancelJob(job)
    job.retired = true
    job.alarm:Cancel()
    job.view.timer:Stop()
end

local function mapNow()
    local _, kind, _, _, _, _, _, map = GetInstanceInfo()
    if kind == "raid" then return map end
end
ns.Map = mapNow

function ns.Stop()
    ns.LockLayout()
    ns.ClearAnchors()
    ns.StopMarks()
    local pull = active
    active = nil
    if pull then
        ns.EndTimeline(pull)
        for _, job in ipairs(pull.jobs) do
            cancelJob(job)
        end
    end
end

local function permitted(pull, action)
    return active == pull and not pull.ending and mapNow() == pull.boss.raid.map and DBM:IsEnabled()
        and ns.Enabled(pull.boss) and ns.ActionEnabled(pull.boss, action) and ns.Owner(pull.boss, action) == "local"
end
ns.Permitted = permitted

local function announce(view, action)
    if not ns.ShowAnchored(action) then view.warning:Show() end
    ns.PlayAlertSound(action)
end
ns.Announce = announce

local function schedule(pull, action)
    if not permitted(pull, action) then return end
    local view = ns.Output(pull.boss, action)
    if ns.LiveBarEnabled(pull.boss, action) then view.timer:Start(action.duration or action.at) end
    local job = {view = view, action = action}
    job.alarm = C_Timer.NewTimer(action.at, function()
        local inEncounter = C_InstanceEncounter and C_InstanceEncounter.IsEncounterInProgress
        if not job.retired and permitted(pull, action) and ns.WarningEnabled(pull.boss, action) and inEncounter and inEncounter() then
            announce(view, action)
        end
        job.retired = true
    end)
    table.insert(pull.jobs, job)
end

function ns.RefreshOwnership()
    if not active then return end
    ns.RefreshTimeline(active)
    for _, job in ipairs(active.jobs) do
        if not permitted(active, job.action) then
            cancelJob(job)
        end
    end
end

function ns.Listen(action)
    if active or InCombatLockdown() then return "inCombat" end
    if not action.policy then return "muted" end
    if action.personal then ns.SyncFixate() end
    return ns.PlayAlertSound(action)
end

function ns.Enabled(boss)
    return not ForeverRaidAlertsDB.disabled[boss.id]
end

function ns.SetEnabled(boss, enabled)
    ForeverRaidAlertsDB.disabled[boss.id] = not enabled or nil
    if not enabled and active and active.boss == boss then ns.Stop() end
    ns.SyncFixate()
end

function ns.WarningEnabled(boss, action)
    if not action.policy then return false end
    if action.personal then
        local saved=ForeverRaidAlertsDB[action.setting]
        if type(saved)=="boolean" then return saved end
        return action.policy.warning
    end
    local muted = ForeverRaidAlertsDB.muted[boss.id]
    if type(muted)=="table" and type(muted[action.key])=="boolean" then return not muted[action.key] end
    return action.policy.warning
end

function ns.BarEnabled(boss, action)
    if not action.policy or not action.policy.barMode then return false end
    local t = ForeverRaidAlertsDB.hiddenBars[boss.id]
    if type(t)=="table" and type(t[action.key])=="boolean" then return not t[action.key] end
    return action.policy.bar
end

function ns.ActionEnabled(boss, action)
    return ns.BarEnabled(boss, action) or ns.WarningEnabled(boss, action)
end

function ns.LiveBarEnabled(boss, action)
    return ns.BarEnabled(boss,action) and ns.ReceivesBar(action)
end

function ns.SetChannel(boss, action, channel, enabled)
    if not action.policy or (channel=="bar" and not action.policy.barMode) then return end
    if channel=="warning" and not enabled then ns.ClearAnchors(action) end
    local t = channel == "bar" and ForeverRaidAlertsDB.hiddenBars or ForeverRaidAlertsDB.muted
    if type(t[boss.id]) ~= "table" then t[boss.id] = {} end
    t[boss.id][action.key] = not enabled
    if channel == "bar" and not enabled and active and active.boss == boss then
        ns.HideTimelineBars(active,action)
        for _,job in ipairs(active.jobs) do
            if job.action == action then job.view.timer:Stop() end
        end
    end
    ns.RefreshOwnership()
end

function ns.SetActionEnabled(boss, action, enabled)
    ns.SetChannel(boss, action, "bar", enabled)
    ns.SetChannel(boss, action, "warning", enabled)
end

local function encounterStart(id)
    local map = mapNow()
    local raid = ns.raids[map]
    local boss = raid and raid.bosses[id]
    if active and boss == active.boss and not active.ending then return end
    ns.Stop()
    generation = generation + 1
    ns.engagedID, encounterMap = id, map
    ns.SyncFixate()
    if not boss or not DBM:IsEnabled() or not ns.Enabled(boss) then return end
    active = {boss = boss, jobs = {}}
    ns.StartMarks()
    ns.StartTimeline(active)
    for _, action in ipairs(boss.actions) do
        if not action.lanes then schedule(active, action) end
    end
end

local function encounterEnd(id)
    if ns.engagedID ~= id then return end
    local epoch = generation
    if active then active.ending = true end
    C_Timer.After(0, function()
        if epoch ~= generation or ns.engagedID ~= id then return end
        local progress = C_InstanceEncounter and C_InstanceEncounter.IsEncounterInProgress
        if progress and progress() and mapNow() == encounterMap then
            if active then active.ending = false end
        else
            ns.engagedID, encounterMap = nil, nil
            ns.Stop()
              ns.InitLayout()
            ns.DisarmFixate()
            ns.SyncFixate()
        end
    end)
end

function ns.UpgradeSettings()
    if type(ForeverRaidAlertsDB) ~= "table" then ForeverRaidAlertsDB = {} end
    for _,aura in pairs(ns.personalAuras) do
        if type(ForeverRaidAlertsDB[aura.setting])~="boolean" then
            ForeverRaidAlertsDB[aura.setting]=aura.policy and aura.policy.warning or false
        end
    end
    if type(ForeverRaidAlertsDB.disabled) ~= "table" then ForeverRaidAlertsDB.disabled = {} end
    if type(ForeverRaidAlertsDB.muted) ~= "table" then ForeverRaidAlertsDB.muted = {} end
    if type(ForeverRaidAlertsDB.hiddenBars) ~= "table" then ForeverRaidAlertsDB.hiddenBars = {} end
    if (tonumber(ForeverRaidAlertsDB.version) or 0) < 2 then
        for id, muted in pairs(ForeverRaidAlertsDB.muted) do
            if type(muted) == "table" then
                local bars = ForeverRaidAlertsDB.hiddenBars[id]
                if type(bars)~="table" then bars={} end
                for key, value in pairs(muted) do
                    if bars[key]==nil then bars[key]=value end
                end
                ForeverRaidAlertsDB.hiddenBars[id] = bars
            end
        end
        ForeverRaidAlertsDB.version = 2
    end
end

frame:SetScript("OnEvent", function(_, event, arg)
    if event == "ADDON_LOADED" then
        if arg == addon then
            if not DBM.IsForever or not DBM:IsForever() then return end
            ns.UpgradeSettings()
            frame:RegisterEvent("PLAYER_REGEN_DISABLED")
            ns.InitTotems()
            for _, name in ipairs({"PLAYER_LOGIN", "ENCOUNTER_START", "ENCOUNTER_END", "PLAYER_ENTERING_WORLD",
                                  "ZONE_CHANGED_NEW_AREA", "PLAYER_LEAVING_WORLD", "PLAYER_REGEN_ENABLED"}) do
                frame:RegisterEvent(name)
            end
            ns.InitOptions()
            ns.HookDBMSettings()
            hooksecurefunc(DBM, "Disable", function() ns.Stop(); ns.DisarmFixate() end)
            hooksecurefunc(DBM, "Enable", ns.SyncFixate)
            for _,method in ipairs({"CheckVoicePackVersion","RefreshGTFOAuraSounds"}) do
                if DBM[method] then hooksecurefunc(DBM,method,ns.SyncFixate) end
            end
        elseif ForeverRaidAlertsDB and DBM.IsForever and DBM:IsForever() and ns.ready then
            if arg=="DBM-GUI" then ns.HookDBMSettings() end
            ns.RefreshOwnership()
            ns.SyncFixate()
            if arg=="DBM-Raids-Vanilla" or arg=="DBM-Raids-Forever" then
                checkConflict()
                C_Timer.After(0,checkConflict)
            end
        end
    elseif event == "PLAYER_LOGIN" then
        local guid = UnitGUID("player")
        if not (issecretvalue and issecretvalue(guid)) then ns.playerGUID = guid end
        ns.ready = true
        ns.HookDBMSettings()
        ns.SyncFixate()
        checkConflict()
    elseif event=="PLAYER_REGEN_DISABLED" then
        ns.LockLayout()
        hideConflict()
    elseif event == "ENCOUNTER_START" then
        hideConflict()
        if issecretvalue and issecretvalue(arg) then
            encounterStart(-1) -- Unknown identity: retire old timers and disarm personal sounds.
        else
            encounterStart(arg)
        end
    elseif event == "ENCOUNTER_END" then
        if not (issecretvalue and issecretvalue(arg)) then encounterEnd(arg) end
        C_Timer.After(0,checkConflict)
    elseif event == "PLAYER_REGEN_ENABLED" then
        ns.InitLayout()
        local inEncounter = C_InstanceEncounter and C_InstanceEncounter.IsEncounterInProgress
        if ns.engagedID and inEncounter and not inEncounter() then
            ns.engagedID, encounterMap = nil, nil
            ns.Stop()
        end
        ns.SyncFixate()
        checkConflict()
    elseif event == "ZONE_CHANGED_NEW_AREA" then
        if encounterMap ~= mapNow() then
            ns.engagedID, encounterMap = nil, nil
            ns.Stop()
        end
        ns.SyncFixate()
        checkConflict()
    else
        inWorld=event=="PLAYER_ENTERING_WORLD"
        ns.engagedID, encounterMap = nil, nil
        ns.DisarmFixate()
        ns.Stop()
        if event == "PLAYER_ENTERING_WORLD" then ns.SyncFixate() end
        checkConflict()
    end
end)
frame:RegisterEvent("ADDON_LOADED")

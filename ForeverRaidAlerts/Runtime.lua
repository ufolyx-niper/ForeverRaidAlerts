local addon, ns = ...
local frame = CreateFrame("Frame")
local active, preview
local generation, encounterMap = 0, nil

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
    local pull = active
    active = nil
    if pull then
        for _, job in ipairs(pull.jobs) do
            cancelJob(job)
        end
    end
end

local function permitted(pull, action)
    return active == pull and not pull.ending and mapNow() == pull.boss.raid.map and DBM:IsEnabled()
        and ns.Enabled(pull.boss) and ns.ActionEnabled(pull.boss, action) and ns.Owner(pull.boss, action) == "local"
end

local function announce(view, action)
    view.warning:Show()
    if action.voice and not DBM.Options.HideDBMWarnings and not DBM.Options.DontPlaySpecialWarningSound then
        view.warning:Play(action.voice)
    end
end

local function schedule(pull, action)
    if not permitted(pull, action) then return end
    local view = ns.Output(pull.boss, action)
    view.timer:Start(action.at)
    local job = {view = view, action = action}
    job.alarm = C_Timer.NewTimer(action.at, function()
        local inEncounter = C_InstanceEncounter and C_InstanceEncounter.IsEncounterInProgress
        if not job.retired and permitted(pull, action) and inEncounter and inEncounter() then
            announce(view, action)
        end
        job.retired = true
    end)
    table.insert(pull.jobs, job)
end

function ns.RefreshOwnership()
    if not active then return end
    for _, job in ipairs(active.jobs) do
        if not permitted(active, job.action) then
            cancelJob(job)
        end
    end
end

function ns.StopPreview()
    if preview then
        preview.timer:Stop()
        preview = nil
    end
end

function ns.Preview()
    if active or InCombatLockdown() or not DBM:IsEnabled() then return end
    ns.StopPreview()
    local action = {key = "Preview", en = "Preview", zh = "警报预览", spell = 1293569,
                    at = 5, voice = "aesoon", voiceVersion = 2}
    preview = ns.Output({id = 0, raid = {map = 0}}, action)
    preview.timer:Start(5)
    announce(preview, action)
end

function ns.Enabled(boss)
    return not ForeverRaidAlertsDB.disabled[boss.id]
end

function ns.SetEnabled(boss, enabled)
    ForeverRaidAlertsDB.disabled[boss.id] = not enabled or nil
    if not enabled and active and active.boss == boss then ns.Stop() end
    ns.SyncFixate()
end

function ns.ActionEnabled(boss, action)
    local muted = ForeverRaidAlertsDB.muted[boss.id]
    return type(muted) ~= "table" or not muted[action.key]
end

function ns.SetActionEnabled(boss, action, enabled)
    local muted = ForeverRaidAlertsDB.muted
    if type(muted[boss.id]) ~= "table" then muted[boss.id] = {} end
    muted[boss.id][action.key] = not enabled or nil
    ns.RefreshOwnership()
end

local function encounterStart(id)
    ns.StopPreview()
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
    for _, action in ipairs(boss.actions) do schedule(active, action) end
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
            ns.DisarmFixate()
            ns.SyncFixate()
        end
    end)
end

frame:SetScript("OnEvent", function(_, event, arg)
    if event == "ADDON_LOADED" then
        if arg == addon then
            if not DBM.IsForever or not DBM:IsForever() then return end
            if type(ForeverRaidAlertsDB) ~= "table" then ForeverRaidAlertsDB = {} end
            if type(ForeverRaidAlertsDB.disabled) ~= "table" then ForeverRaidAlertsDB.disabled = {} end
            if type(ForeverRaidAlertsDB.muted) ~= "table" then ForeverRaidAlertsDB.muted = {} end
            ForeverRaidAlertsDB.version = 1
            for _, name in ipairs({"PLAYER_LOGIN", "ENCOUNTER_START", "ENCOUNTER_END", "PLAYER_ENTERING_WORLD",
                                  "ZONE_CHANGED_NEW_AREA", "PLAYER_LEAVING_WORLD", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED"}) do
                frame:RegisterEvent(name)
            end
            ns.InitOptions()
            hooksecurefunc(DBM, "Disable", function() ns.Stop(); ns.StopPreview(); ns.DisarmFixate() end)
            hooksecurefunc(DBM, "Enable", ns.SyncFixate)
        elseif ForeverRaidAlertsDB and DBM.IsForever and DBM:IsForever() and ns.ready then
            ns.RefreshOwnership()
            ns.SyncFixate()
        end
    elseif event == "PLAYER_LOGIN" then
        local guid = UnitGUID("player")
        if not (issecretvalue and issecretvalue(guid)) then ns.playerGUID = guid end
        ns.ready = true
        ns.SyncFixate()
    elseif event == "ENCOUNTER_START" then
        if issecretvalue and issecretvalue(arg) then
            encounterStart(-1) -- Unknown identity: retire old timers and disarm personal sounds.
        else
            encounterStart(arg)
        end
    elseif event == "ENCOUNTER_END" then
        if not (issecretvalue and issecretvalue(arg)) then encounterEnd(arg) end
    elseif event == "PLAYER_REGEN_DISABLED" then
        ns.StopPreview()
    elseif event == "PLAYER_REGEN_ENABLED" then
        local inEncounter = C_InstanceEncounter and C_InstanceEncounter.IsEncounterInProgress
        if ns.engagedID and inEncounter and not inEncounter() then
            ns.engagedID, encounterMap = nil, nil
            ns.Stop()
        end
        ns.SyncFixate()
    elseif event == "ZONE_CHANGED_NEW_AREA" then
        if encounterMap ~= mapNow() then
            ns.engagedID, encounterMap = nil, nil
            ns.Stop()
        end
        ns.SyncFixate()
    else
        ns.engagedID, encounterMap = nil, nil
        ns.DisarmFixate()
        ns.StopPreview()
        ns.Stop()
        if event == "PLAYER_ENTERING_WORLD" then ns.SyncFixate() end
    end
end)
frame:RegisterEvent("ADDON_LOADED")

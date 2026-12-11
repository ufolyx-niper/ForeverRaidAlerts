local addon, ns = ...
local frame = CreateFrame("Frame")
local active
local pendingStart,testTimer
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
    if not inWorld or not ns.ready or InCombatLockdown() or ns.engagedID or ns.InEncounter() then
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
    if issecretvalue and (issecretvalue(map) or issecretvalue(kind)) then return end
    if kind == "raid" then return map end
end
ns.Map = mapNow

function ns.Stop()
    ns.StopAmethraxAudit(false)
    ns.StopTargetAudit("stopped")
    if testTimer then testTimer:Stop() end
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
    if not pull.startedAt then return end
    local elapsed=math.max(0,GetTime()-pull.startedAt)
    if elapsed>=action.at then return end
    if ns.LiveBarEnabled(pull.boss, action) then ns.StartBar(pull,view.timer,(action.duration or action.at)-elapsed) end
    local job = {view = view, action = action}
    job.alarm = C_Timer.NewTimer(action.at-elapsed, function()
        if not job.retired and permitted(pull, action) and ns.WarningEnabled(pull.boss, action) and ns.InEncounter() then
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
    if not enabled and active and active.boss == boss then
        if boss.id==3486 then ns.NoteMarkState("bossOff") end
        ns.Stop()
    end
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

function ns.StartBar(pull,timer,duration)
    local stats=pull.stats
    stats.requests=stats.requests+1
    local ok,bar=pcall(timer.Start,timer,duration)
    if not ok then
        stats.errors=(stats.errors or 0)+1
        return
    end
    if bar then stats.created=stats.created+1 end
    return bar
end

function ns.TestBar()
    if InCombatLockdown() or ns.engagedID or ns.InEncounter() then print(ns.L.testLocked);return end
    if not DBM:IsEnabled() then print(ns.L.dbmOff);return end
    if not testTimer then
        local boss=ns.raids[3052].bosses[3486]
        local view,prefix=ns.Display(boss)
        local key=prefix.."_bar_test"
        view.mod.localization:SetTimerLocalization({[key]=ns.L.testBar})
        testTimer=view.mod:NewTimer(8,key,1298801,true,false,2)
    end
    testTimer:Stop()
    local stats={requests=0,created=0}
    ns.StartBar({stats=stats},testTimer,8)
    print(ns.L.testBar.."  "..ns.L.barStats:format(stats.requests,stats.created)..
        (stats.errors and ("  "..ns.L.barError) or "")..
        ((DBM.Options.HideDBMBars or DBM.Options.DontShowBossTimers) and ("  "..ns.L.barsHidden) or ""))
end

function ns.FieldStatus()
    local s=ForeverRaidAlertsDB.lastPull
    if type(s)~="table" then return ns.L.noPull.."  "..ns.L[ns.MarkStatus()]..ns.AmethraxStatus(nil) end
    local count=ns.StatCount
    return ns.L.pullStatus:format(count(s.map),count(s.id)).."  "..(ns.L[s.route] or ns.L.unknown).."  "..
        ns.L.barStats:format(count(s.requests),count(s.created)).."  "..(count(s.errors)>0 and (ns.L.barError.."  ") or "")..
        ns.L.castStats:format(count(s.signals)).."  "..
        (s.recovered and ns.L.recoveredPull.."  " or "")..(s.late and ns.L.latePull.."  " or "")..
        (s.id==3486 and ns.L[s.mark or "waveIdle"] or "")..ns.AmethraxStatus(s)
end

local function encounterStart(id,startedAt,recovered)
    local map = mapNow()
    local raid = ns.raids[map]
    local boss = raid and raid.bosses[id]
    if active and boss == active.boss and not active.ending then return end
    if not active and id==3486 and encounterMap==3052 and ns.engagedID==id and ns.InEncounter() then return end
    ns.Stop()
    generation = generation + 1
    ns.engagedID, encounterMap = id, map
    local stats={id=id,map=map,requests=0,created=0,late=not startedAt,recovered=recovered}
    if raid then
        ForeverRaidAlertsDB.lastPull=stats
        stats.route=not boss and "noIdentity" or not DBM:IsEnabled() and "dbmOff" or not ns.Enabled(boss) and "bossOff" or ns.Owner(boss,boss.actions[1] or {})
        ns.StartAmethraxAudit(stats)
    end
    if map==3052 and id==3486 then ns.RecordElder(ns.MarkStatus()) end
    ns.SyncFixate()
    if not boss or not DBM:IsEnabled() or not ns.Enabled(boss) then return end
    active = {boss = boss, jobs = {},stats=stats,startedAt=startedAt}
    ns.StartTargetAudit(id,startedAt)
    ns.StartMarks()
    ns.StartTimeline(active)
    for _, action in ipairs(boss.actions) do
        if not action.lanes then schedule(active, action) end
    end
end

-- Only identified encounter bosses on boss unit tokens; never target/nameplate adds.
local recoveryBoss={
    [3052]={[259904]=3486,[259866]=3483},
    [2981]={[249790]=3337,[250070]=3338,[250081]=3339,[250080]=3339,
        [257638]=3340,[250071]=3340,[249787]=3341,[253861]=3342,[250074]=3343,
        [250076]=3344,[250075]=3345,[250077]=3346,
        [250078]=3348,[250079]=3349},
}
local function identifiedBoss()
    local roster=recoveryBoss[mapNow()]
    if not roster or not ns.InEncounter() then return end
    local found
    for slot=1,5 do
        local ok,guid=pcall(UnitGUID,"boss"..slot)
        if ok and not (issecretvalue and issecretvalue(guid)) and type(guid)=="string" and guid:match("^Creature%-") then
            local id=roster[DBM:GetCIDFromGUID(guid)]
            if id and found and found~=id then return end
            found=id or found
        end
    end
    return found
end

local function recover()
    if active then return end
    local id=identifiedBoss()
    if not id or (ns.engagedID and ns.engagedID~=-1 and ns.engagedID~=id) then return end
    if ns.engagedID==id and (not DBM:IsEnabled() or not ns.Enabled(ns.raids[mapNow()].bosses[id])) then return end
    local epoch=pendingStart
    pendingStart=nil
    encounterStart(id,epoch and GetTime()-epoch<=3 and epoch or nil,true)
end

local function encounterEnd(id)
    if ns.engagedID ~= id then return end
    local epoch = generation
    if active then active.ending = true end
    C_Timer.After(0, function()
        if epoch ~= generation or ns.engagedID ~= id then return end
        if ns.InEncounter() and mapNow() == encounterMap then
            if active then active.ending = false end
        else
            ns.StopTargetAudit("ended")
            ns.StopAmethraxAudit(true)
            ns.engagedID, encounterMap = nil, nil
            ns.Stop()
            ns.InitLayout()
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
            frame:RegisterEvent("INSTANCE_ENCOUNTER_ENGAGE_UNIT")
            ns.InitTotems()
            for _, name in ipairs({"PLAYER_LOGIN", "ENCOUNTER_START", "ENCOUNTER_END", "PLAYER_ENTERING_WORLD",
                                  "ZONE_CHANGED_NEW_AREA", "PLAYER_LEAVING_WORLD", "PLAYER_REGEN_ENABLED"}) do
                frame:RegisterEvent(name)
            end
            ns.InitOptions()
            ns.HookDBMSettings()
            hooksecurefunc(DBM, "Disable", function()
                if ns.engagedID==3486 then ns.NoteMarkState("dbmOff") end
                ns.Stop(); ns.DisarmFixate()
            end)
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
        ns.CancelAuraRetry()
        ns.LockLayout()
        hideConflict()
    elseif event=="INSTANCE_ENCOUNTER_ENGAGE_UNIT" then
        recover()
    elseif event == "ENCOUNTER_START" then
        ns.CancelAuraRetry()
        hideConflict()
        if issecretvalue and issecretvalue(arg) then
            if active and not active.ending then return end
            pendingStart=recoveryBoss[mapNow()] and GetTime() or nil
            local boss=identifiedBoss()
            if boss then
                encounterStart(boss,pendingStart,true)
                pendingStart=nil
            else encounterStart(-1,nil) end
        else
            pendingStart=nil
            encounterStart(arg,GetTime())
        end
    elseif event == "ENCOUNTER_END" then
        pendingStart=nil
        if issecretvalue and issecretvalue(arg) then
            if ns.engagedID then encounterEnd(ns.engagedID) end
        elseif ns.engagedID==-1 then
            if arg==3486 and encounterMap==3052 and not ForeverRaidAlertsDB.lastPull.elderRecorded then
                ns.RecordElder("noIdentity")
                ForeverRaidAlertsDB.lastPull.elderRecorded=true
            end
            encounterEnd(-1)
        else encounterEnd(arg) end
        C_Timer.After(0,checkConflict)
    elseif event == "PLAYER_REGEN_ENABLED" then
        ns.InitLayout()
        if ns.engagedID and ns.InEncounter()==false then
            ns.engagedID, encounterMap = nil, nil
            ns.Stop()
        end
        ns.SyncFixate()
        checkConflict()
    elseif event == "ZONE_CHANGED_NEW_AREA" then
        pendingStart=nil
        if encounterMap ~= mapNow() then
            ns.engagedID, encounterMap = nil, nil
            ns.Stop()
        end
        ns.SyncFixate()
        checkConflict()
    else
        pendingStart=nil
        inWorld=event=="PLAYER_ENTERING_WORLD"
        ns.engagedID, encounterMap = nil, nil
        ns.DisarmFixate()
        ns.Stop()
        if event == "PLAYER_ENTERING_WORLD" then ns.SyncFixate();recover() end
        checkConflict()
    end
end)
frame:RegisterEvent("ADDON_LOADED")

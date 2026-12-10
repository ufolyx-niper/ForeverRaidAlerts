local _, ns = ...
local spider = ns.raids[3052].bosses[3489]
local fixate = {spell = 1308207, gaps = {r837 = true}}
local option = "PrivateAuraSound1308207"
local mod

function ns.FixateArmed()
    local handles = mod and mod.paSounds and mod.paSounds[fixate.spell]
    return handles and #handles > 0 or false
end

function ns.DisarmFixate()
    if mod then
        mod.Options[option] = false
        mod:DisableAuraSounds()
    end
end

-- DBM can pre-register before a pull and can remove its own handle in combat.
-- Never use a combat-log target or play a sound from a predicted timestamp.
function ns.SyncFixate()
    if not ForeverRaidAlertsDB.fixateTrial or not ns.Enabled(spider) or not DBM:IsEnabled()
        or DBM.Options.DontPlayPrivateAuraSound or DBM.Options.DontPlaySpecialWarningSound
        or ns.Map() ~= 3052 or (ns.engagedID and ns.engagedID ~= spider.id)
        or not C_UnitAuras or not C_UnitAuras.AddAuraSound or not C_UnitAuras.RemoveAuraSound
        or not C_ChatInfo or not C_ChatInfo.InChatMessagingLockdown
        or not C_InstanceEncounter or not C_InstanceEncounter.IsEncounterInProgress
        or ns.Owner(spider, fixate) ~= "local" then
        ns.DisarmFixate()
        return
    end
    if InCombatLockdown() or C_InstanceEncounter.IsEncounterInProgress() then
        if ns.engagedID ~= spider.id then ns.DisarmFixate() end
        return
    end
    if C_ChatInfo.InChatMessagingLockdown() then return end
    if not mod then
        local view = ns.Display(spider)
        local display = view.mod
        if not (display.AddAuraSoundOption and display.RegisterZoneAuraSounds and display.DisableAuraSounds) then return end
        display:AddAuraSoundOption(fixate.spell, false, fixate.spell, 1, 1, "runaway", 2, 0, nil, nil, "player")
        mod = display
    end
    mod:DisableAuraSounds()
    mod.Options[option] = true
    mod:RegisterZoneAuraSounds(3052)
end

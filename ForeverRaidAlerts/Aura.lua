local _, ns = ...
-- Let Blizzard match each aura against the local player. The addon never
-- enumerates raid debuffs or compares a localized debuff/player name.
ns.personalAuras={
    [3489]={spell=1308207, group=1308207, setting="fixateTrial", label="fixate", voice="runaway"},
    [3483]={spell=1293537, group=1311134, setting="wellPersonal", label="wellPersonal", voice="targetyou"},
}
for id,rule in pairs(ns.personalAuras) do
    rule.boss=ns.raids[3052].bosses[id]
    rule.gaps={r837=true}
    rule.option="PrivateAuraSound"..rule.spell
end

function ns.PersonalArmed(rule)
    local handles=rule.mod and rule.mod.paSounds and rule.mod.paSounds[rule.spell]
    return handles and #handles>0 or false
end
function ns.FixateArmed() return ns.PersonalArmed(ns.personalAuras[3489]) end

local function disarm(rule)
    if rule.mod then
        rule.mod.Options[rule.option]=false
        rule.mod:DisableAuraSounds()
    end
end

function ns.DisarmFixate()
    for _,rule in pairs(ns.personalAuras) do disarm(rule) end
end

local function sync(rule)
    local boss=rule.boss
    if not ForeverRaidAlertsDB[rule.setting] or not ns.Enabled(boss) or not DBM:IsEnabled()
        or DBM.Options.DontPlayPrivateAuraSound or DBM.Options.DontPlaySpecialWarningSound
        or ns.Map()~=boss.raid.map or (ns.engagedID and ns.engagedID~=boss.id)
        or not C_UnitAuras or not C_UnitAuras.AddAuraSound or not C_UnitAuras.RemoveAuraSound
        or not C_ChatInfo or not C_ChatInfo.InChatMessagingLockdown
        or not C_InstanceEncounter or not C_InstanceEncounter.IsEncounterInProgress
        or ns.Owner(boss,rule)~="local" then
        disarm(rule)
        return
    end
    if InCombatLockdown() or C_InstanceEncounter.IsEncounterInProgress() then
        if ns.engagedID~=boss.id then disarm(rule) end
        return
    end
    if C_ChatInfo.InChatMessagingLockdown() then return end
    if not rule.mod then
        local mod=ns.Display(boss).mod
        if not (mod.AddAuraSoundOption and mod.RegisterZoneAuraSounds and mod.DisableAuraSounds) then return end
        mod:AddAuraSoundOption(rule.spell,false,rule.group,1,1,rule.voice,2,0,nil,nil,"player")
        rule.mod=mod
    end
    rule.mod:DisableAuraSounds()
    rule.mod.Options[rule.option]=true
    rule.mod:RegisterZoneAuraSounds(boss.raid.map)
end

function ns.SyncFixate()
    for _,rule in pairs(ns.personalAuras) do sync(rule) end
end

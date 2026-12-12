local addon, ns = ...
-- Let Blizzard match each aura against the local player. The addon never
-- enumerates raid debuffs or compares a localized debuff/player name.
ns.personalAuras={
    [3344]={map=2981,spell=1258971,policyKey="personal1258971",group=1258971,setting="mycosisPersonal",label="mycosisPersonal",voice="runout",throttle=2},
    [3349]={map=2981,spell=1327369,policyKey="personal1327369",group=1327369,setting="spiritPersonal",label="spiritPersonal",voice="targetyou",throttle=2},
    [3339]={map=2981,spell=1290793,policyKey="personal1290793",group=1290793,setting="brandPersonal",label="brandPersonal",voice="runout"},
    [3340]={map=2981,spell=1272973,policyKey="personal1272973",group=1272973,setting="ruinPersonal",label="ruinPersonal",voice="targetyou"},
    [3341]={map=2981,spell=1271351,aliases={1271351,1271352},policyKey="personal1271351",group=1271351,setting="eclipsePersonal",label="eclipsePersonal",voice="targetyou"},
    [3348]={map=2981,spell=1334278,policyKey="personal1334278",group=1334278,setting="embracePersonal",label="embracePersonal",voice="helpme"},
    [3337]={map=2981,spell=1250387,policyKey="personal1250387",group=1250387,setting="wrathPersonal",label="wrathPersonal",voice="runout"},
    [3345]={map=2981,spell=1298627,policyKey="personal1298627",group=1298627,setting="miasmaPersonal",label="miasmaPersonal",voice="movetopool"},
    [3346]={map=2981,spell=1269555,aliases={1269555,1286298,1286299},group=1269555,setting="ripPersonal",label="ripPersonal",voice="targetyou"},
    [3489]={spell=1308207, group=1308207, setting="fixateTrial", label="fixate", voice="runaway"},
    [3483]={spell=1293537, group=1311134, setting="wellPersonal", label="wellPersonal", voice="scatter"},
    [3486]={spell=1301177, group=1301177, setting="bubblePersonal", label="bubble", voice="helpme"},
}
ns.allPersonalAlerts={}
local function addRule(id,rule)
    rule.boss=ns.raids[rule.map or 3052].bosses[id]
    local boss=rule.boss
    boss.personalAlerts=boss.personalAlerts or {}
    table.insert(boss.personalAlerts,rule)
    table.insert(ns.allPersonalAlerts,rule)
    rule.gaps={r837=true}
    rule.personal=true
    rule.option="PrivateAuraSound"..rule.spell
end

for id,rule in pairs(ns.personalAuras) do addRule(id,rule) end
addRule(3339,{map=2981,spell=1290729,policyKey="personal1290729",group=1290729,setting="kindlingPersonal",label="kindlingPersonal",voice="scatter",throttle=2})
addRule(3339,{map=2981,spell=1313152,policyKey="personal1313152",group=1313152,setting="mountainPersonal",label="mountainPersonal",voice="targetyou",throttle=2})

local encounterMaps={}
for _,boss in ipairs(ns.ordered) do encounterMaps[boss.id]=boss.raid.map end
for _,row in ipairs(ns.landedEffects) do
    local encounter,spell,en,zh,voice=unpack(row)
    local map=assert(encounterMaps[encounter])
    local key="personal"..spell
    addRule(encounter,{map=map,spell=spell,policyKey=key,group=spell,setting=key,
        title=ns.chinese and zh or en,voice=voice,throttle=2,landed=true})
end

function ns.PersonalArmed(rule)
    local handles=rule.mod and rule.mod.paSounds and rule.mod.paSounds[rule.spell]
    return handles and #handles==(rule.aliases and #rule.aliases or 1) or false
end
function ns.FixateArmed() return ns.PersonalArmed(ns.personalAuras[3489]) end

local function disarm(rule)
    rule.media,rule.channel=nil,nil
    if rule.mod then
        rule.mod.Options[rule.option]=false
        rule.mod:DisableAuraSounds()
    end
end

local retryTimer
local retryDelay,missingRetries=1,0

function ns.CancelAuraRetry()
    if retryTimer then retryTimer:Cancel();retryTimer=nil end
    retryDelay,missingRetries=1,0
end

function ns.DisarmFixate()
    ns.CancelAuraRetry()
    for _,rule in ipairs(ns.allPersonalAlerts) do disarm(rule) end
end

local function sync(rule)
    local boss=rule.boss
    local pendingHyjal=ns.engagedID==-1 and boss.raid.map==2981
    if not ns.WarningEnabled(boss,rule) or not ns.Enabled(boss) or not DBM:IsEnabled()
        or ns.Map()~=boss.raid.map or (ns.engagedID and not pendingHyjal and ns.engagedID~=boss.id)
        or not C_UnitAuras or not C_UnitAuras.AddAuraSound or not C_UnitAuras.RemoveAuraSound
        or not C_ChatInfo or not C_ChatInfo.InChatMessagingLockdown
        or ns.InEncounter()==nil
        or ns.Owner(boss,rule)~="local" then
        disarm(rule)
        return
    end
    local media=ns.ResolveSound(rule)
    local channel=DBM.Options.UseSoundChannel or "Master"
    if not media then disarm(rule); return end
    if rule.media~=media or rule.channel~=channel then disarm(rule) end
    if InCombatLockdown() or ns.InEncounter() then
        -- Preserve eligible handles already armed before a trash pull or an unknown Hyjal pull.
        return
    end
    if rule.media==media and ns.PersonalArmed(rule) then return end
    if C_ChatInfo.InChatMessagingLockdown() then return "locked" end
    if not rule.mod then
        local mod=ns.Display(boss).mod
        if not (mod.AddAuraSoundOption and mod.RegisterZoneAuraSounds and mod.DisableAuraSounds) then return end
        if rule~=ns.personalAuras[boss.id] then
            -- DBM removes every native sound owned by a module on disable.
            local id=addon.."_"..boss.raid.map.."_"..boss.id.."_aura_"..rule.spell
            mod=DBM:NewMod(id,addon)
            mod:SetZone(boss.raid.map)
        end
        -- DBM stores a pending registration only when it has a voice key.
        -- Neutral rules still use the configured sound assigned below.
        mod:AddAuraSoundOption(rule.aliases or rule.spell,false,rule.group,1,1,rule.voice or "debuffyou",2,0,nil,rule.throttle,"player")
        rule.mod=mod
    end
    rule.mod:DisableAuraSounds()
    rule.media,rule.channel=media,channel
    -- A concrete file or FileDataID prevents DBM from selecting a different
    -- voice than the one resolved (and validated) by the Listen button.
    rule.mod.Options[rule.option.."SWSound"]=media
    rule.mod.Options[rule.option]=true
    rule.mod:RegisterZoneAuraSounds(boss.raid.map)
    if not ns.PersonalArmed(rule) then return "missing" end
end

local function reconcile(fromTimer)
    local locked,missing=false,false
    for _,rule in ipairs(ns.allPersonalAlerts) do
        local result=sync(rule)
        locked=locked or result=="locked"
        missing=missing or result=="missing"
    end
    if not locked and not missing then ns.CancelAuraRetry();return end
    if not fromTimer then missingRetries=0 end
    if fromTimer and missing then missingRetries=missingRetries+1 end
    if not locked and missingRetries>=3 then ns.CancelAuraRetry();return end
    if retryTimer then return end
    local timer
    timer=C_Timer.NewTimer(retryDelay,function()
        if retryTimer~=timer then return end
        retryTimer=nil
        -- Regen/end/world/settings events restart the cycle. Never rebuild or
        -- remove a valid registration from a retry that raced combat entry.
        if InCombatLockdown() or ns.InEncounter()~=false then ns.CancelAuraRetry();return end
        reconcile(true)
    end)
    retryTimer=timer
    retryDelay=math.min(8,retryDelay*2)
end

function ns.SyncFixate()
    reconcile(false)
end

-- Several DBM GUI filters write option fields directly. Pick up the final
-- settings on close, without scanning units or polling during encounters.
local hookedPanel
function ns.HookDBMSettings()
    local panel=_G.DBM_GUI_OptionsFrame
    if panel and panel~=hookedPanel then
        panel:HookScript("OnHide",ns.SyncFixate)
        hookedPanel=panel
    end
end

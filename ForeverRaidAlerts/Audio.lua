local _, ns = ...

-- Each entry is an audible action, a DBM default (false), or a protected
-- target display (text only). Never assign a personal instruction by timer.
local cues = {
    tank="defensive", heal="aesoon", kick="kickcast", front="frontal", tail="watchstep",
    poison="dispelnow", squall="justrun", smash="runaway", totems="attacktotem",
    four="phasechange", adds="killmob", souls="killmob",
}
local raidCues = {
    [1250316]="mobsoon", [1250381]=false, [1271848]=false, [1315307]=false,
    [1290729]=false, [1291019]="phasechange", [1272758]=false,
    [1271351]=false, [1286114]="aesoon", [1271352]=false, [1288490]="beamincoming",
    [1288850]=false, [1285990]=false, [1258277]=false, [1258572]="breathsoon",
    [1263086]=false, [1263129]=false, [1289435]=false, [1289129]="aesoon",
    [1270262]=false, [1315237]="breathsoon", [1269045]=false, [1269585]=false,
    [1269624]=false, [1269868]="slamincoming", [1269904]=false, [1302131]=false,
    [1302623]="slamincoming",
}

function ns.SoundPolicy(action)
    if action.timerOnly or action.kind=="target" then return "text" end
    if action.personal then return "personal",action.voice end
    if action.kind=="info" then return "raid",raidCues[action.spell] end
    return "special",cues[action.kind] or action.voice
end

function ns.OnConfirmation(action)
    local k=action.kind
    return action.step~=nil or action.eventOnly or k=="kick" or k=="target" or k=="four" or k=="totems" or k=="adds" or k=="poison"
        or action.spell==1291019 or action.spell==1250316 or action.spell==1306438 or action.spell==1250387
end

-- The same resolver serves normal alerts, Listen, and native aura registration.
function ns.ResolveSound(action)
    local category,cue=ns.SoundPolicy(action)
    local opts=DBM.Options
    if category=="text" or not DBM:IsEnabled() or opts.SilentMode or opts.HideDBMWarnings then return nil,"muted" end
    local replace, fallback
    if category=="raid" then
        if opts.DontShowBossAnnounces then return nil,"muted" end
        replace,fallback=opts.VPReplacesAnnounce,opts.RaidWarningSound
    else
        if opts.DontPlaySpecialWarningSound or (category=="personal" and opts.DontPlayPrivateAuraSound) then return nil,"muted" end
        replace,fallback=opts.VPReplacesSADefault,opts.SpecialWarningSound
    end
    if cue and replace and DBM.GetVoiceOverrideSound then
        local file=DBM:GetVoiceOverrideSound("voice",cue)
        if file then return file,"voice" end
    end
    if not DBM:IsNoneValue(fallback) and DBM:ValidateSound(fallback,false,true) then return fallback,"defaultSound" end
    return nil,"muted"
end

function ns.PlayAlertSound(action)
    local file,mode=ns.ResolveSound(action)
    if file then DBM:PlaySoundFile(file,nil,true) end
    return mode
end

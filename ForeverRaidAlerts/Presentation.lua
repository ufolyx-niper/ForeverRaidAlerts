local addon, ns = ...
local cache = {}
function ns.Display(boss)
    local prefix = addon .. "_" .. boss.raid.map .. "_" .. boss.id
    local view = cache[prefix]
    if not view then
        local mod = DBM:NewMod(prefix, addon)
        mod:SetZone(boss.raid.map)
        view = {mod = mod, actions = {}}
        cache[prefix] = view
    end
    return view, prefix
end

function ns.Output(boss, action, caster)
    local view, prefix = ns.Display(boss)
    local key = prefix .. "_" .. action.key .. (caster and "_"..caster or "")
    if not view.actions[key] then
        local text = action.kind and ns.WarningText(action) or ns.Label(action)
        local timerText = (ns.chinese and "预计 · " or "Estimated · ") .. (action.duration and ns.L.enrage or ns.SpellName(action))
        if caster and #action.lanes>1 and not action.eventOnly then
            local source = caster==254160 and (ns.chinese and "艾兰德拉" or "Aelandra")
                or (ns.chinese and "希兰德里斯" or "Sylandris")
            timerText = timerText .. " · " .. source
            text = text .. " · " .. source
        end
        local mod = view.mod
        local icon=action.spell or (action.kind=="souls" and 1269555 or nil)
        mod.localization:SetWarningLocalization({[key] = text})
        mod.localization:SetTimerLocalization({[key] = timerText})
        view.actions[key] = {
            timer = mod:NewTimer(action.duration or action.at or 5, key, icon, true, false, 2),
        }
        local item=view.actions[key]
        if action.spell==1297517 then
            local groundKey=key.."_ground"
            mod.localization:SetWarningLocalization({[groundKey]=ns.L.heatedGround})
            item.ground=mod:NewAnnounce(groundKey,3,22191,true,false,0)
        end
        if action.kind=="info" or action.kind=="target" then
            item.warning=mod:NewAnnounce(key,3,action.spell,true,false,0)
        else
            item.warning=mod:NewSpecialWarning(key,true,false,nil,1,nil,nil,icon)
            -- Keep DBM's visual/flash settings; Audio.lua owns the single sound.
            item.warning.sound=false
        end
        if action.kind=="target" then
            local targetKey=key.."_target"
            local message
            if action.spell==1302770 then
                message=ns.chinese and "雪球点名：%s，横移躲开" or "Snowball on %s: sidestep"
            else
                message=ns.SpellName(action) .. (ns.chinese and "点名：%s" or " on %s")
            end
            mod.localization:SetWarningLocalization({[targetKey]=message})
            item.target=mod:NewAnnounce(targetKey,3,action.spell,true,false,0)
        end
        local category,cue=ns.SoundPolicy(action)
        if action.kind=="tank" or action.kind=="heal" or action.kind=="front" or action.kind=="tail" or action.kind=="smash"
            or (category=="raid" and cue and not ns.OnConfirmation(action)) then
            local observedKey=key.."_observed"
            mod.localization:SetWarningLocalization({[observedKey]=ns.SpellName(action)})
            item.observed=mod:NewAnnounce(observedKey,3,action.spell,true,false,0)
        end
    end
    return view.actions[key]
end

function ns.CastOutput(boss, action, caster)
    local view,prefix=ns.Display(boss)
    local key=prefix.."_"..action.key.."_"..caster.."_cast"
    if not view.actions[key] then
        local name=action.step and ns.WarningText(action) or ns.SpellName(action)
        view.mod.localization:SetTimerLocalization({[key]=(ns.chinese and "施法：" or "Casting: ")..name})
        view.actions[key]={timer=view.mod:NewTimer(2,key,action.spell,true,false,3)}
    end
    return view.actions[key]
end

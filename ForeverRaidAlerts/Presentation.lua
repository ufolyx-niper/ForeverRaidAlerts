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

function ns.Output(boss, action)
    local view, prefix = ns.Display(boss)
    local key = prefix .. "_" .. action.key
    if not view.actions[key] then
        local text = ns.Label(action)
        local mod = view.mod
        mod.localization:SetWarningLocalization({[key] = text})
        mod.localization:SetTimerLocalization({[key] = action.duration and ns.L.enrage or text})
        view.actions[key] = {
            timer = mod:NewTimer(action.duration or action.at, key, action.spell, true, false, 2),
            warning = mod:NewSpecialWarning(key, true, false, nil, 1, action.voiceVersion, nil, action.spell),
        }
    end
    return view.actions[key]
end

function ns.Owner(boss, action)
    if DBM:GetModByName(boss.upstream) then return "upstream" end
    for _, mod in ipairs(DBM.Mods) do
        if mod.encounterId == boss.id then return "upstream" end
    end
    for _, pack in ipairs(DBM.AddOns) do
        if pack.modId ~= "DBM-Raids-Vanilla" then
            for _, map in ipairs(pack.mapId or {}) do
                if map == boss.raid.map then return "unknown" end
            end
        end
    end
    local api = C_AddOns
    if not (api and api.DoesAddOnExist and api.GetAddOnEnableState and
            api.IsAddOnLoaded and api.GetAddOnMetadata) then return "unknown" end
    local pack = "DBM-Raids-Vanilla"
    if not api.DoesAddOnExist(pack) then return "local" end
    local loaded = api.IsAddOnLoaded(pack)
    if not loaded and ns.playerGUID and api.GetAddOnEnableState(pack, ns.playerGUID) == 0 then return "local" end
    local version = api.GetAddOnMetadata(pack, "Version")
    if version == "r837" and boss.raid.map == 249 then return "upstream" end
    if version and action.gaps and action.gaps[version] then return "local" end
    return "unknown"
end

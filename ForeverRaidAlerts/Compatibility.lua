local _,ns=...
local vanilla,forever="DBM-Raids-Vanilla","DBM-Raids-Forever"
local packs={forever,vanilla}

local function covers(pack,map,version)
    if not map then return true end
    if pack==forever then return map==2981 or map==3052 end
    if map==249 then return true end
    local release=type(version)=="string" and tonumber(version:match("^r(%d+)$"))
    return (not release or release<840) and (map==2981 or map==3052)
end

local function status(pack,map)
    if pack==forever and not covers(pack,map) then return end
    local api=C_AddOns
    if not (api and api.DoesAddOnExist and api.GetAddOnEnableState and api.IsAddOnLoaded and api.GetAddOnMetadata) then return "unknown" end
    local exists=api.DoesAddOnExist(pack)
    if issecretvalue and issecretvalue(exists) then return "unknown" end
    if not exists then return end
    local version=api.GetAddOnMetadata(pack,"Version")
    if issecretvalue and issecretvalue(version) then version=nil end
    if not covers(pack,map,version) then return end
    if not ns.playerGUID then return "unknown" end
    local state=api.GetAddOnEnableState(pack,ns.playerGUID)
    if issecretvalue and issecretvalue(state) then return "unknown" end
    if state==2 then return "enabled",version end
    if state~=0 then return "unknown" end
    local loaded=api.IsAddOnLoaded(pack)
    if issecretvalue and issecretvalue(loaded) then return "unknown" end
    if loaded then return "reload",version end
end

-- Only this audited Forever branch has neither native personal aura
-- registrations nor a bespoke cast handler once its boss module is disabled.
local function r840Onyxia()
    if not DBM:IsForever() or not DBM.IsRestricted or not DBM:IsRestricted() then return end
    local loaded=C_AddOns.IsAddOnLoaded(vanilla)
    if (issecretvalue and issecretvalue(loaded)) or not loaded then return end
    local mod=DBM:GetModByName("OnyxiaVanilla")
    if mod and mod.id=="OnyxiaVanilla" and mod.modId==vanilla and mod.encounterId==1084
        and mod.Options and type(mod.Options.Enabled)=="boolean" then
        -- Development builds can keep r840 metadata while adding zone-bound
        -- native alerts independent of the boss module's Enabled checkbox.
        local bindings=mod.pendingPASoundsByZone and mod.pendingPASoundsByZone[249]
        if (bindings and next(bindings)) or (mod.paSounds and next(mod.paSounds)) then return nil,true end
        return mod
    end
end

function ns.ConflictText(map)
    local lines={}
    local enabled,reload,onyxia=false,false,false
    for _,pack in ipairs(packs) do
        local state,version=status(pack,map)
        if pack==vanilla and version=="r840" and state=="enabled" then
            local mod,native=r840Onyxia()
            if not native then state=nil end
            if mod and mod.Options.Enabled then
                lines[#lines+1]=ns.L.onyxiaInstructions
                onyxia=true
            end
        end
        if state=="enabled" or state=="reload" then
            local name=ns.L[pack==forever and "foreverPack" or "vanillaPack"].." ("..pack..")"
            lines[#lines+1]=ns.L[state=="enabled" and "packEnabled" or "packReload"]:format(name)
            if state=="enabled" then enabled=true else reload=true end
        end
    end
    if #lines>0 then
        if enabled then lines[#lines+1]=ns.L.packInstructions
        elseif reload then lines[#lines+1]=ns.L.reloadInstructions end
        return table.concat(lines,"\n"),onyxia and not enabled and not reload
    end
end

function ns.Owner(boss,action)
    local legacyState,legacyVersion=status(vanilla,boss.raid.map)
    local stock=DBM:GetModByName(boss.upstream)
    local disabled
    if boss.id==1084 and boss.raid.map==249 and legacyState=="enabled" and legacyVersion=="r840" then
        local mod=r840Onyxia()
        if mod and mod.Options.Enabled==false then disabled=mod end
    end
    local audited=legacyVersion=="r837" and boss.id==1084 and boss.raid.map==249 and DBM:IsForever() and DBM.IsRestricted and DBM:IsRestricted()
    local function stub(mod)
        return audited and mod==stock and mod.modId==vanilla and mod.id=="OnyxiaVanilla" and mod.encounterId==1084
    end
    if stock and stock~=disabled and not stub(stock) then return "upstream" end
    for _,mod in ipairs(DBM.Mods) do
        if mod.encounterId==boss.id and mod~=disabled and not stub(mod) then return "upstream" end
    end
    for _,pack in ipairs(DBM.AddOns) do
        if pack.modId~=vanilla and pack.modId~=forever then
            for _,map in ipairs(pack.mapId or {}) do if map==boss.raid.map then return "unknown" end end
        end
    end
    if status(forever,boss.raid.map) then return "unknown" end
    if not legacyState or disabled or audited or (legacyVersion and action.gaps and action.gaps[legacyVersion]) then return "local" end
    return "unknown"
end

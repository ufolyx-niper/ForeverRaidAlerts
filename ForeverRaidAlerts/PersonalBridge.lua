local _,ns=...
-- Optional compatibility only. Never change the other addon's options or its
-- global registration state. Do not inspect individual aura buttons.
local owner,hidden,blocked,scheduled,hooked
local decision="unknown"
local function mark(reason)
    decision=reason
    ns.Diag("bridge",reason)
end
function ns.BridgeDiagnostics() mark(decision) end
local function restore(state,opts)
    if not hidden then return end
    if not state or state~=owner or state.container~=hidden then return end
    if state.initialized==false or opts.PrivateAurasPlayerEnabled2==false or opts.DontShowPrivateAuraFrame then
        owner,hidden=nil,nil
        return
    end
    if state.initialized~=true or state.unit~="player" then return end
    ns.Diag("bridgeAction","restorePending")
    if not pcall(hidden.Show,hidden) then blocked=true;ns.Diag("bridgeError","restoreFailed");return end
    owner,hidden,blocked=nil,nil,nil
    ns.Diag("bridgeAction","restored")
end

local function sync(force)
    local other=_G.DBM
    local handler=other and other.Auras
    local opts=other and other.Options
    local state=handler and handler.AuraTrackingState and handler.AuraTrackingState.player
    if not handler or not opts then mark("missing");return end
    if not ns.db or not ns.db.personalBridge then mark("disabled");restore(state,opts);return end
    if handler~=hooked and type(hooksecurefunc)=="function" and type(handler.RegisterAllUnits)=="function" then
        hooksecurefunc(handler,"RegisterAllUnits",ns.BridgeLater)
        if type(handler.OnSettingsChange)=="function" then hooksecurefunc(handler,"OnSettingsChange",ns.BridgeLater) end
        hooked=handler
    end
    if hidden and state and (state~=owner or hidden~=state.container) then
        -- A replacement is not ours to show. No writes to a stale object.
        hidden,owner=nil,nil
    end
    local c=state and state.container
    local limit=state and state.settings and state.settings.Limit
    local reason
    if force or blocked then reason="blocked"
    elseif hooked~=handler then reason="unhooked"
    elseif not c or state.unit~="player" or state.initialized~=true then reason="unready"
    elseif handler.IsInPreview then reason="preview"
    elseif opts.DontShowPrivateAuraFrame or opts.PrivateAurasPlayerEnabled2~=true then reason="foreignOff"
    elseif type(limit)~="number" or limit<1 or limit>ns.PersonalBridgeLimit() then reason="capacity"
    elseif not ns.PersonalReady() then reason="ineligible" end
    if reason then mark(reason);restore(state,opts);return end
    if InCombatLockdown() then mark("combat");return end
    if c:IsProtected() then mark("protected");return end
    if not c:IsShown() then mark(hidden==c and "taken" or "hidden");return end
    if not (type(c.Show)=="function" and type(c.Hide)=="function") then mark("unsupported");return end
    owner,hidden=state,c
    if not pcall(c.Hide,c) then ns.Diag("bridgeError","hideFailed");error("hide") end
    mark("taken")
    ns.Diag("bridgeAction","taken")
end
function ns.SyncBridge(force)
    local prior=hidden
    if not pcall(sync,force) then
        ns.Diag("bridgeError","syncFailed")
        blocked=true
        pcall(sync,true)
    end
    if prior~=hidden and ns.Recording() then ns.PersonalDiagnostics() end
end
function ns.HasBridge() return hidden~=nil end
function ns.BridgeLater()
    if (not hidden and not ns.db) or scheduled or not (C_Timer and C_Timer.After) then return end
    scheduled=true
    local ok=pcall(C_Timer.After,0,function() scheduled=nil;ns.SyncBridge() end)
    if not ok then scheduled=nil end
end
ns.On("ADDON_LOADED",function(_,name)
    if name=="DBM-Core" then ns.BridgeLater() end
end)
ns.On("PLAYER_LOGIN",function() ns.SyncBridge() end)
ns.On("PLAYER_ENTERING_WORLD",function() ns.SyncBridge() end)
ns.On("PLAYER_REGEN_ENABLED",function()
    if not hidden then blocked=nil end
    ns.SyncBridge()
end)


local _, ns = ...

-- Debuff icon bars. The game draws every icon, stack count and remaining time; this file only creates the containers
-- and names the unit, the filters and the layout. Constraints:
--  * Nothing is read back from a container or a button. The only query on a container is HasAuraGroup (configuration).
--  * Every interface call is inside pcall. Entry points, event callbacks, timer callbacks and initializeFrame are
--    wrapped as a whole, and the top level of this file cannot raise.
--  * No sound, text, instruction or recorder row is derived from anything shown here.

local MAPS = { [2981] = true, [3052] = true, [249] = true }
local ORDER = { "self", "co1", "co2", "extra" }
local YOFF = { self = 0, co1 = 0, co2 = -38 }
local SIZE, SPACING, LINE = 36, 2, 302       -- 8 icons of 36 with 7 gaps of 2
local MAX_ERRORS, MAX_REDO, MAX_CREATE = 5, 5, 3
local PRIORITY = { off = 1, away = 2, noapi = 3, suspended = 4, waiting = 5, nounit = 6, failed = 7, degraded = 8, ready = 9 }
-- Container methods used by the configuration; one missing method makes the whole feature unavailable.
local REQUIRED = { "SetEnabled", "Hide", "Show", "ClearAllPoints", "SetParent", "SetSize", "SetPoint", "SetUnit",
    "SetFlowLayoutAxis", "SetFlowLayoutAnchorPoint", "SetFlowLayoutGrowthDirection", "SetFlowLayoutMaximumLineSize",
    "HasAuraGroup", "SetAuraGroupCandidateFilters", "AddAuraGroup" }

-- Per row: state, container, enabled/shown (what this file last wrote), cleanup (deactivation still owed), dirty (roster may
-- have changed), unready (a button lacks a required region), redo (rounds used), fails (creation failures in a row), dead.
local rows = {}
for _, name in ipairs(ORDER) do rows[name] = { name = name, state = "off", dirty = true, fails = 0, redo = 0 } end
local buttons = setmetatable({}, { __mode = "k" })     -- button -> { row, icon, cooldown, iconBound, cdBound, ... }
local errors, apiDead, apiChecked, timerPending, lastRole = 0, false, false, false, nil
local enums, lastError, lastDiag

-- Only the step name is recorded, never a value; at most MAX_ERRORS rows per login.
local function noteError(step,row)
    ns.Diag(row and row.."Error" or "auraError",step)
    lastError=step
    if errors >= MAX_ERRORS then return end
    errors = errors + 1
    if ns.Rec then pcall(ns.Rec, "aurabar", "error", step) end
end
local function guard(step, fn, ...)
    local ok = pcall(fn, ...)
    if not ok then
        local object,entry=...
        local row=type(entry)=="table" and buttons[object]==entry and entry.row
        noteError(step,row)
    end
    return ok
end

-- Enum values are taken once at load, inside pcall; a missing one makes the feature unavailable (noapi).
do
    local ok, e = pcall(function()
        local axis = AnchorUtil.FlowLayoutAxis.Horizontal
        local right = AnchorUtil.FlowDirection.Right
        local down = AnchorUtil.FlowDirection.Down
        if axis == nil or right == nil or down == nil then return nil end
        return { axis = axis, right = right, down = down, up = AnchorUtil.FlowDirection.Up }
    end)
    if ok then enums = e end
end

local function opt(key)
    local t = ns.db and ns.db.auraBar
    if type(t) ~= "table" then return nil end
    return t[key]
end

-- Entries from the raid logs are candidates only. A non-secret reading out of
-- combat is not sufficient; the base classification must be NeverSecret.
local extraIDs={
    [2981]={1313330,1258753,1258971,1289126,1289131,1270810},
    [3052]={1293537,1303673,1305350},
}
local excludes={57723,80354,57724,390435,264689,160455,95809,124255,71041,206151}
local function personal(name) return name=="self" or name=="extra" end
function ns.PersonalMode()
    local v=ns.db.personalMode
    if v=="standard" or v=="all" or v=="strict" then return v end
    return "standard"
end
local function allowedIDs(map)
    local ids=extraIDs[map]
    local fn=C_Secrets and C_Secrets.GetSpellAuraSecrecy
    local never=Enum and Enum.SecrecyLevel and Enum.SecrecyLevel.NeverSecret
    if not ids or not fn or never==nil then return end
    local result={}
    for _,id in ipairs(ids) do
        local ok,value=pcall(fn,id)
        if ok and ns.pub(value)==never then result[id]=true end
    end
    if next(result) then return result end
end
-- Decide once before binding either row. On these two maps a player-sourced
-- encounter debuff can be rejected by an ID allow-list. When any entry
-- cannot be filtered exactly, keep HARMFUL and the noise exclusions, and
-- leave the source unrestricted. Never run a second row in that mode.
local function selectPersonal(map)
    local mode=ns.PersonalMode()
    local ids
    if mode=="standard" and ns.db.personalExtra and extraIDs[map] then
        ids=allowedIDs(map)
        if map==2981 or map==3052 then
            for _,id in ipairs(extraIDs[map]) do
                if not ids or not ids[id] then return "inclusive",nil end
            end
        end
    end
    return mode,ids
end
local function filtersFor(r)
    if not personal(r.name) then
        if opt("bossOnly")~=false then return {isBossOrRoleAura=true} end
        return {isFromPlayerOrPlayerPet=false}
    end
    if r.name=="extra" then return {isFromPlayerOrPlayerPet=true,includeSpellIDs=r.ids} end
    local mode=r.selection or ns.PersonalMode()
    if mode=="strict" then return {isBossOrRoleAura=true} end
    local filters={excludeSpellIDs={}}
    for _,id in ipairs(excludes) do filters.excludeSpellIDs[id]=true end
    if mode=="standard" then filters.isFromPlayerOrPlayerPet=false end
    return filters
end

-- Instance membership is independent of encounter data, group size and
-- combat state. A protected map id cannot suppress the basic personal row.
local function inPve()
    if type(IsInInstance)~="function" then return false end
    local ok,inside,kind=pcall(IsInInstance)
    if not ok then return false end
    inside=ns.pub(inside)
    if inside~=true and inside~=1 then return false end
    kind=ns.pub(kind)
    return kind=="party" or kind=="raid" or kind=="scenario"
end
local function knownMap()
    local ok,map=pcall(ns.CurrentMap)
    if ok then return ns.pub(map) end
end
-- Reserve the ninth slot on the side nearest screen centre. The original
-- eight positions and the space above the other tank are left untouched.
function ns.IndependentBonusX()
    return ns.db.anchors.aura.x>0 and -38 or 304
end
local function wanted(r)
    if not ns.db or not ns.db.enabled then return false,"off" end
    if opt(personal(r.name) and "self" or "cotank")==false then return false,"off" end
    if personal(r.name) then
        if not inPve() then return false,"away" end
        if r.name=="self" then return true end
        if not ns.db.personalExtra or ns.PersonalMode()~="standard" then return false,"off" end
        local map=knownMap()
        if not map or not extraIDs[map] then return false,"away" end
        if rows.self.selection=="inclusive" then return false,"off" end
        if r.map~=map then return false,"waiting" end
        if not r.ids then return false,"noapi" end
    elseif not MAPS[knownMap()] then return false,"away" end
    return true
end

-- Restricted: anything that cannot be confirmed counts as restricted (a missing, throwing or protected answer included).
local function selfRestricted()
    local ok, r = pcall(InCombatLockdown)
    if not ok or ns.pub(r) ~= false then return true end
    local chat = C_ChatInfo and C_ChatInfo.InChatMessagingLockdown
    if type(chat) == "function" then
        local okc, v = pcall(chat)
        if not okc or ns.pub(v) ~= false then return true end
    end
    local secret = C_Secrets and C_Secrets.ShouldAurasBeSecret
    if type(secret) ~= "function" then return true end
    local oks, s = pcall(secret)
    return not oks or ns.pub(s) ~= false
end
local function coRestricted()
    if selfRestricted() then return true end
    local fn = ns.AuraRestricted
    if type(fn) ~= "function" then return true end
    local ok, r = pcall(fn)
    return not ok or r ~= false
end

-- Container method call; what was written is remembered here, never read from the container.
local function cm(r, name, ...)
    local c = r.container
    c[name](c, ...)
    if name == "SetEnabled" then r.enabled = ((...) == true)
    elseif name == "Show" then r.shown = true
    elseif name == "Hide" then r.shown = false end
end

-- 4.2: both calls run on their own; a failure of either leaves the cleanup owed for the next refresh.
local function deactivate(r, force)
    if not r.container then r.cleanup = false; return end
    if not force and r.enabled == false and r.shown == false and not r.cleanup then return end
    local ok1 = pcall(cm, r, "SetEnabled", false)
    local ok2 = pcall(cm, r, "Hide")
    r.cleanup = not (ok1 and ok2)
    if r.cleanup then noteError("deactivate",r.name) end
end

local function fail(r, step)
    noteError(step,r.name)
    deactivate(r, true)
    r.state, r.unit = "failed", nil
end

local function markDirty()
    rows.co1.dirty, rows.co2.dirty = true, true
end

local refresh

-- One ordinary refresh one frame later.
local function schedule()
    if timerPending then return end
    timerPending = true
    local ok = pcall(C_Timer.After, 0, function()
        timerPending = false
        refresh("timer")
    end)
    if not ok then timerPending = false; noteError("timer") end
end

------------------------------------------------------------------ buttons (4.5)

local function stepSize(button, e)
    button:SetSize(SIZE, SIZE)
    e.sized = true
end
local function stepIcon(button, e)
    if not e.icon then e.icon = button:CreateTexture(nil, "ARTWORK") end
    e.icon:SetAllPoints(button)
    button:SetIcon(e.icon)
    e.iconBound = true
end
local function stepCooldown(button, e)
    if not e.cooldown then e.cooldown = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate") end
    local cd = e.cooldown
    cd:SetAllPoints(button)
    cd:SetReverse(true)
    cd:SetDrawEdge(false)
    cd:SetDrawBling(false)
    cd:SetHideCountdownNumbers(not e.fallback)
    cd:Show()
    button:SetDurationCooldown(cd)
    e.cdBound = true
end
local function stepLayer(button, e)
    -- a child of the cooldown frame is drawn above the cooldown sweep
    local layer = CreateFrame("Frame", nil, e.cooldown or button)
    e.layer = layer
    layer:SetAllPoints(button)
end
local function stepCount(button, e)
    local fs = (e.layer or button):CreateFontString(nil, "OVERLAY")
    fs:SetFont(ns.FontPath(), e.large and 11 or 14, "OUTLINE")
    fs:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -1, 1)
    fs:Show()
    e.count = fs
    button:SetApplicationCount(fs, {})
end
local function stepTime(button, e)
    local fs = e.time or (e.layer or button):CreateFontString(nil, "OVERLAY")
    fs:SetFont(ns.FontPath(), e.large and 16 or 13, "OUTLINE")
    fs:SetPoint("CENTER", button, "CENTER", 0, 0)
    e.time = fs
    local binding = C_DurationUtil.CreateDurationTextBinding()
    binding:SetFontString(fs)
    local curve = C_CurveUtil.CreateColorCurve()
    curve:SetType(Enum.LuaCurveType.Step)
    curve:ClearPoints()
    local threshold=e.large and ns.db.personalRed or 0
    if threshold>0 then
        curve:AddPoint(0, CreateColor(1,.36,.22,1))
        curve:AddPoint(threshold, CreateColor(1,1,1,1))
    else curve:AddPoint(0, CreateColor(1, 1, 1, 1)) end
    binding:SetTextColorCurve(curve, Enum.DurationTextBindingProperty.RemainingDuration)
    local formatter = C_StringUtil.CreateNumericRuleFormatter()
    local bp={{threshold=.01,format=""},{threshold=.011,format=threshold>0 and "%0.1f" or "%d"}}
    if threshold>0 then bp[3]={threshold=threshold,format="%d"} end
    formatter:SetBreakpoints(bp)
    binding:SetFormatter(formatter)
    button:SetDurationText(fs, { binding = binding })
end

-- Steps 1 and 2 (size, icon and cooldown bindings) are required and flagged; 3 to 7 are decoration, each on its own.
-- Only the first call for a button does anything: recovery of a cached button belongs to the refresh (redoRow), which is
-- limited to unrestricted moments and to MAX_REDO rounds per row.
local function initButton(rowName, button)
    if type(button) ~= "table" or buttons[button] then return end
    local e = { row = rowName, large=personal(rowName) and ns.db.joint }
    buttons[button] = e
    guard("size", stepSize, button, e)
    guard("icon", stepIcon, button, e)
    guard("cooldown", stepCooldown, button, e)
    guard("layer", stepLayer, button, e)
    guard("count", stepCount, button, e)
    if not guard("time", stepTime, button, e) and e.cooldown then
        -- fallback: the cooldown frame's own countdown numbers (whether they show is untested)
        guard("fallback", function() e.fallback = true; e.cooldown:SetHideCountdownNumbers(false) end, button, e)
    end
    guard("motion", function() button:SetMouseMotionEnabled(true) end)
    if not (e.sized and e.iconBound and e.cdBound) then
        local r = rows[rowName]
        if r then
            if rowName=="self" and ns.HasBridge and ns.HasBridge() then ns.BridgeLater() end
            r.unready = true      -- a health flag only; the row state is decided in the refresh
            if r.redo < MAX_REDO then schedule() end
        end
    end
end

-- Repeats the missing required steps of the cached buttons of one row. Returns whether something is still missing.
local function redoRow(r)
    local missing = false
    for button, e in pairs(buttons) do
        if e.row == r.name then
            if not e.sized then guard("redo_size", stepSize, button, e) end
            if not e.iconBound then guard("redo_icon", stepIcon, button, e) end
            if not e.cdBound then guard("redo_cooldown", stepCooldown, button, e) end
            if not (e.sized and e.iconBound and e.cdBound) then missing = true end
        end
    end
    r.unready = missing
    return missing
end

------------------------------------------------------------------ configuration (4.1)

local function sortValues()
    local method, direction = 1, 1
    pcall(function()
        local m, d = AuraContainerSortMethod, AuraContainerSortDirection
        if type(m) == "table" and m.Default ~= nil then method = m.Default end
        if type(d) == "table" and d.Normal ~= nil then direction = d.Normal end
    end)
    return method, direction
end

local function apiPresent()
    if type(C_AddOns) ~= "table" or type(C_AddOns.LoadAddOn) ~= "function" then return false end
    return enums ~= nil
end

-- Creates the container of a row once. Returns false when the row is not usable now (its state is set here).
local function ensureContainer(r)
    if r.container then return true end
    local ok, c = pcall(function()
        local okl, loaded = pcall(C_AddOns.IsAddOnLoaded, "Blizzard_AuraContainer")
        if not (okl and ns.pub(loaded) == true) then C_AddOns.LoadAddOn("Blizzard_AuraContainer") end
        return CreateFrame("AuraContainer", nil, UIParent, "CustomAuraContainerTemplate")
    end)
    if not ok or not c then
        noteError("create",r.name)
        r.fails = r.fails + 1
        if r.fails >= MAX_CREATE then r.dead = true; r.state = "noapi" else r.state = "failed" end
        return false
    end
    r.fails = 0
    r.container = c
    for _, name in ipairs(REQUIRED) do
        local okm, f = pcall(function() return c[name] end)
        if not okm or type(f) ~= "function" then
            ns.Diag(r.name.."Error","apiMissing")
            apiDead = true
            deactivate(r, true)      -- kept, never used again
            r.state = "noapi"
            return false
        end
    end
    return true
end

local function configure(r, unit)
    if not ensureContainer(r) then return false end
    local anchor = ns.Anchor(personal(r.name) and "aura" or "cotank")
    local joint=personal(r.name) and ns.db.joint
    local extra=r.name=="extra"
    local gap=joint and ns.db.personalGap*36/ns.db.personalSize or SPACING
    local profile=joint and table.concat({ns.db.personalSize,ns.db.personalGap,ns.db.personalRed},"/") or "legacy"
    local capacity=extra and 1 or joint and (r.selection=="inclusive" and 6 or 5) or 8
    if joint then profile=profile.."/"..capacity end
    local changed=r.profile and r.profile~=profile
    local function step(name, fn)
        if pcall(fn) then return true end
        fail(r, name)
        return false
    end
    local filters=filtersFor(r)
    local key="FRA2_"..r.name
    local method, direction = sortValues()
    local name = r.name
    local options = {
        maxFrameCount = capacity, sortMethod = method, sortDirection = direction,
        initializeFrame = function(button) pcall(initButton, name, button) end,
        candidateFilters = filters,
        layout = { elementWidth = SIZE, elementHeight = SIZE, elementSpacing = gap, lineSpacing = gap },
    }
    r.unit = nil
    local c = r.container
    return step("disable", function() cm(r, "SetEnabled", false); cm(r, "Hide") end)
        and step("place", function()
            if not anchor then error("no anchor") end
            cm(r, "ClearAllPoints"); cm(r, "SetParent", anchor); cm(r, "SetSize", SIZE, SIZE)
            if joint then
                cm(r,"SetScale",ns.db.personalSize/36)
                local point=enums.up and "BOTTOMLEFT" or "TOPLEFT"
                cm(r,"SetPoint",point,anchor,point,extra and 36+gap or 0,extra and (enums.up and 2 or -2)*(36+gap) or 0)
            else
                if changed then cm(r,"SetScale",1) end
                cm(r,"SetPoint","TOPLEFT",anchor,"TOPLEFT",extra and ns.IndependentBonusX() or 0,extra and 0 or YOFF[name])
            end
        end)
        and step("unit", function()
            cm(r, "SetUnit", unit); cm(r, "SetFlowLayoutAxis", enums.axis); cm(r, "SetFlowLayoutAnchorPoint", joint and enums.up and "BOTTOMLEFT" or "TOPLEFT")
            cm(r, "SetFlowLayoutGrowthDirection", enums.right, joint and enums.up or enums.down); cm(r, "SetFlowLayoutMaximumLineSize", joint and 72+gap+.01 or LINE)
        end)
        and step("group", function()
            if c:HasAuraGroup(key) then
                if changed then
                    c:SetAuraGroupMaxFrameCount(key,options.maxFrameCount)
                    c:SetAuraGroupLayout(key,options.layout)
                    for b,e in pairs(buttons) do
                        if e.row==name then
                            e.large=joint
                            if e.count then e.count:SetFont(ns.FontPath(),joint and 11 or 14,"OUTLINE") end
                            if e.time then guard("time",stepTime,b,e) end
                        end
                    end
                end
                c:SetAuraGroupCandidateFilters(key, filters)
            else c:AddAuraGroup(key, "HARMFUL", options) end
            r.profile=profile
            r.applied,r.capacity=r.selection,capacity
        end)
        and step("show", function() cm(r, "Show"); cm(r, "SetEnabled", true) end)
        and step("preview", function() if ns.unlocked then cm(r, "Hide") end end)
end

------------------------------------------------------------------ the refresh (4)

local function stepRow(r)
    local want, why = wanted(r)
    if not want then
        if r.name=="extra" then r.boundMap=nil end
        deactivate(r)
        r.state, r.unit = why, nil
        return
    end
    if not apiChecked then
        apiChecked = true
        if not apiPresent() then apiDead = true end
    end
    if apiDead or r.dead then
        deactivate(r)
        r.state = "noapi"
        return
    end
    local isSelf = personal(r.name)
    if isSelf and selfRestricted() or (not isSelf and coRestricted()) then
        if isSelf then
            if r.name=="extra" and r.boundMap~=r.map then
                deactivate(r)
                r.state="waiting"
                return
            end
            if r.state ~= "ready" then r.state = "waiting" end
        elseif r.dirty then
            deactivate(r)
            r.state = (r.state == "ready" or r.state == "suspended") and "suspended" or "waiting"
        elseif r.state ~= "ready" and r.state ~= "nounit" then
            r.state = "waiting"
        end
        return
    end
    local unit = "player"
    if not isSelf then
        local ok, list = pcall(ns.CoTanks)
        if not ok or type(list) ~= "table" then
            noteError("cotanks")
            deactivate(r)
            r.state, r.unit = "failed", nil
            return
        end
        unit = list[r.name == "co1" and 1 or 2]
        if type(unit) ~= "string" then
            deactivate(r)
            r.state, r.unit, r.dirty = "nounit", nil, false
            return
        end
    end
    local retry = r.unready and r.redo < MAX_REDO      -- flagged before this refresh began
    if configure(r, unit) then
        if r.name=="extra" then r.boundMap=r.map end
        r.state, r.unit, r.dirty = "ready", unit, false
        if retry then
            r.redo = r.redo + 1
            if redoRow(r) and r.redo < MAX_REDO then schedule() end
        end
    end
end

-- A ready row is shown when the positions are locked and hidden while they are unlocked (the samples take its place).
local function reconcile(r)
    if not r.container or r.state ~= "ready" or r.enabled ~= true then return end
    if ns.unlocked then
        if r.shown ~= false and not pcall(cm, r, "Hide") then fail(r, "preview") end
    elseif r.shown ~= true and not pcall(cm, r, "Show") then
        fail(r, "show")
    end
end

refresh = function(why)
    local ok = pcall(function()
        if not ns.db then return end
        local role = ns.db.role
        if not selfRestricted() then
            local map=knownMap()
            rows.self.selection,rows.extra.ids=selectPersonal(map)
            rows.extra.map=map
        end
        if role ~= lastRole then lastRole = role; markDirty() end     -- any change of the effective role, whoever made it
        for _, name in ipairs(ORDER) do
            if rows[name].cleanup then guard("cleanup", deactivate, rows[name], true) end
        end
        for _, name in ipairs(ORDER) do guard("row", stepRow, rows[name]) end
        for _, name in ipairs(ORDER) do guard("show", reconcile, rows[name]) end
        if ns.TargetLayout then guard("targets", ns.TargetLayout) end
        if ns.OptionsRefresh then guard("options", ns.OptionsRefresh) end
    end)
    if not ok then noteError("refresh") end
    if ns.SyncBridge then pcall(ns.SyncBridge,not ok) end
    if ns.Recording() then ns.PersonalDiagnostics() end
end
function ns.AuraBarRefresh(why)
    refresh(why)
    if ns.RaidListRefresh then ns.RaidListRefresh(why) end
end
-- Log the configured route, never the contents or visibility of a button.
function ns.PersonalDiagnostics(start)
    local r=rows.self
    local status=ns.AuraBarStatus("self")
    local applied=r.enabled and r.shown and r.applied or "inactive"
    local bridge=ns.HasBridge() and "held" or "free"
    local extra=ns.AuraBarStatus("extra")
    ns.Diag("master",ns.db.enabled and "on" or "off")
    ns.Diag("requested",ns.PersonalMode())
    ns.Diag("selfSwitch",opt("self")==false and "off" or "on")
    ns.Diag("bridgeSwitch",ns.db.personalBridge and "on" or "off")
    ns.Diag("personal",status)
    ns.Diag("filter",applied)
    ns.Diag("supplement",ns.db.personalExtra and "on" or "off")
    ns.Diag("extra",extra)
    ns.Diag("co1",ns.AuraBarStatus("co1"))
    ns.Diag("co2",ns.AuraBarStatus("co2"))
    ns.Diag("ownership",bridge)
    local signature=table.concat({status,applied,extra,bridge,lastError or "-"},"/")
    if start or signature~=lastDiag then
        ns.Count("personal:state:"..status)
        ns.Count("personal:filter:"..applied)
        ns.Count("personal:extra:"..extra)
        ns.Count("personal:bridge:"..bridge)
        if lastError then ns.Count("personal:lastError:"..lastError) end
        lastDiag=signature
    end
end
function ns.PersonalInclusive()
    local r=rows.self
    return r.state=="ready" and r.enabled and r.applied=="inclusive" and not r.cleanup
end
function ns.PersonalBridgeLimit()
    local r=rows.self
    -- Leave a spare slot for additional player effects on the broader route.
    return (r.capacity or 0)-(r.applied=="inclusive" and 1 or 0)
end
function ns.PreviewBonus()
    return ns.db.personalExtra and ns.PersonalMode()=="standard" and rows.extra.state=="ready"
end
function ns.PersonalReady()
    local r=rows.self
    return ns.db and ns.db.enabled and not ns.unlocked and ns.db.personalBridge
        and opt("self")~=false and ns.PersonalMode()~="strict" and ns.AuraBarStatus("self")=="ready"
        and not r.cleanup and not r.dead and not apiDead and r.enabled and r.shown and r.unit=="player"
        and inPve() and ns.Anchor("aura"):IsShown()
end

------------------------------------------------------------------ status for the settings page

local function display(r)
    if r.state == "ready" and r.unready then return "degraded" end
    return r.state
end

-- name: "self", "co1", "co2" or "cotank" (the two rows of the other tank's bar combined)
function ns.AuraBarStatus(name)
    if name ~= "cotank" then
        local r = rows[name]
        return r and display(r) or "off"
    end
    return ns.AuraBarCombine(display(rows.co1), display(rows.co2))
end

-- The combined state of the two other tank rows (a = co1, b = co2); a pure function of the two display states.
function ns.AuraBarCombine(a, b)
    if a == b then return a end
    if b == "nounit" then return a end       -- a free second slot is the normal case
    return (PRIORITY[a] or 0) <= (PRIORITY[b] or 0) and a or b
end

------------------------------------------------------------------ events

local function on(event, fn)
    pcall(ns.On, event, function() guard("event", fn) end)
end
on("PLAYER_REGEN_ENABLED", function() refresh("regen") end)
on("ZONE_CHANGED_NEW_AREA", function() refresh("zone") end)
on("GROUP_ROSTER_UPDATE", function() markDirty(); refresh("roster") end)
on("PLAYER_ROLES_ASSIGNED", function() markDirty(); refresh("roles") end)
-- Own frame: registering an event the client does not know raises. The event arguments are not read.
pcall(function()
    local f = CreateFrame("Frame")
    f:RegisterEvent("ADDON_RESTRICTION_STATE_CHANGED")
    f:SetScript("OnEvent", function() pcall(C_Timer.After, 0, function() refresh("restriction") end) end)
end)

-- Enemy buffs are drawn by the client. A separate parent lets combat change
-- visibility without touching or querying the protected container or its slots.
local targets = {}
local function bind(row, unit, filter)
    local ok, loaded = pcall(C_AddOns.IsAddOnLoaded, "Blizzard_AuraContainer")
    if not ok or ns.pub(loaded) ~= true then C_AddOns.LoadAddOn("Blizzard_AuraContainer") end
    local holder = row.layer or row.host
    local c = CreateFrame("AuraContainer", nil, holder, "CustomAuraContainerTemplate")
    row.container = c
    c:SetEnabled(false)
    c:SetSize(SIZE, SIZE); c:SetPoint("TOPLEFT", holder, "TOPLEFT", filter and 0 or 78, 0)
    c:SetFlowLayoutAxis(enums.axis); c:SetFlowLayoutAnchorPoint("TOPLEFT")
    c:SetFlowLayoutGrowthDirection(enums.right, enums.down); c:SetFlowLayoutMaximumLineSize(226)
    local method, direction = sortValues()
    if filter then
        c:EnableMouse(false)
        if filter=="HARMFUL|PLAYER" and AuraContainerSortMethod then
            method = AuraContainerSortMethod.ExpirationOnly or method
            direction = AuraContainerSortDirection and AuraContainerSortDirection.Normal or direction
        end
    end
    c:AddAuraGroup(filter and "FRA2_frame" or ("FRA2_" .. unit), filter or "HELPFUL", {
        maxFrameCount = filter and 4 or 6, sortMethod = method, sortDirection = direction,
        layout = { elementWidth = SIZE, elementHeight = SIZE, elementSpacing = SPACING, lineSpacing = SPACING },
        initializeFrame = function(button)
            local initialized=pcall(function()
                local e = {}
                stepSize(button, e); stepIcon(button, e); stepCooldown(button, e)
                e.cooldown:SetHideCountdownNumbers(false)
                button:SetMouseMotionEnabled(false)
                if filter then button:SetMouseClickEnabled(false); e.cooldown:EnableMouse(false) end
            end)
            if not initialized and ns.db and ns.db.targetProbe~=false then ns.Monitor("iconError","button") end
        end,
    })
    c:SetUnit(unit); c:Show()
    row.bound = true
end

-- Each construction attempt gets its own layer. A partially registered
-- group must never reappear over its replacement.
local blocked, calling, watchStopped, forbidden, recentWatch
local function hide(slot)
    slot.serial = (slot.serial or 0)+1
    slot.waiting = true
    (slot.layer or slot.host):SetAlpha(0)
end
ns.HideEnemyIcons=hide

local function setup(slot,unit,filter)
    if slot.watch and not forbidden then watchStopped=nil end
    if not slot.bound then
        local layer=CreateFrame("Frame",nil,slot.host)
        slot.host:SetAlpha(1); slot.layer=layer
        layer:SetAllPoints(slot.host); layer:EnableMouse(false); layer:SetAlpha(0)
        bind(slot,unit,filter)
    else slot.container:SetUnit(unit) end
    slot.container:SetEnabled(true)
end

function ns.FrameIcons(slot,unit,filter)
    if not apiPresent() or selfRestricted() or (slot.tries or 0)>=3 or (slot.watch and forbidden) then return false end
    slot.failed=nil
    calling=slot
    local ok=pcall(setup,slot,unit,filter)
    calling=nil
    if ok and not slot.failed then return true end
    if ns.db.targetProbe~=false then ns.Monitor("iconError","bind") end
    if slot.layer then slot.layer:Hide() end
    if slot.container then pcall(function() slot.container:SetEnabled(false) end) end
    slot.tries=(slot.tries or 0)+1
    slot.container,slot.layer,slot.bound=nil,nil,nil
    if slot.tries<3 then
        C_Timer.After(1,function()
            if not slot.bound then ns.Try("frames","repair",ns.FrameRefresh,"repair") end
        end)
    end
    return false
end

local function rebuild(slot,u)
    local c=slot.container
    if u then
        recentWatch=GetTime()
        c:SetUnit(u)
        if watchStopped or ns.pub(c:GetUnit())~=u then return false end
    end
    c:UpdateAllAuras()
    return true
end
local function stopWatch()
    watchStopped=true
    if ns.WatchDenied then ns.WatchDenied() end
end
function ns.RequestIcons(slot,u)
    hide(slot)
    if blocked or not slot.enabled or slot.failed or (slot.watch and watchStopped) then return false end
    calling=slot
    local ok,done=pcall(rebuild,slot,u)
    calling=nil
    if not ok or not done or blocked or slot.failed then
        if ns.db.targetProbe~=false then ns.Monitor("iconError","rebind") end
        slot.failed=true
        if slot.watch then stopWatch() end
        return false
    end
    local serial=slot.serial
    C_Timer.After(0.08,function()
        if serial~=slot.serial or blocked or not slot.enabled or slot.failed or (slot.watch and watchStopped) then return end
        slot.waiting=false
        if slot.visible then (slot.layer or slot.host):SetAlpha(1) end
    end)
    return true
end

local function denied(event,addon,func)
    if ns.pub(addon)~="ForeverRaidAlerts" then return end
    func=ns.pub(func)
    if ns.raidConfiguring then ns.raidConfiguring="denied"; return end
    if calling then
        calling.failed=true
        if not calling.watch then return end
    elseif type(func)=="string" and not (func:find("Aura") or func:find("SetUnit")) then return end
    if (calling and calling.watch) or (type(func)=="string" and func:find("SetUnit"))
        or (recentWatch and GetTime()-recentWatch<=0.25 and not calling) then
        if event=="ADDON_ACTION_FORBIDDEN" then forbidden=true end
        stopWatch()
        return
    end
    if blocked then return end
    blocked=true
    if ns.WatchActive and ns.WatchActive() then stopWatch() end
    for _,slot in pairs(targets) do hide(slot) end
    if ns.FrameDenied then ns.FrameDenied() end
    if not selfRestricted() then
        C_Timer.After(0.5,function()
            if not selfRestricted() then
                blocked=nil
                for _,slot in pairs(targets) do if slot.enabled then slot.waiting=false end end
            end
        end)
    end
end
ns.On("ADDON_ACTION_BLOCKED",denied)
ns.On("ADDON_ACTION_FORBIDDEN",denied)
ns.On("PLAYER_REGEN_ENABLED",function()
    blocked,watchStopped=nil,forbidden
    for _,slot in pairs(targets) do
        if slot.waiting and slot.enabled then slot.failed=nil; ns.RequestIcons(slot) end
    end
end)
for _,u in ipairs({"target","focus"}) do
    ns.On(u=="target" and "PLAYER_TARGET_CHANGED" or "PLAYER_FOCUS_CHANGED",function()
        local slot=targets[u]
        if slot and slot.enabled then ns.RequestIcons(slot) end
    end)
end

function ns.TargetIcons(unit, visible)
    local row = targets[unit]
    if not row then return false end
    local active = visible and row.enabled and not ns.unlocked
    if active and ns.FrameHasBuffs and ns.FrameHasBuffs(unit) then active=false end
    if row.visible ~= active then row.host:SetAlpha(active and not row.waiting and 1 or 0); row.visible = active end
    return active == true and not row.waiting
end

local function prepareIcons(unit, offset)
    local row = targets[unit]
    local want = ns.db.enabled and ns.TrialOn("targetAid") and opt("enemy") ~= false
        and MAPS[ns.CurrentMap()] and ns.Role() == "DAMAGER"
    if not row and want then
        local f = CreateFrame("Frame", nil, ns.Anchor("advice"))
        row = { host = f }; targets[unit] = row
        f:SetAlpha(0); f:SetSize(310, SIZE); f:SetPoint("TOPLEFT", 6, offset)
        local text = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        text:SetPoint("LEFT"); text:SetText(ns.L.advice[unit])
    end
    if row and want and not row.bound and (row.attempts or 0) < 2 then
        row.attempts = (row.attempts or 0) + 1
        if not pcall(bind, row, unit) then
            if ns.db.targetProbe~=false then ns.Monitor("iconError",unit=="target" and "target" or "focus") end
            if row.container then
                pcall(cm, row, "SetEnabled", false); pcall(cm, row, "Hide")
            end
        end
    end
    if row and row.bound and row.enabled ~= (want == true) then
        row.enabled = false
        row.container:SetEnabled(want == true)
        row.enabled = want == true
        if row.enabled and not blocked then row.waiting,row.failed=nil,nil end
    end
end

function ns.TargetLayout()
    ns.TargetClear()
    if not UnitIsDeadOrGhost or not apiPresent() or selfRestricted() then return end
    if not pcall(prepareIcons, "target", -24) and ns.db.targetProbe~=false then ns.Monitor("iconError","target") end
    if not pcall(prepareIcons, "focus", -62) and ns.db.targetProbe~=false then ns.Monitor("iconError","focus") end
end

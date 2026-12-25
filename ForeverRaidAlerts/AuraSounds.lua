local _, ns = ...

ns.auraList = {}
local state = {}     -- key -> { handle=, status=, channel= } for self entries; { handles = { [unit] = { h=, channel=, stuck= } }, status= } for co-tank entries
local MAX_UNITS = 2  -- live handles per co-tank entry, stuck ones included

local function key(a) return a.map .. ":" .. a.spell .. ":" .. a.trig .. (a.unit and (":" .. a.unit) or "") end
ns.AuraKey = key

-- unit is nil (the player) or "cotank" (another tank of the group). Self entries are registered before co-tank ones.
-- voice is the key of a voice pack clip (Data/VoiceKeys.lua), only for self entries.
function ns.Aura(map, spell, trig, sound, src, trial, unit, voice)
    table.insert(ns.auraList, { map = map, spell = spell, trig = trig, sound = voice == "watchfeet" and "aura" or sound, src = src, trial = trial, unit = unit, voice = voice })
    ns.zones[map] = true
end

-- Apply just once to new profiles or explicit resets. A legacy nil may be an explicit opt-in.
function ns.InitialAuraSounds(db)
    for _,a in ipairs(ns.auraList) do
        if a.freshOff then db.aura[key(a)]=false end
    end
end

local function locked()
    local okLock, inCombat = pcall(InCombatLockdown)
    if not okLock or ns.pub(inCombat) ~= false then return true end
    local fn = C_ChatInfo and C_ChatInfo.InChatMessagingLockdown
    if fn then
        local ok, r = pcall(fn)
        if not ok then return true end                 -- a throw counts as locked
        r = ns.pub(r)
        if r ~= false then return true end             -- so does a protected or non-boolean answer
    end
    return false
end

-- Co-tank entries only. Anything that cannot be confirmed counts as restricted; a missing interface gives "noapi".
local function restricted()
    local noapi, unknown = false, false
    local function check(fn, ...)
        if type(fn) ~= "function" then noapi = true; return false end
        local ok, r = pcall(fn, ...)
        if not ok then unknown = true; return false end
        r = ns.pub(r)
        if r == true then return true end
        if r ~= false then unknown = true end
        return false
    end
    if check(InCombatLockdown) then return true, "waiting" end
    if check(C_ChatInfo and C_ChatInfo.InChatMessagingLockdown) then return true, "waiting" end
    if check(C_Secrets and C_Secrets.ShouldAurasBeSecret) then return true, "waiting" end
    local ra = C_RestrictedActions and C_RestrictedActions.IsAddOnRestrictionActive
    local types = Enum and Enum.AddOnRestrictionType
    for _, name in ipairs({ "Encounter", "ChallengeMode" }) do
        local t = type(types) == "table" and types[name] or nil
        if ra and t ~= nil then
            if check(ra, t) then return true, "waiting" end
        else
            noapi = true
        end
    end
    if noapi then return true, "noapi" end
    if unknown then return true, "waiting" end
    return false
end
ns.AuraRestricted = restricted

local function call(fn, ...)
    if type(fn) ~= "function" then return false end
    local ok, r = pcall(fn, ...)
    if not ok then return false end
    return true, ns.pub(r)
end

-- Up to two other tanks of the group, in roster order. Every value from the client is read through pcall and ns.pub.
function ns.CoTanks()
    local out = {}
    if ns.Role() ~= "TANK" then return out end
    local ok, inGroup = call(IsInGroup)
    if not ok or inGroup ~= true then return out end
    local _, raid = call(IsInRaid)
    local okn, n = call(GetNumGroupMembers)
    if not okn or type(n) ~= "number" then return out end
    local prefix, last = "party", math.min(n - 1, 4)
    if raid == true then prefix, last = "raid", math.min(n, 40) end
    for i = 1, last do
        if #out >= MAX_UNITS then break end
        local u = prefix .. i
        local oks, same = call(UnitIsUnit, "player", u)
        if oks and same == false then
            local okr, role = call(UnitGroupRolesAssigned, u)
            local cand = okr and role == "TANK"
            if not cand then
                local okm, mt = call(GetPartyAssignment, "MAINTANK", u, true)
                cand = okm and mt == true
            end
            if cand then out[#out + 1] = u end
        end
    end
    return out
end

-- Returns false when the old registration could not be removed; the handle is kept so no second one is added.
local function removeHandle(h)
    local fn = C_UnitAuras and (C_UnitAuras.RemoveAuraSound or C_UnitAuras.RemovePrivateAuraAppliedSound)
    return fn and pcall(fn, h) and true or false
end

local function remove(s)
    if not s.handle then return true end
    if not removeHandle(s.handle) then return false end
    s.handle = nil
    return true
end

local function wanted(a)
    if not ns.db.enabled then return false end
    if ns.db.aura[key(a)] == false then return false end
    if a.trial and not ns.TrialOn("dgaura") then return false end
    local map = ns.CurrentMap()
    return map ~= nil and map == a.map
end

local function offStatus(a, k)
    return (ns.db.aura[k] == false or not ns.db.enabled or (a.trial and not ns.TrialOn("dgaura"))) and "off" or "idle"
end

-- The voice pack in use when this entry can play its clip, else nil. The clip is a file of an installed voice pack and is
-- registered by path (soundFileName), as DBM-Core does for a string media value (DBM-Core/modules/objects/BossMod.lua
-- lines 1617 to 1633: a number goes to soundFileID, a string to soundFileName).
local function voicePack(a)
    if not a.voice or ns.db.auraVoice == false then return nil end
    local pack = ns.VoiceCurrent()
    if ns.ClipPath(pack, a.voice, nil, nil, a) then return pack end
    return nil
end

-- What the registration looks like for the current settings. The handle is replaced only when this changes.
local function wantSig(a)
    local pack = voicePack(a)
    return tostring(ns.db.channel) .. "|" .. (pack and (pack .. "|" .. a.voice) or "builtin")
end

local function refreshSelf(a, k, s, add)
    local want = wanted(a)
    local stuck = false
    local sig = wantSig(a)
    -- A replacement may not be registered during lockdown. Keep the
    -- working handle, but never defer an explicit off or a map change.
    if s.handle and want and s.want ~= sig and locked() then
        if s.status ~= "stuck" then s.status = "waiting" end
        return
    end
    if s.handle and (not want or s.want ~= sig) then stuck = not remove(s) end
    if stuck then
        s.status = "stuck"
    elseif not want then
        s.status = offStatus(a, k)
    elseif s.handle then
        s.status = "registered"
    elseif not add then
        s.status = "noapi"
    elseif not ns.sounds[a.sound] then
        s.status = "nosound"
    elseif locked() then
        s.status = "waiting"
    else
        local pack = voicePack(a)
        local ok, handle, mode = false, nil, "builtin"
        if pack then
            ok, handle = pcall(add, a.trig, {
                spellID = a.spell, unitToken = "player",
                soundFileName = ns.ClipPath(pack, a.voice, nil, nil, a),
                outputChannel = ns.db.channel, throttleSeconds = 3,
            })
            if ok and handle then mode = "voice" end
        end
        if not (ok and handle) then
            -- no clip, or the client refused it: the built-in sound, so the debuff is never silent
            ok, handle = pcall(add, a.trig, {
                spellID = a.spell, unitToken = "player", soundFileID = ns.sounds[a.sound],
                outputChannel = ns.db.channel, throttleSeconds = 3,
            })
            mode = "builtin"
        end
        if ok and handle then
            s.handle, s.channel, s.status, s.mode = handle, ns.db.channel, "registered", mode
            s.route = pack and mode=="builtin" and "voiceFallback" or mode
            s.want = sig          -- also after a fallback: the same request is not repeated until a setting changes
        else
            s.status = "failed"
        end
    end
end

local function refreshCoTank(a, k, s, add)
    s.handles = s.handles or {}
    local hs = s.handles
    local want = wanted(a)
    local expected = {}
    if want then      -- before anything else: while restricted the list is not read and live handles stay
        local restrictedNow, reason = restricted()
        if restrictedNow then
            s.pending=true
            s.status=reason
            for _,hd in pairs(hs) do
                if hd.stuck then s.status="stuck";break end
            end
            return
        end
    end
    s.pending = nil
    if want then expected = ns.CoTanks() end
    local inSet = {}
    for _, u in ipairs(expected) do inSet[u] = true end
    -- removal first: handles that are unwanted, no longer in the list or on another channel
    for u, hd in pairs(hs) do
        -- a handle whose removal failed earlier is retried even when its unit is wanted again
        if not want or not inSet[u] or hd.channel ~= ns.db.channel or hd.want ~= wantSig(a) or hd.stuck then
            if removeHandle(hd.h) then hs[u] = nil else hd.stuck = true end
        end
    end
    local live, anyStuck = 0, false
    for _, hd in pairs(hs) do live = live + 1; if hd.stuck then anyStuck = true end end
    if not want then
        s.status = anyStuck and "stuck" or offStatus(a, k)
        return
    end
    if not add then s.status = "noapi"; return end
    if not ns.sounds[a.sound] then s.status = "nosound"; return end
    local failed = false
    for _, u in ipairs(expected) do
        if not hs[u] and live < MAX_UNITS then
            -- the expected signature and the actual mode are kept on the handle of each unit (plan 12, A11)
            local pack = voicePack(a)
            local ok, handle, mode = false, nil, "builtin"
            if pack then
                ok, handle = pcall(add, a.trig, {
                    spellID = a.spell, unitToken = u,
                    soundFileName = ns.ClipPath(pack, a.voice, nil, nil, a),
                    outputChannel = ns.db.channel, throttleSeconds = 3,
                })
                if ok and handle then mode = "voice" end
            end
            local route=mode=="voice" and "voice" or pack and "voiceFallback" or "builtin"
            local tone = ns.Tone(a.voice,2,false,nil,nil,a)
            if not (ok and handle) and tone=="swap" then
                ok, handle = pcall(add,a.trig,{
                    spellID = a.spell, unitToken = u, soundFileName = ns.swapFile,
                    outputChannel = ns.db.channel, throttleSeconds = 3,
                })
                mode = "builtin"
                if ok and handle then route=pack and "voiceToSwap" or "swap"
                else route=pack and "voiceSwapToUrgent" or "swapToUrgent" end
                tone = "urgent"
            end
            if not (ok and handle) then
                ok, handle = pcall(add, a.trig, {
                    spellID = a.spell, unitToken = u, soundFileID = ns.sounds[tone],
                    outputChannel = ns.db.channel, throttleSeconds = 3,
                })
                mode = "builtin"
            end
            if ok and handle then
                hs[u] = { h = handle, channel = ns.db.channel, want = wantSig(a), mode = mode, route = route }
                live = live + 1
            else
                failed = true
            end
        end
    end
    local all = true
    for _, u in ipairs(expected) do if not hs[u] then all = false end end
    if anyStuck then s.status = "stuck"
    elseif #expected == 0 then s.status = "nounit"
    elseif failed or not all then s.status = "failed"
    else s.status = "registered" end
end

-- Snapshot only catalogue keys and existing registration decisions. No unit
-- tokens, handle values or new aura API calls. Mixed co-tank routes stay distinct.
function ns.SoundDiagnostics()
    local session=ns.RecSession()
    local m=session and session.diag and session.diag.modules
    if not m then return end
    for _,a in ipairs(ns.auraList) do
        if a.map==session.map then
            local s=state[key(a)]
            local id=a.spell.."/"..a.trig..(a.unit and "/cotank" or "")
            local routes={}
            if s and s.handle then routes[1]=s.route or "unknown" end
            if s and s.handles then
                for _,h in pairs(s.handles) do routes[#routes+1]=h.route or "unknown" end
                table.sort(routes)
            end
            local value=(s and s.status or "idle").."/"..(#routes>0 and table.concat(routes,"+") or "none")
            local prior=m.sounds[id]
            if not prior then
                m.sounds[id]={initial=value,route=value,changes=0,ms=0}
            elseif prior.route~=value then
                prior.route=value
                prior.changes=prior.changes+1
                prior.ms=math.max(0,math.floor(ns.Now()*1000+.5))
            end
            local current=m.sounds[id]
            if s and (s.status=="failed" or s.status=="stuck" or s.status=="noapi" or s.status=="nosound") then
                current.problem,current.problemMs=value,current.ms
            end
        end
    end
end

function ns.AuraRefresh(why)
    if not ns.db then return end
    local add = C_UnitAuras and C_UnitAuras.AddAuraSound
    for _, a in ipairs(ns.auraList) do
        local k = key(a)
        local s = state[k]
        if not s then s = {}; state[k] = s end
        if a.unit == "cotank" then refreshCoTank(a, k, s, add) else refreshSelf(a, k, s, add) end
    end
    if ns.Recording() then ns.Checked("soundError","registration",ns.SoundDiagnostics) end
    if ns.OptionsRefresh then ns.OptionsRefresh() end
end

-- How many self entries of the current map are registered with a clip and how many with the built-in sound.
function ns.AuraModes()
    local map = ns.CurrentMap()
    local voice, builtin = 0, 0
    for _, a in ipairs(ns.auraList) do
        local s = state[key(a)]
        if a.map == map and not a.unit and s and s.handle and (s.status == "registered" or s.status == "waiting") then
            if s.mode == "voice" then voice = voice + 1 else builtin = builtin + 1 end
        end
    end
    return voice, builtin
end

-- The mode of one entry: "voice", "builtin" or nil when nothing is registered.
function ns.AuraMode(a)
    local s = state[key(a)]
    return s and s.handle and s.mode or nil
end

function ns.AuraStatus(a)
    local s = state[key(a)]
    return s and s.status or "idle"
end

-- Snapshot for the session header: only entries of the current map. Co-tank entries carry a third key part.
function ns.AuraStates()
    local out = {}
    local map = ns.CurrentMap()
    for _, a in ipairs(ns.auraList) do
        if a.map == map then out[a.spell .. "/" .. a.trig .. (a.unit and ("/" .. a.unit) or "")] = ns.AuraStatus(a) end
    end
    return out
end

ns.On("PLAYER_REGEN_ENABLED", function() ns.AuraRefresh("regen") end)
ns.On("ZONE_CHANGED_NEW_AREA", function() ns.AuraRefresh("zone") end)
ns.On("GROUP_ROSTER_UPDATE", function() ns.AuraRefresh("roster") end)
ns.On("PLAYER_ROLES_ASSIGNED", function() ns.AuraRefresh("roles") end)
-- Own frame: registering an event the client does not know raises, and that must not stop the addon from loading.
-- The event arguments are not read; the refresh runs one frame later.
do
    local f = CreateFrame("Frame")
    if pcall(f.RegisterEvent, f, "ADDON_RESTRICTION_STATE_CHANGED") then
        f:SetScript("OnEvent", function() C_Timer.After(0, function() ns.AuraRefresh("restriction") end) end)
    end
end

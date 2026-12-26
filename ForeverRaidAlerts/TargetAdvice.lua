local _, ns = ...
local isSecret = issecretvalue or function() return false end

-- Keep preview text and icons independent of the protected target and the advice cache.
local sample,generation
local function header(parent)
    local line=parent:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    line:SetPoint("TOPLEFT",6,0)
    line:SetJustifyH("LEFT");line:SetTextColor(1,.81,.42)
    ns.Skin.OneLine(line)
    return line
end
function ns.AdvicePreview(show)
    generation=(generation or 0)+1
    if sample then sample:Hide() end
    if not show or not ns.db.enabled or not ns.TrialOn("targetAid") or ns.Role()~="DAMAGER" or ns.LayoutLocked() then return end
    if not sample then
        sample=CreateFrame("Frame",nil,ns.Anchor("advice"))
        sample:SetAllPoints(ns.Anchor("advice"));sample:EnableMouse(false)
        sample.title=header(sample)
        for i,key in ipairs({"target","focus"}) do
            local y=-24-(i-1)*38
            local line=sample:CreateFontString(nil,"OVERLAY","GameFontNormal")
            line:SetPoint("LEFT",sample,"TOPLEFT",6,y-18);line:SetText(ns.L.advice[key])
            for j=0,2 do
                local t=sample:CreateTexture(nil,"ARTWORK")
                t:SetSize(36,36);t:SetPoint("TOPLEFT",sample,"TOPLEFT",84+j*38,y)
                t:SetColorTexture(.19,.43,.61,1-j*.22)
            end
        end
    end
    ns.PhaseClock.Label(sample.title,ns.L.advice.burst,308,18)
    sample.title:SetWidth(310)
    local token=generation
    C_Timer.After(8,function() if token==generation then sample:Hide() end end)
    sample:Show()
end
ns.On("PLAYER_REGEN_DISABLED",function() ns.AdvicePreview(false) end)

-- Target trial. Only public unit data enters the decision. Native icon
-- containers are independent and are never used as a source of information.
local message, previous
local function say(text)
    if previous == text then return end
    if not message and text then
        message=header(ns.Anchor("advice"))
    end
    if message then
        if text then
            ns.PhaseClock.Label(message,text,308,18)
            message:SetWidth(310)
        else message:SetText("") end
    end
    previous = text
end

-- This comparison never owns a sound or a callback. No unit, GUID or
-- aura instance leaves this short-lived target observation.
local function cancelCompare(st)
    if st.pendingVoice and ns.CompareNote then
        pcall(ns.CompareNote,st.pendingVoice,"acancel")
    end
    st.pendingVoice,st.prevInstance,st.currentInstance,st.expiry=nil,nil,nil,nil
end

function ns.TargetClear()
    if ns.enc and ns.enc.targets then
        cancelCompare(ns.enc.targets)
        ns.enc.targets.last, ns.enc.targets.retry = nil, nil
    end
    pcall(say, nil)
    pcall(ns.TargetIcons, "target", false); pcall(ns.TargetIcons, "focus", false)
end
-- Advice combines two units. A token change invalidates the decision
-- immediately, but only that token's independent icon strip and probes.
local function changed(unit)
    local st=ns.enc and ns.enc.targets
    if not st then return end
    if unit=="focus" and st.targetOnly then
        st.paths.focus={}
        pcall(ns.TargetIcons,unit,false)
        return
    end
    cancelCompare(st)
    st.last,st.retry,st.notice,st.spoken=nil,nil,nil,nil
    if unit then
        st.paths[unit]={}
        pcall(ns.TargetIcons,unit,false)
    else
        st.paths={target={},focus={}}
        ns.TargetClear()
    end
    pcall(say,nil)
end
ns.On("PLAYER_TARGET_CHANGED",function() changed("target") end)
ns.On("PLAYER_FOCUS_CHANGED",function() changed("focus") end)
pcall(ns.On,"ADDON_RESTRICTION_STATE_CHANGED",function() changed() end)

local function value(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, ...)
    if ok then return ns.pub(v) end
end

local function publicID(entry)
    if type(entry) ~= "table" or value(canaccesstable, entry) ~= true then return nil end
    local id = ns.pub(entry.spellId)
    if type(id) == "number" and id > 0 then return id end
end

-- A direct lookup only establishes presence. An empty or protected result
-- must never certify the absence of a shield.
-- Each query can recover on its own, without changing target or polling faster.
local function retry(path,key)
    local wait=path[key]
    return not wait or GetTime()>=wait.at
end
local function result(path,key,ok)
    local wait=path[key]
    if ok then
        if wait then
            path[key]=nil
            if ns.db.targetProbe~=false then ns.Count("targets:recovered:"..key) end
        end
    else
        local delay=wait and math.min(8,wait.delay*2) or .5
        path[key]={at=GetTime()+delay,delay=delay}
        if ns.db.targetProbe~=false then ns.Count("targets:retry:"..key) end
    end
end
local function byID(path, api, unit, id)
    if not api.GetUnitAuraBySpellID then return "missing" end
    if not retry(path,"idDenied") then return "denied" end
    local ok, data = pcall(api.GetUnitAuraBySpellID, unit, id)
    result(path,"idDenied",ok)
    if not ok then return "denied" end
    if isSecret(data) then return "secret" end
    if data == nil then return "empty" end
    if publicID(data) ~= id then return "unverified" end
    if isSecret(data.isHelpful) or data.isHelpful == false then return "unverified" end
    return "id"
end

-- Failure on one unit must not disable the other. For a
-- negative result require a nonempty, completely readable list and explicit
-- permission for each blocking spell. Back off after a failed call.
local function indexed(...)
    local ok, entry = ...
    return ok and select("#", ...) > 1, entry
end

local function readWindow(st,entry)
    local instance,expiry=ns.pub(entry.auraInstanceID),ns.pub(entry.expirationTime)
    if type(instance)=="number" and instance>0 and type(expiry)=="number" and expiry>0
        and expiry<math.huge then st.currentInstance,st.expiry=instance,expiry end
end

local function observe(st, unit)
    local api, rules, seen = C_UnitAuras, st.rules, {}
    if not api then return nil, "noapi" end
    local path = st.paths[unit]
    local restricted = value(C_Secrets and C_Secrets.ShouldAurasBeSecret)
    local clear = restricted == false
        and value(C_ChatInfo and C_ChatInfo.InChatMessagingLockdown) == false
    local complete = false
    if clear and retry(path,"denied") and api.GetAuraDataByIndex then
        local succeeded=true
        for i = 1, 17 do
            local ok, entry = indexed(pcall(api.GetAuraDataByIndex, unit, i, "HELPFUL"))
            if not ok then succeeded=false;break end
            if isSecret(entry) then break end
            if entry == nil then complete = i > 1; break end
            local id = publicID(entry)
            if not id then break end
            if unit=="target" and st.boss.voiceWindow and rules.burst and id==rules.burst[2]
                and ns.db.xcap~=false and ns.Recording() then pcall(readWindow,st,entry) end
            seen[id] = true
        end
        result(path,"denied",succeeded)
    end
    for _, action in ipairs(st.order) do
        local row = rules[action]
        if row then
            for i = 2, #row do
                local id = row[i]
                local hidden = value(C_Secrets and C_Secrets.ShouldSpellAuraBeSecret, id)
                if action == "guard" and hidden ~= false then complete = false end
                if seen[id] then st[unit] = "index"
                elseif not complete then
                    -- A failed lookup for one aura says nothing about the next.
                    local lookup=path[id]
                    if not lookup then lookup={};path[id]=lookup end
                    st[unit] = (hidden == true or restricted == true) and "restricted" or byID(lookup, api, unit, id)
                    if st[unit] == "id" then seen[id] = true end
                    local name = st.names[id]
                    if not seen[id] and hidden ~= true and name and retry(lookup,"nameDenied") and api.GetAuraDataBySpellName then
                        local ok, data = pcall(api.GetAuraDataBySpellName, unit, name, "HELPFUL")
                        result(lookup,"nameDenied",ok)
                        if ok and not isSecret(data) and publicID(data) == id then seen[id], st[unit] = true, "name" end
                    end
                end
                if seen[id] then
                    if action == "burst" and rules.guard and not complete then return "cond", "partial" end
                    return action, "found"
                end
            end
        end
    end
    if complete and rules.identity then
        for _, id in ipairs(rules.identity) do
            if seen[id] then return nil, "clear", true end
        end
    end
    return nil, complete and "clear" or (path.denied and "denied" or "unknown")
end

-- No frame is required. Use the live encounter roster only for an
-- unknown level. A known non-boss level is not an unknown level.
local function rosterMatch(boss,unit)
    local npc=value(ns.PublicCreature,unit)
    if not npc then return false end
    for _,row in pairs(boss.roster or {}) do
        if row.npc==npc then return true end
    end
    for _,row in pairs(boss.milestones or {}) do
        if row.npc==npc then return true end
    end
    for _,row in pairs(boss.phaseTimers or {}) do
        if row.npc==npc then return true end
    end
    return false
end
local function inspect(st, unit, display)
    st[unit] = "-"
    local hostile = value(UnitExists, unit) == true and value(UnitCanAttack, "player", unit) == true
        and value(UnitIsDeadOrGhost, unit) == false
    local icons = ns.TargetIcons(unit, display and hostile and ns.db.auraBar.enemy)
    if not hostile or value(UnitIsPlayer, unit) ~= false then return nil, "other", false, icons end
    -- A treant can also have Barkskin. No advice from level alone, and
    -- no suggestion to change to an unidentified focus.
    local level = value(UnitLevel, unit)
    if level and level ~= -1 then return nil, "other", false, icons end
    local action, state, known = observe(st, unit)
    if level ~= -1 and not rosterMatch(st.boss,unit) then return nil, "identity-" .. state, false, icons end
    if not known and state == "clear" and st.rules.guard then
        for i = 1, 5 do
            if value(UnitIsUnit, unit, "boss" .. i) == true then known = true; break end
        end
    end
    return action, state, known or action ~= nil, icons
end

-- Re-evaluate only when the original selector is about to send. The
-- existing 1.5 s retry and the 30 s cooldown remain the only live policy.
local function compareVoice(st, spec)
    if ns.db.xcap==false or not ns.Recording() or not ns.CompareNote then return end
    local gap=ns.VoiceBlockedFor(-1)
    local horizon=spec.duration+(gap>0 and not st.retry and math.max(1.5,gap) or 0)
    local nextIn=ns.NextVoiceRequest(st.boss,spec.avoid,-1,horizon)
    local left
    if st.currentInstance and st.prevInstance==st.currentInstance then
        left=math.max(0,st.expiry-GetTime())
    end
    local retry=st.retry
    local reason=retry and "aretry" or gap>0 and "agap" or nextIn and "anear" or "afree"
    ns.CompareNote(spec.key,reason,nextIn,gap)
    st.pendingVoice=nil
    if gap>0 and not retry then
        st.pendingVoice=spec.key
        -- A muted request may still occupy time as a tone, but is never
        -- counted as a chance to fit a voice line.
        if gap>1.5 and ns.db.timerVoice~=false and ns.VoiceCurrent() then
            local outcome,delay=ns.VoiceWindow(-1,1.5,left,spec.duration,nextIn)
            ns.CompareNote(spec.key,not left and "anodata" or outcome=="wait" and "awould" or "ashort",delay,left)
        end
    end
end

local function tick(st)
    local active = ns.db.enabled and ns.TrialOn("targetAid") and ns.Role() == "DAMAGER"
    local record = ns.db.targetProbe ~= false and ns.Recording()
    if not active and not record then ns.Monitor("advice","disabled"); ns.TargetClear(); return end
    st.prevInstance,st.currentInstance,st.expiry=st.currentInstance,nil,nil
    local a, t, known, ti = inspect(st, "target", active)
    local b, f, other, fi = inspect(st, "focus", active)
    local choice = a
    if known and other and value(UnitIsUnit, "target", "focus") == false
        and value(UnitAffectingCombat, "focus") == true then
        if a == "guard" then
            if b == "guard" then choice = "both"
            elseif f == "clear" or b == "burst" then choice = "switch" end
        elseif t == "clear" and b == "burst" and st.rules.guard then choice = "focusBurst" end
    end
    local key = table.concat({ t, a or "-", known and 1 or 0, f, b or "-", other and 1 or 0, choice or "-" }, ":")
    -- A focus change matters only to advice that actually uses it.
    st.targetOnly = a ~= nil and choice == a
    local decision = st.targetOnly and choice or key
    local stable = st.last == decision
    st.last = decision
    local rules, boss = st.rules, st.boss
    local row = rules[(a == "cond" or choice == "focusBurst") and "burst" or a]
    local m = row and boss.byKey[row[1]]
    local function allowed(channel)
        return ns.MechOn(boss, m, channel) and (not rules.paired or ns.MechOn(boss, boss.byKey[rules.paired], channel))
    end
    local displayed = active and stable and m and allowed("text") and choice or nil
    if not record then ns.Monitor("advice","disabled")
    elseif not active then ns.Monitor("advice",not ns.db.enabled and "off" or not ns.TrialOn("targetAid") and "switched" or "role")
    elseif not stable then ns.Monitor("advice","checking")
    elseif not m then ns.Monitor("advice",(t=="clear" or t=="other") and "inactive" or "unknown")
    else ns.Monitor("advice",displayed and "request" or "switched") end
    if record and st.left > 0 then
        local detail = table.concat({ key, st.target, st.focus, displayed or "-" }, ":")
        if detail ~= st.logged then
            st.logged, st.left = detail, st.left - 1
            ns.Rec("probe", "targets", t, a or "-", f, b or "-", choice or "-", ti and 1 or 0, fi and 1 or 0,
                st.target, st.focus, displayed or "-")
        end
    end
    if not active then ns.TargetClear(); return end
    if choice ~= st.spoken then st.spoken = nil end
    local now = ns.Now()
    if st.pendingVoice and (not stable or choice~="burst" or not m or not allowed("sound")
        or st.prevInstance~=st.currentInstance) then cancelCompare(st) end
    if not stable then st.retry = nil end
    if not stable or not m then
        local unknown = stable and t ~= "clear" and t ~= "other" and not m
        if unknown and not st.notice then st.notice = now + 3 end
        say(unknown and now < st.notice and ns.L.advice.unknown or nil)
        return
    end
    say(displayed and ns.L.advice[displayed] or nil)
    local voice = choice == "burst" and row.voice
    if not voice and choice ~= "switch" and choice ~= "focusBurst" then return end
    if choice ~= st.spoken and now >= (st.nextSound[choice] or 0) and allowed("sound") then
        local target = voice == "dpshard" and boss or nil
        if target and boss.voiceWindow and m.key==boss.voiceWindow.key then
            pcall(compareVoice,st,boss.voiceWindow)
        end
        local result, why = ns.Voice(voice or nil, 1, false, -1, "info", nil, nil, target, nil, nil, target and "target" or nil)
        -- One more attempt only if the same burst opportunity remains confirmed.
        if voice and why == "gap" and not st.retry then
            st.retry, st.nextSound[choice] = true, now + 1.5
        else
            st.spoken, st.nextSound[choice] = choice, now + 30
        end
        if record and st.left > 0 then st.left = st.left - 1; ns.Rec("probe", "targetsound", choice, result, why or "-") end
    end
end

function ns.TargetStart(boss)
    local st = { paths = {target={}, focus={}}, rules = boss.targets, boss = boss, names = {}, nextSound = {}, left = 60,
        order = { "guard", "avatar", "shield", "burst" } }
    ns.enc.targets = st
    for _, k in ipairs(st.order) do
        local row = st.rules[k]
        if row then
            for i = 2, #row do st.names[row[i]] = value(C_Spell and C_Spell.GetSpellName, row[i]) end
        end
    end
    local errors, retrying = 0, false
    local function note(reason)
        if ns.db.targetProbe~=false then
            ns.Monitor("advice",reason)
            if reason=="failed" then ns.Monitor("targetError","handler") end
        end
        ns.Count("targets:"..reason)
        if ns.db.targetProbe ~= false and st.left > 0 then
            st.left = st.left - 1
            pcall(ns.Rec, "probe", "targets", reason)
        end
    end
    local function update()
        if not pcall(tick, st) then
            ns.TargetClear()
            errors, retrying = errors + 1, true
            note("failed")
            if errors <= 4 then ns.After(0.5 * 2^(errors-1), update, "targets")
            else note("stopped") end
            return
        end
        if retrying then note("resumed"); retrying = false;errors=0 end
        ns.After(0.5, update, "targets")
    end
    ns.After(0.25, update)
end


local _, ns = ...

local last = {}        -- dedupe stamps
local owned = {}      -- casts taken by recognition by id, see ownedById
local castBars = {}    -- unit token -> { id = bar id, key = mechanism key, spell = readable id or nil }
local auraProbe, auraEvents = 0, 0
local function isSecret(v) return issecretvalue ~= nil and issecretvalue(v) end

-- ---------------------------------------------------------------------------------------------
-- Encounter timeline sampling (record only). Nothing here raises an alert or takes part in any decision.
-- Per argument one letter: s protected, n number, t table, b boolean, x anything else. Contents are
-- recorded only for numbers that are not protected, and for a fixed list of fields of a table that
-- the client says the addon may access. The table is never iterated and its key names are never used.
local TL_MAX = 200
local TL_FIELDS = { "id", "duration", "state", "source", "severity", "spellID", "iconFileID" }
local tlEvents = {
    { "ENCOUNTER_TIMELINE_EVENT_ADDED", "ADDED" },
    { "ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED", "STATE" },
    { "ENCOUNTER_TIMELINE_EVENT_REMOVED", "REMOVED" },
    { "ENCOUNTER_WARNING", "WARNING" },
}
local tlShort, tlReg = {}, {}
local tlRows, tlCut = 0, false

local function tlKind(v)
    if isSecret(v) then return "s" end             -- before type() or any comparison
    local t = type(v)
    if t == "number" then return "n", v end
    if t == "table" then return "t" end
    if t == "boolean" then return "b" end
    return "x"
end

-- Only called with an argument that is not protected and is a table.
local function tlFields(t)
    if not canaccesstable then return nil end
    local can = canaccesstable(t)
    if isSecret(can) or can ~= true then return nil end
    local out = {}
    for i = 1, #TL_FIELDS do
        local name = TL_FIELDS[i]
        local v = t[name]
        if isSecret(v) then out[i] = name .. "=s"
        elseif type(v) == "number" then out[i] = name .. "=" .. tostring(v)
        else out[i] = name .. "=x" end
    end
    return out
end

local function onTimeline(event, ...)
    if not ns.enc then return end
    local short = tlShort[event]
    if not short then return end
    if tlRows >= TL_MAX then
        if not tlCut then tlCut = true; ns.Rec("TL", "truncated") end
        return
    end
    tlRows = tlRows + 1
    local ok, line = pcall(function(...)
        local bits, more = {}, {}
        for i = 1, select("#", ...) do
            local k, num = tlKind((select(i, ...)))
            bits[i] = k
            if num ~= nil then more[#more + 1] = tostring(num) end
            if k == "t" then
                local f = tlFields((select(i, ...)))
                if f then for j = 1, #f do more[#more + 1] = f[j] end end
            end
        end
        local row = table.concat(bits)
        if #more > 0 then row = row .. "|" .. table.concat(more, "|") end
        return row
    end, ...)
    ns.Rec("TL", short, ok and line or "error")
end

for i, d in ipairs(tlEvents) do
    tlShort[d[1]] = d[2]
    tlReg[d[1]] = pcall(ns.On, d[1], onTimeline) and true or false
end

-- Shape recognition (boss.pattern). Spell ids, cast times and yell texts are protected in raids, so only the
-- order and spacing of events is used: a boss level hostile unit starts a cast (START), a yell arrives within 0.6 s of it,
-- and 2.7 to 3.3 s after the start the same cast turns into a channel (CHANNEL_START). Only event types, the public unit
-- token class, level and hostile after ns.pub, and GetTime are read. Nothing protected is compared or stored.
-- cand = { t = start time, yell = bool }; yellAt = time of the latest yell that came before any candidate; lockUntil = no
-- second hit before this time. The shape does not use the raidcast display slot and works when that trial is off.
local cand, yellAt, lockUntil = nil, nil, 0
-- 1.6.5: the casts that were confirmed as a pattern match, by the start time of the cast (GetTime). The shape and the recognition of Recog.lua share it:
-- whichever confirms first registers the cast and runs the event, the other finds it registered and does nothing, whatever was shown or not.
local claims = {}

-- Returns true when this cast (start time t) was not registered yet, and registers it.
function ns.CastClaim(t)
    if type(t) ~= "number" then return false end
    for _, x in ipairs(claims) do if math.abs(x - t) < 1.0 then return false end end
    claims[#claims + 1] = t
    return true
end

local function patternReset()
    cand, yellAt, lockUntil = nil, nil, 0
    claims = {}
end

local function patternMiss(why)
    ns.Rec("rule", "pattern", "miss", why)
end

-- Drops a candidate that waited too long. Called whenever a relevant event arrives.
local function patternExpire(now, pat)
    if cand and now - cand.t > pat.expire then
        cand = nil
        patternMiss("expired")
    end
end

local function patternEvent(boss, short, hostile, level)
    local pat = boss.pattern
    local now = GetTime()
    if short == "START" or short == "CHANNEL_START" then
        if hostile == nil or level == nil then patternMiss("unreadable"); return end
    end
    if not (hostile == true and level == -1) then return end
    patternExpire(now, pat)
    if short == "START" then
        if cand then return end               -- the same cast on another unit token, or a repeated start
        cand = { t = now }
        if yellAt and now - yellAt <= -pat.yell[1] then cand.yell = true end
        yellAt = nil
    elseif short == "STOP" or short == "SUCCEEDED" or short == "INTERRUPTED" then
        if cand and now - cand.t < pat.channelAt[1] then
            cand = nil
            patternMiss("early_end")
        end
    elseif short == "CHANNEL_START" then
        local c = cand
        if not c then return end
        local age = now - c.t                 -- the raw difference, nothing rounded
        if age < pat.channelAt[1] then
            -- 1.6.5: a channel that starts too early is no verdict: the candidate stays (its life is not extended) and the real channel can still come
            -- (1.708 s early, 2.995 s real). One of the age of a competing channel is the end of the question for this candidate.
            local ha = boss.recog and boss.recog[pat.cancelAt]
            if ha and age >= ha[1] and age <= ha[2] then cand = nil end
            patternMiss("channel_early")
            return
        end
        cand = nil                            -- hit or not, the candidate is used up
        if not c.yell then patternMiss("noyell"); return end
        if age < pat.channelAt[1] or age > pat.channelAt[2] then patternMiss("channel_window"); return end
        if now < lockUntil then patternMiss("locked"); return end
        lockUntil = now + pat.lock
        if ns.TrialOn("pattern") then
            if not ns.CastClaim(c.t) then ns.Rec("rule", "pattern", "dup"); return end
            ns.Rec("rule", "pattern", "hit")
            ns.TimelineEvent(boss, pat.key)
        else
            ns.Rec("shadow", "pattern", "hit")
        end
    end
end

ns.On("CHAT_MSG_MONSTER_YELL", function()
    local e = ns.enc
    if not e or not e.boss or not e.boss.pattern then return end
    local now = GetTime()
    local pat = e.boss.pattern
    patternExpire(now, pat)
    if cand and now - cand.t <= pat.yell[2] then
        cand.yell = true
    else
        yellAt = now
    end
end)

ns.ResetPattern = patternReset

function ns.SignalsReset()
    ns.VoiceReset()
    if ns.CastEnd then ns.CastEnd("reset") end
    for i = #owned, 1, -1 do owned[i] = nil end
    last = {}
    castBars = {}
    auraProbe, auraEvents = 0, 0
    tlRows, tlCut = 0, false
    local bits = {}
    for i, d in ipairs(tlEvents) do bits[i] = tlReg[d[1]] and "1" or "0" end
    ns.Rec("probe", "timeline", table.concat(bits))
end

local function friendlyToken(unit)
    return unit == "player" or unit == "pet" or unit == "vehicle"
        or unit:find("^raid") or unit:find("^party") or unit:find("^arena")
end

local function dedupe(key, window)
    local now = GetTime()
    local t = last[key]
    if t and now - t < window then return true end
    last[key] = now
    return false
end

-- Is this cast start the same cast already seen on another unit token?
-- "dup": yes (same cast id, same token again, or the two tokens are the same unit)
-- "new": a different cast     "unknown": the client does not let us tell
local recent = {}
local function identity(key, unit, guid, window)
    local now = GetTime()
    local verdict = "new"
    for i = #recent, 1, -1 do
        local r = recent[i]
        if now - r.t >= 5 then
            table.remove(recent, i)
        elseif r.key == key and now - r.t < window and verdict ~= "dup" then
            if guid and r.guid then
                if guid == r.guid then verdict = "dup" end
            elseif r.unit == unit then
                verdict = "dup"
            else
                local same
                if UnitIsUnit then      -- may raise for restricted unit pairs
                    local okU, v = pcall(UnitIsUnit, unit, r.unit)
                    if okU then same = ns.pub(v) end
                end
                if same == true then verdict = "dup" elseif same == nil then verdict = "unknown" end
            end
        end
    end
    if verdict ~= "dup" then recent[#recent + 1] = { t = now, unit = unit, guid = guid, key = key } end
    return verdict
end

-- The token now points at another unit (or at nothing): what was seen on it says nothing about the new one.
local function forgetToken(unit)
    for i = #recent, 1, -1 do if recent[i].unit == unit then table.remove(recent, i) end end
end

local function barKey(value)
    value=ns.pub(value)
    if type(value)=="string" and value~="" or type(value)=="number" and value>0 then return value end
end
-- Interrupt and channel-stop carry interruptedBy before the bar key.
-- Do not fall back to it when the actual key is protected or absent.
local function eventBar(short,fourth,fifth)
    if short=="INTERRUPTED" or short=="CHANNEL_STOP" then return barKey(fifth) end
    return barKey(fourth)
end
local function castTimes(unit, channel)
    local fn = channel and UnitChannelInfo or UnitCastingInfo
    if not fn then return nil,"noapi" end
    local ok, _, _, _, startMS, endMS, _, queryGuid, eighth, ninth, tenth, eleventh = pcall(fn, unit)
    if not ok then return nil,"error" end
    startMS, endMS = ns.pub(startMS), ns.pub(endMS)
    -- Keep the API observation separate from the raw event.
    local dur
    if startMS and endMS and endMS > startMS then dur=(endMS-startMS)/1000 end
    if channel then return dur,"read",eighth,barKey(eleventh),nil,nil,startMS end
    return dur,"read",ninth,barKey(tenth),startMS,barKey(queryGuid)
end

-- Diagnostics (1.0.1): which kind of unit token an event arrived on.
local function tokenClass(unit)
    if issecretvalue and issecretvalue(unit) then return "secret" end   -- before any comparison
    if unit == nil then return "nil" end
    if type(unit) ~= "string" then return "nonstring" end
    if unit == "player" or unit == "pet" or unit == "vehicle" then return "self" end
    if unit:find("^raid") or unit:find("^party") or unit:find("^arena") then return "group" end
    if unit:find("^nameplate") then return "nameplate" end
    if unit:find("^boss") then return "boss" end
    if unit == "target" or unit == "focus" then return unit end
    return "other"
end

local function safe(fn, ...)
    if not fn then return "na" end
    local ok, v = pcall(fn, ...)
    if not ok then return "err" end
    return ns.Enc(v)
end

-- exists / attackable / level / is player / casting / channelling, each as readable value, "?" (protected) or "err"
local function probeUnit(u)
    local ok, ex = pcall(UnitExists, u)
    if not ok then return "err" end
    ex = ns.pub(ex)
    if ex == nil then return "?" end
    if not ex then return "0" end
    return table.concat({ "1", safe(UnitCanAttack, "player", u), safe(UnitLevel, u), safe(UnitIsPlayer, u),
        safe(UnitCastingInfo, u), safe(UnitChannelInfo, u) }, "/")
end

local function snapshot(tag)
    local plates = "na"
    if C_NamePlate and C_NamePlate.GetNamePlates then
        local ok, n = pcall(function() return #C_NamePlate.GetNamePlates() end)
        plates = ok and ns.Enc(n) or "err"
    end
    ns.Rec("units", tag, probeUnit("target"), probeUnit("boss1"), probeUnit("nameplate1"), plates)
end
local function safeSnapshot(tag) ns.Checked("probeError","status",snapshot, tag) end

local castEvents = { "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_STOP",
    "UNIT_SPELLCAST_CHANNEL_STOP", "UNIT_SPELLCAST_SUCCEEDED", "UNIT_SPELLCAST_INTERRUPTED" }

function ns.DiagStart()
    local reg = {}
    for i, ev in ipairs(castEvents) do reg[i] = ns.Enc(ns.EventRegistered(ev)) end
    ns.Rec("diag", "registered", table.concat(reg, ""))     -- one digit per cast event, in the order above
    ns.Rec("diag", "trial", "pattern", ns.TrialOn("pattern") and 1 or 0)
    if ns.AuraModes then
        local v, b = ns.AuraModes()
        ns.Rec("diag", "auramode", v, b)
    end
    safeSnapshot("start")
    for i = 1, 12 do ns.After(i * 5, function() safeSnapshot(i * 5) end) end
end

-- ---------------------------------------------------------------------------------------------
-- Display pass-through for the current target's cast (rule: "显示直通"). The values below may be
-- protected. The only operations used on them are: issecretvalue, handing them unchanged to the
-- listed display call, and passing them as %s arguments to string.format. Nothing is compared,
-- stored in saved data or written to the recording; the recording gets one success digit per item.
-- One slot for the whole addon: { mode = "dungeon"|"raid", unit, channel, guid, serial, t }.
-- guid is a readable cast id or nil (it is stored only after ns.pub and a type check).
local slot
local serialNo = 0
local function present(v) return isSecret(v) or v ~= nil end     -- secret check first: no comparison on a secret

-- mode: "dungeon", "raid" or nil (any mode)
function ns.CastEnd(reason, mode)
    if not slot then return end
    if mode and slot.mode ~= mode then return end
    if slot.mode=="raid" then pcall(ns.SlotTrace,"stop",reason,slot) end
    slot = nil
    ns.CastBarHide()
    ns.CastTextHide()
    ns.Out("generic", 0, "bar", "end", "-", reason)
end

-- Casts that recognition by id has taken, kept for 3 s. The same cast can arrive on the target token
-- with an unreadable spell id; it is matched by its readable cast id, or by the unit being the same.
local function ownedById(unit, guid)
    local now = GetTime()
    for i = #owned, 1, -1 do
        local o = owned[i]
        if now - o.t > 3 then
            table.remove(owned, i)
        elseif guid and o.guid then
            if guid == o.guid then return true end
        else
            local ok, same = pcall(UnitIsUnit, unit, o.unit)
            if ok and ns.pub(same) == true then return true end
        end
    end
    return false
end

-- An owned cast stops being owned when it ends and when the token it was seen on may point at another
-- unit. With both cast ids readable only the same cast id ends it; otherwise an end event on its token,
-- or on a token that is the same unit.
local function ownedEnd(unit, guid)
    for i = #owned, 1, -1 do
        local o = owned[i]
        local gone
        if guid and o.guid then
            gone = guid == o.guid          -- readable cast ids decide: an end of another cast changes nothing
        elseif o.unit == unit then
            gone = true
        else
            local ok, same = pcall(UnitIsUnit, unit, o.unit)
            gone = ok and ns.pub(same) == true
        end
        if gone then table.remove(owned, i) end
    end
end
local function ownedForget(unit)
    for i = #owned, 1, -1 do
        if owned[i].unit == unit then table.remove(owned, i) end
    end
end

local function unitClass(unit)
    local c = tokenClass(unit)
    if c == "target" or c == "nameplate" or c == "boss" then return c end
    return "other"
end

-- Shows the cast of `unit` in the single slot. mode "dungeon": unit is "target", sound plays.
-- mode "raid": any unit token, no sound. The caller has already applied the occupancy rules of its mode.
local function castStart(mode, unit, spellID, channel, guid, query)
    local now = GetTime()
    local b = ns.CastBarShow()
    if not b then ns.Monitor("castError","noFrame");return end
    serialNo = serialNo + 1
    local serial = serialNo
    slot = { mode = mode, unit = unit, serial = serial, channel = channel, guid = guid, t = now }
    local flags = { "0", "0", "0", "0", "0" }
    local name, haveName
    ns.Checked("castError","name",function()
        local v = C_Spell.GetSpellName(spellID)
        if present(v) then b.name:SetText(v); name, haveName = v, true; flags[1] = "1" end
    end)
    ns.Checked("castError","icon",function()
        local v = C_Spell.GetSpellTexture(spellID)
        if present(v) then b.icon:SetTexture(v); b.icon:Show(); flags[2] = "1" end
    end)
    ns.Checked("castError","timer",function()
        if not b.SetTimerDuration then return end
        local v
        if channel then v = UnitChannelDuration(unit) else v = UnitCastingDuration(unit) end
        if present(v) then
            b:SetTimerDuration(v, nil, Enum.StatusBarTimerDirection[channel and "RemainingTime" or "ElapsedTime"])
            flags[3] = "1"
            slot.timed=true
            local rule=channel and mode=="raid" and ns.enc.boss and ns.enc.boss.ticks
            if rule then
                local eventSpell=ns.pub(spellID)
                if (eventSpell==nil or eventSpell==rule.spell) and (query==nil or query==rule.spell) then
                    slot.tickRule=rule
                    if eventSpell or query then ns.RecognizedTicks(unit,guid,rule.spell) end
                end
            end
        end
    end)
    ns.Checked("castError","marker",function()
        if not b.shield.SetAlphaFromBoolean then return end
        local v
        if channel then v = select(7, UnitChannelInfo(unit)) else v = select(8, UnitCastingInfo(unit)) end
        if present(v) then b.shield:SetAlphaFromBoolean(v); flags[4] = "1" end
    end)
    if ns.db.castText and ns.db.castSolid then
        -- The spell is already on the solid bar. Pass only the target to the
        -- separate line. Neither the value nor the rendered text is read back.
        ns.CastTextHide()
        ns.Checked("castError","target",function()
            if not UnitSpellTargetName then return end
            local target=UnitSpellTargetName(unit)
            if present(target) then
                ns.CastTextShow(target)
                flags[5]="1"
                ns.Out("generic",0,"text","show","anon")
            end
        end)
    elseif ns.db.castText then
        -- start from the unnamed text, then the name alone, then name and target; each step is isolated
        ns.CastTextShow(ns.L.genericCast)
        if haveName then
            ns.Checked("castError","name",function() ns.CastTextShow(name) end)
            ns.Checked("castError","target",function()
                if not UnitSpellTargetName then return end
                local t = UnitSpellTargetName(unit)
                if present(t) then ns.CastTextShow(string.format("%s → %s", name, t)); flags[5] = "1" end
            end)
        end
        ns.Out("generic", 0, "text", "show", "anon")
    else
        ns.CastTextHide()
    end
    if mode == "raid" then
        ns.Out("generic", 0, "bar", "start", "anon", table.concat(flags) .. "|raid|" .. unitClass(unit))
    else
        ns.Out("generic", 0, "bar", "start", "anon", table.concat(flags))
        local snd = ns.CastSound()
        if snd ~= "off" then ns.Out("generic", 0, "sound", snd, "anon") end
    end
    -- the safety timeout closes only the display that created it
    ns.After(30, function() if slot and slot.serial == serial then ns.CastEnd("timeout") end end)
end

-- A late recognizer can only decorate this same native channel.
function ns.RecognizedTicks(unit,guid,spell)
    local s=slot
    local rule=s and s.tickRule
    if not rule or s.unit~=unit or s.guid and guid and s.guid~=guid or rule.spell~=spell then return end
    if not (guid and s.guid) and GetTime()~=s.t then return end
    local id=ns.PublicCreature(unit)
    if id and id~=rule.npc then return end
    ns.ChannelTicks(rule.remaining)
    s.tickRule=nil
end

-- Five-man start on the target token: an ongoing cast can report its start again.
local function targetCastStart(spellID, channel, guid)
    local now = GetTime()
    if slot and slot.channel == channel and now - slot.t < 1.5 and not (guid and slot.guid and guid ~= slot.guid) then return end
    castStart("dungeon", "target", spellID, channel, guid)
end

-- Raid start on any token. unit, guid, hostile and level have been through ns.pub.
local RAID_MAPS = { [2981] = true, [3052] = true, [249] = true }
local function raidMap(map) return type(map) == "number" and RAID_MAPS[map] == true end

-- Only a current, publicly identified cast can retain the original native timer.
local function targetProof(s, initial)
    local function miss(reason) pcall(ns.SlotTrace,"link",reason,s,"target",initial) end
    if not s.timed then miss("notTimed");return end
    if not s.id then miss("noSpell");return end
    if not s.guid then miss("noHandle");return end
    if s.channel then miss("channel");return end
    if not ns.enc or not ns.db.enabled or not ns.TrialOn("raidcast") then miss("off");return end
    if ns.pub(UnitIsPlayer("target"))~=false then miss("player");return end
    if ns.pub(UnitCanAttack("player","target"))~=true then miss("friendly");return end
    if ns.pub(UnitLevel("target"))~=-1 then miss("level");return end
    if initial and (ns.pub(UnitIsUnit(s.unit,"target"))~=true or ns.pub(UnitIsPlayer(s.unit))~=false) then miss("identity");return end
    local npc=ns.PublicCreature("target")
    if npc and s.npc and npc~=s.npc then miss("npc");return end
    if not ns.CastQualification(ns.enc.boss,"target",true,-1) then miss("qualification");return end
    local dur,_,id,_,start,g=castTimes("target",false)
    local now=GetTime()*1000
    if dur and start<=now and start+dur*1000>now and g==s.guid and ns.pub(id)==s.id
        and present(UnitCastingDuration("target")) then
        if initial then
            s.aliasStart=start; s.aliasDuration=dur; s.npc=npc or s.npc
            pcall(ns.SlotTrace,"link","linked",s,"target",true)
        elseif s.aliasStart==start and s.aliasDuration==dur then return true
        else miss("changed") end
    else miss("clock") end
end

-- The plate and focus can have different bar handles (D10). Check each
-- against its own query, and prove identity before the plate disappears.
local function focusProof(s,initial)
    local f=s.focus
    if not f or not ns.enc or not ns.db.enabled or not ns.TrialOn("raidcast")
        or ns.pub(UnitIsPlayer("focus"))~=false or ns.pub(UnitCanAttack("player","focus"))~=true
        or ns.pub(UnitLevel("focus"))~=-1 or not ns.CastQualification(ns.enc.boss,"focus",true,-1) then return end
    if initial then
        if ns.pub(UnitIsUnit(s.unit,"focus"))~=true or ns.pub(UnitIsPlayer(s.unit))~=false then return end
        local plate=ns.ReadPhaseTimes(s.unit,false)
        if plate.invalid or plate.bar~=s.plateBar or plate.id and f.id and plate.id~=f.id
            or plate.guid and f.guid and plate.guid~=f.guid then return end
    end
    local q=ns.ReadPhaseTimes("focus",false)
    if q.invalid or q.bar~=f.bar or q.guid and f.guid and q.guid~=f.guid
        or q.id and f.id and q.id~=f.id then return end
    return present(UnitCastingDuration("focus"))
end

local function raidCastStart(unit, spellID, channel, guid, hostile, level,query,bar,qbar,qguid,rule)
    if hostile == nil or level == nil then ns.Rec("rule", "raidcast", "unreadable"); return end
    if not (hostile == true and level == -1) then return end
    if not ns.TrialOn("raidcast") then ns.Rec("shadow", "raidcast", unit); return end
    local id=ns.pub(spellID)
    local conflict=id and query and query~=id or guid and qguid and guid~=qguid
    if type(id)~="number" or id<=0 or query and query~=id or bar and qbar and bar~=qbar
        or guid and qguid and guid~=qguid then id=nil end
    local kind=unitClass(unit)
    local npc=id and (rule and rule.interrupt or kind=="nameplate") and ns.PublicCreature(unit) or nil
    local priority=rule and rule.interrupt and id==rule.spell and not channel and kind~="other"
        and (not npc or npc==rule.npc) and UnitIsPlayer and ns.pub(UnitIsPlayer(unit))==false
    local replacing=false
    if slot then
        if slot.mode == "raid" and slot.unit == unit then
            -- same token: only a repeated notice of the same cast (same kind, both cast ids readable and equal) is dropped
            if slot.channel == channel and guid and slot.guid and guid == slot.guid then
                pcall(ns.SlotTrace,"busy","repeat",slot,unit,channel,id,priority)
                ns.Rec("rule", "raidcast", "repeat")
                return
            end
        elseif priority and slot.mode=="raid" and not slot.channel and slot.id and not slot.priority
            and slot.id~=id and not (guid and guid==slot.guid) then
            replacing=true
        else
            if unit=="focus" and slot.plateBar and not channel and not conflict and bar and bar==qbar
                and not (slot.guid and (guid or qguid) and slot.guid~=(guid or qguid))
                and not (slot.id and (query or id) and slot.id~=(query or id)) then
                slot.focus={bar=bar,guid=guid or qguid or slot.guid,id=id or query or slot.id}
                local ok,valid=pcall(focusProof,slot,true)
                if not ok or not valid then slot.focus=nil
                else pcall(ns.SlotTrace,"link","linked",slot,unit,true) end
            end
            pcall(ns.SlotTrace,"busy","occupied",slot,unit,channel,id,priority)
            ns.Rec("rule", "raidcast", "busy")
            return
        end
    end
    local prev=slot
    castStart("raid", unit, spellID, channel, guid,query)
    if not slot or slot==prev then return end
    slot.id,slot.priority,slot.npc=id,priority,npc
    if kind=="nameplate" and not channel and not conflict and slot.timed and bar and bar==qbar then slot.plateBar=bar end
    pcall(ns.SlotTrace,"slot",replacing and "replace" or "start",slot)
    if replacing then ns.Rec("rule","raidcast","priority") end
    if kind=="nameplate" and guid and guid~="" and id and not channel then
        if not pcall(targetProof,slot,true) then pcall(ns.SlotTrace,"link","error",slot,"target",true) end
    elseif kind=="nameplate" then
        pcall(ns.SlotTrace,"link",channel and "channel" or not id and "noSpell" or "noHandle",slot,"target",true)
    end
end

-- End events. A cast ends on STOP / SUCCEEDED / INTERRUPTED, a channel only on CHANNEL_STOP (an instant
-- used during a channel brings the other three). When both cast ids are readable and differ, the event
-- belongs to an earlier cast and is ignored. When a cast id is unreadable an old end event cannot be told
-- from a current one and counts as belonging to the display; the 30 s timeout and the next start cover this.
local function slotEndEvent(mode, short, guid)
    if not slot or slot.mode ~= mode then return end
    if guid and slot.guid and guid ~= slot.guid then return end
    if slot.channel then
        if short == "CHANNEL_STOP" then ns.CastEnd(short, mode) end
    elseif short == "STOP" or short == "SUCCEEDED" or short == "INTERRUPTED" then
        ns.CastEnd(short, mode)
    end
end

-- Public spell consumers only. Preserve the existing short-circuit order:
-- clocks discard player units first, cast observers reject friendly units first.
-- Anonymous end matching is deliberately separate.
local function publicCaster(unit,rule,playerFirst,allowBoss)
    local value
    if playerFirst then
        value=ns.pub(UnitIsPlayer(unit))
        if value~=false then return false,value==nil and "unitUnknown" or "unitRejected" end
    end
    value=ns.pub(UnitCanAttack("player",unit))
    if value~=true then return false,value==nil and "unitUnknown" or "unitRejected" end
    if not playerFirst then
        value=ns.pub(UnitIsPlayer(unit))
        if value~=false then return false,value==nil and "unitUnknown" or "unitRejected" end
    end
    local npc=ns.PublicCreature(unit)
    if npc then
        if npc==rule.npc then return true end
        return false,"sourceConflict"
    end
    if allowBoss and ns.pub(UnitLevel(unit))==-1 then return true end
    return false,"sourceUnknown"
end

-- No inference from cast length. A protected identifier is not a match.
-- Event and roster observations share the encounter clock and one key per rule.
-- A retired forecast is not an observed cast. Remember both handles when
-- a cast became a channel, so an echo of either cannot rearm the warning.
local function afterRetirement(e,r,at,started,guid,bar,u)
    local old=e.retiredCast
    if not old then return false end
    local same=guid and (guid==old.guid or guid==old.castGuid) or bar and (bar==old.bar or bar==old.castBar)
    local distinct=guid and old.castGuid or bar and old.castBar
    local fresh=not same and at>old.ended and (started or distinct)
    local reason=fresh and "tranqRetry" or same and "tranqSame" or "tranqUnclear"
    if not old[reason] and ns.ClockNote then
        old[reason]=true
        pcall(ns.ClockNote,r.key,reason)
        if fresh and not started and not (guid and old.castGuid) and bar and old.castBar then
            pcall(ns.ClockNote,r.key,u==old.retiredUnit and "tranqBarLocal" or "tranqBarCross")
        end
    end
    return fresh
end
local function observe(e,u,spell,started,guid,bar)
    local b=e.boss
    local r=b and b.observe
    if not r or not u then return end
    if not spell then
        ns.Count("observe:unreadable")
        return
    end
    if spell~=r.spell then return end
    if not publicCaster(u,r,false,not r.instant) then ns.Count("observe:identity"); return end
    local now=ns.Now()
    local at=started and started-e.t0 or now
    if not (at>=0 and at<=now+.05 and now-at<(r.span or 1)) then return end
    if e.observedAt and at-e.observedAt<r.lock then return end
    if r.endMatch and e.retiredAt and math.abs(at-e.retiredAt)<r.lock then
        if not started then
            local q=ns.ReadPhaseTimes(u,false)
            if q.id==spell and q.start and not (guid and q.guid and guid~=q.guid or bar and q.bar and bar~=q.bar) then
                started,at=q.start,q.start-e.t0
                guid,bar=guid or q.guid,bar or q.bar
                if now-at>=r.span then return end
            end
        end
        if not afterRetirement(e,r,at,started,guid,bar,u) then return end
    end
    e.observedAt=at
    if not ns.TrialOn("recast") or not ns.db.enabled then ns.Rec("shadow","public",r.key);return end
    ns.Rec("rule","public",r.key,"confirmed")
    ns.ObservedTime(b,r,at)
end
-- Additional public event rules do not own the primary scan or its end matching.
local function extraCast(e,u,spell,rule)
    local m=e.boss.byKey[rule.key]
    if not m or m.kind~="live" or m.spell~=spell then return end
    if not publicCaster(u,rule,false) then return end
    local now=ns.Now()
    local stamps=e.extraCastTimes or {}
    if stamps[spell] and now-stamps[spell]<rule.lock then return end
    e.extraCastTimes=stamps
    stamps[spell]=now
    if not ns.TrialOn("recast") or not ns.db.enabled then ns.Rec("shadow","public",rule.key);return end
    ns.Rec("rule","public",rule.key,"confirmed")
    ns.TimelineLive(e.boss,rule.key)
end
local function inspectTarget(e,r,u)
    if ns.pub(UnitExists(u))~=true then return end
    local _,_,_,startMS,_,_,cast,_,id,handle=UnitCastingInfo(u)
    local t,spell=ns.pub(startMS),ns.pub(id)
    if type(t)=="number" then
        if not spell then ns.Count("scan:unreadable")
        elseif spell==r.spell then observe(e,u,spell,t/1000,barKey(cast),barKey(handle)) end
    elseif spell==r.spell then ns.Count("scan:no-time") end
end
local function scan(e,r)
    if ns.enc~=e or not ns.pub(IsInRaid()) then return end
    local n=ns.pub(GetNumGroupMembers())
    if type(n)=="number" and n>0 and (not e.observedAt or ns.Now()-e.observedAt>=r.lock) then
        local failed=0
        for _=1,math.min(8,n) do
            e.scanIndex=(e.scanIndex or 0)%math.min(n,40)+1
            local u="raid"..e.scanIndex.."target"
            if not pcall(inspectTarget,e,r,u) then
                ns.Count("scan:member-error")
                ns.Fault("raid-target",r.key)
                failed=failed+1
            end
        end
        return failed==math.min(8,n)
    end
end
ns.On("ENCOUNTER_START",function()
    local e=ns.enc
    local r=e and e.boss and e.boss.observe
    if not r or r.instant or not UnitCastingInfo then return end
    local failures=0
    local function tick()
        if ns.enc~=e then return end
        local ok,allFailed=pcall(scan,e,r)
        if not ok then ns.Count("scan:group-error"); ns.Fault("raid-scan",r.key) end
        if ok and not allFailed then
            if failures>0 then ns.Count("scan:resumed") end
            failures=0
        else
            failures=math.min(4,failures+1)
        end
        ns.After(.2*2^failures,tick,"raid-target")
    end
    ns.After(.2,tick,"raid-target")
end)

-- A private spell ID can only retire a forecast, never confirm a spell or
-- retime another round. Reject inconsistent public identity at either end.
local function matchEnd(e,r,u,short,guid,spell,hostile,level,bar)
    if u~="target" and u~="focus" and not u:match("^nameplate%d+$") and not u:match("^boss%d+$") then return end
    local casts=e.endCasts
    if not casts then casts={}; e.endCasts=casts end
    local c=casts[u]
    local terminal=short=="INTERRUPTED" or short=="CHANNEL_STOP"
    if short~="START" and not c then
        if terminal then pcall(ns.RaidTrace,"reject","absent",u,short) end
        return
    end
    local id=ns.PublicCreature(u)
    if hostile~=true or ns.pub(UnitIsPlayer(u))~=false or id and id~=r.npc
        or not (level==-1 or level==nil and id==r.npc) then
        if terminal then pcall(ns.RaidTrace,"reject","qualification",u,short) end
        casts[u]=nil
        return
    end
    if spell and spell~=r.spell then
        if terminal then pcall(ns.RaidTrace,"reject","other",u,short) end
        if short=="START" then casts[u]=nil end
        return
    end
    local now=ns.Now()
    if short=="START" then
        if c and not c.channel and now-c.at<r.span and
            (bar and bar==c.bar or guid and guid==c.guid) and
            not (bar and c.bar and bar~=c.bar or guid and c.guid and guid~=c.guid) then return end
        casts[u]={at=now,guid=guid,bar=bar,castGuid=guid,castBar=bar}
        return
    end
    local age=now-c.at
    local spec=r.endMatch
    if short=="CHANNEL_START" then
        -- Transition gets its own cast GUID. A plain STOP or success
        -- without this transition cannot certify an interrupted channel.
        if not c.channel and math.abs(age-r.span)<=spec.slack then
            c.channel,c.guid,c.bar=true,guid,bar
            casts[u]=c
        end
        return
    end
    if guid and c.guid and guid~=c.guid or bar and c.bar and bar~=c.bar then
        if terminal then pcall(ns.RaidTrace,"reject","mismatch",u,short) end
        return
    end
    if c.channel and short~="CHANNEL_STOP" then
        if terminal then pcall(ns.RaidTrace,"reject","channel",u,short) end
        return
    end
    casts[u]=nil
    if c.channel then
        if short~="CHANNEL_STOP" or age>spec.channelLimit then
            pcall(ns.RaidTrace,"reject","expired",u,short);return
        end
    elseif short~="INTERRUPTED" or age<=0 or age>r.span+spec.slack then
        if terminal then pcall(ns.RaidTrace,"reject","outside",u,short) end
        return
    end
    local prior=e.retiredAt
    pcall(ns.RaidTrace,"match",short,u,math.floor(c.at*1000+.5),c.channel,bar~=nil,guid~=nil)
    ns.RetireForecast(e.boss,r,c.at,short)
    if e.retiredAt~=prior then
        c.ended,c.retiredUnit=now,u
        e.retiredCast=c
        if not ns.ClockNote then return end
        local why=u=="focus" and "tranqFocus" or u:match("^boss%d+$") and "tranqBoss"
            or (bar and c.bar and bar==c.bar) and "tranqBar" or "tranqOther"
        pcall(ns.ClockNote,r.key,why)
    end
end

-- Preserve the raw level in Recorder. Only this encounter's declared cast
-- owners may substitute for a missing level. A known mismatch is not missing.
function ns.CastQualification(boss,u,hostile,level)
    local rule=boss and boss.castSource
    if not rule then return level end
    local npc=ns.PublicCreature(u)
    if npc and npc~=rule.main and not (rule.others and rule.others[npc]) then
        return nil,npc,"foreign"
    end
    if level==nil and hostile==true and npc and UnitIsPlayer and ns.pub(UnitIsPlayer(u))==false then
        return -1,npc,"owner"
    end
    return level,npc
end

-- A query can describe a different cast already visible on the same token.
-- Only a matching handle without counterevidence can supply a missing id.
local function castEvidence(rule,spell,detail,bar,queryBar,guid,queryGuid)
    if not rule then return spell end
    local q=ns.pub(detail)
    if type(q)~="number" or q<=0 then return spell end
    if bar and queryBar and bar~=queryBar or guid and queryGuid and guid~=queryGuid then return spell end
    if not (bar and queryBar or guid and queryGuid) then return spell end
    if spell and q~=spell then return false end
    return spell or q
end
-- The same elder casts Hurricane and summons the trees. Confirm the current
-- cadence before allowing an optional earlier voice. Never change the clocks.
local function addPace(e,unit,spell,hostile,level,guid,bar,detail,qguid,qbar)
    local spec=e.boss.addVoice
    local rule=spec.pace
    local m=e.boss.byKey[rule.key]
    if spell~=m.spell or hostile~=true or level~=-1 or not ns.db.enabled or not ns.TrialOn("recast")
        or not ns.db.timerVoice or ns.db.voice=="none" or not ns.MechOn(e.boss,e.boss.byKey[spec.key],"sound")
        or not UnitIsPlayer or ns.pub(UnitIsPlayer(unit))~=false or ns.PublicCreature(unit)~=rule.npc then return end
    local t,prev=ns.Now(),e.addPace
    local q=ns.pub(detail)
    if q and q~=spell or guid and qguid and guid~=qguid or bar and qbar and bar~=qbar then
        e.addPace=nil
        return
    end
    if prev and t-prev.at>=0 and t-prev.at<=.5 then return end
    e.addPace=nil
    -- The preceding window may already have rolled at its upper edge.
    local n=1+math.floor((t-m.first[1])/m.gap[1]+.5)
    if n<1 then return end
    local first,last=ns.CycleRange(m,n)
    if t<first-rule.slack or t>last+rule.slack then return end
    local pair=prev and prev.round+1==n and t-prev.at>=rule.min and t-prev.at<=rule.max
        and not (guid and guid~="" and guid==prev.guid)
    e.addPace={at=t,round=n,guid=guid,paired=pair}
    ns.Rec("rule","addPace",rule.key,n,pair and "pair" or "sample")
end

local function onCast(event, unit, castGUID, spellID,rawBar,interruptedBar)
    local e = ns.enc
    if not e then return end
    if e.boss and e.boss.pattern then patternExpire(GetTime(), e.boss.pattern) end      -- before any filter, so an expiry is recorded promptly
    pcall(function() ns.Count(event:sub(16) .. ":" .. tokenClass(unit)) end)      -- before any filter
    unit = ns.pub(unit)
    if type(unit) ~= "string" then return end
    local rule=e.boss and e.boss.observe
    if rule and (not friendlyToken(unit) or unit:match("^raid%d+target$"))
        and event==(rule.instant and "UNIT_SPELLCAST_SUCCEEDED" or "UNIT_SPELLCAST_START") then
        ns.Try("observe",rule.key,observe,e,unit,ns.pub(spellID),nil,barKey(castGUID),barKey(rawBar))
    end
    local extras=e.boss and e.boss.extraObservations
    if extras and (not friendlyToken(unit) or unit:match("^raid%d+target$")) then
        local id=ns.pub(spellID)
        local extra=type(id)=="number" and extras[id]
        if extra and (not rule or id~=rule.spell) and
            event==(extra.instant and "UNIT_SPELLCAST_SUCCEEDED" or "UNIT_SPELLCAST_START") then
            ns.Try("observe",extra.key,extraCast,e,unit,id,extra)
        end
    end
    if friendlyToken(unit) then return end
    local short = event:sub(16)   -- strip "UNIT_SPELLCAST_"
    local guid = ns.pub(castGUID)
    if type(guid) ~= "string" then guid = nil end
    local bar=eventBar(short,rawBar,interruptedBar)
    local oldFocus=slot and slot.focus and unit=="focus" and bar and bar~=slot.focus.bar
    if slot and slot.focus and unit=="focus" and slot.unit~="focus"
        and (short=="START" or short=="CHANNEL_START" or not oldFocus and
            (short=="STOP" or short=="SUCCEEDED" or short=="INTERRUPTED" or short=="FAILED")) then slot.focus=nil end
    -- raid display: an end event on the occupying token is handled before any hostility filter
    if slot and slot.aliasStart and unit=="target" and (not guid or guid==slot.guid)
        and (short=="STOP" or short=="SUCCEEDED" or short=="INTERRUPTED" or short=="FAILED") then
        slot.aliasStart=nil
    end
    if slot and slot.mode == "raid" and slot.unit == unit and not oldFocus then slotEndEvent("raid", short, guid) end
    if UnitIsPlayer and ns.pub(UnitIsPlayer(unit)) == true then ns.Count("drop:player"); return end
    local rawHostile, rawLevel = UnitCanAttack("player", unit), UnitLevel(unit)
    local rawClass
    if UnitClassification then rawClass = UnitClassification(unit) end      -- assigned, never tested
    local hostile = ns.pub(rawHostile)
    if hostile == false then ns.Count("drop:nothostile"); return end
    local level = ns.pub(rawLevel)
    local spell = ns.pub(spellID)
    local dur, read, detail, queryBar, startMS,queryGuid,channelMS
    if short=="START" or short=="CHANNEL_START" then dur,read,detail,queryBar,startMS,queryGuid,channelMS=castTimes(unit,short=="CHANNEL_START") end
    -- 1. raw record, no pairing
    ns.Rec(short, unit, rawHostile, rawLevel, rawClass, spellID, dur)
    local eligible,npc,basis=ns.CastQualification(e.boss,unit,hostile,level)
    local policy=e.boss and e.boss.castSource
    if short=="START" and e.boss and e.boss.addVoice and e.boss.addVoice.pace then
        ns.Try("observe",e.boss.addVoice.key,addPace,e,unit,spell,hostile,level,guid,bar,detail,queryGuid,queryBar)
    end
    local evidence=castEvidence(policy,spell,detail,bar,queryBar,guid,queryGuid)
    -- A duration-only handler may also require independent public proof to retire a rare tail.
    -- Keep anonymous recognition unchanged and never infer an event ID from the query here.
    if e.boss and e.boss.recog and e.boss.recog.screamTail and short=="START" then
        local q=ns.pub(detail)
        if q and spell~=q or bar and queryBar and bar~=queryBar or guid and queryGuid and guid~=queryGuid then
            evidence=false
        end
    end
    if ns.ClockCast then pcall(ns.ClockCast,short,unit,guid,hostile,level,spell,read,detail,dur,bar,queryBar,eligible,basis,npc,startMS or channelMS,queryGuid) end
    -- Same observation as the roster scan, without polling again.
    if rule and not rule.instant and short=="START" and not spell and ns.pub(detail)==rule.spell
        and not (bar and queryBar and bar~=queryBar) then
        if type(startMS)=="number" then
            ns.Try("observe",rule.key,observe,e,unit,rule.spell,startMS/1000,guid,bar or queryBar)
        elseif bar and bar==queryBar then
            ns.Try("observe",rule.key,observe,e,unit,rule.spell,nil,guid,bar)
        end
    end
    local rc=rule and e.boss.recog
    if rc and rc.anonymousStart==rule.key and short=="START" and not spell and not ns.pub(detail)
        and hostile and level==-1 and ns.TrialOn("recast") and ns.db.enabled then
        ns.Try("observe",rule.key,function()
            local id=ns.PublicCreature(unit)
            if not id or id==rule.npc then ns.AlignCycle(e.boss,rule.key,rc.startGap) end
        end)
    end
    if rule and rule.endMatch then
        ns.Try("observe",rule.key,matchEnd,e,rule,unit,short,guid,spell,hostile,level,bar)
    end
    -- 1.6.0: in-fight recognition (Recog.lua) sees every cast event once the raw row is written; it isolates its own errors
    -- A module may need to re-plan only after the shape rule voids its pending reminders.
    -- Supplemental query for opt-in rules only. Never replace the event ID
    -- in anonymous pairing, raw recording, cast display or public observation.
    local linked
    if short=="START" and spell==nil and e.boss and e.boss.queryStart
        and hostile==true and level==-1 and ns.pub(detail)==e.boss.queryStart
        and (not startMS or type(startMS)=="number" and math.abs(startMS/1000-GetTime())<=.15)
        and (not startMS or dur and dur>0 and startMS/1000+dur>GetTime()) then
        linked=castEvidence(true,nil,detail,bar,queryBar,guid,queryGuid)
    end
    local lateRecog = e.boss and e.boss.lateRecog
    if ns.RecogCast and not lateRecog then ns.Checked("recogError","cast",ns.RecogCast, e.boss, short, unit, guid, hostile, eligible, evidence, bar,npc,linked) end      -- nothing of the recognition may reach this handler

    -- 1.3.8: with the master switch off only the two parts that keep the timeline state (shape recognition and the resync
    -- below) run; everything that shows or plays something waits for the switch. With it on the order is the one of 1.3.7.
    local on = ns.db.enabled
    -- raid first display (trial "raidcast"): before the boss check, so encounters without a script are covered
    if on and raidMap(e.map) and (short == "START" or short == "CHANNEL_START") then
        raidCastStart(unit, spellID, short == "CHANNEL_START", guid, hostile, level or eligible,ns.pub(detail),bar,queryBar,queryGuid,rule)
    end
    local boss = e.boss
    if not boss then return end
    if boss.pattern and (not boss.pattern.spell or evidence==nil or evidence==boss.pattern.spell) then
        patternEvent(boss, short, hostile, eligible)
    end
    if lateRecog and ns.RecogCast then ns.Checked("recogError","cast",ns.RecogCast, boss, short, unit, guid, hostile, eligible, evidence, bar,npc,linked) end

    if on then
        local handled = false
        if short ~= "START" and short ~= "CHANNEL_START" then ownedEnd(unit, guid) end
        -- 2. recognition by readable spell id (trial)
        if boss.bySpell and spell and hostile then
            local m = boss.bySpell[spell]
            if m and m.on == short then
                local who = identity("id" .. spell .. short, unit, guid, 3)
                -- a cast that recognition by id owns (shown now or already shown under another token) is never shown again by pass-through
                if ns.TrialOn("dgid") then
                    handled = true
                    owned[#owned + 1] = { t = GetTime(), unit = unit, guid = guid }
                end
                if who ~= "dup" then
                    if ns.TrialOn("dgid") then
                        -- identity unknown: the unit still gets its own bar, text and sound are not repeated
                        if who == "unknown" then ns.Rec("rule", m.key, "dedupe_unknown", unit) end
                        local barId = ns.FireSpell(boss, m, unit, dur, who == "unknown")
                        if barId then castBars[unit] = { id = barId, key = m.key, spell = spell, guid = guid } end
                    else
                        ns.Rec("shadow", "id", m.key, short, unit)
                    end
                end
            elseif not m then
                -- readable but unlisted: nothing to do, the raw row already has it
            end
        end
        -- A bar ends only on an end event from the unit token it was opened on, and, when both ids are
        -- readable, only for the same spell.
        local cb = castBars[unit]
        if cb and (short == "STOP" or short == "SUCCEEDED" or short == "INTERRUPTED") then
            -- when both cast ids are readable, an end event of an earlier cast does not close the current bar
            local sameCast = cb.guid == nil or guid == nil or guid == cb.guid
            if sameCast and (cb.spell == nil or spell == nil or spell == cb.spell) then
                castBars[unit] = nil
                if ns.BarStop(cb.id, short) then ns.Out(cb.key, 0, "bar", "end", "-", short) end
            end
        end

        -- 2b. the current target's cast, shown by display pass-through (trial "dgcast", five-man encounters)
        if unit == "target" and boss.dungeon and hostile then
            if short == "START" or short == "CHANNEL_START" then
                if not handled and ownedById(unit, guid) then handled = true end
                if not handled then
                    if ns.TrialOn("dgcast") then targetCastStart(spellID, short == "CHANNEL_START", guid)
                    else ns.Rec("shadow", "generic", unit) end
                end
            else
                slotEndEvent("dungeon", short, guid)
            end
        end
    end      -- on

    -- 3. resync by anonymous channel start (trial)
    if short == "CHANNEL_START" and boss.resync and level == -1 and hostile then
        if dedupe("resync", 20) then
            ns.Rec("rule", "resync", "dedupe")
        elseif ns.TrialOn("resync") then
            ns.TimelineSignal(boss.byKey[boss.resync], false)
        else
            local verdict, round = ns.TimelineSignal(boss.byKey[boss.resync], true)
            ns.Rec("shadow", "resync", boss.resync, verdict, round)
        end
    end
end

for _, ev in ipairs(castEvents) do
    ns.On(ev, onCast)
end

-- The "target" token now points at something else: its end events no longer belong to the bar.
ns.On("PLAYER_FOCUS_CHANGED",function()
    if ns.enc and ns.enc.endCasts then ns.enc.endCasts.focus=nil end
    forgetToken("focus")
    if slot then slot.focus=nil end
    if slot and slot.unit=="focus" then ns.CastEnd("retarget") end
end)
-- Optional tokens only. No dependency on Blizzard frames.
pcall(ns.On,"INSTANCE_ENCOUNTER_ENGAGE_UNIT",function()
    local casts=ns.enc and ns.enc.endCasts
    if casts then for u in pairs(casts) do if u:match("^boss%d+$") then casts[u]=nil end end end
end)
ns.On("PLAYER_TARGET_CHANGED", function()
    if ns.enc and ns.enc.endCasts then ns.enc.endCasts.target=nil end
    forgetToken("target")
    ownedForget("target")     -- only what was seen on the target token; name plate tokens still point at their units
    if slot then slot.aliasStart=nil end
    if slot and slot.unit == "target" then ns.CastEnd("retarget") end
    local cb = castBars.target
    if not ns.enc or not cb then return end
    castBars.target = nil
    if ns.BarStop(cb.id, "retarget") then ns.Out(cb.key, 0, "bar", "cancel", "-", "retarget") end
end)

ns.On("NAME_PLATE_UNIT_REMOVED", function(_, unit)
    unit = ns.pub(unit)
    if type(unit) ~= "string" then return end
    if ns.enc and ns.enc.endCasts then ns.enc.endCasts[unit]=nil end
    forgetToken(unit)
    ownedForget(unit)
    if slot and slot.unit == unit then
        local ok,valid=false,false
        if slot.aliasStart then ok,valid=pcall(targetProof,slot,false) end
        local alias="target"
        if not (ok and valid) and slot.focus then
            alias="focus"
            ok,valid=pcall(focusProof,slot,false)
        end
        if ok and valid then
            pcall(ns.SlotTrace,"link","retain",slot,alias,false)
            if alias=="focus" then slot.guid=slot.focus.guid else slot.focus=nil end
            slot.unit,slot.aliasStart,slot.plateBar=alias,nil,nil
            ns.Rec("rule","raidcast","retain")
        else
            if alias=="focus" or not slot.aliasStart or not ok then
                pcall(ns.SlotTrace,"link",alias=="focus" and "changed" or slot.aliasStart and "error" or "noAlias",slot,alias,false)
            end
            ns.CastEnd("unit_gone")
        end
    end
    local cb = castBars[unit]
    if not ns.enc or not cb then return end
    castBars[unit] = nil
    if ns.BarStop(cb.id, "unit_gone") then ns.Out(cb.key, 0, "bar", "cancel", "-", "unit_gone") end
end)

ns.On("UNIT_TARGETABLE_CHANGED", function(_, unit)
    if not ns.enc then return end
    unit = ns.pub(unit)
    if type(unit) ~= "string" or friendlyToken(unit) then return end
    ns.Rec("TARGETABLE", unit, UnitCanAttack("player", unit), UnitLevel(unit))
end)

-- Only whether the event arrived and whether its text is readable; never the text itself.
ns.On("CHAT_MSG_MONSTER_YELL", function(_, text, name)
    if not ns.enc then return end
    ns.Rec("YELL", ns.readable(text), ns.readable(name))
    -- 1.6.4: the recognition of the boss gets the arrival only (no text, no name), not through boss.pattern
    if ns.RecogYell and ns.enc.boss then ns.Checked("recogError","yell",ns.RecogYell, ns.enc.boss) end
end)

-- 1.3.7: the boss emote line (DBM-Raids-Vanilla reads its arrival as a Deep Breath in the restricted branch). Same rule as the yell
-- above: only whether the event arrived and whether its text and name are readable, never the text or the name.
ns.On("CHAT_MSG_MONSTER_EMOTE", function(_, text, name)
    if not ns.enc then return end
    ns.Rec("EMOTE", ns.readable(text), ns.readable(name))
    -- 1.6.5: the recognition of the boss gets the arrival only (no text, no name), like the yell
    if ns.RecogEmote and ns.enc.boss then ns.Checked("recogError","emote",ns.RecogEmote, ns.enc.boss) end
end)

-- Probe: can the addon see the player's own listed debuffs during the encounter?
ns.On("UNIT_AURA", function(_, unit)
    if not ns.enc or ns.pub(unit) ~= "player" then return end
    if auraProbe >= 50 or auraEvents >= 300 then return end
    auraEvents = auraEvents + 1
    local get = C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID
    if not get then return end
    local map = ns.enc.map
    for _, a in ipairs(ns.auraList or {}) do
        if a.map == map and a.unit ~= "cotank" and a.trig == 0 then      -- co-tank entries watch another unit; each self debuff is probed once
            local ok, data = pcall(get, a.spell)
            if not ok then
                auraProbe = auraProbe + 1
                ns.Rec("probe", "aura", a.spell, "error")
            elseif issecretvalue and issecretvalue(data) then
                auraProbe = auraProbe + 1
                ns.Rec("probe", "aura", a.spell, "secret")
            elseif type(data) == "table" then
                auraProbe = auraProbe + 1
                -- which fields an addon could use to recognise the debuff; the table itself may be inaccessible
                local can = true
                if canaccesstable then
                    local okc, v = pcall(canaccesstable, data)
                    can = okc and v == true
                end
                local okf, f1, f2, f3
                if can then
                    okf, f1, f2, f3 = pcall(function()
                        return ns.readable(data.spellId), ns.readable(data.applications), ns.readable(data.expirationTime)
                    end)
                end
                if can and okf then ns.Rec("probe", "aura", a.spell, "present", f1, f2, f3)
                else ns.Rec("probe", "aura", a.spell, "inaccessible") end
            end
        end
    end
end)

-- All starts share ownership and cancellation, even when a spell field
-- is restricted. A readable contradiction takes precedence over inference.
do
local clock=ns.PhaseClock
local function tracePhase(why)
    pcall(ns.Monitor,"phaseEvent",why)
end
local function reject(r,why)
    ns.Monitor(r.slot=="ring" and "ringEvent" or "waveEvent",why)
end
local function timeAPI(channel)
    if channel then return UnitChannelInfo end
    return UnitCastingInfo
end
-- Only an explicitly empty API response clears an anonymous clock.
local function empty(ok,...)
    if not ok then return false,"phaseInactive" end
    if select("#",...)==0 then return false,"phaseNoReturn" end
    for i=1,select("#",...) do
        local v=select(i,...)
        if issecretvalue and issecretvalue(v) or v~=nil then return false,"phaseInactive" end
    end
    return true,"phaseEmpty"
end
local function readTimes(unit,channel)
    local ok,_,_,_,a,b,_,g,eighth,ninth,tenth,eleventh=pcall(timeAPI(channel),unit)
    if not ok then return {} end
    local q={}
    if channel then q.id,q.bar=ns.pub(eighth),barKey(eleventh)
    else
        q.id,q.bar=ns.pub(ninth),barKey(tenth)
        g=ns.pub(g)
        if type(g)=="string" and g~="" then q.guid=g end
    end
    if type(q.id)~="number" then q.id=nil end
    a,b=ns.pub(a),ns.pub(b)
    if type(a)=="number" and type(b)=="number" then
        local now=GetTime()
        a,b=a/1000,b/1000
        if a>=ns.enc.t0-.08 and a<=now+.1 and b>now and b>a and b-a<=120 then q.start,q.finish=a,b
        else q.invalid=true end
    end
    return q
end
ns.ReadPhaseTimes=readTimes
local function owner(unit,r)
    local boss=ns.enc.boss
    local spec=boss.phaseEvidence
    local solo=boss.milestones and boss.milestones[1]
    local single=solo and solo.solo and solo.npc==r.npc
    return publicCaster(unit,r,true,not r.requireNPC and (single or spec and boss.phaseTimers[spec.spell]==r))
end
local function conflicts(s,guid,bar)
    return s.guid and guid and s.guid~=guid or s.bar and bar and s.bar~=bar
end
local function linked(s,guid,bar)
    return s.guid and s.guid==guid or s.bar and s.bar==bar
end
local function revise(s,a,b)
    s.start,s.finish,s.duration=a,b,b-a
    s.estimated=nil
    s.label=ns.L.phase[s.rule.label]
end
local function startClock(r,spell,unit,guid,bar,a,b,estimated,source)
    local boss=ns.enc.boss
    local m=boss.byKey[r.key]
    if not m then reject(r,"missing");return end
    local old=clock.Current(r.slot)
    if old and old.rule==r and old.finish>GetTime() and not r.duration then
        if a<old.start-.15 and not linked(old,guid,bar) and not old.estimated then return end
        if linked(old,guid,bar) or math.abs(old.start-a)<.15 or boss.phaseEvidence then
            -- A second unit can observe the same channel in progress. Never
            -- reset its digits, add time from arrival, or replace exact timing by a guess.
            if not estimated and a<=old.start+.15 then
                revise(old,a,b)
            end
            if not conflicts(old,guid,bar) then
                old.guid,old.bar=old.guid or guid,old.bar or bar
            end
            return true
        end
    end
    local s=clock.Start(r,m,a,b,nil,estimated)
    if s and not s.unit then s.unit,s.guid,s.bar,s.spell,s.source=unit,guid,bar,spell,source end
    return s~=nil
end
-- Shared by a public event and an already paired completion.
local function successPhase(e,r,spell,unit,guid,bar,now)
    local old=clock.Current(r.slot)
    if r.cancel then
        if old and old.enc==e and old.rule.key==r.cancel then clock.Stop(r.slot,old) end
        if not r.key then return end
    end
    e.phaseSeen=e.phaseSeen or {}
    local last=e.phaseSeen[spell]
    if last and now-last<r.lock then tracePhase("duplicate");return end
    e.phaseSeen[spell]=now
    local link=e.boss.phaseFollow
    if link and spell==link.from then
        clock.Arm(e,r,link.to,now)
    elseif clock.Resolve(e,r,now,unit,guid,bar) then
        return
    end
    startClock(r,spell,unit,guid,bar,now,now+r.duration,false,"success")
end
-- A model change is not a cast. The public timer rule still has its own
-- independent success path. Anonymous plates need the same, uninterrupted
-- transformation token as well as the encounter's timing and public traits.
local function modelChange(e,spec,u)
    local boss=e.boss
    local r=boss.phaseTimers[spec.spell]
    local now=ns.Now()
    local round,_,hi=ns.PhaseWindow(boss,r.key,now,spec.slack)
    local future=not round and ns.PhaseWindow(boss,r.key,now+spec.advance,spec.transformSlack)
    u=ns.pub(u)
    if type(u)~="string" then tracePhase("unitUnknown");return end
    local plate=u:match("^nameplate[1-9]%d?$")
    if not plate and u~="target" and u~="focus" and not u:match("^boss[1-5]$") then return end
    local marks=e.phaseModels
    if not round and not future then
        if marks then marks[u]=nil end
        tracePhase("modelOutside");return
    end
    if ns.pub(UnitExists(u))~=true or ns.pub(UnitIsPlayer(u))~=false
        or ns.pub(UnitCanAttack("player",u))~=true or ns.pub(UnitIsDead(u))~=false then
        if marks then marks[u]=nil end
        tracePhase("modelUnit");return
    end
    local npc=ns.PublicCreature(u)
    local level=ns.pub(UnitLevel(u))
    local power=ns.pub(UnitPowerType(u))
    if npc and npc~=r.npc or level and level~=-1 or power~=spec.power then
        if marks then marks[u]=nil end
        tracePhase(npc and npc~=r.npc and "sourceConflict" or "modelTraits");return
    end
    if future then
        if plate and level==-1 then
            e.phaseModels=marks or {}
            e.phaseModels[u]={round=future,at=now}
            tracePhase("modelAnchor")
        end
        return
    end
    local anchor=marks and marks[u]
    if not npc and not (plate and level==-1 and anchor and anchor.round==round
        and math.abs(now-anchor.at-spec.advance)<=spec.transformSlack) then
        tracePhase("sourceUnknown");return
    end
    if e.modelRound==round or (e.phaseSeen and e.phaseSeen[spec.spell]
        and GetTime()-e.phaseSeen[spec.spell]<r.lock) then tracePhase("duplicate");return end
    e.modelRound=round
    clock.Estimate(e,r,e.t0+math.min(now,hi),"modelEstimate")
end
ns.On("UNIT_MODEL_CHANGED",function(_,u)
    local e=ns.enc
    local spec=e and e.boss and e.boss.phaseModel
    if not spec or e.closing or not ns.db.enabled or not ns.TrialOn("recast") then return end
    if not pcall(modelChange,e,spec,u) then
        e.phaseModels=nil
        tracePhase("modelReadFailed")
    end
end)
local function dropModel(_,u)
    local e=ns.enc
    if not e or not e.phaseModels then return end
    u=ns.pub(u)
    if type(u)=="string" then e.phaseModels[u]=nil else e.phaseModels=nil end
end
ns.On("NAME_PLATE_UNIT_REMOVED",dropModel)
ns.On("NAME_PLATE_UNIT_ADDED",dropModel)
local function phaseReady(boss)
    local e=ns.enc
    if e and e.boss==boss and not e.closing and ns.db.enabled and ns.TrialOn("recast") then return e end
end
function ns.PhaseConfirmed(boss,spell,unit,at)
    local e=phaseReady(boss)
    local r=e and boss.phaseTimers and boss.phaseTimers[spell]
    if not r or r.event~="SUCCEEDED" or not r.duration then return end
    if at<0 or at>ns.Now()+.1 or at+r.duration<=ns.Now() then tracePhase("expired");return end
    -- This path already passed the recognizer's source and completion checks.
    -- A diagnostic lookup must not authorize or veto the paired completion.
    local ok,id=pcall(ns.PublicCreature,unit)
    tracePhase(ok and id==r.npc and "paired" or "pairedUnknown")
    successPhase(e,r,spell,unit,nil,nil,e.t0+at)
end
function ns.PhaseFromCast(boss,key,unit,guid,bar,at,finish,estimated)
    local e=phaseReady(boss)
    local m=e and boss.byKey[key]
    local r=m and boss.phaseTimers and boss.phaseTimers[m.spell]
    if not r or r.key~=key or r.event~="START" or not owner(unit,r) or at<0 or finish<=ns.Now() then return end
    return startClock(r,m.spell,unit,guid,bar,e.t0+at,e.t0+finish,estimated,"paired")
end
-- Forward just this CHANNEL_START result to the subsequent phase handler.
function ns.AcceptPhase(boss,unit,guid,t,trusted)
    local e=ns.enc
    if e and e.boss==boss then e.phaseAnchor={unit=unit,guid=guid,start=e.t0+t,trusted=trusted} end
end
local function checkWind(e,spec,r,unit,guid,bar,q)
    if not (bar or guid) then return end
    local origin=q.start or GetTime()
    local age=origin-e.t0
    local fire=e.boss.byKey[spec.to].times
    local frost=false
    for i,w in ipairs(e.boss.byKey[spec.from].times) do
        if fire[i] and age>=w[2] and age<fire[i][1] then frost=true;break end
    end
    if not frost then return end
    local p=e.phaseCheck
    if p and not conflicts(p,guid,bar) and linked(p,guid,bar) then
        p.units[unit]=true
        return
    end
    p={guid=guid,bar=bar,units={[unit]=true}}
    e.phaseCheck=p
    ns.After(math.max(0,origin+spec.check-GetTime()),function()
        if e.phaseCheck~=p then return end
        e.phaseCheck=nil
        if not ns.db.enabled or not ns.TrialOn("recast") then return end
        for u in pairs(p.units) do
            if owner(u,r) then
                local live=readTimes(u,false)
                if not live.invalid and linked(p,live.guid,live.bar)
                    and not conflicts(p,live.guid,live.bar) and (not live.id or live.id==spec.spell)
                    and (not live.start or math.abs(live.start-origin)<.15) then
                    local finish=live.finish or origin+spec.estimate
                    if finish>GetTime() then
                        startClock(r,spec.spell,u,guid,bar,live.start or origin,finish,not live.finish,"persistent")
                    end
                    return
                end
            end
        end
    end,"phase")
end
local function phase(event,unit,guid,spell,rawBar,interruptedBar)
    local e=ns.enc
    local boss=e.boss
    local rules=boss.phaseTimers
    local anchor=e.phaseAnchor
    e.phaseAnchor=nil
    if e.closing or not ns.db.enabled or not ns.TrialOn("recast") then return end
    unit,guid,spell=ns.pub(unit),ns.pub(guid),ns.pub(spell)
    if type(unit)~="string" or friendlyToken(unit) then return end
    if type(guid)~="string" or guid=="" then guid=nil end
    if type(spell)~="number" then spell=nil end
    local short=event:sub(16)
    local bar=eventBar(short,rawBar,interruptedBar)
    local now=GetTime()
    local success=short=="SUCCEEDED"
    local start=short=="START" or short=="CHANNEL_START"
    local update=short=="DELAYED" or short=="CHANNEL_UPDATE"
    if not start then
        local p=e.phaseCheck
        if p and not update and short~="CHANNEL_STOP" and linked(p,guid,bar) and not conflicts(p,guid,bar) then e.phaseCheck=nil end
        for _,slot in ipairs({"ring","wave"}) do
            local s=clock.Current(slot)
            if s and s.enc==e and not s.rule.duration and (not spell or s.spell==spell) and not conflicts(s,guid,bar) then
                local channel=s.rule.event=="CHANNEL_START"
                local match=linked(s,guid,bar)
                if update and channel==(short=="CHANNEL_UPDATE") and (match or s.unit==unit) then
                    local q=readTimes(unit,channel)
                    if q.start and (not q.id or s.spell==q.id) and not conflicts(s,q.guid,q.bar)
                        and owner(unit,s.rule) and (match or math.abs(q.start-s.start)<.05) then
                        revise(s,q.start,q.finish)
                    end
                elseif (short=="STOP" and not channel) or (short=="CHANNEL_STOP" and channel)
                    or (success and not channel) or short=="FAILED" or short=="INTERRUPTED" then
                    if match then clock.Stop(slot,s)
                    elseif s.unit==unit and owner(unit,s.rule) then
                        local ended,why=empty(pcall(timeAPI(channel),unit))
                        if ended then clock.Stop(slot,s) end
                        if ns.ClockNote then pcall(ns.ClockNote,s.rule.key,why) end
                    end
                end
            end
        end
    end
    if not (success or start) then return end
    local spec=boss.phaseEvidence
    local channel=short=="CHANNEL_START"
    local q
    if start then
        if spell and not rules[spell] then return end
        q=readTimes(unit,channel)
        if q.invalid or spell and q.id and spell~=q.id or conflicts(q,guid,bar) then return end
        spell,bar,guid=spell or q.id,bar or q.bar,guid or q.guid
    end
    local inferred=not spell
    if inferred and start and spec and (channel and spec.channel or not channel and spec.check) then spell=spec.spell end
    if not spell then tracePhase("noSpell");return end
    local r=rules[spell]
    if not r or short~=r.event then return end
    local eligible,why=owner(unit,r)
    if not eligible then tracePhase(why);reject(r,"denied");return end
    if success then
        tracePhase("direct")
        successPhase(e,r,spell,unit,guid,bar,now)
        return
    end
    if spec and spec.check and inferred then
        checkWind(e,spec,r,unit,guid,bar,q)
    elseif q.start then
        if inferred and not (anchor and anchor.unit==unit) then tracePhase("noAnchor");return end
        startClock(r,spell,unit,guid,bar,q.start,q.finish,false,inferred and "channel" or "public")
    elseif spec and spec.channel and anchor and anchor.trusted and anchor.unit==unit then
        startClock(r,spell,unit,guid,bar,anchor.start,anchor.start+spec.estimate,true,"anchor")
    else tracePhase("noAnchor");reject(r,"restricted") end
end
-- FAILED already reaches the phase timer. Do not send it to normal cast
-- dispatch: several legacy handlers interpret any end event as a stop.
local function failed(_, unit, rawGuid, rawSpell,rawBar)
    local boss = ns.enc and ns.enc.boss
    if not boss or boss.dungeon then return end
    unit=ns.pub(unit)
    if type(unit)~="string" or friendlyToken(unit) then return end
    if UnitIsPlayer and ns.pub(UnitIsPlayer(unit))==true then return end
    local hostile=ns.pub(UnitCanAttack("player",unit))
    if hostile==false then return end
    local guid,spell=ns.pub(rawGuid),ns.pub(rawSpell)
    if type(guid)~="string" then guid=nil end
    if ns.ClockCast then
        local ok,level=pcall(UnitLevel,unit)
        pcall(ns.ClockCast,"FAILED",unit,guid,hostile,ok and ns.pub(level) or nil,spell,nil,nil,nil,barKey(rawBar))
    end
    if ns.RecogFailure then ns.RecogFailure(boss,unit,guid,spell,barKey(rawBar)) end
end
local function event(...)
    if ns.enc and ns.enc.boss and ns.enc.boss.phaseTimers then
        ns.Checked("phaseError","handler",phase,...)
    end
end
for _,name in ipairs(castEvents) do ns.On(name,event) end
for _,name in ipairs({"UNIT_SPELLCAST_FAILED","UNIT_SPELLCAST_DELAYED","UNIT_SPELLCAST_CHANNEL_UPDATE"}) do ns.On(name,event) end
ns.On("UNIT_SPELLCAST_FAILED",failed)
end

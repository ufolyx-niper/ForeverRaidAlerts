local _, ns = ...

-- 1.5.1 research capture. Record only: nothing here shows, plays or decides anything. In the three raid maps and in Blackrock Spire (1.6.1) an encounter writes
-- extra rows into session.xrows (never into session.rows) and a status table into session.xcap. Row formats (after the time column):
--   <t>|grp|<seq>|<rows>|<hp members, comma separated>|<school>=<members>;<school>=<members>     one segment of one frame
--   <t>|np+|<seq>|<rows>|<unit>|<hostile>|<level>|<class>|<in combat>
--   <t>|np-|<seq>|<rows>|<unit>
--   <t>|tgt|<seq>|<rows>|<exists>|<hostile>|<level>|<class>        (foc: the same for the focus)
--   <t>|roster|<seq>|<rows>|<group size>
-- seq counts in order of arrival within the encounter; rows is the length of session.rows at that moment, so that a row can be
-- placed among the old rows. Group members are numbered inside the encounter (raidN gives N, the player alone gives 0), never named.
-- Values of events and of Unit calls are checked with issecretvalue before they are read; the amount of UNIT_COMBAT is never touched.

local MAX_GRP, MAX_OTHER, KEEP_SESSIONS = 6000, 1500, 30
local RAID_MAPS = { [2981] = true, [3052] = true, [249] = true, [229] = true }     -- 1.6.1: 229 is Blackrock Spire (the upper encounters; the map number is shared with the lower dungeon)

local regFail = 0   -- handlers that ns.On refused to register at load time (written into xcap.regFail at the start of an encounter)
local S      -- capture state of the encounter being recorded, nil when this encounter is not captured

local function isSecret(v) return issecretvalue ~= nil and issecretvalue(v) end

local function stamp() return string.format("%.3f", ns.Now()) end

-- Calls a Unit* or group function and encodes the result: "na" when missing, "err" when it raises, "?" when protected.
local function safe(fn, ...)
    if not fn then return "na" end
    local ok, v = pcall(fn, ...)
    if not ok then return "err" end
    return ns.Enc(v)
end

-- true (raid), false (not a raid) or nil (unknown: the call is missing, raises or returns a protected value). Unknown is never
-- treated as "not a raid": group member events are skipped while it lasts (counted in xcap.raidUnknown).
local function isRaid()
    if not IsInRaid then return nil end
    local ok, v = pcall(IsInRaid)
    if not ok or isSecret(v) then return nil end
    if v == true or v == 1 then return true end
    if v == false or v == 0 or v == nil then return false end
    return nil
end

-- Member number of a unit token: only raidN in a raid; outside a raid player (0) and partyN. nil for everything else.
local function memberOf(unit)
    if S.raid == true then
        local n = unit:match("^raid([1-9]%d*)$")
        return n and tonumber(n) or nil
    end
    if unit == "player" then return 0 end
    local n = unit:match("^party([1-9]%d*)$")
    return n and tonumber(n) or nil
end

local function sortedKeys(set)
    local out = {}
    for k in pairs(set) do out[#out + 1] = k end
    table.sort(out)
    return out
end

local function schoolKeys(dmg)
    local out = {}
    for k in pairs(dmg) do out[#out + 1] = k end
    table.sort(out, function(a, b)
        local na, nb = tonumber(a), tonumber(b)
        if na and nb then return na < nb end
        if na then return true end
        if nb then return false end
        return a < b
    end)
    return out
end

local function segLine(seg)
    local hp = sortedKeys(seg.hp)
    local hpText = #hp > 0 and table.concat(hp, ",") or "-"
    local parts = {}
    for _, k in ipairs(schoolKeys(seg.dmg)) do
        parts[#parts + 1] = k .. "=" .. table.concat(sortedKeys(seg.dmg[k]), ",")
    end
    local dmgText = #parts > 0 and table.concat(parts, ";") or "-"
    return table.concat({ seg.t, "grp", seg.seq, seg.rows, hpText, dmgText }, "|")
end

-- The frame in memory is written as a whole or not at all: at least one WOUND, or at least 3 different members with a health change.
-- A frame that does not fit into the rest of the grp limit is dropped entirely and the capture of grp stops for this encounter.
local function flush()
    local b = S.buf
    S.buf = nil
    if not b or #b.segs == 0 or S.grpStopped then return end
    if not (b.wound or b.nhp >= 3) then return end
    local x = S.x
    if x.grp + #b.segs > MAX_GRP then
        ns.Monitor("captureError","groupCut")
        x.grpCut = b.segs[1].t
        S.grpStopped = true
        return
    end
    local xr = S.xrows
    for i = 1, #b.segs do
        xr[#xr + 1] = segLine(b.segs[i])
        x.grp = x.grp + 1
    end
end

local function die(reason)
    if not S or S.dead then return end
    ns.Monitor("capture",reason)
    ns.Checked("captureError","flush",flush)
    S.buf = nil
    S.dead = true
    if not S.x.stop then S.x.stop = reason end
end

-- Handlers are wrapped: a failure ends the capture of this encounter and nothing else (the other handlers of the same event are
-- separate functions in Signals.lua and Core.lua and are not touched).
local function guarded(fn)
    return function(...)
        local st = S
        if not st or st.dead or not ns.enc then return end
        if ns.db.xcap == false then die("off"); return end
        local t0
        if debugprofilestop then
            local okT, v = pcall(debugprofilestop)
            if okT and type(v) == "number" then t0 = v end
        end
        local x = st.x
        x.events = x.events + 1
        local ok = pcall(fn, ...)
        if not ok then die("error") end
        if t0 then
            -- a failing timer only costs the figures, never the capture
            local okT, v = pcall(function()
                local d = debugprofilestop() - t0
                x.ms = (x.ms or 0) + d
                if d > (x.maxMs or 0) then x.maxMs = d end
            end)
            if not okT then t0 = nil end
        end
    end
end

-- A frame ends when an event with another GetTime value arrives.
local function advance(now)
    if S.buf and S.buf.t ~= now then flush() end
end

-- The segment the next member event belongs to: a new one when there is none, the last one was closed by another new row, or
-- session.rows has grown since it started.
local function segment(now)
    local b = S.buf
    if not b then
        b = { t = now, segs = {}, hp = {}, nhp = 0, wound = false }
        S.buf = b
    end
    local rows = #S.session.rows
    local s = b.segs[#b.segs]
    if not s or s.sealed or s.rows ~= rows then
        S.seq = S.seq + 1
        s = { seq = S.seq, rows = rows, t = stamp(), hp = {}, dmg = {} }
        b.segs[#b.segs + 1] = s
    end
    return b, s
end

-- A readable member number, or nil. Counts a protected token.
local function member(unit, now)
    if isSecret(unit) then S.x.uSecret = S.x.uSecret + 1; return nil end
    if type(unit) ~= "string" then return nil end
    if S.raidT ~= now then S.raid = isRaid(); S.raidT = now end
    if S.raid == nil then S.x.raidUnknown = S.x.raidUnknown + 1; return nil end
    return memberOf(unit)
end

local function onHealth(_, unit)
    if S.grpStopped then return end        -- nothing more is written for grp: no field is looked at
    local now = GetTime()
    local idx = member(unit, now)
    if not idx then return end
    advance(now)
    if S.grpStopped then return end
    local b, s = segment(now)
    s.hp[idx] = true
    if not b.hp[idx] then b.hp[idx] = true; b.nhp = b.nhp + 1 end
end

-- UNIT_COMBAT: unit, action, flag text, amount, school. The amount is never read.
local function onCombat(_, unit, action, _, _, school)
    if S.grpStopped then return end
    local now = GetTime()
    local idx = member(unit, now)
    if not idx then return end
    advance(now)
    if isSecret(action) then S.x.aSecret = S.x.aSecret + 1; return end
    if action ~= "WOUND" then return end
    if S.grpStopped then return end
    local typ
    if isSecret(school) then typ = "?"; S.x.sSecret = S.x.sSecret + 1
    elseif type(school) == "number" then typ = tostring(school)
    else typ = "?" end
    local b, s = segment(now)
    b.wound = true
    local set = s.dmg[typ]
    if not set then set = {}; s.dmg[typ] = set end
    set[idx] = true
end

-- A row that is not a member segment. It ends the segment in progress, so that the order of arrival can be read back.
local function other(kind, ...)
    local now = GetTime()
    advance(now)
    local b = S.buf
    if b then
        local s = b.segs[#b.segs]
        if s then s.sealed = true end
    end
    local x = S.x
    if x.other >= MAX_OTHER then
        if not x.otherCut then ns.Monitor("captureError","otherCut");x.otherCut = stamp() end
        return
    end
    S.seq = S.seq + 1
    local line = { stamp(), kind, S.seq, #S.session.rows, ... }
    local xr = S.xrows
    xr[#xr + 1] = table.concat(line, "|")
    x.other = x.other + 1
end

local function unitToken(unit)
    if isSecret(unit) then S.x.uSecret = S.x.uSecret + 1; return nil end
    if type(unit) ~= "string" then return nil end
    return unit
end

-- Once the other rows are full no Unit function is called any more; the segment in progress is still closed (order semantics).
local function otherFull() return S.x.other >= MAX_OTHER end

local function onPlateAdded(_, unit)
    if otherFull() then return other("np+") end
    unit = unitToken(unit)
    if not unit then return end
    other("np+", unit, safe(UnitCanAttack, "player", unit), safe(UnitLevel, unit), safe(UnitClassification, unit), safe(UnitAffectingCombat, unit))
end

local function onPlateRemoved(_, unit)
    if otherFull() then return other("np-") end
    unit = unitToken(unit)
    if not unit then return end
    other("np-", unit)
end

local function unitRow(kind, unit)
    if otherFull() then return other(kind) end
    local ok, ex = pcall(UnitExists, unit)
    if not ok then other(kind, "err", "-", "-", "-"); return end
    if isSecret(ex) then other(kind, "?", "-", "-", "-"); return end
    if not ex then other(kind, "0", "-", "-", "-"); return end
    other(kind, "1", safe(UnitCanAttack, "player", unit), safe(UnitLevel, unit), safe(UnitClassification, unit))
end

local function onTarget() unitRow("tgt", "target") end
local function onFocus() unitRow("foc", "focus") end

local function onRoster()
    S.raid = isRaid(); S.raidT = nil
    if otherFull() then return other("roster") end
    other("roster", safe(GetNumGroupMembers))
end

local function register(event, fn)
    local h = guarded(fn)
    local ok = pcall(ns.On, event, h)
    if not ok then regFail = regFail + 1 end
end
register("UNIT_HEALTH", onHealth)
register("UNIT_COMBAT", onCombat)
register("NAME_PLATE_UNIT_ADDED", onPlateAdded)
register("NAME_PLATE_UNIT_REMOVED", onPlateRemoved)
register("PLAYER_TARGET_CHANGED", onTarget)
register("PLAYER_FOCUS_CHANGED", onFocus)
register("GROUP_ROSTER_UPDATE", onRoster)

-- Called by the recorder when a session starts (the new session is already in ns.db.sessions). Prepares the capture, then trims
-- the xrows of the oldest sessions: only the newest KEEP_SESSIONS sessions that have xrows keep them.
function ns.CaptureStart(session)
    S = nil
    local map = ns.enc and ns.enc.map
    if type(map) == "number" and RAID_MAPS[map] then
        local x = { on = ns.db.xcap ~= false, grp = 0, other = 0, events = 0, uSecret = 0, aSecret = 0, sSecret = 0, raidUnknown = 0, regFail = regFail }
        session.xcap = x
        ns.Monitor("capture",x.on and "active" or "off")
        if x.on and regFail>0 then ns.Monitor("captureError","registration") end
        if x.on then
            session.xrows = {}
            S = { session = session, x = x, xrows = session.xrows, seq = 0 }
        end
    end
    local kept = 0
    local list = ns.db.sessions
    for i = #list, 1, -1 do
        local s = list[i]
        if type(s) == "table" and s.xrows ~= nil then
            kept = kept + 1
            if kept > KEEP_SESSIONS then s.xrows = nil end
        end
    end
end

-- Called by the recorder before the session closes: the frame in memory is written, then the capture stops.
function ns.CaptureEnd()
    local st = S
    if not st then return end
    if not st.dead then
        local ok = pcall(flush)
        if not ok then ns.Monitor("captureError","flush") end
        ns.Monitor("capture",ok and "closed" or "error")
        if not ok and not st.x.stop then st.x.stop = "error" end
        if not st.x.stop then st.x.stop = "end" end
    end
    S = nil
end

-- The switch was turned off during the encounter: the frame in memory is written and the capture of this encounter stops for good.
function ns.CaptureOff()
    die("off")
end

local ADDON, ns = ...

local MAX_ROWS = 6000
local MAX_SESSIONS = 40
ns.MAX_ROWS = MAX_ROWS

local cur
local lastRole       -- the effective role last written to the recording (header value at the start)

-- Field encoding: readable values as text, nil as "-", secret values as "?".
local function enc(v)
    if issecretvalue and issecretvalue(v) then return "?" end
    if v == nil then return "-" end
    if v == true then return "1" elseif v == false then return "0" end
    return tostring(v)
end
ns.Enc = enc

local function secretState()
    local out = {}
    if C_Secrets then
        for _, name in ipairs({ "ShouldAurasBeSecret", "ShouldCooldownsBeSecret", "ShouldUnitIdentityBeSecret", "ShouldUnitHealthMaxBeSecret" }) do
            local fn = C_Secrets[name]
            if fn then
                local ok, v
                if name == "ShouldUnitHealthMaxBeSecret" then ok, v = pcall(fn, "target")
                else ok, v = pcall(fn) end
                out[name] = ok and enc(v) or "error"
            else
                out[name] = "missing"
            end
        end
    else
        out.C_Secrets = "missing"
    end
    return out
end

-- Settings that decide what the timetable alerts do, copied into the header (schema 2, 1.3.7). Values as stored, nothing
-- from the game is read except the voice pack in use.
local function settingsHeader(e)
    local okP, pack = pcall(ns.VoiceCurrent)
    local set = {}
    local prefix = e.boss and (tostring(e.boss.id) .. ":")
    if prefix then
        for k, v in pairs(ns.db.mech) do
            if type(k) == "string" and k:sub(1, #prefix) == prefix then set[k] = v end
        end
    end
    return {
        schema = 2, lead = ns.db.lead, voice = ns.db.voice, voicePack = okP and pack or false, timerVoice = ns.db.timerVoice ~= false,
        channel = ns.db.channel, castText = ns.db.castText, castSound = ns.db.castSound, mechSet = set,
    }
end

function ns.RecorderStart()
    local e = ns.enc
    cur = {
        v = ns.version, map = e.map, enc = e.id or "?", diff = e.difficulty, size = e.size,
        wall = e.wall, role = ns.Role(), roleManual = (ns.db.role == "TANK" or ns.db.role == "HEALER" or ns.db.role == "DAMAGER"),
        known = e.boss and true or false, enabled = ns.db.enabled,
        secrets = {}, aura = {}, rows = {},
        cfg = {}, trial = {}, counts = {},
    }
    local list = ns.db.sessions
    table.insert(list, cur)
    while #list > MAX_SESSIONS do table.remove(list, 1) end
    local ok, aura = ns.Try("aura-header", nil, ns.AuraStates)
    if ok then cur.aura = aura end
    cur.secrets = secretState()
    if ns.PersonalDiagnostics then ns.Try("personal-state",nil,ns.PersonalDiagnostics,true) end
    if ns.RaidListDiagnostics then ns.Try("list-state",nil,ns.RaidListDiagnostics) end
    -- Switch states at the pull, so the offline check knows which channels were supposed to fire.
    if e.boss then
        for key, m in pairs(e.boss.byKey) do
            cur.cfg[key] = (ns.MechOn(e.boss, m, "bar") and "1" or "0") .. (ns.MechOn(e.boss, m, "text") and "1" or "0") .. (ns.MechOn(e.boss, m, "sound") and "1" or "0")
        end
    end
    for _, k in ipairs({ "resync", "dgid", "dgcast", "dgaura", "raidcast", "pattern", "recast", "reraid", "targetAid" }) do cur.trial[k] = ns.TrialOn(k) end
    for k, v in pairs(settingsHeader(e)) do cur[k] = v end
    lastRole = cur.role
    -- 1.5.1: research capture (Capture.lua). A failure here must never stop the recorder.
    if ns.CaptureStart then
        local okC = pcall(ns.CaptureStart, cur)
        if not okC then
            cur.xcap = cur.xcap or { on = true, grp = 0, other = 0, events = 0, uSecret = 0, aSecret = 0, sSecret = 0 }
            cur.xcap.stop = "error"
        end
    end
end

-- Detach first, even if finalizing the header fails. The saved rows stay in sessions.
function ns.ReleaseRecording(reason, success)
    local s = cur
    cur, lastRole = nil, nil
    ns.Try("capture-end", nil, ns.CaptureEnd)
    if s then
        s.reason = reason
        s.result = success == nil and "-" or tostring(success)
        s.dur = math.floor(ns.Now() * 1000 + 0.5) / 1000
    end
end
ns.RecorderEnd = ns.ReleaseRecording

function ns.RecorderNote(note)
    ns.db.notes = ns.db.notes or {}
    table.insert(ns.db.notes, time() .. " " .. note)
    while #ns.db.notes > 20 do table.remove(ns.db.notes, 1) end
end

-- Diagnostic counter, kept per session. Counts are taken before any filtering, so an empty recording can be
-- told apart from "the client sent nothing".
function ns.Count(key)
    if not cur then return end
    cur.counts[key] = (cur.counts[key] or 0) + 1
end

-- kind: raw event name, or "out" / "shadow" / "rule" / "probe".
local function write(kind, ...)
    if not cur then return end
    local rows = cur.rows
    if #rows >= MAX_ROWS then
        if not cur.truncated then cur.truncated = string.format("%.3f", ns.Now()) end
        return
    end
    local n = select("#", ...)
    local parts = { string.format("%.3f", ns.Now()), kind }
    for i = 1, n do parts[i + 2] = enc((select(i, ...))) end
    rows[#rows + 1] = table.concat(parts, "|")
end

function ns.Rec(kind, ...)
    if cur and not pcall(write, kind, ...) then ns.Fault("record", kind) end
end

function ns.Recording() return cur ~= nil end

-- The session being recorded (nil outside an encounter). Capture.lua writes its own arrays into it.
function ns.RecSession() return cur end

-- 1.3.7 input rows. A setting changed during an encounter: "cfg|<item>" followed by the given columns (none for "reset",
-- one for most, two for "mech" and "voice"). Written before whatever the change sets off, so an input row comes before the
-- output rows it causes. Outside an encounter nothing is written.
function ns.RecCfg(item, ...)
    ns.Rec("cfg", item, ...)
end

-- The effective role as the engine reads it for a decision (ns.RoleOK): written when it differs from the last one written.
function ns.RecRole(role)
    if not cur or role == lastRole then return end
    lastRole = role
    ns.Rec("cfg", "role", role)
end

-- Output row: mechanism key, round, channel (bar/text/sound), action, basis (clock/signal/id), extra.
function ns.Out(key, round, channel, action, basis, extra)
    ns.Rec("out", key, round, channel, action, basis, extra)
end

-- Fixed-size samples only. No monitoring in per-frame updates, casts or combat timers.
local stats, ticket, lastRefresh = {}, 0, nil
local MIN_FIGHT, REFRESH_GAP = 5, 30
ns.perfStats = stats
local function number(fn, ...)
    local ok, x = pcall(fn, ...)
    if ok then
        x = ns.pub(x)
        if type(x) == "number" and x >= 0 and x < math.huge then return x end
    end
end

local function field(t, key)
    t = ns.pub(t)
    if type(t) == "table" and (not canaccesstable or canaccesstable(t)) then return ns.pub(t[key]) end
end

local function metric(key)
    local id = field(field(Enum, "AddOnProfilerMetric"), key)
    local get = field(C_AddOnProfiler, "GetAddOnMetric")
    if id and get then return number(get, ADDON, id) end
end

local function memory()
    local kb = number(GetAddOnMemoryUsage, ADDON)
    if kb and kb > 0 then return kb end
end

function ns.PerfElapsed(key, start)
    ns.db.perfStats = stats
    local finish = start and ns.PerfClock()
    if finish and finish > start then stats[key] = (finish-start)*1000 end
end

local function safeToSample()
    return not ns.enc and ns.pub(InCombatLockdown()) == false and ns.pub(UnitAffectingCombat("player")) == false
        and ns.pub(IsEncounterInProgress()) == false
end

function ns.PerfRefresh()
    if not ns.db.perfEnabled or not safeToSample() then return ns.L.perfBlocked end
    local now = number(GetTime)
    if not now or not UpdateAddOnMemoryUsage or not GetAddOnMemoryUsage then return ns.L.perfMissing end
    if lastRefresh and now-lastRefresh < REFRESH_GAP then return ns.L.perfWait end
    lastRefresh = now
    if not pcall(UpdateAddOnMemoryUsage) then return ns.L.perfMissing end
    local kb = memory()
    if not kb then return ns.L.perfMissing end
    stats.manualKB, stats.manualAt = kb, time()
end

local function world()
    ticket = ticket + 1
    if not ns.db.perfEnabled or ns.enc or not (ns.pub(C_AddOnProfiler) or ns.pub(GetAddOnMemoryUsage)) then return end
    local id, token, map = ticket, ns.token, ns.CurrentMap()
    if not map then return end
    C_Timer.After(5, function()
        if id ~= ticket or token ~= ns.token or not ns.db.perfEnabled then return end
        pcall(function()
            if not safeToSample() or ns.CurrentMap() ~= map then return end
            local _, kind = GetInstanceInfo()
            kind = ns.pub(kind)
            if type(kind) ~= "string" then return end
            stats[kind == "none" and "outside" or "instance"] = {
                map = map, at = time(), recentMs = metric("RecentAverageTime"), cachedKB = memory() }
            if ns.PerfDisplay then ns.PerfDisplay() end
        end)
    end)
end
ns.On("PLAYER_ENTERING_WORLD", world)
ns.On("ZONE_CHANGED_NEW_AREA", world)

function ns.PerfToggle(on)
    ns.db.perfEnabled = on
    ticket = ticket + 1
    if not on and ns.enc then ns.enc.perf = nil end
    if on then ns.db.perfStats = stats; pcall(world) end
end

local function snapshot()
    return { avg = metric("EncounterAverageTime"), peak = metric("PeakTime"),
             over5 = metric("CountTimeOver5Ms"), over10 = metric("CountTimeOver10Ms"), cachedKB = memory() }
end

function ns.PerfStart(e)
    if cur then e.perf = { session=cur, start=snapshot(), cancelErrors=0 } end
end

function ns.PerfEnd(e)
    local p = e.perf
    if not ns.db.perfEnabled or cur ~= p.session then return end
    local a,b = p.start,snapshot()
    local function delta(k)
        if a[k] and b[k] and b[k] >= a[k] and a.peak and b.peak and b.peak > 0 and b.peak >= a.peak then return b[k]-a[k] end
    end
    -- A client reading may still describe the prior fight. Never infer a per-fight peak or memory change.
    local avg = ns.Now() >= MIN_FIGHT and a.avg and b.avg and b.avg > 0 and a.avg ~= b.avg and b.avg or nil
    cur.perf = { start=a, finish=b, avgReading=avg, over5=delta("over5"), over10=delta("over10"), cancelErrors=p.cancelErrors }
end

function ns.SessionText(s, includePerf)
    if not s then return "" end
    local head = {
        "FRA " .. tostring(s.v), "map=" .. tostring(s.map), "enc=" .. tostring(s.enc), "diff=" .. tostring(s.diff),
        "counts=" .. (function() local t = {}; for k, v in pairs(s.counts or {}) do t[#t + 1] = k .. "=" .. v end; table.sort(t); return #t > 0 and table.concat(t, ",") or "none" end)(),
        "size=" .. tostring(s.size), "wall=" .. tostring(s.wall), "dur=" .. tostring(s.dur), "result=" .. tostring(s.result),
        "reason=" .. tostring(s.reason), "role=" .. tostring(s.role), "rolemanual=" .. tostring(s.roleManual or false), "known=" .. tostring(s.known),
        "enabled=" .. tostring(s.enabled), "rows=" .. #s.rows, "truncated=" .. tostring(s.truncated or "no"),
    }
    -- The log viewer opts in. Keep the original export and all event offsets stable.
    if includePerf and type(s.perf) == "table" and type(s.perf.start) == "table" and type(s.perf.finish) == "table" then
        local p = s.perf
        head[#head+1] = ("perf clientAvgReadingMs=%s loginPeakAtEndMs=%s over5=%s over10=%s cachedKBStart=%s cachedKBEnd=%s cancelErrors=%s"):format(
            enc(p.avgReading), enc(p.finish.peak), enc(p.over5), enc(p.over10), enc(p.start.cachedKB), enc(p.finish.cachedKB), enc(p.cancelErrors))
    end
    local lines = { table.concat(head, " ") }
    local sec = {}
    for k, v in pairs(s.secrets or {}) do sec[#sec + 1] = k .. "=" .. tostring(v) end
    table.sort(sec)
    lines[#lines + 1] = "secrets " .. table.concat(sec, " ")
    local au = {}
    for k, v in pairs(s.aura or {}) do au[#au + 1] = k .. "=" .. tostring(v) end
    table.sort(au)
    lines[#lines + 1] = "aura " .. table.concat(au, " ")
    for i = 1, #s.rows do lines[#lines + 1] = s.rows[i] end
    -- 1.5.1: research capture. A session without xrows (older versions, capture off, other maps) exports exactly as before.
    if type(s.xrows) == "table" then
        local x = s.xcap or {}
        local function ms(v) return v ~= nil and string.format("%.3f", v) or "-" end
        lines[#lines + 1] = "--- xrows ---"
        lines[#lines + 1] = table.concat({
            "xcap", "on=" .. tostring(x.on), "stop=" .. tostring(x.stop or "-"),
            "grp=" .. (x.grp or 0), "other=" .. (x.other or 0), "grpcut=" .. tostring(x.grpCut or "-"), "othercut=" .. tostring(x.otherCut or "-"),
            "events=" .. (x.events or 0), "unitsecret=" .. (x.uSecret or 0), "actionsecret=" .. (x.aSecret or 0), "schoolsecret=" .. (x.sSecret or 0),
            "raidunknown=" .. (x.raidUnknown or 0), "regfail=" .. (x.regFail or 0),
            "ms=" .. ms(x.ms), "maxms=" .. ms(x.maxMs),
        }, " ")
        for i = 1, #s.xrows do lines[#lines + 1] = s.xrows[i] end
    end
    return table.concat(lines, "\n")
end

function ns.LastSession()
    local list = ns.db.sessions
    return list[#list]
end

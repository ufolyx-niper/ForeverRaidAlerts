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

-- Diagnostic v1: only fixed codes. boss_report.py reads these two lists.
-- State repeats cost no rows. Faults keep per-step totals even after truncation.
local diagKeys = "master requested selfSwitch bridgeSwitch personal extra co1 co2 filter supplement bridge bridgeAction ownership team candidates well wellSelf native fallback access scan route listRoster listLabels listGroup listPanel listRetry listPrep selfError extraError co1Error co2Error auraError listError wellError bridgeError"
local diagValues = "on off away strict standard inclusive all inactive ready waiting failed suspended degraded noapi nounit held free none unknown missing disabled blocked unhooked unready preview foreignOff capacity ineligible combat protected hidden unsupported taken restored changed restorePending restoreFailed hideFailed syncFailed absent unavailable candidate exact ordered public ranked self personalCandidate empty selfEmpty incomplete matched restricted globalSecret spellSecret globalUnknown spellUnknown apiMissing noRule review separate exclude thresholdOff staleRoster scanFailed panelFailed refreshFailed setupFailed denied bindFailed nameFailed timerFailed countFailed iconFailed spellFailed unitFailed create deactivate timer disable place unit group show size icon cooldown layer count time fallback motion redo_icon redo_size redo_cooldown row cleanup targets options cotanks event refresh enabled notRaid mapMismatch nativeMissing rebuilt rejected memberFailed identityFailed groupStopFailed groupStartFailed panelShowFailed panelHideFailed panelMaskFailed panelRestoreFailed hostHideFailed hostStopFailed hostStartFailed waitingIdentity unchanged partial paused retrying recovered rebind noMembers noFilter prebound"
local function dictionary(words)
    local t={}
    for word in words:gmatch("%S+") do t[word]=true end
    return t
end
local keys,values=dictionary(diagKeys),dictionary(diagValues)
local previous,pending={},{}
local function trace(key,value,prior)
    key,value=ns.pub(key),ns.pub(value)
    if not key or not value or not keys[key] or not values[value] then return end
    local d=cur and cur.diag
    local fault=key:sub(-5)=="Error"
    if not d then
        if fault and not cur then pending[key.."."..value]=true end
        return
    end
    if ns.pub(prior)==true then d.prior[key.."."..value]=true;return end
    if fault then
        local code=key.."."..value
        d.faults[code]=(d.faults[code] or 0)+1
        d.faultLast[code]=math.max(0,math.floor(ns.Now()*1000+.5))
        d.faultFirst[code]=d.faultFirst[code] or d.faultLast[code]
    end
    if previous[key]==value then return end
    local ms=math.max(0,math.floor(ns.Now()*1000+.5))
    local item=ms.."|"..key.."|"..value
    previous[key]=value
    if not fault then d.last[key]=item end
    if #d.events<128 then d.events[#d.events+1]=item
    else d.dropped=d.dropped+1;d.cut=d.cut or ms end
end
function ns.Diag(key,value,prior)
    pcall(trace,key,value,prior)
end
-- Independent from the 128 debuff changes and the ordinary combat rows.
-- boss_report.py reads the vocabulary here. Never pass a payload or unit name.
local moduleKeys = "chainReserveEvent lightningReserveEvent decayReserveEvent plateEvent phaseEvent ringEvent waveEvent phaseError bars framePaint frames watch frameError iconError advice targetError probe probeError castError timerError barError textError voiceError soundError delay recog recogError scheduleError capture captureError configError coreError textEvent barEvent teardownError sampling targetAid auraVoice timerVoice castText castSound"
local moduleValues = "single partial returned mixed cluster unmatched modelAnchor modelOutside modelUnit modelTraits modelReadFailed modelEstimate noSpell sourceUnknown sourceConflict unitUnknown unitRejected noAnchor expired paired pairedUnknown direct duplicate armed elapsed derived corrected invalidated masked on off waiting active inactive enabled disabled noRule noapi ready failed pending stopped resumed restricted denied role preview prepare layout bind refresh limit overflow title health percent stages marker paint selection observation button rebind layer target focus targetText name icon texture absent narrow replaced priority cleared noFrame missing refused playback stop withdraw request fallback queued cancelled expired switched sent superseded closed init handler signal cast yell emote mark cancel void healthRead castRead beam tether recognition schedule start timer create release cleanup record bar text callback groupCut otherCut error registration flush capped partial stable checking unknown reset performance status blocked unsupported"
local mkeys,mvalues=dictionary(moduleKeys),dictionary(moduleValues)
local activeModules,previousModules,history
history={}
local function moduleTime()
    return ns.enc and math.max(0,math.floor(ns.Now()*1000+.5)) or activeModules.ended or 0
end
local function monitor(k,v)
    k,v=ns.pub(k),ns.pub(v)
    if not k or not v or not mkeys[k] or not mvalues[v] then return end
    local failure=k:sub(-5)=="Error"
    local m=activeModules
    if not m then
        if failure then history[k.."."..v]=true end
        return
    end
    local event=k:sub(-5)=="Event"
    if not failure and not event then
        -- A target change can alternate waiting and settled on each tick.
        -- Keep the current state but budget the timeline for settled changes.
        m.last[k]=v
        if (k=="advice" and v=="checking") or previousModules[k]==v then return end
    end
    local code=k.."."..v
    local ms=moduleTime()
    if not failure and not event then
        previousModules[k]=v
        if #m.events<64 then m.events[#m.events+1]=ms.." "..k.." "..v
        else m.cut=m.cut or ms;m.dropped=m.dropped+1 end
        return
    end
    local point=m.stats[code]
    if not point then
        if m.used>=128 then m.overflow=m.overflow+1;return end
        point={first=ms,n=0}
        m.stats[code]=point
        m.used=m.used+1
    end
    point.n=point.n+1
    point.last=ms
end
function ns.Monitor(k,v)
    pcall(monitor,k,v)
end

-- Only for formerly isolated calls. Preserve pcall's success flag, never store the error.
function ns.Checked(k,v,fn,...)
    local ok=pcall(fn,...)
    if not ok then ns.Monitor(k,v) end
    return ok
end
function ns.EndMonitoring()
    activeModules,previousModules=nil,nil
end
function ns.MonitorSettings()
    local db=ns.db
    ns.Monitor("textEvent",db.actionText and "on" or "off")
    ns.Monitor("sampling",db.targetProbe==false and "off" or "on")
    if db.targetProbe==false then
        ns.Monitor("framePaint","disabled")
        ns.Monitor("watch","disabled")
        if ns.enc then ns.enc.framePaint=nil end
    elseif activeModules and activeModules.last.framePaint=="disabled" then
        ns.Monitor("framePaint","waiting")
        ns.Monitor("watch","unknown")
    end
    ns.Monitor("targetAid",ns.TrialOn("targetAid") and "on" or "off")
    ns.Monitor("auraVoice",db.auraVoice==false and "off" or "on")
    ns.Monitor("timerVoice",db.timerVoice==false and "off" or "on")
    ns.Monitor("castText",db.castText and "on" or "off")
    ns.Monitor("castSound",db.castSound=="off" and "off" or "on")
    if ns.FrameDiagnostics then ns.Checked("configError","status",ns.FrameDiagnostics) end
end
local function beginModules(e,d)
    local m={v=1,prior=history,events={},stats={},last={},used=0,dropped=0,overflow=0,sounds={}}
    history,activeModules,previousModules={},m,{}
    d.modules=m
    ns.Checked("configError","status",ns.MonitorSettings)
    ns.Monitor("advice",e.boss and e.boss.targets and "waiting" or "noRule")
    if ns.SoundDiagnostics then ns.Checked("soundError","registration",ns.SoundDiagnostics) end
end

local function startTrace(e)
    previous={}
    local d={v=1,events={},last={},faults={},faultFirst={},faultLast={},prior=pending,dropped=0,ids={}}
    pending={}
    cur.diag=d
    pcall(beginModules,e,d)
    local rule=e.boss and e.boss.raidList
    if rule then
        for _,id in ipairs(rule.ids) do d.ids[#d.ids+1]=id end
        if rule.stackControl then d.minimum=ns.db.raidWellMin end
    end
    ns.Diag("master",ns.db.enabled and "on" or "off")
    ns.Diag("requested",ns.db.personalMode)
    ns.Diag("selfSwitch",ns.db.auraBar and ns.db.auraBar.self==false and "off" or "on")
    ns.Diag("bridgeSwitch",ns.db.personalBridge and "on" or "off")
    local disposition=e.boss and e.boss.teamRoute
    if not rule and disposition=="team" then disposition="missing" end
    ns.Diag("team",not rule and (disposition or "noRule") or ns.db.raidList and "on" or "off")
    ns.Diag("candidates",ns.db.raidCandidates and "on" or "off")
    ns.Diag("wellSelf",ns.db.raidWellSelf and "on" or "off")
    if ns.BridgeDiagnostics then ns.BridgeDiagnostics() end
end

function ns.RecorderStart()
    local e = ns.enc
    ns.EndMonitoring()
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
    pcall(startTrace,e)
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
            ns.Monitor("captureError","start")
            cur.xcap.stop = "error"
        end
    end
end

-- Detach first, even if finalizing the header fails. The saved rows stay in sessions.
function ns.ReleaseRecording(reason, success)
    local s = cur
    if s and ns.enc and ns.enc.closing and ns.RaidListClose then pcall(ns.RaidListClose) end
    cur, lastRole = nil, nil
    if activeModules then pcall(function() activeModules.ended=moduleTime() end) end
    ns.Try("capture-end", nil, ns.CaptureEnd)
    if s then
        if activeModules and activeModules.last.delay=="queued" then ns.Monitor("delay","closed") end
        if s.diag then s.diag.closed=true end
        if not (ns.enc and ns.enc.closing) then ns.EndMonitoring() end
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

local function moduleText(lines,m)
    if type(m)~="table" or m.v~=1 then return end
    lines[#lines+1]="--- modules v1 (ms) ---"
    for _,item in ipairs(m.events) do lines[#lines+1]=item end
    local summary={}
    for k in pairs(m.prior) do summary[#summary+1]="prior "..k end
    for k,v in pairs(m.stats) do
        summary[#summary+1]=k.." x"..v.n.." "..v.first.."-"..v.last
    end
    for k,v in pairs(m.last) do summary[#summary+1]="last "..k.." "..v end
    for k,v in pairs(m.sounds) do
        summary[#summary+1]="aura "..k.." "..v.initial.." -> "..v.route.." changes="..v.changes.." last="..v.ms..(v.problem and " issue="..v.problem.." at="..v.problemMs or "")
    end
    table.sort(summary)
    for _,item in ipairs(summary) do lines[#lines+1]=item end
    lines[#lines+1]="dropped="..m.dropped.." firstDroppedMs="..tostring(m.cut or "-").." overflow="..m.overflow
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
    if includePerf and type(s.diag)=="table" and s.diag.v==1 then
        local ok=pcall(function()
            local d=s.diag
            lines[#lines+1]="--- diag v1 (ms) ---"
            for _,item in ipairs(d.events or {}) do if type(item)=="string" then lines[#lines+1]=item:gsub("|"," ") end end
            lines[#lines+1]="dropped="..tostring(d.dropped).." firstDroppedMs="..tostring(d.cut or "-").." closed="..tostring(d.closed==true)
            for _,name in ipairs({"prior","faults","faultFirst","faultLast","last"}) do
                local fields={}
                for k,v in pairs(d[name] or {}) do fields[#fields+1]=k.."="..tostring(v):gsub("|"," ") end
                table.sort(fields)
                lines[#lines+1]=name.." "..table.concat(fields," ")
            end
        end)
        if not ok then lines[#lines+1]="diag unavailable" end
        if not pcall(moduleText,lines,s.diag.modules) then lines[#lines+1]="modules unavailable" end
    end
    return table.concat(lines, "\n")
end

function ns.LastSession()
    local list = ns.db.sessions
    return list[#list]
end

local _, ns = ...

local MAX_ROWS = 6000
local MAX_SESSIONS = 40
ns.MAX_ROWS = MAX_ROWS

local cur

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
                local ok, v = pcall(fn)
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

function ns.RecorderStart()
    local e = ns.enc
    cur = {
        v = ns.version, map = e.map, enc = e.id or "?", diff = e.difficulty, size = e.size,
        wall = e.wall, role = ns.Role(), roleManual = (ns.db.role == "TANK" or ns.db.role == "HEALER" or ns.db.role == "DAMAGER"),
        known = e.boss and true or false, enabled = ns.db.enabled,
        secrets = secretState(), aura = ns.AuraStates(), rows = {},
        cfg = {}, trial = {}, counts = {},
    }
    -- Switch states at the pull, so the offline check knows which channels were supposed to fire.
    if e.boss then
        for key, m in pairs(e.boss.byKey) do
            cur.cfg[key] = (ns.MechOn(e.boss, m, "bar") and "1" or "0") .. (ns.MechOn(e.boss, m, "text") and "1" or "0") .. (ns.MechOn(e.boss, m, "sound") and "1" or "0")
        end
    end
    for _, k in ipairs({ "resync", "dgid", "dgcast", "dgaura", "raidcast" }) do cur.trial[k] = ns.TrialOn(k) end
    local list = ns.db.sessions
    table.insert(list, cur)
    while #list > MAX_SESSIONS do table.remove(list, 1) end
end

function ns.RecorderEnd(reason, success)
    if not cur then return end
    cur.dur = math.floor(ns.Now() * 1000 + 0.5) / 1000
    cur.reason = reason
    cur.result = success == nil and "-" or tostring(success)
    cur = nil
end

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
function ns.Rec(kind, ...)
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

-- Output row: mechanism key, round, channel (bar/text/sound), action, basis (clock/signal/id), extra.
function ns.Out(key, round, channel, action, basis, extra)
    ns.Rec("out", key, round, channel, action, basis, extra)
end

function ns.SessionText(s)
    if not s then return "" end
    local head = {
        "FRA " .. tostring(s.v), "map=" .. tostring(s.map), "enc=" .. tostring(s.enc), "diff=" .. tostring(s.diff),
        "counts=" .. (function() local t = {}; for k, v in pairs(s.counts or {}) do t[#t + 1] = k .. "=" .. v end; table.sort(t); return #t > 0 and table.concat(t, ",") or "none" end)(),
        "size=" .. tostring(s.size), "wall=" .. tostring(s.wall), "dur=" .. tostring(s.dur), "result=" .. tostring(s.result),
        "reason=" .. tostring(s.reason), "role=" .. tostring(s.role), "rolemanual=" .. tostring(s.roleManual or false), "known=" .. tostring(s.known),
        "enabled=" .. tostring(s.enabled), "rows=" .. #s.rows, "truncated=" .. tostring(s.truncated or "no"),
    }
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
    return table.concat(lines, "\n")
end

function ns.LastSession()
    local list = ns.db.sessions
    return list[#list]
end

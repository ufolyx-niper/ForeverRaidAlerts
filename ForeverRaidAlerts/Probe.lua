local _, ns = ...

-- 1.5.0 target debuff probe. During a boss fight, every 5 seconds, while the player has an attackable target, one recording row says
-- whether the debuff entries of that target can be read. It only writes recording rows: nothing is shown, played or decided from it.
--   probe|taura|<n>|<ok or err>|<first return>|<entries>|r..s..n..x..|r..s..n..x..|r..s..n..x..|r..s..n..x..
-- <first return> is nil, secret, table or other ("-" when the call raised). The last four columns are the fields spellId,
-- applications, expirationTime and sourceUnit: how many entries had a readable (r), protected (s), missing (n) or inaccessible (x)
-- value. A value is only classified here: it is never compared, converted, stored, concatenated or handed to anything else.
-- Other rows: probe|taura|skip|<exists>|<attackable> (a unit check raised or was protected), probe|taura|none (the interface does
-- not exist) and probe|taura|fail (something in a tick raised; no error text).
-- Per encounter at most 40 probe rows, 3 skip rows and 3 fail rows. Switch: ns.db.targetProbe (default on); it is read when the
-- encounter starts and at every tick.

local INTERVAL = 5
local MAX_PROBE, MAX_SKIP, MAX_FAIL, MAX_ENTRIES = 40, 3, 3, 16
local FIELDS = { "spellId", "applications", "expirationTime", "sourceUnit" }

local function isSecret(v) return issecretvalue ~= nil and issecretvalue(v) end

-- "s" protected, "n" nil, "r" readable. The protected check comes first and nothing else is done with the value.
local function classify(v)
    if isSecret(v) then return "s" end
    if v == nil then return "n" end
    return "r"
end

-- Kind of the first return value of the interface, for the row.
local function firstKind(v)
    if isSecret(v) then return "secret" end
    if v == nil then return "nil" end
    if type(v) == "table" then return "table" end
    return "other"
end

-- Reads the debuff entries of the target and writes one row. Every call into the client is guarded; an error that gets out of this
-- function is caught by the tick.
local function probeOnce(st)
    local okE, ex = pcall(UnitExists, "target")
    local okA, atk = pcall(UnitCanAttack, "player", "target")
    local exSecret, atkSecret = okE and isSecret(ex), okA and isSecret(atk)
    if not okE or not okA or exSecret or atkSecret then
        if st.skips < MAX_SKIP then
            st.skips = st.skips + 1
            ns.Rec("probe", "taura", "skip", okE and ns.Enc(ex) or "err", okA and ns.Enc(atk) or "err")
        end
        return
    end
    if ns.pub(ex) ~= true or ns.pub(atk) ~= true then return end
    local api = C_UnitAuras and C_UnitAuras.GetAuraDataByIndex
    if type(api) ~= "function" then
        st.none = true
        ns.Rec("probe", "taura", "none")
        return
    end
    local cols = { { r = 0, s = 0, n = 0, x = 0 }, { r = 0, s = 0, n = 0, x = 0 }, { r = 0, s = 0, n = 0, x = 0 }, { r = 0, s = 0, n = 0, x = 0 } }
    local callOk, first, entries = true, "nil", 0
    for i = 1, MAX_ENTRIES do
        local okc, v = pcall(api, "target", i, "HARMFUL")
        if not okc then
            callOk = false
            if i == 1 then first = "-" end
            break
        end
        if i == 1 then first = firstKind(v) end
        if isSecret(v) then break end                 -- a protected entry ends the listing and is not counted
        if v == nil then break end
        if type(v) ~= "table" then break end
        entries = entries + 1
        local open = true
        if canaccesstable then
            local okt, can = pcall(canaccesstable, v)
            open = okt and ns.pub(can) == true
        end
        for f = 1, #FIELDS do
            local kind = "x"
            if open then
                local name = FIELDS[f]
                local okf, val = pcall(function() return v[name] end)
                if okf then kind = classify(val) end
            end
            cols[f][kind] = cols[f][kind] + 1
        end
    end
    st.rows = st.rows + 1
    -- No useful samples when even the first query keeps raising. Retry in the next encounter.
    st.denied = (not callOk and first == "-") and ((st.denied or 0) + 1) or 0
    if st.denied >= 3 then st.stop = true end
    local parts = {}
    for f = 1, #FIELDS do parts[f] = "r" .. cols[f].r .. "s" .. cols[f].s .. "n" .. cols[f].n .. "x" .. cols[f].x end
    ns.Rec("probe", "taura", st.rows, callOk and "ok" or "err", first, entries, parts[1], parts[2], parts[3], parts[4])
end

local function makeTick(st)
    local tick
    tick = function()
        if st.stop or ns.db.targetProbe == false then return end
        if not pcall(probeOnce, st) then
            if st.fails < MAX_FAIL then
                st.fails = st.fails + 1
                pcall(ns.Rec, "probe", "taura", "fail")
            end
        end
        if st.none or st.rows >= MAX_PROBE then st.stop = true end
        if not st.stop then ns.After(INTERVAL, tick) end       -- after the guarded part: an error above cannot stop the next tick
    end
    return tick
end

-- Called at the start of every encounter (Core.lua). With the switch off nothing is scheduled.
function ns.TargetProbeStart()
    if not ns.db or ns.db.targetProbe == false then return end
    local st = { stop = false, none = false, rows = 0, skips = 0, fails = 0 }
    ns.After(INTERVAL, makeTick(st))
end

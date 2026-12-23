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
    if st.denied >= 3 then st.stop = true;ns.Monitor("probe","denied") end
    local parts = {}
    for f = 1, #FIELDS do parts[f] = "r" .. cols[f].r .. "s" .. cols[f].s .. "n" .. cols[f].n .. "x" .. cols[f].x end
    ns.Rec("probe", "taura", st.rows, callOk and "ok" or "err", first, entries, parts[1], parts[2], parts[3], parts[4])
end

-- Multi-boss evidence only. Never feed samples back into alerts or targeting.
-- A complete empty API response still does not certify absence in combat.
local function field(fn,unit,limit)
    if not fn then return "absent" end
    local ok,v=pcall(fn,unit)
    if not ok then return "error" end
    if isSecret(v) then return "secret" end
    if v==nil then return "empty" end
    if type(v)=="number" and (not limit or (v>=1 and v<=limit)) then return v end
    return "unknown"
end

local function auraIDs(u,filter)
    local api=C_UnitAuras and C_UnitAuras.GetAuraDataByIndex
    if not api then return "absent" end
    local ids={}
    for i=1,8 do
        local ok,data=pcall(api,u,i,filter)
        if not ok then ids[i]="error"; break end
        if isSecret(data) then ids[i]="secret"; break end
        if data==nil then return i==1 and "empty" or table.concat(ids,",") end
        if type(data)~="table" or not canaccesstable or ns.pub(canaccesstable(data))~=true then
            ids[i]="locked"; break
        end
        local id=data.spellId
        if isSecret(id) then ids[i]="secret"; break end
        if type(id)~="number" or id<=0 then ids[i]="unknown"; break end
        ids[i]=id
        if i==8 then ids[9]="+" end
    end
    return table.concat(ids,",")
end

-- 8 target/focus + 8 native + 12 roster + 8 boss-like + 4 other. A crowd cannot
-- spend the budget for a named member. One failed filter never stops another.
function ns.ProbeMember(u,slot,via,state,how)
    local e=ns.enc
    if not e or not e.samples or ns.db.targetProbe==false then return end
    local s,session=e.samples,ns.RecSession()
    if not session or #session.rows>=5600 then return end
    local key,limit
    if u=="target" or u=="focus" then key,limit=u,4
    elseif u:match("^boss[1-4]$") then key,limit=u,2
    elseif slot and slot>0 then key,limit=slot,3
    elseif u:match("^nameplate") and (s.extra<4 or s.possible<8) then key,limit=u,2
    else return end
    local prev=s[key]
    local now=GetTime()
    if prev and (prev.n>=limit or now<prev.due) then return end
    local row=prev or {n=0}
    s[key]=row; row.due=now+5
    local ok,v=pcall(UnitIsBossMob,u)
    local boss
    if ok then boss=ns.pub(v) end
    local flag=boss==true and "yes" or boss==false and "no" or "?"
    local mark=field(GetRaidTargetIndex,u,8)
    local level=field(UnitLevel,u)
    local pool
    if key==u and u:match("^nameplate") then
        -- Level and marker only prioritise evidence, never the displayed roster.
        pool=(slot==0 or level==-1 or type(mark)=="number") and "possible" or "extra"
        if (pool=="extra" and (s.extra>=4 or row.n>=1)) or (pool=="possible" and s.possible>=8) then return end
    end
    local function sample(filter)
        if row[filter]==u then return "error" end
        local ok,result=pcall(auraIDs,u,filter)
        if not ok or result=="error" then row[filter]=u; return "error" end
        return result
    end
    local buffs,mine=sample("HELPFUL"),sample("HARMFUL|PLAYER")
    local payload=table.concat({u,slot or "-",via,level,mark,flag,state,how or "-",buffs,mine},"|")
    if payload==row.last then return end
    row.last=payload; row.n=row.n+1
    if pool then s[pool]=s[pool]+1 end
    ns.Rec("probe","member",payload)
end

local function makeTick(st)
    local tick
    tick = function()
        if st.stop or ns.db.targetProbe == false then ns.Monitor("probe","stopped");return end
        if not pcall(probeOnce, st) then
            ns.Monitor("probeError","handler")
            if st.fails < MAX_FAIL then
                st.fails = st.fails + 1
                pcall(ns.Rec, "probe", "taura", "fail")
            end
        end
        if not st.stop and (st.none or st.rows >= MAX_PROBE) then st.stop = true;ns.Monitor("probe",st.none and "noapi" or "capped") end
        if not st.stop then ns.After(INTERVAL, tick) end       -- after the guarded part: an error above cannot stop the next tick
    end
    return tick
end

-- Called at the start of every encounter (Core.lua). With the switch off nothing is scheduled.
function ns.TargetProbeStart()
    if not ns.db or ns.db.targetProbe == false then ns.Monitor("probe","off");return end
    ns.Monitor("probe","active")
    local st = { stop = false, none = false, rows = 0, skips = 0, fails = 0 }
    ns.After(INTERVAL, makeTick(st))
end

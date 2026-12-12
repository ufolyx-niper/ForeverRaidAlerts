local _, ns = ...
function ns.InEncounter()
    local check=C_InstanceEncounter and C_InstanceEncounter.IsEncounterInProgress or IsEncounterInProgress
    if not check then return nil end
    local ok,value=pcall(check)
    if ok and not (issecretvalue and issecretvalue(value)) and type(value)=="boolean" then return value end
end
ns.raids = {}
-- Additional actors are scoped to an already identified encounter. Never
-- recover a pull from these IDs alone (e.g. council members elsewhere).
ns.additionalActors={
    [1084]={10184},[3484]={259907},[3339]={261790},[3342]={254160,254161},[3345]={254472},
    [3347]={250082,250083,250084,250085},
}
function ns.IsHyjalActor(id,cid)
    if ns.recoveryBoss[2981][cid]==id then return true end
    for _,other in ipairs(ns.additionalActors[id] or {}) do if cid==other then return true end end
    return false
end
ns.ordered = {}
function ns.Raid(map, en, zh, rows)
    assert(not ns.raids[map], "Repeated raid")
    local raid = {map = map, name = ns.chinese and zh or en, bosses = {}}
    ns.raids[map] = raid
    for _, row in ipairs(rows) do
        local id, name, chinese, upstream = unpack(row)
        assert(not raid.bosses[id], "Repeated encounter")
        local boss = {raid = raid, id = id, name = ns.chinese and chinese or name,
                      upstream = upstream, actions = {}}
        raid.bosses[id] = boss
        ns.ordered[#ns.ordered + 1] = boss
    end
end
ns.chinese = GetLocale() == "zhCN"

-- A bar ends two seconds before the earliest observed first Cast event.
-- Times are measured from WCL fight zero and are estimates, never target signals.
function ns.Openings(map, id, rows)
    local boss = assert(ns.raids[map].bosses[id], "Unknown encounter")
    assert(#boss.actions == 0, "Duplicate encounter description")
    local seen = {}
    for _, row in ipairs(rows) do
        local spell, name, low, high, voice, version = unpack(row)
        assert(not seen[spell] and low > 2 and high >= low and high - low <= 5, "Invalid prediction")
        seen[spell] = true
        table.insert(boss.actions, {
            spell = spell, key = tostring(spell), name = name, low = low, high = high,
            at = math.floor(low) - 2, voice = voice, voiceVersion = version,
            gaps = map ~= 249 and {r837 = true} or {},
        })
    end
end

function ns.SpellName(action)
    if action.spell==1297517 then return ns.chinese and "深呼吸" or "Deep Breath" end
    if not action.name then return ns.chinese and action.zh or action.en end
    local spell = C_Spell.GetSpellName(action.spell)
    if ns.chinese then
        local translated = spell and not spell:find("[A-Za-z]") and spell
        return translated or action.fallbackZh or ns.zhSpells[action.spell] or ("技能 " .. action.spell)
    end
    return spell or action.name
end

function ns.Label(action)
    if not action.name then return ns.SpellName(action) end
    return (ns.chinese and "预备：" or "Prepare: ") .. ns.SpellName(action)
end

-- Only identified encounter bosses on boss unit tokens; never target/nameplate adds.
ns.recoveryBoss={
    [3052]={[259904]=3486,[259866]=3483},
    [2981]={[249790]=3337,[250070]=3338,[250081]=3339,[250080]=3339,
        [257638]=3340,[250071]=3340,[249787]=3341,[253861]=3342,[250074]=3343,
        [250076]=3344,[250075]=3345,[250077]=3346,
        [250078]=3348,[250079]=3349},
}

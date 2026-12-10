local _, ns = ...

-- Saved switches are keyed by encounter and numeric spell ID in both languages.
-- Lanes with multiple casters share the switch but not their clocks or DBM bar IDs.
for _, boss in ipairs(ns.ordered) do
    local profiles = ns.profiles[boss.id]
    if profiles then
        assert(profiles.map == boss.raid.map)
        local bySpell = {}
        for _, action in ipairs(boss.actions) do if action.spell then bySpell[action.spell] = action end end
        for _, profile in ipairs(profiles) do
            local action = bySpell[profile.spell]
            if not action then
                action = {derived=true, spell=profile.spell, key=tostring(profile.spell), name=profile.name,
                          gaps=boss.raid.map ~= 249 and {r837=true} or {}}
                bySpell[action.spell]=action
                boss.actions[#boss.actions+1]=action
            end
            action.kind=profile.kind
            action.lanes=action.lanes or {}
            action.lanes[#action.lanes+1]=profile
        end
    end
end

local roles = {tank="TANK", heal="HEALER", adds="DAMAGER", totems="DAMAGER"}
local labels=ns.chinese and {info="团队通报",tank="坦克警报",heal="治疗警报",target="目标通报",kick="打断警报",front="站位提醒",tail="站位提醒",squall="跑位警报",smash="站位提醒",totems="转火提醒",four="四图腾提醒",adds="转火提醒",poison="毒性预警"}
    or {info="Raid notice",tank="Tank warning",heal="Healer warning",target="Announce target",kick="Interrupt alert",front="Position warning",tail="Position warning",squall="Movement warning",smash="Position warning",totems="Switch warning",four="Four-totem alert",adds="Switch warning",poison="Poison warning"}
function ns.AlertLabel(kind) return labels[kind] end
function ns.Receives(kind)
    if kind=="poison" then
        if not DBMExtraGlobal or not DBMExtraGlobal.IsSpellKnown then return false end
        for _,id in ipairs({526,8166,8946,2893,1152,4987}) do
            local known=DBMExtraGlobal:IsSpellKnown(id)
            if not (issecretvalue and issecretvalue(known)) and known then return true end
        end
        return false
    end
    local role = roles[kind]
    local avoid=kind=="front" or kind=="tail"
    if not role and not avoid then return true end
    local declared=UnitGroupRolesAssigned("player")
    if issecretvalue and issecretvalue(declared) then return false end
    if avoid then
        if declared and declared~="NONE" then return declared~="TANK" end
        return DBM.IsTank and not DBM:IsTank()
    end
    if declared and declared~="NONE" then return declared==role end
    if role=="DAMAGER" then return DBM.IsTank and DBM.IsHealer and not DBM:IsTank() and not DBM:IsHealer() end
    if role=="TANK" then return DBM.IsTank and DBM:IsTank() end
    return DBM.IsHealer and DBM:IsHealer()
end

local words = ns.chinese and {
    tank="坦克准备减伤：%s",heal="准备抬团血：%s",front="避开龙头正面",tail="离开龙尾，站到侧面",
    adds="准备转火泪怪",totems="准备集火图腾",four="四图腾出现，按标记集火",kick="打断：%s",
    poison="准备驱毒：%s",squall="避开冰面",smash="牵引结束，离开首领正面",
} or {
    tank="Tank defensive: %s",heal="Prepare raid healing: %s",front="Avoid the front of Onyxia",tail="Move to the flank",
    adds="Prepare to switch to tears",totems="Prepare to switch to totems",four="Four totems: follow raid marks",kick="Interrupt %s",
    poison="Prepare to cleanse poison: %s",squall="Run clear of the ice",smash="Avoid the front after Squall",
}
local voices = {kick="kickcast",squall="justrun",smash="frontal",front="frontal",adds="mobsoon",heal="aesoon"}
function ns.WarningText(action)
    local word=words[action.kind]
    return word and word:format(ns.SpellName(action)) or ns.SpellName(action)
end
function ns.Voice(action)
    return action.voice or voices[action.kind]
end

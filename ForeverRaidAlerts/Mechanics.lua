local _, ns = ...

-- Each step has its own combat signal. The CD window only prepares a bar.
local steps={
    [1302882]={channel=true, seconds=10, zh="牵引，逆向移动，避开冰面", en="Walk against the pull"},
    [1304936]={seconds=1, zh="猛击，远离雪人", en="Move beyond 20 yards"},
    [1297517]={seconds=5, zh="深呼吸，离开吐息路线", en="Move out of the breath path"},
    [1258974]={channel=true, seconds=8, zh="腐化，远离即将爆炸的蘑菇", en="Move away from fungi"},
    [1298962]={channel=true, zh="风图腾正在强化长老", en="Wind Totem powers up the Elder"},
}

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
            action.step=steps[action.spell]
            action.lanes=action.lanes or {}
            action.lanes[#action.lanes+1]=profile
        end
    end
end

for _,boss in ipairs(ns.ordered) do
    local byID={}
    for _,row in ipairs(ns.eventRules[boss.id] or {}) do
        local id,npc,en,zh,cue,seconds=unpack(row,1,6)
        local action=byID[id]
        if not action then
            action={key=tostring(id),spell=id,name=en,fallbackZh=zh,derived=true,
                eventOnly=true,kind=cue and "danger" or "info",voice=cue,seconds=seconds,step=steps[id],
                gaps=boss.raid.map~=249 and {r837=true} or {},lanes={}}
            byID[id]=action
            table.insert(boss.actions,action)
        end
        table.insert(action.lanes,{spell=id,npc=npc,kind=action.kind,phases={},fallback={windows={}}})
    end
end

local appearances={
    {3346,256819,"Fragmented Souls","碎裂之魂"},
    {1084,11262,"Whelps spawning","雏龙出现"},
    {1084,267197,"Lair guards spawning","巢穴守卫出现"},
}
for _,row in ipairs(appearances) do
    local boss=assert(ns.raids[row[1]==1084 and 249 or 2981].bosses[row[1]])
    local cid=row[2]
    table.insert(boss.actions,{key="npc"..cid,zh=row[4],en=row[3],derived=true,kind=cid==256819 and "souls" or "info",presence=cid,
        gaps=boss.raid.map~=249 and {r837=true} or {},lanes={}})
end

local roles = {tank="TANK", heal="HEALER", adds="DAMAGER", totems="DAMAGER",souls="DAMAGER"}
function ns.RoleAlert(action)
    return roles[action.kind] or (action.policy and action.policy.barAudience) or action.kind=="kick" or action.kind=="poison" or action.kind=="front" or action.kind=="tail"
end
function ns.ReceivesBar(action)
    local audience=action.policy and action.policy.barAudience
    if audience=="tankHealer" then return ns.Receives("tank") or ns.Receives("heal") end
    if audience=="damage" then return ns.Receives("adds") end
    return true
end
local labels=ns.chinese and {info="团队通报",tank="坦克减伤提醒",heal="治疗警报",target="目标通报",kick="打断警报",front="站位提醒",tail="站位提醒",squall="跑位警报",smash="站位提醒",totems="转火提醒",four="四图腾提醒",adds="转火提醒",poison="驱毒提醒"}
    or {info="Raid notice",tank="Tank warning",heal="Healer warning",target="Announce target",kick="Interrupt alert",front="Position warning",tail="Position warning",squall="Movement warning",smash="Position warning",totems="Switch warning",four="Four-totem alert",adds="Switch warning",poison="Poison warning"}
function ns.AlertLabel(kind) return labels[kind=="souls" and "adds" or kind] end
function ns.Receives(kind)
    if kind=="poison" then
        if not DBMExtraGlobal or not DBMExtraGlobal.IsSpellKnown then return false end
        for _,id in ipairs({526,8166,8946,2893,1152,4987,2782,115450,218164,360823,374251,365585,383013,88423,213644}) do
            local known=DBMExtraGlobal:IsSpellKnown(id)
            if not (issecretvalue and issecretvalue(known)) and known and
                ((id~=88423 and id~=4987) or (DBM.IsHealer and DBM:IsHealer())) then return true end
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
    tank="%s，开减伤",heal="%s，准备团疗",front="避开龙头正面",tail="离开龙尾，站到侧面",
    adds="泪怪出现，转火",totems="图腾出现，按标记集火",four="四图腾出现",kick="打断%s",
    poison="%s，驱毒",
} or {
    tank="Tank defensive: %s",heal="Prepare raid healing: %s",front="Avoid the front of Onyxia",tail="Move to the flank",
    adds="Switch to tears",totems="Attack the marked totem",four="Four totems active",kick="Interrupt %s",
    poison="%s: cleanse poison",
}
function ns.WarningText(action)
    if action.kind=="emoteCaution" then return ns.chinese and "怪物动作，留意吐息路线" or "Creature emote: watch the breath path" end
    if action.kind=="souls" then return ns.chinese and "碎裂之魂出现，转火" or "Soul fragments appearing. Switch targets." end
    if action.step then return ns.chinese and action.step.zh or action.step.en end
    if action.spell==22686 then return ns.chinese and "低沉咆哮，准备应对恐惧" or "Bellowing Roar soon. Fear incoming." end
    if action.spell==1298428 then return ns.chinese and "冲击新星，远离巢穴守卫" or "Lair guard casting Blast Nova. Move away from the guard." end
    local word=words[action.kind]
    return word and word:format(ns.SpellName(action)) or ns.SpellName(action)
end

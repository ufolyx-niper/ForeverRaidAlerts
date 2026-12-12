local _, ns = ...
ns.Openings(249, 1084, {
    {15847, "Tail Sweep", 16.967, 18.224},
    {18435, "Flame Breath", 12.912, 16.546},
})

local function public(v) return not (issecretvalue and issecretvalue(v)) end
local function dragonName(v)
    return v=="Onyxia" or v=="奥妮克希亚"
end

-- This separate setting responds to the public event kind only. It never
-- identifies a spell, advances a clock or claims an unknown sender is Onyxia.
table.insert(ns.raids[249].bosses[1084].actions,{
    key="protectedEmote",kind="emoteCaution",en="Protected creature emotes",zh="怪物表情预警（可能非吐息）",
    derived=true,voice="watchstep",lanes={},gaps={},
})
function ns.OnyxiaForeignAuthor(author,guid)
    if public(author) and type(author)=="string" and author~="" and not dragonName(author) then return true end
    if public(guid) and type(guid)=="string" and guid~="" then
        return not guid:match("^Creature%-") or DBM:GetCIDFromGUID(guid)~=10184
    end
    return false
end
local function withoutPunctuation(text)
    text=text:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):match("^%s*(.-)%s*$")
    while true do
        local shorter=text:gsub("[%.!]+$",""):gsub("…$",""):gsub("。$",""):gsub("！$","")
        if shorter==text then return text end
        text=shorter
    end
end
ns.onyxiaChatEvents={"CHAT_MSG_RAID_BOSS_EMOTE","CHAT_MSG_MONSTER_EMOTE","RAID_BOSS_EMOTE","CHAT_MSG_MONSTER_YELL"}
function ns.OnyxiaChat(event,msg,author,authorGUID)
    if not public(msg) or type(msg)~="string" or #msg>512 then return end
    local named=public(author) and type(author)=="string" and author~=""
    if named and not dragonName(author) then return nil,"source" end
    local trusted=named
    if public(authorGUID) and type(authorGUID)=="string" and authorGUID~="" then
        if not authorGUID:match("^Creature%-") or DBM:GetCIDFromGUID(authorGUID)~=10184 then return nil,"source" end
        trusted=true
    end
    local text=withoutPunctuation(msg)
    if event=="CHAT_MSG_MONSTER_YELL" then
        if not trusted then return nil,"source" end
        if text=="This meaningless exertion bores me. I'll incinerate you all from above" or text=="这毫无意义的行动让我很厌烦。我会从上空把你们都烧成灰" then return 18392 end
        if text=="It seems you'll need another lesson, mortals" or text=="看起来需要再给你一次教训，凡人" then return 22686 end
        return
    end
    if event~="RAID_BOSS_EMOTE" and event~="CHAT_MSG_RAID_BOSS_EMOTE" and event~="CHAT_MSG_MONSTER_EMOTE" then return end
    for _,name in ipairs({"Onyxia","奥妮克希亚"}) do
        if text:sub(1,#name)==name then
            if not trusted and event=="CHAT_MSG_MONSTER_EMOTE" then return nil,"source" end
            trusted=true
            text=text:sub(#name+1)
            break
        end
    end
    if not trusted then return nil,"source" end
    text=text:gsub("^%%s",""):match("^%s*(.-)%s*$")
    if text=="takes in a deep breath" or text=="深深地吸了一口气" or text=="深深的吸了一口气" then return 1297517 end
end

local spells={[1297517]=true,[18435]=true,[15847]=true,[18392]=true,[22686]=true,[22191]=true}
local function read(fn,...)
    if fn then
        local ok,v=pcall(fn,...)
        if ok and public(v) then return v end
    end
end
local function dragon(unit)
    local guid=read(UnitGUID,unit)
    if guid~=nil and guid~="" then
        return type(guid)=="string" and guid:match("^Creature%-") and DBM:GetCIDFromGUID(guid)==10184,guid
    end
    if read(UnitCanAttack,"player",unit)~=true then return false end
    if read(UnitPlayerControlled,unit)==true or read(UnitIsPlayer,unit)==true then return false end
    local name=read(UnitName,unit)
    if type(name)=="string" and name~="" then return dragonName(name) end
    return unit=="boss1" or read(UnitIsUnit,unit,"boss1")==true or
        (read(UnitClassification,unit)=="worldboss" and read(UnitLevel,unit)==-1)
end

-- A protected spell is never classified by duration. Correlation by time is
-- only for the completion of a cast whose own ID/name was already verified.
function ns.OnyxiaSignal(pull,event,unit,id,key,now)
    if event~="UNIT_SPELLCAST_START" and event~="UNIT_SPELLCAST_SUCCEEDED" and
        event~="UNIT_SPELLCAST_STOP" and event~="UNIT_SPELLCAST_INTERRUPTED" then return end
    if unit~="boss1" and unit~="target" and unit~="focus" and not unit:match("^nameplate%d+$") then return end
    local start=event=="UNIT_SPELLCAST_START"
    if public(id) and id~=nil and not spells[id] then
        if start and pull.onyCast and pull.onyCast.unit==unit then pull.onyCast=nil end
        return
    end
    local yes,guid=dragon(unit)
    if not yes then return end
    local cast=pull.onyCast
    if start and cast and (not key or not cast.key or key~=cast.key) and now-cast.at>.6 then
        pull.onyCast=nil;cast=nil
    end
    if not public(id) or id==nil then
        if start and UnitCastingInfo then
            local ok,name,_,_,beg,_,_,_,_,spell=pcall(UnitCastingInfo,unit)
            if not ok or not public(beg) or type(beg)~="number" or math.abs(now-beg/1000)>.6 then return end
            if public(spell) and spell~=nil then
                if not spells[spell] then return end
                local actual=read(C_Spell and C_Spell.GetSpellName,spell)
                if actual and public(name) and type(name)=="string" and name~=actual then return end
                id=spell
            elseif public(name) and type(name)=="string" then
                for _,sid in ipairs({18435,1297517}) do
                    local actual=read(C_Spell and C_Spell.GetSpellName,sid)
                    if actual and name==actual then id=sid;break end
                end
            end
        elseif cast and ((key and cast.key and key==cast.key) or
            (not (key and cast.key) and unit==cast.unit)) and now-cast.at>=0 and now-cast.at<=cast.seconds+.6 then
            if event~="UNIT_SPELLCAST_SUCCEEDED" or math.abs(now-cast.at-cast.seconds)<=.4 then id=cast.id end
        end
    end
    if not public(id) or not spells[id] then return end
    if start and (id==18435 or id==1297517) then
        if not cast or id~=cast.id or now-cast.at>.6 then
            pull.onyCast={id=id,unit=unit,key=key,at=now,seconds=id==18435 and 2 or 5}
        end
    elseif cast and id==cast.id and (event=="UNIT_SPELLCAST_INTERRUPTED" or event=="UNIT_SPELLCAST_SUCCEEDED")
        and (not key or not cast.key or key==cast.key) then pull.onyCast=nil end
    return id,guid
end

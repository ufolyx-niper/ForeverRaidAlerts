local _,ns=...
local function safe(v) return not (issecretvalue and issecretvalue(v)) end
local function read(fn,...)
    if not fn then return end
    local ok,v=pcall(fn,...)
    if ok and safe(v) then return v end
end

local function accepted(pull,id,cid)
    if not ns.IsHyjalActor(pull.boss.id,cid) then return false end
    for _,input in ipairs(pull.listeners[id] or {}) do
        if input.cid==cid then return true end
    end
end

local function slotSource(pull,unit,spell)
    local unique=ns.hyjalSources[pull.boss.id][spell]
    if read(UnitCanAttack,"player",unit)~=true then return end
    if read(UnitIsPlayer,unit)==true or read(UnitPlayerControlled,unit)==true then return end
    if unique and not accepted(pull,spell,unique) then unique=nil end
    if unit:match("^boss[1-5]$") then return unique end
    for i=1,5 do
        local slot="boss"..i
        if read(UnitIsUnit,unit,slot)==true then
            local guid=read(UnitGUID,slot)
            if guid and guid~="" then
                if type(guid)~="string" or not guid:match("^Creature%-") then return end
                local cid=DBM:GetCIDFromGUID(guid)
                if safe(cid) and (not unique or cid==unique) and accepted(pull,spell,cid) then return cid end
                return
            end
            return unique
        end
    end
end

local function castSnapshot(unit,channel,now,eventToken)
    local fn=UnitCastingInfo
    if channel then fn=UnitChannelInfo end
    if not fn then return end
    local ok,_,_,_,startMS,endMS,_,_,eighth,ninth,tenth,eleventh=pcall(fn,unit)
    if not ok or not safe(startMS) or type(startMS)~="number" or math.abs(now-startMS/1000)>.5 then return end
    local token=tenth
    if channel then token=eleventh end
    if safe(eventToken) and safe(token) and eventToken~=nil and token~=nil and token~=eventToken then return end
    local id
    if channel then id=eighth else id=ninth end
    if not safe(id) or type(id)~="number" or id<=0 then return end
    if safe(endMS) and type(endMS)=="number" and endMS>startMS and endMS-startMS<=35000 then
        return id,endMS/1000
    end
    return id
end

-- Recover only independently readable evidence. A slot-only result may update
-- a forecast; it is not a substitute GUID for targeting or personal warnings.
function ns.HyjalSignal(pull,event,unit,spell,key,now,eventToken)
    if pull.absentGUID then return end
    local channel=event=="UNIT_SPELLCAST_CHANNEL_START"
    local start=channel or event=="UNIT_SPELLCAST_START"
    local success=event=="UNIT_SPELLCAST_SUCCEEDED"
    if not start and not success and event~="UNIT_SPELLCAST_STOP" and event~="UNIT_SPELLCAST_INTERRUPTED" then return end
    if unit~="target" and unit~="focus" and not unit:match("^boss[1-5]$") and not unit:match("^nameplate%d+$") then return end
    local readable=safe(spell) and type(spell)=="number"
    if safe(spell) and spell~=nil and not readable then return end
    local raw=read(UnitGUID,unit)
    local cid,guid
    if raw~=nil and raw~="" then
        if type(raw)~="string" or not raw:match("^Creature%-") then return end
        cid=DBM:GetCIDFromGUID(raw)
        if not safe(cid) or not ns.IsHyjalActor(pull.boss.id,cid) then return end
        guid=raw
    end
    local pending=cid and pull.hyjalCasts[cid]
    if start then
        if pending and (pending.guid~=guid or not key or key~=pending.key) then pull.hyjalCasts[cid]=nil end
        if readable and not pull.listeners[spell] then return end
        local live,finish=castSnapshot(unit,channel,now,eventToken)
        if readable and live and live~=spell then return end
        local id=readable and spell or live
        if not id or not pull.listeners[id] then return end
        if cid and not accepted(pull,id,cid) then return end
        if cid and not channel and key and finish and live==id then
            pull.hyjalCasts[cid]={guid=guid,key=key,id=id,finish=finish}
        end
        if cid then return id end
        local slot=slotSource(pull,unit,id)
        if slot then return id,slot end
    elseif pending and pending.guid==guid and key==pending.key then
        if event=="UNIT_SPELLCAST_INTERRUPTED" or now>pending.finish+.5 or
            (event=="UNIT_SPELLCAST_STOP" and now<pending.finish-.5) then pull.hyjalCasts[cid]=nil
        elseif success then
            pull.hyjalCasts[cid]=nil
            if not readable and math.abs(now-pending.finish)<=.5 then return pending.id end
        end
    elseif success and readable and not cid and pull.listeners[spell] then
        local slot=slotSource(pull,unit,spell)
        if slot then return spell,slot end
    end
end

local _,ns=...
local L=ns.L
local frame,record
local deliveries={UNIT_SPELLCAST_START="start",UNIT_SPELLCAST_CHANNEL_START="channel",UNIT_SPELLCAST_SUCCEEDED="success"}
local tracked={[1305867]="pulse",[1322304]="breaker",[1304518]="attune",[1305127]="expel"}
local function public(value) return not (issecretvalue and issecretvalue(value)) end

local function source(unit)
    if not public(unit) or type(unit)~="string" then return "other" end
    local plate=unit:match("^nameplate%d+$")
    local ok,guid=pcall(UnitGUID,unit)
    if ok and public(guid) and type(guid)=="string" and guid~="" then
        local cid=guid:match("^Creature%-") and DBM:GetCIDFromGUID(guid)
        if public(cid) and cid==259907 then
            if plate then record.plate=true end
            return "boss"
        end
        return "other"
    end
    if plate then return "unresolvedPlate" end
    if unit:match("^boss%d+$") then return "unresolvedBoss" end
    return "other"
end

local function onEvent(_,event,unit,castGUID,spell)
    if not record then return end
    if event=="NAME_PLATE_UNIT_ADDED" then source(unit);return end
    local key=deliveries[event]
    if not key then return end
    record[key]=record[key]+1
    local origin=source(unit)
    record[origin]=record[origin]+1
    if origin=="other" then return end
    if origin~="boss" then
        if not public(spell) or type(spell)~="number" or spell<=0 then record.unresolvedID=record.unresolvedID+1 end
    elseif not public(spell) then record.secret=record.secret+1
    elseif spell==nil then record.missing=record.missing+1
    elseif type(spell)~="number" or spell<=0 then record.invalid=record.invalid+1
    else
        record.readable=record.readable+1
        local bucket=tracked[spell]
        if bucket then
            record.matched=record.matched+1
            record[bucket]=(record[bucket] or 0)+1
        end
    end
end

function ns.StartAmethraxAudit(stats)
    if stats.map~=3052 or stats.id~=3484 then return end
    ForeverRaidAlertsDB.lastAmethrax=stats
    stats.crystal={monitored=false}
    stats.observedAt=time and time() or nil
    if stats.route~="local" then return end
    if not frame then frame=CreateFrame("Frame");frame:SetScript("OnEvent",onEvent) end
    for event in pairs(deliveries) do frame:RegisterEvent(event) end
    frame:RegisterEvent("NAME_PLATE_UNIT_ADDED")
    record={monitored=true,start=0,channel=0,success=0,boss=0,other=0,unresolvedPlate=0,unresolvedBoss=0,
        unresolvedID=0,secret=0,missing=0,invalid=0,readable=0,matched=0,plate=false}
    stats.crystal=record
    -- A plate may already exist when ENCOUNTER_START is delivered.
    for i=1,40 do source("nameplate"..i) end
end

function ns.StopAmethraxAudit(ended)
    if not record then return end
    record.ended=ended==true
    record=nil
    for event in pairs(deliveries) do frame:UnregisterEvent(event) end
    frame:UnregisterEvent("NAME_PLATE_UNIT_ADDED")
end

local function number(value)
    return type(value)=="number" and value>=0 and value<2147483648 and math.floor(value) or 0
end
ns.StatCount=number

function ns.AmethraxStatus(last)
    local stats=type(last)=="table" and last.id==3484 and last or ForeverRaidAlertsDB.lastAmethrax
    if type(stats)~="table" or stats.id~=3484 or stats.map~=3052 then return "" end
    local d=stats.crystal
    local stamp=number(stats.observedAt)
    local title="\n"..L.crystalTitle..(stamp>0 and date and (" ("..date("%m-%d %H:%M",stamp)..")") or "").."  "
    if type(d)~="table" then return title..L.crystalOld end
    if d.monitored~=true then return title..L.crystalOff.."  "..(L[stats.route] or L.unknown) end
    local total=number(d.start)+number(d.channel)+number(d.success)
    local summary
    if total==0 then summary=L.crystalNone
    elseif number(d.boss)==0 then summary=L.crystalNoSource
    elseif number(d.readable)==0 then summary=L.crystalNoID
    elseif number(d.matched)==0 then summary=L.crystalNoMatch
    else summary=L.crystalMatch end
    local state=d==record and L.crystalLive or d.ended==true and L.crystalEnded or L.crystalPartial
    return title..state.." · "..summary.."\n"..
        L.crystalEvents:format(number(d.start),number(d.channel),number(d.success)).."\n"..
        L.crystalSources:format(number(d.boss),number(d.unresolvedBoss),number(d.unresolvedPlate),number(d.other),number(d.unresolvedID)).."\n"..
        L.crystalIDs:format(number(d.readable),number(d.secret),number(d.missing),number(d.invalid),number(d.matched))..
        " · "..(d.plate==true and L.crystalPlate or L.crystalNoPlate).."\n"..
        (number(d.matched)>0 and (L.crystalSkills:format(number(d.pulse),number(d.breaker),number(d.attune),number(d.expel)).."\n") or "")..
        L.barStats:format(number(stats.requests),number(stats.created)).." · "..
        (number(stats.created)>0 and L.crystalVisibility or number(stats.requests)>0 and L.crystalNoBars or L.crystalNoRequests)..
        (number(stats.errors)>0 and (" · "..L.barError) or "")
end

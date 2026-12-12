local _, ns = ...
local frame
local current
local clear
local events={"UNIT_SPELLCAST_START","UNIT_SPELLCAST_CHANNEL_START","UNIT_SPELLCAST_SUCCEEDED",
              "UNIT_SPELLCAST_STOP","UNIT_SPELLCAST_INTERRUPTED","UNIT_SPELLCAST_CHANNEL_STOP"}

local function safe(v) return not (issecretvalue and issecretvalue(v)) end
local function castKey(guid,token)
    if safe(guid) and type(guid)=="string" and guid~="" then return guid end
    if safe(token) and (type(token)=="number" or (type(token)=="string" and token~="")) then return token end
end
local function alive(lane)
    return current==lane.pull and ns.Permitted(lane.pull,lane.action)
        and ns.InEncounter()
end

local function cancel(lane)
    lane.ticket=(lane.ticket or 0)+1
    if lane.expiry then lane.expiry:Cancel(); lane.expiry=nil end
    if lane.view then lane.view.timer:Stop() end
    lane.pending=nil
end
local function output(lane)
    lane.view=lane.view or ns.Output(lane.pull.boss,lane.action,lane.rule.npc)
    return lane.view
end
local function warn(lane,completed)
    if alive(lane) and ns.WarningEnabled(lane.pull.boss,lane.action) and ns.Receives(lane.rule.kind) then
        local view=output(lane)
        if completed and view.observed then view.observed:Show() else ns.Announce(view,lane.action) end
        return true
    end
end

-- Each lane owns exactly one pending window. A trusted cast or phase transition
-- invalidates both callbacks before creating the replacement.
local arm
local function nextEstimate(lane,index)
    local origin=lane.forecastOrigin
    if not origin or current~=lane.pull or not ns.Permitted(lane.pull,lane.action) then return end
    local running=ns.InEncounter()
    if running==false or (running==nil and not lane.pull.startedAt) then return end
    local model=lane.model
    if not model.forecast then return end
    local offset=GetTime()-origin
    if model.period then
        local first=model.forecast[1][1]
        index=math.max(index,math.floor((offset-first)/model.period)+2)
        local due=origin+first+(index-1)*model.period
        arm(lane,index,due,due,false)
        return
    end
    local window=model.forecast[index]
    while window and window[2]<=offset do
        index=index+1
        window=model.forecast[index]
    end
    if window and (not model.forecastLimit or origin+window[2]<lane.origin+model.forecastLimit) then
        arm(lane,index,origin+window[1],origin+window[2],false)
    end
end

arm=function(lane, index, early, late, ordinalKnown)
    cancel(lane)
    if not ns.Permitted(lane.pull,lane.action) then return end
    local now=GetTime()
    if lane.model.limit then
        local boundary=lane.origin+lane.model.limit
        if early>=boundary then return end
        late=math.min(late,boundary)
    end
    if late<=now then return end
    local lo,hi=math.max(.1,early-now),math.max(.1,late-now)
    local ticket=lane.ticket
    lane.pending={index=index,early=early,late=late,ordinalKnown=ordinalKnown}
    if ns.LiveBarEnabled(lane.pull.boss,lane.action) then
        local duration=hi-lo>=.15 and ("v%.1f-%.1f"):format(lo,hi) or hi
        ns.StartBar(lane.pull,output(lane).timer,duration)
    end
    lane.expiry=C_Timer.NewTimer(hi+.15,function()
        if ticket~=lane.ticket then return end
        lane.expired=lane.pending
        cancel(lane)
        nextEstimate(lane,index+1)
    end)
end

local function reset(lane,model,now,skipFirst)
    cancel(lane)
    if skipFirst then model={windows={},recast=model.recast} end
    lane.stepCast=nil
    if lane.targetJob then lane.targetJob:Cancel(); lane.targetJob=nil end
    if lane.castView then lane.castView.timer:Stop(); lane.castToken=nil end
    lane.model,lane.origin=model,now
    lane.attempt,lane.lastCastKey=nil,nil
    lane.warnToken,lane.warnedCastKey=nil,nil
    lane.stageEpoch=(lane.stageEpoch or 0)+1
    lane.expired,lane.warned,lane.lastEvent,lane.lastIndex=nil,nil,nil,0
    lane.forecastOrigin=not skipFirst and model.forecast and now or nil
    local first=(model.forecast or model.windows)[1]
    if first and not skipFirst then arm(lane,1,now+first[1],now+first[2],true) end
end

local function identifiesOccurrence(lane,w,now)
    if not w then return false end
    if now>=w.early-3 and now<=w.late+3 then return true end
    local nextGap=lane.model.after and lane.model.after[w.index]
    return nextGap and now<w.early+nextGap[1]
end

local interrupts={72,1671,1672,1766,1767,1768,1769,2139,6552,6554,8042,8044,8045,8046,10412,10413,10414,57994,15487,147362,106839,96231}
local function canKick(unit,guid)
    if not DBMExtraGlobal or not DBMExtraGlobal.IsSpellKnown then return false end
    local selected=unit=="target" or unit=="focus"
    if not selected then
        for _,token in ipairs({"target","focus"}) do
            local other=UnitGUID(token)
            if safe(other) and other==guid then selected=true; break end
        end
    end
    if not selected then return false end
    for _,spell in ipairs(interrupts) do
        local known=DBMExtraGlobal:IsSpellKnown(spell)
        if safe(known) and known then return true end
    end
    return false
end

local function observed(lane, now, key, canAlert)
    if (key and lane.lastCastKey==key) or (lane.lastEvent and now-lane.lastEvent<(lane.rule.spell==1250316 and 20 or 2.5)) then return end
    lane.lastCastKey=key
    lane.lastEvent=now
    if lane.pull.boss.id==1084 and lane.pull.stats.castAudit then
        local field=lane.rule.spell==18435 and "frontConfirmed" or lane.rule.spell==15847 and "tailConfirmed"
        if field then
            local d=lane.pull.stats.castAudit
            d[field]=(d[field] or 0)+1
        end
    end
    lane.pull.stats.signals=(lane.pull.stats.signals or 0)+1
    local hit
    if identifiesOccurrence(lane,lane.pending,now) then hit=lane.pending
    elseif identifiesOccurrence(lane,lane.expired,now) then hit=lane.expired end
    local bandalar=lane.pull.boss.id==3337
    if bandalar and lane.rule.spell==1250316 then
        -- Every genuine channel establishes a fresh origin, including on late joins.
        lane.model=lane.rule.fallback
        lane.forecastOrigin=now-lane.model.forecast[1][1]
    end
    local forecast=lane.model.forecast
    local matched
    if bandalar and lane.forecastOrigin and lane.model.period then
        local offset=now-lane.forecastOrigin-forecast[1][1]
        matched=math.max(1,math.floor(offset/lane.model.period+.5)+1)
    elseif lane.forecastOrigin and forecast then
        local offset=now-lane.forecastOrigin
        for i,window in ipairs(forecast) do
            if offset>=window[1]-3 and offset<=window[2]+3 then
                if matched then matched=nil; break end
                matched=i
            end
        end
        if matched then
            local window=forecast[matched]
            lane.forecastOrigin=now-(window[1]+window[2])/2
        else
            lane.forecastOrigin=nil
        end
    end
    local earlyFirst=lane.lastIndex==0 and lane.model.firstOnlyBefore and now-lane.origin<lane.model.firstOnlyBefore
    local index=matched or (hit and hit.ordinalKnown and hit.index) or lane.lastIndex+1
    lane.lastIndex=index
    if canAlert and lane.rule.kind~="target" and (not key or key~=lane.warnedCastKey) and (not hit or lane.warned~=index) then
        warn(lane,not (lane.pull.boss.id==1084 and lane.rule.spell==15847))
    end
    lane.expired=nil
    local ordinalKnown=matched~=nil or (hit and hit.ordinalKnown) or earlyFirst or false
    local band=(ordinalKnown and lane.model.after and lane.model.after[index]) or lane.model.recast
    if lane.rule.spell==1263726 then
        -- Public r840 measurements are from SUCCESS, after the three-second cast.
        -- Stage transitions still clear this single window. It never advances itself.
        lane.model={windows={},recast={12.8,16.4}}
        lane.origin=now
        band=lane.model.recast
    end
    if bandalar and lane.forecastOrigin then
        cancel(lane)
        nextEstimate(lane,index+1)
    elseif band then
        arm(lane,index+1,now+band[1],now+band[2],ordinalKnown)
    else
        cancel(lane)
        nextEstimate(lane,index+1)
    end
end

local function castInfo(unit, channel)
    if channel then
        if not UnitChannelInfo then return end
        local _,_,_,_,finish,_,blocked,spell,_,_,token=UnitChannelInfo(unit)
        return spell,finish,blocked,token
    end
    if not UnitCastingInfo then return end
    local _,_,_,_,finish,_,_,blocked,spell,token=UnitCastingInfo(unit)
    return spell,finish,blocked,token
end

local function startCast(lane,unit,guid,now,channel,key,handledWarning)
    local id,ends,blocked,token=castInfo(unit,channel)
    if not safe(id) or id~=lane.action.spell then return end
    if not handledWarning and safe(token) and token~=nil and output(lane).observed and token~=lane.warnToken then
        local wanted=lane.pending or lane.expired
        if not wanted or lane.warned~=wanted.index or now>wanted.late+3 then
            -- Only a real cast start may call for an immediate defensive/dodge.
            if warn(lane) then lane.warned=wanted and wanted.index or lane.lastIndex+1; lane.warnedCastKey=key end
        end
        lane.warnToken=token
    end
    if lane.rule.kind=="kick" then
        if not lane.attempt or lane.attempt.key~=key or now-lane.attempt.time>2.5 then
            lane.attempt={key=key,time=now}
        end
        if not lane.attempt.warned and safe(blocked) and blocked==false and canKick(unit,guid) then
            lane.attempt.warned=warn(lane)
        end
    end
    if lane.rule.kind=="target" and ns.WarningEnabled(lane.pull.boss,lane.action) and not lane.targetJob then
        local epoch=lane.stageEpoch
        lane.targetJob=C_Timer.NewTimer(.5,function()
            if lane.stageEpoch~=epoch then return end
            lane.targetJob=nil
            if not alive(lane) or not ns.WarningEnabled(lane.pull.boss,lane.action) then return end
            local freshGuid=UnitGUID(unit)
            if not safe(freshGuid) or freshGuid~=guid then return end
            local spell,_,_,freshToken=castInfo(unit,channel)
            if not safe(spell) or spell~=lane.action.spell or not safe(token) or token==nil
                or not safe(freshToken) or freshToken~=token then return end
            -- The Blizzard function resolves the *cast target* from the caster token.
            local a=output(lane).target
            if a and a.SecretShowByUnit and UnitSpellTargetName and UnitSpellTargetClass then
                local ok,name=pcall(UnitSpellTargetName,unit)
                if ok and (not safe(name) or (name~=nil and name~="")) then
                    pcall(a.SecretShowByUnit,a,unit)
                end
            end
        end)
    end
    -- If the CD is not predictable, a verified live cast still has a real bar.
    if not lane.pending and safe(ends) and type(ends)=="number" and ends/1000>now and ns.LiveBarEnabled(lane.pull.boss,lane.action) then
        if not safe(token) or token==nil or lane.castToken==token then return end
        lane.castToken=token
        lane.castView=ns.CastOutput(lane.pull.boss,lane.action,lane.rule.npc)
        ns.StartBar(lane.pull,lane.castView.timer,ends/1000-now)
    end
end

-- A confirmed cast can be exposed through boss, target, focus and nameplate.
-- Group the visual bar for identical adds, but only its own cast can stop it.
local function eventNotice(lane,event,unit,guid,key,now,channel)
    if not alive(lane) then return end
    local start=event=="UNIT_SPELLCAST_START" or channel
    local success=event=="UNIT_SPELLCAST_SUCCEEDED"
    local prior=lane.seen[guid]
    if not start and not success then
        -- A normal STOP can precede SUCCEEDED. An interrupted cast cannot succeed.
        if event=="UNIT_SPELLCAST_INTERRUPTED" and prior and (not key or not prior.key or key==prior.key) then
            lane.seen[guid]=nil
        end
        if key and lane.castView and lane.barGUID==guid and lane.barKey==key then
            lane.castView.timer:Stop(); lane.barGUID,lane.barKey=nil,nil
        end
        return
    end
    if success and prior and prior.started and (not key or not prior.key) and now<=prior.deadline then
        -- The server hid the cast identity. Consume the outstanding start once.
        prior.started=false
        return
    end
    if prior and ((key and prior.key==key) or now-prior.time<.4) then return end
    if success and lane.action.kind=="danger" then return end
    local duration=0
    if start then
        local id,finish=castInfo(unit,channel)
        if safe(id) and id==lane.action.spell and safe(finish) and type(finish)=="number" then duration=finish/1000-now end
        if duration<=0 then duration=lane.action.seconds end
    end
    lane.seen[guid]={key=key,time=now,started=start,deadline=now+math.max(duration+.5,15)}
    local spores=lane.action.spell==1315458
    local wave=spores and lane.pull.sporeWaveAt
    local inWave=wave and now-wave<=15
    if (inWave and lane.warnedWave~=wave) or
        (not inWave and (not lane.lastNotice or now-lane.lastNotice>=(spores and 8 or 1))) then
        if warn(lane) then
            lane.lastNotice=now
            if inWave then lane.warnedWave=wave end
        end
    end
    if duration>0 and ns.LiveBarEnabled(lane.pull.boss,lane.action) then
        lane.castView=ns.CastOutput(lane.pull.boss,lane.action,lane.rule.npc)
        ns.StartBar(lane.pull,lane.castView.timer,duration)
        lane.barGUID,lane.barKey=guid,key
    end
end

local function stepEvent(lane,event,unit,guid,key,now)
    if not alive(lane) then return end
    local step=lane.action.step
    local cast=lane.stepCast
    local channel=event=="UNIT_SPELLCAST_CHANNEL_START"
    if channel or event=="UNIT_SPELLCAST_START" then
        if channel~=(step.channel==true) then return end
        if cast and cast.guid==guid and ((key and cast.key==key) or now-cast.time<.6
            or ((not key or not cast.key) and cast.active and now<cast.finish)) then return end
        local id,finish
        if unit then id,finish=castInfo(unit,channel) end
        local duration=step.seconds
        if safe(id) and id==lane.action.spell and safe(finish) and type(finish)=="number" and finish/1000>now then
            duration=finish/1000-now
        end
        lane.stepCast={guid=guid,key=key,time=now,active=true,finish=now+(duration or 0)}
        if lane.view then lane.view.timer:Stop() end
        warn(lane)
        if duration and ns.LiveBarEnabled(lane.pull.boss,lane.action) then
            lane.castView=ns.CastOutput(lane.pull.boss,lane.action,lane.rule.npc)
            ns.StartBar(lane.pull,lane.castView.timer,duration)
        end
        if channel and not lane.action.eventOnly then observed(lane,now,key,false) end
    elseif event=="UNIT_SPELLCAST_SUCCEEDED" then
        if not step.channel and not lane.action.eventOnly then observed(lane,now,key,false) end
    elseif cast and cast.guid==guid and (not cast.key or not key or cast.key==key) then
        cast.active=false
        if lane.castView then lane.castView.timer:Stop() end
        if event=="UNIT_SPELLCAST_INTERRUPTED" then
            lane.stepCast=nil
            ns.ClearAnchors(lane.action)
        end
    end
end

local function possession(event,unit,guid,spell,now)
    if not UnitCanAttack then return end
    if event=="UNIT_TARGETABLE_CHANGED" then
        local ok,attackable=pcall(UnitCanAttack,"player",unit)
        if ok and safe(attackable) and attackable==false and not current.absentGUID then
            current.spitCast=nil
            current.absentGUID=guid
            if current.hyjalCasts then current.hyjalCasts[250075]=nil end
            for _,lane in ipairs(current.lanes) do if lane.rule.npc==250075 then clear(lane) end end
        end
        return
    end
    if current.absentGUID~=guid then return end
    if event=="UNIT_SPELLCAST_SUCCEEDED" and safe(spell) and spell==1287664 then
        current.possessionAt=current.possessionAt or now
        return
    end
    local recognizedSuccess=false
    if event=="UNIT_SPELLCAST_SUCCEEDED" and safe(spell) and spell then
        for _,input in ipairs(current.listeners[spell] or {}) do
            if input.cid==250075 and not input.phase then recognizedSuccess=true;break end
        end
    end
    if event=="UNIT_SPELLCAST_START" or recognizedSuccess then
        local ok,attackable=pcall(UnitCanAttack,"player",unit)
        if ok and safe(attackable) and attackable==true then
            for _,lane in ipairs(current.lanes) do
                if lane.rule.npc==250075 then
                    local phase=lane.rule.phases[1287664]
                    local model=phase and phase.model
                    if model and current.possessionAt then reset(lane,model,current.possessionAt)
                    else reset(lane,{windows={},recast=model and model.recast},now) end
                end
            end
            current.absentGUID,current.possessionAt=nil,nil
        end
    end
end

local function forecastSouls(lane,event,guid,key,now)
    if not alive(lane) or not ns.ReceivesBar(lane.action) then return end
    if event=="UNIT_SPELLCAST_INTERRUPTED" then
        if lane.source==guid and (not key or not lane.sourceKey or key==lane.sourceKey or key==lane.restartKey) then
            clear(lane)
            lane.source=nil
        end
    elseif event=="UNIT_SPELLCAST_START" then
        if lane.source==guid and now-lane.sourceTime<8 then lane.restartKey=key;return end
        lane.source,lane.sourceKey,lane.sourceTime,lane.restartKey=guid,key,now,nil
        if ns.LiveBarEnabled(current.boss,lane.action) then ns.StartBar(current,output(lane).timer,8) end
    end
end

-- Gharalis: only his own public boss-unit identity is accepted. A STOP can
-- precede SUCCEEDED, but a cancelled or interrupted cast alone never arms a bar.
local function timedSpit(event,unit,guid,spell,key,now)
    if unit~="boss1" then return end
    local cast=current.spitCast
    if event=="UNIT_TARGETABLE_CHANGED" or (cast and cast.guid~=guid) then
        current.spitCast=nil
        return
    end
    if event=="UNIT_SPELLCAST_INTERRUPTED" then current.spitCast=nil;return end
    local attackable=UnitCanAttack and UnitCanAttack("player",unit)
    if not safe(attackable) or not attackable then current.spitCast=nil;return end
    if safe(spell) and spell and spell~=1263726 then current.spitCast=nil;return end
    if event=="UNIT_SPELLCAST_START" then
        if not cast or cast.stopped or now-cast.start>=3.5 then
            current.spitCast={guid=guid,start=now,key=key}
        elseif key then cast.key=key end
    elseif cast and (not key or not cast.key or key==cast.key) then
        if event=="UNIT_SPELLCAST_STOP" then
            cast.stopped=now
        elseif event=="UNIT_SPELLCAST_SUCCEEDED" then
            current.spitCast=nil
            local elapsed=(cast.stopped or now)-cast.start
            if (not safe(spell) or not spell) and elapsed>2.5 and elapsed<3.5
                and (not cast.stopped or now-cast.stopped<=0.25) then
                local lane=current.spitLane
                if lane and alive(lane) then observed(lane,now,key,true) end
            end
        end
    end
end

local function onyxiaPhase(id,now)
    if current.onyPhase==id or current.onyPhase==22686 then return end
    current.onyPhase=id
    if id~=18392 or (current.onyCast and current.onyCast.id~=1297517) then current.onyCast=nil end
    for _,input in ipairs(current.listeners[id] or {}) do
        if input.phase then
            local lane=input.lane
            lane.phase=id
            reset(lane,input.phase,now)
        end
    end
end

local function cancelCaution(pull)
    if pull.cautionJob then pull.cautionJob:Cancel();pull.cautionJob=nil end
end
local function caution(pull,now)
    local action=pull.emoteCaution
    if not action or pull.cautionJob or not ns.Permitted(pull,action) or not ns.WarningEnabled(pull.boss,action)
        or (pull.deepConfirmedAt and now-pull.deepConfirmedAt<2)
        or (pull.cautionAt and now-pull.cautionAt<3) then return end
    local job
    job=C_Timer.NewTimer(.25,function()
        if pull.cautionJob~=job then return end
        pull.cautionJob=nil
        if current~=pull or not ns.InEncounter() or not ns.Permitted(pull,action) or not ns.WarningEnabled(pull.boss,action) then return end
        pull.cautionAt=GetTime()
        ns.Announce(ns.Output(pull.boss,action),action)
        local d=pull.stats.castAudit
        if d and d.monitored then d.cautions=(d.cautions or 0)+1 end
    end)
    pull.cautionJob=job
end
local function deepStart(lane,unit,guid,key,now,fromEmote)
    cancelCaution(current)
    current.deepConfirmedAt=now
    if not alive(lane) then return end
    if lane.deepAt and now-lane.deepAt<7.5 then
        local cast=lane.stepCast
        if cast and guid and not cast.guid then
            cast.guid,cast.key,cast.groundAt=guid,key,now
        end
        return
    end
    lane.deepAt=now
    stepEvent(lane,"UNIT_SPELLCAST_START",unit,guid,key,now,false)
    local d=current.stats.castAudit
    if d then
        local field=fromEmote and "deepEmote" or "deepCast"
        d[field]=(d[field] or 0)+1
    end
end

local function phaseSignal(input,spell,key,now)
    local lane=input.lane
    if lane.phase==spell and ((key and key==lane.phaseKey) or now-lane.origin<(spell==1250316 and 20 or 2.5)) then return end
    lane.phase,lane.phaseKey=spell,key
    reset(lane,input.phase,now)
end

local function dispatch(_,event,unit,castGUID,spell,castToken,stopToken,...)
    if current and current.onyChat and current.onyChat[event] then
        if not ns.InEncounter() or ns.Map()~=249 then return end
        local d=current.stats.castAudit
        if d and d.monitored then
            d.chatEvents=(d.chatEvents or 0)+1
            if not safe(unit) then d.chatHidden=(d.chatHidden or 0)+1 end
        end
        local senderGUID
        if event~="RAID_BOSS_EMOTE" then senderGUID=select(7,...) end
        if d and d.monitored then
            d.chatKinds[event]=(d.chatKinds[event] or 0)+1
        end
        if not safe(unit) then
            if event~="CHAT_MSG_MONSTER_YELL" and not ns.OnyxiaForeignAuthor(castGUID,senderGUID) then
                caution(current,GetTime())
            end
            return
        end
        local id,reason=ns.OnyxiaChat(event,unit,castGUID,senderGUID)
        if d and d.monitored and reason=="source" then d.chatSourceSkipped=(d.chatSourceSkipped or 0)+1 end
        if id then
            local now=GetTime()
            if id==1297517 then
                onyxiaPhase(18392,now)
                for _,input in ipairs(current.listeners[id] or {}) do deepStart(input.lane,nil,nil,nil,now,true) end
            else onyxiaPhase(id,now) end
        end
        return
    end
    if not current or not safe(unit) or type(unit)~="string" then return end
    if event=="NAME_PLATE_UNIT_ADDED" then
        local ok,guid=pcall(UnitGUID,unit)
        if not ok or not safe(guid) or type(guid)~="string" or not guid:match("^Creature%-") then return end
        local group=current.appearances[DBM:GetCIDFromGUID(guid)]
        if not group or group.seen[guid] or not ns.Permitted(current,group.action)
            or not ns.Receives(group.action.kind) or not ns.InEncounter() then return end
        group.seen[guid]=true
        local now=GetTime()
        local forecast=group.forecast
        local wave=forecast and forecast.source and now-forecast.sourceTime>=7 and now-forecast.sourceTime<=14
        if wave and forecast.view then forecast.view.timer:Stop() end
        if not ns.WarningEnabled(current.boss,group.action) then return end
        if (wave and group.wave~=forecast.sourceTime) or (not wave and (not group.last or now-group.last>=4)) then
            ns.Announce(ns.Output(current.boss,group.action),group.action)
            group.last=now
            if wave then group.wave=forecast.sourceTime end
        end
        return
    end
    if event=="UNIT_SPELLCAST_CHANNEL_STOP" or event=="UNIT_SPELLCAST_INTERRUPTED" then castToken=stopToken end
    local slotCID
    if current.hyjalCasts then
        local id,cid=ns.HyjalSignal(current,event,unit,spell,castKey(castGUID,castToken),GetTime(),castToken)
        if id then
            local d=current.stats.castAudit
            if d and d.monitored and (not safe(spell) or spell==nil) then d.recoveredSpell=(d.recoveredSpell or 0)+1 end
            spell,slotCID=id,cid
        end
    end
    local onySpell,onyGUID
    if current.onyChat and ns.InEncounter() then
        onySpell,onyGUID=ns.OnyxiaSignal(current,event,unit,spell,castKey(castGUID,castToken),GetTime())
        if onySpell then spell=onySpell end
    end
    local trackingPhase=current.boss.id==3345 and (event=="UNIT_TARGETABLE_CHANGED" or current.absentGUID)
    local trackSpit=current.boss.id==3345 and unit=="boss1" and current.spitLane
    if not trackSpit and not trackingPhase and (not safe(spell) or spell==nil) then
        -- These bosses have one documented channel. The normal source-NPC
        -- check below still applies when the channel spell ID is hidden.
        if event~="UNIT_SPELLCAST_CHANNEL_START" then return end
        if current.boss.id==3491 then spell=1302882
        elseif current.boss.id==3344 then spell=1258974
        elseif current.boss.id==3337 then spell=1250316
        else return end
    end
    local inputs=safe(spell) and spell and current.listeners[spell]
    if not inputs and not trackingPhase and not trackSpit then return end
    local ok,guid=true,onyGUID
    if not onySpell then ok,guid=pcall(UnitGUID,unit) end
    if not onySpell and (not ok or not safe(guid) or type(guid)~="string" or not guid:match("^Creature%-")) then
        if trackSpit then current.spitCast=nil end
        if ok and slotCID and inputs and (not safe(guid) or guid==nil or guid=="") and current.boss.id~=3345 and ns.InEncounter() then
            local key=castKey(castGUID,castToken)
            local now=GetTime()
            local eligible=false
            if (event=="UNIT_SPELLCAST_CHANNEL_START" and spell==1250316) or
                (event=="UNIT_SPELLCAST_SUCCEEDED" and spell~=1250316) then
                for _,input in ipairs(inputs) do
                    local lane=input.lane
                    if input.cid==slotCID and not lane.action.eventOnly and not input.souls and not input.ground and alive(lane) then
                        if input.phase then eligible=true;phaseSignal(input,spell,key,now)
                        elseif lane.rule.kind~="kick" then eligible=true;observed(lane,now,key,false) end
                    end
                end
            end
            local d=current.stats.castAudit
            if d and d.monitored and eligible then d.slotEvents=(d.slotEvents or 0)+1 end
            return
        end
        -- A known spell on boss1 of these single-boss encounters can re-anchor
        -- its own lane without ever using a protected target or fabricated GUID.
        if ok and inputs and unit=="boss1" and event=="UNIT_SPELLCAST_SUCCEEDED" and ns.InEncounter()
            and (current.boss.id==3486 or current.boss.id==3483) and (not safe(guid) or guid==nil) then
            local expected=current.boss.id==3486 and 259904 or 259866
            for _,input in ipairs(inputs) do
                local lane=input.lane
                if input.cid==expected and not input.phase and not lane.action.eventOnly and alive(lane) then
                    observed(lane,GetTime(),castKey(castGUID,castToken),true)
                elseif input.cid==expected and input.phase and alive(lane) and
                    (lane.phase~=spell or GetTime()-lane.origin>=2.5) then
                    lane.phase=spell;reset(lane,input.phase,GetTime())
                end
            end
        end
        return
    end
    local cid=onySpell and 10184 or DBM:GetCIDFromGUID(guid)
    local now=GetTime()
    if current.onyChat and cid==10184 then
        if spell==1297517 and event=="UNIT_SPELLCAST_START" then onyxiaPhase(18392,now)
        elseif event=="UNIT_SPELLCAST_SUCCEEDED" then
            if spell==18392 or spell==22686 then onyxiaPhase(spell,now)
            elseif current.onyPhase==18392 and (spell==18435 or spell==15847) then onyxiaPhase(22686,now) end
        end
    end
    if trackSpit and (cid~=250075 or event=="UNIT_TARGETABLE_CHANGED") then current.spitCast=nil end
    if trackingPhase and cid==250075 then
        possession(event,unit,guid,spell,now)
        if current.absentGUID then
            -- The revive signal itself can arrive while the boss still cannot
            -- be attacked. Deliver the confirmed notice without arming his CDs.
            if inputs and event=="UNIT_SPELLCAST_SUCCEEDED" and spell==1287664 and current.absentGUID==guid then
                for _,input in ipairs(inputs) do
                    if input.cid==cid and not input.phase and input.lane.action.eventOnly then
                        local key=safe(castGUID) and castGUID or nil
                        eventNotice(input.lane,event,unit,guid,key,now,false)
                    end
                end
            end
            return
        end
    end
    if trackSpit and cid==250075 and not current.absentGUID then
        timedSpit(event,unit,guid,spell,castKey(castGUID,castToken),now)
    end
    if not inputs then return end
    -- Both bosses restart their only channel on multiple unit tokens. Suppress
    -- that before processing either the action or any dependent phase clocks.
    if event=="UNIT_SPELLCAST_CHANNEL_START" and
        ((spell==1302882 and cid==259867) or (spell==1258974 and cid==250076) or (spell==1250316 and cid==249790)) then
        local prior=current.channelStarts[guid]
        if prior and now-prior<20 then return end
        current.channelStarts[guid]=now
        if spell==1258974 and current.boss.id==3344 then current.sporeWaveAt=now end
    end
    local key=castKey(castGUID,castToken)
    for _,input in ipairs(inputs) do
        local lane=input.lane
        if input.cid==cid and ns.Permitted(current,lane.action) then
            local channel=event=="UNIT_SPELLCAST_CHANNEL_START"
            local success=event=="UNIT_SPELLCAST_SUCCEEDED"
            local channelSignal=spell==1302882 or spell==1250316
            local signal=(channelSignal and channel) or (not channelSignal and success)
            if input.souls then forecastSouls(lane,event,guid,key,now)
            elseif input.phase and current.onyChat then
                -- Onyxia's two ground clocks are switched together above.
            elseif input.phase and signal then
                phaseSignal(input,spell,key,now)
            elseif input.ground then
                local cast=lane.stepCast
                local anchor=cast and (cast.groundAt or cast.time)
                if event=="UNIT_SPELLCAST_SUCCEEDED" and cast and guid and cast.guid==guid and
                    now-anchor>=5.8 and now-anchor<=6.5 and alive(lane) then
                    lane.stepCast=nil
                    if ns.WarningEnabled(current.boss,lane.action) and not ns.ShowAnchored(lane.action,true) then
                        output(lane).ground:Show()
                    end
                end
            elseif spell==1297517 and current.onyChat and event=="UNIT_SPELLCAST_START" then
                deepStart(lane,unit,guid,key,now,false)
            elseif lane.action.step and not input.phase then
                stepEvent(lane,event,unit,guid,key,now)
            elseif lane.action.eventOnly and guid then
                eventNotice(lane,event,unit,guid,key,now,channel)
            elseif not input.phase and not lane.action.eventOnly then
                if event=="UNIT_SPELLCAST_START" or channel then
                    if current.onyChat and spell==18435 and event=="UNIT_SPELLCAST_START" and
                        (not lane.frontAt or now-lane.frontAt>3) then
                        lane.frontAt=now
                        local wanted=lane.pending or lane.expired
                        if not wanted or lane.warned~=wanted.index or now>wanted.late+3 then
                            if warn(lane) then lane.warned=wanted and wanted.index or lane.lastIndex+1 end
                        end
                        lane.warnedCastKey=key
                    end
                    startCast(lane,unit,guid,now,channel,key,current.onyChat and spell==18435)
                end
                if lane.rule.kind=="kick" then
                    local attempt=lane.attempt
                    if (success or event=="UNIT_SPELLCAST_INTERRUPTED") and key and attempt and attempt.key==key then
                        lane.attempt=nil
                        observed(lane,attempt.time,key,false)
                    end
                elseif signal then observed(lane,now,key,true) end
                if lane.castView and safe(castToken) and castToken~=nil and castToken==lane.castToken
                    and (event=="UNIT_SPELLCAST_STOP" or event=="UNIT_SPELLCAST_CHANNEL_STOP" or event=="UNIT_SPELLCAST_INTERRUPTED") then
                    lane.castView.timer:Stop(); lane.castToken=nil
                end
            end
        end
    end
end

function ns.StartTimeline(pull)
    if pull.boss.raid.map==2981 then pull.hyjalCasts={} end
    pull.lanes,pull.listeners,pull.appearances,pull.channelStarts={},{},{},{}
    local function listen(id,entry)
        pull.listeners[id]=pull.listeners[id] or {}
        table.insert(pull.listeners[id],entry)
    end
    current=pull
    local now=GetTime()
    for _,action in ipairs(pull.boss.actions) do
        if action.kind=="emoteCaution" then pull.emoteCaution=action end
        if action.presence then pull.appearances[action.presence]={action=action,seen={}} end
        if action.kind=="souls" then
            local lane={action=action,pull=pull,rule={npc=250077,kind="souls"}}
            pull.appearances[action.presence].forecast=lane
            table.insert(pull.lanes,lane)
            listen(1270498,{lane=lane,cid=250077,souls=true})
        end
        for _,rule in ipairs(action.lanes or {}) do
            local lane={action=action,rule=rule,pull=pull,seen=action.eventOnly and {} or nil}
            table.insert(pull.lanes,lane)
            if rule.spell==1263726 and pull.boss.id==3345 then pull.spitLane=lane end
            listen(rule.spell,{lane=lane,cid=rule.npc})
            if rule.spell==1297517 then listen(22191,{lane=lane,cid=rule.npc,ground=true}) end
            for spell,phase in pairs(rule.phases) do
                for _,cid in ipairs(phase.sources) do listen(spell,{lane=lane,cid=cid,phase=phase.model}) end
            end
            reset(lane,rule.fallback,pull.startedAt or now,not pull.startedAt)
        end
    end
    if #pull.lanes==0 and not next(pull.appearances) then return end
    if not frame then frame=CreateFrame("Frame"); frame:SetScript("OnEvent",dispatch) end
    if pull.boss.id==1084 and pull.boss.raid.map==249 then
        local audit=pull.stats.castAudit
        if audit and audit.monitored then audit.onyxiaVersion=2;audit.emoteRoutes=0;audit.chatKinds={} end
        pull.onyChat={}
        for _,event in ipairs(ns.onyxiaChatEvents) do
            local ok,registered=pcall(frame.RegisterEvent,frame,event)
            if ok and registered~=false then
                pull.onyChat[event]=true
                if audit and audit.monitored and event~="CHAT_MSG_MONSTER_YELL" then audit.emoteRoutes=audit.emoteRoutes+1 end
            end
        end
    end
    if next(pull.appearances) then frame:RegisterEvent("NAME_PLATE_UNIT_ADDED") end
    if pull.boss.id==3345 then frame:RegisterEvent("UNIT_TARGETABLE_CHANGED") end
    for _,event in ipairs(events) do frame:RegisterEvent(event) end
end

function ns.HideTimelineBars(pull,action)
    for _,lane in ipairs(pull.lanes or {}) do
        if lane.action==action then
            if lane.view then lane.view.timer:Stop() end
            if lane.castView then lane.castView.timer:Stop(); lane.castToken=nil end
        end
    end
end

clear=function(lane)
    if lane.action.step then ns.ClearAnchors(lane.action) end
    cancel(lane)
    lane.stepCast=nil
    lane.stageEpoch=(lane.stageEpoch or 0)+1
    if lane.targetJob then lane.targetJob:Cancel(); lane.targetJob=nil end
    if lane.castView then lane.castView.timer:Stop(); lane.castToken=nil end
end
function ns.RefreshTimeline(pull)
    if pull.cautionJob and not ns.Permitted(pull,pull.emoteCaution) then cancelCaution(pull) end
    for _,lane in ipairs(pull.lanes or {}) do
        if not ns.Permitted(pull,lane.action) then clear(lane) end
    end
end
function ns.EndTimeline(pull)
    if current~=pull then return end
    current=nil
    cancelCaution(pull)
    for event in pairs(pull.onyChat or {}) do frame:UnregisterEvent(event) end
    if frame then frame:UnregisterEvent("UNIT_TARGETABLE_CHANGED");frame:UnregisterEvent("NAME_PLATE_UNIT_ADDED"); for _,event in ipairs(events) do frame:UnregisterEvent(event) end end
    for _,lane in ipairs(pull.lanes or {}) do clear(lane) end
end

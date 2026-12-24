local _,ns=...
-- No addon APIs. Native pull, D5/BT break. Only user actions may send.
local locale=GetLocale()
local L=locale=="zhCN" and {
    title="团队计时",
    enable="启用团队计时",
    voice="语音倒数最后五秒",
    pull="开怪",
    rest="休息",
    seconds="开怪倒数（秒）",
    minutes="休息时长（分钟）",
    startPull="开始倒数",
    startBreak="开始休息",
    cancelPull="取消倒数",
    cancelBreak="结束休息",
    preview="本地预览",
    reset="恢复默认",
    invalid="用 /fra pull 3 至 60 秒或 /fra break 1 至 60 分钟。输入 0 取消。",
    busy="计时进行中，暂时不能预览。",
    blocked="请由队长、团长或助理在脱战时发起。战场、竞技场和通信受限时不可用。",
    unavailable="游戏接口不可用或未接受计时请求。",
    off="团队计时或插件已关闭。",
    conflict="其他首领插件已加载，团队计时交给该插件。",
    hint="开怪沿用游戏倒数。预览仅自己可见。休息计时需要队友安装兼容插件，不能保证对方收到。",
} or locale=="zhTW" and {
    title="團隊計時",
    enable="啟用團隊計時",
    voice="語音倒數最後五秒",
    pull="開怪",
    rest="休息",
    seconds="開怪倒數（秒）",
    minutes="休息時間（分鐘）",
    startPull="開始倒數",
    startBreak="開始休息",
    cancelPull="取消倒數",
    cancelBreak="結束休息",
    preview="本機預覽",
    reset="恢復預設",
    invalid="用 /fra pull 3 至 60 秒或 /fra break 1 至 60 分鐘。輸入 0 取消。",
    busy="計時進行中，暫時無法預覽。",
    blocked="請由隊長、團長或助理在脫戰時發起。戰場、競技場與通訊受限時無法使用。",
    unavailable="遊戲介面不可用或未接受計時請求。",
    off="團隊計時或插件已關閉。",
    conflict="其他首領插件已載入，團隊計時交由該插件處理。",
    hint="開怪沿用遊戲倒數。預覽僅自己可見。休息計時需要隊友安裝相容插件，無法保證對方收到。",
} or {
    title="Group timers",
    enable="Enable group timers",
    voice="Speak final 5 seconds",
    pull="Pull",
    rest="Break",
    seconds="Pull seconds",
    minutes="Break minutes",
    startPull="Start pull",
    startBreak="Start break",
    cancelPull="Cancel pull",
    cancelBreak="Cancel break",
    preview="Preview",
    reset="Reset",
    invalid="Use /fra pull with 3-60 seconds or /fra break with 1-60 minutes. Enter 0 to cancel.",
    busy="Preview is unavailable while a timer is active.",
    blocked="Group timers require group leader or assistant. Timers cannot be started in combat, in PvP, while the layout is unlocked or when chat is restricted. Solo break timers and previews are allowed.",
    unavailable="The timer could not be sent. The game API is unavailable or rejected the request.",
    off="Group timers or the addon are disabled.",
    conflict="Another boss mod is loaded and is handling group timers.",
    hint="Pull uses the built-in game countdown. Preview is visible only to you. Break timers require a compatible addon. Reception by other players cannot be guaranteed.",
}
ns.groupText=L
local BAR="FRA_group_clock"
local prefix="D5"
local current,anim,digit,ticker,handle
local prefixReady,pullReady,addonEvent
local digits={"one","two","three","four","five"}
local function read(fn,...)
    if type(fn)~="function" then return end
    local ok,v=pcall(fn,...)
    if ok then return ns.pub(v) end
end
-- Local evidence only. One segment per request, accepted timer or rejection.
-- Each step is CODE[=value]@elapsedSeconds. No raw payloads, IDs or errors.
local limits={pull=256,rest=256,send=256,drop=64,boot=8,legacy=32}
local lanes={"boot","send","pull","rest","drop","legacy"}
local known={}
for code in ([[
boot legacy unknown truncated master timers groupSpeak timerVoice startEvent cancelEvent addonEvent listening absent unchecked
prefixReady prefixFailed prefixCheck prefixRegister pullUnavailable pullAlias restAlias aliasBusy aliasReady aliasOther
pull rest preview nativeDigits localDigits drawn barFailed barStarted barStopped barMissing barStopFailed
spoken audioFailed late skipped speakOff voiceOff noPack pack audioError audioChannel
cancel replaced expired disabled clear reset unlock tickFailed combat encounter leaving entering left roster addon
off blocked busy invalid conflict unavailable layout chat pvp instanceUnknown combatUnknown encounterUnknown chatUnknown
noGroup notOfficer noChannel noStart noPrefix nativeRequest request localOnly sendPull sendRest panel slash shortcut direct
RAID PARTY INSTANCE_CHAT solo other inbound expected duration startPull stopPull incomingBT badPull badBreak
pullBlocked breakBlocked wrongChannel untrusted selfEcho duplicate malformed tooLong unreadable noMatch ambiguous
noRealm noRoster noSender hiddenMember identityError selfUnknown missing thrown restricted nilValue refused result accepted
noActive coalesced sameTimer cancelRest verified roleUnknown notReady
]]):gmatch("%S+") do known[code]=true end
local function token(code)
    return known[code] and code or "unknown"
end
local function segment(code)
    return {at=time(),t=GetTime(),path=token(code)}
end
local function append(r,code,value)
    if not r or r.cut then return end
    if #r.path>480 then r.cut=true;r.path=r.path.." truncated";return end
    local v=type(value)=="number" and value>=0 and value<=9999 and "="..math.floor(value) or ""
    r.path=r.path.." "..token(code)..v.."@"..math.min(9999,math.max(0,math.floor(GetTime()-r.t)))
end
local function trace(code)
    local ok,r=pcall(segment,code)
    if ok then return r end
end
local function step(r,code,value) pcall(append,r,code,value) end
local history,lastBurst
local function store()
    local db=ns.db
    if history and history==db.groupLog then return history end
    local old=db.groupLog
    local h={schema=2,lost=0,unknown=0,opaque=0}
    for _,key in ipairs(lanes) do h[key]={} end
    if type(old)=="table" and old.schema==2 then
        for _,key in ipairs({"lost","unknown","opaque"}) do
            local n=old[key]
            if type(n)=="number" and n>=0 and n<=999999 then h[key]=math.floor(n) end
        end
        for _,key in ipairs(lanes) do
            local rows=old[key]
            if type(rows)=="table" then
                local first=math.max(1,#rows-limits[key]+1)
                if first>1 then h.lost=math.min(999999,h.lost+first-1) end
                for i=first,#rows do
                    local r=rows[i]
                    if type(r)=="table" and type(r.at)=="number" and r.at>=0 and r.at<1e11
                        and type(r.path)=="string" and #r.path<=540 and r.path:match("^[%a%d_@= ]+$") then
                        local safe=r.path:gsub("[%a_]+",token)
                        table.insert(h[key],{at=math.floor(r.at),path=safe})
                    else h.unknown=math.min(999999,h.unknown+1) end
                end
            else h.unknown=math.min(999999,h.unknown+1) end
        end
    elseif type(old)=="table" and old.schema==nil then
        for i=math.max(1,#old-31),#old do
            local line=old[i]
            if type(line)=="string" and #line<=64 then
                local at,c,n=line:match("^(%d+) (%a+) (%d+)$")
                if at and #at<=11 and #n<=4 then
                    table.insert(h.legacy,{at=tonumber(at),path="legacy "..token(c).."="..n})
                else h.unknown=h.unknown+1 end
            else h.unknown=h.unknown+1 end
        end
    elseif old~=nil then h.unknown=1 end
    db.groupLog=h
    history=h
    lastBurst={}
    return h
end
local function commit(r,key)
    local h=store()
    if not r then h.unknown=math.min(999999,h.unknown+1);return end
    local rows=h[key]
    local prior=lastBurst[key]
    -- Rapid replacement keeps the newest segment and counts omitted records.
    if not prior or r.t-prior.start>=2 then
        prior={start=r.t,count=0}
        lastBurst[key]=prior
    end
    prior.count=prior.count+1
    if prior.count>4 and (key=="rest" or key=="pull") then
        rows[#rows]=r
        h.lost=math.min(999999,h.lost+1)
        append(r,"coalesced")
        return
    end
    if #rows>=limits[key] then
        table.remove(rows,1)
        h.lost=math.min(999999,h.lost+1)
    end
    rows[#rows+1]=r
end
local function save(r,key) pcall(commit,r,key) end
local function drop(r,why)
    step(r,why)
    save(r,"drop")
end
local function opaque()
    local h=store()
    h.opaque=math.min(999999,h.opaque+1)
end
local function render()
    if not ns.db or ns.db.groupLog==nil then return "" end
    local h=store()
    local lines={"--- "..L.title.." v2 ---","truncated="..h.lost.." unknown="..h.unknown.." opaqueD5="..h.opaque}
    for _,key in ipairs(lanes) do
        local rows=h[key]
        local first=math.max(1,#rows-(key=="boot" and 2 or 12)+1)
        if first>1 then lines[#lines+1]=key.." ... +"..(first-1) end
        for i=first,#rows do
            local r=rows[i]
            lines[#lines+1]=key.."#"..i.." "..r.at.." "..r.path
        end
    end
    return table.concat(lines,"\n")
end
function ns.GroupLog()
    local ok,s=pcall(render)
    return ok and s or "unknown"
end
-- Preserve nil success for DoCountdown only. Never stringify an API return.
local function call(r,fn,...)
    if type(fn)~="function" then step(r,"missing");return nil,false end
    local ok,v=pcall(fn,...)
    if not ok then step(r,"thrown");return nil,false end
    if issecretvalue and issecretvalue(v) then step(r,"restricted");return nil,false end
    if v==nil then step(r,"nilValue")
    elseif v==true or v==0 then step(r,"accepted",v)
    else step(r,"refused",v) end
    return v,true
end
local function conflict()
    local loaded=C_AddOns and C_AddOns.IsAddOnLoaded
    return read(loaded,"DBM-Core") or read(loaded,"BigWigs") or read(loaded,"BigWigs_Core")
end
function ns.GroupConflict() return not not conflict() end
local function enabled() return ns.db and ns.db.enabled and ns.db.groupTimers end
local function blocked()
    if ns.enc then return "encounter" end
    if ns.unlocked then return "layout" end
    local v=read(InCombatLockdown)
    if v~=false then return v and "combat" or "combatUnknown" end
    v=read(IsEncounterInProgress)
    if v~=false then return v and "encounter" or "encounterUnknown" end
    if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown then
        v=read(C_ChatInfo.InChatMessagingLockdown)
        if v~=false then return v and "chat" or "chatUnknown" end
    end
    local ok,_,kind=pcall(IsInInstance)
    kind=ok and ns.pub(kind)
    if type(kind)~="string" then return "instanceUnknown" end
    if kind=="arena" or kind=="pvp" then return "pvp" end
end
local function route(ch)
    if ch=="RAID" or ch=="PARTY" or ch=="INSTANCE_CHAT" or ch=="solo" then return ch end
    return "other"
end
local function channel()
    local grouped=read(IsInGroup)
    if grouped==false then return "solo" end
    if grouped~=true then return end
    local queued=read(IsInGroup,2)
    if queued==true then
        local inside=read(IsInInstance)
        if inside==true then return "INSTANCE_CHAT" end
        if inside~=false then return end
    elseif queued~=false then return end
    local raid=read(IsInRaid)
    if raid==true then return "RAID" end
    if raid==false and read(IsInGroup,1)==true then return "PARTY" end
end
local function officer(token)
    local leader=read(UnitIsGroupLeader,token)
    if leader==true then return true end
    local assist=read(UnitIsGroupAssistant,token)
    if assist==true then return true end
    return false,leader==false and assist==false and "notOfficer" or "roleUnknown"
end
-- Use only the actual CHAT_MSG_ADDON sender. Never trust the payload's first
-- field. Names stay on the stack, and an ambiguous short name cannot authorise.
local function authorised(sender)
    if type(sender)~="string" or sender=="" then return false,nil,"noSender" end
    local n,raid=read(GetNumGroupMembers),read(IsInRaid)
    if type(n)~="number" or n<1 or n>40 or type(raid)~="boolean" then return false,nil,"noRoster" end
    local home=read(GetNormalizedRealmName)
    if type(home)~="string" or home=="" then return false,nil,"noRealm" end
    local match,short=nil,not sender:find("-",1,true)
    for i=1,n do
        local token=raid and "raid"..i or (i==n and "player" or "party"..i)
        local name,realm=UnitFullName(token)
        if not ns.readable(name) or (issecretvalue and issecretvalue(realm)) then return false,nil,"hiddenMember" end
        if type(name)~="string" or name=="" or (realm~=nil and type(realm)~="string") then return false,nil,"hiddenMember" end
        if not realm or realm=="" then realm=home end
        if (short and name==sender) or (not short and name.."-"..realm==sender) then
            if match or (short and realm~=home) then return false,nil,"ambiguous" end
            match=token
        end
    end
    if not match then return false,nil,"noMatch" end
    local self=read(UnitIsUnit,match,"player")
    if self==true then return false,true end
    if self~=false then return false,nil,"selfUnknown" end
    local ok,why=officer(match)
    return ok,nil,why
end
local function native()
    local t=TimerTracker
    return t and read(t.IsEventRegistered,t,"START_PLAYER_COUNTDOWN")==true
end
local function stopSound()
    if handle and StopSound then pcall(StopSound,handle,0) end
    handle=nil
end
function ns.GroupStop(why)
    local old=current
    if not old then return end
    current=nil
    if ticker then ticker:Hide() end
    if anim then anim:Hide() end
    stopSound()
    local ok,v=pcall(ns.BarStop,BAR,"clear",old)
    step(old.log,not ok and "barStopFailed" or v and "barStopped" or "barMissing")
    step(old.log,why or "cancel")
end
local function speak(n)
    local r=current.log
    if not ns.db.groupSpeak then step(r,"speakOff",n);return end
    if not ns.db.timerVoice then step(r,"voiceOff",n);return end
    local selected=ns.VoiceCurrent()
    if not selected then step(r,"noPack",n);return end
    for i,id in ipairs(ns.internalVoices) do
        if id==selected then
            if current.pack~=i or current.audio~=ns.db.channel then
                current.pack,current.audio=i,ns.db.channel
                step(r,"pack",i)
                step(r,"audioChannel",current.audio=="Master" and 1 or current.audio=="SFX" and 2 or current.audio=="Dialog" and 3 or 0)
            end
            local path="Interface\\AddOns\\ForeverRaidAlerts\\Voices\\"..id:sub(5).."\\"..digits[n]..".ogg"
            stopSound()
            local ok,v,h=pcall(PlaySoundFile,path,ns.db.channel)
            h=ns.pub(h)
            if ok and ns.pub(v)==true then
                if type(h)=="number" and h>0 then handle=h end
                step(r,"spoken",n)
            else step(r,ok and "audioFailed" or "audioError",n) end
            return
        end
    end
end
local function draw(n,age)
    if not anim then
        local anchor=ns.Anchor("text")
        anim=CreateFrame("Frame",nil,anchor)
        anim:SetSize(76,76);anim:SetPoint("CENTER",anchor,"CENTER")
        digit=anim:CreateFontString(nil,"OVERLAY")
        digit:SetPoint("CENTER")
    end
    if current.font~=ns.FontPath() then
        current.font=ns.FontPath()
        digit:SetFont(current.font,68,"THICKOUTLINE")
    end
    local t=math.min(1,math.max(0,age/.18))
    digit:SetText(tostring(n))
    digit:SetTextColor(1,1-.32*t,1-.88*t)
    anim:SetScale(.68+.4*(1-(1-t)^3))
    anim:SetAlpha(math.min(1,(1-age)*4))
    anim:Show()
end
local function update()
    local s=current
    if not s then return end
    if not enabled() or ns.enc or ns.unlocked then ns.GroupStop("disabled");return end
    local left=s.deadline-GetTime()
    if s.kind=="pull" and left<=5 and left<=(s.last or s.first)-2+.00001 then
        local nextDigit=math.max(0,math.ceil(left-.00001))
        if (s.last or s.first)>nextDigit+1 then step(s.log,"skipped",(s.last or s.first)-nextDigit-1) end
    end
    if left<=.00001 then ns.GroupStop("expired");return end
    if s.kind=="rest" or left>5 then return end
    local n=math.ceil(left-.00001)
    if n<1 or n>5 then return end
    if n~=s.last then
        s.last=n
        if left>n-.45 then speak(n) else step(s.log,"late",n) end
    end
    if s.draw then
        draw(n,math.max(0,n-left))
        if s.drawn~=n then s.drawn=n;step(s.log,"drawn",n) end
    end
end
local function tick()
    if not pcall(update) then ns.GroupStop("tickFailed") end
end
local function begin(kind,seconds,preview,r,lane)
    local now=GetTime()
    if current and not preview and not current.preview and current.kind==kind
        and (math.abs(current.deadline-now-seconds)<.2 or (seconds==current.duration and now-current.start<.5)) then
        step(r,"sameTimer")
        save(r,lane or "drop")
        return
    end
    ns.GroupStop("replaced")
    local s={kind=kind,start=now,duration=seconds,deadline=now+seconds,preview=preview,draw=kind=="pull" and (preview or not native())}
    s.log=r
    s.first=math.min(5,math.ceil(seconds))+1
    step(r,preview and "preview" or kind,seconds)
    save(r,lane or kind)
    current=s
    if not preview then s.channel=channel() end
    if not ticker then
        ticker=CreateFrame("Frame")
        ticker:SetScript("OnUpdate",tick)
    end
    ticker:Show()
    local ok=pcall(ns.BarStart,{id=BAR,label=L[kind],owner=s,e=s.deadline,l=s.deadline,sev=1,
        groupClock=kind=="rest",emphasize=0})
    step(r,ok and "barStarted" or "barFailed")
    if kind=="pull" then step(r,s.draw and "localDigits" or "nativeDigits") end
    tick()
end
local function cancel(kind,r)
    if current and current.kind==kind then ns.GroupStop("cancel") else step(r,"noActive") end
end
local function pull(_,_,seconds)
    local r=trace("startPull")
    seconds=ns.pub(seconds)
    step(r,"duration",seconds)
    if not pullReady then return drop(r,"noStart") end
    if not enabled() then step(r,ns.db and ns.db.enabled and "timers" or "master");return drop(r,"off") end
    if conflict() then return drop(r,"conflict") end
    local why=blocked()
    if why then step(r,"pullBlocked");return drop(r,why) end
    if type(seconds)~="number" or not (seconds>0 and seconds<=60) then
        cancel("pull",r);return drop(r,"badPull")
    end
    begin("pull",seconds,false,r)
end
local function cancelPull()
    local r=trace("stopPull")
    cancel("pull",r)
    save(r,"pull")
end
local lastBT,lastAt
local function receive(_,p,msg,ch,sender)
    if ns.pub(p)~=prefix or not ns.db then return end
    msg=ns.pub(msg)
    if type(msg)~="string" then pcall(opaque);return end
    if not (#msg>128 and msg:sub(1,128) or msg):find("\tBT\t",1,true) then return end
    ch,sender=ns.pub(ch),ns.pub(sender)
    local r=trace("incomingBT")
    step(r,"inbound");step(r,route(ch))
    if not prefixReady then return drop(r,"noPrefix") end
    if not enabled() then step(r,ns.db and ns.db.enabled and "timers" or "master");return drop(r,"off") end
    if ns.enc then return drop(r,"encounter") end
    if #msg>128 then return drop(r,"tooLong") end
    local raw=msg:match("^[^\t]*\t1\tBT\t(%d+)$")
    if not raw then return drop(r,"malformed") end
    local sec=tonumber(raw)
    step(r,"duration",sec)
    if conflict() then return drop(r,"conflict") end
    local why=blocked()
    if why then step(r,"breakBlocked");return drop(r,why) end
    local expected=channel()
    step(r,"expected");step(r,route(expected))
    if not (ch=="RAID" or ch=="INSTANCE_CHAT" or ch=="PARTY") or ch~=expected then return drop(r,"wrongChannel") end
    if #raw>4 or (sec~=0 and (sec<60 or sec>3600)) then return drop(r,"badBreak") end
    local ok,trusted,echo,reason=pcall(authorised,sender)
    if ok and echo then return drop(r,"selfEcho") end
    if not ok or not trusted then
        step(r,ok and reason or "identityError")
        return drop(r,"untrusted")
    end
    step(r,"verified")
    local now=GetTime()
    if sec==lastBT and now-lastAt<1 then return drop(r,"duplicate") end
    lastBT,lastAt=sec,now
    if sec==0 then step(r,"cancelRest");cancel("rest",r);save(r,"rest")
    else begin("rest",sec,false,r) end
end
local function reject(key,r,reason)
    if reason then step(r,reason) end
    step(r,key);save(r,"send")
    print(ns.L.title.."  "..L[key]);return false
end
local function accepted(v) return v==true or v==0 end
function ns.GroupCommand(kind,arg,source)
    local r=trace(kind=="preview" and "preview" or kind=="pull" and "sendPull" or "sendRest")
    step(r,source or "direct")
    if not enabled() then return reject("off",r,ns.db and ns.db.enabled and "timers" or "master") end
    local why=blocked()
    if why then return reject("blocked",r,why) end
    if kind=="preview" then
        if current and not current.preview then return reject("busy",r) end
        begin("pull",5,true,r);return true
    end
    if conflict() then return reject("conflict",r) end
    if kind~="pull" and kind~="rest" then return reject("invalid",r) end
    local text=(arg or ""):match("^%s*(.-)%s*$")
    local n
    if text=="" then n=kind=="pull" and ns.db.pullSeconds or ns.db.breakMinutes
    elseif text:match("^%d+$") and #text<=2 then n=tonumber(text) end
    if not n or n>60 or (n~=0 and n<(kind=="pull" and 3 or 1)) then return reject("invalid",r) end
    local sec=kind=="pull" and n or n*60
    step(r,"duration",sec)
    local ch=channel()
    step(r,route(ch))
    if not ch then return reject("blocked",r,"noChannel") end
    if ch=="solo" and kind=="pull" then return reject("blocked",r,"noGroup") end
    if ch~="solo" then
        local ok,reason=officer("player")
        if not ok then return reject("blocked",r,reason) end
    end
    if kind=="pull" then
        if not pullReady then return reject("unavailable",r,"noStart") end
        local v,ok=call(r,C_PartyInfo and C_PartyInfo.DoCountdown,n)
        if not ok or (v~=nil and not accepted(v)) then return reject("unavailable",r) end
        step(r,"nativeRequest",n)
    else
        if ch~="solo" then
            if not prefixReady then return reject("unavailable",r,"noPrefix") end
            local v=call(r,C_ChatInfo and C_ChatInfo.SendAddonMessage,prefix,"\t1\tBT\t"..sec,ch)
            if not accepted(v) then return reject("unavailable",r) end
            step(r,"request",sec)
        else step(r,"localOnly") end
        if sec==0 then cancel("rest",r) else begin("rest",sec,false,r,"send");return true end
    end
    save(r,"send")
    return true
end

function ns.GroupSetting(key,value)
    if key=="reset" then
        ns.GroupStop("reset")
        for _,k in ipairs({"groupTimers","groupSpeak","pullSeconds","breakMinutes"}) do ns.db[k]=ns.defaults[k] end
    elseif key=="groupTimers" or key=="groupSpeak" then
        ns.db[key]=value==true
        if not ns.db[key] then
            if key=="groupTimers" then ns.GroupStop("disabled") else stopSound() end
        end
    elseif key=="pullSeconds" or key=="breakMinutes" then
        local min=key=="pullSeconds" and 3 or 1
        if type(value)=="number" and value>=min and value<=60 and value==math.floor(value) then ns.db[key]=value end
    end
    if ns.OptionsRefresh then ns.OptionsRefresh() end
end
local function register(event,fn)
    -- ns.On throws on unsupported events. A missing optional event must not
    -- prevent the remainder of the module from loading.
    return pcall(ns.On,event,fn)
end
local function alias(command,kind,r)
    local key="FRAGROUP"..kind:upper()
    local function occupied()
        for id in pairs(SlashCmdList) do
            if type(id)=="string" and id~=key then
                for i=1,32 do
                    local value=_G["SLASH_"..id..i]
                    if not value then break end
                    if type(value)=="string" and value:lower()==command then return true end
                end
            end
        end
        local hash=hash_SlashCmdList
        local other=hash and (hash[command:upper()] or hash[command])
        return other and other~=SlashCmdList[key] and other~=key
    end
    step(r,kind=="pull" and "pullAlias" or "restAlias")
    if conflict() then step(r,"aliasOther");return end
    if occupied() or SlashCmdList[key] then step(r,"aliasBusy");return end
    step(r,"aliasReady")
    _G["SLASH_"..key.."1"]=command
    SlashCmdList[key]=function(msg)
        if occupied() then return reject("conflict",trace(kind=="pull" and "pullAlias" or "restAlias"),"aliasBusy") end
        ns.GroupCommand(kind,msg,"shortcut")
    end
end
local startOK=register("START_PLAYER_COUNTDOWN",pull)
local cancelOK=register("CANCEL_PLAYER_COUNTDOWN",cancelPull)
pullReady=startOK and cancelOK
addonEvent=register("CHAT_MSG_ADDON",receive)
local function listener(r,code,event,ok)
    step(r,code,ok and 1 or 0)
    local state=read(ns.EventRegistered,event)
    step(r,state==true and "listening" or state==false and "absent" or "unchecked")
end
ns.On("PLAYER_LOGIN",function()
    local api=C_ChatInfo
    local r=trace("boot")
    step(r,"master",ns.db.enabled and 1 or 0)
    step(r,"timers",ns.db.groupTimers and 1 or 0)
    step(r,"groupSpeak",ns.db.groupSpeak and 1 or 0)
    step(r,"timerVoice",ns.db.timerVoice and 1 or 0)
    listener(r,"startEvent","START_PLAYER_COUNTDOWN",startOK)
    listener(r,"cancelEvent","CANCEL_PLAYER_COUNTDOWN",cancelOK)
    listener(r,"addonEvent","CHAT_MSG_ADDON",addonEvent)
    if not pullReady then step(r,"pullUnavailable") end
    if addonEvent and api then
        step(r,"prefixCheck")
        prefixReady=call(r,api.IsAddonMessagePrefixRegistered,prefix)==true
        if not prefixReady then
            step(r,"prefixRegister")
            prefixReady=accepted(call(r,api.RegisterAddonMessagePrefix,prefix))
            if not prefixReady then
                step(r,"prefixCheck")
                prefixReady=call(r,api.IsAddonMessagePrefixRegistered,prefix)==true
            end
        end
    end
    step(r,prefixReady and "prefixReady" or "prefixFailed")
    if conflict() then step(r,"conflict") end
    alias("/pull","pull",r)
    alias("/break","rest",r)
    save(r,"boot")
end)
local function clear(why)
    ns.GroupStop(why)
    lastAt,lastBT=nil,nil
end
local ends={PLAYER_REGEN_DISABLED="combat",ENCOUNTER_START="encounter",PLAYER_LEAVING_WORLD="leaving",
    PLAYER_ENTERING_WORLD="entering",GROUP_LEFT="left"}
for event in pairs(ends) do
    register(event,function(name) clear(ends[name]) end)
end
ns.On("GROUP_ROSTER_UPDATE",function()
    if current and current.channel and channel()~=current.channel then clear("roster") end
end)
ns.On("ADDON_LOADED",function(_,name)
    name=ns.pub(name)
    if name=="DBM-Core" or name=="BigWigs" or name=="BigWigs_Core" then
        clear("addon")
        if ns.db then save(trace("conflict"),"boot") end
    end
end)

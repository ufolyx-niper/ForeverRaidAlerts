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
local function writeLog(reason,seconds)
    local db=ns.db
    if not db then return end
    if type(db.groupLog)~="table" then db.groupLog={} end
    local t=db.groupLog
    if #t>=32 then table.remove(t,1) end
    t[#t+1]=string.format("%d %s %d",time(),reason,math.floor(seconds or 0))
end
local function note(why,s) pcall(writeLog,why,s) end
function ns.GroupLog()
    local t=ns.db and ns.db.groupLog
    if type(t)~="table" or #t==0 then return "" end
    local lines={"--- "..L.title.." ---"}
    for i=math.max(1,#t-31),#t do
        local v=t[i]
        if type(v)=="string" and v:match("^%d+ %a+ %d+$") then lines[#lines+1]=v end
    end
    return table.concat(lines,"\n")
end
local function conflict()
    local loaded=C_AddOns and C_AddOns.IsAddOnLoaded
    return read(loaded,"DBM-Core") or read(loaded,"BigWigs") or read(loaded,"BigWigs_Core")
end
function ns.GroupConflict() return not not conflict() end
local function enabled() return ns.db and ns.db.enabled and ns.db.groupTimers end
local function blocked()
    if ns.enc or ns.unlocked or read(InCombatLockdown)~=false or read(IsEncounterInProgress)~=false then return true end
    if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and read(C_ChatInfo.InChatMessagingLockdown)~=false then return true end
    local ok,_,kind=pcall(IsInInstance)
    kind=ok and ns.pub(kind)
    return type(kind)~="string" or kind=="arena" or kind=="pvp"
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
    return read(UnitIsGroupLeader,token)==true or read(UnitIsGroupAssistant,token)==true
end
-- Use only the actual CHAT_MSG_ADDON sender. Never trust the payload's first
-- field. Names stay on the stack, and an ambiguous short name cannot authorise.
local function authorised(sender)
    if type(sender)~="string" or sender=="" then return false end
    local n,raid=read(GetNumGroupMembers),read(IsInRaid)
    if type(n)~="number" or n<1 or n>40 or type(raid)~="boolean" then return false end
    local home=read(GetNormalizedRealmName)
    if type(home)~="string" or home=="" then return false end
    local match,short=nil,not sender:find("-",1,true)
    for i=1,n do
        local token=raid and "raid"..i or (i==n and "player" or "party"..i)
        local name,realm=UnitFullName(token)
        if not ns.readable(name) or (issecretvalue and issecretvalue(realm)) then return false end
        if type(name)~="string" or name=="" or (realm~=nil and type(realm)~="string") then return false end
        if not realm or realm=="" then realm=home end
        if (short and name==sender) or (not short and name.."-"..realm==sender) then
            if match or (short and realm~=home) then return false end
            match=token
        end
    end
    if not match then return false end
    local self=read(UnitIsUnit,match,"player")
    if self==true then return false,true end
    return self==false and officer(match)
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
    pcall(ns.BarStop,BAR,"clear",old)
    note(why or "cancel")
end
local function speak(n)
    if not ns.db.groupSpeak or not ns.db.timerVoice then return end
    local selected=ns.VoiceCurrent()
    if not selected then return end
    for _,id in ipairs(ns.internalVoices) do
        if id==selected then
            local path="Interface\\AddOns\\ForeverRaidAlerts\\Voices\\"..id:sub(5).."\\"..digits[n]..".ogg"
            stopSound()
            local ok,v,h=pcall(PlaySoundFile,path,ns.db.channel)
            h=ns.pub(h)
            if ok and ns.pub(v)==true then
                if type(h)=="number" and h>0 then handle=h end
                note("spoken",n)
            else note("audioFailed",n) end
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
    if left<=.00001 then ns.GroupStop("expired");return end
    if s.kind=="rest" or left>5 then return end
    local n=math.ceil(left-.00001)
    if n<1 or n>5 then return end
    if n~=s.last then
        s.last=n
        if left>n-.45 then speak(n) else note("late",n) end
    end
    if s.draw then draw(n,math.max(0,n-left)) end
end
local function tick()
    if not pcall(update) then ns.GroupStop("tickFailed") end
end
local function begin(kind,seconds,preview)
    local now=GetTime()
    if current and not preview and not current.preview and current.kind==kind
        and (math.abs(current.deadline-now-seconds)<.2 or (seconds==current.duration and now-current.start<.5)) then return end
    ns.GroupStop("replaced")
    local s={kind=kind,start=now,duration=seconds,deadline=now+seconds,preview=preview,draw=kind=="pull" and (preview or not native())}
    current=s
    if not preview then s.channel=channel() end
    if not ticker then
        ticker=CreateFrame("Frame")
        ticker:SetScript("OnUpdate",tick)
    end
    ticker:Show()
    local ok=pcall(ns.BarStart,{id=BAR,label=L[kind],owner=s,e=s.deadline,l=s.deadline,sev=1,
        groupClock=kind=="rest",emphasize=0})
    if not ok then note("barFailed") end
    note(preview and "preview" or kind,seconds)
    if kind=="pull" then note(s.draw and "localDigits" or "nativeDigits") end
    tick()
end
local function cancel(kind)
    if current and current.kind==kind then ns.GroupStop("cancel") end
end
local function pull(_,_,seconds)
    seconds=ns.pub(seconds)
    if not pullReady or not enabled() or conflict() then return end
    if blocked() then note("pullBlocked");return end
    if type(seconds)~="number" or not (seconds>0 and seconds<=60) then cancel("pull");note("badPull");return end
    begin("pull",seconds)
end
local lastBT,lastAt
local function receive(_,p,msg,ch,sender)
    if ns.pub(p)~=prefix or not prefixReady or not enabled() or ns.enc then return end
    msg,ch,sender=ns.pub(msg),ns.pub(ch),ns.pub(sender)
    if type(msg)~="string" or #msg>128 then return end
    local raw=msg:match("^[^\t]*\t1\tBT\t(%d+)$")
    if not raw then return end
    if conflict() then return end
    if blocked() then note("breakBlocked");return end
    if not (ch=="RAID" or ch=="INSTANCE_CHAT" or ch=="PARTY") or ch~=channel() then note("wrongChannel");return end
    local sec=tonumber(raw)
    if #raw>4 or (sec~=0 and (sec<60 or sec>3600)) then note("badBreak");return end
    local ok,trusted,echo=pcall(authorised,sender)
    if ok and echo then note("selfEcho");return end
    if not ok or not trusted then note("untrusted");return end
    local now=GetTime()
    if sec==lastBT and now-lastAt<1 then note("duplicate");return end
    lastBT,lastAt=sec,now
    if sec==0 then cancel("rest") else begin("rest",sec) end
end
local function reject(key)
    note(key);print(ns.L.title.."  "..L[key]);return false
end
local function accepted(v) return v==true or v==0 end
function ns.GroupCommand(kind,arg)
    if not enabled() then return reject("off") end
    if blocked() then return reject("blocked") end
    if kind=="preview" then
        if current and not current.preview then return reject("busy") end
        begin("pull",5,true);return true
    end
    if conflict() then return reject("conflict") end
    if kind~="pull" and kind~="rest" then return reject("invalid") end
    local text=(arg or ""):match("^%s*(.-)%s*$")
    local n
    if text=="" then n=kind=="pull" and ns.db.pullSeconds or ns.db.breakMinutes
    elseif text:match("^%d+$") and #text<=2 then n=tonumber(text) end
    if not n or n>60 or (n~=0 and n<(kind=="pull" and 3 or 1)) then return reject("invalid") end
    local ch=channel()
    if not ch or (ch=="solo" and kind=="pull") or (ch~="solo" and not officer("player")) then return reject("blocked") end
    if kind=="pull" then
        if not pullReady then return reject("unavailable") end
        local ok,v=pcall(C_PartyInfo and C_PartyInfo.DoCountdown,n)
        if not ok or (issecretvalue and issecretvalue(v)) or (v~=nil and not accepted(v)) then return reject("unavailable") end
        note("nativeRequest",n)
    else
        local sec=n*60
        if ch~="solo" then
            if not prefixReady then return reject("unavailable") end
            local v=read(C_ChatInfo and C_ChatInfo.SendAddonMessage,prefix,"\t1\tBT\t"..sec,ch)
            if not accepted(v) then return reject("unavailable") end
            note("request",sec)
        end
        if sec==0 then cancel("rest") else begin("rest",sec) end
    end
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
local function alias(command,kind)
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
    if conflict() or occupied() or SlashCmdList[key] then return end
    _G["SLASH_"..key.."1"]=command
    SlashCmdList[key]=function(msg)
        if occupied() then return reject("conflict") end
        ns.GroupCommand(kind,msg)
    end
end
local startOK=register("START_PLAYER_COUNTDOWN",pull)
local cancelOK=register("CANCEL_PLAYER_COUNTDOWN",function() cancel("pull") end)
pullReady=startOK and cancelOK
addonEvent=register("CHAT_MSG_ADDON",receive)
ns.On("PLAYER_LOGIN",function()
    local api=C_ChatInfo
    if not pullReady then note("pullUnavailable") end
    if addonEvent and api then
        prefixReady=read(api.IsAddonMessagePrefixRegistered,prefix)==true or
            accepted(read(api.RegisterAddonMessagePrefix,prefix)) or read(api.IsAddonMessagePrefixRegistered,prefix)==true
    end
    if not prefixReady then note("prefixFailed") end
    if conflict() then note("conflict") end
    alias("/pull","pull")
    alias("/break","rest")
end)
local function clear()
    ns.GroupStop("clear")
    lastAt,lastBT=nil,nil
end
for _,event in ipairs({"PLAYER_REGEN_DISABLED","ENCOUNTER_START","PLAYER_LEAVING_WORLD","PLAYER_ENTERING_WORLD","GROUP_LEFT"}) do
    register(event,clear)
end
ns.On("GROUP_ROSTER_UPDATE",function()
    if current and current.channel and channel()~=current.channel then clear() end
end)
ns.On("ADDON_LOADED",function(_,name)
    name=ns.pub(name)
    if name=="DBM-Core" or name=="BigWigs" or name=="BigWigs_Core" then clear() end
end)

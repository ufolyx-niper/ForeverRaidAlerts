local _, ns = ...

-- Only confirmed co-tank swap calls may use the two-note chime.
ns.swapFile = "Interface\\AddOns\\ForeverRaidAlerts\\Sounds\\tank-swap.ogg"
ns.sounds = { info = 567458, warn = 566076, raid = 566558, aura = 567416, danger = 569200, urgent = 568975, taunt = 568975, swap = ns.swapFile }
local bySev = { "info", "warn", "urgent" }
local colors = { { 1, 0.82, 0.2 }, { 1, 0.5, 0.1 }, { 1, 0.15, 0.15 } }

local frame, lines, castLine, render, textFont
local present, textSeq = {}, 0      -- the messages on screen (see ns.Text)

-- anchor: the central alert block; castAnchor: the boss cast block, where the cast text line sits above the bar.
function ns.TextInit(anchor, castAnchor)
    frame = anchor
    lines = {}
    present = {}
    local font = ns.FontPath and ns.FontPath() or STANDARD_TEXT_FONT
    textFont = font
    for i = 1, 3 do
        local fs = anchor:CreateFontString(nil, "OVERLAY")
        fs:SetFont(font, 30, "OUTLINE")
        ns.Skin.OneLine(fs)
        fs.icon = anchor:CreateTexture(nil, "ARTWORK")
        fs.icon:SetSize(28,28)
        fs.icon:SetPoint("RIGHT",fs,"LEFT",-6,0)
        fs.icon:Hide()
        fs:Hide()
        lines[i] = fs
    end
    -- Separate line for the current target's cast. It may be given a protected string, so it is
    -- write-only: nothing reads it back and it never enters the rotation above.
    castLine = castAnchor:CreateFontString(nil, "OVERLAY")
    castLine:SetFont(font, 26, "OUTLINE")
    castLine:SetPoint("BOTTOM", castAnchor, "TOP", 0, 6)
    castLine:SetTextColor(1, 0.5, 0.1)
    castLine:Hide()
end

-- Sets the font of the three large lines (30) and the cast text line (26). Nothing is read back.
function ns.TextStyle(fontPath)
    if not lines then return end
    textFont = fontPath
    for i=1,3 do lines[i]:SetFont(fontPath,30,"OUTLINE") end
    render()
    castLine:SetFont(fontPath, 26, "OUTLINE")
end

function ns.CastTextShow(value)
    if not castLine then return end
    castLine:SetWidth(ns.db.castSolid and 184 or 600)
    ns.Skin.OneLine(castLine)
    castLine:SetFont(ns.FontPath(),ns.db.castSolid and 16 or 26,"OUTLINE")
    castLine:SetText(value)
    castLine:Show()
end
function ns.CastTextHide()
    if castLine then castLine:Hide() end
end
function ns.CastTextShown() return castLine and castLine:IsShown() or false end

-- 1.4.0: at most three messages are on screen. Each has msg, sev, key (the mechanism, may be nil), stamp (when it was shown) and
-- seq (a counter that grows with every addition or same-key update). Rows are ordered by sev, then by seq, highest first.
local TEXT_LIFE = 3.5
local TEXT_ROWS = 3

-- Only static catalogue IDs enter this path. Missing textures never suppress text.
local function iconFor(spell)
    if type(spell) ~= "number" then return end
    local fetch = C_Spell and C_Spell.GetSpellTexture or GetSpellTexture
    if not fetch then ns.Monitor("textError","noapi");return end
    local ok, id = pcall(fetch, spell)
    if ok then
        id = ns.pub(id)
        if type(id) == "number" and id > 0 then return id end
    end
    ns.Monitor("textError",ok and "absent" or "texture")
end

-- Keep the original saved centre and fit the complete group in 600 x 110.
local function drawLine(fs, e, i)
    local icon = fs.icon
    icon:Hide()
    if not e then fs:Hide(); fs.msg=nil; return end
    local c = colors[e.sev]
    fs.msg = e.msg
    fs:SetWidth(0)
    fs:SetText(e.msg)
    fs:SetTextColor(c[1],c[2],c[3])
    fs:SetFont(textFont,30,"OUTLINE")
    local width = fs:GetStringWidth()
    local inset = e.icon and 34 or 0
    if e.cue and ns.db.actionText and width < 594 - inset then
        local label = e.msg .. "  " .. e.cue
        fs:SetText(label)
        if fs:GetStringWidth() <= 594 - inset then
            fs.msg = label
            fs:SetText(e.msg .. "  |cffffffff" .. e.cue .. "|r")
        else
            fs:SetText(e.msg)
            ns.Monitor("textEvent","narrow")
        end
    end
    if width > 594 - inset then
        local size = math.max(12,math.floor(30 * (594 - inset) / width))
        fs:SetFont(textFont,size,"OUTLINE")
        while size>12 and fs:GetStringWidth()>594-inset do
            size=size-1
            fs:SetFont(textFont,size,"OUTLINE")
        end
        if fs:GetStringWidth() > 594 - inset then
            ns.Monitor("textEvent","narrow")
            inset=0
            if fs:GetStringWidth() > 594 then fs:SetWidth(594) end
        end
    end
    fs:ClearAllPoints()
    fs:SetPoint("CENTER",frame,"CENTER",inset/2,(2-i)*36)
    if inset > 0 then icon:SetTexture(e.icon); icon:Show() end
    fs:Show()
end

render = function()
    table.sort(present, function(a, b)
        if a.sev ~= b.sev then return a.sev > b.sev end
        return a.seq > b.seq
    end)
    for i = 1, TEXT_ROWS do
        drawLine(lines[i],present[i],i)
    end
end

-- The timer of one message claims it by seq; a message that was updated or removed meanwhile has another seq (or none).
local function expire(seq, owner)
    for i, e in ipairs(present) do
        if e.seq == seq and (not owner or e.owner == owner) then
            table.remove(present, i)
            render()
            return true
        end
    end
end

function ns.TextRefresh()
    if lines then render() end
end

-- msg: the text, sev: 1 to 3 (colour and priority), key: optional mechanism key. A new message with the key of one on screen
-- replaces it. Otherwise it is added; when three are on screen already, the one with the lowest sev (the earliest of those)
-- goes first only if the incoming line is at least as urgent.
-- The forecast owner is independent of the shared display slot.
function ns.Text(msg, sev, key, owner, spell, cue)
    if not lines then ns.Monitor("textError","noFrame");return false end
    if not colors[sev] then sev = 2 end
    local now = GetTime()
    for i = #present, 1, -1 do        -- messages that are due go before the new one is placed, whether or not their timer has run
        if now >= present[i].stamp + TEXT_LIFE then table.remove(present, i) end
    end
    textSeq = textSeq + 1
    local entry
    if key ~= nil then
        for _, e in ipairs(present) do
            if e.key == key then entry = e; break end
        end
    end
    if entry then
        -- A late forecast must not replace a confirmed instruction on this same line.
        if owner and entry.cue and not entry.owner and ns.db.actionText then
            render()
            ns.Monitor("textEvent","superseded")
            return false
        end
        entry.msg, entry.sev = msg, sev
    else
        if #present >= TEXT_ROWS then
            local worst, at = nil, nil
            for i, e in ipairs(present) do
                if not worst or e.sev < worst.sev or (e.sev == worst.sev and e.seq < worst.seq) then worst, at = e, i end
            end
            if sev < worst.sev then ns.Monitor("textEvent","priority");return false end
            ns.Monitor("textEvent","replaced")
            table.remove(present, at)
        end
        entry = { msg = msg, sev = sev, key = key }
        present[#present + 1] = entry
    end
    entry.cue = cue
    entry.icon = iconFor(spell)
    entry.stamp, entry.seq, entry.owner = now, textSeq, owner
    render()
    local seq = textSeq
    C_Timer.After(TEXT_LIFE, function() expire(seq) end)
    return true, seq
end

-- Same ticket as the natural timeout. Never revoke a voice or a replacement line.
function ns.WithdrawForecastText(owner, seq)
    if owner and seq then return expire(seq, owner) end
end

function ns.TextClear()
    if not lines then return end
    present = {}
    render()
end
function ns.TextShown()
    return lines and lines[1].msg
end
-- every line on screen, top to bottom (the tests read it when two texts are shown at once)
function ns.TextAll()
    local r = {}
    if lines then for i = 1, TEXT_ROWS do if lines[i] and lines[i].msg then r[#r + 1] = lines[i].msg end end end
    return r
end

function ns.Sound(sev, tone)
    local id = ns.sounds[tone or bySev[sev] or "warn"]
    local ok, played, handle = pcall(PlaySoundFile, id, ns.db.channel)
    local accepted = ok and ns.pub(played) and true or false
    if not accepted then ns.Monitor("soundError",ok and "refused" or "playback") end
    ns.Rec("probe", "sound", id, accepted)
    if not accepted and tone=="swap" then
        local good, h = ns.Sound(sev,"urgent")
        return good,h,"urgent"
    end
    return accepted, ok and ns.pub(handle),tone
end

-- IDs contain a colon (not a valid Windows addon folder name).
ns.internalVoices = { "fra:LongAnhuan", "fra:LongQiang", "fra:LongLaotie", "fra:David" }
local internal = {}
for _, id in ipairs(ns.internalVoices) do internal[id] = id:sub(5) end
ns.defaults.voice = ns.chinese and ns.internalVoices[1] or ns.internalVoices[4]
local labels = ns.chinese and (GetLocale()=="zhTW"
    and {"中文女聲 A · 幹練","中文女聲 B · 柔和","中文男聲 · 沉穩","英文"}
    or {"中文女声 A · 干练","中文女声 B · 柔和","中文男声 · 沉稳","英文"})
    or {"Mandarin Female A (firm)","Mandarin Female B (calm)","Mandarin Male (steady)","English"}
function ns.NormalizeVoice(id)
    if id=="none" or internal[id] then return id end
    return ns.defaults.voice
end
function ns.PackLabel(id)
    for i,v in ipairs(ns.internalVoices) do if id==v then return labels[i] end end
    return ns.L.voice_none
end

-- The caller has already selected the role and timing, including any wide-window replacement.
local function intent(key,b,m,a,channel)
    local base = ns.callBase and ns.callBase[key]
    if not base then return end
    local prefix,role
    -- Target vulnerability is a separate observation, never a stun forecast.
    if channel=="target" and b and not m and not a then
        if key=="dpshard" and ns.Role()=="DAMAGER" and ns.callSpecial then
            return ns.callSpecial[table.concat({b.map,b.id,"target","burst","DAMAGER",key},":")] or base
        end
        return base
    end
    if a then
        prefix = table.concat({a.map,0,a.unit or "player",a.spell,a.trig},":")
        role = a.unit=="cotank" and "TANK" or "*"
    elseif m and b then
        role = ns.ActionRole(m)
        if not role or (role=="NONE" and m.role and not m.actionClass) then return nil,"role" end
        prefix = table.concat({b.map,b.id,m.key},":")
    else
        return base
    end
    if not ns.callSpecial then return end
    if channel=="confirmed" and m and b and not a then
        local id = ns.callSpecial[table.concat({b.map,b.id,"confirmed",m.key,role,key},":")]
        if id then return id end
    end
    return ns.callSpecial[prefix..":"..role..":"..key] or ns.callSpecial[prefix..":*:"..key] or base
end

function ns.ClipPath(pack,key,b,m,a,channel)
    if not pack or not key then return end
    if internal[pack] then
        local id,reason = intent(key,b,m,a,channel)
        if not id then return nil,nil,reason end
        return "Interface\\AddOns\\ForeverRaidAlerts\\Voices\\"..internal[pack].."\\"..id..".ogg",id
    end
end

function ns.ClipLabel(key,b,m,a)
    local id = intent(key,b,m,a)
    if id and ns.callText and ns.callText[id] then
        local word = ns.callText[id][ns.chinese and 1 or 2]
        return ns.twCallout and ns.twCallout(word) or word
    end
    return ns.L.voiceText[key] or ns.L.mode_voice
end

function ns.VoiceCurrent()
    local id = ns.db.voice
    if internal[id] then return id end
end

-- Voice classes and wide-range replacements (plan 3.1). class: 1 announcement, 2 movement, 3 exact timing.
-- wide: key played when the predicted range is wider than VOICE_WIDE seconds; a string is the replacement key,
-- false means no sentence (the built-in sound plays), nil keeps the key.
-- tools/voice_keys.py holds the same table; a test compares both.
ns.VOICE_WIDE = 3.0
ns.VoiceRule = {
    runaway = { class = 2 }, wwsoon = { class = 2 }, bigmobsoon = { class = 1 },
    specialsoon = { class = 1 }, dispelboss = { class = 3, mechOnly = true },
    kickcast = { class = 3, wide = "interruptsoon" },
    defensive = { class = 3, wide = false },
    attacktotem = { class = 3, wide = false },
    killspirit = { class = 3 }, killmob = { class = 3, wide = "mobsoon" },
    -- 1.6.4: exact-timing keys that fall back to an announcement for a wide range, a movement key, the announcement keys of a phase,
    -- a fear and a stun, the dispel order (no sentence for a wide range) and the four self debuff keys (they are only played by the
    -- game for a debuff, listed here so that the settings window can audition them)
    dpshard = { class = 3, wide = "phasechange" }, attackshield = { class = 3, wide = "phasechange" },
    dispelnow = { class = 3, wide = false },
    moveboss = { class = 2 },
    phasechange = { class = 1 }, fearsoon = { class = 1 }, stunsoon = { class = 1 },
    bleedyou = { class = 1 }, poisonyou = { class = 1 }, curseyou = { class = 1 }, silenceyou = { class = 1 },
    scatter = { class = 2, wide = "scattersoon" },
    runout = { class = 2 }, keepmove = { class = 2 }, frontal = { class = 2 }, movecenter = { class = 2 },
    watchstep = { class = 2 }, pushbackincoming = { class = 2 }, slamincoming = { class = 2 },
    aesoon = { class = 1 }, mobsoon = { class = 1 }, breathsoon = { class = 1 }, interruptsoon = { class = 1 },
    scattersoon = { class = 1 }, swapsoon = { class = 1 }, ghostsoon = { class = 1 },
    -- 1.6.6: the Barrow Deeps
    watchorb = { class = 2 }, chargemove = { class = 2 }, beamincoming = { class = 1 }, justrun = { class = 2 }, findmc = { class = 2 },
    gathershare = { class = 2, wide = "soakincoming" }, soakincoming = { class = 1 }, newportal = { class = 1 },
}
local function classOf(key)
    local r = key and ns.VoiceRule[key]
    return r and r.class or 1
end

-- Timer sound with a voice clip. The clip plays when timerVoice is on, a voice pack is in use and the pack has the key
-- (Data/VoiceKeys.lua). Anything else, or a refusal by the client, plays the built-in sound of that severity.
-- Returns the action for the output row ("voice", "voice_fallback", "play", "skipped" or "failed") and the reason no
-- sentence played ("gap", "failed", "clip", "muted", "nopack", "nokey"; nil for "voice").
-- 1.3.7: a third value for the recorder, "<voice attempt>/<built-in attempt>". Voice: "ok" (the client accepted the play
-- request), "refused" (the call raised or the acceptance could not be confirmed), "missing" (a pack is in use but does not
-- have the clip), "none" (no attempt). Built-in: "ok", "failed", "none". It only labels the branches below; nothing is
-- played or queried again for it.
-- Minimum gap between voice requests: a request less than VOICE_GAP seconds after the previous one whose priority
-- (class * 10 + severity, class of the key that was selected, class 1 without a key) is not higher plays nothing and
-- returns "skipped". A higher priority always plays. Only a request that made a sound writes the stamp, so a failed one
-- does not occupy the gap. The stamp is cleared at the start of an encounter; previews neither read nor write it.
local VOICE_GAP = 2.0
local lastVoice
-- Only an explicit revocation can withdraw delivered forecasts. A real
-- cast or a different mechanism reusing the slot has a different owner.
function ns.WithdrawForecast(owner)
    if not owner then return end
    local removed, stopped = false, false
    for i=#present,1,-1 do
        if present[i].owner==owner then table.remove(present,i); removed=true end
    end
    if lastVoice and lastVoice.owner==owner then
        local previous=lastVoice
        previous.owner=nil
        if previous.handle and StopSound and GetTime()-previous.t<VOICE_GAP then
            local ok,result=pcall(StopSound,previous.handle,0)
            stopped=ok and ns.pub(result)~=false
            if not stopped then ns.Monitor("voiceError","withdraw") end
        end
        -- With no usable stop API or handle the old sound may still be
        -- playing. Keep its priority until the ordinary voice gap expires.
        if stopped then lastVoice=nil end
    end
    if removed then render() end
    return removed,stopped
end
function ns.VoiceReset() lastVoice = nil end

-- Relative seconds only. A preview or a failed request never owns this gap.
function ns.VoiceBlockedFor(priority)
    if not lastVoice or priority>lastVoice.prio then return 0 end
    return math.max(0,lastVoice.t+VOICE_GAP-GetTime())
end

-- Do not export the sound handle or lend the timestamp to a different cause.
function ns.VoiceGapFrom(priority,source)
    if lastVoice and lastVoice.source==source then return ns.VoiceBlockedFor(priority) end
end

-- One possible slot, never a reservation. 'cancel' rejects a proposed wait,
-- not the current request. The caller owns the deadline and eligibility.
function ns.VoiceWindow(priority, earliest, remaining, duration, upcoming)
    local gap=ns.VoiceBlockedFor(priority)
    local delay=math.max(earliest or 0,gap)
    if upcoming and upcoming>=0 and upcoming<delay+duration then
        delay=math.max(delay,upcoming+VOICE_GAP)
    end
    if delay==0 then return "pass",0,gap end
    if not remaining or delay+duration>remaining then return "cancel",delay,gap end
    return "wait",delay,gap
end

local function voiceSample(current, previous, why, elapsed)
    if ns.VoiceSample then pcall(ns.VoiceSample,current,previous,why,elapsed) end
end
function ns.VoicePriority(key, sev) return classOf(key) * 10 + (sev or 2) end
-- One fallback for opt-out, unavailable speech and refused playback.
-- A mechanism override applies to its normal key only, never a separate liveVoice.
function ns.Tone(key,sev,wide,b,m,a,early)
    if a then
        if a.unit=="cotank" then return a.voice=="tauntboss" and "swap" or "warn" end
        return a.sound
    end
    if early then return "info" end
    if wide then return "warn" end
    local id,why = intent(key,b,m)
    if why=="role" then return "warn" end
    if m and m.tone and m.tone~="swap" and ns.sounds[m.tone] and not (m.liveVoice and key==m.liveVoice) then return m.tone end
    if id and ns.callTone and ns.callTone[id] then return ns.callTone[id] end
    -- Keep the original safe fallback even if a mapping was lost in an incomplete install.
    if key=="aesoon" then return "raid" end
    if classOf(key)==2 then return "aura" end
    if classOf(key)==3 then return "urgent" end
    return bySev[sev] or "warn"
end

function ns.HasClip(pack, key)
    return ns.ClipPath(pack,key) ~= nil
end

function ns.Voice(key, sev, preview, prio, tone, personal, owner, boss, mech, aura, channel)
    prio = prio or ns.VoicePriority(key, sev)
    local now = GetTime()
    local source=channel=="target" and "@target" or (mech and mech.key)
    if not preview and lastVoice and now - lastVoice.t < VOICE_GAP and prio <= lastVoice.prio then
        voiceSample(source,lastVoice.source,"blocked",now-lastVoice.t)
        return "skipped", "gap", "none/none"
    end
    if not preview then ns.StopPhaseVoice() end
    local res, why, handle
    local vt, bt = "none", "none"
    local function builtin()
        local accepted
        accepted, handle = ns.Sound(sev, tone or ns.Tone(key,sev,false,boss,mech,aura))
        bt = accepted and "ok" or "failed"
        return accepted
    end
    if key == nil then
        res, why = builtin() and "play" or "failed", "nokey"
    elseif (not personal and ns.db.timerVoice == false) or (personal and ns.db.auraVoice == false) then
        res, why = builtin() and "play" or "failed", "muted"
    else
        local pack = ns.VoiceCurrent()
        local path,_,reason = ns.ClipPath(pack,key,boss,mech,aura,channel)
        if reason=="role" then
            res,why = builtin() and "play" or "failed","role"
        elseif path then
            local ok, played, clip = pcall(PlaySoundFile, path, ns.db.channel)
            if ok and ns.pub(played) then
                handle = ns.pub(clip)
                res, vt = "voice", "ok"
            else
                if not preview then ns.Monitor("voiceError",ok and "refused" or "playback") end
                vt = "refused"
                res, why = builtin() and "voice_fallback" or "failed", "clip"
            end
        elseif pack then
            if not preview then ns.Monitor("voiceError","missing") end
            vt = "missing"
            res, why = builtin() and "voice_fallback" or "failed", "clip"
        else
            res, why = builtin() and "play" or "failed", (ns.db.voice == "none") and "muted" or "nopack"
        end
    end
    if res == "failed" then why = "failed" end
    if not preview and res ~= "failed" then
        -- Only a successful pre-emption may interrupt our previous clip.
        if type(handle) ~= "number" or handle <= 0 then handle = nil end
        local prior=lastVoice
        local action="replace"
        if handle and prior and prior.handle and prior.handle ~= handle and now - prior.t < VOICE_GAP and StopSound then
            local ok,v=pcall(StopSound, prior.handle, 0)
            if not ok or ns.pub(v)==false then
                ns.Monitor("voiceError","stop")
                action="stopfail"
            else action="stop" end
        end
        lastVoice = { t = now, prio = prio, handle = handle, owner = owner, source = source }
        if prior and now-prior.t<VOICE_GAP then voiceSample(source,prior.source,action,now-prior.t) end
    end
    return res, why, vt .. "/" .. bt
end

-- Sound at a target cast start. The addon cannot know whether the cast can be interrupted, so only the built-in
-- sound plays. Any value other than "off" counts as "builtin". Returns the action for the output row.
function ns.CastSound()
    if ns.db.castSound == "off" then return "off" end
    return ns.Sound(2) and "play" or "failed"
end

-- The ring has its own renderer. Geometry is built once, only changed ticks are repainted.
do
local Ring={};ns.CountdownRing=Ring
local frame,title,number,core
local ticks,back={},{}
local function build()
    frame=CreateFrame("Frame",nil,ns.Anchor("ring"))
    frame:SetAllPoints(ns.Anchor("ring"));frame:EnableMouse(false)
    for y=-32,32,2 do
        local t=frame:CreateTexture(nil,"BACKGROUND")
        t:SetColorTexture(.025,.037,.054,.91);back[y]=t
    end
    for i=1,60 do ticks[i]=frame:CreateTexture(nil,"ARTWORK") end
    core=frame:CreateTexture(nil,"BACKGROUND")
    core:SetColorTexture(.02,.03,.05,.90)
    title=frame:CreateFontString(nil,"OVERLAY")
    title:SetPoint("CENTER",core,"CENTER");ns.Skin.OneLine(title)
    number=frame:CreateFontString(nil,"OVERLAY")
end
local function position(compact)
    local x,y=compact and 49 or 0,compact and 0 or 10
    local ratio=compact and 24/33 or 1
    for dy,t in pairs(back) do
        t:ClearAllPoints()
        t:SetSize(2*math.sqrt(33*33-dy*dy)*ratio,2*ratio)
        t:SetPoint("CENTER",frame,"CENTER",x,y+dy*ratio)
    end
    for i,t in ipairs(ticks) do
        local a=(i-1)*math.pi/30
        t:ClearAllPoints();t:SetSize(3*ratio,3*ratio)
        t:SetPoint("CENTER",frame,"CENTER",x+30*ratio*math.sin(a),y+30*ratio*math.cos(a))
    end
    number:ClearAllPoints();number:SetPoint("CENTER",frame,"CENTER",x,y)
    core:ClearAllPoints()
    if compact then core:SetSize(98,26);core:SetPoint("LEFT",frame,"LEFT",0,0)
    else core:SetSize(112,20);core:SetPoint("BOTTOM",frame,"BOTTOM",0,1) end
end
function Ring.Hide()
    if frame then frame.token=nil;frame:Hide() end
end
function Ring.Draw(state,left)
    if not frame then build() end
    local count=math.max(1,math.ceil(60*left/state.duration))
    local compact=ns.db.anchors.ring.compact==true
    local font=ns.FontPath()
    local change=not frame:IsShown() or frame.token~=state or frame.compact~=compact or frame.phaseFont~=font
    local danger=left<=3 and state.rule.danger
    local c=danger and {1,.33,.18} or state.color
    if change then
        if frame.compact~=compact then position(compact) end
        frame.token,frame.compact,frame.phaseFont=state,compact,font
        ns.PhaseClock.Label(title,state.label,compact and 94 or 106,14)
        title:SetTextColor(unpack(state.color))
    end
    if change or frame.count~=count or frame.danger~=danger then
        for i,t in ipairs(ticks) do
            if change or frame.danger~=danger or (i<=count)~=(i<=frame.count) then
                if i<=count then t:SetColorTexture(c[1],c[2],c[3],1)
                else t:SetColorTexture(.18,.22,.27,.92) end
            end
        end
        frame.count,frame.danger=count,danger
    end
    local text=ns.PhaseClock.Seconds(left)
    if change or frame.seconds~=text then
        ns.PhaseClock.Label(number,text,compact and 38 or 51,compact and 17 or 23)
        frame.seconds=text
    end
    frame:Show()
end

-- Optional auxiliary sounds never interrupt an action cue. Never replay missed digits.
local digits={"one","two","three"}
local spoken,untilAt
function ns.StopPhaseVoice()
    if spoken and untilAt and GetTime()<untilAt and StopSound then pcall(StopSound,spoken) end
    spoken,untilAt=nil,nil
end
function ns.PhaseSound(digit)
    local now=GetTime()
    if lastVoice and now-lastVoice.t<VOICE_GAP then return end
    if untilAt and now<untilAt then return end
    if not digit then ns.Sound(1,"info");untilAt=now+.18;return end
    local pack=ns.db.timerVoice and ns.VoiceCurrent()
    if not pack or not internal[pack] or not digits[digit] then return end
    local path="Interface\\AddOns\\ForeverRaidAlerts\\Voices\\"..internal[pack].."\\"..digits[digit]..".ogg"
    local ok,v,h=pcall(PlaySoundFile,path,ns.db.channel)
    if ok and ns.pub(v)==true then
        local handle=ns.pub(h)
        spoken=type(handle)=="number" and handle>0 and handle or nil;untilAt=now+.82
    else ns.Monitor("soundError","refused") end
end
end

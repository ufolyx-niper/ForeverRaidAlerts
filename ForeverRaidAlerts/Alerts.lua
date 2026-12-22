local _, ns = ...

-- Game files only. Keep the aura keys and avoid ready checks and the two boss sounds muted by DBM.
ns.sounds = { info = 567458, warn = 566076, raid = 566558, aura = 567416, danger = 569200, urgent = 568975, taunt = 568975 }
local bySev = { "info", "warn", "urgent" }
local colors = { { 1, 0.82, 0.2 }, { 1, 0.5, 0.1 }, { 1, 0.15, 0.15 } }

local frame, lines, castLine
local present, textSeq = {}, 0      -- the messages on screen (see ns.Text)

-- anchor: the central alert block; castAnchor: the boss cast block, where the cast text line sits above the bar.
function ns.TextInit(anchor, castAnchor)
    frame = anchor
    lines = {}
    present = {}
    local font = ns.FontPath and ns.FontPath() or STANDARD_TEXT_FONT
    for i = 1, 3 do
        local fs = anchor:CreateFontString(nil, "OVERLAY")
        fs:SetFont(font, 30, "OUTLINE")
        fs:SetPoint("TOP", anchor, "TOP", 0, -(i - 1) * 34)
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
    for i = 1, 3 do lines[i]:SetFont(fontPath, 30, "OUTLINE") end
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

local function render()
    table.sort(present, function(a, b)
        if a.sev ~= b.sev then return a.sev > b.sev end
        return a.seq > b.seq
    end)
    for i = 1, TEXT_ROWS do
        local fs, e = lines[i], present[i]
        if e then
            local c = colors[e.sev]
            fs.msg = e.msg
            fs:SetText(e.msg); fs:SetTextColor(c[1], c[2], c[3]); fs:Show()
        else
            fs:Hide(); fs.msg = nil
        end
    end
end

-- The timer of one message claims it by seq; a message that was updated or removed meanwhile has another seq (or none).
local function expire(seq)
    for i, e in ipairs(present) do
        if e.seq == seq then
            table.remove(present, i)
            render()
            return
        end
    end
end

-- msg: the text, sev: 1 to 3 (colour and priority), key: optional mechanism key. A new message with the key of one on screen
-- replaces it. Otherwise it is added; when three are on screen already, the one with the lowest sev (the earliest of those)
-- goes first only if the incoming line is at least as urgent.
-- The forecast owner is independent of the shared display slot.
function ns.Text(msg, sev, key, owner)
    if not lines then return false end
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
        entry.msg, entry.sev = msg, sev
    else
        if #present >= TEXT_ROWS then
            local worst, at = nil, nil
            for i, e in ipairs(present) do
                if not worst or e.sev < worst.sev or (e.sev == worst.sev and e.seq < worst.seq) then worst, at = e, i end
            end
            if sev < worst.sev then return false end
            table.remove(present, at)
        end
        entry = { msg = msg, sev = sev, key = key }
        present[#present + 1] = entry
    end
    entry.stamp, entry.seq, entry.owner = now, textSeq, owner
    render()
    local seq = textSeq
    C_Timer.After(TEXT_LIFE, function() expire(seq) end)
    return true
end

function ns.TextClear()
    if not lines then return end
    present = {}
    for i = 1, TEXT_ROWS do lines[i]:Hide(); lines[i].msg = nil end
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
    ns.Rec("probe", "sound", id, accepted)
    return accepted, ok and ns.pub(handle)
end

-- IDs contain a colon (not a valid Windows addon folder name).
ns.internalVoices = { "fra:LongAnhuan", "fra:LongQiang", "fra:LongLaotie", "fra:David" }
local internal = {}
for _, id in ipairs(ns.internalVoices) do internal[id] = id:sub(5) end
ns.defaults.voice = ns.chinese and ns.internalVoices[1] or ns.internalVoices[4]
local labels = ns.chinese and (GetLocale()=="zhTW"
    and {LongAnhuan="龍安歡",LongQiang="龍嬙",LongLaotie="龍老鐵",David="David"}
    or {LongAnhuan="龙安欢",LongQiang="龙嫱",LongLaotie="龙老铁",David="David"})
    or {LongAnhuan="Long Anhuan",LongQiang="Long Qiang",LongLaotie="Long Laotie",David="David"}
function ns.PackLabel(id)
    return labels[internal[id]] or id
end

-- The caller has already selected the role and timing, including any wide-window replacement.
local function intent(key,b,m,a)
    local base = ns.callBase and ns.callBase[key]
    if not base then return end
    local prefix,role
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
    return ns.callSpecial[prefix..":"..role..":"..key] or ns.callSpecial[prefix..":*:"..key] or base
end

function ns.ClipPath(pack,key,b,m,a)
    if not pack or not key then return end
    if internal[pack] then
        local id,reason = intent(key,b,m,a)
        if not id then return nil,nil,reason end
        return "Interface\\AddOns\\ForeverRaidAlerts\\Voices\\"..internal[pack].."\\"..id..".ogg",id
    end
    if ns.voiceOK and ns.voiceOK[pack] and ns.voiceOK[pack][key] then
        return "Interface\\AddOns\\DBM-VP"..pack.."\\"..key..".ogg"
    end
end

function ns.ClipLabel(key,b,m,a)
    local _,id = ns.ClipPath(ns.VoiceCurrent(),key,b,m,a)
    if id then
        local word = ns.callText[id][ns.chinese and 1 or 2]
        return ns.twCallout and ns.twCallout(word) or word
    end
    return ns.L.voiceText[key] or ns.L.mode_voice
end

-- External packs remain optional.
local packs
function ns.VoicePacks()
    if packs then return packs end
    packs = {}
    if not (C_AddOns and C_AddOns.GetNumAddOns and C_AddOns.GetAddOnInfo and C_AddOns.GetAddOnMetadata) then return packs end
    local okN, n = pcall(C_AddOns.GetNumAddOns)
    n = okN and ns.pub(n) or 0
    if type(n) ~= "number" then n = 0 end
    for i = 1, n do
        local okI, name = pcall(C_AddOns.GetAddOnInfo, i)
        name = okI and ns.pub(name) or nil
        if type(name) == "string" and #name > 6 and name:sub(1, 6) == "DBM-VP" then
            local okM, flag = pcall(C_AddOns.GetAddOnMetadata, i, "X-DBM-Voice")
            if okM and ns.pub(flag) == "1" then packs[#packs + 1] = name:sub(7) end
        end
    end
    table.sort(packs)
    return packs
end

-- The pack in use, or nil.
function ns.VoiceCurrent(choice)
    local want = choice or ns.db.voice
    if want == "none" then return nil end
    if internal[want] then return want end
    local list = ns.VoicePacks()
    if want ~= "auto" then
        for _, v in ipairs(list) do if v == want then return v end end
        return nil
    end
    for _, pref in ipairs({ "VV", "Rurutia" }) do
        for _, v in ipairs(list) do if v == pref then return v end end
    end
    return list[1]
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
        end
        -- With no usable stop API or handle the old sound may still be
        -- playing. Keep its priority until the ordinary voice gap expires.
        if stopped then lastVoice=nil end
    end
    if removed then render() end
    return removed,stopped
end
function ns.VoiceReset() lastVoice = nil end
function ns.VoicePriority(key, sev) return classOf(key) * 10 + (sev or 2) end
function ns.Tone(key, sev, wide)
    if wide then return "warn" end
    if key == "aesoon" then return "raid" end
    if classOf(key) == 2 then return "aura" end
    if classOf(key) == 3 then return "urgent" end
    return bySev[sev] or "warn"
end

function ns.HasClip(pack, key)
    return ns.ClipPath(pack,key) ~= nil
end

function ns.Voice(key, sev, preview, prio, tone, personal, owner, boss, mech, aura)
    prio = prio or ns.VoicePriority(key, sev)
    local now = GetTime()
    if not preview and lastVoice and now - lastVoice.t < VOICE_GAP and prio <= lastVoice.prio then return "skipped", "gap", "none/none" end
    local res, why, handle
    local vt, bt = "none", "none"
    local function builtin()
        local accepted
        accepted, handle = ns.Sound(sev, tone or ns.Tone(key, sev))
        bt = accepted and "ok" or "failed"
        return accepted
    end
    if key == nil then
        res, why = builtin() and "play" or "failed", "nokey"
    elseif (not personal and ns.db.timerVoice == false) or (personal and ns.db.auraVoice == false) then
        res, why = builtin() and "play" or "failed", "muted"
    else
        local pack = ns.VoiceCurrent()
        local path,_,reason = ns.ClipPath(pack,key,boss,mech,aura)
        if reason=="role" then
            res,why = builtin() and "play" or "failed","role"
        elseif path then
            local ok, played, clip = pcall(PlaySoundFile, path, ns.db.channel)
            if ok and ns.pub(played) then
                handle = ns.pub(clip)
                res, vt = "voice", "ok"
            else
                vt = "refused"
                res, why = builtin() and "voice_fallback" or "failed", "clip"
            end
        elseif pack then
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
        if handle and lastVoice and lastVoice.handle and lastVoice.handle ~= handle and now - lastVoice.t < VOICE_GAP and StopSound then
            pcall(StopSound, lastVoice.handle, 0)
        end
        lastVoice = { t = now, prio = prio, handle = handle, owner = owner }
    end
    return res, why, vt .. "/" .. bt
end

-- Sound at a target cast start. The addon cannot know whether the cast can be interrupted, so only the built-in
-- sound plays. Any value other than "off" counts as "builtin". Returns the action for the output row.
function ns.CastSound()
    if ns.db.castSound == "off" then return "off" end
    return ns.Sound(2) and "play" or "failed"
end

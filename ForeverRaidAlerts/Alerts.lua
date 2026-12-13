local _, ns = ...

-- File data ids that DBM-Core itself hands to PlaySoundFile (see 方案 2.5). 567394 and 876098 are not used:
-- DBM-Core mutes both during encounters (HideBossEmoteFrame2), so they would be silent when both addons run.
ns.sounds = { info = 567458, warn = 567478, danger = 567478, aura = 567458, taunt = 569200 }
local bySev = { "info", "warn", "danger" }
local colors = { { 1, 0.82, 0.2 }, { 1, 0.5, 0.1 }, { 1, 0.15, 0.15 } }

local frame, lines, castLine

-- anchor: the central alert block; castAnchor: the boss cast block, where the cast text line sits above the bar.
function ns.TextInit(anchor, castAnchor)
    frame = anchor
    lines = {}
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
    castLine:SetText(value)
    castLine:Show()
end
function ns.CastTextHide()
    if castLine then castLine:Hide() end
end
function ns.CastTextShown() return castLine and castLine:IsShown() or false end

local function hide(fs, stamp)
    if fs.stamp == stamp then fs:Hide(); fs.msg = nil end
end

function ns.Text(msg, sev)
    if not lines then return end
    -- newest on top, older lines move down
    for i = 3, 2, -1 do
        local a, b = lines[i], lines[i - 1]
        if b.msg then
            a.msg, a.stamp = b.msg, b.stamp
            a:SetText(b.msg); a:SetTextColor(b:GetTextColor()); a:Show()
            local fs, stamp = a, a.stamp
            C_Timer.After(math.max(0.1, 3.5 - (GetTime() - stamp)), function() hide(fs, stamp) end)
        end
    end
    local top = lines[1]
    local c = colors[sev] or colors[2]
    top.msg, top.stamp = msg, GetTime()
    top:SetText(msg); top:SetTextColor(c[1], c[2], c[3]); top:Show()
    local stamp = top.stamp
    C_Timer.After(3.5, function() hide(top, stamp) end)
end

function ns.TextClear()
    if not lines then return end
    for i = 1, 3 do lines[i]:Hide(); lines[i].msg = nil end
end
function ns.TextShown()
    return lines and lines[1].msg
end

function ns.Sound(sev)
    local id = ns.sounds[bySev[sev] or "warn"]
    local ok, played = pcall(PlaySoundFile, id, ns.db.channel)
    local accepted = ok and ns.pub(played) and true or false
    ns.Rec("probe", "sound", id, accepted)
    return accepted
end

-- Voice packs are other addons installed on this machine. Their files are referenced by path only;
-- nothing is copied or shipped with this addon.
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
function ns.VoiceCurrent()
    local want = ns.db.voice
    if want == "none" then return nil end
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

-- Timer sound with a voice clip. The clip plays when timerVoice is on, a voice pack is in use and the pack has the key
-- (Data/VoiceKeys.lua). Anything else, or a refusal by the client, plays the built-in sound of that severity.
-- Returns the action for the output row: "voice", "voice_fallback", "play" or "failed".
-- Minimum gap between voice requests (plan 11.2). A request that comes less than VOICE_GAP seconds after the previous
-- one, with the same or a lower severity, plays nothing (no clip and no built-in sound) and returns "skipped". A higher
-- severity always plays. Only requests that play write the stamp. The stamp is cleared at the start of an encounter,
-- and previews (preview = true) neither read nor write it.
local VOICE_GAP = 2.0
local lastVoice
function ns.VoiceReset() lastVoice = nil end
function ns.Voice(key, sev, preview)
    if not preview then
        local now = GetTime()
        if lastVoice and now - lastVoice.t < VOICE_GAP and sev <= lastVoice.sev then return "skipped" end
        lastVoice = { t = now, sev = sev }
    end
    if key and ns.db.timerVoice ~= false then
        local pack = ns.VoiceCurrent()
        if pack and ns.voiceOK and ns.voiceOK[pack] and ns.voiceOK[pack][key] then
            local ok, played = pcall(PlaySoundFile, "Interface\\AddOns\\DBM-VP" .. pack .. "\\" .. key .. ".ogg", ns.db.channel)
            if ok and ns.pub(played) then return "voice" end
            return ns.Sound(sev) and "voice_fallback" or "failed"
        end
        if pack then return ns.Sound(sev) and "voice_fallback" or "failed" end
    end
    return ns.Sound(sev) and "play" or "failed"
end

-- Sound at a target cast start. The addon cannot know whether the cast can be interrupted, so the
-- "kick" clip plays only when the player chose it. Returns the action for the output row.
function ns.CastSound()
    local mode = ns.db.castSound
    if mode == "off" then return "off" end
    if mode == "kick" then
        local pack = ns.VoiceCurrent()
        if pack then
            local ok, played = pcall(PlaySoundFile, "Interface\\AddOns\\DBM-VP" .. pack .. "\\kickcast.ogg", ns.db.channel)
            if ok and ns.pub(played) then return "voice" end
        end
        return ns.Sound(2) and "voice_fallback" or "failed"
    end
    return ns.Sound(2) and "play" or "failed"
end

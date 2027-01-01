local ADDON, ns = ...

-- Setting functions: what a change in the settings window does besides the window itself. The controls in Options.lua only call
-- these; nothing here touches a widget. ns.X calls are looked up when they run.

-- Range and step of the stepper controls: { low, high, step }.
ns.limits = {
    scale = { 0.6, 2.0, 0.1 },
    barWidth = { 140, 400, 2 }, barHeight = { 18, 40, 2 },
    emphWidth = { 150, 460, 2 }, emphHeight = { 28, 60, 2 },
    emphasize = { 0, 15, 1 },
    lead = { 0, 60, 5 },
}

-- Everything on screen goes: cast display, bars (previews included), large text, unlock samples.
function ns.MasterOff()
    if ns.enc then ns.enc.formAction=nil; ns.enc.screamProof=nil end
    ns.PhaseClock.Clear()
    ns.GroupStop("disabled")
    ns.CancelDelayedVoice()
    if ns.CastEnd then ns.CastEnd("disabled") end
    ns.BarsClear("disabled"); ns.TextClear()
    if ns.unlocked then ns.SetUnlocked(false) end
    if ns.OptionsRefresh then ns.OptionsRefresh() end
end

-- Collect-only mode is the master switch turned off: nothing is shown or played, the recorder keeps running.
function ns.SetCollectOnly(on)
    ns.RecCfg("collect", on and true or false)        -- the same effect on the output as enabled = 0, but written as it was asked for
    local was = ns.db.enabled
    ns.db.enabled = not on
    if on then ns.MasterOff() end
    if not on and not was and ns.enc and ns.enc.boss and ns.TimelineResume then ns.TimelineResume() end     -- 1.3.8
    ns.AuraRefresh("enabled")
    ns.AuraBarRefresh("enabled")
    ns.FrameRefresh(true)
    print(ns.L.title .. ": " .. (on and ns.L.collectOn or ns.L.collectOff))
    if on then print(ns.L.title .. ": " .. ns.L.collectFile) end
end

-- Settings by key. ns.Set returns false for a key it does not know (nothing is written), true otherwise.
local setters = {}

setters.enabled = function(v)
    ns.RecCfg("enabled", v)
    local was = ns.db.enabled
    ns.db.enabled = v
    if not v then ns.MasterOff() end
    if v and not was and ns.enc and ns.enc.boss and ns.TimelineResume then ns.TimelineResume() end     -- 1.3.8
    ns.AuraRefresh("toggle")
    ns.AuraBarRefresh("toggle")
    ns.FrameRefresh(true)
end
setters.role = function(v)
    ns.RecCfg("roleSet", v); ns.db.role = v; ns.AdvicePreview(false); ns.PhaseClock.Refresh(); ns.AuraRefresh("role"); ns.AuraBarRefresh("role")
end
setters.dbmNotice = function(v) ns.db.dbmNotice = v end
for _,key in ipairs({"ringOn","waveOn","waveTones","ringEnd","ringCount"}) do
    setters[key]=function(v)
        ns.db[key]=v
        ns.PhaseClock.Refresh()
    end
end
setters.actionText = function(v) ns.db.actionText = v; ns.TextRefresh() end
setters.snap = function(v) ns.db.snap = v end
setters.emphSeparate = function(v) ns.db.emphSeparate = v; ns.ApplyLayout() end
setters.font = function(v) ns.db.font = v; ns.ApplyStyle() end
setters.texture = function(v) ns.db.texture = v; ns.ApplyStyle() end
setters.barStyle = function(v) ns.db.barStyle = v; ns.ApplyStyle() end
setters.barWidth = function(v) ns.db.barWidth = v; ns.ApplyLayout() end
for _,field in ipairs({"emphWidth","barHeight","emphHeight"}) do
    setters[field]=function(v) ns.db[field]=v; ns.ApplyLayout() end
end
setters.emphStyle=function(v) ns.db.emphStyle=v; ns.ApplyStyle() end
setters.emphTexture=function(v) ns.db.emphTexture=v; ns.ApplyStyle() end
setters.emphasize = function(v) ns.db.emphasize = v; ns.ApplyLayout() end
setters.lead = function(v) ns.RecCfg("lead", v); ns.db.lead = v end
setters.channel = function(v) ns.RecCfg("channel", v); ns.db.channel = v; ns.AuraRefresh("channel") end
setters.voice = function(v)
    v = ns.NormalizeVoice(v)
    ns.db.voice = v
    if ns.Recording() then ns.RecCfg("voice", v, ns.VoiceCurrent() or 0) end    -- the pack in use after the change
    ns.AuraRefresh("voice")
end
setters.auraVoice = function(v) ns.db.auraVoice = v; ns.AuraRefresh("auravoice") end
setters.timerVoice = function(v) ns.RecCfg("timerVoice", v); ns.db.timerVoice = v end
setters.castSound = function(v) ns.db.castSound = v end
setters.perfEnabled = ns.PerfToggle
setters.targetProbe = function(v) ns.db.targetProbe = v end     -- 1.5.0: read when an encounter starts and at every probe tick
-- 1.5.1: research capture. Turning it off during an encounter writes the frame in memory and stops the capture of that encounter for good.
setters.xcap = function(v)
    ns.db.xcap = v
    if v == false and ns.CaptureOff then ns.CaptureOff() end
end
setters.castText = function(v)
    ns.db.castText = v
    if not v then ns.CastTextHide() end
end

function ns.Set(key, v)
    local f = setters[key]
    if not f then return false end
    if key=="timerVoice" or key=="voice" or key=="role" or key=="channel" then ns.InvalidateAddVoice(); ns.InvalidateWaveVoice() end
    f(v)
    if ns.Recording() then ns.Checked("configError","status",ns.MonitorSettings) end
    return true
end

-- Enter edit mode first. Cancel then restores both original anchors, including layout flags.
function ns.AlignPhaseTimers()
    local db=ns.db
    if not db.joint or not db.castSolid or not db.enabled or ns.LayoutLocked() or ns.unlocked then return false end
    if not ns.SetUnlocked(true) then return false end
    local base=db.anchors.cast
    local home=ns.DefaultAnchor("cast")
    for _,key in ipairs({"wave","ring"}) do
        local a=ns.DefaultAnchor(key)
        a.x=base.x+(a.x-home.x)*base.scale
        a.y=base.y+(a.y-home.y)*base.scale
        a.scale=base.scale
        db.anchors[key]=a
    end
    ns.ApplyLayout()
    ns.OptionsRefresh()
    return true
end

function ns.SetAnchorScale(name, v)
    if (name=="aura" or name=="cotank" or name=="advice" or name=="raidlist") and ns.LayoutLocked() then
        ns.OptionsRefresh()
        return false
    end
    ns.db.anchors[name].scale = v; ns.ApplyLayout()
end

local resizing
function ns.SetJointOption(k,v)
    if ns.LayoutLocked() then
        if ns.OptionsRefresh then ns.OptionsRefresh() end
        return false
    end
    if k=="joint" then
        if ns.CancelFramePreview then ns.CancelFramePreview() end
        if ns.unlocked then ns.SetUnlocked(false) end
        ns.JointPreset(v)
    else ns.db[k]=v end
    if k=="joint" or k=="castSolid" then ns.CastTextHide() end
    ns.ApplyLayout();ns.ApplyStyle()
    if k=="joint" then ns.FrameRefresh(true) end
    ns.AuraBarRefresh("profile")
    if ns.OptionsRefresh then ns.OptionsRefresh() end
    return true
end
function ns.SetFrameOption(k,v)
    if k=="reset" and ns.LayoutLocked() then
        if ns.OptionsRefresh then ns.OptionsRefresh() end
        print(ns.L.title..": "..ns.L.rl_waiting)
        return false
    end
    if k=="reset" then ns.db.bossFrames=ns.copy(ns.defaults.bossFrames);ns.FrameDefaults(ns.db.bossFrames)
    else ns.db.bossFrames[k]=v end
    if type(v)=="number" then
        if not resizing then
            resizing=true
            C_Timer.After(0.12,function() resizing=nil; ns.FrameRefresh(true) end)
        end
    else ns.FrameRefresh(true) end
end

function ns.SetRaidList(key,value)
    -- Rebinding native ranges is an out-of-combat operation. Keep both
    -- the saved value and the slider on the currently bound threshold.
    if (key=="raidWellMin" or key=="raidGap" or key=="reset")
        and ns.LayoutLocked() then
        ns.OptionsRefresh()
        return false
    end
    if key=="reset" then
        local d=ns.defaults
        ns.db.raidList,ns.db.raidCandidates,ns.db.raidGap=d.raidList,d.raidCandidates,d.raidGap
        ns.db.raidWellSelf,ns.db.raidWellMin=d.raidWellSelf,d.raidWellMin
        ns.ResetAnchor("raidlist")
    elseif key=="raidList" or key=="raidCandidates" or key=="raidGap" or key=="raidWellSelf" or key=="raidWellMin" then
        ns.db[key]=value
        ns.CheckListSettings(ns.db)
    end
    ns.RaidListRefresh("settings")
    ns.OptionsRefresh()
end

function ns.SetAuraBar(key, v)
    ns.db.auraBar[key] = v
    if key == "enemy" then ns.FrameRefresh(true) end
    ns.AuraBarRefresh("toggle")
end

function ns.SetAura(k, v)
    if v then ns.db.aura[k] = nil else ns.db.aura[k] = false end
    ns.AuraRefresh("toggle")
end

function ns.SetTrial(key, v)
    local was=ns.TrialOn(key)
    ns.RecCfg("trial:" .. key, v and true or false)
    ns.db.trial[key] = v and true or false
    if v and not was and (key=="recast" or key=="reraid") then ns.RecogTrialOn(key) end
    if key == "targetAid" then ns.AdvicePreview(false);ns.AuraBarRefresh("targetAid");ns.Checked("configError","status",ns.MonitorSettings) end
    if key == "dgaura" then ns.AuraRefresh("trial") end
    if key == "recast" and not v then ns.CancelDelayedVoice(nil,key); ns.PhaseClock.Clear() end
    if key == "pattern" and not v and ns.TimelineCancelEvents then ns.TimelineCancelEvents() end
    if (key == "recast" or key == "reraid") and not v and ns.RecogTrialOff then ns.RecogTrialOff(key) end     -- 1.6.0: what it took over is voided
    if ns.CastEnd and not v then
        if key == "dgcast" then ns.CastEnd("switched_off", "dungeon")
        elseif key == "raidcast" then ns.CastEnd("switched_off", "raid") end
    end
end

-- One switch (channel) of a mechanism row; b is the encounter, m the mechanism, nil b does nothing.
function ns.SetMechSwitch(b, m, chan, v)
    if not b then return end
    ns.SetMech(b, m, chan, v)
    ns.PhaseClock.Refresh()
    for _, other in pairs(ns.bosses) do
        if other.shared == b.id then ns.SetMech(other, m, chan, v) end
    end
    local active = ns.enc and ns.enc.boss
    if not active or (active ~= b and active.shared ~= b.id) then return end
    if ns.enc.targets then ns.Try("target-switch", nil, ns.TargetClear) end
    if chan == "bar" and not v then
        if ns.BarStop(m.key, "switched_off") then ns.Out(m.key, 0, "bar", "cancel", "-", "switched_off") end
        if ns.BarsStopPrefix("cast:" .. m.key .. ":", "switched_off") > 0 then ns.Out(m.key, 0, "bar", "cancel", "-", "switched_off") end
    elseif chan == "bar" and v and not active.dungeon then
        ns.TimelineResume(m.key)
    end
end

-- Appearance page: back to the defaults.
function ns.ResetLook()
    local d = ns.defaults
    ns.RecCfg("lead", d.lead)           -- the only setting of this page that the recording lists
    for name, a in pairs(d.anchors) do ns.db.anchors[name] = ns.copy(a) end
    for _, k in ipairs({ "barWidth", "barHeight", "emphWidth", "emphHeight", "emphStyle", "emphTexture", "ringOn", "waveOn", "waveTones", "ringEnd", "ringCount", "emphSeparate", "actionText", "snap", "font", "texture", "barStyle", "emphasize", "lead" }) do
        ns.db[k] = d[k]
    end
    for _,k in ipairs({"personalMode","personalExtra","personalBridge","entryFlash","castSolid","personalSize","personalGap","personalRed"}) do ns.db[k]=d[k] end
    if ns.db.joint then ns.JointPreset(true) end
    ns.db.raidList,ns.db.raidCandidates,ns.db.raidGap=d.raidList,d.raidCandidates,d.raidGap
    ns.db.raidWellSelf,ns.db.raidWellMin=d.raidWellSelf,d.raidWellMin
    ns.db.auraBar = ns.copy(d.auraBar)     -- a nested table, so the loop above does not cover it
    ns.PhaseClock.Clear(); ns.TextRefresh(); ns.ApplyLayout(); ns.ApplyStyle(); ns.AuraBarRefresh("reset"); ns.FrameRefresh(true); ns.OptionsRefresh()
end

-- Plays the voice key as a preview and returns the text for the result line.
function ns.Audition(key)
    if not ns.db.enabled then      -- collect-only mode plays nothing
        print(ns.L.title .. ": " .. ns.L.collectBlocked)
        return ns.L.collectBlocked
    end
    if ns.VoiceRule[key] and ns.VoiceRule[key].mechOnly then return ns.L.audRes_silent end
    local res, why, trace = ns.Voice(key, 2, true)
    return (ns.ClipLabel(key)) .. ns.L.auditionSep .. ns.AuditionResult(res, why, trace)
end

-- Previews never change the switches. The game handles personal sounds separately from timers.
local function sampleName(key, tone,b,m,a)
    if key and ns.ClipPath(ns.VoiceCurrent(),key,b,m,a) then return ns.ClipLabel(key,b,m,a) end
    return ns.L.tones[tone] or ns.L.st_nosound
end

-- A tone-only forecast has no spoken sample. Mixed rows preview the action and identify the earlier tone.
local function sampleVoice(m,b)
    -- Match the encounter's role filter without writing a role event during a preview.
    local role = m.role and ns.Role()
    if role and role ~= "NONE" and not m.role[role] then return { silent = true } end
    -- Keep the spoken preview when a confirmed cast has its own action.
    local rule=b and b.observe
    if m.forecastTone and not (rule and rule.key==m.key and rule.confirmAction) then
        return ns.SelectVoice(m,0,0)
    end
    local sel = ns.SelectVoice(m)
    if m.caution == 0 and not m.onSignal then sel.key, sel.tone = nil, "info" end
    return sel
end

function ns.MechSample(m,b)
    local sel = sampleVoice(m,b)
    if sel.silent then return ns.LT(m.audience) or ns.L.audRes_silent end
    local voice = ns.db.timerVoice ~= false
    local label = ns.L.sample:format(sampleName(voice and sel.key, sel.tone or ns.Tone(sel.key,m.sev or 2,false,b,m),b,m))
    if m.caution and not sel.tone then label = label .. ns.L.earlyTone end
    if m.liveVoice then
        label = label .. ns.L.recognisedSample:format(sampleName(voice and m.liveVoice, ns.Tone(m.liveVoice,m.sev or 2,false,b,m),b,m))
    end
    return label
end

function ns.PersonalSample(a, play)
    if play and not ns.db.enabled then return ns.L.collectBlocked end
    local tone = ns.Tone(a.voice,2,false,nil,nil,a)
    local key = ns.db.auraVoice ~= false and ns.AuraMode(a) ~= "builtin" and a.voice or nil
    if play then
        local result = ns.Voice(key, 2, true, nil, tone, true, nil,nil,nil,a)
        if result == "failed" then return ns.L.sampleFail end
        if result ~= "voice" then key = nil end
    end
    local label = (a.trig == 2 and ns.L.personalRemoved or ns.L.personal):format(sampleName(key,tone,nil,nil,a))
    if not play then return label end
    local off = ns.db.aura[ns.AuraKey(a)] == false or (a.trial and not ns.TrialOn("dgaura"))
    return (off and ns.L.sampleOff or ns.L.sampleOnly) .. ns.L.auditionSep .. label
end

-- 1.5.0: audition of one mechanism row (b the encounter, m the mechanism). Same preview path as ns.Audition (the gap state of real
-- alerts is neither read nor written) with the voice key and severity of the row. A row whose sound switch is off is auditioned
-- as well and the text says so; nothing is changed in any setting. Returns the text for the result line.
function ns.AuditionMech(b, m)
    if not ns.db.enabled then      -- collect-only mode plays nothing
        print(ns.L.title .. ": " .. ns.L.collectBlocked)
        return ns.L.collectBlocked
    end
    local sel = sampleVoice(m,b)
    if sel.silent then return ns.SpellName(m) .. ns.L.auditionSep .. (ns.LT(m.audience) or ns.L.audRes_silent) end      -- silent in an encounter, silent here
    local res, why, trace = ns.Voice(sel.key, m.sev or 2, true, nil, sel.tone,nil,nil,b,m)
    local result = ns.AuditionResult(res, why, trace)
    if res ~= "failed" then
        local name = res == "voice" and ns.ClipLabel(sel.key,b,m) or ns.L.tones[sel.tone or ns.Tone(sel.key,m.sev or 2,false,b,m)]
        result = ns.L.sample:format(name) .. ns.L.auditionSep .. result
    end
    local text = ns.SpellName(m) .. ns.L.auditionSep .. result
    if b and not ns.MechOn(b, m, "sound") then text = ns.L.audRes_off .. ns.L.auditionSep .. text end
    return text
end

function ns.VoiceChoices()
    local list = {}
    for _, v in ipairs(ns.internalVoices) do list[#list + 1] = v end
    list[#list+1]="none"
    return list
end

-- Voice keys of the audition selector.
function ns.AuditionKeys()
    local list = {}
    for k, rule in pairs(ns.VoiceRule) do if not rule.mechOnly then list[#list + 1] = k end end
    table.sort(list)
    return list
end

-- Mechanism rows of one encounter: each mechanism followed by its followers, then the spells.
local parentOf = {}
function ns.MechList(b)
    local list = {}
    for _, m in ipairs(b.mechs or {}) do
        list[#list + 1] = m
        for _, f in ipairs(m.follow or {}) do list[#list + 1] = f; parentOf[f] = m end
    end
    for _, m in ipairs(b.spells or {}) do list[#list + 1] = m end
    return list
end

-- 1.6.0: the mechanisms a recognition rule re-plans (boss.recog.drives lists their keys), found once from the data. The cover line
-- of such a mechanism says so; the trial switches decide whether it happens in a fight.
local drivenSet
local function recogCover(m)
    if not drivenSet then
        drivenSet = {}
        for _, b in pairs(ns.bosses) do
            local d = b.recog and b.recog.drives
            for _, key in ipairs(d or {}) do
                local dm = b.byKey and b.byKey[key]
                if dm then drivenSet[dm] = true end
            end
        end
    end
    return drivenSet[m] and ns.L.coverRecog or ""
end

-- Grey line under a mechanism row: how far the data covers the fight (generated from the data).
function ns.CoverText(m)
    if m.stage then return ns.L.phaseMarker end
    local parent = parentOf[m]
    if parent then return ns.L.coverFollow:format(ns.SpellName(parent)) end
    if m.kind == "list" then
        if m.repeatEvery then return ns.L.coverCycle end
        if m.loop and ns.LoopCheck(m) then
            local full = ns.ListTimes(m)
            local last = full[#full]
            return ns.L.coverLoop:format(#(m.times or {}), math.floor((last[2] or last[1]) + 0.5)) .. recogCover(m)
        end
        if #(m.times or {}) == 0 then return ns.L.coverRecogOnly end      -- 1.6.4: nothing before a recognition plans it
        return ns.L.coverList:format(#(m.times or {})) .. recogCover(m)
    end
    if m.kind == "cycle" then return ns.L.coverCycle .. recogCover(m) end
    if m.kind == "event" then return ns.L.coverEvent end
    if m.kind == "live" then return ns.L.coverLive end      -- 1.6.0: never predicted, shown when recognised
    if m.on then return ns.L.coverSpell end         -- dungeon spell entries
    return ""
end

-- Generated from the active catalog. Keep stable menu keys and localized titles.
ns.raidMenu = { {2981,"hyjal","zoneHyjal"}, {3052,"deeps","zoneDeeps"}, {249,"onyxia","zoneOnyxia"} }

function ns.BossGroups()
    local g, byMap = {listed={}, dungeon={}}, {}
    for _, zone in ipairs(ns.raidMenu) do
        local ids = {}
        g[zone[2]], byMap[zone[1]] = ids, ids
    end
    for id, b in pairs(ns.bosses) do
        if not b.hidden and not b.shared then
            g.listed[id] = b
            -- Only unregistered test/legacy entries can reach the fallback.
            local ids = b.dungeon and g.dungeon or byMap[b.map] or g.hyjal
            ids[#ids + 1] = id
        end
    end
    for _, ids in pairs(byMap) do table.sort(ids) end
    table.sort(g.dungeon)
    return g
end

-- Which encounter is selected when the window opens; g is the result of ns.BossGroups.
function ns.PickBoss(g)
    local e = ns.enc and ns.enc.boss
    if e and g.listed[e.id] then return e.id end
    local saved = ns.db.ui.boss
    if saved and g.listed[saved] then return saved end
    if g.hyjal[1] then return g.hyjal[1] end
    for _, zone in ipairs(ns.raidMenu) do
        local ids = g[zone[2]]
        if ids and ids[1] then return ids[1] end
    end
    return g.dungeon[1]
end

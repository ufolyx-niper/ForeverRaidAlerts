local _, ns = ...

local st   -- per-mechanism state for the current session

local function name(m)
    return ns.SpellName(m)
end

-- Keep the forecast marker independent of the optional response.
local function title(m, predicted)
    return (predicted and "~" or "") .. name(m)
end

-- 1.6.4: the voice key of a mechanism for the player's role. A mechanism with a say table uses say[role], else say.ALL, else no
-- key at all; an unknown role (NONE) uses say.ALL only. A mechanism without say uses m.voice as before. The second value says
-- whether the mechanism has a say table: with it a nil key means "silent for this role" (no sound of any kind), without it a
-- nil key keeps the old behaviour (the built-in sound, reason "nokey").
local function roleKey(m)
    local say = m.say
    local role = m.actionClass and ns.ActionRole(m)
    if m.actionClass and not role then return nil, true end
    if m.kick and m.on == "START" then return "kickcast", false end
    if say == nil then return m.voice, false end
    role = role or ns.Role()
    local k
    if role ~= "NONE" then k = say[role] end
    if k == nil then k = say.ALL end
    return k, true
end

-- The voice key a prediction with range [e, l] uses (plan 3.1): the original key of the player's role, the replacement for a wide
-- range, or nil with noSentence = true when the key has no sentence for a wide range. A live confirmation (e == nil) uses the
-- original key. Returns key, noSentence, raw (the role's key before any replacement) and silent (say table without a key for the role).
local function prepare(m, e, l)
    return m.caution and e and l and l - e >= m.caution - 1e-6 and (not m.prepareRole or ns.ActionRole(m) == m.prepareRole)
end
local function selectKey(m, e, l)
    if e and m.castOnly then return nil,false,nil,true end
    local raw, hasSay = roleKey(m)
    local key = raw
    if e and key and m.forecastTone==key then return nil,true,raw,false end
    if key and prepare(m, e, l) then return nil, true, raw, false end
    if key and e and (l - e) > ns.VOICE_WIDE + 1e-6 then
        local rule = ns.VoiceRule[key]
        if rule and rule.wide == false then return nil, true, raw, false end
        if rule and rule.wide then return rule.wide, false, raw, false end
    end
    return key, false, raw, hasSay and raw == nil
end

-- The same selection for the tests and the settings window: { raw, key, noSentence, silent }.
function ns.SelectVoice(m, e, l)
    local key, noSentence, raw, silent = selectKey(m, e, l)
    return { raw = raw, key = key, noSentence = noSentence, silent = silent }
end

-- Sound of a mechanism, one function for the three places that play it (plan 3.2).
-- e, l: planned range of a prediction (nil for a live confirmation, which always uses the original key).
-- Returns the output word, the reason no sentence played (see ns.Voice; "nokey", "muted" and "wide" are decided here, "silent" when the
-- role has no key in the say table: nothing is requested, no gap stamp is written), the key that was selected (nil: none), whether a
-- wide range took the sentence away and the key of the role before that.
local function emitSound(boss, m, round, basis, e, l)
    local key, noSentence, raw, silent = selectKey(m, e, l)
    local rng = e and string.format("%.1f-%.1f", e, l) or nil
    if silent then
        ns.Out(m.key, round, "sound", "silent", basis, rng)
        ns.Rec("snd", m.key, round, basis, "-", "silent", "silent", "none/none")
        return "silent", "silent", nil, false, nil
    end
    local wide = e and l - e > ns.VOICE_WIDE + 1e-6
    local early = prepare(m, e, l)
    local rule = boss.observe
    local action = rule and rule.confirmAction and rule.key==m.key and st[m.key]
    local priority = early and 0 or m.voicePriority
    if action and not e and key then
        -- Merge by the accepted logical key, even when the live recording differs.
        if action.warnedKey==key and ns.Now()-action.warnedAt < 2 then
            ns.Out(m.key,round,"sound","skipped",basis,"sameRound")
            ns.Rec("snd",m.key,round,basis,key,"skipped","sameRound","none/none")
            return "skipped","sameRound",key,false,raw
        end
        priority=ns.VoicePriority(m.forecastTone or key,m.sev or 2)
    end
    local channel = action and not e and "confirmed" or nil
    local res, why, trace = ns.Voice(key, m.sev or 2, false, priority, ns.Tone(key,m.sev or 2,wide,boss,m,nil,early), false, e and st[m.key] or nil, boss, m, nil, channel)
    if action and e and res=="voice" then
        action.warnedKey,action.warnedAt=key,ns.Now()
    end
    if early then why = res == "play" and "prepare" or why
    elseif raw == nil then why = "nokey"
    elseif ns.db.timerVoice == false or ns.db.voice == "none" then why = "muted"
    elseif noSentence then why = "wide" end
    ns.Out(m.key, round, "sound", res, basis, rng)
    -- 1.3.7: what the request did, right after its output row (key and round as in the row, then the basis, the selected voice
    -- key, the result, the final reason and "<voice attempt>/<built-in attempt>"). Not written by the two paths that play a sound
    -- without this function (id recognition, raid cast display), which are outside what the recording can replay.
    ns.Rec("snd", m.key, round, basis, key, res, why, trace)
    return res, why, key, noSentence, raw
end

-- Does the player still need the large text after this sound? (plan 4.2 table)
local function needsText(res, why)
    if why == "nokey" or why == "muted" or why == "silent" then return false end
    if why == "wide" then return true end
    if res == "voice" then return false end
    if res == "play" then return why == "nopack" or why == "role" end
    return true       -- skipped (gap), failed, voice_fallback (clip)
end

-- A shared line can still have distinct voice cues (e.g. a warning followed by a defensive order).
local function textKey(m)
    local key = m.textSlot or m.merge
    return key and st[key] and key or m.key
end

-- Sound plus the large-text fallback. shown: the large text was already shown for this alert.
-- "blocked" is a completed attempt, not an on-screen confirmation. It
-- prevents retrying the very same rejected line as a sound fallback.
local function showText(m, round, basis, msg, slot, action, rng, owner)
    -- Replanned windows can also have basis "recog". Only a live entry has no range.
    local id = m.onCue
    if rng then id = m.preCue end
    if type(id)=="table" then id=id[ns.ActionRole(m)] or id.ALL end
    local cue=m.formCue and ns.db.actionText and ns.LT(m.formCue) or nil
    if id and ns.db.actionText then
        cue=ns.ResponseText(id)
        ns.Monitor("textEvent",cue and "request" or "missing")
    end
    local visible,seq=ns.Text(msg, m.sev or 2, slot, rng and st[m.key] or owner, not m.noAlertIcon and m.spell or nil, cue)
    if visible==false then
        ns.Out(m.key, round, "text", "skipped", basis, "priority")
        return "blocked"
    end
    local notice=rng and st[m.key].endNotice
    if notice and basis=="clock" and notice.round==round and notice.gen==st[m.key].gen then
        notice.seq=seq
    end
    if rng and m.merge==m.key then st[m.key].forecastTextAt=ns.Now() end
    if m.off and m.oncePerRound then st[m.key].shownRound=round end
    ns.Out(m.key, round, "text", action, basis, rng)
    return true
end

local function withdraw(key)
    local state=st[key]
    if not state then return end
    local removed,stopped=ns.WithdrawForecast(state)
    if removed or stopped then ns.Rec("rule","withdraw",key,removed and 1 or 0,stopped and 1 or 0) end
    return removed,stopped
end

local function soundAndFallback(boss, m, round, basis, e, l, shown, owner, receipt)
    -- Only explicitly paired forecast/live rows share a stamp. A rejected or skipped request cannot mute its partner.
    local own = m.oncePerRound and st[m.key]
    if own and own.heardRound == round then
        ns.Out(m.key,round,"sound","skipped",basis,"sameRound")
        ns.Rec("snd",m.key,round,basis,"-","skipped","sameRound","none/none")
        return
    end
    local pair = m.merge and st[m.merge]
    if pair and pair.played and (ns.Now() - pair.played <= 5 or
        (not e and pair.forecastUntil and ns.Now() <= pair.forecastUntil)) then
        ns.Out(m.key, round, "sound", "skipped", basis, "paired")
        ns.Rec("snd", m.key, round, basis, "-", "skipped", "paired", "none/none")
        return
    end
    local res, why, _, _, raw = emitSound(boss, m, round, basis, e, l)
    if receipt then receipt.sound=res=="play" or res=="voice" or res=="voice_fallback" end
    if own and (res=="voice" or res=="play" or res=="voice_fallback") then own.heardRound=round end
    if pair and (res == "voice" or res == "play" or res == "voice_fallback") then
        pair.played = ns.Now()
        -- One forecast can cover a confirmation arriving after its window but within the cast.
        pair.forecastUntil = l and m.confirmDelay and l + m.confirmDelay or nil
    end
    if shown or raw == nil or not needsText(res, why) then return end
    if ns.db.mech[boss.id .. ":" .. m.key .. ":text"] == false then return end
    local msg=title(m,e)
    local visible=showText(m,round,basis,msg,textKey(m),"fallback",e and string.format("%.1f-%.1f",e,l) or nil,owner)
    if receipt then receipt.text=visible==true end
    return visible
end

-- Range of round n for a cycle mechanism, in seconds since pull.
local function range(m, s, n)
    if s.nextCycle and s.nextCycle.n==n then return s.nextCycle.e,s.nextCycle.l end
    if s.anchor and n > s.anchor.n then
        local k = n - s.anchor.n
        return s.anchor.t + m.gap[1] * k, s.anchor.t + m.gap[2] * k
    end
    return m.first[1] + m.gap[1] * (n - 1), m.first[2] + m.gap[2] * (n - 1)
end
ns.CycleRange = function(m, n, anchor) return range(m, { anchor = anchor }, n) end

local function tooWide(m, e, l)
    return (l - e) > m.gap[1] * 0.5 + 1e-6
end

-- e, l: the planned range this alert belongs to; written on the row so text and sound can be checked
-- without a bar. A sound row says "play" only when the client accepted the request.
-- 1.6.5: a planned window can carry a stable round id (see TimelinePlan). The three channels of a window are reported to the recognition
-- (ns.RecogMark) when they are due, so that a later re-plan of the same round (same id) can leave the large text and the voice out.
-- mark = { id, quiet = { bar, text, sound } }; nil for everything planned without an id (the behaviour of 1.6.4).
local function report(boss, m, mark, channel)
    if mark and mark.id and ns.RecogMark then ns.Checked("recogError","mark",ns.RecogMark, boss, m.key, mark.id, channel) end
end

local deferWave
local function present(boss, m, round, basis, e, l, mark)
    -- Phase-only guesses must never turn into timed calls, even after a re-plan.
    -- Keep the range as evidence, without claiming a visible or audible alert.
    if m.stage=="marker" then
        ns.Rec("rule",m.key,"health",round,basis,string.format("%.1f-%.1f",e,l))
        return
    end
    if boss.observe and boss.observe.key==m.key then
        local s=st[m.key]
        s.lastCue=ns.Now()
        if boss.observe.endMatch then
            s.endNotice=basis=="clock" and e and l and {gen=s.gen,round=round,e=e,l=l} or nil
        end
    end
    local quiet = mark and mark.quiet
    report(boss, m, mark, "text"); report(boss, m, mark, "sound")
    if not ns.db.enabled or not ns.RoleOK(m) then return end
    local form=ns.enc and ns.enc.formAction
    if e and form and form.mech==m and form.round==round and form.hint
        and ns.Now()<form.expires and ns.TrialOn("recast") then
        local h,role=form.hint,ns.Role()
        local voice=role=="TANK" and h.tank or h.voice
        -- A per-alert view also reaches the sound fallback. Leave the bar and future rounds alone.
        m=setmetatable({zh=h.zh,en=h.en,ownName=true,voice=voice or m.voice,
            formCue=h.action and (form.act[role] or form.act.ALL)}, {__index=m})
    end
    local rng = e and string.format("%.1f-%.1f", e, l) or nil
    -- A re-anchored follower keeps its parent's round. The corrected bar
    -- is independent of the text and of any previously accepted sound.
    local shown = m.off and m.oncePerRound and st[m.key].shownRound==round or false
    local pair = (m.merge or m.textSlot or m.onSignal) and st[textKey(m)]
    if pair and pair.confirmed and ns.Now() - pair.confirmed <= 5 then shown = true end
    if quiet and quiet.text then shown = true end          -- the large text of this round was shown before: no text now, and none as a fallback of the voice
    if not shown and ns.MechOn(boss, m, "text") then
        local txt = title(m,rng)
        shown=showText(m,round,basis,txt,textKey(m),"show",rng)
        if mark and mark.receipt then mark.receipt.text=shown==true end
    end
    if not (quiet and quiet.sound) and ns.MechOn(boss, m, "sound") then
        if m.kind=="cycle" and e and boss.addWait and boss.addWait.key==m.key
            and deferWave(boss,m,round,basis,e,l,shown) then return end
        soundAndFallback(boss, m, round, basis, e, l, shown, nil, mark and mark.receipt)
    end
end

-- Presentation failure affects only this occurrence, not the schedule or its followers.
local function alert(boss, m, ...)
    ns.Try("alert", m.key, present, boss, m, ...)
end

-- The bar of one planned range, from an item of the pending list of its mechanism (see bar). One place for the first display
-- and for the resume after the master switch came back on, so both write the same row.
-- Timers due in one frame can run in either order. Only the owner
-- of the displayed window can expire it, even if the frame is reused.
local function reserveNote(key,why)
    pcall(ns.Monitor,key.."ReserveEvent",why)
end

local function expire(m, it)
    if it.reserve and not it.ended then reserveNote(m.key,"elapsed") end
    it.ended = true
    if ns.BarStop(m.key, "elapsed", it) then ns.Out(m.key, it.round, "bar", "end", it.basis) end
end

local function discardReserve(s,key,why)
    if not s.reserve then return end
    s.reserve=nil
    for _,it in ipairs(s.pending or {}) do
        if it.reserve and not it.ended then
            it.ended=true
            reserveNote(key,why)
            if ns.BarStop(key,"recog",it) then ns.Out(key,it.round,"bar","cancel","recog","recog") end
        end
    end
end

local function startBar(m, it)
    local s = st[m.key]
    if it.ended or (s.latest and s.latest.gen == it.gen and s.latest.round > it.round) then return end
    local active = ns.BarActive(m.key)
    if active and active.owner and active.owner ~= it then expire(m, active.owner) end
    s.latest = it
    if it.reserve then reserveNote(m.key,"request") end
    ns.BarStart({ id = m.key, owner = it, waitMech = m.waitCue and m, windowCountdown = m.windowCountdown and it.l > it.e, label = it.barLabel or name(m), spell = m.spell, e = ns.enc.t0 + it.e, l = ns.enc.t0 + it.l, sev = m.sev or 2, emphasize = m.emphasize })
    ns.Out(m.key, it.round, "bar", "start", it.basis, string.format("%.1f-%.1f", it.e, it.l))
end

-- Pending list of a mechanism: every bar that was planned with the current gen. Items of an older gen are dropped here, and so
-- are shown items whose range is over.
local function addPending(s, it)
    local keep, now = {}, ns.Now()
    for _, o in ipairs(s.pending or {}) do
        if o.gen == s.gen and not (o.fired and o.l <= now) then keep[#keep + 1] = o end
    end
    keep[#keep + 1] = it
    s.pending = keep
end

-- Shows a bar for [e, l] (seconds since pull) from `from` (seconds since pull) on.
-- The plan is kept in s.pending whatever the master switch says: `at` is the display time used for the schedule, and `fired`
-- is set when the scheduled call ran (shown or not), which is what ns.TimelineResume goes by.
-- 1.6.4: how many seconds before its range a bar may appear. The player's setting 0 means no limit, so the mechanism's own `lead`
-- (if any) applies; two positive values give the smaller. With no `lead` on the mechanism the setting alone decides, as before.
local function advance(m,round)
    if m.warnRound and m.warnRound~=round then return 0 end
    return m.warnBefore or 0
end

function ns.EffectiveLead(m)
    local user = ns.db.lead or 0
    local own = m.lead
    if type(own) ~= "number" or own <= 0 then return user end
    if user <= 0 then return own end
    return math.min(user, own)
end

-- A partially scheduled key must not leave a bar or any pending callbacks behind.
local function attempt(m, fn, ...)
    if ns.Try("schedule", m.key, fn, ...) then return end
    st[m.key] = nil
    ns.Try("bar-stop", m.key, ns.BarStop, m.key, "fault")
end

local function bar(boss, m, round, from, e, l, basis, mark)
    local s = st[m.key]
    local gen = s.gen
    local lead = ns.EffectiveLead(m)
    local at = from
    if lead > 0 and e - lead > from then at = e - lead end
    local it = { round = round, at = at, e = e, l = l, basis = basis, gen = gen, fired = false, barLabel = mark and mark.barLabel, barOnly = mark and mark.barOnly }
    it.reserve=mark and mark.reserve
    addPending(s, it)
    local function show()
        if it.reserve and (it.ended or ns.Now()>=l) then return end
        if st[m.key] ~= s or s.gen ~= gen then return end
        it.fired = not (mark and mark.quiet and mark.quiet.bar)
        report(boss, m, mark, "bar")
        if mark and mark.quiet and mark.quiet.bar then return end
        -- switches are read when the bar is due, so turning something off mid-fight holds
        if not ns.db.enabled or not ns.RoleOK(m, true) or not ns.MechOn(boss, m, "bar") then return end
        startBar(m, it)
    end
    local now = ns.Now()
    if at <= now then ns.Try("bar", m.key, show) else ns.After(at - now, show, m.key) end
    return it
end

-- The master switch came back on in the middle of a fight: every planned bar that is due, still running and not on screen is
-- shown again with its original range. Large texts and sounds that are past are not repeated, and a bar that is not due yet is
-- left to its own scheduled call. Per key only the item with the earliest e (list mechanisms can have several).
function ns.TimelineResume(onlyKey)
    if ns.enc and ns.enc.reservePaused and ns.db.enabled then
        ns.enc.reserveSince,ns.enc.reservePaused=ns.Now(),nil
    end
    local boss = ns.enc and ns.enc.boss
    if not st or not boss then return end
    local now = ns.Now()
    local function resumeOf(m)
        if onlyKey and onlyKey ~= m.key then return end
        local s = st[m.key]
        if not s or not s.pending or ns.BarActive(m.key) then return end
        local best
        for _, it in ipairs(s.pending) do
            if it.gen == s.gen and it.fired and not it.ended and now < it.l and (not best or it.e < best.e) then best = it end
        end
        if not best then return end
        if not ns.db.enabled or not ns.RoleOK(m, true) or not ns.MechOn(boss, m, "bar") then return end
        startBar(m, best)
    end
    for _, m in ipairs(boss.mechs or {}) do
        ns.Try("resume", m.key, resumeOf, m)
        for _, f in ipairs(m.follow or {}) do ns.Try("resume", f.key, resumeOf, f) end
    end
end

local function later(m, at, fn)
    local s = st[m.key]
    local gen = s.gen
    local now = ns.Now()
    ns.After(at - now, function()
        if st[m.key] == s and s.gen == gen then fn() end
    end, m.key)
end

-- Like addDecision, inspect real pending items, including merged abilities.
-- An already-due request in the same frame can still run before the next tick.
local function waveConflict(boss,m,untilTime)
    local now=ns.Now()
    for _,other in pairs(boss.byKey) do
        local s=st[other.key]
        if other~=m and s and s.pending and ns.RoleOK(other) and ns.MechOn(boss,other,"sound") then
            for _,it in ipairs(s.pending) do
                local due=it.e-advance(other,it.round)
                if it.gen==s.gen and not it.retired and not it.ended and not it.barOnly
                    and (it.clockCue or it.audible or other.kind=="cycle" or other.off)
                    and due>=now-.15 and due<=untilTime then
                    local _,_,_,silent=selectKey(other,it.e,it.l)
                    if not silent then return true end
                end
            end
        end
    end
end

deferWave=function(boss,m,round,basis,e,l,shown)
    local rule,before=boss.addWait,ns.Now()
    local key,_,_,silent=selectKey(m,e,l)
    if silent or not key or not ns.TrialOn("recast") or not ns.db.timerVoice or ns.db.voice=="none" then return end
    local priority=m.voicePriority or ns.VoicePriority(key,m.sev)
    local delay
    if rule.window then
        -- Only the current recognition window qualifies (including its estimated portion).
        if ns.VoiceBlockedFor(priority)>0 or not ns.PhaseWindow(boss,rule.window,e,0) then return end
        delay=rule.hold
    elseif rule.source then
        local gap=ns.VoiceGapFrom(priority,rule.source)
        if not gap or gap<=0 or gap>rule.maxGap then return end
        delay=gap+.02
    else return end
    local at=before+delay
    local deadline=math.min(l,e+rule.limit)
    if at>=deadline or waveConflict(boss,m,at+2) then return end
    local role,enc,s=ns.Role(),ns.enc,st[m.key]
    local rev=s.waitRevision
    local function note(reason) ns.Rec("rule","waveVoice",m.key,round,reason) end
    later(m,at,function()
        if ns.enc~=enc or enc.boss~=boss or s.n~=round or ns.Now()>=deadline then note("expired");return end
        if rev~=s.waitRevision or not ns.db.enabled or not ns.TrialOn("recast") or not ns.db.timerVoice
            or ns.db.voice=="none" or role~=ns.Role() or not ns.RoleOK(m) or not ns.MechOn(boss,m,"sound") then
            note("cancelled");return
        end
        if ns.VoiceBlockedFor(priority)>0 or waveConflict(boss,m,ns.Now()+2) then note("busy");return end
        note("request")
        soundAndFallback(boss,m,round,basis,e,l,shown)
    end)
    note("wait")
    return true
end

local scheduleRound

local function follow(boss, f, round, from, e, l, basis)
    local fs = st[f.key]
    if not fs then return end
    fs.gen = fs.gen + 1
    if ns.BarStop(f.key, "reschedule") then ns.Out(f.key, round, "bar", "cancel", basis, "reschedule") end
    local fe, fl = e + f.off[1], l + f.off[2]
    local item = bar(boss, f, round, from, fe, fl, basis)
    -- Signal-based cycles also schedule wide future rounds. Only an exact
    -- parent anchor permits the early cue, never a range from the prior cycle.
    local cue=fe
    if basis=="signal" and e==l and f.warnBefore and fe-f.warnBefore>ns.Now() then
        cue=fe-f.warnBefore
    end
    later(f, cue, function()
        if cue<fe then
            if ns.Now()>=fl then return end
            -- When an independent list still runs on its opening clock,
            -- protect its voice slot. Keep the original cue on conflict.
            if ns.Now()<fe and ns.db.enabled and ns.MechOn(boss,f,"sound") then
                local key=selectKey(f,fe,fl)
                local busy=ns.VoiceBlockedFor(f.voicePriority or ns.VoicePriority(key,f.sev))>0
                for _,other in ipairs(boss.mechs) do
                    if other.kind=="list" and ns.NextVoiceRequest(boss,other.key,-1,2) then
                        busy=true
                        break
                    end
                end
                if busy then
                    later(f,fe,function()
                        if ns.Now()<fl then alert(boss,f,round,basis,fe,fl) end
                    end)
                    return
                end
            end
        end
        local pending=ns.enc and ns.enc.pendingForm
        if pending and pending.mech==f and pending.untilTime>ns.Now() and pending.untilTime<fl
            and ns.TrialOn("recast") and ns.db.enabled then
            -- A confirmed transition voids this generation. Otherwise keep the cue.
            later(f, pending.untilTime, function()
                if ns.Now()<fl then alert(boss,f,round,basis,fe,fl) end
            end)
        else
            alert(boss,f,round,basis,fe,fl)
        end
    end)
    later(f, fl, function() expire(f, item) end)
end

local function followers(boss, m, round, from, e, l, basis)
    for _, f in ipairs(m.follow or {}) do
        attempt(f, follow, boss, f, round, from, e, l, basis)
    end
end

-- Look only at scheduled, audible work. Never use a predicted cast as a live event.
local function addDecision(boss,m,item,spec)
    local now=ns.Now()
    local pace=ns.enc.addPace
    if not ns.TrialOn("recast") or not pace or not pace.paired or now<pace.at or now-pace.at>spec.pace.max then
        return "unverified"
    end
    local untilCue=item.e-now
    if untilCue<spec.lead-.15 or untilCue>spec.lead+.05 then return "late" end
    local voice,_,_,silent=selectKey(m,item.e,item.l)
    if silent or not voice or not ns.db.enabled or not ns.db.timerVoice or ns.db.voice=="none"
        or not ns.MechOn(boss,m,"sound") or not ns.RoleOK(m) then return "disabled" end
    if ns.VoiceBlockedFor(0)>0 then return "busy" end
    local mine=m.voicePriority or ns.VoicePriority(voice,m.sev)
    local risk=false
    -- byKey includes followers such as the tank's Bite after Cat Form.
    for _,other in pairs(boss.byKey) do
        local s=st[other.key]
        if other~=m and s and s.pending and ns.MechOn(boss,other,"sound") and ns.RoleOK(other) then
            for _,it in ipairs(s.pending) do
                local dt=it.e-advance(other,it.round)-now
                if it.gen==s.gen and not it.retired and not it.ended and dt>=-.15 and dt<=untilCue
                    and (it.clockCue or other.kind=="cycle" or other.off or it.audible) then
                    local key,_,_,quiet=selectKey(other,it.e,it.l)
                    if not quiet then
                        if dt<=2.15 then return "near" end
                        local prio=prepare(other,it.e,it.l) and 0 or other.voicePriority or ns.VoicePriority(key,other.sev)
                        if spec.avoid[other.key] and untilCue-dt<2 and prio>=mine then risk=true end
                    end
                end
            end
        end
    end
    return risk and "advance" or "normal"
end

local function planAddVoice(boss,m,item,spec)
    local state=st[m.key]
    if not ns.db.enabled or not ns.db.timerVoice or not ns.MechOn(boss,m,"sound") or ns.db.voice=="none" then return end
    local role=ns.Role()
    if not m.say or not m.say[role] then return end
    local revision=state.addRevision
    later(m,item.e-spec.lead,function()
        if item.retired or item.ended or ns.enc.boss~=boss then return end
        local why="changed"
        if revision==state.addRevision and role==ns.Role() then
            why=addDecision(boss,m,item,spec)
            if why=="advance" then
                -- No fallback text here. The normal callback still owns all text.
                local result=emitSound(boss,m,item.round,item.basis,item.e,item.l)
                item.addHeard=result=="voice" or result=="play" or result=="voice_fallback"
                if not item.addHeard then why="failed" end
            end
        end
        ns.Rec("rule","addVoice",m.key,item.round,why)
    end)
end

scheduleRound = function(boss, m, n, from)
    local s = st[m.key]
    local e, l = range(m, s, n)
    local watch=boss.phaseModel
    if watch and m.spell==watch.spell and s.n and s.n+1==n and s.e and s.l then
        s.previous={round=s.n,e=s.e,l=s.l,gen=s.gen}
    end
    s.n, s.e, s.l = n, e, l
    if tooWide(m, e, l) then
        s.stopped = true
        ns.Rec("rule", m.key, "suppressed", n, string.format("%.1f-%.1f", e, l))
        return
    end
    -- rounds counted from a signal are marked as such, so their accuracy can be told apart offline
    local basis = (s.anchor and n > s.anchor.n) and "signal" or "clock"
    local item = bar(boss, m, n, from, e, l, basis)
    if boss.addVoice and boss.addVoice.key==m.key then
        ns.Try("addVoice",m.key,planAddVoice,boss,m,item,boss.addVoice)
    end
    later(m, e, function()
        alert(boss, m, n, basis, e, l,item.addHeard and {quiet={sound=true}} or nil)
        followers(boss, m, n, e, e, l, basis)
    end)
    later(m, l, function()
        local ok, stopped = ns.Try("bar-end", m.key, ns.BarStop, m.key, "elapsed", item)
        if ok and stopped then ns.Try("bar-record", m.key, ns.Out, m.key, n, "bar", "end", basis) end
        s.lastL = l
        attempt(m, scheduleRound, boss, m, n + 1, l)
    end)
end

-- 1.5.1: a list mechanism can repeat its last whole cycle. m.loop is the number of items in one cycle (a positive integer); the list
-- must be a whole number of cycles and hold at least two. LoopCheck gives true, or false and the reason; a list that fails it is
-- an ordinary list in the game (ListTimes returns m.times) and a test failure in the data checks.
function ns.LoopCheck(m)
    if m.loop == nil then return true end
    if m.kind ~= "list" then return false, "loop on a mechanism that is not a list" end
    local n = m.loop
    if type(n) ~= "number" or n < 1 or n ~= math.floor(n) then return false, "loop is not a positive integer" end
    local count = type(m.times) == "table" and #m.times or 0
    if count % n ~= 0 or count < 2 * n then return false, "the list is not a whole number of cycles, or fewer than two" end
    return true
end

local listCache = setmetatable({}, { __mode = "k" })
local LOOP_MAX_WIDTH = 60       -- tenths of a second: the first continuation wider than 6.0 s ends the continuation for good
local LOOP_MIN_SPREAD = 10      -- tenths: the cycle length is taken at least this wide

-- The whole timetable of a list mechanism: the items of m.times, then the continuation worked out from them (once per mechanism,
-- m.times is not changed). All arithmetic is in whole tenths of a second. With N items and cycles of n items, the cycle length
-- lies between plo and phi, the smallest and largest difference of both edges of items n apart (widened to 1.0 s when narrower).
-- Item k > N is [edge1 of k-n + plo, edge2 of k-n + phi]; at most N items follow, and the first one wider than 6.0 s stops it.
function ns.ListTimes(m)
    local times = m.times
    if type(times) ~= "table" then return {} end
    local n = m.loop
    if n == nil or not ns.LoopCheck(m) then return times end
    local c = listCache[m]
    if c and c.src == times and c.n == n and c.count == #times then return c.out end
    local N = #times
    local lo, hi = {}, {}
    for i = 1, N do
        local t = times[i]
        lo[i] = math.floor(t[1] * 10 + 0.5)
        hi[i] = math.floor((t[2] or t[1]) * 10 + 0.5)
    end
    local plo, phi
    for i = 1, N - n do
        for _, d in ipairs({ lo[i + n] - lo[i], hi[i + n] - hi[i] }) do
            if not plo or d < plo then plo = d end
            if not phi or d > phi then phi = d end
        end
    end
    if phi - plo < LOOP_MIN_SPREAD then
        local extra = LOOP_MIN_SPREAD - (phi - plo)
        local down = math.floor(extra / 2)
        plo, phi = plo - down, phi + (extra - down)
    end
    local out = {}
    for i = 1, N do out[i] = times[i] end
    for k = N + 1, 2 * N do
        local l, h = lo[k - n] + plo, hi[k - n] + phi
        if h - l > LOOP_MAX_WIDTH then break end
        lo[k], hi[k] = l, h
        out[k] = { l / 10, h / 10 }
    end
    listCache[m] = { src = times, n = n, count = N, out = out }
    return out
end

-- 1.6.5: windows of a list are stored as measured (uncut, they may overlap). Overlaps are handled only when a list is shown: the display
-- window of each item. items = { { e, l, cal } } in order of e (cal: a calibrated round, never cut at its end or its start, see Recog.lua).
-- A calibrated round keeps its whole range and pushes the start of the next one to its end; the next one is cut at the middle of the
-- overlap when neither is calibrated; a window that is calibrated is never cut by one that is not. Returns { { e, l, src = index } }
-- without the items cut down to nothing (an item whose own edges are equal stays a point). Windows that touch (end == start) do not overlap.
function ns.CutOverlaps(items)
    local out = {}
    for i, it in ipairs(items) do out[i] = { e = it.e, l = it.l, cal = it.cal, calL = it.calL, point = it.e >= it.l, src = it.src or i } end
    for i = 2, #out do
        local p, c = out[i - 1], out[i]
        if c.e < p.l - 1e-9 then
            if p.cal then
                -- the calibrated range (s + the gap) is protected; what was merged in from an older window behind it is not: a later round
                -- whose own start lies in that part starts there, and the calibrated round ends where the next one begins
                local prot = p.calL and math.min(p.calL, p.l) or p.l
                local at = math.max(prot, c.e)
                p.l = at; c.e = at
            elseif c.cal then p.l = c.e
            else local mid = (c.e + p.l) / 2; p.l = mid; c.e = mid end
        end
    end
    local res = {}
    for _, w in ipairs(out) do
        if w.point or w.e < w.l - 1e-9 then res[#res + 1] = { w.e, w.l, src = w.src, cal = w.cal } end
    end
    return res
end

-- An early cue never moves the bar or its followers. A replacement plan
-- cannot replay a cue whose deadline has already passed.
local function listCue(boss, m, round, basis, e, l, mark, nofollow, item)
    if m.castOnly then return end
    local cue = e - advance(m,round)
    local follow = m.follow and not nofollow
    if basis == "clock" or cue > ns.Now() then
        later(m, cue, function()
            if item and item.retired then return end
            local delivered=item and item.early
            alert(boss, m, round, basis, e, l, delivered and {quiet=delivered} or mark)
            if follow and cue == e then followers(boss, m, round, e, e, l, basis) end
        end)
    end
    if follow and cue < e and e > ns.Now() then
        later(m, e, function() followers(boss, m, round, e, e, l, basis) end)
    end
end

local function scheduleList(boss, m, afterTime, observed, interval)
    local from = afterTime and ns.Now() or 0
    local full = ns.ListTimes(m)
    local src = {}
    for i, t in ipairs(full) do src[i] = { e = t[1], l = t[2] or t[1] } end
    local BAR_ONLY = { quiet = { text = true, sound = true } }       -- 1.6.5: a third entry `true` in a window: this round shows its bar only (a guess)
    local cut = ns.CutOverlaps(src)
    local gap=m.repeatEvery
    if gap~=nil and not (type(gap)=="number" and gap>=1 and gap<math.huge) then
        ns.Monitor("scheduleError","schedule");ns.Count("schedule:invalid-repeat")
        gap=nil
    end
    local function enqueue(e, l, i)
        local item = bar(boss, m, i, from, e, l, "clock")
        local mark=full[i] and full[i][3] == true and BAR_ONLY or nil
        item.clockCue=not mark
        listCue(boss, m, i, "clock", e, l, mark,nil,item)
        later(m, l, function() expire(m, item) end)
        from = l
        -- Only the last observed window continues, one estimate at a time, under the same encounter and generation.
        if i >= #full and gap and gap > l-e and l+gap>l and l+gap<math.huge then
            later(m, l, function() enqueue(e + gap, l + gap, i + 1) end)
        end
    end
    if afterTime and #cut>0 and gap then
        local w=cut[#cut]
        if w[1]<=afterTime and gap>w[2]-w[1] then
            local n=math.floor((afterTime-w[1])/gap)+1
            local e,l=w[1]+n*gap,w[2]+n*gap
            if e>afterTime and l<math.huge then cut[#cut+1]={e,l,src=w.src+n}
            else ns.Monitor("scheduleError","blocked");ns.Count("schedule:no-progress") end
        end
    end
    for _,w in ipairs(cut) do
        if not afterTime or w[1]>afterTime then
            local e,l=w[1],w[2]
            -- Only refine a compatible future window. Keep all the other
            -- rounds, including the repeating tail, if another cast is missed.
            if observed and interval then
                local lo,hi=observed+interval[1],observed+interval[2]
                if lo<=l and hi>=e then e,l=lo,hi end
                observed=nil
            end
            enqueue(e,l,w.src)
        end
    end
end

-- Drop only an unissued clock item, without taking ownership of its mechanism.
-- The next phase is still free to install a new plan, even after a trial toggle.
function ns.RetireEarlyWindow(boss,key,round,earliest)
    local s=st and st[key]
    if not s or not ns.enc or ns.enc.boss~=boss or not ns.db.enabled or not ns.TrialOn("recast") then return end
    for _,it in ipairs(s.pending or {}) do
        if it.gen==s.gen and it.basis=="clock" and it.round==round and not it.ended
            and ns.Now()<it.e and earliest>it.l+1e-6 then
            it.retired,it.ended=true,true
            ns.Rec("rule","forecastEnd",key,round,"tooEarly")
            if ns.BarStop(key,"recog",it) then ns.Out(key,round,"bar","cancel","recog","tooEarly") end
            return true
        end
    end
end

-- Infer an end only inside the original round. Keep its expiration callback
-- (it may own tail scheduling), generation, and all later windows intact.
function ns.RetireForecast(boss,rule,at,reason)
    local s=st and st[rule.key]
    if not s or not ns.enc or ns.enc.boss~=boss then return end
    local now=ns.Now()
    for _,it in ipairs(s.pending or {}) do
        if it.gen==s.gen and it.basis=="clock" and not it.ended
            and at>=it.e-rule.endMatch.slack and now<it.l and GetTime()<ns.enc.t0+it.l then
            if not ns.TrialOn("recast") then
                pcall(ns.RaidTrace,"notice","disabled",it.round)
                ns.Rec("shadow","forecastEnd",rule.key,it.round,reason)
                return
            end
            it.retired,it.ended=true,true
            ns.enc.retiredAt=at
            ns.Rec("rule","forecastEnd",rule.key,it.round,reason)
            if not ns.db.enabled then pcall(ns.RaidTrace,"notice","off",it.round);return end
            if ns.BarStop(rule.key,"recog",it) then
                ns.Out(rule.key,it.round,"bar","cancel","recog",reason)
            end
            local removed,stopped=withdraw(rule.key)
            pcall(ns.RaidTrace,"notice","window",it.round,removed,stopped)
            return
        end
    end
    -- The next bar may already be running while this preparation is still visible.
    -- Do not retire a cast or change the recovery clock on a text-only match.
    local n=s.endNotice
    if n and n.seq and n.gen==s.gen and GetTime()>=ns.enc.t0+n.l and at>=n.e-rule.endMatch.slack-1e-6
        and at<=n.l+1e-6 and ns.db.enabled and ns.TrialOn("recast") then
        local removed=ns.WithdrawForecastText(s,n.seq)
        if removed then ns.Rec("rule","withdraw",rule.key,1,0) end
        pcall(ns.RaidTrace,"notice",removed and "removedText" or "noMatch",n.round)
    else
        local why=not ns.db.enabled and "off" or not ns.TrialOn("recast") and "disabled"
            or (not n or not n.seq) and "noTicket" or n.gen~=s.gen and "superseded" or "outside"
        pcall(ns.RaidTrace,"notice",why,n and n.round)
    end
end

-- Public cast confirmation is independent of the anonymous pattern engine.
-- The next round is recalculated, never the whole fight from a single interval.
function ns.AlignCycle(boss,key,gap)
    local s=st and st[key]
    local t=ns.Now()
    if not s or not s.e or not s.l or s.stopped or s.observed or t<s.e or t>s.l
        or s.nextCycle and s.nextCycle.n==s.n+1 then return end
    local a,b=range(boss.byKey[key],s,s.n+1)
    s.nextCycle={n=s.n+1,e=math.max(a,t+gap[1]),l=math.min(b,t+gap[2])}
    if s.nextCycle.e>=s.nextCycle.l then s.nextCycle=nil;return end
    ns.Rec("rule","cycle",key,"start")
end
function ns.ObservedTime(boss,rule,at)
    local m=boss.byKey[rule.key]
    local s=m and st and st[m.key]
    if not s or not ns.enc or ns.enc.boss~=boss then return end
    local now=ns.Now()
    if m.kind=="live" then
        if at then
            if m.retireForecast then ns.TimelineVoid(boss,m.retireForecast) end
            ns.TimelineLive(boss,m.key)
        end
        return
    end
    s.nextCycle=nil
    if not at and not s.observed then return end
    local previous=s.observed
    s.observed=at
    s.gen=s.gen+1
    s.pending=nil
    if ns.BarStop(m.key,"recog") then ns.Out(m.key,s.n or 0,"bar","cancel","recog","recog") end
    if m.kind=="cycle" then
        local n=math.max(1,math.floor(((at or previous)-m.first[1])/m.gap[1]+.5)+1)
        if not at then
            n=math.max(n,math.floor((now-m.first[1])/m.gap[1])+1)
            for _,f in ipairs(m.follow or {}) do
                local fs=st[f.key]
                fs.gen=fs.gen+1;fs.pending=nil
                ns.BarStop(f.key,"switched_off")
            end
        end
        s.anchor=at and {t=at,n=n} or nil
        if at then followers(boss,m,n,now,at,at,"signal") end
        attempt(m,scheduleRound,boss,m,n+1,now)
    else
        -- Ignore a late copy of the same forecast even when its lower
        -- edge was later than the cast. Other windows keep their own basis.
        attempt(m,scheduleList,boss,m,math.max(now,(at or previous)+rule.lock/2),at,rule.interval)
    end
    if at and (not s.lastCue or now-s.lastCue>rule.lock/2 or rule.interrupt or rule.confirmAction) then
        ns.TimelineLive(boss,m.key)
    end
end

function ns.TimelineEnd()
    if st then for _,state in pairs(st) do ns.WithdrawForecast(state) end end
    st = nil
end

function ns.TimelineStart(boss)
    if ns.enc then ns.enc.reservePaused=not ns.db.enabled end
    st = {}
    for _, m in ipairs(boss.mechs or {}) do
        st[m.key] = { gen = 0 }
        for _, f in ipairs(m.follow or {}) do st[f.key] = { gen = 0 } end
    end
    for _, m in ipairs(boss.mechs or {}) do
        if m.kind == "cycle" then attempt(m, scheduleRound, boss, m, 1, 0)
        elseif m.kind == "list" then attempt(m, scheduleList, boss, m) end
    end
end

-- A recognised event (kind "event", see the pattern of the boss in Signals.lua). Nothing is predicted: when the shape
-- of the cast has been seen, the mechanism shows its large text, plays its voice and runs a bar of m.dur seconds.
-- Only retire the selected mechanism and its own follow-ups.
local function invalidate(m, reason, basis, keepNotice)
    local s=st[m.key]
    if not s then return end
    discardReserve(s,m.key,"invalidated")
    s.gen=s.gen+1
    s.pending=nil
    if not keepNotice then withdraw(m.key) end
    if ns.BarStop(m.key,reason) then ns.Out(m.key,s.n or 0,"bar","cancel",basis,reason) end
end
local function retire(m,reason,basis,keepNotice)
    invalidate(m,reason,basis,keepNotice)
    for _,child in ipairs(m.follow or {}) do invalidate(child,reason,basis,keepNotice) end
end

-- The opening lists of the boss are over from this moment. Returns whether it fired.
function ns.InvalidateAddVoice(key)
    local spec=ns.enc and ns.enc.boss and ns.enc.boss.addVoice
    local s=spec and st and st[spec.key]
    if spec and (not key or key==spec.key or spec.avoid[key]) then
        ns.enc.addPace=nil
        if s then s.addRevision=(s.addRevision or 0)+1 end
    end
end

function ns.InvalidateWaveVoice(key)
    local rule=ns.enc and ns.enc.boss and ns.enc.boss.addWait
    local s=rule and st and st[rule.key]
    if s and (not key or key==rule.key) then s.waitRevision=(s.waitRevision or 0)+1 end
end

function ns.CancelDelayedVoice(key, trial)
    if not trial or trial=="recast" then ns.InvalidateAddVoice(key); ns.InvalidateWaveVoice(key) end
    if not st then return end
    for k,s in pairs(st) do
        if (not key or k==key) and (not trial or s.delayedTrial==trial) then
            if s.pendingVoice then ns.Monitor("delay","cancelled") end
            s.pendingVoice=nil
        end
    end
end

function ns.TimelineEvent(boss, key, originTrial)
    local s = st and st[key]
    local m = boss and boss.byKey and boss.byKey[key]
    if not ns.enc or ns.enc.boss~=boss or not s or not m or m.kind ~= "event" then return false end
    s.n = (s.n or 0) + 1
    local round = s.n
    s.gen = s.gen + 1          -- the end of an earlier bar of this mechanism is dropped
    for _, o in ipairs(boss.mechs or {}) do
        if o.kind == "list" and st[o.key] then
            retire(o,"event","pattern")
        end
    end
    -- 1.6.5: the recognition keeps its own table of the remaining windows of these lists: the old ones are void there too
    if ns.RecogListsCancelled then ns.Checked("recogError","cancel",ns.RecogListsCancelled, boss) end
    -- recorded only: what would come next (plan 9.1)
    for _, f in ipairs(m.shadow or {}) do
        ns.Rec("shadow", f.key, string.format("%.1f-%.1f", f.off[1], f.off[2]))
    end
    if not ns.RoleOK(m) then return true end
    -- 1.3.8: the state above and the followers below are kept with the master switch off; only the three outputs are skipped
    if ns.db.enabled then
        local shown = false
        if ns.MechOn(boss, m, "text") then
            shown=showText(m,round,"pattern",name(m),m.key,"show")
        end
        if ns.MechOn(boss, m, "sound") then
            local function play()
                soundAndFallback(boss, m, round, "pattern", nil, nil, shown)
            end
            if m.voiceDelay then
                -- Give the native personal cue the first slot without reading the aura.
                local at=ns.Now()+m.voiceDelay
                if s.pendingVoice then ns.Monitor("delay","superseded") end
                ns.Monitor("delay","queued")
                s.pendingVoice,s.delayedTrial=round,originTrial
                later(m,at,function()
                    if s.pendingVoice~=round then return end
                    s.pendingVoice=nil
                    if ns.Now()>at+0.5 then ns.Monitor("delay","expired");return end
                    if not ns.db.enabled or not ns.TrialOn("pattern")
                        or (originTrial and not ns.TrialOn(originTrial))
                        or not ns.MechOn(boss,m,"sound") or not ns.RoleOK(m) then ns.Monitor("delay","switched");return end
                    ns.Monitor("delay","request")
                    play()
                end)
            else play() end
        end
        if ns.MechOn(boss, m, "bar") and m.dur then
            local now = GetTime()
            local owner = { round = round, basis = "pattern" }
            ns.BarStart({ id = m.key, owner = owner, label = name(m), spell = m.spell, e = now + m.dur, l = now + m.dur, sev = m.sev or 2 })
            ns.Out(m.key, round, "bar", "start", "pattern", string.format("%.1f", m.dur))
            later(m, ns.Now() + m.dur, function()
                if ns.BarStop(m.key, "elapsed", owner) then ns.Out(m.key, round, "bar", "end", "pattern") end
            end)
        end
    end
    -- what follows the recognised event at a fixed offset (e.g. the souls of Soul Tether); a repeat voids the earlier round
    local t = ns.Now()
    followers(boss, m, round, t, t, t, "pattern")
    return true
end

-- The shape recognition trial was switched off after a hit: the follow-ups of every event mechanism of this encounter
-- are voided and their bars stopped. Switching it on again does not bring the earlier round back.
function ns.TimelineCancelEvents()
    local boss = ns.enc and ns.enc.boss
    if not st or not boss then return end
    for _, m in ipairs(boss.mechs or {}) do
        if m.kind == "event" then
            if st[m.key] and st[m.key].pendingVoice then
                ns.Monitor("delay","cancelled")
                st[m.key].pendingVoice=nil
            end
            retire(m,"switched_off","pattern")
        end
    end
end

-- Anonymous signal for a cycle mechanism. dry=true only reports what would happen.
-- Returns verdict ("round" / "merge" / "outside"), round number.
function ns.TimelineSignal(m, dry)
    local boss = ns.enc and ns.enc.boss
    local s = st and m and st[m.key]
    if not boss or not s then return "nostate", 0 end
    -- 1.6.0: a mechanism that recognition has taken over keeps no clock of its own, so a signal has nothing to resync
    if s.driven then return "driven", 0 end
    local t = ns.Now()
    local verdict, round
    if not s.stopped and s.e and t >= s.e - 5 and t <= s.l + 2 then
        verdict, round = "round", s.n
    elseif s.lastL and s.n and s.n > 1 and t - s.lastL <= 20 and t >= s.lastL then
        verdict, round = "merge", s.n - 1
    elseif s.stopped and s.e and t >= s.e - 5 and t <= s.l + 2 then
        verdict, round = "round", s.n
    else
        verdict, round = "outside", s.n or 0
    end
    if dry then return verdict, round end
    ns.Rec("rule", "resync", verdict, round)
    if verdict == "outside" then return verdict, round end
    s.gen = s.gen + 1
    if s.stopped then ns.Rec("rule", m.key, "resumed", round) end   -- rounds after this one are scheduled again
    s.stopped = nil
    if ns.BarStop(m.key, "signal") then ns.Out(m.key, s.n or 0, "bar", "cancel", "signal", "signal") end
    s.anchor = { t = t, n = round }
    s.lastL = t
    if verdict == "round" then
        local shown = false
        if ns.db.enabled and ns.RoleOK(m) and ns.MechOn(boss, m, "text") then
            shown=showText(m,round,"signal",name(m),m.key,"show")
        end
        if ns.db.enabled and ns.RoleOK(m) and ns.MechOn(boss, m, "sound") then
            soundAndFallback(boss, m, round, "signal", nil, nil, shown)
        end
    end
    followers(boss, m, round, t, t, t, "signal")
    attempt(m, scheduleRound, boss, m, round + 1, t)
    return verdict, round
end

-- 1.6.0 recognition, see Recog.lua. Three entry points; none of them is called while the trial switch of the rule is off.

-- Replaces everything planned for mechanism `key` from now on by `windows` (array of { e, l } in seconds since pull, ascending, may be
-- empty). One gen bump voids every callback planned before (opening list, cycle, continuation, follow-up, an earlier recognition), so
-- a mechanism that was taken over never keeps a stale prediction. Returns whether the mechanism took it.
local function plan(boss, key, windows)
    local m = boss and boss.byKey and boss.byKey[key]
    local s = st and st[key]
    if not ns.enc or ns.enc.boss ~= boss or not m or not s or m.kind == "live" then return false end
    discardReserve(s,key,"replaced")
    s.gen = s.gen + 1
    s.driven = true
    s.pending = nil
    if ns.BarStop(key, "recog") then ns.Out(key, s.n or 0, "bar", "cancel", "recog", "recog") end
    local now = ns.Now()
    local items = {}
    for _, w in ipairs(type(windows) == "table" and windows or {}) do
        local e, l = w[1], w[2]
        -- 1.6.5: id (stable round), quiet (channels done for this round) and nofollow (no follow-up mechanisms) are optional;
        -- a window without them behaves as in 1.6.4
        if type(e) == "number" and type(l) == "number" and l >= e and l > now then
            items[#items + 1] = { e, l, id = w.id, quiet = w.quiet, expiredAfter=w.expiredAfter, showAfter=w.showAfter, nofollow = w.nofollow, barLabel = w.barLabel, barOnly = w.barOnly }
        end
    end
    table.sort(items, function(a, b) return a[1] < b[1] end)
    local from = now
    for _, w in ipairs(items) do
        local e, l = w[1], w[2]
        s.n = math.max(s.n or 0, m.onSignal and #ns.ListTimes(m) or 0) + 1
        local round = s.n
        local mark = w.id and { id = w.id, quiet = w.quiet, barLabel = w.barLabel, barOnly = w.barOnly } or nil
        local nofollow = w.nofollow
        -- one bar at a time: the next item may show only when the one before it is over
        -- A phase can be scheduled before its bars are useful. Only gate
        -- visibility; retain the original window, alert deadline and lead.
        local earliest=from
        if type(w.showAfter)=="number" then earliest=math.max(from,w.showAfter) end
        local item = bar(boss, m, round, earliest, e, l, "recog", mark)
        item.expiredAfter=w.expiredAfter
        item.audible=not (mark and mark.quiet and mark.quiet.sound)
        if not item.barOnly then
            listCue(boss, m, round, "recog", e, l, mark, nofollow)
        end
        later(m, l, function() expire(m, item) end)
        from = l
    end
    return true
end
ns.TimelinePlan = plan

-- No new clock. The public start consumes the inherited first item even
-- if it is already covered, the player is muted or a toggle is disabled.
function ns.TimelineTakeInherited(boss,key,start)
    local s=st and st[key]
    if not s or not ns.enc or ns.enc.boss~=boss then return end
    for _,it in ipairs(s.pending or {}) do
        if it.expiredAfter and it.gen==s.gen and not it.ended then
            local cutoff=it.expiredAfter
            it.expiredAfter=nil
            if start<it.e or start>=it.l or ns.Now()>=it.l then return end
            expire(boss.byKey[key],it)
            return start>cutoff and ns.db.enabled
        end
    end
end

-- Attach to exactly one accepted ordinary window. No listCue, follow,
-- delivery marks or new generations. Ranks are local to this generation.
function ns.TimelineReserve(boss,key,epoch,t,offsets,label,expected)
    local enc=ns.enc
    local s=enc and enc.boss==boss and st and st[key]
    local m=s and boss.byKey[key]
    local now=ns.Now()
    if not m or not ns.db.enabled or not ns.TrialOn("recast") or s.stopped or s.reserve
        or not epoch or epoch<=(enc.reserveSince or -1) or epoch>t or t>now
        or not expected or not offsets or #offsets<1 or #offsets>3 then return reserveNote(key,"noAnchor") end
    local parent
    for _,it in ipairs(s.pending or {}) do
        if it.gen==s.gen and not it.ended and not it.retired and it.l>now then
            if parent or it.basis~="recog" or it.barOnly or it.e~=expected then return reserveNote(key,"refused") end
            parent=it
        end
    end
    if not parent then return reserveNote(key,"refused") end
    local edge=parent.l
    for _,w in ipairs(offsets) do
        if not (t+w[1]>edge and w[2]>w[1] and w[2]-w[1]<=12 and w[2]<math.huge) then
            return reserveNote(key,"refused")
        end
        edge=t+w[2]
    end
    s.reserve=true
    local from=parent.l
    for i,w in ipairs(offsets) do
        local l=t+w[2]
        local item=bar(boss,m,parent.round+i,from,t+w[1],l,"recog",
            {reserve=true,barOnly=true,barLabel=ns.LT(label)})
        later(m,l,function() expire(m,item) end)
        from=l
    end
    reserveNote(key,"armed")
end

-- Only compare generations in the current encounter. Callers must copy
-- selected fields immediately; pending items belong to the scheduler.
function ns.TimelineGeneration(boss, key)
    local s = ns.enc and ns.enc.boss == boss and st and st[key]
    if s then return s.gen, s.pending end
end

-- Read the scheduler, not a visible bar. Return immutable values only.
function ns.PhaseWindow(boss,key,t,slack)
    local s=ns.enc and ns.enc.boss==boss and st and st[key]
    if not s or s.stopped then return end
    local function match(it)
        return it and not it.reserve and it.gen==s.gen and not it.retired and t>=it.e-slack and t<=it.l+slack
    end
    if match(s.previous) then return s.previous.round,s.previous.e,s.previous.l end
    for _,it in ipairs(s.pending or {}) do
        if match(it) then return it.round,it.e,it.l end
    end
end

-- Finish a single forecast bar. Its notice may still be due this frame.
function ns.FinishPhaseBar(boss,key,gen)
    local s=ns.enc and ns.enc.boss==boss and st and st[key]
    if not s or s.gen~=gen or not s.pending or #s.pending~=1 then return end
    local it=s.pending[1]
    if it.gen~=gen or it.ended or it.basis~="recog" or ns.Now()>=it.l then return end
    it.ended=true
    if ns.BarStop(key,"recog",it) then ns.Out(key,it.round,"bar","cancel","recog","phase") end
    return true
end

-- Same as a plan with no window: the bar goes, nothing later shows, the mechanism counts as driven.
function ns.TimelineVoid(boss, key, keepNotice)
    if not ns.enc or ns.enc.boss~=boss or not st or not st[key] then return false end
    local m=boss.byKey[key]
    if not m or m.kind=="live" then return false end
    st[key].driven=true
    retire(m,"recog","recog",keepNotice)
    return true
end

-- Inspect a scheduled request, not a cast prediction reconstructed from
-- history. A tone also uses the voice gap. Do not broaden yieldVoice below.
function ns.NextVoiceRequest(boss,key,priority,horizon)
    local m=boss and boss.byKey[key]
    local s=st and st[key]
    if not (s and s.pending and ns.enc and ns.enc.boss==boss and ns.db.enabled
        and m and m.kind=="list" and not m.stage and not m.merge and not m.textSlot
        and ns.MechOn(boss,m,"sound") and ns.RoleOK(m)) then return end
    local best,now=nil,ns.Now()
    for _,it in ipairs(s.pending) do
        local dt=it.e-advance(m,it.round)-now
        if it.gen==s.gen and not it.ended and not it.retired and dt>0 and dt<=horizon
            and (it.clockCue or (it.basis=="recog" and it.audible)) then
            local voice,_,_,silent=selectKey(m,it.e,it.l)
            local p=prepare(m,it.e,it.l) and 0 or m.voicePriority or ns.VoicePriority(voice,m.sev)
            if not silent and p>priority and ns.VoiceBlockedFor(p)<=dt and (not best or dt<best) then best=dt end
        end
    end
    return best
end

-- Only an already scheduled, unmuted, higher priority cue can take the
-- place of a visible announcement. Never delay an urgent cue for this.
local function yieldVoice(boss, current, nextKey)
    local m=boss.byKey[nextKey]
    local s=st[nextKey]
    if not m or not s or not s.pending or m.warnBefore or m.merge or m.stage or m.textSlot or m.onSignal
        or not ns.MechOn(boss,m,"sound") or not ns.RoleOK(m) then return false end
    local first,_,_,silent=selectKey(current)
    if not first or silent then return false end
    local p=current.voicePriority or ns.VoicePriority(first,current.sev)
    local now=ns.Now()
    for _,it in ipairs(s.pending) do
        local dt=it.e-now
        if it.gen==s.gen and not it.ended and it.audible and it.basis=="recog"
            and dt>0 and dt<=.6 and not prepare(m,it.e,it.l) then
            local key,_,_,quiet=selectKey(m,it.e,it.l)
            if key and not quiet and (m.voicePriority or ns.VoicePriority(key,m.sev))>p then return true end
        end
    end
    return false
end

-- A mechanism that was just recognised (any kind): large text and voice now, nothing predicted.
-- With m.liveVoice the voice is that key, played when the "live" switch is not off
-- and the player has not switched the sound of the mechanism off explicitly; without it the voice follows the sound switch.
-- A timing-only warning must not confirm, retire or move a forecast.
-- A single, barless estimate. Keep the clock for each undelivered channel.
function ns.EarlyPreparation(boss,m)
    if not (ns.enc and ns.enc.boss==boss and boss.id==3343 and m==boss.byKey.enrage
        and m.stage=="prepare" and not m.bar and ns.db.enabled and ns.TrialOn("recast")
        and ns.RoleOK(m)) then return end
    local s=st and st[m.key]
    local it=s and s.pending and s.pending[1]
    local now=ns.Now()
    if not it or not it.clockCue or it.basis~="clock" or it.ended or it.retired or it.gen~=s.gen
        or it.early or now+5>it.e then return end
    local busy=ns.VoiceBlockedFor(0)>0
    for _,other in ipairs(boss.mechs) do
        if other~=m and ns.NextVoiceRequest(boss,other.key,-1,2) then busy=true;break end
    end
    it.early={}
    alert(boss,m,it.round,"recog",now,it.l,{receipt=it.early,quiet={sound=busy}})
    return true
end

function ns.TimelineCaution(boss,key,at,span)
    local s=st and st[key]
    local m=boss.byKey[key]
    if not (s and m and ns.enc and ns.enc.boss==boss and ns.db.enabled) then return end
    if ns.Now()>=at+span then return end
    s.live=(s.live or 0)+1
    -- Reuse accepted text and sound independently. A forecast blocked by
    -- the voice gap can still play here under the normal priority rules.
    local recent=s.forecastTextAt and ns.Now()-s.forecastTextAt<=5
    if recent and s.played and ns.Now()-s.played<=5 then return end
    alert(boss,m,s.live,"recog",at,at+span,{quiet={text=recent}})
end

-- Consume at most one matching window. Do not re-open the pull
-- schedule or displace the rest of a phase-corrected list.
function ns.TimelineCastOnly(boss,key,at,owner,span)
    local s=st and st[key]
    local m=boss.byKey[key]
    if not s or not m or not m.castOnly or not ns.enc or ns.enc.boss~=boss then return end
    local best
    for _,it in ipairs(s.pending or {}) do
        if it.gen==s.gen and not it.ended and at>=it.e-.5 and at<=it.l then
            if not best or it.e<best.e then best=it end
        end
    end
    if best then expire(m,best) end
    if not ns.db.enabled then return end
    ns.After(span,function() ns.WithdrawForecast(owner) end)
    ns.TimelineLive(boss,key,nil,owner)
end

function ns.TimelineLive(boss, key, nextKey, owner)
    local s = st and st[key]
    local m = boss and boss.byKey and boss.byKey[key]
    if not ns.enc or ns.enc.boss ~= boss or not s or not m then return false end
    if not ns.db.enabled or not ns.RoleOK(m) then return false end
    s.live = (s.live or 0) + 1
    local round = s.live
    if m.onSignal then
        -- A list may have both fixed windows and plans, followed by actual cast alerts.
        s.n = math.max(s.n or 0, #ns.ListTimes(m)) + 1
        round = s.n
    end
    local shown = false
    if ns.MechOn(boss, m, "text") then
        local msg=name(m)
        shown=showText(m,round,"recog",msg,m.liveVoice and m.key or textKey(m),"show",nil,owner)
        if shown==true and (m.merge or m.textSlot or m.onSignal) then st[textKey(m)].confirmed=ns.Now() end
    end
    -- A preparation-only cue never spends the live voice gap or requests
    -- an audio fallback. Confirmation and rescheduling already took place.
    if m.forecastVoiceOnly then return true end
    local playSound, view
    if m.liveVoice then
        local mech = ns.db.mech
        local prefix = boss.id .. ":" .. m.key
        playSound = ns.LiveVoiceOn(boss, m) and mech[prefix .. ":sound"] ~= false
        view = setmetatable({ voice = m.liveVoice }, { __index = m })
    else
        playSound = ns.MechOn(boss, m, "sound")
        view = m
    end
    if playSound then
        if nextKey and shown==true and yieldVoice(boss,view,nextKey) then
            ns.Out(key,round,"sound","skipped","recog","next")
            ns.Rec("snd",key,round,"recog","-","skipped","next","none/none")
        else
            soundAndFallback(boss, view, round, "recog", nil, nil, shown, owner)
        end
    end
    return true
end

-- Named cast recognised by a readable spell id (five-man trial).
function ns.FireSpell(boss, m, unit, dur, barOnly)
    if not ns.db.enabled or not ns.RoleOK(m) then return end
    local label = name(m)
    local barId
    if m.on == "START" and ns.MechOn(boss, m, "bar") then
        local now = GetTime()
        barId = "cast:" .. m.key .. ":" .. unit     -- one bar per mechanism and unit token
        ns.BarStart({ id = barId, label = label, spell = m.spell, e = now + (dur or 10), l = now + (dur or 10), cast = true, open = dur == nil, sev = m.sev or 2 })
        ns.Out(m.key, 0, "bar", "start", "id", dur and string.format("%.1f", dur) or "open")
    end
    if barOnly then return barId end
    if ns.MechOn(boss, m, "text") then
        showText(m,0,"id",label,m.key,"show")
    end
    if ns.MechOn(boss, m, "sound") then
        -- ID-based casts have their own deduplication. Do not consume the raid timer voice gap.
        local key, result = roleKey(m)
        if key then result = ns.Voice(key, m.sev or 2, true, nil, nil, nil, nil, boss, m)
        else result = ns.Sound(m.sev or 2,ns.Tone(nil,m.sev or 2,false,boss,m)) and "play" or "failed" end
        ns.Out(m.key, 0, "sound", result, "id")
    end
    return barId
end

function ns.GenericCast(unit, dur)
    local now = GetTime()
    local barId = "cast:generic:" .. unit
    ns.BarStart({ id = barId, label = ns.L.genericCast, e = now + (dur or 10), l = now + (dur or 10), cast = true, open = dur == nil })
    ns.Out("generic", 0, "bar", "start", "anon", dur and string.format("%.1f", dur) or "open")
    return barId
end

-- Shared, presentation-only phase clock. No callbacks can create a later generation.
do
local Clock={};ns.PhaseClock=Clock
local display={ring=ns.CountdownRing,wave=ns.SegmentedBar}
local slots={}
local update=CreateFrame("Frame")
update:Hide()
local function note(slot,why) ns.Monitor(slot=="ring" and "ringEvent" or "waveEvent",why) end
function Clock.Label(label,text,width,size)
    label:SetWidth(0)
    local font=ns.FontPath()
    local minSize=math.min(17,math.max(10,math.ceil(9/((ns.designK or 1)*UIParent:GetEffectiveScale()))))
    size=math.max(minSize,size)
    label:SetFont(font,size,"OUTLINE")
    label:SetText(text)
    local w=label:GetStringWidth()
    if w>width then
        label:SetFont(font,math.max(minSize,math.floor(size*width/w)),"OUTLINE")
        if label:GetStringWidth()>width then label:SetWidth(width) end
    end
end
function Clock.Seconds(t)
    if t>10 then return tostring(math.ceil(t)) end
    return string.format("%.1f",math.ceil(t*10)/10)
end
local function permitted(slot,s)
    if not ns.db.enabled or not ns.db[slot.."On"] then return false end
    if s.preview then return not ns.enc and not ns.LayoutLocked() end
    local e=s.enc
    return e and ns.enc==e and not e.closing and ns.TrialOn("recast")
        and ns.CurrentMap()==e.map and ns.RoleOK(s.m)
        and (not s.rule.role or ns.Role()==s.rule.role)
        and ns.MechOn(e.boss,s.m,s.rule.channel or "text")
end
local function canPlay(s)
    if s.preview or s.derived then return false end
    if s.m.liveVoice then return ns.db.mech[s.enc.id..":"..s.m.key..":sound"]~=false and ns.LiveVoiceOn(s.enc.boss,s.m) end
    return ns.MechOn(s.enc.boss,s.m,"sound")
end
function Clock.Stop(slot,owner,why)
    local s=slots[slot]
    if not s or (owner and s~=owner) then return end
    slots[slot]=nil
    if slot=="ring" then ns.StopPhaseVoice() end
    ns.Checked("phaseError","cleanup",display[slot].Hide)
    if not slots.ring and not slots.wave then update:Hide() end
    if not s.preview then note(slot,why or "cancelled") end
end
local function phaseNote(why)
    pcall(ns.Monitor,"phaseEvent",why)
end
function Clock.Clear()
    if ns.enc then
        ns.enc.reserveSince,ns.enc.reservePaused=ns.Now(),not ns.db.enabled
        for key,s in pairs(st or {}) do discardReserve(s,key,"invalidated") end
        ns.enc.phaseCheck=nil
        ns.enc.phaseModels=nil
        if ns.enc.phaseFollow then
            ns.enc.phaseFollow=nil
            phaseNote("invalidated")
        end
    end
    ns.Checked("targetError","preview",ns.AdvicePreview,false)
    ns.Checked("phaseError","cleanup",Clock.Stop,"wave")
    ns.Checked("phaseError","cleanup",Clock.Stop,"ring")
end
local function tick(slot,s,now)
    if not permitted(slot,s) then Clock.Stop(slot,s,"disabled");return end
    local r=s.rule
    if s.preview and ns.unlocked and now>=s.finish then
        s.start=now;s.finish=now+s.duration;s.passed=0
    end
    local left=s.finish-now
    local due=false
    if r.marks then
        while r.marks[s.passed+1] and now>=s.start+r.marks[s.passed+1] do
            s.passed=s.passed+1
            due=now-s.start-r.marks[s.passed]<.18
        end
        if due and ns.db.waveTones and canPlay(s) then ns.PhaseSound() end
    end
    if left<=0 then
        Clock.Stop(slot,s,"expired")
        if slot=="ring" and r.duration and ns.db.ringEnd and left>-.18 and canPlay(s) then ns.PhaseSound() end
        return
    end
    if slot=="ring" and not r.duration and not s.preview and not s.estimated then
        local digit=math.ceil(left)
        if digit<=3 and digit<s.nextDigit then
            s.nextDigit=digit
            if ns.db.ringCount and digit-left<.18 and canPlay(s) then ns.PhaseSound(digit) end
        end
    end
    display[slot].Draw(s,left)
end
local function safeTick(slot,s,now)
    if not pcall(tick,slot,s,now) then
        ns.Monitor("phaseError","failed");Clock.Stop(slot,s,"error")
    end
end
-- A pending phase belongs to the encounter, not to a particular widget.
-- Identity of the pending table is its generation, including across resets.
local function refreshFollow(now)
    local e=ns.enc
    local p=e and e.phaseFollow
    if not p or now<p.start or p.closed then return end
    if now>=p.finish then e.phaseFollow=nil;phaseNote("elapsed");return end
    if slots[p.rule.slot] then return end
    if not permitted(p.rule.slot,p) then
        if not p.masked then phaseNote("masked");p.masked=true end
        return
    end
    p.masked=nil
    local s=Clock.Start(p.rule,p.m,p.start,p.finish,false,true,p)
    if s then phaseNote("derived") else p.closed=true end
end
-- The same absolute deadline survives a masked display or early timer.
-- One bounded wake-up at a time, including when the display frame is hidden.
function Clock.Estimate(e,r,due,reason)
    local p={enc=e,rule=r,m=e.boss.byKey[r.key],start=due,finish=due+r.duration}
    e.phaseFollow=p
    phaseNote(reason)
    local remaining=math.ceil(r.duration*2)+3
    local function refresh()
        if ns.enc~=e or e.phaseFollow~=p or e.closing or p.closed then return end
        Clock.Refresh()
        local now=GetTime()
        remaining=remaining-1
        if e.phaseFollow==p and not p.closed and remaining>0 and now<p.finish then
            local delay=now<due and math.max(.01,due-now) or math.min(.5,p.finish-now)
            ns.After(delay,refresh,"phaseFollow")
        end
    end
    if due<=GetTime() then refresh() else ns.After(due-GetTime(),refresh,"phaseFollow") end
end
function Clock.Arm(e,parent,to,at)
    local r=e.boss.phaseTimers[to]
    if not r or not r.duration or not e.boss.byKey[r.key] then return end
    if r.slot~=parent.slot or r.cancel~=parent.key or r.npc~=parent.npc then return end
    Clock.Estimate(e,r,at+parent.duration,"armed")
end
function Clock.Resolve(e,r,at,unit,guid,bar)
    local p=e.phaseFollow
    if not p or p.rule~=r then return false end
    e.phaseFollow=nil
    -- A stale estimate cannot veto a new independent public success.
    if at>=p.finish then phaseNote("elapsed");return false end
    phaseNote("corrected")
    local s=slots[r.slot]
    if s and s.derived==p then
        s.start,s.finish=at,math.min(p.finish,at+r.duration)
        s.duration=s.finish-s.start
        s.derived,s.estimated,s.source=nil,nil,"success"
        s.unit,s.guid,s.bar=unit,guid,bar
        Clock.Refresh()
        return true
    end
    if at>p.start then
        local actual=Clock.Start(r,p.m,at,p.finish,false,false)
        if actual then actual.source,actual.unit,actual.guid,actual.bar="success",unit,guid,bar end
        return true
    end
    return false
end
function Clock.Refresh()
    if slots.ring and (not ns.db.ringCount or not ns.db.timerVoice or ns.db.voice=="none" or not canPlay(slots.ring)) then ns.StopPhaseVoice() end
    local now=GetTime()
    if slots.ring then safeTick("ring",slots.ring,now) end
    if slots.wave then safeTick("wave",slots.wave,now) end
    if ns.enc and ns.enc.phaseFollow then ns.Checked("phaseError","handler",refreshFollow,now) end
end
local nextTick=0
update:SetScript("OnUpdate",function()
    local now=GetTime()
    if now<nextTick then return end
    nextTick=now+.04
    Clock.Refresh()
end)
function Clock.Current(slot) return slots[slot] end
function Clock.Start(r,m,start,finish,preview,estimated,derived)
    local now=GetTime()
    local slot=r.slot
    if not display[slot] or not (start<=now+.1 and finish>now and finish>start) then return end
    local s={enc=ns.enc,derived=derived,rule=r,m=m,start=start,finish=finish,duration=finish-start,preview=preview,
        nextDigit=4,passed=0,color=r.color or {.23,.85,1},
        estimated=estimated,label=((r.duration or estimated) and "~" or "")..ns.L.phase[r.label]}
    if not permitted(slot,s) then note(slot,"disabled");return end
    local prior=slots[slot]
    if prior and prior.finish>now and not preview then
        if (prior.rule.priority or 0)>(r.priority or 0) then note(slot,"priority");return end
        if prior.rule==r and math.abs(start-prior.start)<.15 then return prior end
    end
    if prior then Clock.Stop(slot,prior,"replaced") end
    slots[slot]=s
    if not preview then note(slot,"start") end
    nextTick=0;update:Show();safeTick(slot,s,now)
    if slots[slot]==s then return s end
end
local sampleRing={slot="ring",label="out",danger=true}
local sampleBar={slot="wave",label="walls",marks={1,3,5,7},color={.97,.65,.18}}
function Clock.Preview()
    if ns.enc or not ns.db.enabled or ns.LayoutLocked() then return end
    local now=GetTime()
    Clock.Start(sampleRing,nil,now,now+8,true)
    Clock.Start(sampleBar,nil,now,now+8,true)
end
function Clock.Edit(on)
    if on then Clock.Preview()
    else
        for _,k in ipairs({"ring","wave"}) do
            if slots[k] and slots[k].preview then Clock.Stop(k) end
        end
    end
end
function Clock.CheckPosition()
    if not ns.unlocked or not ns.editBar then return end
    local function box(name)
        local f=ns.Anchor(name)
        if not f then return end
        local x,y=f:GetCenter()
        if not x or not y then return end
        local k=f:GetScale()
        return x*k,y*k,f:GetWidth()*k/2,f:GetHeight()*k/2
    end
    for _,name in ipairs({"ring","wave"}) do
        local x,y,w,h=box(name)
        if x then
            for other in pairs(ns.db.anchors) do
                if other~=name then
                    local a,b,u,v=box(other)
                    if a and math.abs(a-x)<w+u and math.abs(b-y)<h+v then
                        ns.editBar.hint:SetText(ns.L.phaseClash);return
                    end
                end
            end
        end
    end
    ns.editBar.hint:SetText(ns.L.editHint)
end
end

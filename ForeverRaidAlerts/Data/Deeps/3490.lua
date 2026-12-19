local _, ns = ...
ns.DefineBoss(3490, function(lib)
    local function T(zh, en) return { zh = zh, en = en } end
    local WIN = "深穴窗口-1.6.6.json"
    local MAP = 3052

    -- 3490 Sonya Darkhallow. Enveloping Shadows (3.0 s, at about 75, 50 and 25 percent health) starts every clock again. Shadow Barrage has the same cast time: the
    -- module below tells them apart (方案 1.6.6 sections 9 to 13). Forceful Kick is always followed by Shadow Strike 1.2 s later, Blink by Fan of Knives 0.5 s
    -- later: one alert for each pair.
    local beam = T("渡鸦印记：激光追你就持续跑，别穿过人群。其他人避开光束。", "Mark of the Raven. Keep moving if pursued and keep the beam away from allies. Others move out.")
    local intermission = T("准备转阶段", "Intermission")
    local boss = {
        id = 3490, map = MAP, zh = "索尼娅·暗影之谷", en = "Sonya Darkhallow",
        milestones = {
            [1] = { npc = 259912, solo = true, { 75, "shroud", intermission },
                { 50, "shroud", intermission },
                { 25, "shroud", intermission } },
        },
        targets = { avatar = { "avatar", 1292836 } },
        recog = {
            quietGuess = true,
            drives = { "shroud", "barrage", "kick", "knives", "raven", "avatar" },
            longAfter = 1.0,                   -- engineering: a cast still running after this is a 3.0 s cast (the others last 0.5 s)
            halfDur = { 0.35, 0.85 },          -- measured: 0.5 s (Kick, Strike, Fan of Knives)
            pair = { 0.6, 1.7 },               -- Kick to Strike: 0.8 to 1.6 s
            first = 35.0,                      -- engineering: no Enveloping Shadows before this (earliest 37.2)
            tentative = 25.0, sure = 56.5,     -- engineering: a new one this long after an unconfirmed / a confirmed one (shortest real gap 57.0)
            seq = { { 6.0, 8.0 }, { 12.6, 15.3 }, { 18.7, 22.2 } },        -- the three Barrages after it (measured 6.3 to 7.8, 12.9 to 15.0, 19.0 to 21.9)
            raven1 = { 35.5, 38.8 },           -- the first Mark of the Raven after it (measured 36.5 to 37.8): the caster is an effigy
            kickOk = { 39.5, 42.5 }, kickShift = { 31.5, 35.5 }, kickMid = 40.7, shiftPad = 0.7,       -- the first Kick after it (measured 40.0 to 41.4); in the second range the first Barrage was taken for it
            after = {          -- measured: starts after the start of Enveloping Shadows
                barrage = { { 6.3, 7.8 }, { 12.9, 15.0 }, { 19.0, 22.0 } },
                kick = { { 39.9, 41.6 }, { 60.5, 63.2 }, { 81.2, 92.4 }, { 102.0, 112.0 }, { 122.6, 132.6 }, { 143.8, 154.3, true, 0 }, { 164.0, 176.0 }, { 184.0, 198.0 }, { 204.0, 221.0 }, { 224.0, 243.0 } },
                knives = { { 45.4, 47.2 }, { 75.7, 78.3 }, { 106.3, 114.5 }, { 137.0, 144.8, true, 0 }, { 167.2, 176.0 }, { 197.0, 208.0 }, { 227.0, 240.0 } },
                raven = { { 36.4, 38.0 }, { 61.7, 66.0 }, { 87.2, 99.2 }, { 112.5, 124.5 }, { 139.0, 146.6, true, 0 }, { 163.0, 172.3 }, { 188.0, 198.0 }, { 213.0, 224.0 } },
            },
            shroudNext = { 56.9, 127.6 }, phases = 3,
            kickGap0 = { 15.6, 16.7 }, kickGap = { 20.4, 22.7 },      -- measured: Kick to the next Kick before the first and after any Enveloping Shadows
            avatarAfter = { 30.1, 31.3 }, avatarEarly = { 22.4, 31.3 },        -- measured after the third one; the early window holds while the anchor is not confirmed
        },
        brief = {
            TANK = {
                beam,
                T("强力踢击会击退，背靠墙站；紧接着暗影打击破甲 95%，另一名坦克立刻嘲讽。", "Forceful Kick knocks back, so stand against a wall. Shadow Strike follows at once and removes 95% of armour, so the other tank taunts immediately."),
                T("隐身约 22 秒，现身后接住首领。第三次过场结束后，等化身出现再分坦，注意换坦。", "After the third intermission, one tank keeps Sonya and one takes Avatar when it arrives, ready to swap."),
            },
            HEALER = {
                beam,
                T("笼罩之影期间全团每秒受伤约 22 秒，占承伤约三分之一，留团队冷却。", "Enveloping Shadows hurts the whole raid every second for about 22 seconds, about a third of all damage taken. Save raid cooldowns for it."),
                T("刀扇后注意 15 秒流血。第三次过场结束、化身出现后，治疗被暗影法球击中的队员。", "Fan of Knives leaves a 15 sec bleed. When Avatar arrives after intermission three, heal through orb hits."),
            },
            DAMAGER = {
                beam,
                T("笼罩之影期间躲开三次暗影弹幕和地上的暗影之池，避开会定身的黑夜陷阱。", "During Enveloping Shadows avoid the three Shadow Barrages, the pools they leave and the traps that root you."),
                T("闪现后躲开刀扇。第三次过场后等化身出现再转火，此时首领减伤 99%。", "Dodge Fan of Knives after Blink. Switch to Avatar when it arrives, as Sonya takes 99% less damage."),
            },
        },
        mechs = {
            { key = "shroud", spell = 1292989, zh = "笼罩之影", en = "Enveloping Shadows", kind = "list",
              times = { { 37.1, 76.3, true }, { 97.7, 165.6, true }, { 154.7, 286.5, true } }, stage = "marker", bar = false, text = true, sound = true, sev = 3, say = { HEALER = "aesoon", ALL = "phasechange" },
              src = WIN, n = 22,
              act = { TANK = T("首领隐身，准备重新接住", "The boss hides, get ready to pick it up again"), HEALER = T("开团队冷却", "Use raid cooldowns"), DAMAGER = T("跟团移动，躲三次弹幕", "Move with the raid and dodge three Barrages") } },
            { key = "barrage", spell = 1305053, zh = "暗影弹幕", en = "Shadow Barrage", kind = "list", times = {},
              bar = true, text = true, sound = true, sev = 2, voice = "watchstep", src = WIN, n = 22,
              act = { ALL = T("离开落点和暗影之池", "Leave the impact and the pool") } },
            { key = "kick", spell = 1292753, zh = "强力踢击", en = "Forceful Kick", kind = "list",
              times = { { 15.3, 16.1 }, { 31.1, 32.5 }, { 46.8, 47.6 }, { 62.8, 63.0, true }, { 81.1, 81.2, true }, { 84.6, 86.2 }, { 89.8, 146.3, true }, { 111.0, 166.9, true }, { 136.0, 211.5, true }, { 161.1, 232.1, true }, { 182.0, 252.7, true }, { 221.1, 273.3, true }, { 247.3, 299.8, true }, { 268.2, 320.4, true }, { 290.9, 327.6, true } }, bar = true, text = true, sound = true, sev = 2, say = { TANK = "slamincoming" }, role = { TANK = true, HEALER = true },
              src = WIN, n = 22,
              act = { TANK = T("背靠墙，暗影打击后换坦", "Back to a wall, swap after Shadow Strike"), HEALER = T("盯住坦克，暗影打击破甲", "Watch the tank, Shadow Strike removes armour") } },
            { key = "knives", spell = 1292396, zh = "刀扇", en = "Fan of Knives", kind = "list",
              times = { { 20.5, 21.6 }, { 45.9, 46.9 }, { 70.9, 73.1, true }, { 87.6, 122.7, true }, { 121.8, 175.4, true }, { 165.2, 218.1, true }, { 202.0, 251.2, true }, { 232.4, 314.8, true }, { 282.7, 321.9, true }, { 313.1, 329.7, true }, { 337.0, 363.0, true }, { 364.0, 396.0, true }, { 397.0, 430.0, true } }, bar = true, text = true, sound = true, sev = 2, say = { HEALER = "aesoon" },
              src = WIN, n = 22,
              act = { ALL = T("若首领闪现，离开落点", "Move away if the boss blinks"), HEALER = T("若首领闪现，留意流血的人", "Watch for a bleed if the boss blinks") } },
            { key = "raven", spell = 1308915, zh = "渡鸦印记", en = "Mark of the Raven", kind = "list", times = {},
              caution = 4, prepare = T("留意雕像激光，准备跑开", "Watch for the statue beam"),
              bar = true, text = true, sound = true, sev = 2, voice = "beamincoming", src = WIN, n = 22,
              act = { ALL = T("激光追你就跑，别穿人群；其他人躲开光束", "Keep running if chased. Do not cross the group. Others sidestep.") } },
            { key = "avatar", spell = 1292836, zh = "复仇化身", en = "Avatar of Vengeance", kind = "list", times = {},
              bar = true, text = true, sound = true, sev = 3, say = { TANK = "mobsoon", HEALER = "aesoon", DAMAGER = "mobsoon" }, src = WIN, n = 17,
              act = { TANK = T("准备接化身，注意换坦", "Avatar incoming. Get ready to pick it up and swap."), HEALER = T("准备抬化身坦克和中法球的队员", "Avatar incoming. Get ready to heal the Avatar tank and anyone hit by orbs."), DAMAGER = T("化身出现后立即转火", "Switch once the avatar appears.") } },
        },
    }
    local DEF_MIN_DUR, EPS, REPLACE, STOP_GRACE, bossLevel = lib.DEF_MIN_DUR, lib.EPS, lib.REPLACE, lib.STOP_GRACE, lib.bossLevel
    local duration, emit, isCastEvent, later, note = lib.duration, lib.emit, lib.isCastEvent, lib.later, lib.note
    local qAdvance, qAppend, qClear, tokenOK, tokenStart = lib.qAdvance, lib.qAppend, lib.qClear, lib.tokenOK, lib.tokenStart
    local within = lib.within

    -- 3490 Sonya Darkhallow. Enveloping Shadows, Shadow Barrage and the Mark of the Raven of the effigies are all casts of 3.0 s. The anchor (the start of Encroaching
    -- Shadows, st.A) is taken provisionally from the first such cast that can be one, and confirmed or corrected by what follows it: three more starts at the offsets of
    -- the Barrages, or the first Forceful Kick (two casts of 0.5 s of one unit). A unit that was seen casting a Kick is the boss; one that casts while the name plate
    -- of the boss does not, or at the offset of the first Mark of the Raven after a confirmed anchor, is an effigy.

    local R3490 = { name = "3490", trial = "recast" }
    local mod3490 = {}

    function mod3490.init(r)
        r.s = { tok = {}, tag = {}, half = {}, seq = {}, open = {}, A = nil, conf = false, aUnit = nil, n = 0, gen = 0, lastPair = nil }
    end

    local function avatar3490(r, verdict)
        local rc, st = r.rc, r.s
        local w = (st.conf or st.firstBarrage) and rc.avatarAfter or rc.avatarEarly
        if st.A + w[2] <= ns.Now() then return end
        qAppend(r, R3490, "avatar", verdict, "a" .. st.gen .. (st.conf and "c" or "t"), st.A, { w }, REPLACE)
    end

    -- Everything is counted from the anchor again. pad: the anchor was worked out from a Kick and may be that much off.
    local function plan3490(r, verdict, pad)
        local rc, st = r.rc, r.s
        st.gen = st.gen + 1
        local ph = "s" .. st.gen
        for _, key in ipairs({ "barrage", "kick", "knives", "raven" }) do
            local offs = {}
            for i, o in ipairs(rc.after[key]) do
                -- Do not let the extra uncertainty alone mute a measured warning.
                local extra = math.min(pad or 0, math.max(0, (12 - (o[2] - o[1])) / 2))
                offs[i] = { o[1] - extra, o[2] + extra, o[3], o[4] }
            end
            -- On a new phase discard the old tail. A correction of this same phase must keep already played rounds.
            if verdict == "tentative" or verdict == "late" then qClear(r, R3490, key, verdict, st.A) end
            qAppend(r, R3490, key, verdict, ph, st.A, offs, REPLACE)
        end
        local count = st.n + (st.conf and 0 or 1)
        if count < rc.phases then
            qAppend(r, R3490, "shroud", verdict, ph, st.A, { rc.shroudNext }, REPLACE)
            qClear(r, R3490, "avatar", verdict, st.A)
        elseif count == rc.phases then
            qClear(r, R3490, "shroud", verdict, st.A)
            avatar3490(r, verdict)
        end
    end

    local function confirm3490(r, s, verdict, pad)
        local st = r.s
        local same = st.A ~= nil and math.abs(st.A - s) < 0.05
        if same and st.conf then return end
        if not st.conf or not same then st.n = st.n + 1 end
        st.A, st.conf = s, true
        if st.n >= r.rc.phases and ns.enc and ns.enc.boss == boss then ns.enc.stagesOver = true end
        if same then
            note(r, R3490, "shroud", verdict, s)
            if st.n == r.rc.phases then avatar3490(r, verdict) end
        else plan3490(r, verdict, pad) end
    end

    -- Whether two casts were seen on the same token.
    local function shared(a, b)
        for u in pairs(a.units) do if b.units[u] then return true end end
        return false
    end

    -- One cast of 3.0 s with every token it was seen on (x.units).
    local function decide3490(r, x)
        local rc, st = r.rc, r.s
        local s, d, tag, unit = x.s, st.A and x.s - st.A or nil, nil, nil
        for u in pairs(x.units) do
            if st.tag[u] == "boss" or tag == nil then tag = st.tag[u] or tag end
            if unit == nil or u:find("^nameplate") then unit = u end
        end
        local function mark(t) tag = t; for u in pairs(x.units) do st.tag[u] = t end end
        if tag ~= nil then mark(tag)
        else      -- the name plate of the boss is on the screen and was not seen casting now: most likely an effigy, or the start was missed on the plate
            for u, t in pairs(st.tag) do if t == "boss" and not x.units[u] and u:find("^nameplate") then x.weak = true end end
            if st.conf and within(d, rc.raven1) then mark("effigy") end
        end
        if tag == "effigy" or x.weak then note(r, R3490, "raven", "effigy", s) end
        if tag == "effigy" then return end
        local seq = {}
        for _, y in ipairs(st.seq) do if s - y.s <= rc.seq[3][2] + 1 then seq[#seq + 1] = y end end
        seq[#seq + 1] = x
        st.seq = seq
        -- three casts at the offsets of the Barrages after a fourth: that one was Enveloping Shadows. A doubtful one needs a token that saw all four.
        local function isBoss(y) for u in pairs(y.units) do if st.tag[u] == "boss" then return true end end return false end
        local best
        for _, y in ipairs(seq) do
            if within(s - y.s, rc.seq[3]) then
                local function complete(u)      -- u = a token that saw all four, nil = any
                    local one, two
                    for _, z in ipairs(seq) do
                        if u == nil or z.units[u] then
                            one = one or within(z.s - y.s, rc.seq[1])
                            two = two or within(z.s - y.s, rc.seq[2])
                        end
                    end
                    return one and two
                end
                local found = not y.weak and complete()
                if y.weak then for u in pairs(y.units) do found = found or x.units[u] and complete(u) end end
                if found and (not best or (isBoss(y) and not isBoss(best))) then best = y end
            end
        end
        if best and not (st.conf and best.s - st.A < rc.sure) then
            if best.weak then for u in pairs(best.units) do if x.units[u] then st.tag[u] = "boss" end end end
            confirm3490(r, best.s, "sequence")
            return
        end
        -- a doubtful cast and another one on the same token at the offset of the first Barrage: an effigy never casts that fast, so the phase began with the doubtful one
        for _, y in ipairs(seq) do
            if y.weak and shared(y, x) and within(s - y.s, rc.seq[1]) and y.s >= rc.first - EPS
                and (st.A == nil or y.s - st.A >= (st.conf and rc.sure or rc.tentative) - EPS) then
                if st.A and not st.conf and st.tag[st.aUnit or ""] == "boss" then st.n = st.n + 1 end
                for u in pairs(y.units) do if x.units[u] then st.tag[u] = "boss"; unit = u end end
                st.A, st.conf, st.aUnit = y.s, false, unit
                plan3490(r, "late")
                return
            end
        end
        if x.weak then return end
        local fresh
        if not d then fresh = s >= rc.first - EPS
        elseif st.conf then fresh = d >= rc.sure - EPS
        else
            -- A returning plate is a new token, not a new phase during the same volley.
            for _, window in ipairs(rc.seq) do if within(d, window) then return end end
            fresh = d >= rc.tentative - EPS or (tag == "boss" and st.aUnit ~= unit and st.tag[st.aUnit or ""] ~= "boss")
        end
        if not fresh then return end
        if st.A and not st.conf and st.tag[st.aUnit or ""] == "boss" then st.n = st.n + 1 end      -- the one before was cast by the boss: it counts although nothing confirmed it
        st.A, st.conf, st.aUnit, st.firstBarrage = s, false, unit, nil
        emit(r, R3490, "shroud", "long", nil, "live", s)
        plan3490(r, "tentative")
    end

    -- The same cast arrives once for the name plate and once for target or focus: the tokens are collected first, then the cast is judged once.
    local function long3490(r, unit, c)
        local st = r.s
        for _, x in ipairs(st.open) do
            if math.abs(x.s - c.s) <= 0.05 and not (unit:find("^nameplate") and x.plate and x.plate ~= unit) then
                x.units[unit] = true
                if unit:find("^nameplate") then x.plate = unit end
                return
            end
        end
        local x = { s = c.s, units = { [unit] = true }, plate = unit:find("^nameplate") and unit or nil }
        st.open[#st.open + 1] = x
        later(r, 0.1, function(rr)
            for i, y in ipairs(rr.s.open) do if y == x then table.remove(rr.s.open, i); break end end
            if next(x.units) ~= nil then decide3490(rr, x) end
        end)
    end

    local function half3490(r, unit, s)
        local rc, st = r.rc, r.s
        -- With a readable opener the second Fan competes with the first phase.
        -- Keep its bar, then wait for a half-second cast, before the third Kick.
        if st.fan and not st.A and within(s, st.fan) then
            st.fan = nil
            emit(r, R3490, "knives", "short", nil, "live", s)
            return
        end
        local p = st.half[unit]
        st.half[unit] = s
        if not p or not within(s - p, rc.pair) then return end
        st.half[unit] = nil
        if st.tag[unit] ~= "boss" then st.tag[unit] = "boss" end
        if st.lastPair ~= nil and p - st.lastPair < 5.0 then return end      -- the same pair on another token
        st.lastPair = p
        if not st.A and p >= 30 and p < rc.first and not st.fan then
            local nextFan = lib.qGet(r, "knives").items[2]
            nextFan.lowRate = true
            st.fan = { nextFan.e - 0.2, r.boss.byKey.kick.times[3][1] - 0.05 }
            lib.qSubmit(r, R3490, "knives", "blink", p)
        end
        local d = st.A and p - st.A or nil
        if d and not st.conf and within(d, rc.kickShift) then confirm3490(r, p - rc.kickMid, "kick", rc.shiftPad)
        elseif d and not st.conf and within(d, rc.kickOk) then confirm3490(r, st.A, "kick") end
        if d and not st.conf then note(r, R3490, "kick", "unplaced", p); return end      -- the anchor is not sure: a Kick of the phase before moves nothing
        qAdvance(r, R3490, "kick", "pair", p, d and rc.kickGap or rc.kickGap0, { rounds = 1 })
    end

    function mod3490.cast(r, short, unit, guid, hostile, level)
        local rc, st = r.rc, r.s
        if not isCastEvent(short) or not tokenOK(unit) or not bossLevel(r, short, hostile, level) then return end
        local now = GetTime()
        if short == "START" then
            local c = tokenStart(r, unit, guid, 3.0 + DEF_MIN_DUR)
            if c then
                -- Even a fleeting plate helps time the forecast. It cannot confirm a phase.
                if st.A and not st.conf and st.n + 1 == rc.phases and not st.firstBarrage and within(c.s - st.A, rc.seq[1]) then
                    st.firstBarrage = true
                    avatar3490(r, "barrage")
                end
                later(r, rc.longAfter, function(rr)
                    if rr.s.tok[unit] == c then long3490(rr, unit, c) end
                end)
            end
            return
        end
        local c = st.tok[unit]
        if not c then return end
        if short == "SUCCEEDED" then
            if guid ~= nil and c.guid ~= nil and guid ~= c.guid then return end
            local s = duration(c, now, rc.halfDur)
            if now - c.t < rc.halfDur[1] then return end
            st.tok[unit] = nil
            if s then half3490(r, unit, s) end
        elseif now - c.t >= STOP_GRACE then
            st.tok[unit] = nil
        end
    end

    function mod3490.tokenGone(r, unit)
        local st = r.s
        st.tok[unit], st.tag[unit], st.half[unit] = nil, nil, nil
        for _, l in ipairs({ st.seq, st.open }) do for _, y in ipairs(l) do y.units[unit] = nil end end      -- the token shows another unit from now on
        if st.aUnit == unit then st.aUnit = nil end
    end
    -- Contact can affect bystanders. It never proves the beam is tracking you.
    -- Let the game handle the independent personal sound, including in combat.
    local contact = T("快跑，离开激光", "Move out of the beam now")
    local function checkBeam(e)
        local data = C_UnitAuras.GetPlayerAuraBySpellID(1310753)
        if issecretvalue and issecretvalue(data) then return end
        if data == nil then
            if C_Secrets and C_Secrets.ShouldAurasBeSecret and ns.pub(C_Secrets.ShouldAurasBeSecret()) == false
                and C_Secrets.ShouldSpellAuraBeSecret and ns.pub(C_Secrets.ShouldSpellAuraBeSecret(1310753)) == false then
                e.beamContact = nil
            end
            return
        end
        if type(data) ~= "table" or not canaccesstable or ns.pub(canaccesstable(data)) ~= true then return end
        if ns.pub(data.spellId) ~= 1310753 or ns.pub(data.isHarmful) ~= true then return end
        local id = ns.pub(data.auraInstanceID)
        local current = type(id) == "number" and id > 0 and id or true
        local prev = e.beamContact
        e.beamContact = current
        if prev and (prev == current or prev == true or current == true) then return end
        local now = ns.Now()
        if now < (e.beamNext or 0) then return end
        e.beamNext = now + 3
        ns.Text(ns.LT(contact), 3, "raven")
        ns.Out("raven", 0, "text", "show", "contact")
    end
    ns.On("UNIT_AURA", function(_, unit)
        local e = ns.enc
        if not e or e.boss ~= boss or ns.pub(unit) ~= "player" or not ns.db.enabled then return end
        if ns.MechOn(boss, boss.byKey.raven, "text") and ns.RoleOK(boss.byKey.raven)
            and C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID then pcall(checkBeam, e) end
    end)
    return boss, mod3490
end)

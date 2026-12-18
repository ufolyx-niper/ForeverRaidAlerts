local _, ns = ...
ns.DefineBoss(3485, function(lib)
    local function T(zh, en) return { zh = zh, en = en } end
    local WIN = "深穴窗口-1.6.6.json"
    local MAP = 3052

    -- 3485 Torment of the Sayaad (Ravus and Darlissa). Passion Nova and Ravish run on a clock of each boss: slot 1 is the boss that cast it first.
    -- Love Crazed and Heartbreak are what a missed Primal Attraction leads to: no alert of their own.
    local boss = {
        id = 3485, map = MAP, zh = "萨亚德的折磨", en = "Torment of the Sayaad",
        roster = { { zh = "拉弗斯", en = "Ravus" }, { zh = "达莉莎", en = "Darlissa" } },
        recog = {
            quietGuess = true,
            drives = { "nova", "nova2", "ravish", "ravish2" },
            novaDur = { 1.7, 2.4 }, novaGap = { 17.0, 23.6 }, nova2Gap = { 17.8, 24.4 },        -- measured: cast time 1.94 to 2.18 s; start to the next start of the same boss
            ravishDur = { 0.0, 0.3 }, ravishGap = { 10.5, 18.3 }, ravish2Gap = { 10.5, 18.3 },    -- measured: start and success of Ravish in the same moment (the client may show no event at all: to be checked in the game)
            joinWindow = 0.25,                 -- engineering: a cast on target or focus is the one a name plate reported when it starts within this; two name plates are two casts
            slotMin = { nova = 15.0, ravish = 9.0 },     -- engineering: the same boss does not cast it again sooner
            horizon = 120,                     -- engineering: long tables planned again often: only the rounds of the next two minutes are handed over, the rest follows by itself
        },
        brief = {
            TANK = {
                T("两名首领分开拉，相距 30 码以上，避免队友同时受到两次激情新星。", "Hold the two bosses at least 30 yards apart so that nobody takes two Passion Novas at once."),
                T("每名首领约每 14 秒对当前坦克放一次迷醉，重击，提前开减伤。", "Each boss hits its tank with Ravish about every 14 seconds. Use a defensive before it."),
                T("队友被魅惑走向首领时，带首领远离，碰到首领的队友会被处死。", "Move the boss away from charmed players who walk towards it. A charmed player who reaches the boss is killed."),
            },
            HEALER = {
                T("激情新星打首领 30 码内的人，两名首领各约 20 秒一次，提前抬满。", "Passion Nova hits everyone within 30 yards of its boss, about every 20 seconds for each boss. Top the raid off before it."),
                T("爆炸谢幕每 30 秒点两人，约 6 秒后爆炸，爆炸后先抬点名者附近的人。", "Out With a Bang marks two players every 30 seconds and explodes about 6 seconds later. Heal the players near them first."),
                T("被魅惑的队友会被打，盯住血量，不要让人倒下。", "Charmed teammates are being attacked to free them. Watch their health and keep them alive."),
            },
            DAMAGER = {
                T("爆炸谢幕点到自己时跑到空地，离其他人 15 码以上，爆炸后离开地上的池子。", "When Out With a Bang marks you, run to open ground at least 15 yards from others and leave the pool after it explodes."),
                T("原始吸引每 40 秒魅惑两人走向首领，立刻攻击被魅惑的队友直到解除（按记录推断）。", "Primal Attraction charms two players every 40 seconds. Attack a charmed teammate at once until the charm ends (inferred from the records)."),
                T("远程站在两名首领 30 码外。", "Ranged players stand more than 30 yards from both bosses."),
            },
        },
        mechs = {
            { key = "curtain", spell = 1292397, zh = "爆炸谢幕", en = "Out With a Bang", kind = "list",
              times = { { 15.3, 16.2 }, { 45.5, 46.6 }, { 75.7, 77.3 }, { 106.0, 107.7 }, { 136.2, 138.4 }, { 166.4, 169.3 }, { 196.6, 199.7 }, { 227.7, 230.2 }, { 258.0, 260.6 }, { 288.2, 291.0 }, { 318.5, 321.5 }, { 348.8, 352.2 }, { 379.0, 382.3 }, { 409.3, 412.8 }, { 439.4, 443.2 }, { 471.7, 473.6 }, { 504.0, 504.1, true }, { 534.4, 534.5, true }, { 564.9, 565.0, true }, { 595.3, 595.4, true } }, bar = true, text = true, sound = true, sev = 2, voice = "scattersoon",
              src = WIN, n = 18,
              act = { ALL = T("点名者跑到15码外，其余让开", "Marked players move 15 yards away, others make room"), HEALER = T("爆炸后抬点名者附近的人", "Heal the players near the explosion") } },
            { key = "attraction", spell = 1292375, zh = "原始吸引", en = "Primal Attraction", kind = "list",
              times = { { 25.0, 26.0 }, { 65.3, 67.2 }, { 105.3, 108.5 }, { 145.5, 149.1 }, { 185.7, 190.2 }, { 225.8, 230.2 }, { 265.9, 271.4 }, { 306.1, 312.5 }, { 346.2, 353.7 }, { 386.5, 394.9 }, { 426.8, 435.9 }, { 466.8, 468.8 }, { 508.8, 508.9, true }, { 549.1, 549.2, true }, { 589.2, 589.3, true } }, bar = true, text = true, sound = true, sev = 3, say = { TANK = "findmc", DAMAGER = "findmc" },
              src = WIN, n = 18,
              act = { TANK = T("带首领远离被魅惑的队友", "Move the boss away from charmed teammates"), HEALER = T("盯住被魅惑的队友", "Watch the charmed teammates"),
                      DAMAGER = T("攻击被魅惑的队友直到解除", "Attack charmed teammates until the charm ends") } },
            { key = "nova", spell = 1293180, ownName = true, zh = "激情新星 1", en = "Passion Nova 1", kind = "list",
              times = { { 15.8, 20.3 }, { 35.2, 39.3 }, { 53.4, 60.8 }, { 71.5, 81.7 }, { 89.7, 101.9, true }, { 110.3, 124.3, true }, { 128.4, 145.0, true }, { 146.6, 164.5, true }, { 167.1, 185.1, true }, { 190.1, 205.2, true }, { 212.0, 224.0 }, { 233.7, 244.7 }, { 251.5, 264.2, true }, { 269.8, 286.0, true }, { 288.1, 307.9, true }, { 306.3, 328.5, true }, { 324.6, 346.8, true }, { 344.0, 367.5, true }, { 362.3, 386.9, true }, { 392.7, 407.6, true }, { 411.0, 427.1, true }, { 431.6, 445.6, true }, { 452.2, 466.3, true }, { 471.7, 488.2, true }, { 506.4, 506.5, true }, { 525.9, 526.0, true }, { 547.8, 547.9, true }, { 568.5, 568.6, true }, { 589.4, 589.5, true } }, bar = true, text = false, sound = true, sev = 2, say = { HEALER = "aesoon" },
              src = WIN, n = 18,
              act = { HEALER = T("提前抬满", "Top the raid off"), ALL = T("离首领30码以上", "Stay 30 yards from the boss") } },
            { key = "nova2", spell = 1293180, ownName = true, zh = "激情新星 2", en = "Passion Nova 2", kind = "list",
              times = { { 16.0, 20.8 }, { 36.5, 42.5 }, { 54.7, 63.2 }, { 72.9, 83.8 }, { 94.8, 105.7 }, { 113.2, 127.5, true }, { 132.6, 149.3, true }, { 154.3, 171.2, true }, { 173.9, 191.4, true }, { 193.4, 210.8, true }, { 213.8, 230.2, true }, { 232.3, 250.9, true }, { 251.7, 273.9, true }, { 273.6, 293.2, true }, { 294.2, 312.5, true }, { 312.4, 331.9, true }, { 331.9, 353.7, true }, { 352.5, 371.9, true }, { 373.4, 390.0, true }, { 394.1, 411.8, true }, { 416.0, 433.5, true }, { 435.5, 452.8, true }, { 453.7, 463.9 }, { 475.6, 483.4, true }, { 504.0, 504.1, true }, { 522.3, 522.4, true }, { 543.0, 543.1, true }, { 562.4, 562.5, true }, { 583.1, 583.2, true } }, bar = true, text = false, sound = true, sev = 2, say = { HEALER = "aesoon" },
              src = WIN, n = 18,
              act = { HEALER = T("提前抬满", "Top the raid off"), ALL = T("离首领30码以上", "Stay 30 yards from the boss") } },
            { key = "ravish", spell = 1292465, ownName = true, zh = "迷醉 1", en = "Ravish 1", kind = "list",
              times = { { 10.5, 14.5 }, { 22.7, 26.9 }, { 33.7, 41.3 }, { 47.1, 54.7 }, { 58.4, 69.4 }, { 71.2, 84.1, true }, { 83.6, 97.3, true }, { 97.4, 110.8, true }, { 110.0, 124.3, true }, { 123.4, 138.3, true }, { 138.5, 152.9, true }, { 149.7, 166.3, true }, { 161.9, 179.2, true }, { 176.5, 194.9, true }, { 187.4, 208.2, true }, { 202.0, 218.8, true }, { 214.2, 232.2, true }, { 228.8, 245.5, true }, { 241.0, 261.3, true }, { 254.4, 273.5, true }, { 265.3, 286.9, true }, { 277.5, 301.5, true }, { 290.9, 313.7, true }, { 304.3, 327.2, true }, { 315.3, 341.8, true }, { 328.7, 352.7, true }, { 340.9, 366.2, true }, { 351.8, 380.8, true }, { 366.4, 393.0, true }, { 381.0, 407.6, true }, { 392.0, 423.4, true }, { 405.3, 438.0, true }, { 420.0, 450.2, true }, { 434.6, 462.3, true }, { 449.7, 474.5, true }, { 461.4, 489.0, true }, { 473.5, 473.6, true }, { 486.9, 487.0, true }, { 501.5, 501.6, true }, { 516.2, 516.3, true }, { 528.3, 528.4, true }, { 539.3, 539.4, true }, { 551.5, 551.6, true }, { 562.4, 562.5, true }, { 573.4, 573.5, true }, { 588.0, 588.1, true } }, bar = true, text = false, sound = true, sev = 1, say = { TANK = "slamincoming" }, role = { TANK = true, HEALER = true },
              src = WIN, n = 18,
              act = { TANK = T("开减伤", "Use a defensive"), HEALER = T("抬满坦克", "Top the tanks off") } },
            { key = "ravish2", spell = 1292465, ownName = true, zh = "迷醉 2", en = "Ravish 2", kind = "list",
              times = { { 11.1, 15.7 }, { 23.0, 30.3 }, { 35.2, 43.7 }, { 48.1, 61.0, true }, { 59.0, 75.6, true }, { 71.2, 87.8, true }, { 84.5, 103.6, true }, { 99.1, 119.4, true }, { 111.2, 134.4, true }, { 125.8, 147.4, true }, { 139.8, 162.0, true }, { 152.0, 177.7, true }, { 164.1, 188.7, true }, { 176.2, 202.1, true }, { 189.6, 219.1, true }, { 205.3, 232.5, true }, { 218.6, 247.1, true }, { 232.1, 260.6, true }, { 244.1, 275.6, true }, { 256.2, 287.4, true }, { 270.7, 300.8, true }, { 284.1, 311.7, true }, { 296.2, 323.9, true }, { 312.0, 337.3, true }, { 322.9, 350.0, true }, { 337.4, 363.4, true }, { 350.7, 375.5, true }, { 364.1, 387.2, true }, { 376.1, 401.8, true }, { 394.8, 414.0, true }, { 406.8, 427.4, true }, { 420.1, 439.5, true }, { 435.8, 450.5, true }, { 447.8, 462.7, true }, { 461.6, 474.3, true }, { 478.0, 488.2, true }, { 490.2, 499.2, true }, { 513.7, 513.8, true }, { 527.1, 527.2, true }, { 541.7, 541.8, true }, { 555.1, 555.2, true }, { 569.7, 569.8, true }, { 580.7, 580.8, true }, { 595.3, 595.4, true } }, bar = true, text = false, sound = true, sev = 1, say = { TANK = "slamincoming" }, role = { TANK = true, HEALER = true },
              src = WIN, n = 18,
              act = { TANK = T("开减伤", "Use a defensive"), HEALER = T("抬满坦克", "Top the tanks off") } },
        },
    }
    local DEF_MIN_DUR, EPS, STOP_GRACE, bossLevel, duration = lib.DEF_MIN_DUR, lib.EPS, lib.STOP_GRACE, lib.bossLevel, lib.duration
    local isCastEvent, later, note, qAdvance, qGet = lib.isCastEvent, lib.later, lib.note, lib.qAdvance, lib.qGet
    local tokenOK, tokenStart = lib.tokenOK, lib.tokenStart

    -- 3485 Torment of the Sayaad. Both bosses cast Passion Nova (2.0 s) and Ravish (start and success at once) on a clock of their own. A boss is told by its name plate:
    -- the plate that was seen casting a key keeps its slot until the plate goes; without one the slot follows from the time (the last cast, then the nearer window).

    local R3485 = { name = "3485", trial = "recast" }
    local mod3485 = {}

    function mod3485.init(r)
        r.s = { tok = {}, nova = { last = {}, map = {}, seen = {} }, ravish = { last = {}, map = {}, seen = {} } }
    end

    local function slotOf(r, key, K, s)
        local free = {}
        for i = 1, 2 do if K.last[i] == nil or s - K.last[i] >= r.rc.slotMin[key] - EPS then free[#free + 1] = i end end
        if #free < 2 then return free[1] end
        if K.last[1] == nil and K.last[2] == nil then return 1 end
        -- both are possible: a slot that belongs to another plate on the screen is the other boss, then the nearer window
        for _, i in pairs(K.map) do return 3 - i end
        local best, bd
        for i, name in ipairs({ key, key .. "2" }) do
            for _, it in ipairs(qGet(r, name).items) do
                local d = math.abs(s - (it.e + it.l) / 2)
                if not bd or d < bd then best, bd = i, d end
            end
        end
        return best or 1
    end

    local LATE3485 = 1.0      -- engineering: a name plate reports a cast at most this long after target or focus did

    -- The same cast: the same readable cast id, or (when one of the two has none) target or focus next to a name plate within joinWindow. Two name plates
    -- without readable ids are two casts.
    local function same3485(r, x, plate, s, guid)
        if guid ~= nil and x.guid ~= nil then return guid == x.guid and math.abs(x.s - s) <= LATE3485 end
        return (not plate or not x.plate) and math.abs(x.s - s) <= r.rc.joinWindow + EPS
    end

    local function count3485(r, key, unit, plate, s, guid)
        local K = r.s[key]
        for _, x in ipairs(K.seen) do
            if same3485(r, x, plate, s, guid) and (not plate or K.map[unit] == nil or K.map[unit] == x.slot or guid ~= nil and guid == x.guid) then
                if plate and K.map[unit] == nil then      -- counted on target first: the plate belongs to that boss
                    for u, i in pairs(K.map) do if i == x.slot then K.map[u] = nil end end
                    K.map[unit], x.plate = x.slot, true
                end
                return
            end
        end
        local slot = plate and K.map[unit] or slotOf(r, key, K, s)
        if slot == nil then note(r, R3485, key, "noslot", s); return end
        if K.last[slot] ~= nil and s - K.last[slot] < r.rc.slotMin[key] - EPS then note(r, R3485, key, "early", s); return end
        K.last[slot] = s
        K.seen = { { s = s, slot = slot, plate = plate, guid = guid }, K.seen[1] }
        if plate then
            for u, i in pairs(K.map) do if i == slot then K.map[u] = nil end end
            K.map[unit] = slot
        end
        local name = slot == 1 and key or key .. "2"
        qAdvance(r, R3485, name, "cast", s, r.rc[name .. "Gap"])
    end

    -- A cast seen on target or focus waits until a name plate had the time to report it: only the plate tells which boss it is.
    local function hit3485(r, key, unit, s, guid)
        if unit:find("^nameplate") then count3485(r, key, unit, true, s, guid)
        else later(r, LATE3485 + 0.05, function(rr) count3485(rr, key, unit, false, s, guid) end) end
    end

    function mod3485.cast(r, short, unit, guid, hostile, level)
        local rc, st = r.rc, r.s
        if not isCastEvent(short) or not tokenOK(unit) or not bossLevel(r, short, hostile, level) then return end
        if short == "START" then tokenStart(r, unit, guid, rc.novaDur[2] + DEF_MIN_DUR); return end
        local c, now = st.tok[unit], GetTime()
        if not c then return end
        if short == "SUCCEEDED" then
            if guid ~= nil and c.guid ~= nil and guid ~= c.guid then return end
            local nova, ravish = duration(c, now, rc.novaDur), duration(c, now, rc.ravishDur)
            if not nova and not ravish then return end
            st.tok[unit] = nil
            local id = guid or c.guid
            if nova then hit3485(r, "nova", unit, nova, id) else hit3485(r, "ravish", unit, ravish, id) end
        elseif now - c.t >= STOP_GRACE then
            st.tok[unit] = nil
        end
    end

    function mod3485.tokenGone(r, unit)
        local st = r.s
        st.tok[unit], st.nova.map[unit], st.ravish.map[unit] = nil, nil, nil
    end
    return boss, mod3485
end)

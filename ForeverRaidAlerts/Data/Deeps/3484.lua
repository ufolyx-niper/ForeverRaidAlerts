local _, ns = ...
ns.DefineBoss(3484, function(lib)
    local function T(zh, en) return { zh = zh, en = en } end
    local WIN = "深穴窗口-1.6.6.json"
    local MAP = 3052

    -- 3484 Amethrax. Every named long cast plans the whole remaining fight of Crystal Breaker, Geode Pulse and Unstable Amethyst. One of 82 periods had a third
    -- Geode Pulse: it is not planned. A third Crystal Breaker came in 62 of 75 periods: it is planned while it can start before the next Expulsion.
    local boss = {
        id = 3484, map = MAP, zh = "阿梅斯拉克斯", en = "Amethrax",
        recog = {
            quietGuess = true,
            drives = { "attune", "expulsion", "breaker", "geode", "shards" },
            attuneFirst = { 30.0, 32.4 }, expulsionFirst = { 60.2, 61.1 },      -- measured: the first start of each long cast
            attuneGap = { 60.2, 61.2 }, expulsionGap = { 60.3, 60.9 },              -- measured: start to start of the same long cast
            breakerAfter = { { 8.9, 11.0 }, { 18.6, 20.7 }, { 28.3, 29.6 } }, geodeAfter = { { 8.9, 9.8 }, { 21.4, 22.1 } },       -- measured: starts after the start of Attunement / Expulsion
            breakerGap = { 9.2, 11.0 }, geodeGap = { 12.0, 12.9 },                    -- measured: start to start inside one period
            shardsAfter = { 6.9, 7.6 },                                              -- measured: the shards on the ground after the start of either long cast
            bands = { breaker = { 0.7, 1.45 }, geode = { 1.45, 2.5 }, long = { 2.5, 3.5 } },     -- cast duration classes, seconds [lo, hi)
            -- engineering
            slack = 1.0, minDur = 0.5, periods = 4,
            breakerPad = 0.6,                  -- a Breaker that cannot start this long before the next Expulsion is not planned
        },
        brief = {
            TANK = {
                T("水晶破坏者每轮两到三次，每次命中后另一名坦克立刻嘲讽。", "Crystal Breaker comes two or three times in a row. The other tank taunts right after each hit."),
                T("背靠墙站，水晶破坏者会强力击退，提前开减伤。", "Stand against a wall because Crystal Breaker knocks back hard, and use a defensive before it."),
                T("锯齿创伤每层使水晶破坏者伤害增加 50%，靠换坦避免叠层。", "Each Jagged Wounds stack adds 50% to Crystal Breaker damage. Swap tanks to avoid stacking."),
            },
            HEALER = {
                T("晶簇脉冲连续两次，两次之间把全团抬满。", "Geode Pulse comes twice in a row. Top the raid off between the two."),
                T("水晶破坏者每次之前给坦克套盾，命中后抬血。", "Shield the tank before every Crystal Breaker and heal after it lands."),
                T("紫水晶爆发后全团顺时针移动，移动期间保持治疗。", "After Amethyst Expulsion the raid moves clockwise. Keep healing while moving."),
            },
            DAMAGER = {
                T("始终站在首领背后或侧面，水晶破坏者是前方锥形。", "Stay behind or beside the boss because Crystal Breaker hits a frontal cone."),
                T("紫晶调和与紫水晶爆发约 7 秒后，地面出现不稳定的紫水晶，踩到会受伤，提前看好空地。", "About 7 seconds after Amethyst Attunement and Amethyst Expulsion, Unstable Amethyst appears on the ground and hurts anyone in it. Pick a clear spot early."),
                T("紫水晶爆发形成水晶后立刻离开，沿房间顺时针移动，之后再回来输出。", "When Amethyst Expulsion forms crystals, leave at once and move clockwise around the room, then return to deal damage."),
            },
        },
        mechs = {
            { key = "geode", spell = 1305867, zh = "晶簇脉冲", en = "Geode Pulse", kind = "list",
              times = { { 5.6, 6.1 }, { 17.7, 18.3 }, { 69.9, 70.8 }, { 82.1, 82.9 }, { 130.1, 131.4 }, { 142.8, 143.8 }, { 190.9, 192.1 }, { 203.5, 204.3 }, { 252.1, 252.7 }, { 264.2, 264.9 } }, bar = true, text = true, sound = true, sev = 2, voice = "aesoon",
              role = { HEALER = true },
              src = WIN, n = 24,
              act = { HEALER = T("两次之间抬满全团", "Top the raid off between the two hits") } },
            { key = "attune", spell = 1304518, zh = "紫晶调和", en = "Amethyst Attunement", kind = "list",
              times = { { 30.0, 32.4 }, { 90.6, 93.2 }, { 151.4, 153.9 }, { 212.2, 214.6 }, { 272.9, 275.2 } }, bar = true, text = true, sound = false, sev = 1,
              src = WIN, n = 24,
              act = { ALL = T("准备顺时针移动", "Prepare to move clockwise") } },
            { key = "breaker", spell = 1322304, zh = "水晶破坏者", en = "Crystal Breaker", kind = "list",
              times = { { 39.0, 43.3 }, { 48.8, 53.1 }, { 58.5, 59.8 }, { 100.4, 102.9 }, { 110.0, 112.6 }, { 119.8, 120.5 }, { 161.1, 163.6 }, { 170.8, 174.5 }, { 180.5, 181.1 }, { 221.9, 224.3 }, { 231.6, 234.0 }, { 241.3, 241.8 }, { 282.7, 285.0, true }, { 292.4, 292.5, true } }, bar = true, text = true, sound = true, sev = 2, say = { TANK = "defensive" },      -- 1.6.6: tank only; the third one comes 2 s before Expulsion and took its voice from the healers
              role = { TANK = true, HEALER = true },
              src = WIN, n = 24,
              act = { TANK = T("背靠墙并开减伤", "Stand against a wall and use a defensive"),
                      HEALER = T("套盾，命中后抬血", "Shield the tank and heal after the hit") } },
            { key = "expulsion", spell = 1305127, zh = "紫水晶爆发", en = "Amethyst Expulsion", kind = "list",
              times = { { 60.2, 61.1 }, { 120.9, 121.7 }, { 181.7, 182.4 }, { 242.4, 243.1 }, { 303.3, 303.4, true } }, bar = true, text = true, sound = true, sev = 3, voice = "keepmove",
              src = WIN, n = 24,
              act = { ALL = T("沿房间顺时针移动", "Move clockwise around the room") } },
            { key = "shards", spell = 1306262, zh = "不稳定的紫水晶", en = "Unstable Amethyst", kind = "list",
              times = { { 36.9, 40.0 }, { 67.1, 68.7 }, { 97.5, 100.8 }, { 127.8, 129.3 }, { 158.3, 161.5 }, { 188.6, 190.0 }, { 219.1, 222.2 }, { 249.3, 250.7 }, { 279.8, 282.8 }, { 310.2, 311.0, true } }, bar = true, text = true, sound = true, sev = 2, voice = "watchstep",
              src = WIN, n = 10,
              act = { ALL = T("离开地面的紫水晶", "Move off the amethyst on the ground") } },
        },
    }
    local EPS, FIND, REPLACE, bossLevel, candGone = lib.EPS, lib.FIND, lib.REPLACE, lib.bossLevel, lib.candGone
    local castStep, isCastEvent, note, qAppend, qGet = lib.castStep, lib.isCastEvent, lib.note, lib.qAppend, lib.qGet
    local qSorted, qSubmit, within = lib.qSorted, lib.qSubmit, lib.within

    -- 3484 Amethrax. The long casts (Attunement, Expulsion) have the same duration and are told apart by their clocks; the two short ones by duration. A named long
    -- cast plans the whole remaining fight of the five keys (the clocks of both long casts plus the measured offsets); a named short one corrects the next of its period.

    local R3484 = { name = "3484", trial = "recast" }
    local mod3484 = {}

    function mod3484.init(r)
        local rc = r.rc
        r.s = { c = nil, A = { lo = rc.attuneFirst[1], hi = rc.attuneFirst[2] }, E = { lo = rc.expulsionFirst[1], hi = rc.expulsionFirst[2] } }      -- windows of the next start
    end

    -- A clock whose window is over (upper edge plus the slack plus the longest cast: a cast that began inside it can still succeed and be named until then) moves one
    -- round on. The tables stay: they hold the rest of the fight already.
    local function tick3484(r, now)
        local rc, st = r.rc, r.s
        for _, c in ipairs({ { st.A, rc.attuneGap }, { st.E, rc.expulsionGap } }) do
            while now > c[1].hi + rc.slack + rc.bands.long[2] + EPS do c[1].lo, c[1].hi = c[1].lo + c[2][1], c[1].hi + c[2][2] end
        end
    end

    -- Windows of the next starts of a clock: the next one and `periods` - 1 more.
    local function clockWindows(clk, gap, n)
        local out = {}
        for k = 0, n - 1 do out[#out + 1] = { clk.lo + gap[1] * k, clk.hi + gap[2] * k } end
        return out
    end

    local function submit3484(r, key, verdict, s, list)
        table.sort(list, function(a, b) return a[1] < b[1] end)
        local offs = {}
        for i, w in ipairs(list) do offs[i] = { w[1] - s, w[2] - s } end
        r.s.nph = (r.s.nph or 0) + 1
        qAppend(r, R3484, key, verdict, "p" .. r.s.nph, s, offs, REPLACE)
    end

    local function long3484(r, s)
        local rc, st = r.rc, r.s
        tick3484(r, ns.Now())
        local A, E = st.A, st.E
        local inA, inE = within(s, { A.lo - rc.slack, A.hi + rc.slack }), within(s, { E.lo - rc.slack, E.hi + rc.slack })
        if inA == inE then note(r, R3484, "long", "unknown", s); return end
        local clk, gap = E, rc.expulsionGap
        if inA then clk, gap = A, rc.attuneGap end
        clk.lo, clk.hi = s + gap[1], s + gap[2]
        local att, exp = clockWindows(A, rc.attuneGap, rc.periods), clockWindows(E, rc.expulsionGap, rc.periods)
        submit3484(r, "attune", inA and "named" or "clock", s, att)
        submit3484(r, "expulsion", inA and "clock" or "named", s, exp)
        if inA then table.insert(att, 1, { s, s }) else table.insert(exp, 1, { s, s }) end
        local breaker, geode, shards = {}, {}, {}
        for _, a in ipairs(att) do
            local stop                  -- the next Expulsion after this Attunement: a Breaker that cannot start before it does not come
            for _, x in ipairs(exp) do if x[1] > a[1] and (not stop or x[1] < stop) then stop = x[1] end end
            for _, o in ipairs(rc.breakerAfter) do
                local e, l = a[1] + o[1], a[2] + o[2]
                if not stop then breaker[#breaker + 1] = { e, l }
                elseif e + rc.breakerPad < stop then breaker[#breaker + 1] = { e, math.min(l, stop) } end
            end
            shards[#shards + 1] = { a[1] + rc.shardsAfter[1], a[2] + rc.shardsAfter[2] }
        end
        for _, x in ipairs(exp) do
            for _, o in ipairs(rc.geodeAfter) do geode[#geode + 1] = { x[1] + o[1], x[2] + o[2] } end
            shards[#shards + 1] = { x[1] + rc.shardsAfter[1], x[2] + rc.shardsAfter[2] }
        end
        submit3484(r, "breaker", inA and "attune" or "expulsion", s, breaker)
        submit3484(r, "geode", inA and "attune" or "expulsion", s, geode)
        submit3484(r, "shards", inA and "attune" or "expulsion", s, shards)
    end

    -- A Breaker or a Geode Pulse started at s: its round is over, the next round of the same period (one that can be `gap` later) is corrected.
    local function short3484(r, key, s, gap)
        local rc, st = r.rc, r.s
        tick3484(r, ns.Now())
        local q = qGet(r, key)
        local keep, hit = {}, false
        for _, it in ipairs(qSorted(q)) do
            if it.e - FIND > s then keep[#keep + 1] = it
            elseif it.l + FIND >= s then hit = true end
        end
        if not hit then note(r, R3484, key, "implausible", s); return end
        q.items = keep
        local nx = keep[1]
        local e, l = s + gap[1], s + gap[2]
        if nx and nx.e < l + FIND and nx.l > e - FIND then
            local stop = key == "breaker" and st.E.lo or nil
            if stop and e + rc.breakerPad >= stop then table.remove(keep, 1)
            else nx.e, nx.l, nx.cal, nx.calL = e, stop and math.min(l, stop) or l, true, stop and math.min(l, stop) or l end
        end
        qSubmit(r, R3484, key, "named", s)
    end

    function mod3484.cast(r, short, unit, guid, hostile, level)
        if not isCastEvent(short) or not bossLevel(r, short, hostile, level) then return end
        local c, what, d = castStep(r, short, unit, guid)
        if what ~= "done" then return end
        local rc = r.rc
        if d >= rc.bands.long[1] and d < rc.bands.long[2] then long3484(r, c.s)
        elseif d >= rc.bands.breaker[1] and d < rc.bands.breaker[2] then short3484(r, "breaker", c.s, rc.breakerGap)
        elseif d >= rc.bands.geode[1] and d < rc.bands.geode[2] then short3484(r, "geode", c.s, rc.geodeGap) end
    end
    mod3484.tokenGone = candGone
    return boss, mod3484
end)

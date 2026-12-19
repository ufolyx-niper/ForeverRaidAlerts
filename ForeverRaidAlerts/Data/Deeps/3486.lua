local _, ns = ...
ns.DefineBoss(3486, function(lib)
    local function T(zh, en) return { zh = zh, en = en } end
    local WIN = "深穴窗口-1.6.6.json"
    local MAP = 3052

    -- 3486 Elder Tangleclaw. Totemic Resurgence comes at about 30 percent health (92 to 198 s in the records): no bar, a prompt when its totems appear.
    local boss = {
        id = 3486, map = MAP, zh = "长者纠爪", en = "Elder Tangleclaw",
        milestones = {
            [1] = { npc = 259904, solo = true, { 30, "resurgence", T("图腾复苏", "Totems soon"), TANK = T("准备减伤", "Prep defence"), HEALER = T("准备群疗", "Prep healing") } },
        },
        recog = {
            quietGuess = true,
            drives = { "chain" },
            chainGap = { 12.0, 16.2 },          -- measured: Chain Lightning start to the next start
            chainDedupe = 4.0,                 -- engineering: a second cast start within this is the same cast
            fireSize = 10,                     -- engineering: the prompts from damage are for the 10 player instance only (size of the encounter)
            fireSchool = 4, fireDedupe = 4.0, firePrompt = 20,             -- Fire Totem: fire damage on members, no second prompt within 20 s
            frostSchool = 16, waterGap = 8, waterPrompt = 20,              -- Water Totem: frost damage on members after this long without any
            windDedupe = 5, windPrompt = 20,   -- Wind Totem: a channel start of a hostile unit that is not boss level
            -- totems: name plates of hostile units out of combat that are not boss level, counted for plateSettle seconds from the first one
            plateWindow = 0.3, plateSettle = 0.4, plateLost = 1.5, totemDedupe = 30,
            resNeed = 3, resSecond = 10.0, resFrom = 65,                   -- Resurgence: this many plates at once, or a second group this soon after a group (the shortest Summon Totem gap is 42.4 s)
            maxWidth = 6.0,
        },
        brief = {
            TANK = {
                T("狂暴突袭让首领每次近战命中叠一层攻击速度，层数高时开减伤。", "Furious Assault adds attack speed on each melee hit. Use a defensive when the stacks are high."),
                T("暴怒奔岩者由大地图腾召唤，坦克负责拉住。", "Raging Rumblers come from the Earth Totem. The tank holds them."),
                T("约 30% 血量时图腾复苏补齐四种图腾，留最大减伤到这一刻。", "Around 30% health Totemic Resurgence restores all four totems. Save your strongest defensive for it."),
            },
            HEALER = {
                T("火图腾每次脉冲叠烈焰层，使烈焰新星更痛，期间把全团抬满。", "Each Fire Totem pulse stacks Kindling Flame and makes Flame Nova hit harder. Keep the raid topped off during that time."),
                T("风之图腾在场时盯住坦克。", "Watch the tank while the Wind Totem is up."),
                T("图腾复苏时留团队冷却；被怒涛碾压困住的治疗，队友先打破水泡。", "Save raid cooldowns for Totemic Resurgence. If a healer is trapped by Crushing Waters, teammates break the bubble first."),
            },
            DAMAGER = {
                T("图腾一出现就转火，图腾只受单体技能伤害。", "Switch to totems as they appear. Totems only take single-target damage."),
                T("击杀顺序：火图腾，风之图腾，水之图腾，大地图腾，最后首领。", "Kill order: Fire Totem, Wind Totem, Water Totem, Earth Totem, then the boss."),
                T("指定一名远程立刻打破怒涛碾压水泡，水泡里是治疗或近战时优先。", "One assigned ranged player breaks Crushing Waters bubbles at once, first when a healer or melee player is inside."),
            },
        },
        mechs = {
            { key = "totem", spell = 1298801, zh = "召唤图腾", en = "Summon Totem", textSlot = "totem", caution = 0, prepare = T("等图腾出现再打", "Wait for the totems to appear"), kind = "list",
              times = { { 12.9, 15.3 }, { 55.9, 69.0, true }, { 100.7, 181.5, true }, { 147.1, 223.7, true }, { 191.8, 268.7, true }, { 246.0, 305.3, true }, { 306.0, 359.0, true }, { 359.0, 415.0, true } }, bar = true, text = true, sound = true, sev = 2, voice = "attacktotem",
              role = { DAMAGER = true },
              src = WIN, n = 26,
              act = { DAMAGER = T("图腾即将出现，出现后转火", "Totems are about to appear. Switch to them once they appear") } },
            { key = "chain", spell = 1302131, zh = "闪电链", en = "Chain Lightning", kind = "list",
              times = { { 4.4, 6.9 }, { 17.9, 21.7 }, { 31.2, 37.1 }, { 44.7, 52.1 }, { 58.2, 65.4 }, { 72.6, 80.0 }, { 86.3, 94.4 }, { 99.7, 109.1 }, { 113.0, 123.4 }, { 126.4, 137.9 }, { 139.7, 152.0, true }, { 154.3, 165.5 }, { 168.9, 180.0 }, { 182.6, 193.4 }, { 196.9, 207.9 }, { 210.3, 220.0 }, { 225.4, 234.5 }, { 238.7, 249.2 }, { 253.3, 263.7 }, { 266.6, 276.9 }, { 281.1, 289.3 }, { 295.7, 298.0, true } }, bar = true, text = false, sound = false, sev = 1,
              src = WIN, n = 26,
              act = { ALL = T("互相保持5码以上间距", "Chain Lightning jumps up to 5 times. Stay at least 5 yards apart") } },
            -- never predicted: the large text and the voice come from a recognition, so there is no bar
            { key = "firetotem", spell = 1298794, zh = "召唤火图腾", en = "Summon Fire Totem", kind = "live",
              text = true, sound = true, sev = 2, voice = "attacktotem", role = { DAMAGER = true },
              liveText = T("火图腾在场", "Fire Totem is up") },
            { key = "totemnow", spell = 1298801, ownName = true, zh = "图腾出现", en = "Totems appeared", textSlot = "totem", kind = "live",
              text = true, sound = true, sev = 2, voice = "attacktotem", role = { DAMAGER = true },
              act = { DAMAGER = T("转火图腾，先打火图腾", "Switch to the totems, Fire Totem first") } },
            { key = "resurgence", spell = 1302496, zh = "图腾复苏", en = "Totemic Resurgence", kind = "live",
              text = true, sound = true, sev = 3, say = { TANK = "defensive", HEALER = "aesoon", DAMAGER = "attacktotem" },
              act = { TANK = T("开最大减伤", "Use your strongest defensive"), HEALER = T("开团队冷却", "Use raid cooldowns"), DAMAGER = T("转火图腾，先打火图腾", "Switch to the totems, Fire Totem first") } },
            { key = "watertotem", spell = 1298797, zh = "召唤水之图腾", en = "Summon Water Totem", kind = "live",
              text = true, sound = false, sev = 1, role = { HEALER = true, DAMAGER = true },
              act = { ALL = T("打破困住队友的水泡", "Break the bubble around trapped teammates") } },
            { key = "windtotem", spell = 1298799, zh = "召唤风之图腾", en = "Summon Wind Totem", kind = "live",
              text = true, sound = true, sev = 2, say = { TANK = "defensive" },
              act = { TANK = T("开减伤", "Use a defensive"), HEALER = T("盯住坦克", "Watch the tank"), DAMAGER = T("转火风之图腾", "Switch to the Wind Totem") } },
        },
    }
    local EPS, emit, isSecret, later, memberOf = lib.EPS, lib.emit, lib.isSecret, lib.later, lib.memberOf
    local note, qAdvance, query, unreadable = lib.note, lib.qAdvance, lib.query, lib.unreadable

    -- 3486 Elder Tangleclaw. Chain Lightning (the only cast of the boss body) plans the next one. Prompts: the Fire Totem from the fire damage members take, the Water
    -- Totem from frost damage, the Wind Totem from its channel, Summon Totem and Totemic Resurgence from the name plates that appear together.

    local R3486c = { name = "3486", trial = "recast" }
    local R3486f = { name = "3486", trial = "reraid" }
    local mod3486 = {}

    -- Whether a prompt of the key is sure to reach the player: its recognition switch and its large text are on for this role (a voice alone can be dropped for the
    -- one before it). A result that nobody sees must not hold back the prompt of the other switch.
    local function speaks(r, rule, key)
        local m = r.boss.byKey[key]
        return ns.TrialOn(rule.trial) and ns.db.enabled and m ~= nil and ns.RoleOK(m) and ns.MechOn(r.boss, m, "text") or false
    end

    function mod3486.init(r)
        r.s = { lastChain = nil, lastFire = nil, lastPrompt = nil, lastWater = nil, waterPrompt = nil, lastWind = nil, windPrompt = nil,
            plates = {}, lost = {}, grp = nil, lastGroup = nil, lastTotem = nil, res = nil, resAt = nil }
    end

    function mod3486.cast(r, short, unit, guid, hostile, level)
        local rc, st = r.rc, r.s
        if short ~= "START" and short ~= "CHANNEL_START" then return end
        if hostile == nil or level == nil then unreadable(r, short); return end
        if hostile ~= true then return end
        local t = ns.Now()
        if level == -1 then
            if short ~= "START" then return end
            if st.lastChain ~= nil and t - st.lastChain < rc.chainDedupe - EPS then return end
            st.lastChain = t
            -- 1.6.5: the rolling table: this cast is a round of the fixed table or follows the one before; the next two rounds are projected, the rest stays
            qAdvance(r, R3486c, "chain", "cast", t, rc.chainGap, { free = true, maxFirst = rc.maxWidth, maxW = rc.maxWidth })
        elseif short == "CHANNEL_START" then
            if st.lastWind ~= nil and t - st.lastWind < rc.windDedupe - EPS then return end
            st.lastWind = t
            if st.windPrompt ~= nil and t - st.windPrompt < rc.windPrompt - EPS then return end
            st.windPrompt = t
            emit(r, R3486c, "windtotem", "channel", nil, "live", t)
        end
    end

    -- A prompt from damage, in the 10 player instance only.
    local function sized(r, key, verdict, t)
        if r.size == nil then note(r, R3486f, key, "size_unreadable", t)
        elseif r.size ~= r.rc.fireSize then note(r, R3486f, key, "size_" .. tostring(r.size), t)
        else emit(r, R3486f, key, verdict, nil, "live", t) end
    end

    function mod3486.combat(r, unit, school)
        local rc, st = r.rc, r.s
        if memberOf(r, unit, GetTime()) == nil then return end
        local t = ns.Now()
        if school == rc.fireSchool then
            local gapOK = st.lastFire == nil or t - st.lastFire >= rc.fireDedupe - EPS
            st.lastFire = t
            if gapOK and (st.lastPrompt == nil or t - st.lastPrompt >= rc.firePrompt - EPS) then
                st.lastPrompt = t
                sized(r, "firetotem", "fire", t)
            end
        elseif school == rc.frostSchool then
            local gapOK = st.lastWater == nil or t - st.lastWater >= rc.waterGap - EPS
            st.lastWater = t
            if gapOK and (st.waterPrompt == nil or t - st.waterPrompt >= rc.waterPrompt - EPS) then
                st.waterPrompt = t
                sized(r, "watertotem", "frost", t)
            end
        end
    end

    -- The plates of a group are counted plateSettle seconds after the first one. Plates that were taken away just before (a turn of the camera) are not new.
    local function settle3486(r, g)
        local rc, st = r.rc, r.s
        local n = g.n - g.lost
        if n < 2 then return end
        local second = st.lastGroup ~= nil and g.t - st.lastGroup <= rc.resSecond + EPS
        st.lastGroup = g.t
        -- a second group counts only while enough plates stand together: two plates that left for a while and come back are no new totems
        local strong = n >= rc.resNeed
        if second and not strong then
            local stand = 0
            for _ in pairs(st.plates) do stand = stand + 1 end
            second = stand >= rc.resNeed
        end
        if (strong or second) and g.t >= rc.resFrom - EPS then
            -- worked out from two groups: three or more plates at once, later, are still prompted
            if st.res == "strong" or (st.res and not strong) or (st.res and g.t - st.resAt <= rc.resSecond) then note(r, R3486c, "resurgence", "again", g.t); return end
            st.res, st.resAt, st.lastTotem = strong and "strong" or "second", g.t, g.t
            if speaks(r, R3486c, "resurgence") then st.lastPrompt = g.t end        -- the sentence names the Fire Totem: no prompt of its own right after it
            emit(r, R3486c, "resurgence", "plates", nil, "live", g.t)
        elseif st.lastTotem == nil or g.t - st.lastTotem >= rc.totemDedupe - EPS then
            st.lastTotem = g.t
            if speaks(r, R3486c, "totemnow") then st.lastPrompt = g.t end
            emit(r, R3486c, "totemnow", "plates", nil, "live", g.t)
        end
    end

    function mod3486.plate(r, unit)
        local rc, st = r.rc, r.s
        if isSecret(unit) or type(unit) ~= "string" then unreadable(r, "NAME_PLATE_UNIT_ADDED"); return end
        local hostile = query(UnitCanAttack, "player", unit)
        local level = query(UnitLevel, unit)
        local fighting = query(UnitAffectingCombat, unit)
        st.plates[unit] = nil
        if hostile == nil or type(level) ~= "number" or fighting == nil then unreadable(r, "NAME_PLATE_UNIT_ADDED"); return end
        if hostile ~= true or level == -1 or fighting ~= false then return end
        local t = ns.Now()
        st.plates[unit] = true
        local g = st.grp
        if g and t - g.t <= rc.plateWindow + EPS then
            if not g.seen[unit] then g.seen[unit] = true; g.n = g.n + 1 end
            return
        end
        local lost = 0
        for _, x in ipairs(st.lost) do if t - x <= rc.plateLost + EPS then lost = lost + 1 end end
        st.lost = {}
        g = { t = t, n = 1, seen = { [unit] = true }, lost = lost }
        st.grp = g
        later(r, rc.plateSettle, function(rr) settle3486(rr, g) end)
    end

    function mod3486.tokenGone(r, unit)
        local st = r.s
        if st.plates[unit] then st.plates[unit] = nil; st.lost[#st.lost + 1] = ns.Now() end
    end
    return boss, mod3486
end)

local _, ns = ...
ns.DefineBoss(3488, function(lib)
    local function T(zh, en) return { zh = zh, en = en } end
    local WIN = "深穴窗口-1.6.6.json"
    local MAP = 3052

    -- 18 Dec: the half-second cast continued as a channel on all four openers.
    -- START and CHANNEL_START must share a live boss token (checked by GEN).
    local rain = { key = "rain", dur = { 0.4, 0.8 }, gap = { 30.6, 35.3 } }
    local function channel(r, c, now, unit, spell)
        local spec=r.rc.compareFloor
        if c.excludeKey==rain.key or spec.other[spell] or not lib.studySource(unit,spec) then
            if lib.within(now-c.t,rain.dur) then pcall(lib.floorChannel,r,c,unit,spell);return true end
            return false
        end
        local handled, s = lib.channelAdvance(r, c, now, rain, 20)
        if not s then return handled end
        pcall(lib.floorChannel,r,c,unit,spell)
        -- Only narrow an already announced bar. If the earlier slash happened
        -- but its confirmation was lost, never issue a second instruction.
        local q = r.q.slash
        if s>=29 and s<=33 and q and q.rec and q.rec.n==1 and q.rec.s<=12 then
            for _,it in ipairs(q.items) do
                if it.n==2 and it.ph=="0" and it.done.text and it.done.sound then
                    lib.qRefine(r, r.gen.rule, "slash", "afterRain", "0:2", s+6.7, s+8.4, s)
                    break
                end
            end
        end
        return true
    end

    -- 3488 Umbrinoth, the hidden last boss. Late simultaneous rifts have no separate cast start. Keep the forecast distinct from a completed 3 s portal.
    -- Rounds 7-11 of Marks now have five complete samples. Round 13 remains bar only.
    -- Name only the first active, identified plate of each type per pull.
    -- A portal timer cannot identify its occupants or prove another wave.
    local adds = {
        [265793] = T("邪能小鬼", "Fel Imps"),
        [266100] = T("暴怒的恶魔卫士", "Enraged Felguard"),
        [266079] = T("地狱猎犬", "Felhunters"),
    }
    local function plate(r,unit)
        if lib.isSecret(unit) or type(unit)~="string" or not unit:match("^nameplate%d+$") then return end
        local id=lib.query(ns.PublicCreature,unit)
        local label=adds[id]
        if not label or r.seenAdd and r.seenAdd[id] then return end
        if lib.query(UnitIsPlayer,unit)~=false or lib.query(UnitCanAttack,"player",unit)~=true
            or lib.query(UnitAffectingCombat,unit)~=true or lib.query(UnitIsDead,unit)~=false then return end
        r.seenAdd=r.seenAdd or {}
        r.seenAdd[id]=true
        local m=r.boss.byKey[id==265793 and "imps" or "riftnow"]
        if not ns.db.enabled or not ns.TrialOn("recast") or not ns.MechOn(r.boss,m,"text") then return end
        local shown=ns.Text(ns.LT(label),1,"add"..id)
        ns.Out(m.key,0,"text",shown and "show" or "skipped","recog",tostring(id))
    end
    return {
        observe={spell=1295983,npc=259913,key="cavenow",lock=5,span=1.5},
        teamRoute="team",
        raidList={ids={1295704,1295767}, possible={includeDispelTypes={Curse=true,Magic=true},isFromPlayerOrPlayerPet=false}},
        id = 3488, map = MAP, zh = "翁布里诺斯", en = "Umbrinoth",
        milestones = {
            [1] = { npc = 259913, solo = true, { 80, "rift", T("留意开门", "Rift soon") },
                { 60, "rift", T("留意开门", "Rift soon") },
                { 40, "rift", T("留意开门", "Rift soon") },
                { 20, "legion", T("留意多门", "Rifts soon") } },
        },
        recog = {
            -- Log existing bounds only. No floor is enabled in combat.
            compareFloor = { key="slash", from="rain", source=1295719, npc=259913, phase="0", openEnd=33,
                other={[1295903]=true,[1295984]=true,[1295983]=true} },
            quietGuess = true,
            drives = { "slash", "rain", "imps" },
            casts = {
                rain,
                { key = "slash", dur = { 1.3, 1.8 }, gap = { 16.8, 34.1 } },        -- measured: 1.5 s
                { key = "rift", dur = { 2.7, 3.4 }, between = { { 60, 165 } }, live = "riftnow", once = true,
                  append = { { key = "imps", offs = { { 9.7, 10.2 }, { 14.7, 15.2 } } }, { key = "rift", offs = {}, adopt = true } } },
                { key = "rift", id = "later", dur = { 2.7, 3.4 }, between = { { 165.1, 393.9 } }, live = "riftnow" },
                { key = "cave", dur = { 3.7, 4.3 }, between = { { 394, 600 } } }, -- claim the full cast before trying a later START as a slash or rain
            },
        },
        mechs = {
            { key = "slash", spell = 1295903, zh = "狱火挥砍", en = "Infernal Slash", kind = "list", guess = true,
              caution = 8, prepare = T("点名或易伤躲正面", "Marked or vulnerable, avoid frontal"),
              times = { { 10.0, 11.3 }, { 27.8, 38.5 }, { 44.8, 59.9, true }, { 68.9, 79.1 }, { 87.2, 105.8, true }, { 105.4, 132.5, true }, { 127.5, 151.8, true }, { 148.1, 171.3, true }, { 168.7, 195.6, true }, { 187.0, 213.7, true }, { 206.4, 230.6, true }, { 232.8, 232.9, true }, { 253.4, 253.5, true }, { 272.8, 272.9, true }, { 294.8, 294.9, true }, { 316.6, 316.7, true }, { 333.6, 333.7, true }, { 359.1, 359.2, true }, { 378.5, 378.6, true }, { 400.3, 400.4, true }, { 423.3, 423.4, true }, { 441.5, 441.6, true }, { 450.0, 465.0, true }, { 468.0, 485.0, true }, { 486.0, 506.0, true }, { 508.0, 524.0, true }, { 526.0, 550.0, true } }, bar = true, text = true, sound = true, sev = 3, voice = "gathershare",
              src = WIN, n = 17,
              act = { ALL = T("指定组正面分摊，点名或易伤别接", "Assigned soak front, no marked or vulnerable"), TANK = T("稳朝向，挥砍减伤", "Hold facing, defensive on slash") } },
            { key = "marks", spell = 1296016, zh = "军团印记", en = "Marks of the Legion", kind = "list", warnBefore = 2, guess = true,
              times = { { 15.2, 16.2 }, { 55.5, 58.3 }, { 99.4, 105.9 }, { 139.5, 146.0 }, { 179.5, 186.0 }, { 225.9, 231.6 }, { 266.0, 271.8 }, { 306.1, 311.9 }, { 348.4, 358.0 }, { 388.6, 399.2 }, { 428.7, 439.3 }, { 468.7, 482.6 }, { 508.7, 525.0, true }, { 548.0, 568.0, true } }, bar = true, text = true, sound = true, sev = 2, voice = "scattersoon",
              src = WIN, n = 17,
              act = { ALL = T("点名出人群", "Marked leave group"), HEALER = T("离群后解，限10秒", "After they leave, dispel within 10s") },
              follow = {
                  { key = "infernal", spell = 1295816, zh = "地狱火呼唤", en = "Infernal Call", off = { 2.2, 12.9 }, guess = true,
                    bar = false, text = true, sound = false, sev = 1, src = WIN, n = 17,
                    act = { ALL = T("离地狱火10码", "Stay 10 yards from infernal") } },
              } },
            { key = "rain", spell = 1295719, zh = "混乱之雨", en = "Rain of Chaos", kind = "list", warnBefore = 2.4, voicePriority = 23, guess = true,
              times = { { 30.0, 32.3 }, { 60.9, 63.1 }, { 92.2, 97.2 }, { 123.7, 130.0 }, { 155.9, 161.6 }, { 188.0, 193.2 }, { 219.5, 224.3 }, { 255.8, 255.9, true }, { 287.4, 287.5, true }, { 319.0, 319.1, true }, { 350.6, 350.7, true }, { 384.5, 384.6, true }, { 416.0, 416.1, true }, { 447.6, 447.7, true }, { 470.0, 480.0, true }, { 501.0, 513.0, true }, { 532.0, 546.0, true } }, bar = true, text = true, sound = true, sev = 3, say = { ALL = "aesoon" },
              src = WIN, n = 17,
              act = { ALL = T("减伤，躲火", "6s raid damage, defensive, avoid fire"), HEALER = T("团减，群疗6秒", "Raid defensive, heal through 6s") } },
            { key = "rift", spell = 1295984, zh = "虚空撕裂", en = "Nether Tear", kind = "list", lead = 45, guess = true,
              times = { { 83.3, 133.0, true }, { 180.5, 227.5, true }, { 282.6, 390.5, true } }, stage = "marker", bar = false, text = true, sound = false, sev = 1,
              src = WIN, n = 12,
              act = { ALL = T("传送门将开", "Rift soon") } },
            { key = "riftnow", spell = 1295984, zh = "虚空撕裂", en = "Nether Tear", kind = "live", guess = true,
              text = true, sound = true, sev = 3, voice = "newportal", src = WIN, n = 12,
              act = { ALL = T("传送门刷新", "Portal open - watch for adds") } },
            { key = "legion", spell = 1295981, zh = "军团之力", en = "Might of the Legion", kind = "list", lead = 45, guess = true,
              times = { { 394.5, 450.5 } }, stage = "prepare", bar = false, text = true, sound = true, sev = 2, voice = "mobsoon", src = "2026-12-17", n = 4,
              act = { ALL = T("留意多门", "Multiple portals expected") } },
            { key = "cave", spell = 1295983, zh = "塌方", en = "Cave In", kind = "list", lead = 45, guess = true,
              times = { { 420.0, 489.5 } }, bar = true, text = true, sound = false, sev = 1, src = "2026-12-17", n = 4,
              act = { ALL = T("准备应对团晕", "Cave In soon - raid stun"), HEALER = T("晕前抬满", "Top up raid - stun soon") } },
            { key = "cavenow", retireForecast = "cave", spell = 1295983, ownName = true, zh = "塌方施法", en = "Cave In casting - stun incoming", kind = "live", guess = true,
              text = true, sound = true, sev = 2, voice = "stunsoon", onCue = { HEALER = "heals" }, src = "2026-12-17", n = 4,
              act = { ALL = T("准备应对团晕", "Cave In casting - stun incoming"), HEALER = T("晕前抬满", "Top up raid - stun soon") } },
            { key = "berserk", spell = 1289125, zh = "狂暴", en = "Berserk", kind = "list", lead = 30, guess = true,
              times = { { 510.5, 514.5, true } }, bar = true, text = false, sound = false, sev = 1, src = "2026-12-17", n = 2,
              act = { ALL = T("提前击杀", "Kill boss before this") } },
            { key = "imps", spell = 1296562, zh = "召唤小鬼", en = "Imp Summon", kind = "list", times = {}, guess = true,
              bar = true, text = true, sound = true, sev = 2, say = { TANK = "mobsoon", DAMAGER = "mobsoon" }, src = WIN, n = 12,
              act = { ALL = T("留意小鬼", "Imps soon") } },
        },
    }, lib.withGeneric({channel=channel,plate=plate})
end)

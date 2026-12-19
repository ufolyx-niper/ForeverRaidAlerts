local _, ns = ...
ns.DefineBoss(3488, function(lib)
    local function T(zh, en) return { zh = zh, en = en } end
    local WIN = "深穴窗口-1.6.6.json"
    local MAP = 3052

    -- 18 Dec: the half-second cast continued as a channel on all four openers.
    -- START and CHANNEL_START must share a live boss token (checked by GEN).
    local rain = { key = "rain", dur = { 0.4, 0.8 }, gap = { 30.6, 35.3 } }
    local function channel(r, c, now)
        if not lib.within(now-c.t, rain.dur) then return false end
        local s, last = c.s, r.s.castLast.rain
        if last and s-last < 20 then return true end
        r.s.castLast.rain = s
        lib.qAdvance(r, r.rule, "rain", "channel", s, rain.gap)
        -- Only narrow an already announced bar. If the earlier slash happened
        -- but its confirmation was lost, never issue a second instruction.
        local q = r.q.slash
        if s>=29 and s<=33 and q and q.rec and q.rec.n==1 and q.rec.s<=12 then
            for _,it in ipairs(q.items) do
                if it.n==2 and it.ph=="0" and it.done.text and it.done.sound then
                    lib.qRefine(r, r.rule, "slash", "afterRain", "0:2", s+6.7, s+8.4, s)
                    break
                end
            end
        end
        return true
    end

    -- 3488 Umbrinoth, the hidden last boss. Late simultaneous rifts have no separate cast start. Keep the forecast distinct from a completed 3 s portal.
    -- Rounds 7-11 of Marks now have five complete samples. Round 13 remains bar only.
    -- Hellhounds and felguards of the second and third rift were seen in one pull each: no alert of their own. Phase Explosion of the imps starts 34 to 62 s after
    -- the rift: it is in the sentence of the imps.
    return {
        id = 3488, map = MAP, zh = "翁布里诺斯", en = "Umbrinoth",
        milestones = {
            [1] = { npc = 259913, solo = true, { 80, "rift", T("留意开门", "Rift soon") },
                { 60, "rift", T("留意开门", "Rift soon") },
                { 40, "rift", T("留意开门", "Rift soon") },
                { 20, "legion", T("留意多门", "Rifts soon") } },
        },
        recog = {
            quietGuess = true, channel = channel,
            drives = { "slash", "rain", "imps" },
            casts = {
                rain,
                { key = "slash", dur = { 1.3, 1.8 }, gap = { 16.8, 34.1 } },        -- measured: 1.5 s
                { key = "rift", dur = { 2.7, 3.4 }, between = { { 60, 165 } }, live = "riftnow", once = true,
                  append = { { key = "imps", offs = { { 9.7, 10.2 }, { 14.7, 15.2 } } }, { key = "rift", offs = {}, adopt = true } } },
                { key = "rift", id = "later", dur = { 2.7, 3.4 }, between = { { 165.1, 393.9 } }, live = "riftnow" },
                { key = "cave", dur = { 3.7, 4.3 }, between = { { 394, 600 } }, live = "cavenow" },
            },
        },
        brief = {
            TANK = {
                T("狱火挥砍由正面的人分摊，朝向保持固定，让分摊的队友站得进来。", "Infernal Slash is split between the players in front. Keep the boss facing one way so that they can stand in it."),
                T("每次挥砍给中招者叠易伤 20 秒，层数高时开减伤。", "Each slash leaves a 20 second vulnerability that stacks. Use a defensive at high stacks."),
                T("首领拉离地狱火、地面火焰和传送门小怪。", "Keep the boss away from infernals, fire on the ground and the rift adds."),
            },
            HEALER = {
                T("末日印记会在驱散时爆炸，等点名者离开人群，在印记生效后 10 秒内驱散。", "Mark of Doom explodes when dispelled. Let the marked player leave the group first, but dispel no later than 10 seconds after it is applied."),
                T("混乱之雨持续 6 秒，占承伤约一半，提前开团队减伤。", "Rain of Chaos lasts 6 seconds and is about half of the damage taken. Use raid cooldowns before it."),
                T("第一道门后约 10 秒出小鬼，后期多门齐开时还会再出两波。", "Imps arrive about 10 seconds after the first rift. Watch for two more waves when multiple rifts open together."),
            },
            DAMAGER = {
                T("狱火挥砍前分组站到首领正面分摊，有易伤的人换下（分组方式按技能说明推断）。", "Groups stand in front of the boss to split Infernal Slash. Players with the vulnerability rotate out (the rotation is inferred from the spell text)."),
                T("末日印记和混沌标记点到自己时离开人群；混沌标记会一路留火并召来地狱火，沿边缘走。", "Leave the group when Mark of Doom or Mark of Chaos is on you. Mark of Chaos leaves fire behind and calls an infernal, so walk along the edge."),
                T("首门约 83 到 133 秒开启。多门齐开后约 7 秒、12 秒出小鬼，打断相位爆炸。", "First rift around 83 to 133 seconds. Watch for imps 7 and 12 seconds after multiple rifts open. Interrupt Phase Explosion."),
            },
        },
        mechs = {
            { key = "slash", spell = 1295903, zh = "狱火挥砍", en = "Infernal Slash", kind = "list", guess = true,
              caution = 8, prepare = T("留意正面挥砍，点名或有易伤者避开", "Timing uncertain. Watch for the frontal cast. Marked and vulnerable players stay out."),
              times = { { 10.0, 11.3 }, { 27.8, 38.5 }, { 44.8, 59.9, true }, { 68.9, 79.1 }, { 87.2, 105.8, true }, { 105.4, 132.5, true }, { 127.5, 151.8, true }, { 148.1, 171.3, true }, { 168.7, 195.6, true }, { 187.0, 213.7, true }, { 206.4, 230.6, true }, { 232.8, 232.9, true }, { 253.4, 253.5, true }, { 272.8, 272.9, true }, { 294.8, 294.9, true }, { 316.6, 316.7, true }, { 333.6, 333.7, true }, { 359.1, 359.2, true }, { 378.5, 378.6, true }, { 400.3, 400.4, true }, { 423.3, 423.4, true }, { 441.5, 441.6, true }, { 450.0, 465.0, true }, { 468.0, 485.0, true }, { 486.0, 506.0, true }, { 508.0, 524.0, true }, { 526.0, 550.0, true } }, bar = true, text = true, sound = true, sev = 3, voice = "gathershare",
              src = WIN, n = 17,
              act = { ALL = T("未点名且无易伤的指定人员到正面分摊", "Only assigned players who are unmarked and not vulnerable should split in front"), TANK = T("固定朝向，挥砍时开减伤", "Hold the boss steady and mitigate the slash") } },
            { key = "marks", spell = 1296016, zh = "军团印记", en = "Marks of the Legion", kind = "list", warnBefore = 2, guess = true,
              times = { { 15.2, 16.2 }, { 55.5, 58.3 }, { 99.4, 105.9 }, { 139.5, 146.0 }, { 179.5, 186.0 }, { 225.9, 231.6 }, { 266.0, 271.8 }, { 306.1, 311.9 }, { 348.4, 358.0 }, { 388.6, 399.2 }, { 428.7, 439.3 }, { 468.7, 482.6 }, { 508.7, 525.0, true }, { 548.0, 568.0, true } }, bar = true, text = true, sound = true, sev = 2, voice = "scattersoon",
              src = WIN, n = 17,
              act = { ALL = T("点名者离开人群", "Marked players leave the group"), HEALER = T("离群后再驱散，10秒内完成", "Dispel after they leave the group, within 10 seconds") },
              follow = {
                  { key = "infernal", spell = 1295816, zh = "地狱火呼唤", en = "Infernal Call", off = { 2.2, 12.9 }, guess = true,
                    bar = false, text = true, sound = false, sev = 1, src = WIN, n = 17,
                    act = { ALL = T("离开地狱火10码", "Stay 10 yards from the infernal") } },
              } },
            { key = "rain", spell = 1295719, zh = "混乱之雨", en = "Rain of Chaos", kind = "list", warnBefore = 2.4, voicePriority = 23, guess = true,
              times = { { 30.0, 32.3 }, { 60.9, 63.1 }, { 92.2, 97.2 }, { 123.7, 130.0 }, { 155.9, 161.6 }, { 188.0, 193.2 }, { 219.5, 224.3 }, { 255.8, 255.9, true }, { 287.4, 287.5, true }, { 319.0, 319.1, true }, { 350.6, 350.7, true }, { 384.5, 384.6, true }, { 416.0, 416.1, true }, { 447.6, 447.7, true }, { 470.0, 480.0, true }, { 501.0, 513.0, true }, { 532.0, 546.0, true } }, bar = true, text = true, sound = true, sev = 3, say = { ALL = "aesoon" },
              src = WIN, n = 17,
              act = { ALL = T("全团持续掉血6秒，开减伤、躲火", "Six seconds of raid damage. Use a defensive and avoid fire."), HEALER = T("开团队减伤，连续群疗6秒", "Raid cooldown and sustain healing for 6 sec") } },
            { key = "rift", spell = 1295984, zh = "虚空撕裂", en = "Nether Tear", kind = "list", lead = 45, guess = true,
              times = { { 83.3, 133.0, true }, { 180.5, 227.5, true }, { 282.6, 390.5, true } }, stage = "marker", bar = false, text = true, sound = false, sev = 1,
              src = WIN, n = 12,
              act = { ALL = T("传送门即将开启", "A rift is about to open") } },
            { key = "riftnow", spell = 1295984, zh = "虚空撕裂", en = "Nether Tear", kind = "live", guess = true,
              text = true, sound = true, sev = 3, voice = "newportal", src = WIN, n = 12,
              act = { TANK = T("准备接小怪", "Get ready for the adds"), HEALER = T("留意小怪仇恨", "Watch who the adds attack"), DAMAGER = T("转火传送门", "Switch to the rift") } },
            { key = "legion", spell = 1295981, zh = "军团之力", en = "Might of the Legion", kind = "list", lead = 45, guess = true,
              times = { { 394.5, 450.5 } }, stage = "prepare", bar = false, text = true, sound = true, sev = 2, voice = "mobsoon", src = "2026-12-17", n = 4,
              act = { ALL = T("若多门齐开，约7秒和12秒后出小鬼", "If several rifts open, expect imps 7 and 12 seconds later") } },
            { key = "cave", spell = 1295983, zh = "塌方", en = "Cave In", kind = "list", lead = 45, guess = true,
              times = { { 420.0, 489.5 } }, bar = true, text = true, sound = false, sev = 1, src = "2026-12-17", n = 4,
              act = { ALL = T("留意塌方读条和地面", "Watch for the Cave In cast and ground effects") } },
            { key = "cavenow", spell = 1295983, ownName = true, zh = "塌方落下", en = "Cave In landed", kind = "live", guess = true,
              text = true, sound = true, sev = 2, voice = "watchstep", src = "2026-12-17", n = 4,
              act = { ALL = T("塌方已落下，注意脚下", "Cave In landed, watch your step") } },
            { key = "berserk", spell = 1289125, zh = "狂暴", en = "Berserk", kind = "list", lead = 30, guess = true,
              times = { { 510.5, 514.5, true } }, bar = true, text = false, sound = false, sev = 1, src = "2026-12-17", n = 2,
              act = { ALL = T("在此之前击杀首领", "Defeat the boss before then") } },
            { key = "imps", spell = 1296562, zh = "召唤小鬼", en = "Imp Summon", kind = "list", times = {}, guess = true,
              bar = true, text = true, sound = true, sev = 2, say = { TANK = "killmob", DAMAGER = "killmob" }, src = WIN, n = 12,
              act = { TANK = T("收拢小鬼", "Gather the imps"), HEALER = T("照看被追的队友", "Look after the players they chase"), DAMAGER = T("击杀小鬼，打断相位爆炸", "Kill the imps, interrupt Phase Explosion") } },
        },
    }
end)

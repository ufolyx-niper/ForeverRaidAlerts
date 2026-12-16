local _, ns = ...
ns.DefineBoss(3488, function()
    local function T(zh, en) return { zh = zh, en = en } end
    local WIN = "深穴窗口-1.6.6.json"
    local MAP = 3052

    -- 3488 Umbrinoth, the hidden last boss. 17 public pulls of two guilds, all wipes, all with one tank: windows and advice are estimates.
    -- Hellhounds and felguards of the second and third rift were seen in one pull each: no alert of their own. Phase Explosion of the imps starts 34 to 62 s after
    -- the rift: it is in the sentence of the imps.
    return {
        id = 3488, map = MAP, zh = "翁布里诺斯", en = "Umbrinoth",
        recog = {
            quietGuess = true,
            drives = { "slash", "rain", "imps" },
            long = { { key = "riftnow", after = 2.0, dedupe = 20 } },      -- engineering: the two other casts last 0.5 and 1.5 s
            casts = {
                { key = "rain", dur = { 0.4, 0.8 }, gap = { 30.6, 35.3 } },          -- measured: cast time 0.5 s, start to the next start
                { key = "slash", dur = { 1.3, 1.8 }, gap = { 16.8, 34.1 } },        -- measured: 1.5 s
                { key = "rift", dur = { 2.7, 3.4 }, between = { { 60, 180 } },          -- measured: 3.0 s; only the first rift brings imps
                  append = { { key = "imps", offs = { { 9.7, 10.2 }, { 14.7, 15.2 } } }, { key = "rift", offs = {}, adopt = true } } },
            },
        },
        brief = {
            TANK = {
                T("狱火挥砍由正面的人分摊，朝向保持固定，让分摊的队友站得进来。", "Infernal Slash is split between the players in front. Keep the boss facing one way so that they can stand in it."),
                T("每次挥砍给中招者叠易伤 20 秒，层数高时开减伤。", "Each slash leaves a 20 second vulnerability that stacks. Use a defensive at high stacks."),
                T("首领拉离地狱火、地面火焰和传送门小怪。", "Keep the boss away from infernals, fire on the ground and the rift adds."),
            },
            HEALER = {
                T("末日印记 10 秒内必须驱散，驱散时会炸到 5 码内的人，等点名者离开人群再驱散。", "Mark of Doom must be dispelled within 10 seconds. The dispel hits everyone within 5 yards, so wait until the player has left the group."),
                T("混乱之雨持续 6 秒，占承伤约一半，提前开团队减伤。", "Rain of Chaos lasts 6 seconds and is about half of the damage taken. Use raid cooldowns before it."),
                T("传送门开启约 10 秒后出现小鬼，注意被追的队友。", "Imps appear about 10 seconds after a rift opens. Watch the players they chase."),
            },
            DAMAGER = {
                T("狱火挥砍前分组站到首领正面分摊，有易伤的人换下（分组方式按技能说明推断）。", "Groups stand in front of the boss to split Infernal Slash. Players with the vulnerability rotate out (the rotation is inferred from the spell text)."),
                T("末日印记和混沌标记点到自己时离开人群；混沌标记会一路留火并召来地狱火，沿边缘走。", "Leave the group when Mark of Doom or Mark of Chaos is on you. Mark of Chaos leaves fire behind and calls an infernal, so walk along the edge."),
                T("约 90 到 130 秒出现传送门，转火传送门和小鬼，打断小鬼的相位爆炸。", "A rift opens at about 90 to 130 seconds. Switch to the rift and the imps and interrupt their Phase Explosion."),
            },
        },
        mechs = {
            { key = "slash", spell = 1295903, zh = "狱火挥砍", en = "Infernal Slash", kind = "list", guess = true,
              times = { { 10.0, 11.3 }, { 27.8, 38.5 }, { 44.8, 59.9, true }, { 68.9, 79.1 }, { 87.2, 105.8, true }, { 105.4, 132.5, true }, { 127.5, 151.8, true }, { 148.1, 171.3, true }, { 168.7, 195.6, true }, { 187.0, 213.7, true }, { 206.4, 230.6, true }, { 232.8, 232.9, true }, { 253.4, 253.5, true }, { 272.8, 272.9, true }, { 294.8, 294.9, true }, { 316.6, 316.7, true }, { 333.6, 333.7, true }, { 359.1, 359.2, true }, { 378.5, 378.6, true }, { 400.3, 400.4, true }, { 423.3, 423.4, true }, { 441.5, 441.6, true } }, bar = true, text = true, sound = true, sev = 2, voice = "gathershare",
              src = WIN, n = 17,
              act = { ALL = T("到首领正面分摊，有易伤者换下", "Split it in front of the boss, rotate out with the vulnerability"), TANK = T("固定朝向，开减伤", "Keep the boss facing one way, use a defensive") } },
            { key = "marks", spell = 1296016, zh = "军团印记", en = "Marks of the Legion", kind = "list", guess = true,
              times = { { 15.4, 16.2 }, { 55.5, 58.3 }, { 100.2, 105.9 }, { 141.8, 146.0 }, { 183.2, 186.0 }, { 226.8, 231.6 }, { 271.6, 271.7, true }, { 311.7, 311.8, true }, { 357.8, 357.9, true }, { 399.0, 399.1, true }, { 439.1, 439.2, true } }, bar = true, text = true, sound = true, sev = 2, voice = "scattersoon",
              src = WIN, n = 17,
              act = { ALL = T("点名者离开人群", "Marked players leave the group"), HEALER = T("离群后再驱散，10秒内完成", "Dispel after they leave the group, within 10 seconds") },
              follow = {
                  { key = "infernal", spell = 1295816, zh = "地狱火呼唤", en = "Infernal Call", off = { 2.2, 12.9 }, guess = true,
                    bar = false, text = true, sound = false, sev = 1, src = WIN, n = 17,
                    act = { ALL = T("离开地狱火10码", "Stay 10 yards from the infernal") } },
              } },
            { key = "rain", spell = 1295719, zh = "混乱之雨", en = "Rain of Chaos", kind = "list", guess = true,
              times = { { 30.1, 31.5 }, { 60.9, 63.1 }, { 93.0, 97.2 }, { 124.4, 130.0 }, { 155.9, 161.6 }, { 188.0, 193.2 }, { 219.5, 224.3 }, { 255.8, 255.9, true }, { 287.4, 287.5, true }, { 319.0, 319.1, true }, { 350.6, 350.7, true }, { 384.5, 384.6, true }, { 416.0, 416.1, true }, { 447.6, 447.7, true } }, bar = true, text = true, sound = true, sev = 3, say = { HEALER = "aesoon", ALL = "watchstep" },
              src = WIN, n = 17,
              act = { ALL = T("离开火雨，开个人减伤", "Leave the fire, use a personal defensive"), HEALER = T("开团队减伤，连续群疗6秒", "Raid cooldowns, heal the group for 6 seconds") } },
            { key = "rift", spell = 1295984, zh = "虚空撕裂", en = "Nether Tear", kind = "list", guess = true,
              times = { { 90.8, 132.9, true }, { 220.6, 220.7, true }, { 380.9, 381.0, true } }, bar = true, text = true, sound = false, sev = 1,
              src = WIN, n = 12,
              act = { ALL = T("传送门即将开启", "A rift is about to open") } },
            { key = "riftnow", spell = 1295984, zh = "虚空撕裂", en = "Nether Tear", kind = "live", guess = true,
              text = true, sound = true, sev = 3, voice = "newportal", src = WIN, n = 12,
              act = { TANK = T("准备接小怪", "Get ready for the adds"), HEALER = T("留意小怪仇恨", "Watch who the adds attack"), DAMAGER = T("转火传送门", "Switch to the rift") } },
            { key = "imps", spell = 1296562, zh = "召唤小鬼", en = "Imp Summon", kind = "list", times = {}, guess = true,
              bar = true, text = true, sound = true, sev = 2, say = { TANK = "killmob", DAMAGER = "killmob" }, src = WIN, n = 12,
              act = { TANK = T("收拢小鬼", "Gather the imps"), HEALER = T("照看被追的队友", "Look after the players they chase"), DAMAGER = T("击杀小鬼，打断相位爆炸", "Kill the imps, interrupt Phase Explosion") } },
        },
    }
end)

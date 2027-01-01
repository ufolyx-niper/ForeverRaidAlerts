local _, ns = ...
ns.DefineBoss(3347, function()
    local function T(zh, en, npc) return { zh = zh, en = en, npc = npc } end
    local FIT = "时间表重算-1.3.4.md"
    local FIELD = "2026-12-16" -- 1.60.1 after the Hurricane and Force of Nature hotfix
    local COV = "海加尔窗口-1.6.4.json"
    local MAP = 2981

    -- 3347 Council of Thorns. Each druid has its own cycle or list of windows. Tiger's Fury is a separate dispellable buff, not a second cat form.
    return {
        -- 12/16 and 12/23: all 80 logged kicks were Tranquility. Anonymous ends only retire the matching forecast.
        observe={spell=1280634,npc=250085,key="tranq",interrupt=true,lock=15,span=1.5,interval={20.5,23.1},endMatch={slack=.1,channelLimit=4}},
        -- Only an independent model transition near the stun, never the clock alone.
        phaseModel={spell=1289143, power=1, advance=30, slack=.15, transformSlack=1.5},
        phaseTimers = {
            [1289143]={key="stun",npc=250084,event="SUCCEEDED",slot="ring",label="bear",role="DAMAGER",duration=10,lock=12,color={1,.79,.29}},
        },
        -- Compare only. Longest of the four vulnerability recordings: 1.12 s.
        addVoice={key="treants",lead=4.5,avoid={tranq=true,hurricane=true},
                  pace={key="hurricane",npc=250082,min=48,max=49,slack=.15}},
        voiceWindow={key="stun",avoid="tranq",duration=1.12},
        teamRoute="team",
        raidList={ids={1289133,1280468}, possible={includeDispelTypes={Magic=true,Poison=true},isFromPlayerOrPlayerPet=false}},
        id = 3347, map = MAP, zh = "荆棘议会", en = "Council of Thorns",
        -- Stable roster order. Creature IDs from the local raid log, 2026-12-16.
        roster = {
            T("长者森达瑞尔", "Elder Sendariel", 250082), T("星歌夫人", "Lady Starsong", 250083),
            T("贝林·灰叶", "Baelin Ashleaf", 250084), T("梅芙·语风", "Mave Whisperwind", 250085),
        },
        targets = { identity = { 1289136, 1289137, 1289238 }, guard = { "bark", 1289128 }, burst = { "stun", 1289143, voice = "dpshard" } },
        mechs = {
            { key = "tranq", preCue="prepKick", waitCue="kickPrep", spell = 1280634, zh = "宁静", en = "Tranquility", kind = "list", repeatEvery = 21.8, times = { { 20.2, 20.9 }, { 40.9, 43.8 }, { 61.6, 65.9 }, { 82.3, 88.6 }, { 103.0, 111.6 }, { 124.6, 133.4 }, { 145.2, 155.2 }, { 165.8, 177.1 }, { 186.4, 199.5 }, { 207.0, 221.3 }, { 227.9, 243.2 }, { 248.6, 265.0 }, { 274.1, 286.8 }, { 294.7, 307.5 }, { 315.3, 325.2 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "interruptsoon", forecastVoiceOnly = true, src = FIELD, n = 22,
              act = { ALL = T("梅芙读条再打断", "Kick Mave on cast") } },
            -- First cast is unchanged. Subsequent casts are 15 seconds farther apart after the hotfix.
            { key = "hurricane", preCue="windSoon", spell = 1289129, zh = "飓风", en = "Hurricane", kind = "cycle", first = { 30.0, 31.2 }, gap = { 48.5, 48.5 },
              bar = true, text = true, sound = true, sev = 2, voice = "runout", src = FIELD, n = 8,
              act = { ALL = T("跑出去", "Run out of Hurricane"), HEALER = T("抬满全团", "Top raid") } },
            { key = "swarm", spell = 1289133, zh = "群体虫群", en = "Mass Insect Swarm", kind = "list", repeatEvery = 47.0, times = { { 44.9, 50.7 }, { 91.8, 99.4 }, { 137.9, 146.7 }, { 184.0, 196.4 }, { 230.1, 245.2 }, { 277.0, 292.4 }, { 322.0, 341.0 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, role = { HEALER = true }, voice = "aesoon", src = FIELD, n = 22,
              act = { HEALER = T("准备解毒", "Prep poison cleanse") } },
            { key = "treants", spell = 1281765, zh = "自然之力", en = "Force of Nature", kind = "cycle", first = { 15.3, 17.3 }, gap = { 35.1, 35.2 },
              bar = true, text = true, sound = true, sev = 2, lead = 25, say = { TANK = "mobsoon", DAMAGER = "mobsoon" }, src = FIELD, n = 8,
              act = { TANK = T("接树人", "Pick up Treants"), DAMAGER = T("打树人", "Kill Treants") } },
            { key = "roar", spell = 1289145, zh = "强化咆哮", en = "Empowering Roar", kind = "cycle", first = { 60.7, 62.0 }, gap = { 70.5, 70.6 },
              bar = true, text = true, sound = true, sev = 2, role = { TANK = true }, voice = "moveboss", src = FIT, n = 14,
              act = { TANK = T("拉开首领", "Keep bosses apart") } },
            -- 12/16 and 12/23: 28 local applications. The hunter gets a preparation cue before the earliest observed buff.
            { key = "tiger", spell = 1289238, zh = "猛虎之怒", en = "Tiger's Fury", kind = "cycle", first = { 21.4, 22.65 }, gap = { 70.2, 70.4 },
              actionClass = "HUNTER", actionRole = "DAMAGER", barRoles = { TANK = true, HEALER = true },
              audience = T("仅猎人提醒，坦克和治疗只看条", "Hunters only. Bars for tanks and healers."),
              bar = true, text = true, sound = true, lead = 10, emphasize = 3, sev = 3, say = { DAMAGER = "dispelboss" }, src = FIELD, n = 8,
              act = { DAMAGER = T("贝林有增益再宁神", "Tranq Baelin only if buffed") } },
            { key = "cat", spell = 1289136, zh = "猎豹形态", en = "Cheetah Form", kind = "cycle", first = { 5.1, 6.6 }, gap = { 70.4, 70.4 },
              bar = true, text = true, sound = true, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "phasechange" }, src = FIELD, n = 8,
              act = { TANK = T("留好减伤", "Save defensive"), HEALER = T("重点抬坦", "Focus tank heals") },
              follow = {
                  -- public offset from the cat cast
                  { key = "bite", spell = 1289142, zh = "凶猛撕咬", en = "Ferocious Bite", off = { 6.0, 6.8 },
                    bar = true, text = true, sound = true, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "slamincoming" }, src = COV, n = 14,
                    act = { TANK = T("三连咬，留减伤", "Three bites, save defensives"), HEALER = T("三连咬，盯坦", "Three bites, heal tank") } },
              } },
            { key = "bearform", spell = 1289137, zh = "巨熊形态", en = "Bear Form", kind = "cycle", first = { 35.1, 36.5 }, gap = { 70.4, 70.4 },
              bar = true, text = true, sound = false, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, src = FIELD, n = 8,
              act = { TANK = T("留好减伤", "Save defensive"), HEALER = T("重点抬坦", "Focus tank heals") },
              follow = {
                  -- public offset; later Mauls every 6.1 s are the same response
                  { key = "maul", spell = 1289144, zh = "重殴", en = "Maul", off = { 3.9, 5.6 },
                    bar = true, text = true, sound = true, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "slamincoming" }, src = COV, n = 14,
                    act = { TANK = T("轮流减伤", "Repeated hits, rotate defensives"), HEALER = T("抬满坦克", "Keep tank topped") } },
              } },
            { key = "rip", spell = 1289141, zh = "割裂", en = "Rip", kind = "cycle", first = { 15.7, 17.3 }, gap = { 70.4, 70.4 },
              bar = true, text = true, sound = false, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, src = FIELD, n = 8,
              act = { TANK = T("开减伤", "Bleeding, use defensive"), HEALER = T("持续抬坦", "Keep tank up") } },
            -- 12/23 pull 3 kept the fast cadence after round six. Preserve the old upper bounds.
            { key = "bark", spell = 1289128, zh = "树皮术", en = "Barkskin", kind = "list", repeatEvery = 20.6, times = { { 10.5, 11.2 }, { 31.1, 34.2 }, { 51.7, 54.9 }, { 72.3, 76.4 }, { 92.9, 97.1 }, { 113.5, 117.7 }, { 134.1, 139.6 }, { 154.6, 160.2 }, { 175.2, 180.8 }, { 195.8, 203.9 }, { 216.4, 224.6 }, { 237.0, 245.2 }, { 257.6, 262.0 }, { 278.2, 282.7 }, { 298.8, 306.2 }, { 319.4, 326.9 } },
              bar = true, text = true, sound = false, sev = 2, lead = 25, role = { DAMAGER = true }, src = FIELD, n = 18,
              act = { DAMAGER = T("避开树皮目标", "Swap off Barkskin only, check Treants") } },
            { key = "stun", spell = 1289143, caution = 0, prepareRole = "DAMAGER", prepare = T("先看树皮再爆发", "Check Barkskin before burst"), zh = "昏迷", en = "Stun", kind = "cycle", first = { 65.1, 66.5 }, gap = { 70.4, 70.4 },
              bar = true, text = true, sound = true, sev = 2, lead = 25, say = { DAMAGER = "dpshard" }, src = FIELD, n = 8,
              act = { TANK = T("稳住位置", "Hold position"), HEALER = T("抬满全团", "Top raid now"), DAMAGER = T("先看树皮再爆发", "Check Barkskin before burst") } },
        },
    }
end)

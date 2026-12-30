local _, ns = ...
ns.DefineBoss(3348, function()
    local function T(zh, en) return { zh = zh, en = en } end
    local TAIL = "尾项窗口-1.6.5.json"
    local COV = "海加尔窗口-1.6.4.json"
    local MAP = 2981

    -- 3348 Nythus the Dreambound. Windows come from the coverage file; the dream and the waking are live prompts from the long cast recognition.
    return {
        study={limit=32,codes={unpairedEnd=true,noHandle=true,wrongSpell=true,sourceMissing=true,sourceConflict=true,qualified=true,
            unrelated=true,longhold=true,longkeep=true,longsource=true,longexpire=true,longabort=true,longrestore=true,longnewer=true,disabled=true}},
        -- 12/23: the fourth bramble landed 57.131 s after the third. Preserve earlier windows and cover late waves.
        observe={spell=1334278,npc=257210,key="bramble",lock=35,instant=true,interval={50,57.3},confirmAction=true},
        -- A completed dream can time the estimated window even without a waking event.
        phaseFollow={from=1270643,to=1270648},
        phaseTimers = {
            [1270643]={key="dream",npc=250078,event="SUCCEEDED",slot="ring",label="dream",duration=30,lock=32,color={.32,.91,.72}},
            [1270648]={key="waking",npc=250078,event="SUCCEEDED",slot="ring",label="burst",cancel="dream",role="DAMAGER",duration=10,lock=12,color={1,.78,.27}},
        },
        castSource={main=250078},
        teamRoute="team",
        raidList={ids={1271000}, possible={isFromPlayerOrPlayerPet=false,maxDuration=3.1}},
        id = 3348, map = MAP, zh = "缚梦者尼苏斯", en = "Nythus the Dreambound",
        targets = { burst = { "waking", 1270648 } },
        -- 1.6.4: a boss level cast still running 3.3 s after its start is Unstable Dream: the prompt now, and the Dreamless Waking comes 34.9 to
        -- 35.1 s after the cast start. A boss level thorn or huntress with a long cast would be taken for the dream too.
        recog = {
            -- Local evidence only. A cluster never confirms a trapped player.
            plateBatch={key="bramble",level=60,power=1,span=.35,min=3,margin=10,lostSpan=1.5},
            drives = { "waking", "lightning", "decay" },
            -- 1.6.5: Emerald Lightning (2.0 s cast) and Breath of Decay (3.0 s) are named at their success and roll their tables (advance); the dream
            -- (a 5.0 s cast, taken at 3.3 s) clears both tables and plans every round counted from the start of the dream (public fights, not cut).
            casts = {
                { key = "lightning", dur = { 1.8, 2.2 }, gap = { 13.3, 25.1 },
                  reserve={phase="dreamnow",after=120,offsets={{27,38}},label=T("~翡翠闪电","~Emerald Lightning")} },
                -- A 31-34 s gap can span two breaths. Count by the ordinary rhythm; the dream has its own reset.
                { key = "decay", dur = { 2.8, 3.2 }, gap = { 13.5, 22.4 },
                  reserve={phase="dreamnow",after=120,offsets={{33,42}},label=T("~凋零吐息","~Breath of Decay")} },
            },
            long = { { key = "dreamnow", after = 3.3, dedupe = 5.0,
                       rollback = { finishPlan={key="waking",delay=30}, spell = 1270643, npc = 250078, ttl = 6, duration={4.75,5.25} },
                       plan = { { key = "waking", off = { 34.9, 35.1 } } },
                       reset = { { key = "lightning", phase = "dream", freshPhase = true, offs = { { 8.4, 13.4 }, { 21.8, 29.2 }, { 45.0, 49.8 }, { 58.6, 67.6 }, { 75.3, 87.4 }, { 89.7, 106.9 }, { 105.5, 119.9 } } },
                                 { key = "decay", phase = "dream", freshPhase = true, offs = { { 13.3, 16.2 }, { 31.5, 48.6 }, { 45.0, 66.0 }, { 63.0, 84.2 }, { 80.9, 103.6 }, { 98.2, 110.3 }, { 116.1, 119.5 } } } } } },
        },
        mechs = {
            { key = "lightning", spell = 1296416, zh = "翡翠闪电", en = "Emerald Lightning", kind = "list", times = { { 8.3, 10.6 }, { 21.6, 26.6 }, { 36.3, 43.6 }, { 58.1, 64.1 }, { 71.6, 79.8 }, { 94.4, 103.2 }, { 108.1, 121.4 }, { 125.0, 138.4 }, { 139.1, 157.4 }, { 152.7, 174.4 }, { 169.7, 193.1 }, { 186.6, 210.8 }, { 200.0, 227.3 }, { 214.5, 244.3 }, { 230.3, 262.5 }, { 244.8, 279.4 }, { 261.8, 280.9 }, { 277.5, 292.2 }, { 294.5, 306.7 }, { 311.9, 324.1 }, { 330.5, 335.9 }, { 345.8, 345.9 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "scatter", src = TAIL, n = 14, guess = true,
              act = { ALL = T("分散", "Spread"), HEALER = T("抬满全团", "Top raid") } },
            { key = "decay", spell = 1315237, zh = "凋零吐息", en = "Breath of Decay", kind = "list", times = { { 12.5, 15.0 }, { 29.5, 33.9 }, { 46.1, 65.2 }, { 64.7, 83.6 }, { 84.0, 102.9 }, { 99.4, 120.3 }, { 116.9, 138.5 }, { 133.9, 157.9 }, { 152.9, 174.9 }, { 169.9, 195.5 }, { 188.1, 213.7 }, { 205.2, 231.9 }, { 222.2, 249.1 }, { 240.5, 268.5 }, { 258.7, 286.8 }, { 275.7, 301.1 }, { 308.2, 320.5 }, { 326.4, 332.3 }, { 348.3, 348.4 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "breathsoon", src = TAIL, n = 14, guess = true,
              act = { TANK = T("背对人群，准备换坦", "Face away, prep swap"), HEALER = T("抬满高层坦", "Top stacked tank"), ALL = T("躲正面", "Avoid frontal") } },
            { key = "bramble", forecastTone="killmob", preCue={TANK="brambleSoon", DAMAGER="brambleSoon", HEALER="heals"}, onCue={TANK="breakBrambles", DAMAGER="breakBrambles", HEALER="healTrapped"}, repeatEvery=51, spell = 1334278, zh = "碾压荆棘", en = "Crushing Brambles", kind = "list", times = { { 30.0, 34.3 }, { 80.1, 87.8 }, { 131.1, 140.9 }, { 182.0, 195.9 }, { 233.0, 247.7 }, { 284.0, 297.9 }, { 335.0, 351.6 } },
              bar = true, text = true, sound = true, sev = 3, lead = 25, say = { TANK = "killmob", DAMAGER = "killmob", HEALER = "aesoon" }, src = TAIL, n = 14,
              act = { TANK = T("打荆棘", "Break brambles"), HEALER = T("抬满被困者", "Top trapped player"), DAMAGER = T("打荆棘", "Break brambles") } },
            { key = "dream", confirmDelay = 4, spell = 1270643, zh = "不稳定的梦境", en = "Unstable Dream", merge = "dream", kind = "list", times = { { 47.1, 54.4 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "phasechange", src = COV, n = 14,
              act = { TANK = T("稳住位置", "Hold position"), HEALER = T("全力治疗", "Max healing"), DAMAGER = T("集中输出", "Focus damage") } },
            { key = "dreamnow", spell = 1270643, zh = "不稳定的梦境", en = "Unstable Dream", merge = "dream", kind = "live",
              text = true, sound = true, sev = 2, voice = "phasechange", src = COV, n = 14,
              act = { TANK = T("稳住位置", "Hold position"), HEALER = T("全力治疗", "Max healing"), DAMAGER = T("集中输出", "Focus damage") } },
            { key = "waking", preCue={DAMAGER="vulnSoon"}, spell = 1270648, zh = "无梦苏醒", en = "Dreamless Waking", kind = "list", times = { { 82.1, 89.4 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, say = { DAMAGER = "dpshard" }, src = COV, n = 14,
              act = { TANK = T("保持朝向", "Hold boss facing"), HEALER = T("补满全团", "Top raid"), DAMAGER = T("开爆发", "Burst") } },
        },
    }
end)

local _, ns = ...
ns.DefineBoss(3343, function(lib)
    local function T(zh, en) return { zh = zh, en = en } end
    local FIT = "时间表重算-1.3.4.md"
    local TAIL = "尾项窗口-1.6.5.json"
    local COV = "海加尔窗口-1.6.4.json"
    local MAP = 2981

    -- Tracker Stillwind. A public arrow start retires the current estimate only.
    local boss = {
        auditAuras={1294353,1294444},
        recog = {},
        phaseEvidence={spell=1285990,from="frost",to="fire",check=1.8,estimate=3},
        phaseTimers = {
            [1285990]={key="howling",npc=250074,event="START",slot="ring",label="wind",priority=3,danger=true},
        },
        observe={spell=1288850,npc=250074,key="arrow",lock=14,span=1},
        teamRoute="team",
        raidList={ids={1287976,1294353}},
        id = 3343, map = MAP, zh = "追踪者静风", en = "Tracker Stillwind",
        milestones = {
            [1] = { npc = 250074, solo = true, { 15, "enrage", T("狂怒", "Enrage soon"), TANK = T("准备减伤", "Prep defence"), HEALER = T("准备群疗", "Prep healing") } },
        },
        mechs = {
            { key = "barb", spell = 1287976, zh = "锯齿倒刺", en = "Serrated Barb", kind = "list", times = { { 5.6, 16.4 }, { 36.4, 62.2 }, { 67.6, 82.8 }, { 89.5, 108.5 }, { 110.5, 154.3 }, { 153.1, 174.9 }, { 173.7, 200.7 }, { 198.8, 246.3 }, { 244.6, 258.4 } },
              bar = true, text = true, sound = false, sev = 2, lead = 25, role = { HEALER = true }, src = TAIL, n = 14,
              act = { HEALER = T("抬满点名者", "Top marked player") } },
            { key = "multishot", warnBefore = 2, spell = 1293958, zh = "Multi-Shot", en = "Multi-Shot", kind = "list", times = { { 10.5, 12.2 }, { 31.1, 32.8 }, { 102.6, 104.6 }, { 123.2, 125.2 }, { 193.5, 196.6 }, { 214.2, 217.2 } }, loop = 2,
              bar = true, text = true, sound = true, sev = 2, voice = "frontal", src = FIT, n = 14,
              act = { ALL = T("横移", "Sidestep"), HEALER = T("抬满中招者", "Top hit players") } },
            { key = "howling", spell = 1285990, zh = "Howling Wind", en = "Howling Wind", kind = "list", times = { { 55.8, 57.2 }, { 84.6, 86.3 }, { 148.0, 149.4 }, { 177.2, 178.5 } }, loop = 2,
              bar = true, text = true, sound = true, sev = 2, voice = "movecenter", src = FIT, n = 14,
              act = { ALL = T("留出击退空间", "Leave space behind you for knockback") } },
            { key = "frost", spell = 1294274, zh = "冰霜武装", en = "Frost Armament", kind = "list", times = { { 45.1, 46.5 }, { 137.1, 138.5 }, { 228.7, 230.8 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "phasechange", src = COV, n = 14,
              act = { TANK = T("站中场", "Stay center"), HEALER = T("准备群疗", "Prep raid heals"), ALL = T("准备放陷阱", "Prep traps") } },
            { key = "fire", spell = 1294270, zh = "火焰武装", en = "Fire Armament", kind = "list", times = { { 91.0, 92.5 }, { 183.2, 184.6 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "phasechange", src = COV, n = 14,
              act = { TANK = T("背对人群", "Face boss away"), HEALER = T("加强抬坦", "Heavy tank healing"), ALL = T("躲正面", "Avoid frontal") } },
            { key = "arrow", spell = 1288850, waitCue="trapRisk", forecastVoiceOnly=true, zh = "冰冻箭", en = "Freezing Arrow", kind = "list", times = { { 51.8, 60.6 }, { 68.8, 77.6 }, { 88.3, 89.9 }, { 143.4, 152.9 }, { 160.5, 165.2 }, { 180.8, 182.2 }, { 234.8, 240.2 }, { 251.9, 256.0 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, voice = "watchstep", src = "2026-12-29", n = 14,
              act = { ALL = T("点名放边，躲开", "Marked, drop at edge, leave") } },
            { key = "pierce", spell = 1288908, zh = "刺穿护甲", en = "Pierce Armor", kind = "list", times = { { 60.7, 62.2 }, { 82.0, 88.7 }, { 152.9, 154.3 }, { 173.7, 181.9 }, { 244.5, 246.5 } },
              bar = true, text = true, sound = true, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "swapsoon" }, src = COV, n = 14,
              act = { TANK = T("准备换坦", "Prep tank swap"), HEALER = T("抬满坦克", "Top tank") } },
            -- guess
            { key = "enrage", spell = 1288972, zh = "狂怒", en = "Enrage", caution = 0, prepare = T("预留减伤", "Save defensives for Enrage"), kind = "list", times = { { 170.0, 230.0 } },
              stage = "prepare", bar = false, text = true, sound = true, sev = 2, lead = 25, role = { TANK = true, HEALER = true }, say = { TANK = "slamincoming", HEALER = "aesoon" }, src = COV, n = 14, guess = true,
              act = { TANK = T("轮流减伤", "Rotate defensives"), HEALER = T("留好团队减伤", "Save raid defensives") } },
        },
    }
    local mod={}
    local sources={{"boss1"},{"target"},{"focus"}}
    local function sample(npc,threshold)
        local token
        for _,one in ipairs(sources) do
            local u=one[1]
            if lib.query(UnitExists,u)==true and lib.query(ns.PublicCreature,u)==npc
                and lib.query(UnitIsPlayer,u)==false and lib.query(UnitCanAttack,"player",u)==true then
                if lib.query(UnitIsDeadOrGhost,u)~=false then return nil,"inactive" end
                local hp=lib.readHP(one,npc)
                if hp then
                    if hp<=threshold or hp>threshold+3 then return nil,hp<=threshold and "passed" or "above" end
                    token=token or u
                end
            end
        end
        return token,token and "near" or "missing"
    end
    function mod.discardPending(r) r.previous=nil end
    function mod.init(r)
        local line=boss.milestones[1]
        local m=boss.byKey[line[1][2]]
        local function poll()
            local now=ns.Now()
            if now+5>m.times[1][1] then pcall(ns.HPTrace,"enrage","expired");return end
            local u,state
            if not ns.db.enabled or not ns.TrialOn("recast") then state="disabled"
            elseif not ns.RoleOK(m) then state="role"
            elseif ns.MechOn(boss,m,"text") or ns.MechOn(boss,m,"sound") then
                u,state=sample(line.npc,line[1][1])
            else state="off" end
            pcall(ns.HPTrace,"enrage",state)
            if u and u==r.previous and now-r.lastRead<=1 and ns.EarlyPreparation(boss,m) then pcall(ns.HPTrace,"enrage","accepted");return end
            r.previous,r.lastRead=u,now
            lib.later(r,.5,poll)
        end
        lib.later(r,.5,poll)
    end
    return boss,mod
end)

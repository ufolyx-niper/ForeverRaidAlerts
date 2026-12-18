local _, ns = ...
ns.DefineBoss(3489, function(lib)
    local function T(zh, en) return { zh = zh, en = en } end
    local WIN = "深穴窗口-1.6.6.json"
    local MAP = 3052

    -- 3489 Khalith the Dreadspinner (with Broodweaver Arrax, who casts Pierce and Blight; the client database has no Chinese name for Arrax).
    local boss = {
        id = 3489, map = MAP, zh = "恐网者卡利斯", en = "Khalith the Dreadspinner",
        recog = {
            quietGuess = true,
            drives = { "pierce", "fixate" },
            pierceDur = { 1.8, 2.3 },          -- measured: Dreadful Pierce cast time (a success inside it rolls the table, advance)
            pierceGap = { 12.1, 18.2 },        -- measured: the start of a cast to the next start
            pierceDedupe = 8.0,                -- engineering: starts less than this apart on two tokens are one cast
            fixateDur = { 0.7, 1.4 },          -- measured 0.94 to 1.03: the cast of Fixate before its channel
            fixateGap = { 19.8, 22.3 }, fixateDedupe = 4.0,                -- measured: start to the next start (209 of 240 gaps; a shorter or longer one follows a Fixate that ended early or a Coiled Gallows)
            gallowsDur = { 3.7, 4.4 }, gallowsDedupe = 6.0,                -- measured 3.99 to 4.02: Coiled Gallows
            minDur = 0.5,
        },
        brief = {
            TANK = {
                T("一名坦克只拉 Broodweaver Arrax，卡利斯追人不用坦。", "One tank holds Broodweaver Arrax only. Khalith chases players and is not tanked."),
                T("恐怖穿刺约每 15 秒一次，每次开减伤或药水。", "Dreadful Pierce comes about every 15 seconds. Use a defensive or potion each time."),
                T("先死的一方会让另一方狂暴，两个首领要同时击杀。", "Whichever boss dies first enrages the other. Kill both at the same time."),
            },
            HEALER = {
                T("恐怖穿刺读条前给坦克套盾，命中后重点治疗。", "Shield the tank before Dreadful Pierce finishes and focus the tank after it lands."),
                T("毁灭凋零全团自然伤害并中毒，占承伤约 60%，留一名治疗专门盯坦克，不要所有人去解毒。", "Ruinous Blight deals raid-wide nature damage and poison, about 60% of damage taken. Keep one healer on the tank and do not send every healer to cleanse."),
                T("解毒职业优先解血量最低的人。", "Cleansers target the lowest players first."),
            },
            DAMAGER = {
                T("被凝视锁定时绕着 Arrax 跑圈，不被追上；近战在凝视结束时离开卡利斯。", "When fixated, run circles around Arrax and do not get caught. Melee players leave Khalith when the fixate ends."),
                T("单体打 Arrax，顺劈带卡利斯，让两者血量同步。", "Single-target Arrax and cleave Khalith to keep their health even."),
                T("队友被盘绕的绞架裹住时立刻打破蛛网，避开地上的网。", "When Coiled Gallows webs a teammate, break the web or cocoon at once. Do not step on webs on the ground."),
            },
        },
        mechs = {
            { key = "blight", spell = 1292328, zh = "毁灭凋零", en = "Ruinous Blight", kind = "list",
              times = { { 20.2, 21.1 }, { 45.8, 47.2 }, { 71.3, 73.4 }, { 96.4, 99.8 }, { 121.8, 126.6 }, { 147.2, 152.2 }, { 172.6, 177.8 }, { 198.9, 204.6 }, { 224.8, 230.2 }, { 250.5, 255.7 }, { 276.0, 282.5, true }, { 301.0, 308.0, true }, { 326.0, 334.0, true } }, bar = true, text = true, sound = true, sev = 2, voice = "aesoon",
              role = { HEALER = true },
              src = WIN, n = 24,
              act = { HEALER = T("一人盯坦，能解毒者解毒", "One healer stays on the tank. Those who can cleanse do so") } },
            { key = "pierce", spell = 1292327, zh = "恐怖穿刺", en = "Dreadful Pierce", kind = "list",
              times = { { 10.1, 11.2 }, { 22.7, 29.3 }, { 37.3, 45.1 }, { 50.6, 61.7 }, { 65.4, 76.7 }, { 80.0, 92.6 }, { 93.3, 108.3, true }, { 107.9, 124.3, true }, { 121.2, 142.2, true }, { 133.5, 158.0, true }, { 151.7, 172.6, true }, { 167.9, 189.7, true }, { 181.8, 203.1, true }, { 196.3, 220.1, true }, { 213.4, 237.2, true }, { 226.8, 250.6, true }, { 243.8, 261.1, true }, { 262.0, 265.5, true }, { 280.0, 280.1, true }, { 290.0, 306.0, true }, { 306.0, 324.0, true } }, bar = true, text = true, sound = true, sev = 2, voice = "defensive",
              role = { TANK = true, HEALER = true },
              src = WIN, n = 24,
              act = { TANK = T("开减伤或药水", "Use a defensive or a potion"), HEALER = T("读条前给坦克套盾", "Shield the tank before the cast ends") } },
            -- the player who is chased has a voice of his own (AuraList.lua)
            { key = "fixate", spell = 1308207, zh = "凝视", en = "Fixate", kind = "list",
              times = { { 0.0, 0.1 }, { 19.8, 22.3 }, { 40.6, 43.3, true }, { 41.6, 65.7, true }, { 63.5, 86.7, true }, { 84.5, 107.7, true }, { 98.3, 128.8, true }, { 120.1, 149.8, true }, { 139.5, 170.8, true }, { 145.6, 191.8, true }, { 166.6, 210.8, true }, { 187.6, 232.7, true }, { 202.7, 253.7, true }, { 223.7, 265.8, true }, { 244.7, 286.8, true }, { 265.7, 265.8, true } }, bar = true, text = true, sound = false, sev = 1,
              src = WIN, n = 24,
              act = { ALL = T("凝视可能提前换人，近战离开", "Fixate may change target early. Melee, back away") } },
            { key = "gallows", spell = 1308194, zh = "盘绕的绞架", en = "Coiled Gallows", kind = "live",
              text = true, sound = true, sev = 3, say = { DAMAGER = "killmob" }, src = WIN, n = 11,
              act = { TANK = T("留意被裹住的队友", "Watch for a webbed teammate"), HEALER = T("抬住被裹住的队友", "Keep the webbed teammate alive"), DAMAGER = T("立刻打破蛛网", "Break the web at once") } },
        },
    }
    local DEF_MIN_DUR, EPS, STOP_GRACE, duration, emit = lib.DEF_MIN_DUR, lib.EPS, lib.STOP_GRACE, lib.duration, lib.emit
    local isCastEvent, note, qAdvance, tokenOK, tokenStart = lib.isCastEvent, lib.note, lib.qAdvance, lib.tokenOK, lib.tokenStart
    local unreadable = lib.unreadable

    -- 3489 Khalith the Dreadspinner. Paired per unit token (nameplateN, target, focus); a token that changes its unit drops its candidate. Dreadful Pierce is named by
    -- its duration and rolls its table (the same cast seen on another token counts once); Fixate is a cast of about one second that turns into a channel of the same
    -- unit; Coiled Gallows is the only cast of 4 seconds (a prompt).

    local R3489 = { name = "3489", trial = "recast" }
    local mod3489 = {}

    function mod3489.init(r) r.s = { tok = {}, fix = {}, lastPierce = nil, lastFix = nil, lastGallows = nil } end

    function mod3489.cast(r, short, unit, guid, hostile, level)
        local rc, st = r.rc, r.s
        if not isCastEvent(short) and short ~= "CHANNEL_START" then return end
        if not tokenOK(unit) then return end
        if hostile == nil then unreadable(r, short); return end
        if hostile ~= true then return end
        local now = GetTime()
        if short == "START" then tokenStart(r, unit, guid, rc.gallowsDur[2] + DEF_MIN_DUR); return end
        local c = st.tok[unit]
        if short == "CHANNEL_START" then
            local f = st.fix[unit]
            local s = c and duration(c, now, rc.fixateDur) or f and now - f.t <= 0.3 and f.s or nil
            st.tok[unit], st.fix[unit] = nil, nil
            if s and (st.lastFix == nil or math.abs(s - st.lastFix) >= rc.fixateDedupe - EPS) then
                -- An early retarget starts its channel before the ordinary next window. Keep the regular clock for all other casts.
                if (st.lastFix or s >= rc.fixateDedupe) and s - (st.lastFix or 0) < rc.fixateGap[1] - EPS then
                    emit(r, R3489, "fixate", "channel", nil, "live", s)
                end
                st.lastFix = s
                qAdvance(r, R3489, "fixate", "channel", s, rc.fixateGap)
            end
            return
        end
        if not c then return end
        if short == "SUCCEEDED" then
            if guid ~= nil and c.guid ~= nil and guid ~= c.guid then return end
            if now - c.t < (rc.minDur or DEF_MIN_DUR) then return end
            st.tok[unit] = nil
            local s = duration(c, now, rc.fixateDur)
            if s then st.fix[unit] = { s = s, t = now } end
            s = duration(c, now, rc.pierceDur)
            if s then
                if st.lastPierce ~= nil and math.abs(s - st.lastPierce) < rc.pierceDedupe - EPS then note(r, R3489, "pierce", "dup", s)
                else
                    st.lastPierce = s
                    qAdvance(r, R3489, "pierce", "cast", s, rc.pierceGap)
                end
                return
            end
            s = duration(c, now, rc.gallowsDur)
            if s and (st.lastGallows == nil or s - st.lastGallows >= rc.gallowsDedupe - EPS) then
                st.lastGallows = s
                emit(r, R3489, "gallows", "cast", nil, "live", s)
            end
        elseif now - c.t >= STOP_GRACE then
            st.tok[unit] = nil
        end
    end

    function mod3489.tokenGone(r, unit)
        r.s.tok[unit], r.s.fix[unit] = nil, nil
    end
    return boss, mod3489
end)

local _, ns = ...
-- Onyxia's Lair (map 249), encounter 1084, 40 players. No expected bars and no mechanism rows: the phases are decided by
-- health, which the addon cannot read, and the local logs hold too few fights to fit a timetable (证据/机制表/1084.md section 4).
-- brief: briefing card, three lines per role, from 证据/调查/首领技能应对.md lines 832 to 841 (证据/机制表/1084.md section 2).
-- The sound for the fear on you is in Data/AuraList.lua (22686, DBM-Raids-Vanilla).
local function T(zh, en) return { zh = zh, en = en } end
ns.Boss({
    id = 1084, map = 249, zh = "奥妮克希亚", en = "Onyxia",
    brief = {
        TANK = {
            T("把首领拉到北墙，头朝墙，背靠墙站，翼击会击退。", "Tank the boss at the north wall, facing the wall, with your back to a wall. Wing Buffet knocks back."),
            T("升空阶段在两侧聚拢雏龙，等群体伤害清掉。", "In the air phase, gather the whelps on each side for area damage."),
            T("落地后先建立仇恨。恐惧咆哮前请牧师给防护恐惧结界。", "After she lands, build threat first. Ask a priest for Fear Ward before Bellowing Roar."),
        },
        HEALER = {
            T("升空阶段分散站位，彼此间隔 8 到 10 码，火球会波及附近的人。", "In the air phase stand 8 to 10 yards apart. Fireball also hits players nearby."),
            T("深呼吸时向火焰直线的两侧移动，不要沿着直线跑。", "On Deep Breath move to either side of the line of fire. Do not run along it."),
            T("落地后恐惧咆哮会恐惧全团，提前放战栗图腾或使用防恐惧手段。", "After she lands, Bellowing Roar fears the raid. Place Tremor Totem or use fear protection in advance."),
        },
        DAMAGER = {
            T("只站首领两侧，不站正面和身后。龙尾扫击会把人扫进蛋窝。", "Stand at her sides only, never in front or behind. Tail Sweep throws players into the egg pits."),
            T("升空阶段彼此间隔 8 到 10 码。深呼吸时向直线两侧移动。", "In the air phase stand 8 to 10 yards apart. On Deep Breath move to either side of the line."),
            T("落地后先停手，等坦克建立仇恨。不要站在地面裂缝上。", "After she lands, hold damage until the tank has threat. Do not stand on the cracks in the floor."),
        },
    },
    mechs = {},
})

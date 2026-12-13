local _, ns = ...

local zh = {
    title = "永恒团本警报",
    testNote = "版本 %s。记录器始终开启。",
    openPanel = "打开设置窗口",
    enabled = "启用提醒（关闭后只采集数据：不显示任何提醒，不播放声音，记录照常）",
    collectOn = "已切换为只采集数据：不显示任何提醒，记录照常。恢复请输入 /fra collect off",
    collectOff = "已恢复提醒。",
    collectBlocked = "当前为只采集数据，不显示任何提醒。输入 /fra collect off 恢复。",
    collectFile = "打完后先 /reload 或正常退出游戏，再发送文件 WTF\\Account\\<账号>\\SavedVariables\\ForeverRaidAlerts.lua",
    unlock = "解锁并拖动位置", lock = "锁定位置",
    preview = "预览", resetAll = "全部恢复默认", openLog = "查看最近一场记录",
    anchor_bars = "计时条", anchor_emph = "临近强调条", anchor_text = "中央提醒",
    scale = "缩放", reset = "恢复默认",
    emphasize = "临近强调阈值（秒）", barWidth = "计时条宽度", lead = "计时条提前显示（秒，0 为整轮显示）",
    channel = "声音通道",
    secLayout = "位置与大小", secTrial = "试用项（均未实战。团本首领读条显示与灵魂束缚识别默认开，其余默认关）", secMech = "首领机制", secAura = "本人减益声音", secSwap = "换坦提示音（另一名坦克中招时）",
    trial_resync = "班达拉尔、腐朽古树：用首领引导信号校准计时",
    trial_dgid = "五人本（通灵学院、斯坦索姆）：按技能编号提示",
    trial_dgcast = "五人本：显示当前目标的读条（技能名、图标、目标）",
    castText = "读条时显示大字（技能名 → 目标）",
    castSound = "五人本目标读条提示音",
    castSound_builtin = "内置提示音", castSound_off = "不播",
    castSoundNote = "插件无法判断这次读条能否打断，所以只播提示音。",
    voice = "语音包", voice_auto = "自动（%s）", voice_none = "不使用", voice_nonefound = "未安装",
    noKick = "不可打断",
    trial_dgaura = "五人本（通灵学院、斯坦索姆）：本人减益声音",
    colBar = "条", colText = "大字", colSound = "声音",
    expected = "预计：%s", kick = "打断：%s", genericCast = "首领读条", anyMoment = "随时",
    rangeFmt = "%s（浮动 %.0f 秒）",
    st_registered = "已注册", st_waiting = "等待脱战或限制解除", st_nosound = "无可用声音", st_noapi = "客户端缺少所需接口", st_nounit = "需坦克职责与另一坦克",
    st_off = "已关闭", st_idle = "不在该副本", st_failed = "注册失败", st_stuck = "移除失败，重载界面后恢复",
    unverified = "未验证",
    pvBar1 = "预览：临近强调", pvBar2 = "预览：范围条", pvBar3 = "预览：普通条", pvCast = "预览：读条", pvText = "预览：大字提示",
    logTitle = "最近一场记录（Ctrl+A 全选，Ctrl+C 复制）", noLog = "还没有记录。打过一场首领战后再看。",
    close = "关闭",
    dungeons = "五人本候选技能",
    statusLine = "本版所有提醒均为未实战：预计提醒及其到点声音，形状识别提示及其后的预计提醒，本人音效，换坦提示音，减益图标栏，团本首领读条显示。班达拉尔与腐朽古树的预计条按本机日志校准。",
    role = "我的职责", role_auto = "自动（取团队职责）", role_TANK = "坦克", role_HEALER = "治疗", role_DAMAGER = "输出", role_NONE = "全部职责",
    trial_raidcast = "团本：显示首领读条（技能名、图标、目标，未实战）",
    trial_pattern = "鬼影缠身的卡斯里斯：按事件形状识别灵魂束缚并提示（未实战）",
    eventAct = "%s：%s",
    auraVoice = "本人减益和换坦提示使用语音包音频（语音包无该音频时用内置音）",
    timerVoice = "到点提示使用语音包音频（语音包无该音频时用内置音）",
    voiceCount = "当前地图本人减益：语音 %d 条，内置音 %d 条",
    mode_voice = "语音", mode_builtin = "内置音", modeSep = "，",
    anchor_brief = "要点卡",
    briefWipe = "灭团后显示要点卡（点击卡片关闭）",
    coverSpell = "按技能编号识别到时", coverList = "仅开场 %d 次", coverCycle = "循环", coverEvent = "识别到时", coverFollow = "随 %s 之后",
    audition = "试听本版新增语音", auditionNone = "未试听",
    voiceText = {
        kickcast = "打断", interruptsoon = "准备打断", defensive = "开减伤", attacktotem = "打图腾",
        swapsoon = "准备换坦", scatter = "分散", scattersoon = "准备分散", aesoon = "全团伤害",
        mobsoon = "小怪即将出现", breathsoon = "吐息", ghostsoon = "灵魂即将出现", killspirit = "转火灵魂",
        killmob = "转火小怪", runout = "跑出范围", keepmove = "保持移动", frontal = "躲开正面",
        movecenter = "移到中间", watchstep = "注意脚下", pushbackincoming = "击退即将到来", slamincoming = "重击即将到来",
        changemt = "换坦", tauntboss = "嘲讽首领",
    },
    wideText = { defensive = "准备减伤", attacktotem = "图腾即将出现" },
    dbmNotice = "检测到 DBM-Raids-Forever 时在聊天框提示一次（下次登录生效）",
    dbmNoticeMsg = "检测到 DBM-Raids-Forever 团本模块，两者可能重复显示。建议在插件列表里停用 DBM-Raids-Forever，保留核心与语音包。可在设置窗口关闭本提示。",
    expectedAct = "预计 · %s：%s", barExpected = "预计 · %s",
    briefNone = "还没有遭遇",
    pvBrief = "预览：要点卡", pvBrief1 = "样例要点一", pvBrief2 = "样例要点二", pvBrief3 = "样例要点三",
    pageHome = "总览", pageBoss = "首领", pageLook = "外观与位置", pageSound = "声音", pageData = "记录与试用功能",
    anchor_cast = "首领读条", center = "水平居中",
    snap = "拖动时吸附到屏幕竖直中线", emphSeparate = "单独显示临近强调条",
    font = "字体", font_standard = "标准", font_name = "单位名称字体", font_damage = "伤害数字字体",
    texture = "计时条材质", texture_classic = "经典", texture_flat = "纯色", texture_smooth = "平滑",
    resetPage = "恢复本页默认设置", unlockBlocked = "首领战中无法解锁位置。",
    zoneHyjal = "海加尔山", zoneDeeps = "深穴", zoneOnyxia = "奥妮克希亚的巢穴", showBrief = "查看要点卡", noMechs = "本场没有可单独设置的机制提醒。",
    pvSample = "样例条", pvCastSample = "样例：首领读条", pvCastText = "样例：读条文字",
    secBlocks = "提醒位置", secStyle = "样式", secTiming = "计时条", secRecord = "战斗记录", secRole = "职责",
    channel_Master = "主音量", channel_SFX = "音效", channel_Dialog = "对话",
    anchor_aura = "本人减益栏", anchor_cotank = "另一名坦克减益栏", pvOtherTank = "另一名坦克",
    secAuraBar = "减益图标栏", auraBarSelf = "显示本人减益栏", auraBarCotank = "显示另一名坦克减益栏",
    auraBarBossOnly = "只显示首领或职责相关的减益（关闭后显示除玩家和宠物施加以外的全部减益）",
    auraBarNote = "图标、层数和剩余时间由游戏绘制。插件无法按层数发出提醒。只在三座团本内显示。",
    ab_off = "已关闭", ab_away = "不在团本内", ab_noapi = "客户端缺少所需接口", ab_suspended = "名单有变，等待重新绑定",
    ab_waiting = "等待限制解除", ab_nounit = "需坦克职责与另一坦克", ab_failed = "配置失败，将重试",
    ab_degraded = "部分图标未就绪", ab_ready = "已就绪",
}
local en = {
    title = "Forever Raid Alerts",
    testNote = "Version %s. The recorder is always on.",
    openPanel = "Open settings window",
    enabled = "Enable alerts (when off: collect data only, no alerts, no sounds, recording continues)",
    collectOn = "Collect-only mode is on: no alerts are shown, recording continues. Type /fra collect off to restore alerts.",
    collectOff = "Alerts are back on.",
    collectBlocked = "Collect-only mode is on, so nothing is shown. Type /fra collect off to restore alerts.",
    collectFile = "After the raid, /reload or log out normally, then send the file WTF\\Account\\<account>\\SavedVariables\\ForeverRaidAlerts.lua",
    unlock = "Unlock and drag", lock = "Lock positions",
    preview = "Preview", resetAll = "Reset everything", openLog = "Show last recording",
    anchor_bars = "Timer bars", anchor_emph = "Emphasized bars", anchor_text = "Central alerts",
    scale = "Scale", reset = "Reset",
    emphasize = "Emphasize threshold (s)", barWidth = "Bar width", lead = "Show bars this many seconds early (0 = whole cycle)",
    channel = "Sound channel",
    secLayout = "Position and size", secTrial = "Trial items (all untested in real raids. The raid boss cast display and the Soul Tether recognition are on by default, the rest are off)", secMech = "Boss mechanics", secAura = "Sounds for debuffs on you", secSwap = "Tank swap sounds (when another tank is hit)",
    trial_resync = "Bandalar, Ancient of Decay: resync timers from the boss channel signal",
    trial_dgid = "Five-man dungeons (Scholomance, Stratholme): alerts by spell ID",
    trial_dgcast = "Five-man dungeons: show the current target's cast (name, icon, target)",
    castText = "Large text on a cast (spell → target)",
    castSound = "Dungeon target cast sound",
    castSound_builtin = "Built-in sound", castSound_off = "None",
    castSoundNote = "The addon cannot tell whether this cast can be interrupted, so it plays only a notification sound.",
    voice = "Voice pack", voice_auto = "Automatic (%s)", voice_none = "Not used", voice_nonefound = "none installed",
    noKick = "Cannot interrupt",
    trial_dgaura = "Five-man dungeons (Scholomance, Stratholme): sounds for debuffs on you",
    colBar = "Bar", colText = "Text", colSound = "Sound",
    expected = "Expected: %s", kick = "Interrupt: %s", genericCast = "Boss cast", anyMoment = "any moment",
    rangeFmt = "%s (varies %.0f s)",
    st_registered = "registered", st_waiting = "waiting (combat or restriction)", st_nosound = "no sound available", st_noapi = "API missing", st_nounit = "No other tank",
    st_off = "off", st_idle = "not in this instance", st_failed = "registration failed", st_stuck = "could not remove, reload the UI",
    unverified = "unverified",
    pvBar1 = "Preview: emphasized", pvBar2 = "Preview: range bar", pvBar3 = "Preview: bar", pvCast = "Preview: cast", pvText = "Preview: large text",
    logTitle = "Last recording (Ctrl+A to select all, Ctrl+C to copy)", noLog = "No recording yet. Check again after a boss fight.",
    close = "Close",
    dungeons = "Five-man candidate spells",
    statusLine = "All alerts in this version are untested in real raids: expected alerts and their sounds, shape recognition prompts and the expected alerts after them, sounds for debuffs on you, tank swap sounds, debuff icons and the raid boss cast display. The expected bars for Bandalar and Ancient of Decay are calibrated against local logs.",
    role = "My role", role_auto = "Automatic (group role)", role_TANK = "Tank", role_HEALER = "Healer", role_DAMAGER = "Damage", role_NONE = "All roles",
    trial_raidcast = "Raids: show boss casts (name, icon, target, untested in real raids)",
    trial_pattern = "Kathris the Haunted: recognise Soul Tether from the shape of its events and show a prompt (untested)",
    eventAct = "%s: %s",
    auraVoice = "Use voice pack clips for debuffs on you and for tank swap alerts (the built-in sound when the pack lacks the clip)",
    timerVoice = "Use voice pack clips for timer sounds (the built-in sound when the pack lacks the clip)",
    voiceCount = "Debuffs on you on this map: %d with a clip, %d with the built-in sound",
    mode_voice = "voice", mode_builtin = "built-in", modeSep = ", ",
    anchor_brief = "Briefing card",
    briefWipe = "Show the briefing card after a wipe (click the card to close it)",
    coverSpell = "When recognised by spell ID", coverList = "Opening only, %d times", coverCycle = "Repeats", coverEvent = "When recognised", coverFollow = "After %s",
    audition = "Play the voice clips added in this version", auditionNone = "Not played yet",
    voiceText = {
        kickcast = "Interrupt", interruptsoon = "Prepare to interrupt", defensive = "Use a defensive", attacktotem = "Attack the totem",
        swapsoon = "Prepare to swap tanks", scatter = "Spread out", scattersoon = "Prepare to spread out", aesoon = "Raid damage",
        mobsoon = "Adds incoming", breathsoon = "Breath", ghostsoon = "Spirits incoming", killspirit = "Switch to the spirits",
        killmob = "Switch to the adds", runout = "Run out", keepmove = "Keep moving", frontal = "Avoid the front",
        movecenter = "Move to the centre", watchstep = "Watch your step", pushbackincoming = "Knockback incoming", slamincoming = "Slam incoming",
        changemt = "Swap tanks", tauntboss = "Taunt the boss",
    },
    wideText = { defensive = "Prepare a defensive", attacktotem = "Totem incoming" },
    dbmNotice = "Notify once in chat when DBM-Raids-Forever is loaded (takes effect at next login)",
    dbmNoticeMsg = "DBM-Raids-Forever is loaded and both may show the same things. Consider disabling DBM-Raids-Forever in the addon list and keeping the core and voice packs. This notice can be turned off in the settings window.",
    expectedAct = "Expected · %s: %s", barExpected = "Expected · %s",
    briefNone = "No encounter yet",
    pvBrief = "Preview: briefing card", pvBrief1 = "Sample point one", pvBrief2 = "Sample point two", pvBrief3 = "Sample point three",
    pageHome = "Overview", pageBoss = "Bosses", pageLook = "Appearance", pageSound = "Sounds", pageData = "Records and trials",
    anchor_cast = "Boss cast", center = "Centre horizontally",
    snap = "Snap to the vertical centre line", emphSeparate = "Show emphasized bars separately",
    font = "Font", font_standard = "Standard", font_name = "Unit name font", font_damage = "Damage number font",
    texture = "Bar texture", texture_classic = "Classic", texture_flat = "Flat", texture_smooth = "Smooth",
    resetPage = "Reset page settings", unlockBlocked = "Positions cannot be unlocked during a boss fight.",
    zoneHyjal = "Hyjal Summit", zoneDeeps = "The Barrow Deeps", zoneOnyxia = "Onyxia's Lair", showBrief = "Show briefing card", noMechs = "No individual mechanic alerts are available for this encounter.",
    pvSample = "Sample bar", pvCastSample = "Sample: boss cast", pvCastText = "Sample: cast text",
    secBlocks = "Alert positions", secStyle = "Style", secTiming = "Timer bars", secRecord = "Encounter recordings", secRole = "Role",
    channel_Master = "Master", channel_SFX = "Effects", channel_Dialog = "Dialogue",
    anchor_aura = "Your debuffs", anchor_cotank = "Other tank's debuffs", pvOtherTank = "Other tank",
    secAuraBar = "Debuff icons", auraBarSelf = "Show your debuffs", auraBarCotank = "Show the other tank's debuffs",
    auraBarBossOnly = "Boss or role debuffs only (off: every debuff not applied by players or pets)",
    auraBarNote = "Icons, stack counts and remaining time are drawn by the game. The addon cannot alert at a stack count. Shown in the three raids only.",
    ab_off = "Off", ab_away = "Not in a raid", ab_noapi = "API missing", ab_suspended = "Roster changed, rebinding later",
    ab_waiting = "Waiting for restrictions to clear", ab_nounit = "No other tank", ab_failed = "Setup failed, will retry",
    ab_degraded = "Some icons not ready", ab_ready = "Ready",
}
ns.locales = { zhCN = zh, enUS = en }
ns.L = (GetLocale() == "zhCN" or GetLocale() == "zhTW") and zh or en

function ns.SpellName(m)
    if m.spell then
        local name
        if C_Spell and C_Spell.GetSpellName then
            local ok, v = pcall(C_Spell.GetSpellName, m.spell)
            if ok then name = ns.pub(v) end
        elseif GetSpellInfo then
            name = GetSpellInfo(m.spell)
        end
        if name and name ~= "" then return name end
    end
    local loc = (ns.L == zh) and m.zh or m.en
    if loc then return loc end
    return m.spell and ("#" .. m.spell) or m.key
end

function ns.BossName(b)
    return (ns.L == zh) and b.zh or b.en or tostring(b.id)
end

-- Picks the line for the client language from a { zh = ..., en = ... } table. Falls back to the other language.
function ns.LT(t)
    if t == nil then return nil end
    if type(t) ~= "table" then return t end
    local a, b = t.en, t.zh
    if ns.L == zh then a, b = t.zh, t.en end
    if a ~= nil then return a end
    return b
end

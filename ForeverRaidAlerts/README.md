# 永恒团本警报

依赖 DBM Core。在 WowUp 选择 Forever，通过「从 URL 安装」输入本仓库地址。每名队员各自安装，无需同步配置。

输入 `/fra` 打开独立窗口，左侧按团本选择首领，也可以搜索。每个技能分别设置计时条和警报；脱战点击该行的「预览」可测试它的显示和声音。窗口支持拖动，关闭后保留位置和选择。

**0.1.1 测试版**将双蜘蛛的个人“快跑”设为默认开启。0.1.0 没有分别保存未设置和手动关闭，所以这次升级两者都会开启；此后手动关闭会保留。整场开关和 DBM 静音设置继续生效。语音由玩家选择的 DBM 语音包提供。

熊怪长老默认击杀顺序为火、风、水、土。团长可以调整顺序，并选择是否为本场预留骷髅、叉号。插件按开怪时的顺序为可识别、可见的图腾标记，发现可见目标上的手动改标就暂停，视野外的占用无法检查；游戏限制读取目标时保持静默。自动标记默认关闭。

悲伤之井可显示预计 4 分钟狂暴条并在 3 分 50 秒预警。首领页面列出首周五场的战术要点。19 场已收录开场施法预测，深穴最后三场仍待日志。真实客户端的追踪语音、图腾识别和窗口显示仍待团队实测。
## Forever Raid Alerts 0.1.1

### Settings

Type `/fra` to open the independent, draggable settings window. The native AddOns settings category also opens it. Search for raids or bosses in the left list. The right pane separates timer bars and warnings, with per-mechanic previews.

### Encounters

- **Spider:** Personal Fixate alerts are on by default, including upgrades from 0.1.0. A new opt-out is remembered. Alerts use the selected DBM voice pack. Native raid behaviour awaits field testing.
- **Elder:** Default order: Fire, Wind, Water, Earth. Raid leaders can opt in to reserve Skull and Cross for the top two positively identified visible totems. Visible visible manual marks take priority. Marks outside view cannot be checked. API restrictions may prevent marking.
- **Well of Sorrow:** Estimated 4-minute enrage bar, with a warning at 3:50.

### Installation

In WowUp, choose Install from URL, enter `github.com/ufolyx-niper/ForeverRaidAlerts` and select Forever.


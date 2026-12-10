# 永恒团本警报

依赖 DBM Core。在 WowUp 选择 Forever，通过「从 URL 安装」输入本仓库地址。每名队员各自安装，无需同步配置。

输入 `/fra` 打开独立窗口，左侧按团本选择首领，也可以搜索。每个技能分别设置计时条和警报；脱战点击该行的「预览」可测试它的显示和声音。窗口支持拖动，关闭后保留位置和选择。

**0.1.1 测试版**将双蜘蛛的个人“快跑”设为默认开启。0.1.0 没有分别保存未设置和手动关闭，所以这次升级两者都会开启；此后手动关闭会保留。整场开关和 DBM 静音设置继续生效。语音由玩家选择的 DBM 语音包提供。

熊怪长老默认按火、风、水、土集火。团长可启用按波标记。两根用骷髅和叉号，四根依次用骷髅、叉号、三角、方块。图腾死亡后保留其他标记。请预留这四个图标，视野外的占用无法检查。客户端不给出召唤信号时，团长可在新一波出现时输入 `/fra totems 2` 或 `/fra totems 4` 确认根数；单位仍需能被识别。

悲伤之井可显示预计 4 分钟狂暴条并在 3 分 50 秒预警。首领页面列出首周五场的战术要点。19 场已收录开场施法预测，深穴最后三场仍待日志。真实客户端的追踪语音、图腾识别和窗口显示仍待团队实测。
## Forever Raid Alerts 0.1.2

### Settings

Type `/fra` to open the independent, draggable settings window. The native AddOns settings category also opens it. Search for raids or bosses in the left list. The right pane separates timer bars and warnings, with per-mechanic previews.

### Encounters

- **Spider:** Personal Fixate alerts are on by default, including upgrades from 0.1.0. A new opt-out is remembered. Alerts use the selected DBM voice pack. Native raid behaviour awaits field testing.
- **Elder:** Default order is Fire, Wind, Water, Earth. Each summon wave is marked once. Two totems receive Skull and Cross. Four receive Skull, Cross, Triangle and Square. Surviving totems keep their marks. Reserve these icons; icons on units out of sight cannot be checked. If the cast is hidden, the raid leader can confirm a new wave with `/fra totems 2` or `/fra totems 4`.
- **Well of Sorrow:** Estimated 4-minute enrage bar, with a warning at 3:50.

### Installation

In WowUp, choose Install from URL, enter `github.com/ufolyx-niper/ForeverRaidAlerts` and select Forever.


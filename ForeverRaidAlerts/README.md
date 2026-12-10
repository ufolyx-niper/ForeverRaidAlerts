# 永恒团本警报

依赖 DBM Core。在 WowUp 选择 Forever，通过「从 URL 安装」输入本仓库地址。每名队员各自安装，无需同步配置。

输入 `/fra` 打开独立窗口，左侧按团本选择首领，也可以搜索。每个技能分别设置计时条和警报；脱战点击该行的「预览」可测试它的显示和声音。窗口支持拖动，关闭后保留位置和选择。

双蜘蛛被追以及悲伤之井本人点名的语音默认开启。0.1.0 没有分别保存未设置和手动关闭，所以这次升级两者都会开启；此后手动关闭会保留。整场开关和 DBM 静音设置继续生效。语音由玩家选择的 DBM 语音包提供。

熊怪长老默认按火、风、水、土集火。团长可启用按波标记。两根用骷髅和叉号，四根依次用骷髅、叉号、三角、方块。图腾死亡后保留其他标记。请预留这四个图标，视野外的占用无法检查。客户端不给出召唤信号时，团长可在新一波出现时输入 `/fra totems 2` 或 `/fra totems 4` 确认根数；单位仍需能被识别。

0.2.0 按副本、遭遇、法术和施法者 NPC 编号匹配战斗事件。开怪或确认转阶段可启动第一根预估条。后续 CD 从确认的实际施法重新计算。窗口到点不会触发下一轮。打断技在确认当前目标或焦点的真实读条时提示；用于推算下一次打断窗口时还需要能关联到同一次读条的施法成功或中断事件。出现时点不稳定、客户端未提供可信信号、或目标受保护时，部分后续条会缺席。设置页只列机制、计时条和警报开关，不列开怪秒数。

长老图腾复苏重建图腾计时；水晶巨人的调谐及排放分别管理拳和脉冲。猎手切换武器、荒野之王变形时只重排相关技能。双蜘蛛和悲伤之井的个人点名音效仅绑定玩家本人；单目标通报通过客户端的施法目标显示接口。计时推算不会决定谁被点名。黑龙使用已审核上游团本包时仍让位。19 场有机制规则，深穴最后三场仍待可验证资料。真实游戏的事件可见性、声音和图标尚待实测。

## Forever Raid Alerts 0.2.0

### Settings

Type `/fra` to open the independent, draggable settings window. The native AddOns settings category also opens it. Search for raids or bosses in the left list. The right pane separates timer bars and warnings, with per-mechanic previews.

### Encounters

- **Spider:** Personal Fixate alerts are on by default, including upgrades from 0.1.0. A new opt-out is remembered. Alerts use the selected DBM voice pack. Native raid behaviour awaits field testing.
- **Elder:** Default order is Fire, Wind, Water, Earth. Each summon wave is marked once. Two totems receive Skull and Cross. Four receive Skull, Cross, Triangle and Square. Surviving totems keep their marks. Reserve these icons; icons on units out of sight cannot be checked. If the cast is hidden, the raid leader can confirm a new wave with `/fra totems 2` or `/fra totems 4`.
- **Well of Sorrow:** Estimated 4-minute enrage bar, with a warning at 3:50.

The settings panel contains only timer and alert switches. Observed cast IDs and caster NPC IDs resync the next DBM timers. When a cooldown window expires, the addon waits for a confirmed cast or phase change before starting the next one. Some spells occur once per encounter, and a phase change cancels or resets only the skills that belong to that phase. Personal Fixate and Well of Sorrow aura alerts are on by default. Personal alerts use the native player aura, target alerts use the display the client supports, interrupt alerts fire only for casts by an identified target or focus, and totem marks stay fixed for each wave. This addon does not claim parity with retail DBM and has not been verified in game testing.

### Installation

In WowUp, choose Install from URL, enter `github.com/ufolyx-niper/ForeverRaidAlerts` and select Forever.


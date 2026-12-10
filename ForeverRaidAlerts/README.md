# Forever 团本警报

0.1.0 本地实测候选。依赖 DBM Core。把 ZIP 中的 ForeverRaidAlerts 文件夹解压到 `_forever_/Interface/AddOns/`，重新启动游戏。

在「设置 → 插件 → Forever 团本警报」或输入 `/fra` 查看每场的覆盖与启用状态。可单独关闭一项提醒、关闭整场、恢复本场默认，或在脱战时试听。条的位置、大小与语音包沿用 DBM。每名队员独立安装。

三个团本共 22 场。19 场有开场施法预测，按日志里首次施放的时间范围估算，提前约两秒提示准备；其余阶段待补。深穴的德利纳尔、拉乌斯与达莉萨、索尼娅尚缺时间样本。启用上游 r837 时，黑龙交给上游；未知版本或已加载同场上游模块时，本地重叠提醒静默。

双蜘蛛的个人点名为实地测试选项，默认关闭。要参加测试，在双蜘蛛的设置中启用「本人被小蜘蛛追踪时播音」，脱战进入深穴后查看注册状态，并在 DBM 选择语音包或警报音。选择语音包后，具体台词由语音包提供。战中重载需等到下一次允许注册的脱战时机。救茧分工和自动标记仍待验证。

## Forever Raid Alerts local testing candidate

This build is a local testing candidate for WoW Forever. Native client tests are still pending.

### Installation

Extract the single ForeverRaidAlerts folder into `_forever_/Interface/AddOns`. The addon installs independently and requires DBM-Core. Testing used DBM-Core 12.1.27. No raid leader setup or import is needed.

### Settings

Open Settings > AddOns > Forever Raid Alerts, or type `/fra`.

### Encounter coverage

The catalogue lists 22 encounters. Nineteen have estimated opening cast timings only. Three Barrow encounters are waiting for evidence. Each bar counts down to a prepare point two seconds before the earliest sampled cast completion, rounded down. The bars are not a full encounter timeline.

### Optional features

Personal Fixate sound for the spider encounter is an opt-in field test. Enable it in the spider encounter settings and choose the voice pack through DBM.

### DBM compatibility

When a DBM raid pack is not recognized, the addon suppresses its own alerts by default. Keep this default. Onyxia is handled by DBM r837.


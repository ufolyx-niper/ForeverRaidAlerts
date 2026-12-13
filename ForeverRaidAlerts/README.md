# 永恒团本警报 Forever Raid Alerts

版本 1.3.5，适用 Forever 客户端（Interface 16001）。菜单和提示按客户端语言显示中文或英文。

## 本版内容

- 开打前要点卡。首领战开始时，按本人职责显示三行要点；团灭后再显示一次。海加尔山 13 个首领、深穴 5 个首领（3483、3484、3486、3489、3491）都有。`/fra brief` 可随时查看。
- 预计计时条。按开怪时间推算的技能显示带"预计"字样的计时条，部分技能同时显示一句按职责给出的动作提示。时间来自本机战斗日志或公开击杀记录的统计。1.3.4 起按"开怪后第几秒"做网格拟合（1.3.5 起深穴五个首领同样处理）：能连成循环的给出循环，只有开场几次固定的给出列表，其余不出条。实际施放时间可能有出入。带语音键的预计条在窗口起点播放对应语音包音频（状态清单里方括号内为语音键；只对该机制的职责播放；两次语音间隔不足 2.0 秒时后一次同级或更低级的不播放）。
- 团本首领读条显示。首领读条时显示游戏提供的技能名、图标、时长和目标，不依赖是否选中首领，不播放声音。同一时间只显示一个读条，限制见下方状态清单。
- 灵魂束缚识别提示。鬼影缠身的卡斯里斯的灵魂束缚由读条后喊话、3 秒转引导这一事件形状识别，识别后显示大字"灵魂束缚：转火破碎之魂"、30 秒条并播放"killmob"语音，未实战。形状证据只来自本机 6 场记录、11 次灵魂束缚。设置页"记录与试用功能"页的试用项可关闭。
- 本人减益声音。指定减益落在本人身上时由游戏播放提示音。已安装 DBM 语音包（VV、Rurutia、VEM）且包内有对应音频时，播放语音包音频，否则播放内置提示音。设置页"声音"页可以关闭，并显示当前语音与内置音的条数。
- 换坦提示音。本人职责为坦克时，指定减益落在另一名坦克身上，由游戏播放提示音。其中 1270650 和 1269603 在有语音包音频时播放"tauntboss"，其余用内置提示音。深穴阿梅斯拉克斯的锯齿创伤（1303673）用内置提示音，只在另一名坦克新获得该减益时响，叠层增加时不响，因此不是每次水晶破坏者命中都有提示。
- 减益图标栏。本人身上的减益显示为图标，本人职责为坦克时另一名坦克的减益也显示为图标，图标上有层数和剩余时间。仅在三座团本内启用。该功能未在实战团本中验证。
- 首领战记录器。每场首领战自动记录，用于改进后续版本。
- 职责可在设置窗口手动指定，默认按游戏内职责自动判断。
- 计时条默认宽度由 220 改为 280。旧存档中计时条宽度恰为 220 的，升级时一律改为 280，因为无法分辨它是旧默认值还是手动选择的值；其他宽度不变。

## 实战状态

本版所有提醒均为未实战，包括预计条与大字、本人音效与语音、换坦提示音、减益图标栏、团本首领读条显示、灵魂束缚识别提示；班达拉尔与腐朽古树的预计条按本机日志校准。

<!-- status:begin -->
状态说明：下列各项均为未实战。All items below are untested in real raids.

### 海加尔山首领 Hyjal Summit encounters

| 编号 ID | 首领 Encounter | 要点卡 Briefing | 预计条 Expected bars |
|---|---|---|---|
| 3337 | 班达拉尔 Bandalar | 有 yes | Force of Nature [语音 voice: mobsoon]、Entangling Roots、Heaven's Wrath [语音 voice: scatter]、Wild Slash |
| 3338 | 老暮暗潜伏者 Old Gloomlurker | 有 yes | Beseech the Mists [语音 voice: mobsoon]、Mournful Blow [语音 voice: defensive]、Gruesome Wail [语音 voice: aesoon] |
| 3339 | 迷时军团 Time-Lost Battalion | 有 yes | Metamorphosis [语音 voice: aesoon]、Fel Kindling、Bear Form [语音 voice: mobsoon] |
| 3340 | 希尔维斯翠丝·暮歌 Sylvestris Dusksong | 有 yes | Charged Shot [语音 voice: defensive] |
| 3341 | 阿娜拉·寒风 Anara Chillwind | 有 yes | Astral Bulwark [语音 voice: aesoon]、Lunar Cascade [语音 voice: pushbackincoming]、Umbral Mark、Umbral Fire [语音 voice: changemt] |
| 3342 | 长者敏德雷尔 Elder Minderel | 有 yes | 无 none |
| 3343 | 追踪者静风 Tracker Stillwind | 有 yes | Multi-Shot [语音 voice: frontal]、Howling Wind [语音 voice: movecenter] |
| 3344 | 腐朽古树 Ancient of Decay | 有 yes | Putrefaction、Spore Explosion、Rotting Breath |
| 3345 | 深渊者加拉里斯 Gharalis the Abyssal | 有 yes | Rotting Spit [语音 voice: watchstep]、Boiling Scream [语音 voice: aesoon] |
| 3346 | 鬼影缠身的卡斯里斯 Kathris the Haunted | 有 yes | Shrouding Bolt [语音 voice: defensive]、Shriek [语音 voice: kickcast]、Haunt |
| 3347 | 荆棘议会 Council of Thorns | 有 yes | Tranquility [语音 voice: kickcast]、Hurricane [语音 voice: runout]、Mass Insect Swarm、Force of Nature [语音 voice: mobsoon]、Empowering Roar |
| 3348 | 缚梦者尼苏斯 Nythus the Dreambound | 有 yes | Emerald Lightning [语音 voice: scatter]、Breath of Decay [语音 voice: breathsoon] |
| 3349 | 荒野之王 The Wild King | 有 yes | Shape Shift |

### 深穴首领 The Barrow Deeps encounters

| 编号 ID | 首领 Encounter | 要点卡 Briefing | 预计条 Expected bars |
|---|---|---|---|
| 3483 | 悲伤之井 Well of Sorrow | 有 yes | Power Overwhelming [语音 voice: scatter]、Summon Tears [语音 voice: mobsoon]、Merciless Flood [语音 voice: aesoon]、Hydraulic Press |
| 3484 | 阿梅斯拉克斯 Amethrax | 有 yes | Geode Pulse [语音 voice: aesoon]、Amethyst Attunement、Crystal Breaker [语音 voice: defensive]、Amethyst Expulsion [语音 voice: keepmove] |
| 3486 | 长者纠爪 Elder Tangleclaw | 有 yes | Summon Totem [语音 voice: attacktotem]、Chain Lightning |
| 3489 | Khalith the Dreadspinner | 有 yes | Ruinous Blight [语音 voice: aesoon]、Dreadful Pierce [语音 voice: defensive] |
| 3491 | Chillhowl | 有 yes | Rime Slam [语音 voice: slamincoming]、Snowlder Toss、Stalagmite Upheaval、Frigid Squall、Furious Smash |

深穴五个首领（3483、3484、3486、3489、3491）的要点卡和预计条全部未实战，时间取自公开击杀记录和本机 12 月 10 日日志。3485、3487、3490 没有数据，不出要点卡和预计条，只运行记录器、本人减益声音、首领读条显示和减益图标栏。3491 的第一次 Frigid Squall 时刻浮动，循环起点不固定，只出开场的预计条。3489 与 3491 的中文名称没有依据，保留英文名。
All five Barrow Deeps encounters (3483, 3484, 3486, 3489, 3491) are untested in real raids; their times come from public kills and the local log of 10 December. 3485, 3487 and 3490 have no data and no briefing card or expected bars; only the recorder, sounds for debuffs on you, the boss cast display and the debuff icon bars run there. In 3491 the first Frigid Squall floats, so no cycle starts from it and only the opening bars are shown. 3489 and 3491 have no documented Chinese names, so the English names are kept.

### 识别提示 Recognition prompts

| 编号 ID | 首领 Encounter | 提示 Prompt | 语音键 Voice key |
|---|---|---|---|
| 3346 | 鬼影缠身的卡斯里斯 Kathris the Haunted | 灵魂束缚 Soul Tether | killmob |

预计条按开怪时间推算；识别提示不推算，只在游戏事件到达的先后与间隔符合已知形状时出现，未实战。形状只用事件类型、单位记号和到达时刻，不读取任何受保护的值。设置页的试用项"鬼影缠身的卡斯里斯：按事件形状识别灵魂束缚并提示"可关闭，关闭时只记录不提示。识别后显示大字和 30 秒条并播放语音，开场的预计条随即取消。
A recognition prompt is not predicted from the pull clock. It appears only when the order and spacing of game events match a known shape, and it is untested in real raids. The shape uses event types, unit tokens and arrival times, and never reads a protected value. The trial item "Kathris the Haunted: recognise Soul Tether from the shape of its events" in the settings turns it off; while off the match is only recorded. A match shows large text and a 30 second bar, plays the voice clip and cancels the opening expected bars of that encounter.

### 团本首领读条显示 Raid boss cast display

三个团本地图（249、2981、3052）内，敌对且等级显示为首领的单位读条时，显示技能名、图标、时长和目标，不播放声音。
同一时间只显示一个读条；首领正在读条时，其他单位的读条不显示。游戏不提供技能名时显示"首领读条"，不提供时长时条保持满格，不提供图标或目标时不显示该项。游戏不给出施法标识时，上一次读条迟到的结束事件可能提前关掉新显示；每次显示最长 30 秒。
In the three raid maps, casts by hostile boss-level units are shown with name, icon, duration and target. No sound is played.
Only one cast is shown at a time. When the game does not provide the name the bar reads "Boss cast"; without a duration the bar stays full; a missing icon or target is not shown. When the game hides the cast identifier, a late end event of an earlier cast can close a newer display early. A display lasts 30 seconds at most.

### 本人减益音效 Sounds for debuffs on you

设置页可选用语音包音频（默认开），本人减益与换坦提示都适用。语音包没有对应音频时用内置音。预计条的到点提示按各机制的语音键播放，方括号内为语音键；两次语音请求间隔不足 2.0 秒时，后一次同级或更低级的请求不播放。
The settings page can use voice pack clips (on by default) for debuffs on you and for tank swaps. The built-in sound plays when the pack has no matching clip. Timer sounds play the voice key shown in brackets; a voice request less than 2.0 seconds after the previous one, with the same or a lower severity, is not played.

| 团本 Raid | 条数 Entries | 技能编号 Spell IDs |
|---|---|---|
| 海加尔山 Hyjal Summit | 33 | 1250381, 1250387, 1258971, 1263129, 1269532, 1269555, 1269585, 1269603, 1269877, 1270650, 1271000, 1271351, 1271352, 1271414, 1272606, 1272962, 1286298, 1286299, 1287735, 1288561, 1288908, 1289130, 1290729, 1290793, 1291147, 1291383, 1294208, 1294620, 1298627, 1313330, 1315237, 1327369, 1331079 |
| 深穴 The Barrow Deeps | 4 | 1293537, 1301177, 1308207, 1311628 |

### 换坦提示音 Tank swap sounds

| 团本 Raid | 减益编号 Spell ID | 触发 Trigger | 语音键 Voice key |
|---|---|---|---|
| 海加尔山 Hyjal Summit | 1258572 | 1 层数增加 stack gained | 无 none |
| 海加尔山 Hyjal Summit | 1269603 | 0 获得 gained | tauntboss |
| 海加尔山 Hyjal Summit | 1270650 | 0 获得 gained | tauntboss |
| 海加尔山 Hyjal Summit | 1288908 | 0 获得 gained | 无 none |
| 海加尔山 Hyjal Summit | 1315237 | 0 获得 gained | 无 none |
| 深穴 The Barrow Deeps | 1303673 | 0 获得 gained | 无 none |

### 减益图标栏 Debuff icon bars

三个团本地图（249、2981、3052）内启用，未实战。本人减益栏显示本人身上的减益图标；本人职责为坦克时，另一名坦克减益栏显示另一名坦克（至多两名，每人一行）的减益图标。图标、层数和剩余时间由游戏绘制，插件不读取，也不据此发出声音、文字或记录。
Enabled in the three raid maps, untested in real raids. One bar shows the debuff icons on you. When your role is tank, a second bar shows those on the other tank (two at most, one row each). The game draws icons, stack counts and remaining time; the addon does not read them and plays no sound, text or recording from them.
<!-- status:end -->

## 安装

在 WowUp 选择 Forever，通过"从 URL 安装"输入本仓库地址。也可以下载发布页的 `ForeverRaidAlerts-1.3.5-forever.zip`，解压到 `Interface\AddOns`。

本插件不依赖其他插件。登录时如果检测到 DBM-Raids-Forever 团本模块，会在聊天框提示一次：两者可能重复显示，建议停用该团本模块，核心与语音包可以保留。此提示可在设置窗口关闭。

## 使用

`/fra` 打开设置窗口，也可以从游戏设置的插件分类进入。窗口左侧有五页：

- 总览：启用提醒（关闭后只采集数据）、我的职责、预览、全部恢复默认。
- 首领：左侧选首领，右侧逐个机制开关计时条、大字和声音；可查看该首领的要点卡；页首设置要点卡自动显示秒数。
- 外观与位置：解锁后拖动六个显示区域（中央提醒、计时条、首领读条、要点卡、本人减益栏、另一名坦克减益栏），每个区域可单独缩放、水平居中、恢复默认。拖动到屏幕竖直中线附近会自动吸附，可关闭。还可设置计时条宽度、字体、计时条材质、临近强调阈值。
- 声音：声音通道、语音包、"本人减益和换坦提示使用语音包音频"和"到点提示使用语音包音频"两个开关、当前地图语音与内置音的条数、本人减益声音和换坦提示音逐条开关。语音包选择改变后立即重新注册减益声音。
- 记录与试用功能：查看最近一场记录、试用项开关（含灵魂束缚识别，默认开，未实战）。

换坦提示音只在本人职责为坦克且队伍中有另一名坦克时注册，最多对两名坦克。另一名坦克需要在团队中带有坦克职责，或被标记为主坦克；两者都没有时不会注册，设置页显示"需坦克职责与另一坦克"。战斗中、首领战和挑战模式的限制期间不注册，限制解除后补上。该功能未在实战团本中验证。

减益图标栏由游戏绘制图标、层数和剩余时间，插件不读取这些内容，无法按层数发出提醒。本人减益栏一行，另一名坦克减益栏两行（每名坦克一行）。"外观与位置"页的"减益图标栏"一节可分别关闭两个栏，也可改为显示除玩家和宠物施加以外的全部减益；两个栏和其他显示区域一样可以解锁后拖动、缩放。只在三座团本内显示，未在实战团本中验证。

显示区域的说明：

- 首领读条自 1.3.0 起是单独的区域，可以单独拖动。从 1.2.0 升级时它停在原来的位置；原位置贴着屏幕边缘时可能有少量偏移。
- 临近强调条默认排在计时条上方。需要单独摆放时，在"外观与位置"勾选"单独显示临近强调条"。从 1.2.0 升级时，如果移动过强调条，会自动保持单独显示。
- 首领战开始时位置自动锁定，首领战中不能解锁。

其他命令：

- `/fra unlock` 解锁或锁定位置。解锁时各区域显示样例。
- `/fra test` 预览一组计时条和大字。
- `/fra brief` 查看最近一场首领的要点卡。
- `/fra log` 查看最近一场的记录。

## 只采集数据

不需要提醒、只帮忙采集数据的队员，输入 `/fra collect`，或在设置窗口取消"启用提醒"。此后屏幕上不显示任何提醒，不播放声音，预览和手动查看要点卡也停用，记录照常。`/fra collect off` 恢复。

打完后先 `/reload` 或正常退出游戏，再把下面的文件发给团长：

`World of Warcraft\_forever_\WTF\Account\<账号>\SavedVariables\ForeverRaidAlerts.lua`

记录保留最近 40 场首领战，不含玩家姓名和聊天内容。

## 从 0.6.x 升级

1.2.0 起是重写的版本，不再依赖 DBM。0.6.x 的设置不迁移。0.6.x 中的奥妮克希亚提醒、图腾标记和点名通报在本版没有。深穴的 3483、3484、3486、3489、3491 有要点卡和预计条，3485、3487、3490 没有数据，只有本人减益声音、首领读条显示和减益图标栏。

## English

Version 1.3.5 for the Forever client. Menus and alerts follow the client language (Chinese or English).

- Briefing card: three lines for your role when an encounter starts, shown again after a wipe. All 13 Hyjal Summit encounters and the five Barrow Deeps encounters with data (3483, 3484, 3486, 3489, 3491) have one. `/fra brief` shows it on demand.
- Expected bars: abilities that follow the pull clock get a bar marked "Expected", some with a short action line for your role. Times come from a local combat log and public kill logs, fitted on the pull clock since 1.3.4 (the five Barrow Deeps encounters with data follow the same rules since 1.3.5): a repeating cycle where the data supports one, a list of fixed opening moments otherwise, no bar for the rest. They can differ from the actual cast. Mechanisms with a voice key play that voice pack clip at the start of their window (shown in brackets in the status list; only for the roles the mechanism applies to; a request less than 2.0 seconds after the previous one with the same or a lower severity is not played).
- Raid boss cast display: name, icon, duration and target of boss casts where the game provides them, whether or not the boss is targeted. No sound. One cast at a time; see the limits in the status list above.
- Sounds for chosen debuffs on you, played by the game. With an installed DBM voice pack (VV, Rurutia or VEM) that has the matching clip, the clip plays; otherwise the built-in sound plays. The Sounds page can turn this off and shows how many entries use a clip.
- Soul Tether recognition (Kathris the Haunted): the cast is recognised from the order and spacing of its events (a yell shortly after the cast start, a channel 3 seconds later). It shows large text and a 30 second bar and plays the "killmob" clip. Untested in real raids; the shape evidence comes from six local sessions with 11 Soul Tethers only. The trial item on the Records and trials page turns it off.
- Tank swap sounds: when your role is tank and another tank is in the group, the game plays a sound when a chosen debuff lands on that tank. Registered only in that case, and only when the raid has tank roles or main-tank marks. For 1270650 and 1269603 the "tauntboss" clip plays when the voice pack has it; the others use the built-in sound. In Amethrax (Barrow Deeps) Jagged Wounds (1303673) uses the built-in sound, and only when the other tank newly gains the debuff, not when its stacks increase, so not every Crystal Breaker hit has an alert. Untested in real raids.
- Debuff icon bars: icons of the debuffs on you and, when your role is tank, on the other tank, with stack counts and remaining time. The game draws them. Raids only. Untested in real raids.
- Encounter recorder.
- The default timer bar width changes from 220 to 280. A saved width of exactly 220 is migrated to 280, because it cannot be told whether it was the old default or a manual choice. Other widths stay.

All alerts in this version are untested in real raids. The list above shows what each encounter has.

Settings: `/fra` opens a window with five pages (Overview, Bosses, Appearance, Sounds, Records and trials). On the Appearance page the six display areas (central alerts, timer bars, boss cast, briefing card, your debuffs, other tank's debuffs) can be unlocked, dragged, scaled, centred and reset. The boss cast area is separate from 1.3.0 on. Emphasized bars sit above the timer bars by default and can be shown separately. Positions lock when an encounter starts. The two debuff icon bars (yours and the other tank's) are drawn by the game; the addon cannot alert at a stack count. They can be switched off in the "Debuff icons" section of the Appearance page and moved like the other areas. Raids only, untested in real raids.

Collect-only mode: type `/fra collect` to hide every alert and keep recording, `/fra collect off` to restore. After the raid, `/reload` or log out normally, then send `WTF\Account\<account>\SavedVariables\ForeverRaidAlerts.lua` to the raid leader.

Install with WowUp (Forever, "Install from URL", this repository) or unzip the release file into `Interface\AddOns`. The addon has no dependencies. Settings from 0.6.x are not migrated.

## 许可 License

保留所有权利，见 LICENSE。All rights reserved, see LICENSE.

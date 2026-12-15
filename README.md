# 永恒团本警报 Forever Raid Alerts

版本 1.6.3，适用于 Forever 客户端（Interface 16001）。菜单和提示按客户端语言显示中文或英文。1.6.1 已在黑石塔上层实测达基萨斯将军和比斯巨兽各 1 场。团本内的识别规则和引导校准仍未在团本实测。

## 本版内容

- **鬼影缠身识别提示。** 鬼影缠身的卡斯里斯（3346）战斗中，开启“读条识别”后，认出鬼影缠身开始引导时立即显示大字“全团受伤，抬血”并播放内置提示音。“读条识别”默认开启。
- **鬼影缠身的后续预计。** 此前只预计开场第一次鬼影缠身。本版认出鬼影缠身或灵魂束缚后，按相应技能的读条开始时刻重排下一次鬼影缠身的预计条。灵魂束缚的提示仍由原有的形状识别负责。
- **海加尔山本人减益声音。** 新增 8 条，分别为迷时军团的邪能火焰、希尔维斯翠丝·暮歌的 Ruination、阿娜拉·寒风的 Umbral Fire、长者敏德雷尔的 Wither、Cyclonic Winds 和 Lucent Beam、追踪者静风的冰冻陷阱、荆棘议会的 Rip。8 条均默认开启，可在“声音”页逐条关闭。

- **三项试用功能默认开启。** 1.6.2 起，“读条识别”“团员受伤识别”和班达拉尔、腐朽古树的引导校准默认开启。从旧版本升级时，未手动改过的项目自动开启，手动关闭过的项目保持关闭。恢复默认后，三项均开启。五人本的按技能编号提示、当前目标读条和本人减益声音仍默认关闭。
- **战斗中恢复默认。** 战斗中恢复默认时，保留识别已经排好的预计。手动关闭相应的识别开关时，仍会取消该项识别已经接管的预计，本场不再重排。
- **黑石塔上层实测。** 2026 年 12 月 15 日使用 1.6.1 实测比斯巨兽和达基萨斯将军各 1 场，并与游戏战斗日志核对。比斯巨兽的 4 次火球术读条全部认出。火焰突变命中至少 2 名团员的 2 次全部认出，只命中 1 名团员的 2 次均未认出，符合已知限制。后续 3 次火球术中，2 次读条开始时刻落在预计范围内，另 1 次与上一次相隔 19.45 秒，超出预计范围。达基萨斯将军战斗中，烈焰风暴提示 1 次，雷霆一击提示 3 次。其中 1 次雷霆一击在游戏战斗日志中没有对应记录，尚不能独立确认。团本内的识别规则和引导校准仍未在团本实测。
- **识别耗时记录。** 单次识别处理耗时达到 2 毫秒时，记录器在本场记录中新增一行诊断记录，每场最多 10 行，不影响提示。

- **黑石塔上层。** 首领页的“五人本”组新增达基萨斯将军和比斯巨兽，用于在五人本中实测 1.6.0 的战斗中识别。沿用“读条识别”和“团员受伤识别”两个试用开关，1.6.1 默认均关闭，1.6.2 起默认均开启。
- **达基萨斯将军。** 开启“读条识别”后，认出烈焰风暴时立即显示大字并播放语音。开启“团员受伤识别”后，认出雷霆一击时立即显示大字并播放语音。两项各自 5 秒内不重复提示，均无计时条。
- **比斯巨兽。** 火球术的开场预计为开战后 8.0 至 13.2 秒，有计时条和“预计”大字，不播放声音，两个试用开关都关闭时也有。开启“读条识别”后，按本次火球术的读条开始时刻重排下一次的预计，5 秒内再次开始的读条不另行重排，例如取消后重新开始的读条。开启“团员受伤识别”后，认出火焰突变时立即显示大字并播放语音，3 秒内不重复提示，没有计时条。
- **试用开关。** 战斗中关闭“读条识别”时，火球术的预计如果已经重排过，立即取消，本场不再重排。如果尚未重排，保留开场预计。烈焰风暴、雷霆一击和火焰突变在相应的试用开关重新打开后照常提示。“五人本：显示当前目标的读条”和“读条识别”互不影响，两项都开启时，同一次读条可能既显示目标读条，又出识别提示。
- **研究采集与测试范围。** 研究采集新增黑石塔上层和下层的首领战。1.6.1 发布后，已在黑石塔上层实测达基萨斯将军和比斯巨兽各 1 场，并与游戏战斗日志核对。各首领的识别条件见“识别提示”，误报、漏报和待实测项目见“已知限制”。

- **战斗中识别。** 设置窗口“记录与试用功能”页的试用开关列表新增“读条识别”和“团员受伤识别”，1.6.0 默认均关闭，1.6.2 起默认均开启。关闭时仍在后台识别，只把原本会发出的提醒写入首领战记录，不出提示，不改动预计。两个开关整场都关闭时，提醒与 1.5.1 相同。
- **读条识别。** 根据深穴的 Chillhowl、长者纠爪、阿梅斯拉克斯和海加尔山的深渊者加拉里斯的读条或引导，重排后续技能的预计提醒。认出 Frigid Squall 开始引导时，立即显示大字并播放语音。只有满足“识别提示”一节列出的条件时才重排，否则取消 Frigid Squall、Furious Smash 和 Snowlder Toss 的预计。首领页的 Frigid Squall 一行新增“识别语音”开关，默认开启。Frigid Squall 的“声音”默认关闭，预计提醒不出声，但不影响识别语音，只有手动调整过“声音”开关并将其留在关闭状态时，识别语音才一并关闭。
- **团员受伤识别。** 仅在 10 人深穴生效。悲伤之井的无情洪水命中后，按团员受到的冰霜伤害重排下一次无情洪水的预计。长者纠爪战斗中，团员受到火焰伤害时显示大字“火焰图腾在场”并播放语音，20 秒内不重复提示。
- **识别后的预计提醒。** 重排后的提醒仍标明“预计”。战斗中关闭相应的试用开关时，本场已由该项识别接管的技能立即取消预计，本场不再显示这些技能的预计条。1.6.2 起，战斗中恢复默认时保留识别已经排好的预计。
- **测试范围。** 1.6.0 发布时仅经过本地模拟测试和历史记录回放核对，尚未在游戏内实测。各首领的识别条件见“识别提示”，待实测项目见“已知限制”。

- **研究采集。** 在海加尔山、深穴和奥妮克希亚的巢穴的首领战中，记录器新增四类记录，包括团员血量变化和受伤类型（`grp`）、姓名板出现和消失（`np+`、`np-`）、目标和焦点变化（`tgt`、`foc`），以及团队名单更新时的人数（`roster`）。采集数据单独保存在每场记录的 `xrows` 数组中，不记录玩家姓名和伤害数值。研究采集默认开启，可在“记录与试用功能”页关闭“研究采集（团员受伤类型、姓名板）”。本版仅保存这些数据，用于后续研究，不据此识别技能。
- **追踪者静风的预计提醒。** 公开记录显示，追踪者静风（3343）的 Multi-Shot 和 Howling Wind 约每 92 秒重复一轮。本版在原有开场提醒结束后，按周期继续安排预计提醒。Multi-Shot 在原有 6 次提醒后增加 2 次，预计范围为开战后 284.4 至 289.0 秒、305.1 至 309.6 秒。Howling Wind 在原有 4 次提醒后增加 4 次，预计范围为开战后 239.9 至 242.3 秒、269.1 至 271.4 秒、331.8 至 335.2 秒、361.0 至 364.3 秒。新增计时条和大字均标明“预计”。
- 以上两项改动仅经过本地模拟测试，尚未在游戏内实测。具体待验证项目见“已知限制”。

- 设置窗口重做。深色扁平外观，左侧为导航，滑块和下拉菜单取代原来的加减按钮和循环按钮。首领页加搜索框，总览页加三张状态卡片，分别显示提醒是否启用、生效职责和语音包。入口不变：游戏设置里的插件分类，或 `/fra`。
- 机制试听。首领页每个技能行有"试听"按钮，按该技能的原语音键请求语音，没有语音时请求内置提示音。预计范围较宽的提醒在实战中可能改播"准备"类语音或内置提示音，试听不模拟这一点。声音开关已关闭的技能也能试听，结果文字会注明。只采集数据时不出声。首领战中点"试听"，回退为内置音时，记录里多一行 `probe|sound`。
- 计时条两种样式：实心条（默认）和细线条，在"外观与位置"页的"计时条样式"切换。"计时条材质"默认改为"纯色"。从旧版本升级时，材质仍是旧默认值"经典"的存档会改成"纯色"一次，可在外观页改回。
- 默认位置调整：计时条右移，本人减益栏、另一名坦克减益栏和要点卡在左侧排成一列。只对新安装和重置过位置的玩家生效；1.3.6 及以后版本存档里已保存的位置不变。
- 目标减益探测。首领战中每 5 秒记录一次敌对目标身上的减益字段能否读取，只写入记录（行首为 `probe|taura`），不显示，不提醒。默认开，可在"记录与试用功能"页的"记录敌对目标的减益是否可读（只写入记录，不显示）"关闭。用途是为以后是否做团队减益监控收集数据。
- 以上五项均未在游戏内实测，只经过本地模拟测试和历史日志核对。待实测项见"已知限制"。设置窗口出现问题时，`/fra test`、`/fra unlock`、`/fra log`、`/fra collect` 仍可使用。
- 首领页分左右两栏，各自滚动。左栏是首领按钮，右栏是所选首领的机制开关。点选首领只把右栏滚回顶部，左栏保持原位。打开设置窗口时，当前首领（战斗中正在打的首领是列出的首领时选中它，否则沿用上次选的首领；正在打的是共享或隐藏首领时同样沿用上次选的）如果不完全在左栏可视范围内，左栏滚动到刚好能看到它。
- 总览页"我的职责"下新增一行"当前生效"，写出实际使用的职责和来源（手动选择或团队职责）。选"自动"但没有识别到团队职责时，这一行写明：提醒不按职责筛选；另一名坦克的减益提示音和图标只在职责为坦克时登记，需要时请手动选择坦克。这一行随队伍和职责变化更新，只读取职责，不写记录。
- 中央大字最多三行，按严重度从高到低排列，同严重度的新消息在上。三行占满时新消息总会上屏，被顶掉的是在场消息里严重度最低、最旧的一条，所以三条都是高严重度时，一条低严重度的新消息也会顶掉其中最旧的一条。同一机制再次出现时更新它原来的那一行，不占新行。每条消息在最近一次更新后 3.5 秒到期；到期前可能因为同一机制的新消息更新、三行占满时被新消息顶掉、或战斗结束等清屏而提前消失。`/fra test` 的预览大字不带机制，不做更新。
- "全部恢复默认"先弹出确认窗口，确认后才恢复。客户端无法显示确认窗口时不恢复，聊天框打印一行说明。已保存的战斗记录保留。
- 设置窗口里带文字的复选框，点文字与点方框等效。
- 以上五项为 1.4.0 的内容，均未在游戏内实测，只经过本地模拟测试。待实测项见"已知限制"。
- 临近强调条放不下时退回普通区。临近强调条最多 3 条，按严重度从高到低、再按剩余时间排序；超出的条不再直接隐藏，改为并入普通区，和普通区的条一起按到期时间排序。普通区仍最多显示 8 条，超过 8 条时到期最晚的不显示。机制数据没有改动。
- 战斗中重新开启提醒后恢复计时条。总开关关着时，计时状态（按时间表排出的提醒、信号校准、形状识别）照常维护，只是不显示也不播放。战斗中重新开启时，已到显示时刻、范围还没结束的计时条按原范围补出。已过去的大字和声音不补。首领读条显示和形状识别产生的 30 秒条不补，下一次读条或识别时正常出现。以只采集模式开战的场次，记录里现在也有 rule 和 shadow 行。
- 位置编辑工具栏。解锁位置后屏幕上方出现工具栏，有"完成""取消""恢复默认位置"三个按钮。从设置窗口解锁时窗口自动隐藏，点"完成"后回到外观页；"取消"恢复进入前的位置；"恢复默认位置"只重置各区域的位置和缩放。开战时自动锁定，不会重新打开设置窗口。
- 语音试听可选语音键。声音页有选择器和"试听"按钮，结果栏写出客户端是否接受了播放请求，以及是否改为请求内置提示音。结果只说明请求，不能说明是否真的出声。
- 要点卡。团灭后自动显示，按本人职责给出三行要点，点击卡片关闭，下一次开怪时自动关闭。开怪时不再显示。击杀、结果不可读和没有脚本的首领不显示。海加尔山 13 个首领、深穴 5 个首领（3483、3484、3486、3489、3491）和奥妮克希亚都有。`/fra brief` 和首领页的"查看要点卡"可随时打开，战斗中也可以。首领页的"灭团后显示要点卡"可关闭自动显示。
- 预计计时条。按开怪时间推算的技能显示带"预计"字样的计时条，部分技能同时显示一句按职责给出的动作提示。时间来自本机战斗日志或公开击杀记录的统计。1.3.4 起按"开怪后第几秒"做网格拟合（1.3.5 起深穴五个首领同样处理）：能连成循环的给出循环，只有开场几次固定的给出列表，其余不出条。实际施放时间可能有出入。带语音键的预计条在窗口起点播放对应语音包音频（状态清单里方括号内为语音键；只对该机制的职责播放；两次语音间隔不足 2.0 秒时后一次同级或更低级的不播放）。
- 团本首领读条显示。首领读条时显示游戏提供的技能名、图标、时长和目标，不依赖是否选中首领，不播放声音。同一时间只显示一个读条，限制见下方状态清单。
- 灵魂束缚识别提示。鬼影缠身的卡斯里斯的灵魂束缚由读条后喊话、3 秒转引导这一事件形状识别。识别后显示大字"灵魂束缚：灵魂即将出现"、30 秒条并播放"ghostsoon"语音。识别后 4.7 至 5.4 秒预计破碎之魂出现，到时显示大字"转火破碎之魂"并播放"killspirit"语音。形状的证据只来自本机 6 场记录、11 次灵魂束缚。出现偏移来自公开记录（读条开始后 8.0 至 8.1 秒），本机日志没有单独核对破碎之魂的出现时刻。以上均未实战。设置页"记录与试用功能"页的试用项可关闭，识别后关闭会取消还没到点的"破碎之魂"提醒。
- 语音分两档。预计范围不超过 3.0 秒的提醒播放原语音键。范围更宽的提醒改播"准备"类语音：打断改为"interruptsoon"，分散改为"scattersoon"，阿娜拉的换坦预计用"swapsoon"。"defensive"和"attacktotem"没有对应的准备类语音，范围宽时播内置提示音。大字优先显示该机制按职责给出的动作句，没有动作句时显示"准备减伤"或"图腾即将出现"。信号确认的提醒不带范围，播原语音键。新增语音的句子含义按文件名判断，未听过录音，请在声音页选择该语音并点"试听"确认。
- 语音优先级。两次语音请求间隔不足 2.0 秒时，优先级不高于前一次的请求不播放。优先级先看类别：掐点类（打断、减伤、打图腾、转火）高于移动类，移动类高于预告类，同类再看严重度。失败的请求不占间隔。
- 大字补显示。语音被间隔压掉、客户端拒绝、语音包缺少该音频、没有可用语音包，或范围宽而没有语音句子时，如果这条提醒的大字没有显示，补显示一次带动作的大字。玩家关闭了到点语音，或语音包选"不使用"时不补。机制没有语音键，或玩家明确关掉了这条机制的大字时也不补。
- 五人本目标读条提示音只剩"内置提示音"和"不播"两项，不再播"快打断"。旧存档中的"语音：打断"自动改为内置提示音，五人本的三项试用开关（按技能编号提示、读条显示、本人减益声音）在从 1.3.5 及更早版本的存档升级时恢复为关闭一次；1.3.6 的存档升级到本版时保持原样。
- 首领页的每条机制下方以灰色文字说明提醒范围，包括仅提醒开场若干次、开场后按周期续排、循环提醒、识别到技能时提醒，以及在另一项机制之后提醒。按周期续排的机制同时标明预计提醒的截止时间。五人本的技能条目标明“按技能编号识别到时”。阿梅斯拉克斯的水晶破坏者仅在开场提醒 2 次。
- 本人减益声音。指定减益落在本人身上时由游戏播放提示音。已安装 DBM 语音包（VV、Rurutia、VEM）且包内有对应音频时，播放语音包音频，否则播放内置提示音。设置页"声音"页可以关闭，并显示当前语音与内置音的条数。
- 换坦提示音。本人职责为坦克时，指定减益落在另一名坦克身上，由游戏播放提示音。其中 1270650 和 1269603 在有语音包音频时播放"tauntboss"，其余用内置提示音。深穴阿梅斯拉克斯的锯齿创伤（1303673）用内置提示音，只在另一名坦克新获得该减益时响，叠层增加时不响，因此不是每次水晶破坏者命中都有提示。
- 减益图标栏。本人身上的减益显示为图标，本人职责为坦克时另一名坦克的减益也显示为图标，图标上有层数和剩余时间。仅在三座团本内启用。该功能未在实战团本中验证。
- 奥妮克希亚（奥妮克希亚的巢穴，遭遇 1084）。有要点卡，三种职责各三行，灭团后显示，也可在首领页手动查看。有本人恐惧音效：低沉咆哮（22686）落在本人身上时由游戏播放，声音页的减益语音开启，且所选语音包与 fearyou 的组合在插件已核对的清单内（DBM-VPVV、DBM-VPRurutia、DBM-VPVEM）时，优先注册这一句；其他情况，包括选用清单外的语音包，或这一句注册失败，改用内置提示音。实际听到的效果未验证，可在声音页单独关闭。没有预计条，也没有深呼吸提醒，原因是阶段由血量决定，而插件读不到血量。首领读条显示和减益图标栏在这张地图照常启用。首领页的首领列表按地图分为海加尔山、深穴、奥妮克希亚的巢穴、五人本四组。
- 首领战记录器。每场首领战自动记录，用于改进后续版本。本版补记按时间表排出的提醒所需的输入，格式见下方"记录器"一节。
- 职责可在设置窗口手动指定，默认按游戏内职责自动判断。
- 计时条默认宽度在 1.3.4 由 220 改为 280（不是本版变化）。旧存档中计时条宽度恰为 220 的，当时一律改为 280；其他宽度不变。

## 实战状态

黑石塔上层的达基萨斯将军和比斯巨兽各实测 1 场。团本内的预计提醒及其到点声音、识别提示及其后的预计提醒、引导校准、本人音效、换坦提示音、减益图标栏和首领读条显示均未在团本实测。班达拉尔与腐朽古树的预计条按本机日志校准。

<!-- status:begin -->
状态说明：黑石塔上层的达基萨斯将军和比斯巨兽各实测 1 场，其余各项尚未实战。General Drakkisath and The Beast in Upper Blackrock Spire have been tested in one fight each; all other items below are untested in real fights.

### 海加尔山首领 Hyjal Summit encounters

| 编号 ID | 首领 Encounter | 要点卡 Briefing | 预计条 Expected bars |
|---|---|---|---|
| 3337 | 班达拉尔 Bandalar | 有 yes | Force of Nature [循环 repeating] [语音 voice: mobsoon]、Entangling Roots [随 follows: Force of Nature]、Heaven's Wrath [随 follows: Force of Nature] [语音 voice: scatter / scattersoon]、Wild Slash [仅开场 1 次 opening only, 1 times] |
| 3338 | 老暮暗潜伏者 Old Gloomlurker | 有 yes | Beseech the Mists [循环 repeating] [语音 voice: mobsoon]、Mournful Blow [循环 repeating] [语音 voice: defensive / 内置音 built-in sound]、Gruesome Wail [仅开场 2 次 opening only, 2 times] [语音 voice: aesoon] |
| 3339 | 迷时军团 Time-Lost Battalion | 有 yes | Metamorphosis [仅开场 1 次 opening only, 1 times] [语音 voice: aesoon]、Fel Kindling [仅开场 1 次 opening only, 1 times]、Bear Form [仅开场 1 次 opening only, 1 times] [语音 voice: mobsoon] |
| 3340 | 希尔维斯翠丝·暮歌 Sylvestris Dusksong | 有 yes | Charged Shot [仅开场 2 次 opening only, 2 times] [语音 voice: defensive / 内置音 built-in sound] |
| 3341 | 阿娜拉·寒风 Anara Chillwind | 有 yes | Astral Bulwark [循环 repeating] [语音 voice: aesoon]、Lunar Cascade [循环 repeating] [语音 voice: pushbackincoming]、Umbral Mark [仅开场 2 次 opening only, 2 times]、Umbral Fire [仅开场 2 次 opening only, 2 times] [语音 voice: swapsoon] |
| 3342 | 长者敏德雷尔 Elder Minderel | 有 yes | 无 none |
| 3343 | 追踪者静风 Tracker Stillwind | 有 yes | Multi-Shot [开场 6 次，之后按周期续排至约 310 秒 opening 6 times, then repeats on the cycle to about 310 s] [语音 voice: frontal]、Howling Wind [开场 4 次，之后按周期续排至约 364 秒 opening 4 times, then repeats on the cycle to about 364 s] [语音 voice: movecenter] |
| 3344 | 腐朽古树 Ancient of Decay | 有 yes | Putrefaction [循环 repeating]、Spore Explosion [随 follows: Putrefaction]、Rotting Breath [仅开场 2 次 opening only, 2 times] |
| 3345 | 深渊者加拉里斯 Gharalis the Abyssal | 有 yes | Rotting Spit [仅开场 3 次 opening only, 3 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: watchstep]、Boiling Scream [仅开场 2 次 opening only, 2 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: aesoon] |
| 3346 | 鬼影缠身的卡斯里斯 Kathris the Haunted | 有 yes | Shrouding Bolt [仅开场 2 次 opening only, 2 times] [语音 voice: defensive / 内置音 built-in sound]、Shriek [仅开场 3 次 opening only, 3 times] [语音 voice: kickcast / interruptsoon]、Haunt [仅开场 1 次 opening only, 1 times] [开启试用识别后重排 re-planned when recognised (trial)]、Haunt [仅在认出时提示 Shown only when recognised] |
| 3347 | 荆棘议会 Council of Thorns | 有 yes | Tranquility [仅开场 13 次 opening only, 13 times] [语音 voice: kickcast / interruptsoon]、Hurricane [循环 repeating] [语音 voice: runout]、Mass Insect Swarm [仅开场 4 次 opening only, 4 times]、Force of Nature [仅开场 4 次 opening only, 4 times] [语音 voice: mobsoon]、Empowering Roar [循环 repeating] |
| 3348 | 缚梦者尼苏斯 Nythus the Dreambound | 有 yes | Emerald Lightning [仅开场 7 次 opening only, 7 times] [语音 voice: scatter / scattersoon]、Breath of Decay [仅开场 2 次 opening only, 2 times] [语音 voice: breathsoon] |
| 3349 | 荒野之王 The Wild King | 有 yes | Shape Shift [仅开场 4 次 opening only, 4 times] |

### 深穴首领 The Barrow Deeps encounters

| 编号 ID | 首领 Encounter | 要点卡 Briefing | 预计条 Expected bars |
|---|---|---|---|
| 3483 | 悲伤之井 Well of Sorrow | 有 yes | Power Overwhelming [循环 repeating] [语音 voice: scatter / scattersoon]、Summon Tears [循环 repeating] [语音 voice: mobsoon]、Merciless Flood [仅开场 3 次 opening only, 3 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: aesoon]、Hydraulic Press [仅开场 1 次 opening only, 1 times] |
| 3484 | 阿梅斯拉克斯 Amethrax | 有 yes | Geode Pulse [仅开场 2 次 opening only, 2 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: aesoon]、Amethyst Attunement [循环 repeating] [开启试用识别后重排 re-planned when recognised (trial)]、Crystal Breaker [仅开场 2 次 opening only, 2 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: defensive / 内置音 built-in sound]、Amethyst Expulsion [循环 repeating] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: keepmove] |
| 3486 | 长者纠爪 Elder Tangleclaw | 有 yes | Summon Totem [仅开场 2 次 opening only, 2 times] [语音 voice: attacktotem / 内置音 built-in sound]、Chain Lightning [仅开场 3 次 opening only, 3 times] [开启试用识别后重排 re-planned when recognised (trial)]、Fire Totem [仅在认出时提示 Shown only when recognised] [语音 voice: attacktotem / 内置音 built-in sound] |
| 3489 | Khalith the Dreadspinner | 有 yes | Ruinous Blight [循环 repeating] [语音 voice: aesoon]、Dreadful Pierce [仅开场 2 次 opening only, 2 times] [语音 voice: defensive / 内置音 built-in sound] |
| 3491 | Chillhowl | 有 yes | Rime Slam [仅开场 3 次 opening only, 3 times] [语音 voice: slamincoming]、Snowlder Toss [仅开场 1 次 opening only, 1 times] [开启试用识别后重排 re-planned when recognised (trial)]、Stalagmite Upheaval [仅开场 3 次 opening only, 3 times]、Frigid Squall [仅开场 2 次 opening only, 2 times] [开启试用识别后重排 re-planned when recognised (trial)]、Furious Smash [仅开场 2 次 opening only, 2 times] [开启试用识别后重排 re-planned when recognised (trial)] |

深穴五个首领（3483、3484、3486、3489、3491）的要点卡和预计条全部未实战，时间取自公开击杀记录和本机 12 月 10 日日志。3485、3487、3490 没有数据，不出要点卡和预计条，只运行记录器、本人减益声音、首领读条显示和减益图标栏。3491 的第一次 Frigid Squall 时刻浮动，循环起点不固定，只出开场的预计条。3489 与 3491 的中文名称没有依据，保留英文名。
All five Barrow Deeps encounters (3483, 3484, 3486, 3489, 3491) are untested in real raids; their times come from public kills and the local log of 10 December. 3485, 3487 and 3490 have no data and no briefing card or expected bars; only the recorder, sounds for debuffs on you, the boss cast display and the debuff icon bars run there. In 3491 the first Frigid Squall floats, so no cycle starts from it and only the opening bars are shown. 3489 and 3491 have no documented Chinese names, so the English names are kept.
### 奥妮克希亚的巢穴首领 Onyxia's Lair encounters

| 编号 ID | 首领 Encounter | 要点卡 Briefing | 预计条 Expected bars |
|---|---|---|---|
| 1084 | 奥妮克希亚 Onyxia | 有 yes | 无 none |

奥妮克希亚（1084）有要点卡和本人恐惧语音（低沉咆哮 22686，减益语音开启且所选语音包与 fearyou 的组合在已核对清单内时优先注册它，否则用内置提示音），全部未实战。预计条未做，也没有深呼吸提醒，原因是阶段由首领血量决定，而插件读不到血量。
Onyxia (1084) has a briefing card and a voice for the fear on you (Bellowing Roar, 22686, which registers fearyou first when debuff voice is on and the selected pack and that clip are on the checked list, and the built-in sound otherwise). All of it is untested in real raids. There are no expected bars and no Deep Breath alert, because her phases depend on her health and the addon cannot read it.

### 黑石塔上层首领 Upper Blackrock Spire encounters

1.6.1 起接入黑石塔上层（地图 229）的五个遭遇。达基萨斯将军和比斯巨兽各实测 1 场，并与游戏战斗日志核对，其余三个遭遇尚未实战。“读条识别”和“团员受伤识别”自 1.6.2 起默认开启。
Five encounters of Upper Blackrock Spire (map 229), added in 1.6.1. General Drakkisath and The Beast have been tested in one fight each and checked against the combat log of the game; the other three are untested. Both recognition trials are on by default from 1.6.2 on.

| 编号 ID | 首领 Encounter | 设置窗口 Settings window | 内容 Content |
|---|---|---|---|
| 3069 | 达基萨斯将军 General Drakkisath | 五人本组 five-man group | 烈焰风暴 Flamestrike：读条开始时提示 prompt at the cast start（读条识别 recognition from boss casts）；雷霆一击 Thunderclap：团员受到自然伤害时提示 prompt when a member takes nature damage（团员受伤识别 recognition from damage on group members） |
| 3068 | 比斯巨兽 The Beast | 五人本组 five-man group | 火球术 Fireball：开场预计条，读条识别后按读条开始重排下一次，不提示 opening expected bar, re-planned from each cast start by the recognition, never a prompt；火焰突变 Flamebreak：同一时刻至少 2 名团员受到火焰伤害时提示 prompt when at least 2 members take fire damage at the same moment（团员受伤识别 recognition from damage on group members） |
| 3063 | 大酋长雷德·黑手 Warchief Rend Blackhand | 不列出 not listed | 盖斯的火息术只记录读条时长，不提示 only the cast time of Breath of Fire is recorded, no prompt |
| 3062 | 烈焰卫士艾博希尔 Pyroguard Emberseer | 不列出 not listed | 只运行记录器和研究采集 only the recorder and the research capture run |
| 3070 | 瓦塔拉克公爵 Lord Valthalak | 不列出 not listed | 只运行记录器和研究采集 only the recorder and the research capture run |

研究采集在地图 229 的所有首领战中运行，包括未登记的遭遇和黑石塔下层，开关为设置页的"研究采集"。
The research capture runs in every boss encounter on map 229, including unregistered encounters and Lower Blackrock Spire. Its switch is "Research capture" in the settings.

### 识别提示 Recognition prompts

| 编号 ID | 首领 Encounter | 提示 Prompt | 语音键 Voice key |
|---|---|---|---|
| 3346 | 鬼影缠身的卡斯里斯 Kathris the Haunted | 灵魂束缚 Soul Tether | ghostsoon |
| 3346 | 鬼影缠身的卡斯里斯 Kathris the Haunted | 破碎之魂 Shattered Souls（识别后 4.7 至 5.4 秒 4.7 to 5.4 s after the match） | killspirit |

预计条按开怪时间推算；识别提示不推算，只在游戏事件到达的先后与间隔符合已知形状时出现，未实战。形状只用事件类型、单位记号和到达时刻，不读取任何受保护的值。设置页的试用项"鬼影缠身的卡斯里斯：按事件形状识别灵魂束缚并提示"可关闭，关闭时只记录不提示。识别后显示大字"灵魂即将出现"和 30 秒条并播放语音，开场的预计条随即取消；识别后 4.7 至 5.4 秒预计破碎之魂出现（偏移来自公开记录中读条开始后 8.0 至 8.1 秒出现，本机日志没有单独核对出现时刻），到时显示大字"转火破碎之魂"并播放语音，这一项只在形状识别开启时出现。
A recognition prompt is not predicted from the pull clock. It appears only when the order and spacing of game events match a known shape, and it is untested in real raids. The shape uses event types, unit tokens and arrival times, and never reads a protected value. The trial item "Kathris the Haunted: recognise Soul Tether from the shape of its events" in the settings turns it off; while off the match is only recorded. A match shows the large text "The souls are about to appear" and a 30 second bar, plays the voice clip and cancels the opening expected bars of that encounter. The Shattered Souls are expected 4.7 to 5.4 seconds after the match (the offset comes from public records that put them 8.0 to 8.1 seconds after the cast starts; the local logs do not check the moment they appear); at that time the large text "Switch to the Shattered Souls" and a voice clip follow. This item appears only while the shape recognition is on.

1.6.0 新增两项战斗中识别，均为试用功能，1.6.2 起默认开启。以下团本识别规则尚未在团本实测。“读条识别”开启后，认出 Chillhowl（3491）的 Frigid Squall 开始引导时，立即显示大字并播放 `runout` 语音。本场还没有已采用的引导开始时刻时，包括第一次认出和上一个时刻因间隔不符被弃用之后，须在此前 15 秒内收到过首领的读条事件。已有采用的时刻时，距该时刻须间隔约 50 至 51 秒，或为这一间隔的 2 倍或 3 倍。满足条件时，重排之后两次 Frigid Squall 的预计，以及每次之后的 Furious Smash 和第一次 Snowlder Toss 的预计。不满足条件时，大字和语音照常，取消这三个技能的预计，不重排。长者纠爪（3486）每次开始读闪电链时，重排下一次闪电链的预计条。阿梅斯拉克斯（3484）每次读条成功后，按读条时长识别技能，重排紫晶调和、紫水晶爆发、水晶破坏者和晶簇脉冲各自下一次的预计。读条开始时没有新增提示，每轮第三次水晶破坏者通常不在预计范围内。深渊者加拉里斯（3345）的 Rotting Spit 读条成功后，重排下一次 Rotting Spit 的预计。首领第一次退场时，取消 Rotting Spit 和 Boiling Scream 的预计，本场不再重排。“团员受伤识别”仅在 10 人深穴生效。悲伤之井（3483）战斗中，同一时刻至少 6 名团员受到冰霜伤害时，认定无情洪水命中，重排下一次无情洪水的预计，预计范围约 11 秒宽。存活团员不足 6 人时无法认出，保留原有预计。长者纠爪战斗中，团员受到火焰伤害时显示大字“火焰图腾在场”并播放 `attacktotem` 语音，20 秒内不重复提示。这项提醒没有计时条，文字和声音默认开启。Khalith the Dreadspinner（3489）的 Dreadful Pierce、长者纠爪的图腾召唤、水之图腾和轻风图腾，即使开启试用开关，识别结果也只写入记录，不另出提示。首领没有姓名板且未被选为目标时，插件看不到首领，无法识别。识别后重排的提醒仍标明“预计”。
1.6.0 adds two kinds of recognition during a fight. Both are trials and on by default from 1.6.2 on. The raid rules below are untested in real raids. With "recognition from boss casts" on: when the Frigid Squall channel of Chillhowl (3491) is recognised, large text and the `runout` voice clip are shown at once. While no start has been accepted in the fight (at the first recognition, or after an earlier start was dropped for not fitting the spacing), a cast event of the boss must have arrived in the 15 seconds before. Once a start has been accepted, the next one must come about 50 to 51 seconds after it, or 2 or 3 times that. When the condition holds, the next two Frigid Squalls are re-planned together with the Furious Smash and the first Snowlder Toss after each. When it does not, the large text and the clip are shown all the same, the expected times of these three abilities are cancelled and nothing is re-planned. For Elder Tangleclaw (3486) every Chain Lightning cast start re-plans the bar of the next Chain Lightning. For Amethrax (3484) every cast that succeeds is named from its duration, and the next Amethyst Attunement, Amethyst Expulsion, Crystal Breaker and Geode Pulse are re-planned; nothing new is shown when a cast starts, and the third Crystal Breaker of a round is usually not planned. For Gharalis the Abyssal (3345) a Rotting Spit cast that succeeds re-plans the next Rotting Spit; when the boss leaves for the first time, the expected times of Rotting Spit and Boiling Scream are cancelled and nothing is re-planned for the rest of the fight. "Recognition from damage on group members" works only in the 10-player Barrow Deeps. In Well of Sorrow (3483), when at least 6 group members take frost damage at the same moment, a hit of Merciless Flood is recognised and the next one is re-planned with a range about 11 seconds wide; with fewer than 6 members alive it cannot be recognised and the earlier expected times stay. In Elder Tangleclaw, fire damage on group members shows the large text "Fire Totem is up" and plays the `attacktotem` clip, at most once in 20 seconds; this alert has no timer bar, and its text and sound are on by default. Dreadful Pierce of Khalith the Dreadspinner (3489) and the totem summon, Water Totem and Wind Totem of Elder Tangleclaw are only written to the record, also with the switches on. A boss that has no nameplate and is not the target cannot be seen by the addon and is not recognised. Re-planned alerts keep the "Expected" label.

1.6.1 将“读条识别”和“团员受伤识别”用于黑石塔上层的达基萨斯将军和比斯巨兽，两名首领各实测 1 场。两个试用开关自 1.6.2 起默认开启。达基萨斯将军（3069）战斗中，开启“读条识别”后，有敌对单位开始读条即认定为烈焰风暴，立即显示大字并播放 `watchstep` 语音。开启“团员受伤识别”后，团员受到自然伤害即认定为雷霆一击，立即显示大字并播放 `aesoon` 语音。两项各自 5 秒内不重复提示，均无计时条。比斯巨兽（3068）战斗中，开启“读条识别”后，有敌对单位开始读条即认定为火球术，不出当场提示，将下一次火球术的预计重排到本次读条开始后 9.6 至 14.6 秒。开启“团员受伤识别”后，同一时刻至少 2 名团员受到火焰伤害即认定为火焰突变，立即显示大字并播放 `scatter` 语音，3 秒内不重复提示，没有计时条。这两场战斗中，其他敌对单位的读条也会被当成首领的技能，随后 5 秒内首领真正的读条可能无法认出。其他来源的自然伤害也会被当成雷霆一击，两名团员在同一时刻各受到一次互不相关的火焰伤害也会被当成火焰突变。火焰突变只打到 1 人时无法认出。
1.6.1 applies both recognition trials to two encounters of Upper Blackrock Spire; both bosses have been tested in one fight each, and both switches are on by default from 1.6.2 on. In General Drakkisath (3069), with "recognition from boss casts" on, any cast start of a hostile unit is taken as Flamestrike and shows large text with the `watchstep` clip; with "recognition from damage on group members" on, nature damage on a group member is taken as Thunderclap and shows large text with the `aesoon` clip. Neither repeats within 5 seconds and neither has a timer bar. In The Beast (3068), with "recognition from boss casts" on, any cast start of a hostile unit is taken as Fireball; no prompt is shown, and the next Fireball is re-planned to 9.6 to 14.6 seconds after that start. With "recognition from damage on group members" on, fire damage on at least 2 group members at the same moment is taken as Flamebreak and shows large text with the `scatter` clip, at most once in 3 seconds, with no timer bar. In these two fights a cast of any other hostile unit is taken as the ability of the boss as well, and a real cast of the boss in the 5 seconds after it may not be recognised. Nature damage from any other source is taken as Thunderclap, and two unrelated fire hits on two members at the same moment are taken as Flamebreak. A Flamebreak that hits only 1 member is not recognised.

1.6.3 将“读条识别”用于鬼影缠身的卡斯里斯（3346）。该试用开关默认开启。首领读条约 1.5 秒后转为引导时，认定为鬼影缠身，立即显示大字“全团受伤，抬血”并播放内置提示音，同时将下一次鬼影缠身的预计重排到本次读条开始后 26.6 至 34.0 秒。首领读条约 3 秒后转为引导时，认定为灵魂束缚，将下一次鬼影缠身的预计重排到灵魂束缚读条开始后 33.6 至 42.6 秒。读条识别认出灵魂束缚时只重排预计，不另出提示。灵魂束缚的提示仍由原有的形状识别负责。
1.6.3 applies "recognition from boss casts" to Kathris the Haunted (3346); the switch is on by default. When a boss cast turns into a channel after about 1.5 seconds it is taken as Haunt: large text "Raid damage, heal the raid" and a built-in sound come at once, and the next Haunt is planned 26.6 to 34.0 seconds after this cast start. When a boss cast turns into a channel after about 3 seconds it is taken as Soul Tether, and the next Haunt is planned 33.6 to 42.6 seconds after the start of that cast. This rule gives no prompt of its own for Soul Tether; that prompt still comes from the existing shape recognition.

### 团本首领读条显示 Raid boss cast display

三个团本地图（249、2981、3052）内，敌对且等级显示为首领的单位读条时，显示技能名、图标、时长和目标，不播放声音。
同一时间只显示一个读条；首领正在读条时，其他单位的读条不显示。游戏不提供技能名时显示"首领读条"，不提供时长时条保持满格，不提供图标或目标时不显示该项。游戏不给出施法标识时，上一次读条迟到的结束事件可能提前关掉新显示；每次显示最长 30 秒。
In the three raid maps, casts by hostile boss-level units are shown with name, icon, duration and target. No sound is played.
Only one cast is shown at a time. When the game does not provide the name the bar reads "Boss cast"; without a duration the bar stays full; a missing icon or target is not shown. When the game hides the cast identifier, a late end event of an earlier cast can close a newer display early. A display lasts 30 seconds at most.

### 本人减益音效 Sounds for debuffs on you

设置页可选用语音包音频（默认开），本人减益与换坦提示都适用。语音包没有对应音频时用内置音。预计条的到点提示按各机制的语音键播放，方括号内为"窄时键 / 宽时键"：预计范围宽于 3.0 秒时改用宽时键，只有一个键的表示宽窄相同。两次语音请求间隔不足 2.0 秒时，后一次优先级不高于前一次的请求不播放（优先级先看类别：掐点类高于移动类，移动类高于预告类，同类再看严重度）；被压掉或没有语音句子的提醒，大字未显示时补显示大字。玩家关闭语音，或明确关掉该机制的大字时不补。
The settings page can use voice pack clips (on by default) for debuffs on you and for tank swaps. The built-in sound plays when the pack has no matching clip. Timer sounds play the voice key shown in brackets as "narrow range key / wide range key": a predicted range wider than 3.0 seconds uses the wide key, and a single key means both are the same. A voice request less than 2.0 seconds after the previous one, with a priority not higher than the previous one, is not played (priority is decided by class first: exact-timing above movement above announcement, then by severity). When a sound is skipped, or has no sentence for a wide range, the large text is added if it was not shown. It is not added when the player has turned the voice off or has switched off the large text of that mechanism.

| 团本 Raid | 条数 Entries | 技能编号 Spell IDs |
|---|---|---|
| 奥妮克希亚的巢穴 Onyxia's Lair | 1 | 22686 |
| 海加尔山 Hyjal Summit | 41 | 1250381, 1250387, 1258971, 1263129, 1269532, 1269555, 1269585, 1269603, 1269877, 1270650, 1270651, 1271000, 1271351, 1271352, 1271414, 1272606, 1272962, 1272973, 1286298, 1286299, 1287735, 1288560, 1288561, 1288908, 1289130, 1289141, 1289941, 1290729, 1290793, 1291147, 1291383, 1294208, 1294444, 1294620, 1298627, 1300821, 1313148, 1313330, 1315237, 1327369, 1331079 |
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

## 记录器

每场首领战写入一段记录。本版为按时间表排出的提醒补记输入，范围如下：

| 输出路径 | 本版之后的记录 |
|---|---|
| 时间表提醒（clock：循环、列表、跟随） | 已补记它所需的设置和每次声音请求的结果。完整未截断的场次可用于离线重放研究。实时调度的边界情况（设置变化、取消与定时器到期在同一时刻相邻），以及被形状识别、信号校准作废的那部分时间表输出，按场判断 |
| 信号校准与形状识别（signal、pattern） | 沿用已有的原始施法行与 YELL 行，本版不新增。能否重放按场判断 |
| 首领读条显示（raidcast、anon）、五人本按技能编号识别（id） | 不可重放，本版不补 |

大字：`out|…|text|show` 与 `text|fallback` 行表示这条文字被请求显示。记录不反映一条大字在屏幕上停留了多久，也不反映它被同一机制的新消息更新、被新消息顶掉或被清屏的时刻。

1.3.8 起，以只采集模式开战的场次也会记录 rule（suppressed、resync、pattern、resumed）和 shadow 行；全程保持只采集的场次 out 行仍为零，中途开启提醒的场次从开启时起有 out 行；总开关关闭时同步清场产生的 out 行写在关闭的 cfg 行之后，此后到重新开启之前没有新的 out 行。场次头的 enabled 字段仍是开战时的值，中途变化由 cfg 行表示。

本版不提供离线核对工具。离线研究使用完整的存档文件（SavedVariables）。`/fra log` 的文本导出保留原有头部和记录行。场次带有 `xrows` 时，导出内容末尾依次追加分隔行 `--- xrows ---`、一行采集状态和全部 `xrows` 记录。没有 `xrows` 的场次沿用原有导出格式。

新增内容：

- 场次头：schema（本版为 2）、lead、voice、voicePack（实际使用的语音包，没有时为 false）、timerVoice、channel、castText、castSound、mechSet（本场首领已显式设置的机制开关，包含 false）、trial.pattern。
- `cfg|项目|值` 行：战斗中改动设置时写入，写在该改动引起的其他输出行之前。项目有 enabled、collect、roleSet、role、lead、channel、voice（第二列为改动后实际使用的语音包，没有时为 0）、timerVoice、trial:<项目>、mech、reset。`cfg|role` 表示有效职责变化且引擎读取了它，在引擎读取职责时写入；手动改职责写 `cfg|roleSet`，下一次引擎读取时再写 `cfg|role`。`cfg|reset` 表示全部恢复默认，其后的 voice 行是恢复后的状态。`collect=1` 对输出的效果等同 `enabled=0`，两者不是独立状态。
- `snd|机制|轮次|依据|语音键|结果|原因|尝试` 行：每次时间表声音请求写在对应的 out 行之后。结果与同一次请求的 out 行相同；原因只写在 snd 行里（例如被间隔压掉时为 gap），out 行不含原因；最后一列是"语音尝试/内置音尝试"：语音尝试为 none、ok、refused、missing，内置音尝试为 none、ok、failed。`ok` 表示客户端接受了播放请求，`refused` 表示调用异常或无法确认接受。两者都不能说明玩家听到或没听到。
- `EMOTE|文本是否可读|名字是否可读` 行：首领表情事件到达时写入，只记 1 或 0，不记文本和名字。

每场的常规记录 `rows` 最多保存 6000 行。超过上限后停止写入，并记录截断时刻。

**研究采集（1.5.1）**

启用研究采集后，团本首领战的采集数据单独写入 `xrows`，不占用常规记录 `rows` 的行数。每行前四列依次为开战后的秒数、记录类型、场内顺序号和当时 `rows` 已有的行数。

- `grp` 记录同一帧内一段事件涉及的团员序号，包括血量发生变化的团员，以及各伤害类型对应的受伤团员。同一帧内至少有一次受伤事件，或至少有 3 名不同团员的血量发生变化时，保存该帧的全部分段。
- `np+` 记录姓名板出现时的单位标识、敌对状态、等级、分类和战斗状态。`np-` 记录姓名板消失时的单位标识。
- `tgt` 和 `foc` 分别记录目标和焦点变化时，单位是否存在、是否敌对，以及单位的等级和分类。
- `roster` 记录团队名单更新时的人数。名单更新后，同一序号可能对应不同团员。

团员以场内序号区分。`grp` 的顺序号取自该段的第一个事件。部分记录会延后写入，核对到达顺序时以场内顺序号为准。

每场最多保存 6000 行 `grp`，其余研究采集记录合计最多保存 1500 行。两类上限分别计算。如果剩余行数不足以保存一帧的全部 `grp` 分段，则舍弃该帧，并停止写入本场后续的 `grp`。采集状态、截断时刻和各项计数保存在场次头的 `xcap` 表中。

战斗中关闭研究采集后，本场停止采集。重新开启后，从下一场首领战开始采集。研究采集的开关变化不写入 `cfg` 行。

在保留的场次中，仅最近 30 个带有 `xrows` 的场次保留研究采集明细。更早的场次只删除 `xrows`，保留常规记录和采集状态。

## 已知限制

- **1.6.3 的鬼影缠身识别提示和新增本人减益声音尚未在游戏内实测。** 鬼影缠身和灵魂束缚的读条识别不读取技能编号。客户端漏发或迟发读条开始事件时会漏报，同场其他首领级单位开始引导时可能误认。回放本机记录器在 2026 年 12 月 12 日保存的 6 场真实事件，17 次鬼影缠身全部认出，11 次灵魂束缚全部用于重排预计，没有误认。预计范围取自同一批本机日志和 14 场公开战斗记录，尚未用独立样本验证。新增 8 条本人减益声音的技能编号来自公开战斗记录的减益页，其中邪能火焰另有本机战斗日志记录。获得这些减益时能否播放声音仍待实测。
- **识别漏报、误报和引导校准的重复提示。** 未认出技能时，如果该技能的预计从未由识别接管，开战时排好的预计照常显示。如果识别已经接管过该技能的预计，漏掉后续事件时不一定恢复原来的时间表。认错技能时，可能发出错误提示，或把后续预计排到错误的时刻。班达拉尔和腐朽古树的引导校准不读取技能编号。首领级敌对单位在预计范围开始前 5 秒至结束后 2 秒之间开始引导时，插件按班达拉尔的 Force of Nature 或腐朽古树的 Putrefaction 处理，重排后续预计。通常在收到引导开始事件时立即显示大字，并在声音开启时播放声音。上一轮预计范围结束后 20 秒内收到引导，且不在下一轮的上述时段内时，只重排预计，不出提示。其余时刻的引导只写入记录。插件处理一次引导后，20 秒内再次收到的引导不再处理。其他技能的引导落在校准时段内时，可能造成误报。如果预计已经提示过，随后又收到符合提示条件的引导开始事件，同一轮可能再提示一次。遇到漏报、误报或重复提示时，可在“记录与试用功能”页关闭对应的试用开关。
- **黑石塔上层的误报和漏报。** 达基萨斯将军和比斯巨兽战斗中，读条识别不区分施法者。小怪、敌对宠物或被控制的敌对单位开始读条时，也会被当成该首领的技能，并占用 5 秒内不重复识别的间隔。随后首领真正开始读条时，烈焰风暴可能不出提示，火球术也可能不重排预计。团员受伤识别不区分伤害来源。达基萨斯将军战斗中，团员受到的任何自然伤害都会被当成雷霆一击。比斯巨兽战斗中，两名团员在同一时刻各受到一次互不相关的火焰伤害，也会被当成火焰突变。火焰突变只打到 1 人时无法认出，战斗日志中的 11 次施放有 2 次属于这种情况。五人本首领的等级显示方式尚未确认，插件只记录单位等级，不据此判断单位是否为首领。黑石塔上层两场实测中，插件收到了读条和团员受伤事件，单位的敌对状态和等级可以读取，记录的读条时长与战斗日志一致。仍需核对设置窗口中较长的开关标签能否显示完整。提示时机和误报情况还需更多场次核对。
- **1.6.0 的读条识别和团员受伤识别规则尚未在团本实测。** 回放核对包括本机 8 场战斗日志、70 场公开击杀记录和 1 场记录器保存的战斗记录。在假定所需事件都能收到的前提下，技能认错 0 次。回放无法验证插件在游戏内能否收到这些事件。仍需核实深穴首领的读条和引导事件能否收到、Frigid Squall 是否以引导事件到达、团员受伤事件能否收到，以及伤害类型是否可读。提示时机和对帧率的影响也有待实测。
- **战斗中识别的时间偏差和漏报。** Frigid Squall 开始引导时看不到首领，直到引导中途才收到事件时，第一次采用的开始时刻可能偏晚最多约 10 秒，后续预计也会相应偏晚。长者纠爪的闪电链如果只收到读条中途重发的事件，开始时刻可能偏晚最多 3 秒，下一次闪电链的预计条也会相应偏晚。悲伤之井的同一次无情洪水伤害如果被客户端分到相邻两帧，两帧各自受伤的团员可能都不足 6 人，无法认出时保留原有预计。同场另一种冰霜伤害在同一时刻最多伤到 5 名团员，与识别门槛仅差 1 人。深渊者加拉里斯的退场信号如果没有收到，首领离场期间仍会排出 Rotting Spit 的预计，这些预计会落空。公开记录的回放不含退场信号，55 个已到期的预计范围中有 20 个没有对应的读条。带退场信号的 1 场记录器回放中，没有预计落空。
- **1.5.1 的研究采集和追踪者静风预计提醒均未在游戏内实测。** 静风的公开战斗样本最长为 267 秒，超出样本时长的提醒按周期推算，实际准确度有待验证。研究采集仍需核实团本中各类事件能否收到、本人对应的 `raidN` 事件能否收到、各字段是否可读，以及实际的帧分组和事件顺序。设置页的显示效果、大量记录的导出情况和采集对帧率的影响也有待实测。仅凭记录的累计处理耗时，无法判断采集对帧率的影响。
- 1.5.0 的五项改动均未在游戏内实测，只经过本地模拟测试和历史日志核对。待实测：自绘的滑块、下拉菜单、输入框和滚动条在 Forever 客户端里的真实表现；中英文真实字体下的折行和截断；`GetAuraDataByIndex` 对敌对目标在团本里的返回情况（目标减益探测收集的正是这一项，探测本身出错时记录里只多一行 `probe|taura|fail`）。设置窗口有问题时，`/fra test`、`/fra unlock`、`/fra log`、`/fra collect` 仍可使用。
- 1.4.0 的五项改动均未在游戏内实测。待实测：两栏在真实客户端的尺寸、裁剪、滚动条位置和滚轮行为，打开设置窗口时左栏的初始位置，首领按钮里的长名字是否被截断，确认窗口的显示，复选框文字的点击区域，密集提醒时大字的观感，职责说明在真实团队里的识别结果。
- 本版所有新行为均未实战（包括奥妮克希亚的要点卡和恐惧音效、强调条溢出后的显示、战斗中重新开启后补出的计时条、位置工具栏的显示位置与层级、试听结果文字与实际听感是否一致）：宽窄两档语音的实际听感、三个语音包的句子含义、优先级与大字补显示、破碎之魂出现倒数的时刻、五人本升级后不再播"快打断"、灭团后的要点卡。
- 要点卡在战斗中不自动出现。
- 战斗中重载后仍无法恢复提醒。班达拉尔和腐朽古树均支持引导校准，1.6.2 起默认开启，尚未在团本实测。
- 阿梅斯拉克斯的水晶破坏者只有开场 2 次提醒，第三次的时刻浮动超过 12 秒，不出提醒。
- 插件无法判断五人本的读条能否打断，只播提示音。

## 安装

在 WowUp 选择 Forever，通过"从 URL 安装"输入本仓库地址。也可以下载发布页的 `ForeverRaidAlerts-1.6.3-forever.zip`，解压到 `Interface\AddOns`。

本插件不依赖其他插件。登录时如果检测到 DBM-Raids-Forever 团本模块，会在聊天框提示一次：两者可能重复显示，建议停用该团本模块，核心与语音包可以保留。此提示可在设置窗口关闭。

## 使用

`/fra` 打开设置窗口，也可以从游戏设置的插件分类进入。窗口为深色扁平外观，左侧导航有五页：

- 总览：顶部三张状态卡片（提醒、生效职责、语音包）；启用提醒（关闭后只采集数据）；我的职责（下拉菜单，下方一行写出当前生效的职责和来源）；预览；全部恢复默认（先弹出确认窗口）。
- 首领：左栏上方的搜索框（"搜索首领"）按名称筛选首领，点首领按钮选择；右栏逐个机制开关计时条、大字和声音，每个技能行末的"试听"按钮按该技能的原语音键试听，结果显示在右栏下方；两栏各自滚动；可查看该首领的要点卡；页首可勾选"灭团后显示要点卡"。
- 外观与位置：解锁后屏幕上方出现位置工具栏（完成、取消、恢复默认位置），拖动六个显示区域（中央提醒、计时条、首领读条、要点卡、本人减益栏、另一名坦克减益栏），每个区域用滑块单独缩放，也可水平居中、恢复默认。拖动到屏幕竖直中线附近会自动吸附，可关闭。"计时条样式"下拉菜单选实心条或细线条，"计时条材质"、字体也在下拉菜单中选择；计时条宽度、临近强调阈值和提前显示秒数用滑块调整。
- 声音：声音通道、语音包、语音试听（在"语音试听"一节的"试听语音"下拉菜单选语音键，点"试听"，结果行写出播放请求的结果）、"本人减益和换坦提示使用语音包音频"和"到点提示使用语音包音频"两个开关、当前地图语音与内置音的条数、本人减益声音和换坦提示音逐条开关。语音包选择改变后立即重新注册减益声音。
- 记录与试用功能：查看最近一场记录、"记录敌对目标的减益是否可读"开关（默认开）、试用项开关（含灵魂束缚识别，默认开，未实战）。

换坦提示音只在本人职责为坦克且队伍中有另一名坦克时注册，最多对两名坦克。另一名坦克需要在团队中带有坦克职责，或被标记为主坦克；两者都没有时不会注册，设置页显示"需坦克职责与另一坦克"。战斗中、首领战和挑战模式的限制期间不注册，限制解除后补上。该功能未在实战团本中验证。

减益图标栏由游戏绘制图标、层数和剩余时间，插件不读取这些内容，无法按层数发出提醒。本人减益栏一行，另一名坦克减益栏两行（每名坦克一行）。"外观与位置"页的"减益图标栏"一节可分别关闭两个栏，也可改为显示除玩家和宠物施加以外的全部减益；两个栏和其他显示区域一样可以解锁后拖动、缩放。只在三座团本内显示，未在实战团本中验证。

显示区域的说明：

- 首领读条自 1.3.0 起是单独的区域，可以单独拖动。从 1.2.0 升级时它停在原来的位置；原位置贴着屏幕边缘时可能有少量偏移。
- 临近强调条默认排在计时条上方。需要单独摆放时，在"外观与位置"勾选"单独显示临近强调条"。从 1.2.0 升级时，如果移动过强调条，会自动保持单独显示。
- 首领战开始时位置自动锁定，首领战中不能解锁。
- 解锁和设置窗口不同时显示：解锁时设置窗口隐藏，打开设置窗口时先锁定。"完成"保留当前位置，"取消"恢复解锁前的位置。从设置窗口进入解锁的，"完成"和"取消"之后设置窗口重新打开；用 `/fra unlock` 单独解锁的不打开。工具栏不保存位置，可以拖动。

其他命令：

- `/fra unlock` 解锁或锁定位置。解锁时各区域显示样例，并出现位置工具栏。
- `/fra test` 预览一组计时条和大字。
- `/fra brief` 查看最近一场首领的要点卡。
- `/fra log` 查看最近一场的记录。

## 只采集数据

不需要提醒、只帮忙采集数据的队员，输入 `/fra collect`，或在设置窗口取消"启用提醒"。此后屏幕上不显示任何提醒，不播放声音，预览和手动查看要点卡也停用，记录照常。`/fra collect off` 恢复。战斗中途恢复时，已到显示时刻、范围还没结束的计时条会补出，已过去的大字和声音不补；首领读条显示下一次读条时才出现。

打完后先 `/reload` 或正常退出游戏，再把下面的文件发给团长：

`World of Warcraft\_forever_\WTF\Account\<账号>\SavedVariables\ForeverRaidAlerts.lua`

记录器保留最近 40 场首领战的记录，不保存玩家姓名和聊天内容。其中，研究采集明细 `xrows` 仅保留在最近 30 个带有该数组的场次中。各类记录的行数上限见“记录器”一节。

## 从 0.6.x 升级

1.2.0 起是重写的版本，不再依赖 DBM。0.6.x 的设置不迁移。0.6.x 中的奥妮克希亚提醒、图腾标记和点名通报在本版没有。深穴的 3483、3484、3486、3489、3491 有要点卡和预计条，3485、3487、3490 没有数据，只有本人减益声音、首领读条显示和减益图标栏。

## English

Version 1.6.3 for the Forever client. Menus and alerts follow the client language (Chinese or English). Nothing in this version has been tested in a raid; it has only had local simulated tests and checks against historical logs.

- Haunt prompt. In the Kathris the Haunted fight (3346), with "recognition from boss casts" on, large text "Raid damage, heal the raid" and a built-in sound come at once when Haunt is recognised as its channel starts. "Recognition from boss casts" is on by default.
- Next Haunt. Until now only the first Haunt after the pull was expected. After a Haunt or a Soul Tether is recognised, the expected bar of the next Haunt is planned again from the cast start of that ability. The Soul Tether prompt still comes from the existing shape recognition.
- Sounds for debuffs on you in Hyjal Summit. Eight are new: Fel Fire (Time-Lost Battalion), Ruination (Sylvestris Dusksong), Umbral Fire (Anara Chillwind), Wither, Cyclonic Winds and Lucent Beam (Elder Minderel), Freezing Trap (Tracker Stillwind) and Rip (Council of Thorns). All eight are on by default and each can be turned off on the Sounds page.

- Three trial items are on by default. From 1.6.2 on, recognition from boss casts, recognition from damage on group members, and the channel calibration of Bandalar and Ancient of Decay are on by default. When an older version is updated, an item that was never changed by hand is turned on and an item that was turned off by hand stays off. After a reset to defaults all three are on. The three five-man dungeon items (alerts by spell ID, the cast of the current target, sounds for debuffs on you) stay off by default.
- Reset to defaults during a fight. A reset during a fight keeps the expected times that recognition has planned. Turning a recognition switch off by hand still cancels the expected times it had taken over, and they are not planned again in that fight.
- Tested in Upper Blackrock Spire. On 15 December 2026, The Beast and General Drakkisath were fought once each with 1.6.1 and checked against the combat log of the game. In The Beast all 4 Fireball casts were recognised; both Flamebreaks that hit at least 2 members were recognised and the 2 that hit only 1 member were not, which is a known limit; of the 3 Fireballs that followed another, 2 started inside the expected range and 1 came 19.45 seconds after the one before it, outside the range. In General Drakkisath there was 1 Flamestrike prompt and 3 Thunderclap prompts; 1 of the Thunderclaps has no matching entry in the combat log and cannot be confirmed independently. The raid rules and the channel calibration are still untested in raids.
- Recognition timing record. When one recognition step takes 2 milliseconds or more, the recorder adds one diagnostic row to the fight, at most 10 in a fight. Alerts are not affected.

- Upper Blackrock Spire. The five-man group on the Bosses page has two new entries, General Drakkisath and The Beast, added so that the recognition of 1.6.0 can be tried in a five-man dungeon. The two trial switches "recognition from boss casts" and "recognition from damage on group members" apply to them as well; both were off by default in 1.6.1 and are on by default from 1.6.2 on.
- General Drakkisath. With recognition from boss casts on, Flamestrike is shown as large text with a voice clip when it is recognised. With recognition from damage on group members on, the same happens for Thunderclap. Neither prompt repeats within 5 seconds and neither has a timer bar.
- The Beast. The first Fireball is expected 8.0 to 13.2 seconds after the pull, with a timer bar and "Expected" large text and no sound; this is shown with both trial switches off as well. With recognition from boss casts on, a Fireball cast start re-plans the expected time of the next one; a start within 5 seconds of the last counted one, such as a cast begun again after being cancelled, does not re-plan again. With recognition from damage on group members on, Flamebreak is shown as large text with a voice clip when it is recognised, at most once in 3 seconds, with no timer bar.
- Trial switches. When recognition from boss casts is turned off during a fight, the expected time of Fireball is cancelled at once and not planned again in that fight if recognition had already re-planned it; if it had not, the opening expected time stays. Flamestrike, Thunderclap and Flamebreak prompts resume when their switch is turned on again. "Five-man dungeons: show the current target's cast" and recognition from boss casts do not affect each other; with both on, one cast can show the target cast and a recognition prompt.
- Research capture and test scope. Research capture now also runs in boss encounters of Upper and Lower Blackrock Spire. After the release of 1.6.1, General Drakkisath and The Beast were fought once each and checked against the combat log of the game. What each rule needs is described under Recognition prompts; wrong and missed recognitions and what is still to be tested are under the known limits.

- Recognition during a fight. The trial list on the Records and trials page has two new switches, "recognition from boss casts" and "recognition from damage on group members". Both were off by default in 1.6.0 and are on by default from 1.6.2 on. While a switch is off its rules still run in the background and only write what they would have done into the boss fight record; no prompt is shown and no expected time changes. With both switches off for a whole fight the alerts are the same as in 1.5.1.
- Recognition from boss casts. For Chillhowl, Elder Tangleclaw and Amethrax in The Barrow Deeps and for Gharalis the Abyssal in Hyjal Summit, the casts and channels of the boss are used to re-plan the expected times of the abilities that follow. When the Frigid Squall channel of Chillhowl is recognised, large text and a voice clip are shown at once. Its expected times are re-planned only when the conditions listed under Recognition prompts are met; otherwise the expected times of Frigid Squall, Furious Smash and Snowlder Toss are cancelled. The Frigid Squall row on the Bosses page has a new "Live" switch for that clip, on by default. The Sound switch of Frigid Squall is off by default, so its expected alerts are silent; that does not affect the clip. The clip is silenced as well only when the Sound switch has been changed by hand and left off.
- Recognition from damage on group members. It works only in the 10-player Barrow Deeps. In Well of Sorrow a hit of Merciless Flood is recognised from the frost damage group members take, and the next Merciless Flood is re-planned from it. In Elder Tangleclaw, fire damage on group members shows the large text "Fire Totem is up" with a voice clip, at most once in 20 seconds.
- Expected times after recognition. Re-planned alerts keep the "Expected" label. When a trial switch is turned off during a fight, the expected times of every ability that switch had taken over in that fight are cancelled at once and are not shown again in that fight. From 1.6.2 on, a reset to defaults during a fight keeps the expected times that recognition has planned.
- Test scope. At its release, 1.6.0 had only had local simulated tests and replay checks against historical records; nothing had been tested in the game. What each rule needs is described under Recognition prompts, and what is still to be tested under the known limits.

- Research capture. In boss fights in Hyjal Summit, The Barrow Deeps and Onyxia's Lair the recorder writes four more kinds of rows: health changes of group members and the damage types they were hurt by (`grp`), nameplates appearing and disappearing (`np+`, `np-`), target and focus changes (`tgt`, `foc`), and the group size at each roster update (`roster`). They are stored in a separate array `xrows` of each session. No player names and no damage amounts are stored. Research capture is on by default and can be turned off with "Research capture (damage types on group members, nameplates)" on the Records and trials page. This version only stores the data for later study and recognises no ability from it.
- Tracker Stillwind continuation. In Tracker Stillwind (3343) Multi-Shot and Howling Wind were opening lists (6 and 4 items). Public records show a cycle of about 92 seconds, so this version keeps scheduling after the list ends: 2 more items for Multi-Shot (about 284.4 to 289.0 s and 305.1 to 309.6 s) and 4 more for Howling Wind (about 239.9 to 242.3 s, 269.1 to 271.4 s, 331.8 to 335.2 s and 361.0 to 364.3 s). Continuation items follow the same path as list items and carry the "Expected" label.
- Neither change has been tested in the game; they have only had local simulated tests. What is still to be tested is listed under the known limits.

- The settings window is redone with a dark, flat look and a navigation list on the left. Sliders and drop-down menus replace the plus and minus buttons and the cycling buttons. The Bosses page has a search box, and the Overview page has three status cards: whether alerts are on, the role in effect and the voice pack. The entry points are unchanged: the addon category in the game settings, or `/fra`.
- Mechanic audition. Each ability row on the Bosses page has a "Play" button that requests the clip of the ability's own voice key, or the built-in sound when there is no clip. In a fight a prediction with a wide range may play a "get ready" clip or the built-in sound instead; the audition does not imitate that. It also works for abilities whose sound switch is off, and the result text says so. Nothing plays in collect-only mode. In a boss fight, when a press falls back to the built-in sound, the recording gets one more row, `probe|sound`.
- Two timer bar styles, Solid (default) and Thin line, chosen with "Timer bar style" on the Appearance page. The default texture is now "Flat". A saved profile from an earlier version whose texture is still the old default "Classic" is changed to "Flat" once; it can be changed back on the Appearance page.
- New default positions: the timer bars move to the right, and the debuff bar for you, the debuff bar for the other tank and the briefing card line up in one column on the left. This applies only to new installs and to players who have reset their positions; positions saved by 1.3.6 or later are kept.
- Target debuff probe. In a boss fight, every 5 seconds, the addon records whether the debuff fields of a hostile target can be read. It writes recording rows only (starting with `probe|taura`) and shows and alerts nothing. It is on by default and can be turned off on the Records and trials page. The purpose is to collect data for a later decision on raid debuff monitoring.
- None of these five changes has been tested in the game; they have only had local simulated tests and checks against historical logs. What is still to be tested is listed under the known limits. If the settings window misbehaves, `/fra test`, `/fra unlock`, `/fra log` and `/fra collect` still work.
- The Bosses page has two columns that scroll on their own: the encounter buttons on the left, the mechanism switches of the selected encounter on the right. Selecting an encounter scrolls only the right column back to the top. When the settings window opens, the encounter being fought is selected when it is a listed one, otherwise the one selected last time stays (also when a shared or hidden encounter is being fought), and it is brought into view in the left column if it was not fully visible.
- A line under "My role" on the Overview page says which role is in effect and where it comes from (set manually, or the group role). With "Automatic" and no group role found, the line says that alerts are not filtered by role, and that the other tank's debuff sound and icons are registered only when the role is Tank, so choose Tank manually if needed. The line follows the group and role changes. It only reads the role and writes no recording row.
- Central large text shows at most three lines, ordered by severity (highest first), and a newer message of the same severity goes above. When all three lines are taken a new message is always shown, and the message pushed out is the one with the lowest severity among those on screen, the oldest of them on a tie; so with three high severity messages on screen, a new low severity message still pushes out the oldest of them. A new message for the same mechanism updates its own line instead of taking another. Each message expires 3.5 seconds after its latest update; before that it can disappear early because a newer message of the same mechanism updated it, because it was pushed out when all three lines were taken, or because the screen was cleared (for example when the fight ends). The large text of `/fra test` has no mechanism and is not updated.
- "Reset everything" asks for confirmation first and resets only after it is accepted. When the client cannot show the confirmation, nothing is reset and one line in the chat window says so. Saved fight recordings are kept.
- On the settings window, clicking the text of a check box works like clicking the box.
- None of these five 1.4.0 changes has been tested in the game; they have only had local simulated tests. What is still to be tested is listed under the known limits.
- Emphasized bars that do not fit go back to the normal group. At most 3 bars are emphasized, ranked by severity (highest first) and then by time left; the rest are no longer hidden outright: they join the normal group and are sorted with its bars by time. The normal group still shows at most 8 bars, and beyond 8 the latest ones are not shown. No timetable data changed.
- Timers come back when alerts are turned on during a fight. With alerts off, the timeline state (timetable alerts, signal calibration, shape recognition) is still kept, only nothing is shown or played. When alerts are turned on in a fight, bars that are due and whose range has not ended are shown again with their original range. Large text and sounds that are past are not repeated. The boss cast display and the 30 second bar from shape recognition are not brought back and appear at the next cast or recognition. A fight started in collect-only mode now also records `rule` and `shadow` rows.
- Position toolbar. After unlocking, a toolbar at the top of the screen has "Done", "Cancel" and "Reset positions". Unlocking from the settings window hides the window, and "Done" returns to the Appearance page. "Cancel" restores the positions from before the unlock. "Reset positions" resets only the position and scale of each area. Positions lock when a fight starts and the settings window does not reopen.
- Voice audition with a choice of voice key. The Sounds page has a selector and a "Play" button. The result line says whether the client accepted the play request and whether the built-in sound was requested instead. It describes the request only and cannot tell whether anything was heard.
- Briefing card: shown automatically after a clear wipe, with three lines for your role. It stays until you click it or the next pull starts; nothing is shown at the pull. A kill, an unreadable result and an encounter without a script show nothing. All 13 Hyjal Summit encounters and the five Barrow Deeps encounters with data (3483, 3484, 3486, 3489, 3491) have one. `/fra brief` and the "Show briefing card" button on the Bosses page open it at any time, in combat too. The "Show the briefing card after a wipe" box on the Bosses page turns the automatic display off.
- Expected bars: abilities that follow the pull clock get a bar marked "Expected", some with a short action line for your role. Times come from a local combat log and public kill logs, fitted on the pull clock since 1.3.4 (the five Barrow Deeps encounters with data follow the same rules since 1.3.5): a repeating cycle where the data supports one, a list of fixed opening moments otherwise, no bar for the rest. They can differ from the actual cast. Mechanisms with a voice key play that voice pack clip at the start of their window (shown in brackets in the status list; only for the roles the mechanism applies to; a request less than 2.0 seconds after the previous one with a priority not higher than the previous one is not played; see "Voice priority" above).
- Raid boss cast display: name, icon, duration and target of boss casts where the game provides them, whether or not the boss is targeted. No sound. One cast at a time; see the limits in the status list above.
- Two voice tiers. A prediction with a range of 3.0 seconds or less plays its normal clip. A wider range plays a "get ready" clip instead: "interruptsoon" for interrupts, "scattersoon" for scatter, "swapsoon" for the Anara tank swap prediction. "defensive" and "attacktotem" have no such clip, so a wide range plays the built-in sound. The large text shows the action line of the mechanism for your role first, and reads "Prepare a defensive" or "Totem incoming" only when there is none. A live confirmation has no range and plays the normal clip. The meaning of the new clips is taken from the file names and has not been heard; pick the clip and use "Play" on the Sounds page to check them.
- Voice priority. A voice request less than 2.0 seconds after the previous one, with a priority not higher than the previous one, is not played. Priority is decided by class first (exact timing: interrupt, defensive, totem, switch; above movement; above announcement), then by severity. A failed request does not occupy the gap.
- Large text fallback. When the voice is skipped by the gap, refused by the client, missing from the pack, no voice pack is available, or a wide range has no sentence, and the large text was not shown, the large text with an action is added once. It is not added when the player turned the timer voice off or chose "Not used" for the voice pack, when the mechanism has no voice key, or when the player switched that mechanism's large text off.
- The dungeon target cast sound has two choices left, "Built-in sound" and "None". The old "Voice: interrupt" value becomes the built-in sound, and the three dungeon trial items (alerts by spell ID, cast display, debuff sounds) are switched off once when a profile from 1.3.5 or earlier is upgraded; a 1.3.6 profile keeps its values in this version.
- Each mechanism row on the Bosses page has a grey line that states how far the alerts reach: opening only N times, opening N times and then repeating on the cycle, repeats, when recognised, or after another mechanism. A mechanism that repeats on the cycle also shows the time its expected alerts end. Dungeon spell entries read "When recognised by spell ID". Amethrax Crystal Breaker has the opening 2 only and nothing after them.
- Sounds for chosen debuffs on you, played by the game. With an installed DBM voice pack (VV, Rurutia or VEM) that has the matching clip, the clip plays; otherwise the built-in sound plays. The Sounds page can turn this off and shows how many entries use a clip.
- Soul Tether recognition (Kathris the Haunted): the cast is recognised from the order and spacing of its events (a yell shortly after the cast start, a channel 3 seconds later). It shows the large text "The souls are about to appear" and a 30 second bar and plays the "ghostsoon" clip. The Shattered Souls are expected 4.7 to 5.4 seconds after the match; then the large text "Switch to the Shattered Souls" and the "killspirit" clip follow. The shape evidence comes from six local sessions with 11 Soul Tethers only. The offset comes from public records (the souls appear 8.0 to 8.1 seconds after the cast starts); the local logs do not check the moment they appear. All untested in real raids. The trial item on the Records and trials page turns the recognition off; turning it off after a match cancels the Shattered Souls prompt that has not come due yet.
- Tank swap sounds: when your role is tank and another tank is in the group, the game plays a sound when a chosen debuff lands on that tank. Registered only in that case, and only when the raid has tank roles or main-tank marks. For 1270650 and 1269603 the "tauntboss" clip plays when the voice pack has it; the others use the built-in sound. In Amethrax (Barrow Deeps) Jagged Wounds (1303673) uses the built-in sound, and only when the other tank newly gains the debuff, not when its stacks increase, so not every Crystal Breaker hit has an alert. Untested in real raids.
- Debuff icon bars: icons of the debuffs on you and, when your role is tank, on the other tank, with stack counts and remaining time. The game draws them. Raids only. Untested in real raids.
- Onyxia (Onyxia's Lair, encounter 1084): a briefing card with three lines per role, shown after a wipe and available from the Bosses page. A sound for Bellowing Roar (22686) on you: the game plays it when you gain the debuff, with the "fearyou" clip registered first when debuff voice is on and the selected voice pack and that clip are on the addon's checked list (DBM-VPVV, DBM-VPRurutia, DBM-VPVEM); in every other case, including a pack outside that list or a failed registration, the built-in sound is used (what is actually heard is unverified); it can be switched off on the Sounds page. No expected bars and no Deep Breath alert, because her phases depend on her health and the addon cannot read it. The boss cast display and the debuff icon bars work on this map as before. The encounter list on the Bosses page now has four groups: Hyjal Summit, The Barrow Deeps, Onyxia's Lair and five-man candidate spells.
- Encounter recorder, now with the inputs of the alerts that follow a timetable: see "Recorder" below.
- The default timer bar width changed from 220 to 280 in 1.3.4 (not a change in this version). A saved width of exactly 220 was migrated to 280 then; other widths stayed.

General Drakkisath and The Beast in Upper Blackrock Spire have been tested in one fight each. All raid alerts in this version are untested in real raids. The list above shows what each encounter has.

Large text (1.4.0): the `out|...|text|show` and `text|fallback` rows mean the text was requested for display. The recording does not show how long a text stayed on screen, nor when it was updated by a newer message of the same mechanism, pushed out by a newer message or cleared.

Recorder (1.3.8): a fight started in collect-only mode also records `rule` rows (suppressed, resync, pattern, resumed) and `shadow` rows. A fight that stays in collect-only mode to the end still has no `out` rows; one where alerts are turned on part-way has `out` rows from that moment. When alerts are turned off, the `out` rows of the immediate clean-up come after the `cfg` row that turned them off, and no new `out` row follows until alerts are turned on again. The `enabled` field in the session header is still the value at the pull; changes during the fight are `cfg` rows.

Recorder: each encounter writes one session. Alerts that follow a timetable (clock: cycles, lists, follow-ups) now have their settings and the result of every sound request recorded; a complete, untruncated session can be used for offline replay research, while edge cases of live scheduling (a setting change, a cancel and a timer firing at the same moment) and the part of a timetable voided by shape recognition or signal calibration are judged per session. Signal calibration and shape recognition keep their existing raw cast and yell rows and nothing is added; whether they can be replayed is judged per session. The boss cast display (raidcast, anon) and five-man recognition by spell ID cannot be replayed and nothing is added for them. This version has no offline check tool. Use the complete saved-variables file for offline work. The text shown by `/fra log` keeps the old header and rows; when a session has `xrows`, a separator line `--- xrows ---`, one capture status line and all `xrows` are appended at the end, and a session without `xrows` exports as before.
New in the session header: schema (2), lead, voice, voicePack (the pack actually in use, false when none), timerVoice, channel, castText, castSound, mechSet (the mechanism switches set explicitly for this encounter, false included) and trial.pattern. New rows: `cfg|item|value` when a setting changes during an encounter (written before the rows the change causes; `cfg|role` means the effective role changed and the engine read it; `cfg|voice` has the pack in use after the change as its second column; `cfg|reset` is reset to defaults, followed by the resulting voice row; `collect=1` has the same effect on the output as `enabled=0`, and the two are not independent states); `snd|mechanism|round|basis|voice key|result|reason|attempts` after the matching out row for each timetable sound request, where the last column is the voice attempt (none, ok, refused, missing) and the built-in attempt (none, ok, failed), `ok` means the client accepted the play request, `refused` means the call raised or acceptance could not be confirmed, and neither says whether the player heard anything; `EMOTE|text readable|name readable` for a boss emote, holding only 1 or 0, never the text or the name. The ordinary `rows` array holds at most 6000 rows; after that nothing more is written and the time of the cut is marked.

Research capture (1.5.1): when it is on, the data of raid boss fights is written to a separate array `xrows` and does not use the rows of `rows`. Each row starts with the seconds since the pull, the row type, a sequence number inside the encounter and the number of rows `rows` held at that moment. `grp` holds the member numbers of one segment of one frame: the members whose health changed, and for each damage type the members hurt. A frame is kept, with all its segments, when it has at least one damage event or at least 3 different members with a health change. `np+` holds the unit token, hostile flag, level, classification and combat flag of a nameplate that appeared, and `np-` the unit token of one that was removed. `tgt` and `foc` hold, for a changed target or focus, whether the unit exists, whether it is hostile, its level and its classification. `roster` holds the group size at a roster update; after a roster update the same member number may belong to a different member. Members are told apart by a number that holds only inside one encounter, and no name is read. The sequence number of a `grp` row is taken from the first event of its segment, and some rows are written later than they happened, so the sequence number decides the order of arrival. At most 6000 `grp` rows and at most 1500 other rows are kept per encounter, counted separately. When the rest of the `grp` limit cannot hold all segments of a frame, the whole frame is dropped and no more `grp` is written in that encounter. The status, the cut times and the counters are in the `xcap` table of the session header. Turning research capture off during a fight stops it for that fight; turning it on again takes effect from the next boss fight. The switch writes no `cfg` row. Only the 40 newest sessions are kept, and only the 30 newest sessions that have `xrows` keep them; older sessions lose only `xrows`, and their ordinary rows and capture status stay. When a session has `xrows`, the text shown by `/fra log` adds a line `--- xrows ---`, one status line and all `xrows` at the end; a session without them exports as before.

Known limits: The Haunt prompt and the eight new debuff sounds of 1.6.3 have not been tested in the game. The cast recognition of Haunt and Soul Tether does not read the spell ID. When the client drops or delays a cast start event a Haunt can be missed, and when another boss-level unit in the same fight starts a channel it can be recognised wrongly. In a replay of the real events of 6 fights kept by the local recorder on 12 December 2026, all 17 Haunts were recognised, all 11 Soul Tethers re-planned the next Haunt and nothing was recognised wrongly. The expected ranges come from the same local logs and 14 public combat logs and have not been checked against independent samples. The spell IDs of the eight debuffs come from the debuff pages of public combat logs; Fel Fire is also in local combat logs. Whether the sounds play when the debuffs land is still to be tested. Missed, wrong and repeated alerts: when an ability is not recognised and its expected times were never taken over by recognition, the times planned at the pull are shown as before. Once recognition has taken them over, a later event that is missed does not always bring the original schedule back. When an ability is recognised wrongly, a wrong prompt may be shown or the later expected times may be planned at the wrong moment. The channel calibration of Bandalar and Ancient of Decay does not read the spell ID. When a hostile boss-level unit starts a channel between 5 seconds before the expected range and 2 seconds after it, it is taken as Force of Nature (Bandalar) or Putrefaction (Ancient of Decay) and the expected times are planned again; large text is usually shown at once and the sound plays if it is on. A channel within 20 seconds after the expected range of the previous round, and outside that time span of the next round, only plans the expected times again, without an alert. A channel at any other moment is only recorded. After one channel has been handled, further channels within 20 seconds are not handled. A channel of another ability inside the time span can give a wrong alert, and when the expected alert was already shown and a channel that meets the conditions for an alert arrives afterwards, the same round may be alerted a second time. Each of these can be turned off on the Records and trials page. Wrong and missed recognitions in Upper Blackrock Spire: in General Drakkisath and The Beast the cast rules do not tell who is casting. A cast start of an add, a hostile pet or a controlled hostile unit is taken as the ability of the boss and uses up the 5 seconds in which nothing is recognised again, so a real cast of the boss right after it may show no Flamestrike prompt or may not re-plan Fireball. The damage rules do not tell where damage comes from. In General Drakkisath any nature damage on a group member is taken as Thunderclap. In The Beast two unrelated fire hits on two members at the same moment are taken as Flamebreak, and a Flamebreak that hits only 1 member is not recognised (2 of 11 casts in the combat logs). How five-man bosses report their level is not confirmed, so the addon records the level of a unit and does not use it to decide whether the unit is a boss. In the two fights tested, cast events and damage events of group members arrived, hostility and level of units were readable and the recorded cast times agreed with the combat log. Still to be checked: whether the longer switch labels fit in the settings window, and the timing of the prompts and wrong recognitions over more fights. None of the raid rules of the two 1.6.0 recognition trials has been tested in the game. The replay check used 8 fights from local combat logs, 70 public kill records and 1 fight saved by the recorder; assuming every event the rules need arrives, no ability was named wrongly. A replay cannot show that the addon receives those events in the game. Still to be tested: whether the cast and channel events of the Barrow Deeps bosses arrive, whether Frigid Squall arrives as a channel event, whether damage events of group members arrive and their damage type is readable, the timing of the prompts and the effect on frame rate. Time offsets and misses of recognition: when the boss cannot be seen at the moment Frigid Squall starts and its event arrives only during the channel, the first start that is used can be up to about 10 seconds late, and the expected times after it are late by the same amount. When only the event repeated during a Chain Lightning cast of Elder Tangleclaw arrives, the start can be up to 3 seconds late, and so is the bar of the next Chain Lightning. When the client splits the damage of one Merciless Flood over two neighbouring frames, each frame may hold fewer than 6 hurt members; the flood is then not recognised and the earlier expected times stay. Another frost damage source in that fight hurts up to 5 members at the same moment, 1 below the threshold. When the signal that Gharalis the Abyssal has left does not arrive, Rotting Spit is still planned while the boss is away, and those expected times pass with no cast. The replay of public records has no such signal: 20 of 55 expected ranges that ran out had no cast in them. In the 1 recorder session, which has the signal, none did. Neither of the two 1.5.1 changes has been tested in the game either. Still to be tested: how accurate the Tracker Stillwind continuation is (the longest public sample is 267 seconds, and the part past the sample is extrapolated from the cycle); whether each event type arrives in a raid, whether the events of your own `raidN` token arrive and whether their fields are readable; the real grouping of events into frames and their order; how the settings page and the export window behave with a very large number of rows; and the effect on frame rate (the accumulated time alone cannot show there is none). None of the five 1.5.0 changes has been tested in the game; they have only had local simulated tests and checks against historical logs. Still to be tested: how the self-drawn sliders, drop-down menus, input boxes and scroll bars behave in the Forever client; how text wraps and is cut off with the real Chinese and English fonts; and what `GetAuraDataByIndex` returns for hostile targets in a raid, which is what the target debuff probe collects (an error in the probe itself only adds one `probe|taura|fail` row). Likewise, none of the five 1.4.0 changes has been tested in the game. Still to be tested: the size, clipping, scroll bar position and mouse wheel behaviour of the two columns in the real client, where the left column sits when the window opens, whether long encounter names are cut off, how the confirmation window looks, the click area of check box text, how large text looks when many alerts come together, and what the role line shows in a real group. The two voice tiers, the clip meanings, the priority and large text fallback, the Shattered Souls countdown, the dungeon cast sound after the upgrade and the briefing card after a wipe are all untested. The briefing card does not appear by itself in combat. Alerts are still not restored after a reload in combat. The channel calibration of Bandalar and Ancient of Decay is on by default from 1.6.2 on and untested in raids. Amethrax Crystal Breaker has only the opening 2 alerts because the third moment floats by more than 12 seconds. The addon cannot tell whether a dungeon cast can be interrupted and plays only a notification sound.

Settings: `/fra` opens a dark, flat window with a navigation list of five pages (Overview, Bosses, Appearance, Sounds, Records and trials). The Overview page has three status cards (alerts, role in effect, voice pack), shows the role in effect under "My role" and asks for confirmation before "Reset everything". The Bosses page has a search box and two columns that scroll on their own, and each ability row has a "Play" button. Scales, bar width and the timing values are sliders; font, texture and "Timer bar style" are drop-down menus. The Sounds page has a "Voice clip audition" section. The Records and trials page has the switches for the target debuff probe and the research capture. On the Appearance page the six display areas (central alerts, timer bars, boss cast, briefing card, your debuffs, other tank's debuffs) can be unlocked, dragged, scaled, centred and reset. Unlocking shows a position toolbar (Done, Cancel, Reset positions) and hides the settings window until you finish; the window and the unlocked state are never shown together. The boss cast area is separate from 1.3.0 on. Emphasized bars sit above the timer bars by default and can be shown separately. Positions lock when an encounter starts. The two debuff icon bars (yours and the other tank's) are drawn by the game; the addon cannot alert at a stack count. They can be switched off in the "Debuff icons" section of the Appearance page and moved like the other areas. Raids only, untested in real raids.

Collect-only mode: type `/fra collect` to hide every alert and keep recording, `/fra collect off` to restore. When restored in the middle of a fight, bars that are due and still running come back; large text and sounds that are past do not. After the raid, `/reload` or log out normally, then send `WTF\Account\<account>\SavedVariables\ForeverRaidAlerts.lua` to the raid leader.

Install with WowUp (Forever, "Install from URL", this repository) or unzip the release file into `Interface\AddOns`. The addon has no dependencies. Settings from 0.6.x are not migrated.

## 许可 License

保留所有权利，见 LICENSE。All rights reserved, see LICENSE.

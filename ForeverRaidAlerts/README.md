# 永恒团本警报

0.6.11：现在即使读不到施法目标，游戏也可在本人实际中招后按减益编号播放提醒。需要及时应对的效果默认开启，同名变体、全团效果与应对尚不明确的减益可单独开启。位置在对应首领的「个人提醒」，每项可试听。

0.6.10：腐朽古树的真菌感染新增本人语音。中病先去指定位置，到位后再请求驱散。迷时军团的邪火引燃、山脉诅咒和荒野之王的野性之灵凝视也新增本人提醒，四项默认开启。可在各首领的个人提醒中分别试听或关闭。

0.6.9：三个团本统一使用「预计」计时条。有连续多轮实战记录的技能可在缺失施法事件时显示后续倒数，预计时间临近或到点都不播音、不点名。班达拉尔按约 60.7 秒的周期显示下一轮；确认自然之力后重新校时。阶段、施法条、打断和个人点名仍须有相应的实战信号。

0.6.8：黑龙战中，收到正文受保护的怪物表情时，默认提示留意吐息路线。可在奥妮克希亚设置里单独关闭。只有确认深呼吸才显示深呼吸读条。战后输入 `/fra status 1084` 可分别查看喊话、表情、预警和确认次数。海加尔山新增四项本人减益提醒，按实际施法或阶段变化更新部分技能计时条。

0.6.7：奥妮克希亚深呼吸可由已核实的系统表情或真实读条触发；同一次只提示一次。起飞时停止地面条，确认地面火息或扫尾后，按对应地面阶段的记录范围重开下一根。看不到可识别施法时，条不会自己循环。`/fra status 1084` 可查看深呼吸首报来自表情还是读条、地面技能确认次数，以及系统喊话／表情是否收到。

0.6.6：黑龙和海加尔山 13 场首领也会记录施法诊断。打完输入 `/fra status` 看最近一场；`/fra status list` 列出已记录的首领，`/fra status 1084` 单查奥妮克希亚。每个首领保留最近一次识别到的战斗。原始事件次数可能含重复送达，个人减益的触发与施法事件分别处理。

0.6.5：水晶巨人战后输入 `/fra status`。最近识别到的一场会单独保留，列出施法事件送达次数、能否确认首领和姓名板、技能编号是否可读，以及 DBM 实际返回的计时条数量。来源无法核实时会单列；同一次施法可能经多个单位入口送达。DBM 创建了条但屏幕上没看到时，脱战输入 `/fra bar` 检查显示位置。

0.6.4：班达拉、加拉利斯首领页新增「记录三人点名观测（仅团长）」，默认开启，从下一次识别到该首领战起生效。只在团长本机保存公开可见的点名和图标读数，不发聊天、不写队友标记。输入 /fra targets 查看最近 12 次观测；/fra targets 1 查最近一场明细，2 查上一场。观测组按首次见到减益的 1.5 秒窗口归组，不能代替真正的施法波次。问号表示无法确认，0 表示读到未标记。每场最多保存 64 项公开减益。

要核对团长端是否漏人，开打前启用游戏战斗日志（/combatlog），正常退出或脱战 /reload 保存变量。对照同一场战斗的减益施加和移除记录；没有记录、超出范围或不可读时不能判为无人中招。

0.6.3：脱战后若客户端仍限制个人点名声音注册，插件会等待并重试。只补当前副本、当前设置允许的提醒。天降怒火、恶臭瘴气等在中招者自己的客户端发声；这几项不会给队友设置头顶图标。团长的纠爪长老图腾标记仍在长老设置中开关。

0.6.2：在纠爪长老设置点击「长老历场标记记录」，或输入 /fra marks，在聊天框查看最近 12 次识别到的长老战和每波标记结果。时间为本机时间；开关、团长身份和标记确认取自记录当时。没有记录到波次不能证明没有召唤。更新前的战斗无法补录。

海加尔开战编号暂不可读时，使用本地图可确认的首领单位补识别；荆棘议会与班达拉有共用 NPC，仍需明确的遭遇编号。迟到识别不补播开场条。加拉利斯完成腐烂喷吐后重新估计下次开始读条的时间。本人中恶臭瘴气时远离人群、入水清除；语音使用所选 DBM 包的水池提示，缺少该录音时沿用 DBM 警报音。

依赖 DBM Core。在 WowUp 选择 Forever，通过「从 URL 安装」输入本仓库地址。每名队员各自安装，无需同步配置。

输入 `/fra` 打开独立窗口，左侧按团本选择首领，也可以搜索。有计时依据的技能可以分别设置条和警报；脱战点击「试听」会播放该机制的声音。猎人也能试听坦克减伤。纯文字的点名通报没有试听按钮。窗口支持拖动，关闭后保留位置和选择。

布局默认开启。脱战输入 `/fra`，点右上角「调整提示布局」。拖动「行动提示」或「后续提示」，点击框内的 + 或 - 调大小。点「预览深呼吸」可以看一遍吐息和地面火焰的显示位置；点「完成」锁定。取消「使用自定义提示位置」可切回 DBM 显示，「恢复默认布局」只重置布局。常规倒计时的位置继续在 DBM 里调。

双蜘蛛被追、水图腾困住本人、悲伤之井本人点名的个人语音默认开启。被追者避开蛛网，水泡里的人报位求援，井的点名者离开人群。原有个人开关会保留。整场开关和 DBM 静音设置继续生效。语音由玩家选择的 DBM 语音包提供。

熊怪长老默认按火、风、水、土集火。团长可启用按波标记。两根用骷髅和叉号，四根依次用骷髅、叉号、三角、方块。图腾死亡后保留其他标记。请预留这四个图标，视野外的占用无法检查。客户端不给出召唤信号时，团长可在新一波出现时输入 `/fra totems 2` 或 `/fra totems 4` 确认根数；单位仍需能被识别。

0.3.0 按副本、遭遇、法术和施法者 NPC 编号匹配战斗事件。开怪或确认转阶段可启动第一根预估条。打断技在确认当前目标或焦点的真实读条时提示；用于推算下一次打断窗口时还需要能关联到同一次读条的施法成功或中断事件。出现时点不稳定、客户端未提供可信信号、或目标受保护时，部分后续条会缺席。设置页只列机制、计时条和警报开关，不列开怪秒数。

长老图腾复苏重建图腾计时；水晶巨人的调谐及排放分别管理拳和脉冲。猎手切换武器、荒野之王变形时只重排相关技能。双蜘蛛追踪、长老水泡和悲伤之井点名的音效只绑定玩家本人；单目标通报通过客户端的施法目标显示接口。计时推算不会决定谁被点名。黑龙在 r837 的 Forever 模块下也有专用提醒。空中深呼吸从实际读条开始提醒，地面吐息单独处理。19 场有机制规则，深穴最后三场仍待可验证资料。真实游戏的事件可见性、声音和图标尚待实测。

雪人投雪球时，能核实投掷读条且客户端提供施法目标时才通报名字，点名者横移。碎晶重拳和恐怖穿刺的减伤警报只给坦克职责；污染驱毒提示只给已学会相应驱毒技能的玩家。玩家在 DBM 的「倒数和语音包」选择语音包；没有可用的对应录音时使用自己的 DBM 警报音，静音设置仍然有效。试听验证声音，实战目标识别还需要团内验证。

雪人牵引时逆向移动，随后远离猛击范围。黑龙深呼吸后，确认地面起火才显示第二条提示。腐朽古树引导腐化时远离蘑菇。风图腾的引导提醒沿用该技能开关和团队集火顺序。读条上的动作文字及图标沿用 DBM 的显示设置。

登录时若官方团本包已启用，会弹出「团本警报冲突」。点「打开插件列表」可在游戏里处理。r840 的深穴和海加尔由「团队副本（无限）」负责，黑龙由「团队副本（经典旧世）」负责。使用官方 r840 时，停用「团队副本（无限）」后重载，由本插件负责深穴和海加尔。保留「团队副本（经典旧世）」，在 /dbm 的奥妮克希亚首领页取消「开启」，本插件在黑龙模块加载并确认已关闭后接管这一场。DBM-Core、状态条、语音包、「地下城（经典旧世）」和「地下城（无限）」均可继续启用。进本仅提示与当前地图相关的包，战斗中延后显示。旧版单团本包仍按旧地图清单处理。

布局编辑快捷命令：`/fra layout`。

0.5.0 的首领设置会标明「技能预估条」「狂暴预估条」「施法读条」或「引导读条」。没有预测依据的瞬发技能只显示警报选项。升级后保留已手动设置的有效开关，未调整的技能使用新默认；需要重新采用建议值时点「恢复本场默认」。

0.6.0 首领页按个人、职责、团队分组。天降怒火、恶臭瘴气和灵魂撕裂默认给本人播音。哀伤重击的预估条给坦克和治疗，灵魂束缚的出怪预估和实际转火提醒给输出。女妖阶段确认首领离场时停止其旧条。

图腾由勾选「自动标记可识别的图腾」的团长负责。战斗中勾选后从下一次可确认的召唤开始监听。技能编号受保护时，可在确认波次后使用 `/fra totems 2` 或 `/fra totems 4`。设置页会区分已发送和已确认的标记。

脱战输入 `/fra bar`，或点「计时条测试（8 秒）」，可以检查 DBM 是否创建了测试条。`/fra status` 或「战斗状态」显示最近一场的地图、首领、接管情况、计时条申请／创建次数和已确认的时间轴事件数。DBM 返回条对象不代表屏幕上一定看得见。错过开战且无法确认开场时间时，插件只根据后续已核实的战斗信号工作。

## Forever Raid Alerts 0.6.11

A personal alert can now sound when a supported harmful effect actually lands on you, even if the cast's target was hidden from the client. Effects that call for a direct response are enabled by default, while less clear or raid-wide debuffs offer optional personal tones in the encounter settings.

This version adds personal alerts for Mycosis, Fel Kindling, Curse of the Mountain and Wild Spirit Fixate. Each alert has its own option and can be turned on or off separately. Alerts play the voice from the existing DBM voice pack and use the configured warning sound when that voice is not available.

Ancient of Decay: an affected player moves to the assigned spot and requests a dispel. Healers dispel only after the target is at that spot. A mushroom appears when the effect is removed.

Silent Estimated bars for supported skills now continue through verified rounds or phases, even when cast events are missing. Bandalar estimates each round from the pull, and a real Force of Nature cast recalibrates the timing. An estimate that expires never triggers audio or personal instructions. This version has not been validated in a live encounter. Lunar Mark and Umbral Mark alerts use native player audio. Signals that the game hides or that cannot be verified may remain silent.

The addon recognizes public boss emotes, actual cast information and confirmed spell events. If all usable signals are hidden, the next bar may not appear.

`/fra status list` lists each boss with a saved record. `/fra status 1084` shows the last identified pull for Onyxia. Diagnostics cover Onyxia and all 13 Hyjal encounters, in addition to Amethrax.

`/fra status` shows the latest encounter summary. Counts are event deliveries, not unique casts. Boss source, spell ID availability and timer creation are shown separately for supported encounters. A created timer does not confirm a visible bar. If no bar appeared, run `/fra bar` outside combat.

`/fra status` shows the recorded encounter and instance IDs and how many DBM bars were requested and created. `/fra bar` starts an 8-second test timer outside combat.

Some instant spells have a predictive timing model, so they still show a forecast bar. For some spells, the model covers only the first cast or a phase transition. Existing explicit on/off settings are kept where supported. Bars and warnings are set separately.

**Alert Layout.** Open `/fra` and choose **Edit Layout** outside combat. Drag each box to move it. Use + and - to change its size. **Preview Sequence** shows Deep Breath and Heated Ground. **Done** locks the layout. Clear **Use custom positions** for the DBM display. **Restore Default Layout** returns both alerts to their default positions and sizes.

Starting with r840, Raids (Forever) covers Barrow Deeps and Hyjal. Raids (Vanilla) covers Onyxia. For r840, disable Raids (Forever) to use this addon in Barrow Deeps and Hyjal. In /dbm, disable only the Onyxia mod. Raids (Vanilla) and both dungeon packs can stay enabled. Keep DBM-Core and your voice packs enabled.

Version 0.3.1 for WoW Forever adds alerts for Squall, Smash, Deep Breath, Heated Ground, Putrefaction and the wind totem channel. Each alert gives one short action and leaves kill order to the group.

Deep Breath has no fixed cooldown timer. The addon warns when the cast begins. Deep Breath and ground Flame Breath are separate warnings.

### Settings

Type `/fra` to open the independent, draggable settings window. The native AddOns settings category also opens it. Search for raids or bosses in the left list. The right pane separates timer bars and warnings, with sound-only auditions.

### Encounters

- **Spider:** Personal Fixate alerts are on by default. Existing explicit on/off settings are kept where supported. Alerts use the selected DBM voice pack. Native raid behaviour awaits field testing.
- **Elder:** Default order is Fire, Wind, Water, Earth. Each summon wave is marked once. Two totems receive Skull and Cross. Four receive Skull, Cross, Triangle and Square. Surviving totems keep their marks. Reserve these icons; icons on units out of sight cannot be checked. If the cast is hidden, the raid leader can confirm a new wave with `/fra totems 2` or `/fra totems 4`.
- **Well of Sorrow:** The Well of Sorrow now shows a four-minute enrage bar, which is visual only.

The settings panel contains only timer and alert switches. Observed cast IDs and caster NPC IDs resync the next DBM timers. Some spells occur once per encounter, and a phase change cancels or resets only the skills that belong to that phase. Personal Fixate, Crushing Waters and Power Overwhelming audio alerts are on by default. A player caught in Crushing Waters should call for help; marked Well players should spread. Listen works outside combat regardless of role. It uses the selected DBM voice pack or the configured default warning sound. Protected spell-target notices are text only. Snowball targets should sidestep; they are announced only when the client exposes the cast target. Personal alerts use the native player aura, target alerts use the display the client supports, interrupt alerts fire only for casts by an identified target or focus, and totem marks stay fixed for each wave. This addon does not claim parity with retail DBM and has not been verified in game testing.

### Installation

In WowUp, choose Install from URL, enter `github.com/ufolyx-niper/ForeverRaidAlerts` and select Forever.


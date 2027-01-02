# Forever Raid Alerts

[简体中文](#简体中文) · [繁體中文](#繁體中文) · [English](#english) · [下载 / 下載 / Download](https://github.com/ufolyx-niper/ForeverRaidAlerts/releases/latest)

## 简体中文

海加尔山的加拉里斯战斗结束时不再提示穿透哀嚎，复活计时保留。敏德雷尔的精灵之火改用提示音和“即将减甲”提醒坦克，本人中招语音不变。老暮暗潜伏者的祈求迷雾会向坦克和输出显示“恐魔将至”。腐朽古树开场可能出现的第二次真菌感染提前预告，避免漏掉腐化后的第一次提醒。部分战斗在腐化前只有一次感染。

静风的第四个冰冻箭预计窗口延长。识别到较晚的起手时只补文字，避免盖住换坦语音。冰冻箭和宁静的较宽预计窗口开始后，计时条分别显示“留意落点”和“随时备断”。

深穴的翁布里诺斯在识别到塌方起手时预警眩晕。增援的敌对姓名板出现并确认参战后，每种怪物每场至多显示一次名称。军团印记和爆炸谢幕的团队预警改为“准备炸弹”。确认索尼娅本体吸收成功后，输出可看到预计 10 秒的易伤计时环。上述改动经过离线测试，实际提前量和显示效果仍待实战验证。

深穴翁布里诺斯的混沌标记从你身上消失时，新增“快躲开”语音，提醒躲避地狱火。原有中招提醒和末日印记不变。可在“本人减益声音”单独试听或关闭“本人移除”一项。原先关闭混沌标记者升级后沿用静音。移除可能来自驱散、到期或死亡，不能凭声音判断已安全。

加拉里斯首次退场后，复活后的技能条在预计复活前约10秒才出现。若设置的提前量更短，按较短时间显示。出现相符的回场信号时，复活条可提前结束，保留原提醒。荒野之王的野性形态可凭可靠读条提前确认。尼苏斯重复起手能对应同一次入梦时，可按施法成功时间校准苏醒。阿拉罗的早期喊话配合新姓名板可显示晶化和旋风预计条。迷时军团的邪能薪火和歌木的开门可核对同次读条的公开编号。这些判断无需读取血量，沿用施法识别试用开关，仍可能误判或漏报。开启研究采集后，20人海山和10人深穴已识别的首领战会在本机记录客户端语言和首领血量百分比是否可读，不保存具体血量，不影响提醒。

开启研究采集后，20人海加尔山和10人深穴已识别的首领战会在本机限量记录施法与交接、单位状态、本人死亡与返回、部分本人减益，以及可读取的队伍控制状态和层数。团员只记队伍位置。新记录不含姓名、聊天内容和具体血量，不上传。记录受限或截断时可能缺失，不能证明实际听见提醒或当时可以操作。可在“记录与试用功能”中关闭研究采集。本场关闭后，下次开战才会按设置恢复。正常登出或脱战重载后写入存档。提醒、语音和计时不变。海加尔山还会记录暮歌双板、喊话到达和既有血量检查的判定。

迷时军团的邪能薪火若与起手时可辨认的技能或施法者不符，插件不会按施法时长确认薪火或调整后续计时。单独收到不匹配的施法成功事件也不会触发薪火提醒。无法辨认技能时，预计时间仍可能有偏差。

海加尔山荆棘议会的宁静预报增加“准备打断”，以实际读条为准，不指定打断人员。深穴索尼娅的笼罩之影转阶段提示按职责显示动作，提醒留意陷阱不代表本人已中招。暗影弹幕预报提示躲落点和黑水。沿用“中央显示应对动作”和各技能的文字开关，空间不足时只显示技能名。没有新增提醒，语音和计时不变，实战效果待验证。荆棘议会的宁静预计条结束后，如果插件能将打断或引导结束与本轮施法对应，就会清除仍在显示的本轮准备打断文字。语音和后续计时不变。

深穴阿梅斯拉克斯的“不稳定的紫水晶”在原有预报轮次提前 2 秒显示大字、请求播放声音。计时条和预计时间窗不变。开启动作提示且空间足够时，技能名旁会显示“准备躲紫水晶”。战斗结束前可能多一次预报，实战效果待验证。

十人深穴的长者纠爪有一项图腾复苏试用判断。战斗开始 65 秒后，若 0.3 秒内出现四块已进战的敌对 60 级普通姓名板，且其中一个单位在首块出现后 0.4 至 3 秒内开始符合风图腾特征的引导，插件可提示复苏并更新下一次召唤图腾的预计条。若已提示复苏，同组风引导可只更新计时。第二波普通图腾后，三块新姓名板还需符合时间间隔并有同组风引导，才可能触发这项判断。沿用读条识别试用开关。转动镜头或技能编号不可读时仍可能误报或漏报。

悲伤之井的势不可挡语音优先于无情洪水预告。索尼娅第三次笼罩之影后，若未识别第一次暗影弹幕起手，第二次起手也可缩小复仇化身的预计范围。歌木战斗后段若读不到技能编号，插件可结合奥术宝珠、喊话和同一读条约五秒后成功的信号清除过期计时条。

深穴的部分中央提示可在技能名旁显示应对动作。例如，无情洪水按职责提示见读条再减伤或读条前抬满，奥术瀑流提示远离幻像。请在插件设置中开启“中央显示应对动作”和相应技能的文字提示。单独关闭语音不会关闭文字。空间不足时只显示技能名。

海加尔腐朽古树开启施法识别试用并识别到腐化引导后，该阶段少见的第五次真菌感染预计只显示计时条，即使手动打开声音也不弹预计大字或播放预计音。前四个时间窗不变。关闭计时条后看不到这一轮预计。确实出现第五次或第四次很晚时，可能只有计时条。本人疾病提醒和团队名单不变，实战效果待验证。

海加尔的班达拉尔第 7 轮狂野挥砍预计文字和坦克声音请求提前半秒，其他轮次和计时条不变。启用施法识别试用后，距追踪者静风 170 秒的原提醒至少还有 5 秒时，如果连续两次读到同一首领的公开血量高于 15% 且不超过 18%，坦克和治疗可提前收到狂怒准备文字和提示音。未送达的文字或声音保留原提醒时点，仍受开关和提示冲突影响。该血量区间能否在实战中读到尚待验证。

海加尔荒野之王的内置语音在普通变形前提示「注意形态」，确认野性形态后仍提示「转阶段」。第三方语音包沿用原口令。开启施法识别试用和语音后，迷时军团的小怪波次准备音遇到雪崩预计窗时，可等约 0.1 秒给雪崩让位。长者敏德雷尔的利爪德鲁伊准备音在晶化提示后，若有空档可稍等约半秒。冲突、过期或关闭后不补播。文字和计时条不改时间，实际播放仍受游戏限制，游戏内效果待实测。

海加尔荆棘议会中，只有同一首领连续两次飓风起手符合当前预计节奏，树人准备音又可能与宁静或飓风冲突，且前面有空档，插件会尝试提前约 4.5 秒播放。原计时条和文字时间不变。深渊者加拉里斯首次退场前，只有确认第二次沸腾尖啸，且按已观察到的间隔判断第三次预计过早，才撤下这一条。缺少证据时保留原预计，复活后的安排不变。长者敏德雷尔的晶化提示改为「易伤时爆发」。火焰易伤语音仍是预计，请确认目标出现易伤后再爆发。

海加尔的追踪者静风施放多重射击时，预计文字和声音比原窗口起点提前 2 秒，后续循环轮也适用。腐朽古树的腐化引导成功校时后，孢子爆炸通常在引导开始 3 秒后提示，比原来早 2.8 秒。未校时或提前提醒可能与已排定的口令冲突时，沿用原提示时点。两项计时条、职责和语音设置不变。实际播放仍受优先级和声音间隔限制。预计不能确认命中或安全位置，游戏内效果待实测。

海加尔团本中，确认宁静起手后，实况读条可替换已识别的普通施法条，宁静声音不变。团本姓名板消失时，若当前目标能确认同一次施法，就保留原读条。若当前目标无法确认，还可通过焦点接续。姓名板消失前须确认焦点与其为同一施法者，消失时焦点仍在进行同一次施法。接续时不重复显示大字或播放语音。深穴萨亚德的折磨中，两位首领同时施放激情新星或迷醉时，即使一块姓名板消失，只要仍能区分来源，就可以分别更新计时。暮歌转入双首领阶段有佐证时，撤下弹射、蓄力射击和双首领的旧预计。跃击计时基准不变，较早的首跳仍可能漏报。荒野之王本轮确认变形后，下次预告显示形态名。渡鸦提示准备防恐惧，雷霆蜥蜴提示坦克拉离人群、其他人分散。超过最后一个预计变形时段后，若仍能确认雷霆蜥蜴形态，可继续显示野蛮猛击的静默预计条。蜘蛛不提前喊打茧。证据不足时保留通用提示。沿用试用识别、文字、动作短句、语音和实况读条设置。

海加尔山卡斯里斯的尖啸预计只显示计时条。开启试用识别后，插件确认敌对首领开始施放尖啸、技能编号相符时，按原有文字和声音设置尝试提示一次技能名和打断口令。游戏限制或语音间隔可能影响实际播放。读不到编号时不喊打断，预计条和通用读条按原设置显示。灵魂束缚后的计时重排仍依赖试用识别。

海加尔山的缚梦者尼苏斯进入梦境后，翡翠闪电和凋零吐息会重新计时。新计时条替换旧条。如果入梦后首个时间窗与原来已预警的时间窗重叠，插件不会再报一次预计提醒。原窗口结束后，若新窗口仍有效，且能通过公开编号和首领来源确认技能起手，插件可按现有设置提示一次实际施法。读不到编号时保留新条。

迷时军团再次施放邪能薪火时，即使早于原定的第二轮时间，只要插件读到匹配的起手和成功编号，且施法来源与时长符合条件，就会撤下过时的预计条并提示本轮。读不到编号时，仍沿用原有时间和读条时长判断。设置不变。

**读条与重复提醒**　野性形态遇到无法配对的失败事件，会复核原读条。若仍能确认原起点，迟到的重复起手不会重置计时。宁静预计条撤下后，能确认的新施法仍可提醒，同一条的迟到消息不重播。一个敌方增益暂时查不到，不影响查询其他增益。歌木的奥术宝珠优先显示可信原条的剩余进度，确认时间停止或开门后会清掉过期预计，不补喊推进。

**团本提示**　同一目标的增益查询临时失败后会自动重试。宁静从焦点结束时，符合本轮条件就撤掉预计条，不代表确认了谁打断。腐朽古树同一轮孢子不重复喊。尼苏斯入梦读条约五秒并确认同次施法成功后，可以显示预计出梦圆环。歌木配对的第二颗宝珠仍在施法时，可显示剩余进度。荆棘姓名板只用于研究采集，不会触发救援指令。

**缺少技能编号时的提醒**　寒嚎的寒冷风暴和静风的呼嚎之风有可靠的引导或持续读条依据时，仍可显示圆环。~ 表示预计。风暴开始就向外跑，不要等倒数结束。荒野之王的形态和读条时序符合时，下一次野蛮猛击只显示预计条，不提前喊躲避。确认本次猛击时仍按原设置提醒。

在海加尔山、深穴和奥妮克希亚的巢穴首领战中，研究采集还会限量记录施法变化、能否打断、单位状态、特殊能量条和采样表外的技能编号。只保存可读信息，受限项标记为未知。可在「记录与试用功能」关闭研究采集。战后输入 `/reload` 再复制 `ForeverRaidAlerts.lua`。

海加尔山的旋风与棱彩苦痛优先采用能归属本次施法的明确信息。编号不可读且时序重叠时，保留预警，延后校时，可能显示预计范围。部分首领的等级不可读时，可依据已核实的施法者身份判断。研究采集单独标记未能配对的成功事件，不改变现有设置。

海加尔山的研究采集还会限量记录旋风候选读条前半秒内施法者是否有目标、双首领的姓名板变化，以及梦境计时恢复和闪电链续条的判断原因。只记录可读状态，不保存目标姓名，不据此确认技能或点名。可在「记录与试用功能」关闭研究采集。长时间开荒建议分段保存，每次脱战后输入 `/reload`，载入后将 `ForeverRaidAlerts.lua` 另存一份。

**声音与计时复盘**　开启研究采集后，团本摘要另存两组本地记录，每组每场最多 32 条。一组记录 FRA 的声音请求因间隔被跳过或发生优先级抢占，另一组记录首领计时对照。记录不能证明玩家实际听到了哪句话。两组数据都不改变现有计时和播报。

**首领计时与采集**　缚梦者尼苏斯的入梦预警照常显示。读条失败或被打断时，若能核对同一次施法和来源，闪电、吐息和苏醒会恢复仍有效的旧预计时间，已更新的计时不受影响，过期语音不补播。无法核对时保留原有预估。确认入梦完成至少 120 秒后，若只剩下一轮校准时间，漏读一次翡翠闪电或凋零吐息时可再显示一轮预计条。荒野之王保留首次闪电链提示。确认野性形态完成后，可依次预计第 2 至第 4 次闪电链。识别到实际闪电链成功后，只按这次成功校准下一条。带 ~ 的新增条只表示预计，沿用对应技能的计时条开关，不加大字或声音。

研究采集默认开启，在本机另存最近 40 场团本的施法摘要。可在设置里关闭，关闭后停止新增，已有摘要保留。不存玩家姓名或伤害数值，不上传。采样本身不会触发提示。

**机制语音**　四套内置语音沿用现有开关。狱火挥砍只报技能名。碾压荆棘按职责提醒打掉荆棘或抬满被困者，同一轮刚播过治疗预告时不重复喊话。本人被困提示由游戏单独播放，可能与团队提醒同时响起。目标和焦点的易伤提示只显示状态。

**海加尔山旋风**　选用内置人声并开启对应提醒后，识别到长者敏德雷尔的旋风时会播报“躲旋风”。

**技能预警**　预警表示技能即将出现。是否命中本人，需要另外判断。游戏提供的信息不足时，插件会保留仍有依据的提醒，时间可能与实战有偏差。

**海加尔山语音**　启用对应人声时，纠缠根须的治疗预告和邪能薪火的治疗驱散提醒改为“准备驱散”。苍穹之怒的团队预告改为“准备炸弹”，本人中招提醒不变。呼嚎之风改为“小心击退”，不再指定集合地点。沸腾尖啸的坦克预警改为“注意团伤”。原有时间、职责和开关不变，原先只有短音的提醒仍只播短音。

**碾压荆棘**　尼苏斯的预计计时条和预警文字照常显示。预计时间到时，坦克和输出听到短音，治疗听到“准备治疗”。只有游戏允许读取施法者身份和法术编号，且 FRA 确认施法成功后，行动文字才会更新。坦克和输出的口令是“打掉荆棘”，治疗的口令是“抬满被困者”。同一波只确认一次。若治疗在此前两秒内已听到本轮准备提示，就不再播报第二句。原有设置和声音优先级仍然生效。

**中央计时布局**　新装使用统一布局时，分段进度条在首领读条上方，圆环在下方。两者仍可分别移动和缩放，左侧临近强调条不动。已保存的位置和大小会保留。需要重新对齐时，脱战后在 /fra 的「外观与位置」启用「使用团本统一布局」和「首领读条使用独立实体条」，点击「移到首领读条旁」。选择「完成」保存，或「取消」恢复。输出目标建议移到目标与焦点图标上方。

**倒计时圆环和分段进度条**　默认开启。在 /fra 的「外观与位置」分别调整显隐和缩放，输入 /fra unlock 拖动，/fra test 脱战预览。读条圆环最后三秒语音、预计阶段结束音、每波提示音默认关闭。额外声音跟随相应技能的声音设置。

寒嚎的寒冷风暴、静风的呼嚎之风和奥妮克希亚的深呼吸按可读的引导或读条时间显示圆环。风暴中要持续向外跑，别等倒数到零。歌木的奥术宝珠显示施法进度，无情推进确认后用四个刻度指示预计冲击。尼苏斯的出梦、索尼娅的黑夜及输出职责的火易伤、熊昏迷，均从相应施法成功起估算。~ 表示预计，不证明效果仍在。

确认缚梦者尼苏斯完成入梦后，如果未收到无梦苏醒的成功信号，输出玩家会在入梦完成 30 秒后看到约 10 秒的预计易伤圆环。它标有 ~，不表示已获得增益，也不触发爆发建议。即使开启阶段结束音，这个预计环也不会额外出声。若收到苏醒成功信号，以该信号为准，同一轮不重开、不延长。

显示需要开启读条识别试用和该技能的大字。数据不足时可能不显示，原有计时继续。未收到结束信号时可能显示到预计终点。新装默认关闭寒嚎「暴风雪」本人音效，保留「积雪」提醒。旧配置保留原选择，在声音页可逐项调整。

在 `/fra` 的「外观与位置」设置「团队点名列表」。输入 `/fra list` 查看诊断。名单覆盖 17 个首领的部分减益，普通名单按队序最多显示 6 行，同人不同效果可占多行。若有一个受监控编号受限，整场可能转为候选或留空，原有技能也可能受影响。开启「允许显示团队候选减益」后，海加尔山和深穴部分首领可显示候选，可能混入后续诅咒等其他效果。荆棘候选仅覆盖最初约 3 秒，消失不能确认获救。荒野之王的凝视只在准确识别时列出。名单不指示驱散时机。

自动在本机记录开怪倒数和休息计时。输入 `/fra log` 查看近期请求、收到的事件、拒收原因及语音调用。记录不能确认队友是否收到，也不能证明实际画面和声音。无需额外设置。

在 `/fra` 的「总览」里找到「团队计时」。队长、团长或助理可用 `/fra pull 10` 开始 10 秒倒数，用 `/fra break 5` 开始 5 分钟休息。时长填 0 可取消。开怪沿用游戏数字，原生监听不可用时由 FRA 显示。休息计时需要兼容插件，重载后不恢复。加载其他首领插件时 FRA 让出计时。本地预览不会发送消息。

默认倒数 10 秒、休息 5 分钟。`/pull`、`/break` 仅在没有其他插件占用时注册。本地预览演示 FRA 的备用数字动画，不启动游戏倒数。

战斗中减益信息受限时，团队点名列表保留已绑定的队员姓名。队伍位置换人后，如果暂时无法更新姓名，该位置会暂停显示。记录器会分别记录成员核验、姓名更新、各位置的停用与恢复、面板显隐请求。记录不含队员姓名。

荆棘议会的宁静预计时播报“准备打断”，确认起手时只更新大字。若起手早于预告，这一轮不再补播。通用读条提示音不受影响。熊昏迷预计时段内，符合条件的贝林模型变化可为输出玩家开启约 10 秒的静默预计环。它不证明易伤生效，也不触发爆发建议。收到实际成功信号时，以该信号为准，当前预计环不延长。自动职责暂时不可读后恢复时，尼苏斯苏醒预计环可继续显示剩余时间。晶化和荆棘仅改进本地采样。

FRA 在本地自动记录首领框架、目标建议、读条、计时条、技能图标和声音登记的异常及回退情况。无需额外设置。战后输入 `/fra log` 查看，记录不会自动上传。实际画面和声音仍需对照录像。另有个人减益、团队点名与 DBM 个人图标接管的诊断时间线。

**永恒团本警报（FRA）** 适用于《魔兽世界》无限服，支持海加尔山、深穴和奥妮克希亚的巢穴。插件按职责显示技能计时条、技能名称和图标、个人减益和换坦提醒。**无需安装 DBM 或额外语音包。**

屏幕中央显示技能名和可用的图标，~ 表示预计。部分团本技能默认附带简短的应对动作，选择「仅提示音」也能看到。空间不足时优先保留技能名和图标。预告后很快确认的机制可能只显示预告。在 /fra 的「外观与位置」关闭「中央显示应对动作」可只看技能名和图标。输入 /fra test 预览。

在 `/fra` 的「外观与位置」中可开关「补充玩家来源减益」。常规模式开启补充时，海加尔山和深穴若无法按编号完整筛选，本人栏会显示全部来源，可能多出职业减益。关闭补充可排除玩家和宠物来源。团队点名列表中的候选可能包括其他效果。悲伤之井减益可能同时出现在本人栏和名单的本人保底行。

- **设置与预览**　输入 `/fra` 打开设置，`/fra test` 预览提醒，`/fra unlock` 调整位置。
- **语音与提示音**　在「声音」中选择中文女声 A（干练）、中文女声 B（柔和）、中文男声（沉稳）或英文。四套 AI 合成语音均已内置。「仅提示音」关闭人声，保留音效。
- **换坦提醒**　另一名坦克中招且需要嘲讽时，若关闭人声或游戏无法登记语音，插件使用换坦双音。双音登记失败时使用游戏紧急音。换坦预告不播双音。在「声音」中可点「试听换坦提示音」。「声音」页按“获得”和“层数增加”区分另一名坦克的减益，锯齿创伤的两项可分别开关。另一名坦克的相位撕裂增加层数时，语音提醒“准备换坦”，仅用提示音时响提示铃声，按团队约定交接。
- **升级设置**　原来选择「自动」或外置语音包的玩家，中文客户端改用女声 A，其他语言改用英文。已选内置语音或「仅提示音」的设置保持不变。

计时为预估值，战斗限制可能影响识别。战斗中更改减益声音，脱战后生效。若提醒重复，可停用 DBM 对应的团本模块。战斗中用 `/fra list` 查看点名状态，战斗后用 `/fra log` 查看记录。记录不会自动上传。

**安装**　在 WowUp 选择 Forever，通过「从 URL 安装」粘贴下方仓库地址。手动安装请下载[最新版本](https://github.com/ufolyx-niper/ForeverRaidAlerts/releases/latest)中以 `-forever.zip` 结尾的附件，解压到 `Interface/AddOns`。

## 繁體中文

海加爾山的加拉里斯戰鬥結束時不再提示穿透哀嚎，保留復活計時。敏德雷爾的精靈之火改用提示音和「即將減甲」提醒坦克，本人中招語音不變。老暮暗潛伏者的祈求迷霧會向坦克和輸出顯示「恐魔將至」。腐朽古樹開場可能出現的第二次真菌感染提前預警，以免漏掉腐化後的第一次提醒。部分戰鬥在腐化前只有一次感染。

靜風的第四個冰凍箭預估時段延長。辨識到較晚的施法起手時只補文字，以免蓋過換坦語音。冰凍箭和寧靜進入較寬的預估時段後，計時條分別顯示「留意落點」和「準備中斷」。

深穴的翁布里諾斯在辨識到塌方起手時預警昏迷。增援的敵對名條出現並確認參戰後，每種怪物每場至多顯示一次名稱。軍團印記和爆炸謝幕的團隊預警改為「準備炸彈」。確認索尼婭本體吸收成功後，輸出可看到預估 10 秒的易傷計時環。上述改動已通過離線測試，實際預警時間與顯示效果仍待實戰驗證。

深穴翁布里諾斯的混沌標記從你身上消失時，新增「快躲開」語音，提醒躲避地獄火。原有中招提醒和末日印記不變。可在「本人減益聲音」單獨試聽或關閉「本人移除」一項。原先關閉混沌標記者升級後沿用靜音。移除可能來自驅散、到期或死亡，不能憑聲音判斷已安全。

加拉里斯首次退場後，復活後的技能條在預估復活前約10秒才出現。若設定的提前量較短，依較短時間顯示。有相符的回場訊號時，復活條可提前結束，保留原提醒。荒野之王的野性形態可依可靠施法條提前確認。尼蘇斯重複起手能對應同一次入夢時，可依施法成功時間校準甦醒。阿拉羅的早期喊話配合新名條可顯示晶化和旋風預估條。迷時軍團的邪能薪火和歌木的開門可核對同次施法條的公開編號。這些判斷無需讀取血量，沿用施法識別試用開關，仍可能誤判或漏報。開啟研究採集後，20人海加爾山和10人深穴已識別的首領戰會在本機記錄用戶端語言和首領血量百分比是否可讀，不儲存具體血量，不影響提醒。

開啟研究採集後，20人海加爾山和10人深穴已識別的首領戰會在本機限量記錄施法與交接、單位狀態、自身死亡與返回、部分自身減益，以及可讀取的團隊控制狀態和層數。團員只記隊伍位置。新記錄不含姓名、聊天內容和具體血量，不上傳。記錄受限或截斷時可能缺失，不能證明實際聽見提醒或當時可以操作。可在「記錄與試用功能」中關閉研究採集。本場關閉後，下次開戰才會依設定恢復。正常登出或脫戰重載後寫入存檔。提醒、語音和計時不變。海加爾山還會記錄暮歌雙板、喊話抵達和既有血量檢查的判定。

迷時軍團的邪能薪火若與起手時可辨認的技能或施法者不符，插件不會依施法時間確認薪火或調整後續計時。單獨收到不符的施法成功事件也不會觸發薪火提醒。無法辨認技能時，預估時間仍可能有誤差。

海加爾山荊棘議會的寧靜預報增加「準備中斷」，以實際施法條為準，不指定中斷人員。深穴索尼婭的籠罩之影轉階段提示依職責顯示動作，提醒留意陷阱不代表本人已中招。暗影彈幕預報提示避開落點和黑水。沿用「中央顯示應對動作」和各技能的文字開關，空間不足時只顯示技能名稱。沒有新增提醒，語音和計時不變，實戰效果待驗證。荊棘議會的寧靜預估條結束後，若插件能將中斷或引導結束與本輪施法對應，就會清除仍在顯示的本輪準備中斷文字。語音與後續計時不變。

深穴阿梅斯拉克斯的「不穩定的紫水晶」在原有預報輪次提前 2 秒顯示大字、請求播放聲音。計時條和預估時間窗不變。開啟動作提示且空間足夠時，技能名稱旁會顯示「準備躲紫水晶」。戰鬥結束前可能多一次預報，實戰效果待驗證。

十人深穴的長者糾爪有一項圖騰復甦試用判斷。戰鬥開始 65 秒後，若 0.3 秒內出現四個已進戰的敵對 60 級普通名條，且其中一個單位在首個名條出現後 0.4 至 3 秒內開始符合風圖騰特徵的引導，插件可提示復甦並更新下一次召喚圖騰的預估條。若已提示復甦，同組風引導可只更新計時。第二波普通圖騰後，三個新名條還需符合時間間隔並有同組風引導，才可能觸發這項判斷。沿用施法辨識試用開關。轉動鏡頭或技能編號無法讀取時仍可能誤報或漏報。

悲傷之井的勢不可擋語音優先於無情洪水預告。索尼婭第三次籠罩之影後，若未辨識第一次暗影彈幕起手，第二次起手也可縮小復仇化身的預估範圍。歌木戰鬥後段若讀不到技能編號，插件可結合奧術寶珠、喊話和同一施法條約五秒後施法成功的訊號清除過期計時條。

深穴的部分中央提示可在技能名稱旁顯示應對動作。例如，無情洪水依職責提示見讀條再減傷或讀條前補滿，奧術瀑流提示遠離幻像。請在插件設定中開啟「中央顯示應對動作」和相應技能的文字提示。單獨關閉語音不會關閉文字。空間不足時只顯示技能名稱。

海加爾腐朽古樹開啟施法辨識試用並辨識到腐化引導後，該階段少見的第五次真菌感染預估只顯示計時條，即使手動開啟聲音也不顯示預估大字或播放預估音。前四個時間窗不變。關閉計時條後看不到這一輪預估。確實出現第五次或第四次很晚時，可能只有計時條。本人疾病提醒和團隊名單不變，實戰效果待驗證。

海加爾的班達拉爾第 7 輪狂野揮砍預估文字和坦克聲音請求提前半秒，其他輪次和計時條不變。啟用施法辨識試用後，距追蹤者靜風 170 秒的原提醒至少還有 5 秒時，若連續兩次讀到同一首領的公開血量高於 15% 且不超過 18%，坦克和治療可提前收到狂怒準備文字和提示音。未送達的文字或聲音保留原提醒時間，仍受開關和提示衝突影響。該血量區間能否在實戰中讀到尚待驗證。

海加爾荒野之王的內建語音在一般變形前提示「注意形態」，確認野性形態後仍提示「轉階段」。第三方語音包沿用原口令。開啟施法辨識試用與語音後，迷時軍團的小怪波次準備音遇到雪崩預估時段時，可等約 0.1 秒讓雪崩先提示。長者敏德雷爾的利爪德魯伊準備音在晶化提示後，若有空檔可稍等約半秒。衝突、過期或關閉後不補播。文字與計時條的時間不變，實際播放仍受遊戲限制，遊戲內效果待實測。

海加爾荊棘議會中，只有同一首領連續兩次颶風起手符合目前預估節奏，樹人準備音又可能與寧靜或颶風衝突，且前面有空檔，插件會嘗試提前約 4.5 秒播放。原計時條與文字時間不變。深淵者加拉里斯首次退場前，只有確認第二次沸騰尖嘯，且依觀察到的間隔判斷第三次預估過早，才撤下這一條。缺少資料時保留原預估，復活後的安排不變。長者敏德雷爾的晶化提示改為「易傷時爆發」。火焰易傷語音仍為預估，請確認目標出現易傷後再爆發。

海加爾的追蹤者靜風施放多重射擊時，預估文字和音效比原時段起點提前 2 秒，後續循環輪也適用。腐朽古樹的腐化引導成功校時後，孢子爆炸通常在引導開始 3 秒後提示，比原來早 2.8 秒。未校時或提早提醒可能與已排定的口令衝突時，沿用原提示時間。兩項計時條、職責與語音設定不變。實際播放仍受優先順序和音效間隔限制。預估無法確認命中或安全位置，遊戲內效果待實測。

海加爾團隊副本中，確認寧靜開始施法後，實況施法條可取代已辨識的一般施法條，寧靜音效不變。團隊副本名條消失時，若目前目標能確認同一次施法，就保留原施法條。若目前目標無法確認，還可透過焦點接續。名條消失前須確認焦點與其為同一施法者，消失時焦點仍在進行同一次施法。接續時不重複顯示大字或播放語音。深穴薩亞德的折磨中，兩位首領同時施放激情新星或迷醉時，即使一個名條消失，只要仍能區分來源，就可以分別更新計時。暮歌進入雙首領階段有佐證時，撤下彈射、蓄力射擊和雙首領的舊預估。躍擊計時基準不變，較早的首次躍擊仍可能漏報。荒野之王本輪確認變形後，下次預告顯示形態名稱。渡鴉提示準備防恐懼，雷霆蜥蜴提示坦克拉離人群、其他人散開。蜘蛛不提前提示打繭。證據不足時保留一般提示。沿用試用辨識、文字、動作短句、語音和實況施法條設定。超過最後一個預估變形時段後，若仍能確認荒野之王進入雷霆蜥蜴形態，可繼續顯示野蠻猛擊的靜音預估條。

海加爾山卡斯里斯的尖嘯預估只顯示計時條。開啟試用辨識後，插件確認敵對首領開始施放尖嘯、技能編號相符時，依原有文字和音效設定嘗試提示一次技能名稱和打斷口令。遊戲限制或語音間隔可能影響播放。讀不到編號時不喊打斷，預估條與一般施法條依原設定顯示。靈魂束縛後的計時調整仍需開啟試用辨識。

海加爾山的縛夢者尼蘇斯進入夢境後，翡翠閃電和凋零吐息會重新計時。新計時條取代舊條。若入夢後首個時間窗與先前已預警的時間窗重疊，插件不會再播一次預估提醒。原時間窗結束後，若新時間窗仍有效，且能透過公開編號和首領來源確認技能起手，插件可依現有設定提示一次實際施法。讀不到編號時保留新條。

迷時軍團再次施放邪能薪火時，即使早於原定的第二輪時間，只要插件讀到相符的起手和成功編號，且施法來源與時間長度符合條件，就會撤下過時的預估條並提示本輪。讀不到編號時，仍沿用原有時間和讀條長度判斷。設定不變。

**施法與重複提醒**　野性形態遇到無法配對的失敗事件，會再次核對原施法條。若仍能確認原起點，延遲的重複施法訊息不會重設計時。寧靜預估條撤下後，能確認的新施法仍可提醒，同一條的延遲訊息不重播。一個敵方增益暫時查不到，不影響查詢其他增益。歌木的奧術寶珠優先顯示可信原條的剩餘進度，確認時間停止或開門後會清除過期預估，不補喊推進。

**團隊副本提示**　同一目標的增益查詢暫時失敗後會自動重試。焦點的寧靜結束時，符合當輪條件就撤下預估條，不代表確認了誰中斷施法。腐朽古樹同一輪孢子不重複播報。尼蘇斯入夢施法約五秒並確認同次施法成功後，可顯示預估出夢圓環。歌木配對的第二顆寶珠仍在施法時，可顯示剩餘進度。荊棘名條只用於研究採集，不會觸發救援指令。

**缺少技能編號時的提醒**　寒嚎的寒冷風暴和靜風的呼嚎之風有可靠的引導或持續施法依據時，仍可顯示倒數圓環。~ 代表預估。風暴開始就向外跑，不要等倒數結束。荒野之王的形態和施法時序吻合時，下一次野蠻猛擊只顯示預估條，不提前喊躲避。確認本次猛擊時仍依原設定提醒。

在海加爾山、深穴和奧妮克希亞的巢穴首領戰中，研究採集也會限量記錄施法變化、能否中斷、單位狀態、特殊能量條和取樣表以外的法術編號。只儲存可讀資訊，受限項目標為未知。可在設定中關閉研究採集。戰後輸入 `/reload` 再複製 `ForeverRaidAlerts.lua`。

海加爾山的旋風與稜彩苦痛優先採用能對應本次施法的明確資訊。編號無法讀取且時序重疊時，保留預警，延後校時，可能顯示預估範圍。部分首領的等級無法讀取時，可依據已核實的施法者身分判斷。研究採集另行標示未能配對的成功事件，不變更現有設定。

海加爾山的研究採集也會限量記錄旋風候選施法開始後半秒內施法者是否有目標、雙首領的名條變化，以及夢境計時恢復和閃電鏈後續計時的判斷原因。僅記錄可讀狀態，不儲存目標姓名，不據此確認法術或點名。可在設定中關閉研究採集。長時間拓荒建議分段儲存，每次脫離戰鬥後輸入 `/reload`，載入後將 `ForeverRaidAlerts.lua` 另存一份。

**音效與計時回顧**　開啟研究採集後，團隊副本摘要會在本機多保留兩組記錄，每組每場最多 32 筆。一組記錄 FRA 的音效請求因間隔被略過，或由較高優先順序的請求取代。另一組記錄首領計時對照。記錄無法證明玩家實際聽到了哪句話。兩組資料都不改變現有計時與語音提醒。

**首領計時與採集**　縛夢者尼蘇斯的入夢預警照常顯示。施法失敗或遭中斷時，若能核對同一次施法和來源，閃電、吐息和甦醒會恢復仍有效的原預估時間，已更新的計時不受影響，過期語音不補播。無法核對時保留原有預估。確認入夢完成至少 120 秒後，若只剩下一輪校準時間，漏讀一次翡翠閃電或凋零吐息時可再顯示一輪預估計時條。荒野之王保留首次閃電鏈提示。確認野性形態完成後，可依序預估第 2 至第 4 次閃電鏈。辨識到實際閃電鏈成功後，僅依這次成功校準下一條。帶 ~ 的新增計時條僅供預估，沿用對應技能的計時條開關，不增加大字或聲音。

研究採集預設開啟，另在本機保留最近 40 場團隊副本的施法摘要。可在設定中關閉，關閉後停止新增，保留已有摘要。不記錄玩家姓名或傷害數值，不上傳。採集本身不會觸發提示。

**機制語音**　四套內建語音沿用現有開關。獄火揮砍只報技能名稱。碾壓荊棘依職責提醒打掉荊棘或補滿受困者，同一輪剛播過治療預告時不重複喊話。個人受困提示由遊戲單獨播放，可能與團隊提醒同時響起。目標和焦點的易傷提示只顯示狀態。

**海加爾山旋風**　選用內建語音並開啟對應提醒後，辨識到長者敏德雷爾的旋風時會播報「躲旋風」。

**技能預警**　預警表示技能即將出現。是否命中本人，需要另外判斷。遊戲提供的資訊不足時，插件會保留仍有依據的提醒，時間可能與實戰有偏差。

**海加爾山語音**　啟用對應語音時，糾纏根鬚的治療預告和邪能薪火的治療驅散提醒改為「準備驅散」。蒼穹之怒的團隊預告改為「準備炸彈」，本人被點名的提醒不變。呼嚎之風改為「小心擊退」，不再指定集合地點。沸騰尖嘯的坦克預警改為「注意團傷」。原有時間、職責與開關不變，原先只有短音的提醒仍只播短音。

**碾壓荊棘**　尼蘇斯的預估計時條和預警文字照常顯示。到了預估時間，坦克和輸出聽到短音，治療聽到「準備治療」。只有遊戲允許讀取施法者身分和法術編號，且 FRA 確認施法成功後，行動文字才會更新。坦克和輸出的口令是「打掉荊棘」，治療的口令是「抬滿被困者」。同一波只確認一次。若治療在前兩秒內已聽到本輪準備提示，就不再播放第二句。原有設定與聲音優先順序仍然生效。

**中央計時配置**　新安裝使用統一配置時，分段進度條在首領施法條上方，倒數圓環在下方。兩者仍可分別移動及縮放。保留已儲存的位置和大小。離開戰鬥後，在 /fra 的「外觀與位置」開啟統一配置和獨立實體條，按「移到首領施法條旁」。按「完成」儲存，或「取消」還原。輸出目標建議移至目標及專注目標圖示上方。

**倒數圓環與分段進度條**　預設開啟。在 /fra 的「外觀與位置」分別調整顯示和縮放，輸入 /fra unlock 拖曳，/fra test 在離開戰鬥後預覽。施法圓環最後三秒語音、預估階段結束音和每波提示音預設關閉。額外聲音沿用技能聲音設定。

寒嚎、靜風和奧妮克希亞的圓環依可讀的引導或施法時間顯示。風暴中要持續向外跑，別等倒數歸零。歌木的寶珠顯示施法進度，無情推進確認後標記四波預估衝擊。出夢、黑夜及輸出職責的火焰易傷和熊昏迷從施法成功起估算。~ 代表預估，不能證明效果仍在。

確認縛夢者尼蘇斯完成入夢後，若未收到無夢甦醒的成功訊號，輸出玩家會在入夢完成 30 秒後看到約 10 秒的預估易傷圓環。圓環標有 ~，不代表已獲得增益，也不會觸發爆發建議。即使開啟階段結束音，這個預估環也不會額外出聲。若收到甦醒成功訊號，以該訊號為準，同一輪不重新開始或延長。

需要開啟施法辨識試用和該技能的大字。依據不足時可能不顯示，原有計時繼續。沒有收到結束訊號時可能顯示到預估終點。新安裝預設關閉寒嚎「暴風雪」個人音效，保留「積雪」提醒。舊設定沿用原選擇。

在 `/fra` 的「外觀與位置」設定「團隊點名清單」，輸入 `/fra list` 查看診斷。清單涵蓋 17 個首領的部分減益，一般清單依團隊順序最多顯示 6 列，同一人的不同效果可佔多列。若有一個監測編號受限，整場可能改列候選或留空，原有技能也可能受影響。海加爾山和深穴部分首領可顯示候選，可能包含後續詛咒等其他效果。荊棘候選只涵蓋最初約 3 秒，消失無法確認獲救。荒野之王的凝視只列出能準確辨識的目標。清單不指示驅散時機。

自動在本機記錄開怪倒數和休息計時。輸入 `/fra log` 查看近期請求、收到的事件、拒收原因及語音呼叫。記錄無法確認隊友是否收到，也無法證明實際畫面和聲音。無須額外設定。

在 `/fra` 的「總覽」選擇「團隊計時」。隊長、團長或助理可用 `/fra pull 10` 開始 10 秒倒數，用 `/fra break 5` 開始 5 分鐘休息。時間填 0 可取消。開怪沿用遊戲數字，原生監聽無法使用時由 FRA 顯示。休息計時需要相容插件，重新載入後不會恢復。載入其他首領插件時 FRA 讓出計時。本機預覽不會傳送訊息。

預設倒數 10 秒、休息 5 分鐘。`/pull` 與 `/break` 僅在沒有其他插件使用時註冊。本機預覽示範 FRA 的備用數字動畫，不會啟動遊戲倒數。

戰鬥中減益資訊受限時，團隊點名清單保留已綁定的隊員姓名。隊伍位置換人後，若暫時無法更新姓名，該位置會暫停顯示。記錄器會分別記錄成員核對、姓名更新、各位置的停用與恢復、面板顯示與隱藏請求。記錄不含隊員姓名。

荊棘議會的寧靜預估時播報「準備打斷」，確認起手時只更新大字。若起手早於預告，該輪不再補播。一般施法提示音不受影響。熊昏迷預估時段內，符合條件的貝林模型變化可為輸出玩家開啟約 10 秒的靜音預估環。這不代表易傷生效，也不會觸發爆發建議。收到實際成功訊號時，以該訊號為準，目前的預估環不延長。自動職責暫時無法讀取後恢復時，尼蘇斯甦醒預估環可繼續顯示剩餘時間。晶化和荊棘僅改善本機取樣。

FRA 會在本機自動記錄首領框架、目標建議、施法條、計時條、技能圖示與音效註冊的異常和備用方式。無須額外設定。戰後輸入 `/fra log` 查看，紀錄不會自動上傳。實際畫面與聲音仍須比對錄影。另有自身減益、團隊點名與 DBM 個人圖示接管的診斷時間軸。



**永恆團隊警報（FRA）** 適用於《魔獸世界》無限服，支援海加爾山、深穴與奧妮克希亞的巢穴。依照團隊職責顯示技能計時條、技能名稱和圖示、自身減益與換坦提醒。**無須安裝 DBM 或額外語音包。**

畫面中央顯示技能名稱和可用的圖示，~ 表示預估。部分團隊副本技能預設附上簡短的應對動作，選擇「僅提示音」時也看得到。空間不足時優先保留技能名稱和圖示。預告後很快確認的機制可能只顯示預告。在 /fra 的「外觀與位置」關閉「中央顯示應對動作」即可只看技能名稱和圖示。輸入 /fra test 預覽。

在 `/fra` 的「外觀與位置」中可切換「補充玩家來源減益」。常規模式開啟補充時，若海加爾山和深穴無法按編號完整篩選，自身減益欄會顯示全部來源，可能多出職業減益。關閉補充可排除玩家與寵物來源。團隊點名清單的候選可能包含其他效果。悲傷之井的減益可能同時顯示於自身減益欄與清單的個人備用列。

- **設定與預覽**　輸入 `/fra` 開啟設定，`/fra test` 預覽提醒，`/fra unlock` 調整位置。
- **語音與提示音**　在「聲音」選擇中文女聲 A（幹練）、中文女聲 B（柔和）、中文男聲（沉穩）或英文。四套 AI 合成語音均已內建。「僅提示音」會關閉人聲，保留音效。
- **換坦提醒**　另一名坦克中招且需要嘲諷時，若已關閉人聲或遊戲無法登記語音，插件會播放換坦雙音。雙音登記失敗時改用遊戲緊急音。換坦預告不播雙音。在「聲音」中可點選「試聽換坦提示音」。「聲音」頁按「獲得」和「層數增加」區分另一名坦克的減益，鋸齒創傷的兩項可分別開關。另一名坦克的相位撕裂增加層數時，語音提醒「準備換坦」，僅用提示音時響提示鈴聲，依團隊約定交接。
- **更新設定**　原先選用「自動」或外部語音包的玩家，中文用戶端改用女聲 A，其他語言改用英文。已選用內建語音或「僅提示音」的設定維持不變。

計時為預估值，戰鬥限制可能影響辨識。戰鬥中變更減益音效，脫離戰鬥後生效。若重複收到提醒，可停用 DBM 對應的團隊副本模組。戰鬥中用 `/fra list` 查看點名狀態，戰鬥後用 `/fra log` 查看記錄。記錄不會自動上傳。

**安裝**　在 WowUp 選擇 Forever，使用下方儲存庫網址安裝。手動安裝請下載[最新版本](https://github.com/ufolyx-niper/ForeverRaidAlerts/releases/latest)中以 `-forever.zip` 結尾的附件，解壓縮至 `Interface/AddOns`。

## English

Hyjal's Gharalis no longer triggers fight-ending Piercing Wail warnings, but revive tracking remains. Elder Minderel's tank Faerie Fire forecast is now a tone and "Armor drop soon", with personal voice unchanged. Old Gloomlurker shows tanks and damage dealers "Horror soon". Ancient of Decay forecasts a possible, not guaranteed, second opening Mycosis earlier without suppressing the first after Putrefaction.

Tracker Stillwind's fourth Freezing Arrow window is longer, and late recognized casts use text only, keeping tank swap audio clear. Wide waiting bars read "Trap risk" for Freezing Arrow and "Kick prep" for Tranquility.

In Barrow Deeps, Umbrinoth's Cave In warns of a stun on an identified cast start. Add names appear once per type on qualifying hostile nameplates, without assignments. Marks of the Legion and Out With a Bang forecasts read "Bombs soon". Sonya Darkhallow shows damage dealers an estimated 10 second vulnerability ring only if her successful absorption is identified. Testing was offline only, and raid timing and visibility remain unverified.

The Off you alert for spell 1295767 is tied only to the debuff leaving your own character, and it uses the Dodge cue to remind you to watch for the Infernal. It doesn't tell you why the debuff ended, so don't treat it as proof of a successful dispel. You can preview it or turn it off on its own under Sounds for debuffs on you, and if you had already muted this spell, the new alert starts out muted too.

After Gharalis first leaves the fight, post revive ability bars appear about 10 seconds before the expected revive, or later if your lead time is shorter. Matching evidence can end the revive bar early without changing spoken warnings. A reliable cast can confirm The Wild King sooner. Once repeated Nythus starts are matched to one cast, successful dream entry can calibrate awakening. An early yell plus new nameplates can start an estimated bar for Restoration of Ala’ro. Time-Lost Battalion Fel Kindling starts and Del’lynar Songwood Open Portal timing can be checked against the same public cast. These new phase checks use the trial recognition toggle, ignore boss health and may be wrong. Diagnostics add client language and health readability. Only during recognized boss fights in 20 player Hyjal and 10 player Barrow Deeps, research capture records the client language category and whether the boss health percentage can be read, without saving health values or affecting bars or spoken warnings.

Research capture adds limited diagnostics during recognized boss fights in 20 player Hyjal and 10 player Barrow Deeps. They can help explain what the addon could read during a fight. They cannot prove that you actually heard an alert or were able to act at that moment. Other raid members appear by group position only, and no names or chat are saved. The diagnostics stay on your computer and are never uploaded. You can turn research capture off in settings at any time. Fields may be missing or truncated. A return event does not prove that you were resurrected. A boss yell entry shows only that a yell arrived, not what it said. To write the data to disk, log out normally or reload your interface while out of combat.

Turn on Show response actions at screen centre and the ability's text option to see these actions. If space is tight, only the headline appears. For Tranquility, get ready to interrupt but wait for the real cast. The addon does not assign a player. For Enveloping Shadows, follow the action for your role. It does not detect whether you are trapped. For the expected Shadow Barrage, avoid impact spots and black water. These cues still need live raid testing.

For Amethrax's Unstable Amethyst in The Barrow Deeps, casts that qualify for an early warning show the large text and request its usual sound 2 seconds ahead of the standard early warning time. Timer bars and timing windows keep their normal timing. A short action appears beside the large text when actions are turned on and the text fits. If it does not fit, the warning appears without the action. Near the end, you may see one extra early warning.

In the ten-player version of The Barrow Deeps, a trial check helps recognize Elder Tangleclaw's Totemic Resurgence when spell IDs are unavailable. After 65 seconds of combat, it looks for exactly four hostile level 60 normal nameplates, already in combat, appearing within 0.3 seconds. If one of that group starts a channel consistent with a Wind Totem 0.4 to 3 seconds after the first nameplate appears, you may see a Resurgence alert and an updated estimate for the next totem summon. If a Totemic Resurgence warning has already been given, the matching channel can update the next summon timer without repeating it. A group of three new nameplates can qualify only after the second ordinary wave, and only with additional timing evidence and the matching channel. Guards reduce the chance of camera movement being mistaken for a new group, but false or missed alerts can still occur, so treat the bar as a guide. Existing recognition still works as before.

At Well of Sorrow, the movement voice for Power Overwhelming keeps priority over an early Merciless Flood warning. For Sonya Darkhallow, if the first Shadow Barrage start after the third Enveloping Shadows was missed, the second may narrow the Avatar of Vengeance forecast but does not confirm it. At Del'lynar Songwood, when spell IDs are unavailable late in the encounter, an Arcane Orb, a yell and a matching five-second cast that completes successfully may together clear obsolete timers. Your settings are not changed.

Some centre screen alerts in The Barrow Deeps can show a short action. Examples include "Mitigate on cast", "Kill wind totem" and "8+ yd from images". To use them, turn on "Show response actions at screen centre" and keep text enabled for the ability. Voice is controlled separately, so turning it off does not hide the text. When space is limited, the alert shows only its title.

With the cast recognition trial enabled and a Putrefaction channel recognized on Ancient of Decay in Hyjal, the rare fifth Mycosis predicted for that phase appears only as a timer bar. It has no large forecast text or sound, even if sound is on. Windows one to four behave normally. Keep timer bars on to see the fifth forecast. A real fifth cast or very late fourth may show only a bar. Your own disease alerts and the team list are unaffected. This behaviour still needs raid testing.

For Bandalar in Hyjal, round 7 Wild Slash requests its predicted text and tank sound half a second early. Other rounds and timer bars follow standard timing. Enable the cast recognition trial for early Enrage preparation on Tracker Stillwind. Tanks and healers may receive text and a sound cue, not speech, if the same boss's public health reads above 15% and up to 18% twice in a row, at least 5 seconds before the 170 second reminder. Undelivered channels keep that time. Toggles and conflicts apply. Live readability of that range is unverified.

For The Wild King in Hyjal, the built-in voice says Check form when a shapeshift is forecast and Phase change when Wild Form is confirmed. Third-party voice packs keep their own cues. With the cast recognition trial and voice enabled, two prep sounds can give way to other cues. Add wave on Time-Lost Battalion may wait about 0.1 seconds for a scheduled Avalanche window. Druid of the Claw on Elder Minderel may wait up to about half a second after Crystal. Cues that expire, conflict or are turned off are not replayed. Text and bars keep their normal timing. Playback is not guaranteed, and in-game testing is pending.

Alerts rely on the information the game provides and on observed ability intervals, so predicted times may differ from the actual fight. On Hyjal Council of Thorns, the treant prep sound may play about 4.5 seconds early to avoid a possible overlap with Tranquility or Hurricane. This requires two consecutive Hurricane cast starts from the same caster that match the predicted timing, plus an open gap beforehand. Bars and text keep their original timing, and an accepted cue does not repeat. For Gharalis the Abyssal, the third Boiling Scream estimate before he leaves is withdrawn only when the second cast is confirmed and observed intervals show that the estimate is too early. If information is missing, the estimate stays. Plans for after he revives are kept. On Elder Minderel, the Crystal text tells assigned players what to do if the target is vulnerable. It does not mean that vulnerability is active. The Fire vulnerability sound is an estimate and cannot confirm a hit. Use the existing toggles to control these alerts.

Predicted text and voice for Tracker Stillwind's Multi-Shot in Hyjal are set to begin 2 seconds before the predicted window opens, including in repeat cycles. For Ancient of Decay, once a Putrefaction channel has successfully synced the timing, predicted text and voice for Spore Explosion are set for 3 seconds after that channel starts. If timing has not synced, or if the earlier cue could conflict with a callout already scheduled, the original reminder time is used. The 3 second mark is the usual case after syncing, but actual playback is still subject to spacing and priority and is not guaranteed. These cue times do not change timer bars, roles or voice toggles for either ability, and priority and voice spacing still apply. Predictions do not confirm hits or safe positions. In-game behaviour still needs to be tested.

In Hyjal, a live raid bar can replace the recognized regular cast bar when a Tranquility cast start is reliably detected. In raids, if a nameplate disappears, the live cast bar can continue on your current target or, as a fallback, your focus, but only when the addon can verify the same cast. Focus must already be confirmed as the same caster before the nameplate disappears and must still be casting with the matching bar when it vanishes. Voice and text alerts are not replayed. In Torment of the Sayaad, Passion Nova and Ravish casts that start together from different bosses may now update separate timers when the game provides enough evidence, even if one nameplate disappears. For Sylvestris Dusksong, a phase change supported by evidence clears old predictions for Ricochet, Charged Shot and both bosses. Leap timing is unaffected, and an early first leap may be missed. For The Wild King, a form confirmed in the current pull is named in the next advance warning. Prepare for fear in raven form. In lizard form, the tank pulls the boss away while everyone else spreads out. A positively identified late Thunder Lizard Form can now forecast Savage Slam with silent bars after the last scheduled form window. Spider warnings do not call for cocoon damage early. If evidence is missing, the general warning is used. These features follow your recognition trial, text, short phrase, voice and live bar settings.

For Kathris the Haunted in Hyjal, predicted Shriek casts show only a timer bar. When trial recognition is on and a reliable enemy boss cast start matches the spell ID, the addon tries once to give the actual spell name and an interrupt call, following your text and voice settings. Game or voice intervals may limit sound, so an alert is not guaranteed. If the ID is missing, no interrupt call plays. Existing timers and normal cast bars still follow their own settings. Soul Tether phase realignment relies on trial recognition.

On Nythus the Dreambound in Hyjal, a new timer bar replaces the old one when Unstable Dream reschedules abilities. If the windows overlap, the new bar inherits the already warned status so you do not get a second expected alert. For the first new window after entering the dream, one live alert may be attempted under your existing settings if the old window has ended, the new one is still valid, and a public cast ID and an eligible boss source confirm that Emerald Lightning or Breath of Decay has started. Without a cast ID, the new timer bar stays in place.

On Time-Lost Battalion, later Fel Kindling casts can occur before the old time window. When the start and success cast IDs are recognized and the source and duration conditions are met, the outdated second round forecast is removed and you are alerted to the current round. Without those IDs, recognition by time and duration still applies.

Default settings are unchanged. After a failed cast that cannot be matched, Wild Form keeps the original start time for a late duplicate start event only if the client can still verify when the original cast bar began. After a predicted timer is withdrawn, a new Tranquility with independent evidence can alert, while late reports of the same bar do not repeat it. One failed enemy buff query does not block others. When several units report Arcane Orb, the original bar takes priority while it remains valid. A confirmed Time Stop or Open Portal clears outdated predictions without an extra charge callout. New local research records can help investigate all these issues and are not uploaded.

Buff alerts can recover on the same target after a temporary lookup failure. On an eligible focus, the estimated Tranquility bar can clear when the cast ends or is interrupted. Other alerts may still show, and a cleared bar does not tell you who interrupted. The Unstable Dream exit ring only appears if the same cast finishes. The second paired Arcane Orb timer only stays up while the cast can be tracked. Totem times are estimates. The next one is adjusted based on whether the totem was normal or revived. Research collection is on by default, and you can turn it off. Bramble nameplate clusters are only recorded as data and do not trigger a rescue alert on their own. No setup is needed for normal alerts.

A ~ means the time is an estimate. When a storm begins, run right away and do not wait for the countdown. Some rings can appear without a readable ID when reliable timing or channel evidence supports them. The next Savage Slam appears only as an estimated bar. Optional research capture stays on your computer and is never uploaded.

Research capture is on by default. During boss fights in Mount Hyjal, The Barrow Deeps and Onyxia's Lair, it also saves a limited local record of cast changes, interrupt eligibility changes, unit states, special power bars and unlisted spell IDs when readable. Turning it off stops new records. Alerts stay the same and nothing is uploaded. After the fight, type /reload before sharing ForeverRaidAlerts.lua.

In Mount Hyjal, clear spell information takes priority when telling Cyclone and Prismatic Affliction apart. If their timings overlap and the spell ID cannot be read, the warning remains, timer correction is deferred and an estimated range may appear. Exact identification cannot be guaranteed. For some bosses whose level is unknown, a verified cast source may be used, but known conflicts are still rejected. Research capture distinguishes unpaired success events and does not change existing settings.

Research capture is on by default and can be turned off without changing alerts or timers. In Mount Hyjal boss fights it keeps limited local records of whether the caster has a target in the first half second of a possible cyclone cast, when readable and without names. It also logs nameplate changes with two bosses and diagnostic reasons for dream timer recovery and Chain Lightning bar continuation. Records do not confirm spells or targets. Nothing is uploaded. After combat, use /reload and copy ForeverRaidAlerts.lua elsewhere. Save long raids in segments.

Research capture summaries now include two more groups of up to 32 entries each, stored locally and never uploaded. One logs FRA sound requests skipped for spacing or involved in priority preemption. The other holds selected boss timing comparisons. A sound entry does not prove that audio was cut off or show what you heard. Neither group changes alerts, voice playback or timing.

If Unstable Dream fails or is interrupted on Nythus the Dreambound, a match on the same cast and source restores lightning, breath and awakening estimates that are still valid and not replaced by newer observations. Without a match, projections stay. Expired alerts never replay. For Nythus the Dreambound, at least 120 seconds after a confirmed Unstable Dream completion, when only the next calibrated window remains, one extra bar can appear if a cast of Emerald Lightning or Breath of Decay is missed. For The Wild King, the first Chain Lightning warning works as before. After Wild Form is confirmed as completed, estimated Chain Lightning bars for casts two through four may appear one at a time until an actual Chain Lightning success recalibrates the next bar. The three extra bars added here for Nythus and The Wild King are marked with ~ to show that they are estimates, and they have no text alerts or sounds. These extra bars can be early or late, so treat them as a guide only. The extra Emerald Lightning, Breath of Decay and Chain Lightning bars use the existing Emerald Lightning, Breath of Decay and First Chain Lightning soon bar switches respectively. Research capture, on by default, locally stores cast summaries from the latest 40 raid encounters without player names, damage values or uploads. Turning it off stops capture but keeps old summaries. Extra sampling triggers no alerts. Some abilities may not be readable.

Four voices are built in and there are no new settings. Infernal Slash calls the ability name. Your current toggles and alert timing still apply. The game's own debuff alerts on you and the group callouts can play at the same time. Alerts depend on signals from the game, so some may not play every time. An alert may also give way to another one in the same round. Target and focus vulnerability text describes status only.

With the built-in voice selected and the Cyclone alert enabled, you hear Dodge whirlwind when Cyclone (1289916) is recognized in Mount Hyjal.

An ability warning means a boss skill is expected, not that it has hit you. When game signals are limited, the addon keeps any warning it can still provide, but it may not reflect the live fight.

These spoken cues play when the matching voice is turned on. For Entangling Roots, the healer reminder says "Dispel soon". For Fel Kindling, the selected healer dispel cue also says "Dispel soon". Fel Kindling alerts that only play a short tone still play just the tone. For Heaven's Wrath, the raid warning says "Bombs soon" and your personal alert keeps its own wording. For Howling Wind, the cue says "Knockback soon" and does not give a gathering spot. For Boiling Scream, the tank mitigation cue says "Raid damage". Voices you have turned off stay off.

Crushing Brambles is still identified by a readable caster and spell ID, and the timer bar remains. At the expected time, tanks and damage dealers hear a short tone while healers hear Healers get ready. The action text updates only after the cast is confirmed as successful. Tanks and damage dealers then hear Break the brambles and healers hear Heal trapped to full. Each wave is confirmed only once. If the healer prep call has already played within the last 2 seconds, it is not repeated. Your settings and alert priority still apply.

New installs using the shared raid layout place Segmented Bar above the boss cast bar and Countdown Ring below it. The two work independently and Emphasized bars stay put. Saved positions and sizes are kept. To realign both, leave combat, open Appearance in /fra and turn on Use shared raid layout and Solid boss cast bar. Click Move countdowns near boss cast, then choose Done or Cancel. Damage target suggestions now appear above the icon. Use /fra test to preview.

/fra Appearance includes two modules, Countdown Ring and Segmented Bar, both on by default. Use /fra unlock to move them and /fra test to preview them out of combat. Each one can be scaled and reset separately. The four wall segments mark expected impacts, while the orb bar shows cast progress. A ~ means the time is estimated and does not mean the aura is still active. The ring and bar follow the centre text setting for each ability. Extra sounds are off by default, and turning them off does not affect your existing warnings. A display normally requires a publicly available caster, ability ID and timing, but some rings can appear without a readable ID when reliable timing or channel evidence supports them. If no cancel event is received, an estimated display may stay up until its expected end. Your original timers remain in place.

On Nythus the Dreambound, DPS players may see a ten second vulnerability ring starting 30 seconds after Unstable Dream is confirmed complete. It appears when Dreamless Waking success is not available. This ring is an estimate, so it does not confirm a buff or suggest when to burst. The estimate plays no additional end sound, even with the phase end sound enabled. Use /fra Appearance, Countdown Ring and per ability centre text to adjust it.

Open /fra > Appearance > Team debuff targets to configure the team list. The /fra list command is for diagnostics only. The list covers selected debuffs on 17 encounters and shows up to 6 rows. It normally follows roster order, and a member with multiple icons may take up more than one row. If the game restricts one tracked spell, the whole encounter may fall back to Possible rows or show no list, even for effects that were previously visible. Possible rows are available only on selected encounters in Hyjal and Deeps. They are candidates, not confirmed matches, and can include unrelated effects such as secondary curses. A root candidate may disappear after 3 seconds, before the player is released. On The Wild King, the fixate effect is shown only when the spell is identified exactly. A listed debuff does not mean an immediate dispel is needed.

Forever Raid Alerts now saves pull and break timer diagnostics locally and automatically, with no setup required. Type /fra log to view recent requests, events, rejection reasons and audio calls. The log cannot confirm that teammates received a timer or that an alert was actually displayed or heard.

Open /fra and go to Overview, then Group timers. Use /fra pull 10 for a 10-second pull timer or /fra break 5 for a 5-minute break. Enter 0 with either command to cancel. Only the group leader or an assistant can start timers. If another boss mod is loaded, FRA automatically yields group timers to it. Pull timers show the native game countdown numbers, with an FRA countdown as a fallback. Break timers appear only for players with a compatible addon and are not restored after a reload. This feature does not change any game settings.

The /pull and /break shortcuts are registered only when no other addon is using them, with defaults of 10 seconds for pulls and 5 minutes for breaks. Local preview uses the FRA fallback animation and does not show the game countdown.

Under restrictions, Team debuff targets reuses already bound labels for unchanged members. A member replaced in the same slot may pause until recovery if a safe refresh is not possible. Local diagnostics record each step, including panel display requests, but cannot confirm what actually appears on screen. Player names are not saved.

Fel Kindling alerts now ignore cast starts that are clearly identified as another ability or source, even when the duration looks similar. Predictions made without an identifying number may still be inaccurate, so please treat them as estimates and keep watching the encounter.

In Council of Thorns, the scheduled Tranquility warning says Interrupt soon for both narrow and wide windows. When the cast is confirmed, only the centre text updates and no second mechanic audio plays. If confirmation arrives before the warning, that round has no mechanic voice. Unrelated cast tones still behave as before. DPS may also see a silent ring of about 10 seconds on Baelin when his model changes near the expected stun and the source is supported. This ring is an estimate of his vulnerability and is not advice to use burst cooldowns. A matching actual success takes precedence but does not extend an active estimate. If your role is temporarily unknown, the estimated Nythus ring can appear with its remaining time once your role becomes available. Fire vulnerability and bramble groups have no new voice prompts. Clears any Tranquility interrupt preparation text still showing after its expected timer bar runs out when the addon can match an interrupt or the end of the channel to that cast, while keeping sounds and later timers.

WoW FRA records diagnostics automatically on your own computer, with no setup and no uploads. The log covers personal debuff icons, the team list, DBM handover, boss frames, target advice, cast bars, timers, skill icons and sound registration and fallback. Type /fra log after combat to review it. The log shows what the addon did, but it cannot prove that an alert was seen or heard.

Forever Raid Alerts (FRA) gives you role-specific timers, on-screen ability names and icons, personal debuff alerts and tank swap warnings in Hyjal Summit, The Barrow Deeps and Onyxia’s Lair. No DBM or voice pack is required.

The centre display shows the ability name and its icon when available. A ~ means the timing is an estimate. For some raid mechanics, a short action appears beside the ability by default. If space is tight, only the ability name and any available icon are shown. To turn actions off, open Appearance in /fra and disable Show response actions at screen centre. Use /fra test to see a preview. Actions can still appear when alerts are set to sound only. When a confirmed cast closely follows its early warning, sometimes only the early warning is shown.

Use /fra and open Appearance to enable or disable additional player debuffs. Candidates in the team list may include other effects. In Standard with extra on, Hyjal Summit and The Barrow Deeps can show all sources, even class debuffs, if exact filtering is restricted. Extra off excludes player and pet effects. DBM icons hide only when FRA is ready. The Well debuff can appear in both the personal bar and the Well fallback.

Use /fra for settings, /fra test to preview and /fra unlock to move. The interface supports English, Simplified and Traditional Chinese.

In /fra > Sounds > Voice pack, pick Mandarin Female A (firm), Mandarin Female B (calm), Mandarin Male (steady) or English. All are bundled and AI-generated. Tones only is not mute.

On confirmed taunt calls, a double chime replaces speech when speech is disabled or the game won't register the voice file. If the double chime can't be registered either, FRA plays the game's built-in emergency tone. Estimated tank swaps never use the double chime. To hear it in advance, click Play swap chime in Sounds. In Sounds, co-tank debuff alerts now show Gained or Stack added by the spell name, and the two Jagged Wounds options work independently of each other. When the other tank gains a stack of Phasic Rend, you'll hear the cue "Tank swap soon", or a warning tone if you're using tones only. Treat it as a heads-up and follow your raid's swap plan.

External and Auto become Mandarin Female A on Chinese clients, English elsewhere. Built-in and Tones only choices stay.

Timers are estimates. Recognition can be restricted. Debuff sound changes in combat apply afterward. If alerts duplicate, disable the matching DBM raid module. Use /fra list in combat, /fra log afterward. No records upload automatically.

In WowUp Forever, choose Install from URL and paste this repository's URL. You can also download the latest zip ending in -forever.zip and extract it to Interface/AddOns.

**WowUp**　`https://github.com/ufolyx-niper/ForeverRaidAlerts`

<details>
<summary>战斗记录 · 戰鬥記錄 · Combat records</summary>

`/fra collect` 只记录，关闭提醒。用 `/fra collect off` 恢复。记录不保存玩家姓名或聊天内容，不会自动上传。复制文件前请先输入 /reload 或正常退出游戏。

`/fra collect` 僅記錄，停用提醒。輸入 `/fra collect off` 恢復。記錄不含玩家名稱或聊天內容，不會自動上傳。複製檔案前請先輸入 /reload 或正常結束遊戲。

Use /fra collect to disable alerts and record only. Use /fra collect off to restore alerts. Combat records contain no player names or chat text. Type /reload or exit the game normally before copying the combat records file.

`_forever_/WTF/Account/<account>/SavedVariables/ForeverRaidAlerts.lua`

</details>

<details>
<summary>技能清单和历史实测 · 技能清單與歷次實測 · Supported raids and abilities</summary>

<!-- status:begin -->
状态说明：黑石塔上层的达基萨斯将军和比斯巨兽各实测 1 场，海加尔山的 8 名首领（3337 至 3341、3344 至 3346）和奥妮克希亚已用 1.6.4 实测。1.6.5 的改动只经过记录回放，尚未实战。1.6.6 的深穴九个首领只按公开战斗记录和本机历史日志核对，尚未实战。其余各项尚未实战。General Drakkisath and The Beast in Upper Blackrock Spire have been tested in one fight each. Eight encounters of Hyjal Summit (3337 to 3341, 3344 to 3346) and Onyxia have been fought with 1.6.4. The changes of 1.6.5 have only been checked with replays of recorded fights. The nine Barrow Deeps encounters of 1.6.6 have only been checked against public combat logs and an earlier local log. All other items below are untested in real fights.

下方早期版本的提示原文仅作历史记录。中央提示可附带简短动作，~ 表示预计。
Examples in earlier release notes are kept as a historical record only and do not describe current behaviour.

### 海加尔山首领 Hyjal Summit encounters

| 编号 ID | 首领 Encounter | 预计条 Expected bars |
|---|---|---|
| 3337 | 班达拉尔 Bandalar | Force of Nature [循环 repeating] [语音 voice: TANK mobsoon，DAMAGER mobsoon；其余职责无声 the other roles are silent]、Entangling Roots [随 follows: Force of Nature] [语音 voice: HEALER dispelnow / 内置音 built-in sound；其余职责无声 the other roles are silent]、Heaven's Wrath [随 follows: Force of Nature] [语音 voice: scatter / scattersoon]、Wild Slash [预计 9 次 9 times] [语音 voice: TANK slamincoming；其余职责无声 the other roles are silent] |
| 3338 | 老暮暗潜伏者 Old Gloomlurker | Beseech the Mists [循环 repeating] [语音 voice: TANK mobsoon，HEALER aesoon，DAMAGER mobsoon；其余职责无声 the other roles are silent]、Revitalizing Mist [随 follows: Beseech the Mists]、Mournful Blow [循环 repeating] [语音 voice: TANK pushbackincoming；其余职责无声 the other roles are silent]、Gruesome Wail [预计 10 次 10 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: aesoon] |
| 3339 | 迷时军团 Time-Lost Battalion | Add wave [循环 repeating] [语音 voice: TANK mobsoon，DAMAGER mobsoon；其余职责无声 the other roles are silent]、Fel Kindling [预计 2 次 2 times] [开启试用识别后重排 re-planned when recognised (trial)] [提前预告为提示音 / early warning tone] [语音 voice: HEALER dispelnow / 内置音 built-in sound，ALL scatter / scattersoon]、Metamorphosis [预计 2 次 2 times] [开启试用识别后重排 re-planned when recognised (trial)] [提前预告为提示音 / early warning tone] [语音 voice: HEALER aesoon，ALL scatter / scattersoon]、Metamorphosis ends [预计 2 次 2 times] [开启试用识别后重排 re-planned when recognised (trial)] [提前预告为提示音 / early warning tone] [语音 voice: swapsoon]、Basaltus enters [预计 1 次 1 times] [提前预告为提示音 / early warning tone · TANK/DAMAGER]、Mountain's Curse [预计 1 次 1 times] [开启试用识别后重排 re-planned when recognised (trial)]、Astraea enters [预计 1 次 1 times] [提前预告为提示音 / early warning tone · TANK]、Prismatic Aegis [预计 3 次 3 times] [开启试用识别后重排 re-planned when recognised (trial)] [提前预告为提示音 / early warning tone]、Vaelorian returns [预计 1 次 1 times] [提前预告为提示音 / early warning tone · TANK]、Boulder Toss [仅在认出时提示 Shown only when recognised] [语音 voice: frontal]、Avalanche Wave [仅在认出时提示 Shown only when recognised] [语音 voice: pushbackincoming]、Next avalanche [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)]、Next boulder [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)]、Prismatic Aegis [仅在认出时提示 Shown only when recognised] [语音 voice: TANK attackshield / phasechange，HEALER aesoon，DAMAGER attackshield / phasechange；其余职责无声 the other roles are silent] |
| 3340 | 希尔维斯翠丝·暮歌 Sylvestris Dusksong | Charged Shot [预计 4 次 4 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK slamincoming；其余职责无声 the other roles are silent]、Charged Shot [仅在认出时提示 Shown only when recognised] [语音 voice: TANK defensive / 内置音 built-in sound；其余职责无声 the other roles are silent]、Ricochet [预计 6 次 6 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: scatter / scattersoon]、Two bosses [预计 1 次 1 times] [提前预告为提示音 / early warning tone]、Ruination [预计 12 次 12 times] [开启试用识别后重排 re-planned when recognised (trial)]、Storm Leap [预计 17 次 17 times] [开启试用识别后重排 re-planned when recognised (trial)] [提前预告为提示音 / early warning tone] [语音 voice: scatter / scattersoon]、Lightning Aura [预计 1 次 1 times] [开启试用识别后重排 re-planned when recognised (trial)] [提前预告为提示音 / early warning tone] [语音 voice: scatter / scattersoon] |
| 3341 | 阿娜拉·寒风 Anara Chillwind | Astral Bulwark [循环 repeating] [语音 voice: aesoon]、Lunar Cascade [循环 repeating] [语音 voice: pushbackincoming]、Lunar Mark [预计 6 次 6 times] [开启试用识别后重排 re-planned when recognised (trial)]、Lunar Fire [预计 4 次 4 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK swapsoon；其余职责无声 the other roles are silent]、Starfall [预计 6 次 6 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: keepmove]、Umbral Mark [预计 4 次 4 times] [开启试用识别后重排 re-planned when recognised (trial)]、Umbral Fire [预计 4 次 4 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK swapsoon；其余职责无声 the other roles are silent]、Singularity [预计 2 次 2 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: runout] |
| 3342 | 长者敏德雷尔 Elder Minderel | Glaive [预计 1 次 1 times] [语音 voice: scatter / scattersoon]、Lucent Beam [预计 4 次 4 times]、Debilitate [预计 8 次 8 times] [语音 voice: aesoon]、Lunar Rage [预计 2 次 2 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: runaway]、Druid of the Claw wave [循环 repeating] [语音 voice: TANK bigmobsoon，DAMAGER bigmobsoon；其余职责无声 the other roles are silent]、Cyclone [仅在认出时提示 Shown only when recognised] [语音 voice: runaway]、Cyclone [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: wwsoon]、Prismatic Affliction [仅在认出时提示 Shown only when recognised] [语音 voice: HEALER dispelnow / 内置音 built-in sound；其余职责无声 the other roles are silent]、Faerie Fire [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK 提前预告为提示音 / early warning tone；其余职责无声 the other roles are silent]、Moonfire [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: aesoon]、Crystal [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: DAMAGER dpshard / phasechange；其余职责无声 the other roles are silent] |
| 3343 | 追踪者静风 Tracker Stillwind | Serrated Barb [预计 9 次 9 times]、Multi-Shot [开场 6 次，之后按周期续排至约 310 秒 opening 6 times, then repeats on the cycle to about 310 s] [语音 voice: frontal]、Howling Wind [开场 4 次，之后按周期续排至约 364 秒 opening 4 times, then repeats on the cycle to about 364 s] [语音 voice: movecenter]、Frost Armament [预计 3 次 3 times] [语音 voice: phasechange]、Fire Armament [预计 2 次 2 times] [语音 voice: phasechange]、Freezing Arrow [预计 8 次 8 times] [语音 voice: watchstep，预计播准备音，确认仅文字 / Freezing Arrow uses voice for scheduled warnings only and shows text only for confirmed casts]、Pierce Armor [预计 5 次 5 times] [语音 voice: TANK swapsoon；其余职责无声 the other roles are silent]、Enrage [预计 1 次 1 times] [提前预告为提示音 / early warning tone · TANK/HEALER] |
| 3344 | 腐朽古树 Ancient of Decay | Putrefaction [循环 repeating] [语音 voice: watchstep]、Spore Explosion [随 follows: Putrefaction] [语音 voice: runout]、Putrid Strike [预计 3 次 3 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK slamincoming；其余职责无声 the other roles are silent]、Mycosis [预计 3 次 3 times] [开启试用识别后重排 re-planned when recognised (trial)]、Rotting Breath [预计 3 次 3 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: breathsoon] |
| 3345 | 深渊者加拉里斯 Gharalis the Abyssal | Rotting Spit [预计 4 次 4 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: watchstep]、Boiling Scream [预计 3 次 3 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK defensive / 内置音 built-in sound，HEALER aesoon；其余职责无声 the other roles are silent]、Reeking Miasma [预计 3 次 3 times] [开启试用识别后重排 re-planned when recognised (trial)]、Vicious Bite [预计 3 次 3 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK slamincoming；其余职责无声 the other roles are silent]、Kathris appears [仅在认出时提示 Shown only when recognised] [语音 voice: phasechange]、Gharalis revives [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK swapsoon，DAMAGER dpshard / phasechange；其余职责无声 the other roles are silent] |
| 3346 | 鬼影缠身的卡斯里斯 Kathris the Haunted | Shrouding Bolt [预计 2 次 2 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK slamincoming；其余职责无声 the other roles are silent]、Shriek [预计 4 次 4 times] [开启试用识别后重排 re-planned when recognised (trial)] [预计只出条，识别起手后尝试打断提示 / Predicted timer bar, with one interrupt cue attempted when recognized]、Haunt [预计 1 次 1 times] [开启试用识别后重排 re-planned when recognised (trial)]、Tortured Mind [预计 1 次 1 times] [开启试用识别后重排 re-planned when recognised (trial)]、Haunt [仅在认出时提示 Shown only when recognised] [语音 voice: aesoon]、Next Soul Tether [预计 1 次 1 times] [开启试用识别后重排 re-planned when recognised (trial)] |
| 3347 | 荆棘议会 Council of Thorns | Tranquility [前 15 次后循环 / repeats after 15] [语音 voice: interruptsoon，预计播准备音，确认仅文字 / Tranquility uses voice for scheduled warnings only and shows text only for confirmed casts]、Hurricane [循环 repeating] [语音 voice: runout]、Mass Insect Swarm [前 7 次后循环 / repeats after 7] [语音 voice: aesoon]、Force of Nature [循环 repeating] [语音 voice: TANK mobsoon，DAMAGER mobsoon；其余职责无声 the other roles are silent]、Empowering Roar [循环 repeating] [语音 voice: moveboss]、Tiger's Fury [循环 repeating] [仅猎人语音和大字，坦克与治疗只看条 / hunter call and message, bars only for tanks and healers]、Cheetah Form [循环 repeating] [语音 voice: TANK phasechange；其余职责无声 the other roles are silent]、Ferocious Bite [随 follows: Cheetah Form] [语音 voice: TANK slamincoming；其余职责无声 the other roles are silent]、Bear Form [循环 repeating]、Maul [随 follows: Bear Form] [语音 voice: TANK slamincoming；其余职责无声 the other roles are silent]、Rip [循环 repeating]、Barkskin [前 16 次后循环 / repeats after 16]、Stun [循环 repeating] [提前预告为提示音 / early warning tone · DAMAGER] |
| 3348 | 缚梦者尼苏斯 Nythus the Dreambound | Emerald Lightning [预计 22 次 22 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: scatter / scattersoon]、Breath of Decay [预计 19 次 19 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: breathsoon]、Crushing Brambles [前 7 次后循环 / repeats after 7] [语音 voice: TANK 提前预告为提示音 / early warning tone → killmob，HEALER aesoon，DAMAGER 提前预告为提示音 / early warning tone → killmob；其余职责无声 the other roles are silent]、Unstable Dream [预计 1 次 1 times] [语音 voice: phasechange]、Unstable Dream [仅在认出时提示 Shown only when recognised] [语音 voice: phasechange]、Dreamless Waking [预计 1 次 1 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: DAMAGER dpshard / phasechange；其余职责无声 the other roles are silent] |
| 3349 | 荒野之王 The Wild King | Savage Slam [识别后排 planned after a recognition] [语音 voice: watchstep]、Shapeshift [预计 6 次 6 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: phasechange]、Form ability [随 follows: Shapeshift] [语音 voice: specialsoon]、Dreamfall [预计 1 次 1 times] [开启试用识别后重排 re-planned when recognised (trial)] [提前预告为提示音 / early warning tone]、Convoke the Spirits [预计 1 次 1 times] [开启试用识别后重排 re-planned when recognised (trial)] [提前预告为提示音 / early warning tone]、Wild Form [仅在认出时提示 Shown only when recognised] [语音 voice: phasechange]、First Chain Lightning soon [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: scatter / scattersoon]、Assimilation [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK moveboss，HEALER watchstep，DAMAGER watchstep；其余职责无声 the other roles are silent] |

### 深穴首领 The Barrow Deeps encounters

| 编号 ID | 首领 Encounter | 预计条 Expected bars |
|---|---|---|
| 3483 | 悲伤之井 Well of Sorrow | Power Overwhelming [预计 11 次 11 times] [语音 voice: scatter / scattersoon]、Summon Tears [预计 8 次 8 times] [语音 voice: mobsoon]、Merciless Flood [预计 12 次 12 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: aesoon]、Hydraulic Press [预计 17 次 17 times]、Berserk [预计 1 次 1 times] |
| 3484 | 阿梅斯拉克斯 Amethrax | Geode Pulse [预计 10 次 10 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: aesoon]、Amethyst Attunement [预计 5 次 5 times] [开启试用识别后重排 re-planned when recognised (trial)]、Crystal Breaker [预计 14 次 14 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK defensive / 内置音 built-in sound；其余职责无声 the other roles are silent]、Amethyst Expulsion [预计 5 次 5 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: keepmove]、Unstable Amethyst [预计 10 次 10 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: watchstep] |
| 3485 | 萨亚德的折磨 Torment of the Sayaad | Out With a Bang [预计 20 次 20 times] [语音 voice: scattersoon]、Primal Attraction [预计 15 次 15 times] [语音 voice: TANK findmc，DAMAGER findmc；其余职责无声 the other roles are silent]、Passion Nova 1 [预计 29 次 29 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: HEALER aesoon；其余职责无声 the other roles are silent]、Passion Nova 2 [预计 29 次 29 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: HEALER aesoon；其余职责无声 the other roles are silent]、Ravish 1 [预计 46 次 46 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK slamincoming；其余职责无声 the other roles are silent]、Ravish 2 [预计 44 次 44 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK slamincoming；其余职责无声 the other roles are silent] |
| 3486 | 长者纠爪 Elder Tangleclaw | Summon Totem [预计 8 次 8 times] [开启试用识别后重排 re-planned when recognised (trial)] [提前预告为提示音 / early warning tone · DAMAGER]、Chain Lightning [预计 22 次 22 times] [开启试用识别后重排 re-planned when recognised (trial)]、Summon Fire Totem [仅在认出时提示 Shown only when recognised] [语音 voice: attacktotem / 内置音 built-in sound]、Totems appeared [仅在认出时提示 Shown only when recognised] [语音 voice: attacktotem / 内置音 built-in sound]、Totemic Resurgence [仅在认出时提示 Shown only when recognised] [语音 voice: TANK defensive / 内置音 built-in sound，HEALER aesoon，DAMAGER attacktotem / 内置音 built-in sound；其余职责无声 the other roles are silent]、Summon Water Totem [仅在认出时提示 Shown only when recognised]、Summon Wind Totem [仅在认出时提示 Shown only when recognised] [语音 voice: TANK defensive / 内置音 built-in sound；其余职责无声 the other roles are silent] |
| 3487 | 德利纳尔·歌木 Del'lynar Songwood | Arcane Orb [预计 12 次 12 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK swapsoon，ALL watchorb]、Inexorable Advance [预计 6 次 6 times] [开启试用识别后重排 re-planned when recognised (trial)] [提前预告为提示音 / early warning tone] [语音 voice: chargemove]、Runic Tempest [预计 7 次 7 times] [开启试用识别后重排 re-planned when recognised (trial)]、Arcane Cascade [预计 16 次 16 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: watchstep] |
| 3488 | 翁布里诺斯 Umbrinoth | Infernal Slash [预计 27 次 27 times] [开启试用识别后重排 re-planned when recognised (trial)] [提前预告为提示音 / early warning tone] [语音 voice: gathershare / soakincoming]、Marks of the Legion [预计 14 次 14 times] [语音 voice: scattersoon]、Infernal Call [随 follows: Marks of the Legion]、Rain of Chaos [预计 17 次 17 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: ALL aesoon]、Nether Tear [预计 3 次 3 times]、Nether Tear [仅在认出时提示 Shown only when recognised] [语音 voice: newportal]、Might of the Legion [预计 1 次 1 times] [语音 voice: mobsoon]、Cave In [预计 1 次 1 times]、Cave In casting - stun incoming [仅在认出时提示 Shown only when recognised] [语音 voice: stunsoon]、Berserk [预计 1 次 1 times]、Imp Summon [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK mobsoon，DAMAGER mobsoon；其余职责无声 the other roles are silent] |
| 3489 | 恐网者卡利斯 Khalith the Dreadspinner | Ruinous Blight [预计 13 次 13 times] [语音 voice: aesoon]、Dreadful Pierce [预计 21 次 21 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: defensive / 内置音 built-in sound]、Fixate [预计 16 次 16 times] [开启试用识别后重排 re-planned when recognised (trial)]、Coiled Gallows [仅在认出时提示 Shown only when recognised] [语音 voice: DAMAGER killmob / mobsoon；其余职责无声 the other roles are silent] |
| 3490 | 索尼娅·暗影之谷 Sonya Darkhallow | Enveloping Shadows [预计 3 次 3 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: HEALER aesoon，ALL phasechange]、Shadow Barrage [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: watchstep]、Forceful Kick [预计 15 次 15 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK slamincoming；其余职责无声 the other roles are silent]、Fan of Knives [预计 13 次 13 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: HEALER aesoon；其余职责无声 the other roles are silent]、Mark of the Raven [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] [提前预告为提示音 / early warning tone] [语音 voice: beamincoming]、Avatar of Vengeance [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK mobsoon，HEALER aesoon，DAMAGER mobsoon；其余职责无声 the other roles are silent] |
| 3491 | 寒嚎 Chillhowl | Rime Slam [预计 18 次 18 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: slamincoming]、Snowlder Toss [预计 10 次 10 times] [开启试用识别后重排 re-planned when recognised (trial)]、Snowlder Toss [仅在认出时提示 Shown only when recognised] [语音 voice: watchstep]、Stalagmite Upheaval [预计 20 次 20 times] [开启试用识别后重排 re-planned when recognised (trial)]、Frigid Squall [预计 4 次 4 times] [开启试用识别后重排 re-planned when recognised (trial)]、Furious Smash [预计 4 次 4 times] [开启试用识别后重排 re-planned when recognised (trial)] |

深穴（地图 3052）九个首领都有预计计时条。1.7.7 在原有 195 场公开记录和 7 场本机日志的基础上，又核对了 134 场公开记录。部分轮次只出计时条，读条识别可调整后续时间。翁布里诺斯的多门、塌方和狂暴均为预计，请以实际施法为准。深穴的读条识别尚未在游戏内实测。恐网者卡利斯的搭档 Broodweaver Arrax 沿用英文名。
All nine Barrow Deeps encounters (map 3052) have estimated timers. Version 1.7.7 adds 134 public fights to the original 195 public and 7 local fights used for comparison. Some rounds only show a bar. Cast recognition can adjust later timers. The simultaneous rifts, Cave In and Berserk on Umbrinoth are estimates. Watch for the actual casts. Recognition has not yet been tested in game in this raid. Broodweaver Arrax keeps its English name.
### 奥妮克希亚的巢穴首领 Onyxia's Lair encounters

| 编号 ID | 首领 Encounter | 预计条 Expected bars |
|---|---|---|
| 1084 | 奥妮克希亚 Onyxia | Deep Breath [仅在认出时提示 Shown only when recognised] [语音 voice: breathsoon]、Guards ignite weapons [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)]、Guards Shock Nova [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] |

奥妮克希亚（1084）有本人恐惧语音（低沉咆哮 22686，开启该提醒时优先使用内置语音 fearyou，选择仅提示音或关闭减益人声时使用个人危险音），首领战已用 1.6.4 实测 1 场。1.6.5 起，战斗中认出深呼吸时显示大字并播放语音；认出开场后的第一次火球术后，预计巢穴守卫点燃武器和冲击新星的时刻；认出落地后的 1.5 秒读条后停止预计。
When Bellowing Roar (spell ID 22686) from Onyxia (1084) lands on you, FRA plays the fearyou voice cue if voice is enabled, or your personal warning tone otherwise, as long as sound is enabled. The encounter has been fought once with 1.6.4. From 1.6.5 on, a Deep Breath that is recognised shows large text and plays a voice clip. The first Fireball that is recognised plans when the lair guards ignite their weapons and cast Shock Nova, and the 1.5 second cast after she lands ends that plan.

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
| 3346 | 鬼影缠身的卡斯里斯 Kathris the Haunted | 破碎之魂 Shattered Souls（识别后 4.7 至 5.4 秒 4.7 to 5.4 s after the match） | TANK killspirit，DAMAGER killspirit；其余职责无声 the other roles are silent |
| 3346 | 鬼影缠身的卡斯里斯 Kathris the Haunted | 疾病风险 Malady risk（识别后 14.7 至 31.5 秒 14.7 to 31.5 s after the match） | TANK killspirit，HEALER aesoon，DAMAGER killspirit；其余职责无声 the other roles are silent |

预计条按开怪时间推算；识别提示不推算，只在游戏事件到达的先后与间隔符合已知形状时出现，已在 1.6.4 的 3 场卡斯里斯战斗中使用，8 次灵魂束缚认出 6 次。形状只用事件类型、单位记号和到达时刻，不读取任何受保护的值。设置页的试用项"鬼影缠身的卡斯里斯：按事件形状识别灵魂束缚并提示"可关闭，关闭时只记录不提示。识别后立即显示“准备灵魂”和 30 秒条，约 1.3 秒后播放语音，开场的预计条随即取消；识别后 4.7 至 5.4 秒预计破碎之魂出现（偏移来自公开记录中读条开始后 8.0 至 8.1 秒出现，本机日志没有单独核对出现时刻），到时显示大字“打灵魂”并播放语音，这一项只在形状识别开启时出现。
A recognition prompt is not predicted from the pull clock. It appears only when the order and spacing of game events match a known shape. It was used in 3 fights against Kathris the Haunted with 1.6.4 and recognised 6 of 8 Soul Tethers. The shape uses event types, unit tokens and arrival times, and never reads a protected value. The trial item "Kathris the Haunted: recognise Soul Tether from the shape of its events" in the settings turns it off; while off the match is only recorded. A match shows the large text "Souls soon" and a 30 second bar, plays the voice clip 1.3 seconds later and cancels the opening expected bars of that encounter. The Shattered Souls are expected 4.7 to 5.4 seconds after the match (the offset comes from public records that put them 8.0 to 8.1 seconds after the cast starts; the local logs do not check the moment they appear); at that time the large text "Kill souls" and a voice clip follow. This item appears only while the shape recognition is on.

1.6.0 新增两项战斗中识别，均为试用功能，1.6.2 起默认开启。以下团本识别规则尚未在团本实测。可在“记录与试用功能”页关闭“读条识别”和“团员受伤识别”。“读条识别”开启后，认出寒嚎（3491）的寒冷风暴开始引导时，立即显示大字并播放 `runout` 语音。首次确定引导开始时刻，须在此前 15 秒内收到过首领的读条信息。此后两次引导须相隔约 50 至 51 秒，或为这一间隔的 2 倍或 3 倍。满足条件时，重排寒冷风暴、暴怒打击、雪球投掷、白霜猛击和石笋隆起的后续预计。不满足条件时，大字和语音照常，保留原有预计。1.0 秒的读条认作白霜猛击，并重排后续预计。超过 1.25 秒的读条认作雪球投掷，立即提醒躲开。长者纠爪（3486）开始读条时，重排闪电链的预计。同一时刻新出现至少两个尚未进入战斗的非首领单位姓名板时，提示图腾出现。开战 65 秒后同时出现至少三个这样的姓名板，或 10 秒内连续出现两组时，提示图腾复苏。非首领单位开始引导时，提示风之图腾。阿梅斯拉克斯（3484）的技能按读条时长识别，两种约 3 秒的读条按各自的施放周期区分。认出后，重排晶簇脉冲、紫晶调和、水晶破坏者、紫水晶爆发和不稳定的紫水晶的后续预计。恐网者卡利斯（3489）约 2 秒的读条认作恐怖穿刺，约 1 秒的读条后转入引导认作凝视。4 秒的读条认作盘绕的绞架，读条结束时立即提醒输出转火。萨亚德的折磨（3485）按姓名板区分两名首领，各自约 2 秒的读条认作激情新星，瞬时读条认作迷醉。收不到迷醉的读条信息时，仍按固定时间提醒。德利纳尔·歌木（3487）约 3.5 秒的读条认作奥术宝珠。按与上一次施放的间隔判断是同一对宝珠中的第一次还是第二次，再重排奥术宝珠、无情推进、符文风暴和奥术瀑流的预计。无法判断时，只排奥术宝珠的计时条。翁布里诺斯（3488）的 0.5 秒、1.5 秒和 3.0 秒读条分别认作混乱之雨、狱火挥砍和虚空撕裂。前三道门在对应时段内约 3 秒读条成功后提示。首门后预计两波小鬼。后段多门只给准备提示。新姓名板可确认小怪已参战时，文字区有空位就显示名称，每类每场一次。确认塌方起手时预警团晕，成功后不补报。索尼娅·暗影之谷（3490）和雕像都有 3 秒的读条，按强力踢击、暗影弹幕的施放间隔和姓名板区分。认出笼罩之影时立即提示，重排暗影弹幕、渡鸦印记、强力踢击和刀扇的预计。第三次笼罩之影后预计复仇化身。深渊者加拉里斯（3345）的 Rotting Spit 读条成功后，重排下一次 Rotting Spit 的预计。首领第一次倒地时，取消 Rotting Spit 和 Boiling Scream 的预计，提示卡斯里斯出现，并预计加拉里斯在 33 至 37 秒后复活。第二次倒地清除复活及后续预计，终场穿透哀嚎不单独提醒。“团员受伤识别”用于深穴，1.6.5 起也用于海加尔山的老暮暗潜伏者。悲伤之井（3483）战斗中，同一时刻至少 6 名团员受到冰霜伤害时，认定无情洪水命中，重排后续无情洪水的预计。存活团员不足 6 人时无法认出，保留原有预计。长者纠爪战斗中，团员受到火焰伤害时显示大字“火图腾在场”并播放 `attacktotem` 语音，受到冰霜伤害时提示水之图腾。两种图腾各自在 20 秒内不重复提示。按读条识别需要游戏提供目标、焦点、姓名板等可用单位的事件，无需官方首领框架。识别后重排的提醒仍标明“预计”。关闭两项识别后，深穴九个首领的固定时间表照常运行。索尼娅·暗影之谷的暗影弹幕、渡鸦印记和复仇化身，以及翁布里诺斯首门后的两波小鬼，须先认出相关技能才有预计。
1.6.0 adds two kinds of recognition during a fight. Both are trials and on by default from 1.6.2 on. The raid rules below are untested in real raids. Both switches are on the Records and trials page. With "recognition from boss casts" on: when the Frigid Squall channel of Chillhowl (3491) is recognised, large text and the `runout` voice clip are shown at once. For the first one, a cast event of the boss must have arrived in the 15 seconds before. Later ones must come about 50 to 51 seconds after the one before, or 2 or 3 times that. When the condition holds, Frigid Squall, Furious Smash, Snowlder Toss, Rime Slam and Stalagmite Upheaval are planned again. When it does not, the large text and the clip are shown all the same and the earlier expected times stay. A cast of 1.0 second is taken as Rime Slam and plans the next ones again. A cast longer than 1.25 seconds is taken as Snowlder Toss, with a prompt to dodge at once. For Elder Tangleclaw (3486) every boss cast start plans the bar of the next Chain Lightning again. Two or more new nameplates of units that are not bosses and not in combat, at the same moment, give the prompt that totems appeared. From 65 seconds on, three or more at once, or two groups within 10 seconds, give the Totemic Resurgence prompt. A channel of a unit that is not a boss gives the Wind Totem prompt. For Amethrax (3484) the abilities are named from the cast time, and the two casts of about 3 seconds are told apart by their own cycles. Geode Pulse, Amethyst Attunement, Crystal Breaker, Amethyst Expulsion and Unstable Amethyst are then planned again. For Khalith the Dreadspinner (3489) a cast of about 2 seconds is taken as Dreadful Pierce, and a cast of about 1 second that turns into a channel as Fixate. A cast of 4 seconds is taken as Coiled Gallows; when it ends, damage dealers are told to switch target. In Torment of the Sayaad (3485) the two bosses are told apart by their nameplates. For each of them a cast of about 2 seconds is taken as Passion Nova and an instant one as Ravish. When no event of Ravish arrives, its fixed times stay. For Del'lynar Songwood (3487) a cast of about 3.5 seconds is taken as Arcane Orb. The time since the one before tells whether it is the first or the second of a pair, and Arcane Orb, Inexorable Advance, Runic Tempest and Arcane Cascade are planned again. When that cannot be told, only the bar of Arcane Orb is planned. For Umbrinoth (3488) casts of 0.5, 1.5 and 3.0 seconds are taken as Rain of Chaos, Infernal Slash and Nether Tear. The first three rifts are announced after a successful three-second cast in the corresponding time range. The first rift schedules two imp waves. Later simultaneous rifts have a preparation cue only. The first time a hostile add of each type is identified in combat on a newly appearing nameplate, FRA shows its name once per fight if text space permits. FRA warns about the raid stun from Cave In at cast start, but only if the cast is identified. Sonya Darkhallow (3490) and her effigy both have a cast of 3 seconds. They are told apart by the spacing of Forceful Kick and Shadow Barrage and by the nameplates. Enveloping Shadows gives a prompt at once and plans Shadow Barrage, Mark of the Raven, Forceful Kick and Fan of Knives again; after the third one, Avatar of Vengeance is expected. For Gharalis the Abyssal (3345) a Rotting Spit cast that succeeds re-plans the next Rotting Spit; when Gharalis first falls, the addon cancels the expected times of Rotting Spit and Boiling Scream, announces Kathris and expects Gharalis to revive 33 to 37 seconds later. When Gharalis the Abyssal falls for the second time, FRA clears its timers without an alert because Piercing Wail ends the encounter. "Recognition from damage on group members" works in the Barrow Deeps and, from 1.6.5 on, in the Old Gloomlurker encounter of Hyjal Summit. In Well of Sorrow (3483), when at least 6 group members take frost damage at the same moment, a hit of Merciless Flood is recognised and the later ones are planned again; with fewer than 6 members alive it cannot be recognised and the earlier expected times stay. In Elder Tangleclaw, fire damage on group members shows the large text "Fire Totem is up" and plays the `attacktotem` clip, and frost damage gives the Water Totem prompt, each at most once in 20 seconds. The addon can only recognize a cast when the game sends events for a unit it can use, such as your target, focus or a nameplate. An official boss frame is not required. Planned alerts keep the "Expected" label. With both switches off, the fixed times of all nine encounters of the Barrow Deeps still run. Shadow Barrage, Mark of the Raven and Avatar of Vengeance (Sonya Darkhallow) and the first two imp waves (Umbrinoth) are only planned after a recognition.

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

四套语音均已内置。选择「仅提示音」后保留对应音效。实际换坦指令的提示音为双音，准备换坦使用普通预警音。预计条的到点提示按各机制的语音键播放，方括号内为"窄时键 / 宽时键"：预计范围宽于 3.0 秒时改用宽时键，只有一个键的表示宽窄相同。两次语音请求间隔不足 2.0 秒时，后一次优先级不高于前一次的请求不播放（优先级先看类别：掐点类高于移动类，移动类高于预告类，同类再看严重度）；被压掉或没有语音句子的提醒，大字未显示时补显示大字。玩家关闭语音，或明确关掉该机制的大字时不补。
All four voices are bundled with FRA, so no separate voice pack is needed. Tones only turns speech off but still plays alert tones. Timer sounds play the voice key shown in brackets as "narrow range key / wide range key": a predicted range wider than 3.0 seconds uses the wide key, and a single key means both are the same. A voice request less than 2.0 seconds after the previous one, with a priority not higher than the previous one, is not played (priority is decided by class first: exact-timing above movement above announcement, then by severity). When a sound is skipped, or has no sentence for a wide range, the large text is added if it was not shown. It is not added when the player has turned the voice off or has switched off the large text of that mechanism.

| 团本 Raid | 条数 Entries | 技能编号 Spell IDs |
|---|---|---|
| 奥妮克希亚的巢穴 Onyxia's Lair | 1 | 22686 |
| 海加尔山 Hyjal Summit | 65 | 1250381, 1250387, 1258572, 1258753, 1258971, 1263129, 1263738, 1269404, 1269532, 1269546, 1269555, 1269585, 1269603, 1269624, 1269877, 1270427, 1270650, 1270651, 1271000, 1271351, 1271352, 1271414, 1272606, 1272962, 1272973, 1272982, 1280468, 1286298, 1286299, 1287976, 1288558, 1288559, 1288560, 1288561, 1288908, 1289126, 1289130, 1289131, 1289133, 1289140, 1289141, 1289433, 1289435, 1289941, 1290729, 1290793, 1291147, 1291383, 1293991, 1294208, 1294273, 1294353, 1294444, 1294620, 1294914, 1298627, 1300821, 1313148, 1313152, 1313153, 1313330, 1315237, 1323243, 1327369, 1331079 |
| 深穴 The Barrow Deeps | 21 | 1292387, 1292397, 1292407, 1292412, 1293537, 1295651, 1295687, 1295704, 1295722, 1295767, 1295767 (移除 / Off you), 1295809, 1297904, 1301177, 1305338, 1305343, 1305350, 1306262, 1308207, 1310753, 1311628 |

### 换坦提示音 Tank swap sounds

| 团本 Raid | 减益编号 Spell ID | 触发 Trigger | 语音键 Voice key |
|---|---|---|---|
| 海加尔山 Hyjal Summit | 1258572 | 1 层数增加 stack gained | tauntboss |
| 海加尔山 Hyjal Summit | 1269404 | 0 获得 gained | swapsoon |
| 海加尔山 Hyjal Summit | 1269603 | 0 获得 gained | tauntboss |
| 海加尔山 Hyjal Summit | 1270650 | 0 获得 gained | tauntboss |
| 海加尔山 Hyjal Summit | 1270651 | 0 获得 gained | tauntboss |
| 海加尔山 Hyjal Summit | 1288908 | 0 获得 gained | tauntboss |
| 海加尔山 Hyjal Summit | 1291147 | 1 层数增加 stack gained | swapsoon |
| 海加尔山 Hyjal Summit | 1315237 | 0 获得 gained | tauntboss |
| 深穴 The Barrow Deeps | 1292387 | 0 获得 gained | tauntboss |
| 深穴 The Barrow Deeps | 1298674 | 0 获得 gained | tauntboss |
| 深穴 The Barrow Deeps | 1303673 | 0 获得 gained | tauntboss |
| 深穴 The Barrow Deeps | 1303673 | 1 层数增加 stack gained | tauntboss |

### 减益图标栏 Debuff icon bars

本人减益在全部 PvE 副本内显示，包括小怪和未收录的副本。副坦减益仍限三个团本地图（249、2981、3052），仅坦克职责可见。游戏绘制图标、层数和剩余时间。实际显示待游戏内验证。
In version 1.9.1, personal debuff icons appear in all PvE instances, including trash. Other tank icons appear only in the three supported raids. The game draws the icons, stack counts and remaining time, and this has not yet been verified live.
<!-- status:end -->

</details>

[版本历史 / 更新紀錄 / Releases](https://github.com/ufolyx-niper/ForeverRaidAlerts/releases) · [旧版记录格式 / 舊版記錄格式](https://github.com/ufolyx-niper/ForeverRaidAlerts/blob/033ef8a6da09ff836a371e9d34fe0a2413a4aecb/README.md#记录器)

## 许可 License

保留所有权利，见 LICENSE。All rights reserved, see LICENSE.

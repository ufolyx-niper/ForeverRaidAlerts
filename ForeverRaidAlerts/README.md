# 永恒团本警报 Forever Raid Alerts

版本 1.12.2，适用于 Forever 客户端（Interface 16001）。菜单和提示按客户端语言显示中文或英文。海加尔山的 8 名首领和奥妮克希亚已用 1.6.4 实测。黑石塔上层的达基萨斯将军和比斯巨兽已用 1.6.1 各实测 1 场。深穴九个首领的技能时间根据公开和本机战斗记录调整，1.12.2 尚待实战验证。

## 本版内容

**海加尔山 · 荒野之王**

普通变形的语音和大字在预计变形窗口开始前 5 秒提醒一次。首轮约在开战后 15.1 秒提醒。计时条和后续形态技能的时间不变，原时刻不会再喊一次。实际读条时间会有偏差，预警后请看计时条和首领形态。

沿用语音包的转阶段提示。若与野蛮猛击等紧急提醒相撞，变形语音可能让位，大字仍按原开关显示。看到雷霆蜥蜴再分散，坦克把首领拉离人群。若首领已在读野性形态，忽略普通变形预报。

脱战输入 /fra，在「首领」里选择荒野之王，核对「变形」的声音和大字。新版已做离线回放，尚待实战确认。

### 1.12.1

**海加尔山 · 荒野之王**

- **变形。** 预计条使用通用名称。看到雷霆蜥蜴就分散防闪电链，别等野蛮猛击。坦克把首领带离人群。猛击只有在能确认施法编号和首领时才有单独提示。
- **梦境陨落和万灵之召。** 默认开启读条识别。确认首领且血量可读时，约 88% 提醒准备团减，约 68% 提醒留意灵魂。85% 和 65% 是预计施法血线。灵魂出现后再转火。血量受限或关闭识别时，开战约 23 秒、59 秒各给一次准备提示，慢团可能较早。只按当前血量和现场目标行动。
- **野性形态和同化。** 45% 左右留意长读条。识别到野性形态后撤销后续预计变形和形态技能，提前提示避开绿池。坦克准备把首领拉出去。仅有可靠低血量时可停掉过期预报，无法据此确定绿池时间。
- **设置与限制。** 输入 `/fra`，在「首领」里按机制调节大字和声音。建议保留大字，它也控制对应的血量刻度。若只想减少预报声，可单独关掉该机制的声音。试用识别沿用「记录与试用功能」里的读条识别开关。战中关闭会撤销已接管的预计项。缺失起止事件、匿名读条重叠或信号受限时，可能漏判或误判。进入野性形态后忽略残留的预计变形，继续躲避实际技能。新版仅做过离线回放，实战表现待确认。

### 1.12.0

**团队点名。** 每条按「技能 > 玩家」显示，左侧是图标，名字用职业色，右侧显示可用的剩余秒数。能直接读取时间时，最后两秒的数字变红。同一人中了不同减益时可以占多行。名单总共六行，可能少于六人。按队序显示时，排在前面的队员不一定层数最高。

**候选。** 海加尔山无法精确识别时，标有「候选」的行只表示符合初筛条件。阿娜拉的两种火可为每名已确认的坦克留出两项候选，其余名单每人最多一项候选。请核对游戏显示的技能名和图标。

**团队层数。** 悲伤之井能完整读取全团层数且已设置门槛时，「势不可挡」共用一个标题。层数靠右，色条按当前最高层数等比显示，不代表危险程度。标题旁的 +N 表示还有 N 人达到显示门槛。默认门槛仍为 0，关闭本场团队排名，保留本人保底设置。

**预览。** 脱战后输入 `/fra listtest`，可同时看到点名、候选和层数的示例。实战按当前首领启用对应内容。位置、缩放、行距和开关沿用原有设置。实战可见性待确认。

### 1.11.0

脱战后输入 `/fra`，在「外观与位置」的「团队点名列表」中设置。名单最多六行，保留职业色和原位置。游戏能提供完整信息时显示确认目标。只能由游戏按编号筛选时按队序显示真实图标、层数和时间，无法按层数排名。层数大于一时显示数字。

**海加尔山。** 苍穹之怒、月光之火与黯影之火、真菌感染、夺魂均可显示候选。首次使用此设置时默认开启，已保存的关闭选择继续生效。升级后看不到名单时请核对「允许显示海加尔山候选减益」。候选只按来源、类型或持续时间初筛，可能包含其他技能。两种火的候选限已确认的坦克。请以实际图标和技能名为准，空白不代表无人中招。

**悲伤之井。** 「团队最低层数」默认为 0，关闭本场团队监控。设置 1 至 60 的整数后，只有能完整确认全员减益和层数时，才按层数从高到低列出达到门槛的前六人，同层按队序。原生精确筛选只能按队序，可能包括低于门槛的目标。门槛与行距请在脱战时调整。插件不估算层数，不建议何时清层。

**本人保底。** 井的本人保底默认开启。需要同时开启名单、本人减益栏，且本人筛选为常规。无法可靠列出团队时，在名单位置显示本人效果。标有「候选」时可能包含其他玩家或宠物来源的减益，亮条只对应所在行的实际效果。严格和全部来源模式仍使用原有本人栏。本人保底与团队名单不重叠。

**验证。** 输入 `/fra listtest` 预览示例行，完成或取消后退出。输入 `/fra list` 在本地查看当前显示路径和设置，不会列出姓名。状态不代表实际命中。构建 71542 上已查询的相关编号均按情境受限，预计主要使用海山候选和井的本人保底，实际战斗可见性待验证。

### 1.10.2

团队点名列表中的队员名字按职业着色。无法取得职业或颜色时，名字显示为白色。名单和预览不再逐行显示「试用」，设置页保留试用说明。非精确匹配的行仍标注「候选」。名单位置和已有设置保持不变。

### 1.10.1

团队点名列表的默认位置上移 40 像素（按 1920 × 1080 计算），为人物血条左侧的状态图标留出空间。已保存的位置保持不变。如需使用新位置，脱战后输入 `/fra`，在「外观与位置」中找到「团队点名列表 缩放」，点击该行的「恢复默认」。这会同时恢复名单的默认缩放。

### 1.10.0

#### 团队点名列表（试用）

海加尔山首领战中，名单默认对所有职责开启。支持班达拉尔的苍穹之怒、腐朽古树的真菌感染、阿娜拉的月光之火和黯影之火、卡斯里斯的夺魂。游戏允许精确筛选整组减益时，按团队顺序最多显示六人，每人一项，包含自己。每行显示队员、图标、技能和游戏提供的剩余时间。名单不发声，不能点击选人。

脱战后输入 `/fra`，进入「外观与位置」的「团队点名列表」。选择「预览名单」后拖动示例行，完成或取消位置调整。缩放在同页的位置列表中调整。名单行距、显隐、候选开关和「恢复名单默认设置」在名单区调整。关闭名单不影响本人或副坦减益。要点卡打开时暂停显示名单。


### 其他海加尔山提醒

- 黑棘游侠的箭雨新增本人脚下警报，可在「声音」页关闭。
- 「记录与试用功能」中的读条识别增加野蛮猛击、宁静、祈求迷雾和碾压荆棘。仅在游戏提供可读的技能和来源信息时识别。无法确认时保留原预计，不根据读条长度判断猛击或宁静。
- 首领读条直通在确认月神瀑流和鬼影缠身的引导时显示分段刻度。刻度不发声。名单、刻度和施法识别均待副本实测。

### 1.9.1

进入任何 PvE 副本后，本人减益栏自动启用。单人进本、五人本、团本、小怪和未收录的地图都适用，无需开打首领。野外、主城、战场和竞技场不显示。副坦减益、换坦和首领提醒的范围不变。

首次安装或从 1.9.0 及更早版本更新时，本人筛选自动设为「DBM 常规（默认）」，无需安装 DBM。此前关闭的功能继续关闭。之后手动选择的模式会保留。输入 /fra，在「外观与位置」的「减益图标栏」调整本人筛选，无需切换布局。

常规筛选排除玩家和宠物来源及 DBM 12.1.30 的十项常规排除。补充格仅用于游戏允许按编号筛选的已登记玩家或宠物来源减益。「势不可挡」等本人来源效果仍可能漏显，可选择「全部来源（含本人）」，仍排除上述十项。本人栏就绪、非严格模式且容量足够时，默认临时隐藏 DBM 个人图标，不改 DBM 设置。统一布局有五个基础格，独立布局有八个。游戏内显示和战斗中恢复仍待验证。

### 1.9.0

输入 /fra，进入「外观与位置」。新安装默认使用团本统一布局，升级保留原位置。勾选「使用团本统一布局」后，左侧最多显示两条临近提醒，先到期的在下方。首次进入时亮起约 0.32 秒，可关闭。独立实体首领读条和普通预计条可分别设置。取消勾选可还原旧布局。统一布局的首领框架上下光环均从左端起排，间距计入两排图标。副坦与输出目标按职责分开预览。

### 1.8.11

- 奥妮克希亚的首领血条新增 65% 升空和 40% 落地两道刻度，默认从 68% 和 43% 开始高亮，按职责显示准备提示。
- 40% 后仍可能有火球或深呼吸。等她实际落地，再让坦克接稳。守卫计时和原有语音保持不变。

输入 /fra，打开“首领框架”中的“血量阶段”，可统一调整提前量或关闭提示。刻度位置固定，调整提前量只改变何时高亮。若游戏限制血量显示，可能只剩刻度。若名字和编号都受限，仅凭游戏首领标志判断可能漏标或标错。本版血线提示待副本实测。

### 1.8.10

- 战斗计时条只显示图标、技能名和时间。默认剩 5 秒时突出最多两项，最后 2 秒进一步强调。时间范围较宽的技能留在普通区，用约数提示最早可能施放的时间。
- 输入 /fra，进入“外观与位置”，从“编辑对象”选择普通条或强调条，分别设置宽度、高度、样式和纹理。新安装默认分区，升级保留原选择。
- 笼罩之影等血量触发的阶段改用首领框架的血线提示。识别到转阶段后，暗影弹幕等后续技能继续计时。没有新增报数或语音。

要把强调条移到单独的位置，勾选“单独显示临近强调条”，解锁后拖动。保留合并布局时，两种条的外观仍能分开设置。临近阈值设为 0 可取消强调。带 ~ 的时间是估计值，“随时”表示已进入可能施放的时段。大字中的 ~ 表示预报。阶段提醒需在“首领框架”里启用血量阶段，识别不到首领时可能没有标记。部分机制仍有准备提示，请以实际施法为准。

### 1.8.9

- 海加尔山和深穴的部分首领新增血量刻度。接近预计血线时，首领框架会亮起金边并显示准备提示。
- 默认提前 3 个百分点提醒，可调为 1 至 5 个百分点或关闭。血线不触发额外语音。
- 索尼娅的 75%、50%、25% 都提示准备转阶段。第三次过场结束后，等复仇化身出现再转火。

输入 /fra，进入“首领框架”的“血量阶段”。脱战后可用“预览并拖动”查看布局，“恢复框架默认”会重置整个框架。以 25% 转阶段为例，默认从 28% 开始提示。只在战斗中给能辨认的首领标注，身份不明时可能不显示，游戏限制下可能只有刻度。提示针对预计血线，请以实际施法为准。关联技能关闭大字时，对应血线也关闭。记录与试用功能里的目标记录开关同时控制血量显示诊断，只记录读取权限和显示调用状态，不保存血量。副本效果待实测。

### 1.8.8

- 索尼娅的渡鸦印记改为激光预警。激光追你时持续跑，别穿过人群，其他人避开光束。
- 本人碰到激光时用“快跑”提醒。只有游戏允许确认本人减益时才补大字，碰到激光不代表被锁定。长者敏德雷尔的辉光射线改为提醒躲开。
- 修正索尼娅转阶段和复仇化身的站位说明，以及翁布里诺斯末日印记的驱散说明。保留原有计时和开关。

输入 /fra 打开“首领”。渡鸦印记时间较准时用光束语音预告，时间范围较宽时保留准备提示音。个人减益音由游戏独立触发，受语音包和个人开关影响。大字沿用渡鸦印记的“大字”开关。实际显示和声音仍需副本验证。

### 1.8.7

- 翁布里诺斯的军团印记和混乱之雨提前预警。识别到混乱之雨从读条转为引导时，校准下一轮。狱火挥砍时间不确定时，改用准备提示，避免过早喊人分摊。
- 索尼娅的渡鸦印记时间不确定时，提示留意雕像读条。复仇化身出现前，提醒输出转火和站位。
- 首领观察行与可见的目标或焦点确认相同时，暂时隐藏重复行，切换后保留原位置。虚空撕裂、军团之力和塌方计时条最多提前 45 秒出现。

输入 /fra 可调整计时条提前显示时间。设置短于 45 秒时沿用你的设置。只隐藏重复的“仅观察”行，当前目标和焦点的点击、右键及悬停操作不变。预计时间请以实战施法为准，以上调整已经过回放测试，仍需游戏内验证。

### 1.8.6

- 多首领战中，已确认的首领按名册固定观察位置。一只离开视野，其他已确认的首领不挪位。游戏允许时显示增益和你及宠物施加的减益。
- 修复了当前目标与焦点互相影响的问题。一边读取增益失败，另一边仍会独立检查。
- 在原有记录开关下抽样记录多首领的等级、团队标记、身份依据和增减益读取结果。仅保留少量公开技能编号，不保存姓名和单位唯一标识。实际团本效果待验证。

输入 /fra 打开“首领框架”。开战前选中首领或右键设为焦点，如果当时能确认身份，且此后没有切换该目标或焦点，开战后会尝试沿用它的位置。转身后能否继续显示，取决于游戏是否仍提供该单位。插件不会替你切换目标。只有当前目标、焦点等可操作行支持点击和悬停施法。未确认身份的观察行可能隐藏，离屏再回来时可能换位。关闭“副本首领追踪（试用）”可停用补充观察行，保留目标和焦点。

“记录与试用功能”页沿用原来的记录开关。多首领战的 `probe|prepared` 表示战前匹配的目标和焦点位置，`probe|member` 依次记录单位来源、名册序号、识别依据、等级、标记、游戏首领标志、名字和编号能否读取、增益、本人或宠物的减益。0 为未确认具体身份的首领，横线表示没有匹配。每次每类最多看 8 项，末尾加号表示达到上限。每场最多 40 条成员样本。读不到或没抽到某个效果，不能证明它不存在。

### 1.8.5

- 首领框架会隐藏没有可靠来源的观察行。祖尔法拉克新增按怪物编号识别首领，游戏限制读取时可能仍看不到独立血条。
- 根据五趟战斗记录修正安图苏尔的治疗结界，补充冰柱、热疫等技能。沿用五人本试用开关，游戏提供技能编号时才按编号提醒。没有新增固定倒计时。
- 补充匿名记录，区分没有找到单位、无法确认身份和图标受限。保留当前目标与焦点的悬停施法和右键设焦点。

在游戏里开启敌方姓名板，输入 /fra，进入“首领框架”，确认“五人副本”和“副本首领追踪（试用）”已开启。“仅观察”行不能点击或悬停施法。新版仍需副本实测。

### 1.8.4

- 新增祖尔法拉克 8 个首领战编号，包含敲锣召唤的加兹瑞拉和水占师维蕾萨。
- 金字塔的耐克鲁姆和暗影祭司塞瑟斯、尾王乌克兹和卢兹鲁分别追踪。补充行仅供观察，鼠标悬停施法请用当前目标、焦点或游戏头顶血条。
- 沿用现有副本追踪和五人本试用开关。追踪依赖游戏发出开战事件并提供可用的单位信息，仍需实战验证。

进本前开启敌方姓名板，在 /fra 的“首领框架”中检查“五人副本”和“副本首领追踪”。五人本的技能编号识别仍按原试用设置执行，不提供未经实测的固定技能倒计时。普通小怪和没有独立开战事件的额外敌人仍可用当前目标或焦点查看。

### 1.8.3

- “副本首领追踪（试用）”扩展到已支持的团本和五人本，单首领只显示一条观察行，多首领按各自名单分开显示。
- 切去打小怪时，只要能从头顶血条或队伍目标确认原首领，就继续显示血量与个人减益。五人本也会检查小队成员的目标。
- 保留原追踪开关。标为“仅观察”的行不接受点击和悬停施法，实际副本效果仍需验证。

在 /fra 的“首领框架”中开启副本首领追踪，并在游戏中开启敌方姓名板。当原生首领行不可见时，插件尝试补充显示。名字受限、超出视野或没有队员选中时，可能暂时没有数据。没有图标不代表技能效果已消失。

### 1.8.2

- 荆棘议会新增四位首领的独立追踪（试用）。游戏没有提供可用的首领血条时，尝试通过头顶血条和队伍目标显示各自的血量和个人减益。标有“仅观察”的行不能点击选人或悬停施法。
- 当前目标和焦点保留原有操作。新配置默认关闭坦克目标行，升级保留原有设置。游戏允许时显示团队标记，并优先排列即将结束的个人减益。
- 改进图标初始化失败后的恢复，给异常记录预留位置。实际可见的首领和减益取决于游戏提供的信息，仍需副本实测。

在 /fra 的“首领框架”中开关议会追踪。简体中文和英文客户端支持这份名单。请开启敌方姓名板。观察行不能代替真实的鼠标施法目标，请把鼠标放在当前目标、焦点、可操作的首领血条或游戏头顶血条上。无需开启坦克目标行。玩家切换目标后，若有其他可靠来源，仍可看到原首领的个人减益。无法确认时会清掉旧值。“暂无数据”或图标空白不表示一定要补技能。

### 1.8.1

- 右键点击本插件任一实际血条，即可将该单位设为焦点，当前目标不变。只有在焦点血条上按 Shift + 右键才会清除焦点。
- “右键设为焦点”默认开启，在 /fra 的“首领框架”中可单独关闭，和左键选人互不影响。
- 已有的点击施法绑定可能优先生效。战斗中修改设置，脱战后生效。新版尚待实战验证。

焦点血条未显示时，可输入 `/clearfocus` 清除焦点。关闭右键设置也会关闭组合键清除功能。

### 1.8.0

- 新增首领框架（试用）。在 /fra 的“首领框架”预览和拖动位置，五人本和团本默认开启，野外可单独开启。
- 整条血条都可用于鼠标悬停宏，左键选中。敌方增益与您和宠物施加的减益分开显示，换目标或焦点时刷新。
- 游戏能提供的单位因副本而异，不同来源可能指向同一个敌人。战斗中更改设置会等到脱战生效。目标记录开关同时控制少量匿名框架诊断。新版尚待实战验证。

点“预览并拖动”，把示例血条拖到合适位置，再点“保存位置”。可以调整宽度、高度、名字和图标大小、行距和方向。关闭左键选人仍可试用原来的鼠标悬停宏。框架不会自动选人或施法。队友目标跟随标出的队伍位置，战斗中换人后请核对实际对象。只显示游戏支持的可攻击单位，位置固定，空行不占点击区域。

默认上方是敌方增益，下方是自己和宠物的减益，每列最多四个。显示增益的开关与“外观与位置”共用，单独重置框架不会改动该开关。若游戏限制刷新，图标可能留空、延迟或短暂保留上个目标的效果。不能用空白判断目标没有减伤。“记录与试用功能”中的目标记录开关可关闭框架诊断，无首领记录时最多保留最近 24 条匿名变化。

### 1.7.10

- 修复索尼娅血条重新出现后，把暗影弹幕当成又一次笼罩之影的问题。调整渡鸦印记和开场刀扇提醒。复仇化身只提前提醒准备，等化身出现再转火。
- 歌木后半场若没看到第二颗奥术宝珠读条，会提醒准备躲无情推进。
- 目标辅助会在游戏允许时按技能编号核实增益。读不到状态时，不会认定目标没有减伤，也不会自动切换目标。
- 保留原有设置。已用模拟和战斗记录核对，1.7.10 尚待实战验证。

### 1.7.9

- 修复同一技能前后两轮交接时，上一轮结束会把新计时条一起关掉的问题。
- 悲伤之井的眼泪预告与分散提醒错开。无情洪水进入预计范围后显示“随时”和距预计最晚时间的剩余秒数。请看实际读条再开减伤。
- 调整恐网者卡利斯第二次凝视的预计时间，提前换人时根据读条和引导补充提醒。减少长者纠爪过早提示图腾复苏的情况。
- 游戏允许时，紧急语音会打断本插件刚播放的低优先级语音。保留原有设置。已用战斗记录和模拟测试核对，新版尚未实战验证。

### 1.7.8

- 新增输出目标辅助，默认开启试用。适用于荆棘议会、迷时军团、暮歌、加拉里斯、尼苏斯和索尼娅。
- 游戏支持时显示目标和焦点的增益。只有状态可确认时才建议换目标、破盾或开爆发。空白不代表没有减伤，插件不会替您切换目标。
- 贝林预计昏迷时改用准备音，先看树皮再开爆发。追踪者静风的狂风读条仍需回到中间，删除了无敌停手的错误说明。
- 输入 /fra，在“记录与试用功能”开关试用，在“外观与位置”调整位置和图标。原有设置保留。新版已做模拟测试，尚未在游戏内实测。

可手动把另一个首领设为焦点。目标和焦点各显示最多六个增益，可能包含与输出无关的图标。读不到状态时保留预计提醒。图标由游戏绘制，首次启用或换职责后可能要等到脱战才能显示。解锁位置可预览、拖动、缩放和复位。只采集时不显示也不播放。关闭试用仍可记录判断结果，关闭可读性记录即可停止这部分采集。

### 1.7.7

- 深穴九个首领的计时和提醒已用新增的 134 场公开记录核对。新版尚未在游戏内实测。
- 翁布里诺斯会区分传送门和塌方。补齐后段军团印记，增加多门、小鬼和约 8 分半狂暴的预计提示。多门齐开后约 7 秒和 12 秒各有一波小鬼，看见目标再转火。
- 索尼娅开场第二次刀扇改到约 46 秒，提前转阶段时撤掉旧提示。延长刀扇、强力踢击和渡鸦印记的计时。
- 校准歌木的奥术宝珠、奥术瀑流和无情推进，延长长者纠爪的图腾计时。卡利斯提前换目标时，识别到凝视引导会补大字。
- 更新悲伤之井、阿梅斯拉克斯、萨亚德的折磨和寒嚎的部分预计时间。原有开关保留。

输入 /fra，在“首领”中调整计时条、大字和声音。在“记录与试用功能”中关闭读条识别后，仍保留预计提醒。后段多门的预计提示可能早于实际开门，请先看场上情况。

### 1.7.6

- 荒野之王变形时，先看清形态。雷霆蜥蜴会放闪电链，远离坦克并互相分散。蜘蛛出茧就打，渡鸦要防恐惧。插件没有识别出具体形态，提示会列出相应动作。
- 梦境陨落改为全团提前准备，召唤众灵的准备提示也已提前。计时条保留预计范围，收到提示后请以实际施法为准。
- 缚梦者尼苏斯的荆棘无法被击晕，请立即打掉荆棘救人。修正同一次梦境重复喊话，以及漏掉一次读条后下一轮凋零吐息可能只有计时条的问题。
- 悲伤之井的狂暴预计改为约 5 分钟。更新追踪者静风的治疗要点。

输入 /fra，在「首领」中调整对应技能的计时条、大字和声音。形态技能使用通用准备语音，具体应对看大字。梦境陨落沿用原开关，已手动关闭的项目不会重新打开。首领表情、姓名板和读条信号可能缺失，计时条不代表已经确认施法。深穴和海加尔山的部分旧时间表还需要[12 月 16 日热修](https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-16-2026/2403040)后的实战记录核对。

### 荆棘议会

- 荆棘议会新增「猛虎之怒」。猎人看到贝林·灰叶获得猛虎之怒后，用宁神射击驱散。VV 语音包会说“驱散 BOSS”。坦克和治疗只看计时条，其他输出没有这项提醒。
- 提醒按战斗时间预计，默认提前 10 秒出条，最后 3 秒突出显示。语音不代表已检测到增益。打断梅芙的宁静和驱散贝林的猛虎之怒是两件事。
- 按 12 月 16 日热修后的战斗记录更新飓风和树人的时间。修正猎豹形态重复提示，凶猛撕咬按每组连续三次提醒。

输入 /fra，打开「首领」中的「荆棘议会」，找到「猛虎之怒」。计时条、大字、声音可以分别关闭。猎人可在技能行试听，通用声音列表不提供此专用录音。职业无法读取时不发宁神指令，手动选择输出也不能把其他职业变成猎人。若设置了更短的提前时间或强调时间，沿用较短的值。没有对应语音包时猎人听到紧急提示音。

正常开战后第一次约在第 22 秒，之后约每 70.4 秒一次。先确认首领身上有猛虎之怒，避免对已经驱散的目标浪费宁神射击。首领表情信号并非每次都能收到，插件不以此判断是否已经驱散。飓风约每 48.5 秒出现一次，树人约每 35 秒一波。见[暴雪 12 月 16 日热修说明](https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-16-2026/2403040)。

### 预告和动作提醒

- 迷时军团的第二轮邪能薪火和恶魔变形不再按最早可能时间喊分散。先保留计时条和准备提示，识别到读条完成后再提醒行动。棱彩神盾出现时仍会提醒破盾。
- 希尔维斯翠丝的闪电光环根据双首领同时出现和两次喊话的时间试判。蓄力射击的预警和减伤提示共用一行，保留减伤语音。
- 缚梦者尼苏斯的不稳定之梦在五秒内只播一次相同提醒。长者纠爪的召唤图腾先响提示音，识别到图腾出现再喊转火。
- 对狂怒、梦境陨落、召唤众灵等时间不确定的技能，先用提示音和文字提醒准备。尖啸和狱火挥砍的文字说明了何时打断或分担。

输入 /fra，打开「首领」。预计条保留原来的时间范围。只用提示音的项目可以直接试听，既有提示音又有语音的项目会注明提前预告用提示音，试听播放动作样本。试用识别可在「记录与试用功能」关闭。若没有收到足够的信号，或已经关闭识别，可能只出现准备提示。实战请同时留意首领施法。

### 长者敏德雷尔

- 长者敏德雷尔的月神之怒保留预计条。识别到女猎手持续读条或第一轮引导时才提醒远离，不再按开战后的固定秒数喊跑。没有收到信号时可能只有计时条。
- 进入第二阶段时，根据喊话和读条试着识别第一轮旋风。预计和实际读条共用一行提示，五秒内同一次躲避只响一次。首轮晶化只给预计条。
- 利爪德鲁伊按波次提醒，坦克准备接怪，输出准备集火。被辉光射线击中时提醒躲开，中了月火术时提醒开减伤。
- 敌对目标的减益读取连续三次在第一项就失败时，暂停本场探测。下一场自动重试，不影响本人中招提醒。

输入 /fra，选择「首领」中的长者敏德雷尔。旋风的预计和识别提示分别保留原开关。两者相邻时优先更新文字，预计没有出声时仍可由实际读条补报。「记录与试用功能」中的读条识别沿用原有试用开关。倒地后仍可听到团队提示。

### 声音设置

- 技能提醒不再使用就位确认音。没有对应语音时，普通提醒、技能预告、全团伤害、走位、本人中招和紧急情况各有一种提示音。换坦用紧急音，躲开脚下危险用走位音。
- 输入 /fra，打开「首领」。同一技能有两行声音时，上面是技能提醒，下面是本人中招。两行可分别开关和试听。「声音」页也能试听每条本人中招提醒。已关闭的提醒可以手动试听，原开关保持不变。
- 月光印记和晦暗印记点到自己时去外圈，治疗等队友到外圈再驱散。VV 语音包会提示“快靠边站”。混沌烙印点到自己时会提示“跑开人群”。仅凭预计时间不会说是本人中招。
- 启用五人本按技能编号提醒后，识别到弗雷斯特恩或指挥官玛洛尔对应的可打断读条时可听到打断提醒。原有设置和战斗记录保留。

界面显示的是提醒的意思。不同语音包的用词和语言可能不同。试听播放常用样本，时间还不确定时，实战可能只响预告音。只收集模式下无法试听。关闭语音包仍有提示音，需要静音时请关闭对应行的声音。战斗中修改本人中招提醒，可能要等到脱战才生效。可在「声音」页查看状态。

### 性能记录

- **性能记录。** 输入 /fra，进入「记录与试用功能」中的「插件性能」。默认开启，可随时关闭。摘要列出加载和首次创建设置窗口的耗时、副本内外的脱战采样，以及最近一场记录中的耗时和计时器取消错误。
- **采样方式。** 战斗期间不逐帧采样。插件只在开战和结束时读取自身的性能统计。自动读取的内存是缓存值，不能用来计算本场增长。手动刷新会扫描所有插件，仅限脱战时使用，每 30 秒一次。
- **验证范围。** 本版经过模拟测试和历史战斗记录回放，尚未在游戏内实测。客户端战斗均值的场次归属仍待核实。副本加载方式不变。

### 性能数据的含义

- 加载用时是从插件开始运行到初始化结束经过的时间，可能包含客户端的其他工作，不能当作插件独占的处理器时间。首次打开设置只计算窗口创建时间。进入世界或切换区域后约 5 秒，若仍在原地图且已脱战，记录最近 60 次客户端更新的平均耗时。副本内外各保留本次登录或重载后的最近一份。
- 「超过 5 毫秒」和「超过 10 毫秒」是开战至收尾间，本插件处理超过相应时长的客户端更新次数。两组有重叠，不相加。登录期峰值从登录或重载开始算，不能当作单场峰值。遇到取消计时器报错时记录次数，不能据此判定有任务残留。
- 客户端战斗均值只供参考。战斗短于 5 秒、起止读数相同、结束值为零或缺少必要数据时不显示均值。短横线表示没有可靠读数。可用读数不代表游戏总体帧率。
- 「刷新内存」只显示本插件的结果和刷新时间。自动采样不触发全插件扫描，也不强制回收内存。手动刷新可能短暂增加负担。
- 「查看最近一场记录」可复制性能摘要。场次数据随原有记录保留，最多 40 场。中途关闭、途中才开启、离开副本或结束编号无法确认时，不生成该场的完整性能摘要。关闭后重载仍关闭，全部恢复默认会重新开启。已有战斗记录保留，研究采集与原有识别诊断仍按原设置工作。

## 以往版本

- **技能提醒（1.7.0）。** 某项技能的计时数据出错时，插件会停止该项排期，继续处理其他技能。首领识别启动失败时，仍按可用的固定时间表提醒。
- **战斗结束（1.7.0）。** 插件统一取消本场剩余的战斗计时任务。即使记录器收尾出错，也会继续清理本场状态，避免影响下一次开战。
- **安装与设置（1.7.0）。** 仍只需安装一个插件。已有设置、手动关闭的提醒和战斗记录继续保留。输入 /fra 可查看已登记的首领并试听语音。
- **验证范围（1.7.0）。** 1.7.0 经过故障模拟和历史战斗记录回放，尚未在游戏内实测。

- **计时条重排（1.6.7）。** 仅显示计时条的轮次在重排后保留原有设置。同一轮的预计范围缩小时，已经播过的提醒不会重复，后续轮次仍保留。首领施法得到识别后，按新时间表决定是否显示大字和播放声音。
- **安装与设置（1.6.7）。** 每名首领的数据和识别规则已按副本分开，仍只需安装一个插件。已有设置、手动关闭的提醒和战斗记录继续保留，无需重置。
- **验证范围（1.6.7）。** 1.6.7 已通过历史战斗记录回放和模拟测试，尚未在游戏内实测。

- **深穴九个首领（1.6.6）。** 新增萨亚德的折磨、德利纳尔·歌木、翁布里诺斯和索尼娅·暗影之谷，补充原有五个首领的提醒。九个首领都有计时条、按职责显示的大字和语音，要点卡为每种职责各列三行。恐网者卡利斯和寒嚎改用官方中文名。
- **整场计时条（1.6.6）。** 按 195 场公开战斗记录和本机 12 月 10 日的 7 场战斗日志，排到各首领最长一场战斗结束。按开战时刻固定排出的轮次，样本少于 3 场或预计时间范围宽于 12 秒时，只显示计时条。认出技能后，按实际施放时刻调整后续计时。原本带大字或语音的技能，校准后恢复相应提醒。隐藏首领翁布里诺斯的记录较少，多处时间标为估计。
- **即时提醒（1.6.6）。** 长者纠爪的图腾出现和复苏、恐网者卡利斯“盘绕的绞架”读条结束、翁布里诺斯的传送门出现，以及认出索尼娅·暗影之谷的笼罩之影后，均有即时提醒。较晚才认出笼罩之影时，只调整后续计时。寒嚎的雪球投掷读条时提醒躲开。无法确定寒冷风暴的开始时刻时，保留原有预计。
- **本人减益和换坦提示音（1.6.6）。** 深穴新增 16 条本人减益提示音，共 20 条。阿梅斯拉克斯的锯齿创伤改用换坦语音，新获得和叠层增加时都播放。德利纳尔·歌木和索尼娅·暗影之谷新增换坦提示音。可在声音页逐条关闭。
- **提醒设置（1.6.6）。** 保留已有设置，新增提醒和识别默认开启。可在“记录与试用功能”页关闭“读条识别”和“团员受伤识别”。关闭后，九个首领仍按固定时间表提醒。索尼娅·暗影之谷的暗影弹幕、渡鸦印记和复仇化身，以及翁布里诺斯的召唤小鬼，仅在认出相关技能后才有预计。
- **实战范围（1.6.6）。** 深穴九个首领均未用本版实战。模拟时假定插件能收到所需的战斗信息，游戏内能否收到仍需核实。海加尔山、奥妮克希亚和黑石塔上层的内容与 1.6.5 相同。

- **整场计时条（1.6.5）。** 海加尔山和深穴部分反复施放的技能，原先到战斗后半段就不再显示计时条。本版按公开记录补到有样本的最后一轮，样本少于 3 场的轮次采用估计值。战斗明显长于样本时，后面的轮次仍可能没有计时条。
- **后续技能时间（1.6.5）。** 每次认出技能后，按实际施放时刻重新预计该技能后面各轮的时间。已经提醒过的轮次不再重复播放。迷时军团的山脉诅咒和 Chillhowl 的 Furious Smash 例外，认出相关技能后会按更准的时间再提示一次。部分技能相邻两轮的预计时间有重叠（例如长者敏德雷尔的月火术），后一轮的提示可能在前一轮施放之前出现。
- **读条识别（1.6.5）。** 同一次读条收到两次开始通知时，按第一次计时。首领放弃读条后重新施放时，按后一次计时。修复了卡斯里斯的灵魂束缚因此漏报的问题。
- **月蚀女祭司（1.6.5）。** 根据首次读条判断开场先放月光印记还是月光之火，在星界壁垒和奇点读条后再次校准。月光之火和黯影之火期间，治疗会看到“先别驱散，等坦克跑远”。奇点的语音改为“跑出范围”。
- **灵魂束缚（1.6.5）。** 卡斯里斯新增下一次灵魂束缚的计时条。灵魂到达首领前，提醒坦克和治疗留减伤，提醒输出立刻击杀剩余灵魂。
- **迷时军团（1.6.5）。** 棱彩神盾新增即时提醒，变形结束单独提醒。每次认出投掷巨石或雪崩之浪后，重新预计山脉诅咒的时间，仅提醒治疗。
- **奥妮克希亚（1.6.5）。** 新增深呼吸识别。空中阶段预计巢穴守卫点燃武器和冲击新星的时间，认出落地后的读条后停止预计。
- **海加尔山技能提醒。** 逐项核对并补齐 13 个首领及其小怪的技能提醒，包括换坦、击飞、躲避、驱散、打断、转火和阶段转换。
- **按职责播放语音。** 同一技能可为坦克、治疗和输出分别设置语音。例如班达拉尔施放狂野挥砍时，坦克听重击预警，输出和治疗只看计时条和大字。
- **计时条显示时间。** 海加尔山本次新增和调整的部分计时条最多提前 25 秒出现。设置的提前量不足 25 秒时按设置显示，设为 0 时仍提前 25 秒出现。
- **读条识别。** 新增投掷巨石、雪崩之浪、蓄力射击、不稳定之梦和野性形态的识别。迷时军团的投掷巨石和雪崩之浪按首领喊话与读条开始的先后及间隔区分。
- **阶段转换。** 长者敏德雷尔第二阶段识别旋风和棱彩苦痛，按首次旋风的时间安排后续提醒。加拉里斯倒地后提示卡斯里斯出现，预计首领复活时间，第二次倒地后预计穿透哀嚎。
- **小怪波次。** 迷时军团的“熊形态”改名为“小怪波次”，从开战后约 20 秒起，每 60 秒提醒一次。坦克接怪，输出转火并打断弓箭手，治疗留意副坦并准备解毒。
- **换坦提示。** 根据公开战斗记录调整触发条件。另一名坦克的相位撕裂、腐烂吐息叠层增加时提示嘲讽，获得黯影之火、腐朽吐息时提示嘲讽。笼罩之箭新增准备换坦的试用语音。
- **本人减益声音。** 新增 24 条，包括山脉诅咒、割裂、腐烂吐息和尖啸。另调整 13 条语音，包括奥术绽放改为跑开，减速毒药改为中毒，毁灭诅咒改为中了诅咒。
- **旧设置。** 保留已有的提醒开关和显示设置。此前关闭过“熊形态”的，“小怪波次”仍保持关闭。新增提醒默认开启。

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
- **读条识别。** 根据深穴的寒嚎、长者纠爪、阿梅斯拉克斯和海加尔山的深渊者加拉里斯的读条或引导，重排后续技能的预计提醒。认出寒嚎的寒冷风暴开始引导时，立即显示大字并播放语音。只有满足“识别提示”一节列出的条件时才重排。无法确定引导开始时刻时，保留寒冷风暴、暴怒打击和雪球投掷的原有预计。首领页的寒冷风暴一行有“识别语音”开关，默认开启。寒冷风暴的“声音”默认关闭，预计提醒不出声，识别语音仍会播放。只有手动调整过“声音”开关并将其留在关闭状态时，识别语音才一并关闭。
- **团员受伤识别。** 用于深穴，1.6.5 起也用于海加尔山的老暮暗潜伏者，按全团同时受到的物理伤害认出阴森哀嚎。悲伤之井的无情洪水命中后，按团员受到的冰霜伤害重排下一次无情洪水的预计。长者纠爪战斗中，团员受到火焰伤害时，对输出显示大字“火图腾在场”并播放语音。1.6.6 起，团员受到冰霜伤害时，对治疗和输出提示水之图腾。两项提示只用于 10 人难度，各自在 20 秒内不重复。图腾出现或图腾复苏的大字显示后 20 秒内，不再提示火图腾。
- **识别后的预计提醒。** 重排后的提醒仍标明“预计”。战斗中关闭相应的试用开关时，本场已由该项识别接管的技能立即取消预计，本场不再显示这些技能的预计条。1.6.2 起，战斗中恢复默认时保留识别已经排好的预计。
- **测试范围。** 1.6.0 发布时仅经过本地模拟测试和历史记录回放核对，尚未在游戏内实测。各首领的识别条件见“识别提示”，待实测项目见“已知限制”。

- **研究采集。** 在海加尔山、深穴和奥妮克希亚的巢穴的首领战中，记录器新增四类记录，包括团员血量变化和受伤类型（`grp`）、姓名板出现和消失（`np+`、`np-`）、目标和焦点变化（`tgt`、`foc`），以及团队名单更新时的人数（`roster`）。采集数据单独保存在每场记录的 `xrows` 数组中，不记录玩家姓名和伤害数值。研究采集默认开启，可在“记录与试用功能”页关闭“研究采集（团员受伤类型、姓名板）”。采集到的数据只保存下来供后续研究，战斗中的识别不读取这些保存的数据。
- **追踪者静风的预计提醒。** 公开记录显示，追踪者静风（3343）的 Multi-Shot 和 Howling Wind 约每 92 秒重复一轮。本版在原有开场提醒结束后，按周期继续安排预计提醒。Multi-Shot 在原有 6 次提醒后增加 2 次，预计范围为开战后 284.4 至 289.0 秒、305.1 至 309.6 秒。Howling Wind 在原有 4 次提醒后增加 4 次，预计范围为开战后 239.9 至 242.3 秒、269.1 至 271.4 秒、331.8 至 335.2 秒、361.0 至 364.3 秒。新增计时条和大字均标明“预计”。
- 以上两项改动仅经过本地模拟测试，尚未在游戏内实测。具体待验证项目见“已知限制”。

- 设置窗口重做。深色扁平外观，左侧为导航，滑块和下拉菜单取代原来的加减按钮和循环按钮。首领页加搜索框，总览页加三张状态卡片，分别显示提醒是否启用、生效职责和语音包。入口不变：游戏设置里的插件分类，或 `/fra`。
- 机制试听。首领页每个技能行有"试听"按钮，按当前职责请求该技能的语音。当前职责没有语音的技能不播放声音，结果文字会注明。语音包缺少该音频时请求内置提示音。预计范围较宽的提醒在实战中可能改播"准备"类语音或内置提示音，试听不模拟这一点。声音开关已关闭的技能也能试听，结果文字会注明。只采集数据时不出声。首领战中点"试听"，回退为内置音时，记录里多一行 `probe|sound`。
- 计时条两种样式：实心条（默认）和细线条，在"外观与位置"页的"计时条样式"切换。"计时条材质"默认改为"纯色"。从旧版本升级时，材质仍是旧默认值"经典"的存档会改成"纯色"一次，可在外观页改回。
- 默认位置调整：计时条右移，本人减益栏、另一名坦克减益栏和要点卡在左侧排成一列。只对新安装和重置过位置的玩家生效；1.3.6 及以后版本存档里已保存的位置不变。
- 目标减益探测。首领战中每 5 秒记录一次敌对目标身上的减益字段能否读取，只写入记录（行首为 `probe|taura`），不显示，不提醒。默认开，可在"记录与试用功能"页的"记录目标、焦点与多首领的增减益、等级、标记和悬停情况（含野外）"关闭。用途是为以后是否做团队减益监控收集数据。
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
- 要点卡。团灭后自动显示，按本人职责给出三行要点。点击卡片可关闭，下一次开怪时自动关闭。开怪时不再显示。击杀首领、无法读取战斗结果或首领没有脚本时不显示。海加尔山 13 个首领、深穴 9 个首领（3483 至 3491）和奥妮克希亚都有要点卡。用 `/fra brief` 或首领页的“查看要点卡”可随时打开，战斗中也可以。在首领页关闭“灭团后显示要点卡”即可取消自动显示。
- 预计计时条。按开怪时间推算的技能显示带"预计"字样的计时条，部分技能同时显示一句按职责给出的动作提示。时间来自本机战斗日志或公开击杀记录的统计。1.3.4 起按"开怪后第几秒"做网格拟合（1.3.5 起深穴五个首领同样处理）：按技能分别安排循环、固定次数的预计条或跟随其他技能的预计条。海加尔山部分时间含推测。实际施放时间可能有出入。预计条到达预计范围起点时，按本人职责选择语音。部分职责只有计时条和大字。两次语音间隔不足 2.0 秒时，后一次优先级相同或更低便不播放。
- 团本首领读条显示。首领读条时显示游戏提供的技能名、图标、时长和目标，不依赖是否选中首领，不播放声音。同一时间只显示一个读条，限制见下方状态清单。
- 灵魂束缚识别提示。鬼影缠身的卡斯里斯的灵魂束缚由读条后喊话、3 秒转引导这一事件形状识别。识别后显示大字"灵魂束缚：灵魂即将出现"、30 秒条并播放"ghostsoon"语音。识别后 4.7 至 5.4 秒预计破碎之魂出现，到时显示大字"转火破碎之魂"，坦克和输出播放"killspirit"语音，治疗播放疾病风险的"aesoon"语音。形状的证据只来自本机 6 场记录、11 次灵魂束缚。出现偏移来自公开记录（读条开始后 8.0 至 8.1 秒），本机日志没有单独核对破碎之魂的出现时刻。1.6.4 的 3 场实战中，8 次灵魂束缚认出 6 次。设置页"记录与试用功能"页的试用项可关闭，识别后关闭会取消还没到点的"破碎之魂"提醒。
- 语音分两档。预计范围不超过 3.0 秒的提醒播放原语音键。范围更宽的提醒改播"准备"类语音：打断改为"interruptsoon"，分散改为"scattersoon"，阿娜拉的换坦预计用"swapsoon"。"defensive"和"attacktotem"没有对应的准备类语音，范围宽时播内置提示音。大字优先显示该机制按职责给出的动作句，没有动作句时显示"准备减伤"或"图腾即将出现"。信号确认的提醒不带范围，播原语音键。新增语音的句子含义按文件名判断，未听过录音，请在声音页选择该语音并点"试听"确认。
- 语音优先级。两次语音请求间隔不足 2.0 秒时，优先级不高于前一次的请求不播放。优先级先看类别：掐点类（打断、减伤、打图腾、转火）高于移动类，移动类高于预告类，同类再看严重度。失败的请求不占间隔。
- 大字补显示。语音被间隔压掉、客户端拒绝、语音包缺少该音频、没有可用语音包，或范围宽而没有语音句子时，如果这条提醒的大字没有显示，补显示一次带动作的大字。玩家关闭了到点语音，或语音包选"不使用"时不补。机制没有语音键，或玩家明确关掉了这条机制的大字时也不补。
- 五人本目标读条提示音只剩"内置提示音"和"不播"两项，不再播"快打断"。旧存档中的"语音：打断"自动改为内置提示音，五人本的三项试用开关（按技能编号提示、读条显示、本人减益声音）在从 1.3.5 及更早版本的存档升级时恢复为关闭一次；1.3.6 的存档升级到本版时保持原样。
- 首领页的每条机制下方以灰色文字说明提醒范围，包括仅提醒开场若干次、开场后按周期续排、循环提醒、识别到技能时提醒，以及在另一项机制之后提醒。按周期续排的机制同时标明预计提醒的截止时间。五人本的技能条目标明“按技能编号识别到时”。
- 本人减益声音。指定减益落在本人身上时由游戏播放提示音。已安装 DBM 语音包（VV、Rurutia、VEM）且包内有对应音频时，播放语音包音频，否则播放内置提示音。设置页"声音"页可以关闭，并显示当前语音与内置音的条数。
- 换坦提示音。本人职责为坦克时，指定减益落在另一名坦克身上，由游戏播放提示音。海加尔山的换坦提示中，相位撕裂和腐烂吐息在叠层增加时触发，其余在获得减益时触发。笼罩之箭使用 `swapsoon`，其余使用 `tauntboss`。缺少对应音频时使用内置提示音。1.6.6 起，深穴阿梅斯拉克斯的锯齿创伤（1303673）改用语音提示，另一名坦克新获得减益或叠层增加时都会播放。德利纳尔·歌木（1298674）和索尼娅·暗影之谷（1292387）新增换坦提示音。可在声音页逐条关闭。
- 减益图标栏。本人身上的减益显示为图标，本人职责为坦克时另一名坦克的减益也显示为图标，图标上有层数和剩余时间。该版本仅在三座团本内启用，1.9.1 调整了本人栏范围。
- 奥妮克希亚（奥妮克希亚的巢穴，遭遇 1084）。有要点卡，三种职责各三行，灭团后显示，也可在首领页手动查看。有本人恐惧音效：低沉咆哮（22686）落在本人身上时由游戏播放，声音页的减益语音开启，且所选语音包与 fearyou 的组合在插件已核对的清单内（DBM-VPVV、DBM-VPRurutia、DBM-VPVEM）时，优先注册这一句；其他情况，包括选用清单外的语音包，或这一句注册失败，改用内置提示音。实际听到的效果未验证，可在声音页单独关闭。1.6.5 起，战斗中认出深呼吸时显示大字并播放语音；认出开场后的第一次火球术后，预计巢穴守卫点燃武器和冲击新星的时刻；认出落地后的 1.5 秒读条后停止预计。首领读条显示和减益图标栏在这张地图照常启用。首领页的首领列表按地图分为海加尔山、深穴、奥妮克希亚的巢穴、五人本四组。
- 首领战记录器。每场首领战自动记录，用于改进后续版本。本版补记按时间表排出的提醒所需的输入，格式见下方"记录器"一节。
- 职责可在设置窗口手动指定，默认按游戏内职责自动判断。
- 计时条默认宽度在 1.3.4 由 220 改为 280（不是本版变化）。旧存档中计时条宽度恰为 220 的，当时一律改为 280；其他宽度不变。

## 实战状态

黑石塔上层的达基萨斯将军和比斯巨兽各实测 1 场。海加尔山的 8 名首领（3337 至 3341、3344 至 3346）和奥妮克希亚已用 1.6.4 实测，1.6.5 的改动只经过记录回放，尚未在游戏内实战。深穴九个首领尚未在游戏内实测。班达拉尔与腐朽古树的预计条按本机日志校准。

<!-- status:begin -->
状态说明：黑石塔上层的达基萨斯将军和比斯巨兽各实测 1 场，海加尔山的 8 名首领（3337 至 3341、3344 至 3346）和奥妮克希亚已用 1.6.4 实测。1.6.5 的改动只经过记录回放，尚未实战。1.6.6 的深穴九个首领只按公开战斗记录和本机历史日志核对，尚未实战。其余各项尚未实战。General Drakkisath and The Beast in Upper Blackrock Spire have been tested in one fight each. Eight encounters of Hyjal Summit (3337 to 3341, 3344 to 3346) and Onyxia have been fought with 1.6.4. The changes of 1.6.5 have only been checked with replays of recorded fights. The nine Barrow Deeps encounters of 1.6.6 have only been checked against public combat logs and an earlier local log. All other items below are untested in real fights.

### 海加尔山首领 Hyjal Summit encounters

| 编号 ID | 首领 Encounter | 要点卡 Briefing | 预计条 Expected bars |
|---|---|---|---|
| 3337 | 班达拉尔 Bandalar | 有 yes | Force of Nature [循环 repeating] [语音 voice: TANK mobsoon，DAMAGER mobsoon；其余职责无声 the other roles are silent]、Entangling Roots [随 follows: Force of Nature] [语音 voice: HEALER dispelnow / 内置音 built-in sound；其余职责无声 the other roles are silent]、Heaven's Wrath [随 follows: Force of Nature] [语音 voice: scatter / scattersoon]、Wild Slash [预计 9 次 9 times] [语音 voice: TANK slamincoming；其余职责无声 the other roles are silent] |
| 3338 | 老暮暗潜伏者 Old Gloomlurker | 有 yes | Beseech the Mists [循环 repeating] [语音 voice: TANK mobsoon，HEALER aesoon，DAMAGER mobsoon；其余职责无声 the other roles are silent]、Revitalizing Mist [随 follows: Beseech the Mists]、Mournful Blow [循环 repeating] [语音 voice: TANK pushbackincoming；其余职责无声 the other roles are silent]、Gruesome Wail [预计 10 次 10 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: aesoon] |
| 3339 | 迷时军团 Time-Lost Battalion | 有 yes | Add wave [循环 repeating] [语音 voice: TANK mobsoon，DAMAGER mobsoon；其余职责无声 the other roles are silent]、Fel Kindling [预计 2 次 2 times] [开启试用识别后重排 re-planned when recognised (trial)] [提前预告为提示音 / early warning tone] [语音 voice: HEALER dispelnow / 内置音 built-in sound，ALL scatter / scattersoon]、Metamorphosis [预计 2 次 2 times] [开启试用识别后重排 re-planned when recognised (trial)] [提前预告为提示音 / early warning tone] [语音 voice: HEALER aesoon，ALL scatter / scattersoon]、Metamorphosis ends [预计 2 次 2 times] [开启试用识别后重排 re-planned when recognised (trial)] [提前预告为提示音 / early warning tone] [语音 voice: swapsoon]、Basaltus enters [预计 1 次 1 times] [提前预告为提示音 / early warning tone · TANK/DAMAGER]、Mountain's Curse [预计 1 次 1 times] [开启试用识别后重排 re-planned when recognised (trial)]、Astraea enters [预计 1 次 1 times] [提前预告为提示音 / early warning tone · TANK]、Prismatic Aegis [预计 3 次 3 times] [开启试用识别后重排 re-planned when recognised (trial)] [提前预告为提示音 / early warning tone]、Vaelorian returns [预计 1 次 1 times] [提前预告为提示音 / early warning tone · TANK]、Boulder Toss [仅在认出时提示 Shown only when recognised] [语音 voice: frontal]、Avalanche Wave [仅在认出时提示 Shown only when recognised] [语音 voice: pushbackincoming]、Next avalanche [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)]、Next boulder [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)]、Prismatic Aegis [仅在认出时提示 Shown only when recognised] [语音 voice: TANK attackshield / phasechange，HEALER aesoon，DAMAGER attackshield / phasechange；其余职责无声 the other roles are silent] |
| 3340 | 希尔维斯翠丝·暮歌 Sylvestris Dusksong | 有 yes | Charged Shot [预计 4 次 4 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK slamincoming；其余职责无声 the other roles are silent]、Charged Shot [仅在认出时提示 Shown only when recognised] [语音 voice: TANK defensive / 内置音 built-in sound；其余职责无声 the other roles are silent]、Ricochet [预计 6 次 6 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: scatter / scattersoon]、Two bosses [预计 1 次 1 times] [提前预告为提示音 / early warning tone]、Ruination [预计 12 次 12 times] [开启试用识别后重排 re-planned when recognised (trial)]、Storm Leap [预计 17 次 17 times] [开启试用识别后重排 re-planned when recognised (trial)] [提前预告为提示音 / early warning tone] [语音 voice: scatter / scattersoon]、Lightning Aura [预计 1 次 1 times] [开启试用识别后重排 re-planned when recognised (trial)] [提前预告为提示音 / early warning tone] [语音 voice: scatter / scattersoon] |
| 3341 | 阿娜拉·寒风 Anara Chillwind | 有 yes | Astral Bulwark [循环 repeating] [语音 voice: aesoon]、Lunar Cascade [循环 repeating] [语音 voice: pushbackincoming]、Lunar Mark [预计 6 次 6 times] [开启试用识别后重排 re-planned when recognised (trial)]、Lunar Fire [预计 4 次 4 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK swapsoon；其余职责无声 the other roles are silent]、Starfall [预计 6 次 6 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: keepmove]、Umbral Mark [预计 4 次 4 times] [开启试用识别后重排 re-planned when recognised (trial)]、Umbral Fire [预计 4 次 4 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK swapsoon；其余职责无声 the other roles are silent]、Singularity [预计 2 次 2 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: runout] |
| 3342 | 长者敏德雷尔 Elder Minderel | 有 yes | Glaive [预计 1 次 1 times] [语音 voice: scatter / scattersoon]、Lucent Beam [预计 4 次 4 times]、Debilitate [预计 8 次 8 times] [语音 voice: aesoon]、Lunar Rage [预计 2 次 2 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: runaway]、Druid of the Claw wave [循环 repeating] [语音 voice: TANK bigmobsoon，DAMAGER bigmobsoon；其余职责无声 the other roles are silent]、Cyclone [仅在认出时提示 Shown only when recognised] [语音 voice: runaway]、Cyclone [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: wwsoon]、Prismatic Affliction [仅在认出时提示 Shown only when recognised] [语音 voice: HEALER dispelnow / 内置音 built-in sound；其余职责无声 the other roles are silent]、Faerie Fire [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK slamincoming；其余职责无声 the other roles are silent]、Moonfire [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: aesoon]、Crystal [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: DAMAGER dpshard / phasechange；其余职责无声 the other roles are silent] |
| 3343 | 追踪者静风 Tracker Stillwind | 有 yes | Serrated Barb [预计 9 次 9 times]、Multi-Shot [开场 6 次，之后按周期续排至约 310 秒 opening 6 times, then repeats on the cycle to about 310 s] [语音 voice: frontal]、Howling Wind [开场 4 次，之后按周期续排至约 364 秒 opening 4 times, then repeats on the cycle to about 364 s] [语音 voice: movecenter]、Frost Armament [预计 3 次 3 times] [语音 voice: phasechange]、Fire Armament [预计 2 次 2 times] [语音 voice: phasechange]、Freezing Arrow [预计 8 次 8 times] [语音 voice: watchstep]、Pierce Armor [预计 5 次 5 times] [语音 voice: TANK swapsoon；其余职责无声 the other roles are silent]、Enrage [预计 1 次 1 times] [提前预告为提示音 / early warning tone · TANK/HEALER] |
| 3344 | 腐朽古树 Ancient of Decay | 有 yes | Putrefaction [循环 repeating] [语音 voice: watchstep]、Spore Explosion [随 follows: Putrefaction] [语音 voice: runout]、Putrid Strike [预计 3 次 3 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK slamincoming；其余职责无声 the other roles are silent]、Mycosis [预计 3 次 3 times] [开启试用识别后重排 re-planned when recognised (trial)]、Rotting Breath [预计 3 次 3 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: breathsoon] |
| 3345 | 深渊者加拉里斯 Gharalis the Abyssal | 有 yes | Rotting Spit [预计 4 次 4 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: watchstep]、Boiling Scream [预计 3 次 3 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK defensive / 内置音 built-in sound，HEALER aesoon；其余职责无声 the other roles are silent]、Reeking Miasma [预计 3 次 3 times] [开启试用识别后重排 re-planned when recognised (trial)]、Vicious Bite [预计 3 次 3 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK slamincoming；其余职责无声 the other roles are silent]、Kathris appears [仅在认出时提示 Shown only when recognised] [语音 voice: phasechange]、Gharalis revives [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK swapsoon，DAMAGER dpshard / phasechange；其余职责无声 the other roles are silent]、Piercing Wail [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: HEALER aesoon，ALL stunsoon] |
| 3346 | 鬼影缠身的卡斯里斯 Kathris the Haunted | 有 yes | Shrouding Bolt [预计 2 次 2 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK slamincoming；其余职责无声 the other roles are silent]、Shriek [预计 4 次 4 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: kickcast / interruptsoon]、Haunt [预计 1 次 1 times] [开启试用识别后重排 re-planned when recognised (trial)]、Tortured Mind [预计 1 次 1 times] [开启试用识别后重排 re-planned when recognised (trial)]、Haunt [仅在认出时提示 Shown only when recognised] [语音 voice: aesoon]、Next Soul Tether [预计 1 次 1 times] [开启试用识别后重排 re-planned when recognised (trial)] |
| 3347 | 荆棘议会 Council of Thorns | 有 yes | Tranquility [前 15 次后循环 / repeats after 15] [语音 voice: kickcast / interruptsoon]、Hurricane [循环 repeating] [语音 voice: runout]、Mass Insect Swarm [前 7 次后循环 / repeats after 7] [语音 voice: aesoon]、Force of Nature [循环 repeating] [语音 voice: TANK mobsoon，DAMAGER mobsoon；其余职责无声 the other roles are silent]、Empowering Roar [循环 repeating] [语音 voice: moveboss]、Tiger's Fury [循环 repeating] [仅猎人语音和大字，坦克与治疗只看条 / hunter call and message, bars only for tanks and healers]、Cheetah Form [循环 repeating] [语音 voice: TANK phasechange；其余职责无声 the other roles are silent]、Ferocious Bite [随 follows: Cheetah Form] [语音 voice: TANK slamincoming；其余职责无声 the other roles are silent]、Bear Form [循环 repeating]、Maul [随 follows: Bear Form] [语音 voice: TANK slamincoming；其余职责无声 the other roles are silent]、Rip [循环 repeating]、Barkskin [前 16 次后循环 / repeats after 16]、Stun [循环 repeating] [提前预告为提示音 / early warning tone · DAMAGER] |
| 3348 | 缚梦者尼苏斯 Nythus the Dreambound | 有 yes | Emerald Lightning [预计 22 次 22 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: scatter / scattersoon]、Breath of Decay [预计 19 次 19 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: breathsoon]、Crushing Brambles [前 7 次后循环 / repeats after 7] [语音 voice: TANK killmob / mobsoon，HEALER aesoon，DAMAGER killmob / mobsoon；其余职责无声 the other roles are silent]、Unstable Dream [预计 1 次 1 times] [语音 voice: phasechange]、Unstable Dream [仅在认出时提示 Shown only when recognised] [语音 voice: phasechange]、Dreamless Waking [预计 1 次 1 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: DAMAGER dpshard / phasechange；其余职责无声 the other roles are silent] |
| 3349 | 荒野之王 The Wild King | 有 yes | Savage Slam [仅在认出时提示 Shown only when recognised] [语音 voice: watchstep]、Shapeshift [预计 6 次 6 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: phasechange]、Form ability [随 follows: Shapeshift] [语音 voice: specialsoon]、Dreamfall [预计 1 次 1 times] [开启试用识别后重排 re-planned when recognised (trial)] [提前预告为提示音 / early warning tone]、Convoke the Spirits [预计 1 次 1 times] [开启试用识别后重排 re-planned when recognised (trial)] [提前预告为提示音 / early warning tone]、Wild Form [仅在认出时提示 Shown only when recognised] [语音 voice: phasechange]、Assimilation [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK moveboss，HEALER watchstep，DAMAGER watchstep；其余职责无声 the other roles are silent] |

### 深穴首领 The Barrow Deeps encounters

| 编号 ID | 首领 Encounter | 要点卡 Briefing | 预计条 Expected bars |
|---|---|---|---|
| 3483 | 悲伤之井 Well of Sorrow | 有 yes | Power Overwhelming [预计 11 次 11 times] [语音 voice: scatter / scattersoon]、Summon Tears [预计 8 次 8 times] [语音 voice: mobsoon]、Merciless Flood [预计 12 次 12 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: aesoon]、Hydraulic Press [预计 17 次 17 times]、Berserk [预计 1 次 1 times] |
| 3484 | 阿梅斯拉克斯 Amethrax | 有 yes | Geode Pulse [预计 10 次 10 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: aesoon]、Amethyst Attunement [预计 5 次 5 times] [开启试用识别后重排 re-planned when recognised (trial)]、Crystal Breaker [预计 14 次 14 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK defensive / 内置音 built-in sound；其余职责无声 the other roles are silent]、Amethyst Expulsion [预计 5 次 5 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: keepmove]、Unstable Amethyst [预计 10 次 10 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: watchstep] |
| 3485 | 萨亚德的折磨 Torment of the Sayaad | 有 yes | Out With a Bang [预计 20 次 20 times] [语音 voice: scattersoon]、Primal Attraction [预计 15 次 15 times] [语音 voice: TANK findmc，DAMAGER findmc；其余职责无声 the other roles are silent]、Passion Nova 1 [预计 29 次 29 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: HEALER aesoon；其余职责无声 the other roles are silent]、Passion Nova 2 [预计 29 次 29 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: HEALER aesoon；其余职责无声 the other roles are silent]、Ravish 1 [预计 46 次 46 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK slamincoming；其余职责无声 the other roles are silent]、Ravish 2 [预计 44 次 44 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK slamincoming；其余职责无声 the other roles are silent] |
| 3486 | 长者纠爪 Elder Tangleclaw | 有 yes | Summon Totem [预计 8 次 8 times] [提前预告为提示音 / early warning tone · DAMAGER]、Chain Lightning [预计 22 次 22 times] [开启试用识别后重排 re-planned when recognised (trial)]、Summon Fire Totem [仅在认出时提示 Shown only when recognised] [语音 voice: attacktotem / 内置音 built-in sound]、Totems appeared [仅在认出时提示 Shown only when recognised] [语音 voice: attacktotem / 内置音 built-in sound]、Totemic Resurgence [仅在认出时提示 Shown only when recognised] [语音 voice: TANK defensive / 内置音 built-in sound，HEALER aesoon，DAMAGER attacktotem / 内置音 built-in sound；其余职责无声 the other roles are silent]、Summon Water Totem [仅在认出时提示 Shown only when recognised]、Summon Wind Totem [仅在认出时提示 Shown only when recognised] [语音 voice: TANK defensive / 内置音 built-in sound；其余职责无声 the other roles are silent] |
| 3487 | 德利纳尔·歌木 Del'lynar Songwood | 有 yes | Arcane Orb [预计 12 次 12 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK swapsoon，ALL watchorb]、Inexorable Advance [预计 6 次 6 times] [开启试用识别后重排 re-planned when recognised (trial)] [提前预告为提示音 / early warning tone] [语音 voice: chargemove]、Runic Tempest [预计 7 次 7 times] [开启试用识别后重排 re-planned when recognised (trial)]、Arcane Cascade [预计 16 次 16 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: watchstep] |
| 3488 | 翁布里诺斯 Umbrinoth | 有 yes | Infernal Slash [预计 27 次 27 times] [开启试用识别后重排 re-planned when recognised (trial)] [提前预告为提示音 / early warning tone] [语音 voice: gathershare / soakincoming]、Marks of the Legion [预计 14 次 14 times] [语音 voice: scattersoon]、Infernal Call [随 follows: Marks of the Legion]、Rain of Chaos [预计 17 次 17 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: ALL aesoon]、Nether Tear [预计 3 次 3 times]、Nether Tear [仅在认出时提示 Shown only when recognised] [语音 voice: newportal]、Might of the Legion [预计 1 次 1 times] [语音 voice: mobsoon]、Cave In [预计 1 次 1 times]、Cave In landed [仅在认出时提示 Shown only when recognised] [语音 voice: watchstep]、Berserk [预计 1 次 1 times]、Imp Summon [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK killmob / mobsoon，DAMAGER killmob / mobsoon；其余职责无声 the other roles are silent] |
| 3489 | 恐网者卡利斯 Khalith the Dreadspinner | 有 yes | Ruinous Blight [预计 13 次 13 times] [语音 voice: aesoon]、Dreadful Pierce [预计 21 次 21 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: defensive / 内置音 built-in sound]、Fixate [预计 16 次 16 times] [开启试用识别后重排 re-planned when recognised (trial)]、Coiled Gallows [仅在认出时提示 Shown only when recognised] [语音 voice: DAMAGER killmob / mobsoon；其余职责无声 the other roles are silent] |
| 3490 | 索尼娅·暗影之谷 Sonya Darkhallow | 有 yes | Enveloping Shadows [预计 3 次 3 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: HEALER aesoon，ALL phasechange]、Shadow Barrage [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: watchstep]、Forceful Kick [预计 15 次 15 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK slamincoming；其余职责无声 the other roles are silent]、Fan of Knives [预计 13 次 13 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: HEALER aesoon；其余职责无声 the other roles are silent]、Mark of the Raven [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] [提前预告为提示音 / early warning tone] [语音 voice: beamincoming]、Avatar of Vengeance [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: TANK mobsoon，HEALER aesoon，DAMAGER mobsoon；其余职责无声 the other roles are silent] |
| 3491 | 寒嚎 Chillhowl | 有 yes | Rime Slam [预计 18 次 18 times] [开启试用识别后重排 re-planned when recognised (trial)] [语音 voice: slamincoming]、Snowlder Toss [预计 10 次 10 times] [开启试用识别后重排 re-planned when recognised (trial)]、Snowlder Toss [仅在认出时提示 Shown only when recognised] [语音 voice: watchstep]、Stalagmite Upheaval [预计 20 次 20 times] [开启试用识别后重排 re-planned when recognised (trial)]、Frigid Squall [预计 4 次 4 times] [开启试用识别后重排 re-planned when recognised (trial)]、Furious Smash [预计 4 次 4 times] [开启试用识别后重排 re-planned when recognised (trial)] |

深穴（地图 3052）九个首领都有要点卡和预计计时条。1.7.7 在原有 195 场公开记录和 7 场本机日志的基础上，又核对了 134 场公开记录。部分轮次只出计时条，读条识别可调整后续时间。翁布里诺斯的多门、塌方和狂暴均为预计，请以实际施法为准。深穴的读条识别尚未在游戏内实测。恐网者卡利斯的搭档 Broodweaver Arrax 沿用英文名。
All nine Barrow Deeps encounters (map 3052) have briefing cards and estimated timers. Version 1.7.7 adds 134 public fights to the original 195 public and 7 local fights used for comparison. Some rounds only show a bar. Cast recognition can adjust later timers. The simultaneous rifts, Cave In and Berserk on Umbrinoth are estimates. Watch for the actual casts. Recognition has not yet been tested in game in this raid. Broodweaver Arrax keeps its English name.
### 奥妮克希亚的巢穴首领 Onyxia's Lair encounters

| 编号 ID | 首领 Encounter | 要点卡 Briefing | 预计条 Expected bars |
|---|---|---|---|
| 1084 | 奥妮克希亚 Onyxia | 有 yes | Deep Breath [仅在认出时提示 Shown only when recognised] [语音 voice: breathsoon]、Guards ignite weapons [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)]、Guards Shock Nova [识别后排 planned after a recognition] [开启试用识别后重排 re-planned when recognised (trial)] |

奥妮克希亚（1084）有要点卡和本人恐惧语音（低沉咆哮 22686，减益语音开启且所选语音包与 fearyou 的组合在已核对清单内时优先注册它，否则用内置提示音），首领战已用 1.6.4 实测 1 场。1.6.5 起，战斗中认出深呼吸时显示大字并播放语音；认出开场后的第一次火球术后，预计巢穴守卫点燃武器和冲击新星的时刻；认出落地后的 1.5 秒读条后停止预计。
Onyxia (1084) has a briefing card and a voice for the fear on you (Bellowing Roar, 22686, which registers fearyou first when debuff voice is on and the selected pack and that clip are on the checked list, and the built-in sound otherwise). The encounter has been fought once with 1.6.4. From 1.6.5 on, a Deep Breath that is recognised shows large text and plays a voice clip. The first Fireball that is recognised plans when the lair guards ignite their weapons and cast Shock Nova, and the 1.5 second cast after she lands ends that plan.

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

预计条按开怪时间推算；识别提示不推算，只在游戏事件到达的先后与间隔符合已知形状时出现，已在 1.6.4 的 3 场卡斯里斯战斗中使用，8 次灵魂束缚认出 6 次。形状只用事件类型、单位记号和到达时刻，不读取任何受保护的值。设置页的试用项"鬼影缠身的卡斯里斯：按事件形状识别灵魂束缚并提示"可关闭，关闭时只记录不提示。识别后显示大字"灵魂即将出现"和 30 秒条并播放语音，开场的预计条随即取消；识别后 4.7 至 5.4 秒预计破碎之魂出现（偏移来自公开记录中读条开始后 8.0 至 8.1 秒出现，本机日志没有单独核对出现时刻），到时显示大字"转火破碎之魂"并播放语音，这一项只在形状识别开启时出现。
A recognition prompt is not predicted from the pull clock. It appears only when the order and spacing of game events match a known shape. It was used in 3 fights against Kathris the Haunted with 1.6.4 and recognised 6 of 8 Soul Tethers. The shape uses event types, unit tokens and arrival times, and never reads a protected value. The trial item "Kathris the Haunted: recognise Soul Tether from the shape of its events" in the settings turns it off; while off the match is only recorded. A match shows the large text "The souls are about to appear" and a 30 second bar, plays the voice clip and cancels the opening expected bars of that encounter. The Shattered Souls are expected 4.7 to 5.4 seconds after the match (the offset comes from public records that put them 8.0 to 8.1 seconds after the cast starts; the local logs do not check the moment they appear); at that time the large text "Switch to the Shattered Souls" and a voice clip follow. This item appears only while the shape recognition is on.

1.6.0 新增两项战斗中识别，均为试用功能，1.6.2 起默认开启。以下团本识别规则尚未在团本实测。可在“记录与试用功能”页关闭“读条识别”和“团员受伤识别”。“读条识别”开启后，认出寒嚎（3491）的寒冷风暴开始引导时，立即显示大字并播放 `runout` 语音。首次确定引导开始时刻，须在此前 15 秒内收到过首领的读条信息。此后两次引导须相隔约 50 至 51 秒，或为这一间隔的 2 倍或 3 倍。满足条件时，重排寒冷风暴、暴怒打击、雪球投掷、白霜猛击和石笋隆起的后续预计。不满足条件时，大字和语音照常，保留原有预计。1.0 秒的读条认作白霜猛击，并重排后续预计。超过 1.25 秒的读条认作雪球投掷，立即提醒躲开。长者纠爪（3486）开始读条时，重排闪电链的预计。同一时刻新出现至少两个尚未进入战斗的非首领单位姓名板时，提示图腾出现。开战 65 秒后同时出现至少三个这样的姓名板，或 10 秒内连续出现两组时，提示图腾复苏。非首领单位开始引导时，提示风之图腾。阿梅斯拉克斯（3484）的技能按读条时长识别，两种约 3 秒的读条按各自的施放周期区分。认出后，重排晶簇脉冲、紫晶调和、水晶破坏者、紫水晶爆发和不稳定的紫水晶的后续预计。恐网者卡利斯（3489）约 2 秒的读条认作恐怖穿刺，约 1 秒的读条后转入引导认作凝视。4 秒的读条认作盘绕的绞架，读条结束时立即提醒输出转火。萨亚德的折磨（3485）按姓名板区分两名首领，各自约 2 秒的读条认作激情新星，瞬时读条认作迷醉。收不到迷醉的读条信息时，仍按固定时间提醒。德利纳尔·歌木（3487）约 3.5 秒的读条认作奥术宝珠。按与上一次施放的间隔判断是同一对宝珠中的第一次还是第二次，再重排奥术宝珠、无情推进、符文风暴和奥术瀑流的预计。无法判断时，只排奥术宝珠的计时条。翁布里诺斯（3488）的 0.5 秒、1.5 秒和 3.0 秒读条分别认作混乱之雨、狱火挥砍和虚空撕裂。前三道门在对应时段内约 3 秒读条成功后提示。首门后预计两波小鬼。后段多门只给准备提示，约 4 秒的塌方读条成功后提醒注意脚下。索尼娅·暗影之谷（3490）和雕像都有 3 秒的读条，按强力踢击、暗影弹幕的施放间隔和姓名板区分。认出笼罩之影时立即提示，重排暗影弹幕、渡鸦印记、强力踢击和刀扇的预计。第三次笼罩之影后预计复仇化身。深渊者加拉里斯（3345）的 Rotting Spit 读条成功后，重排下一次 Rotting Spit 的预计。首领第一次倒地时，取消 Rotting Spit 和 Boiling Scream 的预计，提示卡斯里斯出现，并预计加拉里斯在 33 至 37 秒后复活。第二次倒地后，预计 17 至 26 秒后施放穿透哀嚎。“团员受伤识别”用于深穴，1.6.5 起也用于海加尔山的老暮暗潜伏者。悲伤之井（3483）战斗中，同一时刻至少 6 名团员受到冰霜伤害时，认定无情洪水命中，重排后续无情洪水的预计。存活团员不足 6 人时无法认出，保留原有预计。长者纠爪战斗中，团员受到火焰伤害时显示大字“火图腾在场”并播放 `attacktotem` 语音，受到冰霜伤害时提示水之图腾。两种图腾各自在 20 秒内不重复提示。首领姓名板不在屏幕上，首领也不是当前目标或焦点时，插件无法按读条识别。识别后重排的提醒仍标明“预计”。关闭两项识别后，深穴九个首领的固定时间表照常运行。索尼娅·暗影之谷的暗影弹幕、渡鸦印记和复仇化身，以及翁布里诺斯首门后的两波小鬼，须先认出相关技能才有预计。
1.6.0 adds two kinds of recognition during a fight. Both are trials and on by default from 1.6.2 on. The raid rules below are untested in real raids. Both switches are on the Records and trials page. With "recognition from boss casts" on: when the Frigid Squall channel of Chillhowl (3491) is recognised, large text and the `runout` voice clip are shown at once. For the first one, a cast event of the boss must have arrived in the 15 seconds before. Later ones must come about 50 to 51 seconds after the one before, or 2 or 3 times that. When the condition holds, Frigid Squall, Furious Smash, Snowlder Toss, Rime Slam and Stalagmite Upheaval are planned again. When it does not, the large text and the clip are shown all the same and the earlier expected times stay. A cast of 1.0 second is taken as Rime Slam and plans the next ones again. A cast longer than 1.25 seconds is taken as Snowlder Toss, with a prompt to dodge at once. For Elder Tangleclaw (3486) every boss cast start plans the bar of the next Chain Lightning again. Two or more new nameplates of units that are not bosses and not in combat, at the same moment, give the prompt that totems appeared. From 65 seconds on, three or more at once, or two groups within 10 seconds, give the Totemic Resurgence prompt. A channel of a unit that is not a boss gives the Wind Totem prompt. For Amethrax (3484) the abilities are named from the cast time, and the two casts of about 3 seconds are told apart by their own cycles. Geode Pulse, Amethyst Attunement, Crystal Breaker, Amethyst Expulsion and Unstable Amethyst are then planned again. For Khalith the Dreadspinner (3489) a cast of about 2 seconds is taken as Dreadful Pierce, and a cast of about 1 second that turns into a channel as Fixate. A cast of 4 seconds is taken as Coiled Gallows; when it ends, damage dealers are told to switch target. In Torment of the Sayaad (3485) the two bosses are told apart by their nameplates. For each of them a cast of about 2 seconds is taken as Passion Nova and an instant one as Ravish. When no event of Ravish arrives, its fixed times stay. For Del'lynar Songwood (3487) a cast of about 3.5 seconds is taken as Arcane Orb. The time since the one before tells whether it is the first or the second of a pair, and Arcane Orb, Inexorable Advance, Runic Tempest and Arcane Cascade are planned again. When that cannot be told, only the bar of Arcane Orb is planned. For Umbrinoth (3488) casts of 0.5, 1.5 and 3.0 seconds are taken as Rain of Chaos, Infernal Slash and Nether Tear. The first three rifts are announced after a successful three-second cast in the corresponding time range. The first rift schedules two imp waves. Later simultaneous rifts have a preparation cue only. A four-second Cave In cast triggers a warning on completion. Sonya Darkhallow (3490) and her effigy both have a cast of 3 seconds. They are told apart by the spacing of Forceful Kick and Shadow Barrage and by the nameplates. Enveloping Shadows gives a prompt at once and plans Shadow Barrage, Mark of the Raven, Forceful Kick and Fan of Knives again; after the third one, Avatar of Vengeance is expected. For Gharalis the Abyssal (3345) a Rotting Spit cast that succeeds re-plans the next Rotting Spit; when Gharalis first falls, the addon cancels the expected times of Rotting Spit and Boiling Scream, announces Kathris and expects Gharalis to revive 33 to 37 seconds later. After the second fall, Piercing Wail is expected in 17 to 26 seconds. "Recognition from damage on group members" works in the Barrow Deeps and, from 1.6.5 on, in the Old Gloomlurker encounter of Hyjal Summit. In Well of Sorrow (3483), when at least 6 group members take frost damage at the same moment, a hit of Merciless Flood is recognised and the later ones are planned again; with fewer than 6 members alive it cannot be recognised and the earlier expected times stay. In Elder Tangleclaw, fire damage on group members shows the large text "Fire Totem is up" and plays the `attacktotem` clip, and frost damage gives the Water Totem prompt, each at most once in 20 seconds. A boss that has no nameplate on the screen and is neither the target nor the focus cannot be recognised from its casts. Planned alerts keep the "Expected" label. With both switches off, the fixed times of all nine encounters of the Barrow Deeps still run. Shadow Barrage, Mark of the Raven and Avatar of Vengeance (Sonya Darkhallow) and the first two imp waves (Umbrinoth) are only planned after a recognition.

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
| 海加尔山 Hyjal Summit | 66 | 1250381, 1250387, 1258572, 1258753, 1258971, 1263129, 1263738, 1269404, 1269532, 1269546, 1269555, 1269585, 1269603, 1269624, 1269877, 1270427, 1270650, 1270651, 1271000, 1271351, 1271352, 1271414, 1272606, 1272962, 1272973, 1272982, 1280468, 1286298, 1286299, 1287735, 1287976, 1288558, 1288559, 1288560, 1288561, 1288908, 1289126, 1289130, 1289131, 1289133, 1289140, 1289141, 1289433, 1289435, 1289941, 1290729, 1290793, 1291147, 1291383, 1293991, 1294208, 1294273, 1294353, 1294444, 1294620, 1294914, 1298627, 1300821, 1313148, 1313152, 1313153, 1313330, 1315237, 1323243, 1327369, 1331079 |
| 深穴 The Barrow Deeps | 20 | 1292387, 1292397, 1292407, 1292412, 1293537, 1295651, 1295687, 1295704, 1295722, 1295767, 1295809, 1297904, 1301177, 1305338, 1305343, 1305350, 1306262, 1308207, 1310753, 1311628 |

### 换坦提示音 Tank swap sounds

| 团本 Raid | 减益编号 Spell ID | 触发 Trigger | 语音键 Voice key |
|---|---|---|---|
| 海加尔山 Hyjal Summit | 1258572 | 1 层数增加 stack gained | tauntboss |
| 海加尔山 Hyjal Summit | 1269404 | 0 获得 gained | swapsoon |
| 海加尔山 Hyjal Summit | 1269603 | 0 获得 gained | tauntboss |
| 海加尔山 Hyjal Summit | 1270650 | 0 获得 gained | tauntboss |
| 海加尔山 Hyjal Summit | 1270651 | 0 获得 gained | tauntboss |
| 海加尔山 Hyjal Summit | 1288908 | 0 获得 gained | tauntboss |
| 海加尔山 Hyjal Summit | 1291147 | 1 层数增加 stack gained | tauntboss |
| 海加尔山 Hyjal Summit | 1315237 | 0 获得 gained | tauntboss |
| 深穴 The Barrow Deeps | 1292387 | 0 获得 gained | tauntboss |
| 深穴 The Barrow Deeps | 1298674 | 0 获得 gained | tauntboss |
| 深穴 The Barrow Deeps | 1303673 | 0 获得 gained | tauntboss |
| 深穴 The Barrow Deeps | 1303673 | 1 层数增加 stack gained | tauntboss |

### 减益图标栏 Debuff icon bars

本人减益在全部 PvE 副本内显示，包括小怪和未收录的副本。副坦减益仍限三个团本地图（249、2981、3052），仅坦克职责可见。游戏绘制图标、层数和剩余时间。实际显示待游戏内验证。
In version 1.9.1, personal debuff icons appear in all PvE instances, including trash. Other tank icons appear only in the three supported raids. The game draws the icons, stack counts and remaining time, and this has not yet been verified live.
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

- **1.6.4 海加尔山新增提醒尚未在游戏内实测。** 预计时间主要按开战时间推算，战斗后段偏差可能较大。迷时军团的首领上场和棱彩神盾、暮歌的风暴之跃和毁灭诅咒、荒野之王的梦境陨落和召唤众灵等时间含推测。客户端漏发读条开始事件、喊话延迟或其他首领级单位读条过长时，可能漏报或误报。敏德雷尔第二阶段的棱彩折磨和龙卷风可能互相认错。各团换坦打法不同，叠层提示在层数增加时触发，不限定第几层。两次语音间隔不足 2 秒时，后一句优先级不高于前一句便不播放，按设置补显示大字。本人减益和换坦声音由游戏直接播放，可能与其他语音重叠。
- **1.6.3 的鬼影缠身识别提示和新增本人减益声音尚未在游戏内实测。** 鬼影缠身和灵魂束缚的读条识别不读取技能编号。客户端漏发或迟发读条开始事件时会漏报，同场其他首领级单位开始引导时可能误认。回放本机记录器在 2026 年 12 月 12 日保存的 6 场真实事件，17 次鬼影缠身全部认出，11 次灵魂束缚全部用于重排预计，没有误认。预计范围取自同一批本机日志和 14 场公开战斗记录，尚未用独立样本验证。新增 8 条本人减益声音的技能编号来自公开战斗记录的减益页，其中邪能火焰另有本机战斗日志记录。获得这些减益时能否播放声音仍待实测。
- **识别漏报、误报和引导校准的重复提示。** 未认出技能时，如果该技能的预计从未由识别接管，开战时排好的预计照常显示。如果识别已经接管过该技能的预计，漏掉后续事件时不一定恢复原来的时间表。认错技能时，可能发出错误提示，或把后续预计排到错误的时刻。班达拉尔和腐朽古树的引导校准不读取技能编号。首领级敌对单位在预计范围开始前 5 秒至结束后 2 秒之间开始引导时，插件按班达拉尔的 Force of Nature 或腐朽古树的 Putrefaction 处理，重排后续预计。通常在收到引导开始事件时立即显示大字，并在声音开启时播放声音。上一轮预计范围结束后 20 秒内收到引导，且不在下一轮的上述时段内时，只重排预计，不出提示。其余时刻的引导只写入记录。插件处理一次引导后，20 秒内再次收到的引导不再处理。其他技能的引导落在校准时段内时，可能造成误报。如果预计已经提示过，随后又收到符合提示条件的引导开始事件，同一轮可能再提示一次。遇到漏报、误报或重复提示时，可在“记录与试用功能”页关闭对应的试用开关。
- **黑石塔上层的误报和漏报。** 达基萨斯将军和比斯巨兽战斗中，读条识别不区分施法者。小怪、敌对宠物或被控制的敌对单位开始读条时，也会被当成该首领的技能，并占用 5 秒内不重复识别的间隔。随后首领真正开始读条时，烈焰风暴可能不出提示，火球术也可能不重排预计。团员受伤识别不区分伤害来源。达基萨斯将军战斗中，团员受到的任何自然伤害都会被当成雷霆一击。比斯巨兽战斗中，两名团员在同一时刻各受到一次互不相关的火焰伤害，也会被当成火焰突变。火焰突变只打到 1 人时无法认出，战斗日志中的 11 次施放有 2 次属于这种情况。五人本首领的等级显示方式尚未确认，插件只记录单位等级，不据此判断单位是否为首领。黑石塔上层两场实测中，插件收到了读条和团员受伤事件，单位的敌对状态和等级可以读取，记录的读条时长与战斗日志一致。仍需核对设置窗口中较长的开关标签能否显示完整。提示时机和误报情况还需更多场次核对。
- **读条识别和团员受伤识别尚未在团本实测。** 1.6.6 的深穴识别规则按 195 场公开战斗记录模拟，假定插件能收到所需的战斗信息。公开记录写明技能、减益和伤害发生的时刻，无法核实游戏内能否收到首领读条和引导、图腾姓名板和团员受伤信息，也无法核实能否读到伤害类型。萨亚德的迷醉在记录中同时开始和完成，游戏内可能收不到这次瞬时读条的信息，届时仍按固定时间提醒。提示时机和对帧率的影响也有待实测。
- **深穴识别的误差。** 恐网者卡利斯的凝视因目标死亡而提前结束时，下一次凝视会早于预计，公开记录中有 29 次落在预计范围外，共 264 次。长者纠爪的召唤图腾受首领血量影响，91 次中有 6 次落在预计范围外，图腾出现时另有即时提示。阿梅斯拉克斯的紫晶调和开始较晚时，开战约 30 秒会多出一次晶簇脉冲，26 场中有 2 场，这一次没有提醒。德利纳尔·歌木没有施放一对宝珠中的第二次时，随后的无情推进只有计时条，没有大字和语音，公开记录中 83 次有 6 次。索尼娅·暗影之谷的姓名板不在屏幕上时，插件可能把雕像的读条认作新一轮笼罩之影。水之图腾按团员受到的冰霜伤害识别，当次提示可能偏晚。
- **战斗中识别的时间偏差和漏报。** Frigid Squall 开始引导时看不到首领，直到引导中途才收到事件时，第一次采用的开始时刻可能偏晚最多约 10 秒，后续预计也会相应偏晚。长者纠爪的闪电链如果只收到读条中途重发的事件，开始时刻可能偏晚最多 3 秒，下一次闪电链的预计条也会相应偏晚。悲伤之井的同一次无情洪水伤害如果被客户端分到相邻两帧，两帧各自受伤的团员可能都不足 6 人，无法认出时保留原有预计。同场另一种冰霜伤害在同一时刻最多伤到 5 名团员，与识别门槛仅差 1 人。深渊者加拉里斯的退场信号如果没有收到，首领离场期间仍会排出 Rotting Spit 的预计，这些预计会落空。公开记录的回放不含退场信号，55 个已到期的预计范围中有 20 个没有对应的读条。带退场信号的 1 场记录器回放中，没有预计落空。
- **1.5.1 的研究采集和追踪者静风预计提醒均未在游戏内实测。** 静风的公开战斗样本最长为 267 秒，超出样本时长的提醒按周期推算，实际准确度有待验证。研究采集仍需核实团本中各类事件能否收到、本人对应的 `raidN` 事件能否收到、各字段是否可读，以及实际的帧分组和事件顺序。设置页的显示效果、大量记录的导出情况和采集对帧率的影响也有待实测。仅凭记录的累计处理耗时，无法判断采集对帧率的影响。
- 1.5.0 的五项改动均未在游戏内实测，只经过本地模拟测试和历史日志核对。待实测：自绘的滑块、下拉菜单、输入框和滚动条在 Forever 客户端里的真实表现；中英文真实字体下的折行和截断；`GetAuraDataByIndex` 对敌对目标在团本里的返回情况（目标减益探测收集的正是这一项，探测本身出错时记录里只多一行 `probe|taura|fail`）。设置窗口有问题时，`/fra test`、`/fra unlock`、`/fra log`、`/fra collect` 仍可使用。
- 1.4.0 的五项改动均未在游戏内实测。待实测：两栏在真实客户端的尺寸、裁剪、滚动条位置和滚轮行为，打开设置窗口时左栏的初始位置，首领按钮里的长名字是否被截断，确认窗口的显示，复选框文字的点击区域，密集提醒时大字的观感，职责说明在真实团队里的识别结果。
- 本版所有新行为均未实战（包括奥妮克希亚的要点卡和恐惧音效、强调条溢出后的显示、战斗中重新开启后补出的计时条、位置工具栏的显示位置与层级、试听结果文字与实际听感是否一致）：宽窄两档语音的实际听感、三个语音包的句子含义、优先级与大字补显示、破碎之魂出现倒数的时刻、五人本升级后不再播"快打断"、灭团后的要点卡。
- 要点卡在战斗中不自动出现。
- 战斗中重载后仍无法恢复提醒。班达拉尔和腐朽古树均支持引导校准，1.6.2 起默认开启，尚未在团本实测。
- 五人本的目标读条显示只播提示音。开启按技能编号识别后，两种已知可打断的读条另有打断提醒。

## 安装

在 WowUp 选择 Forever，通过"从 URL 安装"输入本仓库地址。也可以下载发布页的 `ForeverRaidAlerts-1.12.2-forever.zip`，解压到 `Interface\AddOns`。

本插件不依赖其他插件。登录时如果检测到 DBM-Raids-Forever 团本模块，会在聊天框提示一次：两者可能重复显示，建议停用该团本模块，核心与语音包可以保留。此提示可在设置窗口关闭。

## 使用

`/fra` 打开设置窗口，也可以从游戏设置的插件分类进入。窗口为深色扁平外观，左侧导航有五页：

- 总览：顶部三张状态卡片（提醒、生效职责、语音包）；启用提醒（关闭后只采集数据）；我的职责（下拉菜单，下方一行写出当前生效的职责和来源）；预览；全部恢复默认（先弹出确认窗口）。
- 首领：左栏上方的搜索框（"搜索首领"）按名称筛选首领，点首领按钮选择；右栏逐个机制开关计时条、大字和声音，每个技能行末的"试听"按钮按当前职责选择该技能的语音试听，结果显示在右栏下方；两栏各自滚动；可查看该首领的要点卡；页首可勾选"灭团后显示要点卡"。
- 外观与位置：解锁后屏幕上方出现位置工具栏（完成、取消、恢复默认位置），拖动计时条、中央提醒等显示区域，每个区域用滑块单独缩放，也可水平居中、恢复默认。拖动到屏幕竖直中线附近会自动吸附，可关闭。"计时条样式"下拉菜单选实心条或细线条，"计时条材质"、字体也在下拉菜单中选择；计时条宽高、临近强调阈值和提前显示秒数用滑块调整。
- 声音：声音通道、语音包、语音试听（在"语音试听"一节的"试听语音"下拉菜单选语音键，点"试听"，结果行写出播放请求的结果）、"本人减益和换坦提示使用语音包音频"和"技能提醒和五人本打断使用语音"两个开关、当前地图语音与内置音的条数、本人减益声音和换坦提示音逐条开关。语音包选择改变后立即重新注册减益声音。
- 记录与试用功能：查看最近一场记录、"记录敌对目标的减益是否可读"开关（默认开）、试用项开关（含灵魂束缚识别，默认开，未实战）。

换坦提示音只在本人职责为坦克且队伍中有另一名坦克时注册，最多对两名坦克。另一名坦克需要在团队中带有坦克职责，或被标记为主坦克；两者都没有时不会注册，设置页显示"需坦克职责与另一坦克"。战斗中、首领战和挑战模式的限制期间不注册，限制解除后补上。该功能未在实战团本中验证。

减益图标由游戏绘制，显示层数和时间。本人筛选与副坦筛选分别保存。本人栏在所有 PvE 副本内启用，副坦栏仍限海加尔山、深穴和奥妮克希亚的巢穴。

显示区域的说明：

- 首领读条自 1.3.0 起是单独的区域，可以单独拖动。从 1.2.0 升级时它停在原来的位置；原位置贴着屏幕边缘时可能有少量偏移。
- 普通条和强调条共用字体，宽高、样式和材质分别保存。关闭“单独显示临近强调条”后，强调条排在普通条上方。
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

1.2.0 起是重写的版本，不再依赖 DBM。0.6.x 的设置不迁移。0.6.x 中的奥妮克希亚提醒、图腾标记和点名通报在本版没有。深穴九个首领（3483 至 3491）都有要点卡和预计条。

## English

Version 1.12.2 for the Forever client.

Forever Raid Alerts 1.12.2 updates The Wild King. Voice and large text alerts for regular Shapeshifts now trigger 5 seconds before the predicted Shapeshift window opens. The actual cast start varies. The voice alert uses the existing phase change callout and its wording depends on your voice pack. Timer bars and ability alerts for the next form keep their original timing. These changes have not yet been confirmed in a live raid.

### 1.12.1

Forever Raid Alerts 1.12.1 updates The Wild King. Shapeshift alerts now share one general title because the form is random. Spread when you see the lizard. Health based prep alerts need cast detection turned on and confirmed readable boss health. When access is restricted, alerts use cautious conditional wording. Dreamfall at 85% and Convoke the Spirits at 65% are reference points. Swap only once spirits appear. Detecting Wild Form clears outdated shapeshift forecasts. A prepare to move alert comes before Assimilation. If signals are limited, some estimates may remain. Ignore animal form forecasts after Wild Form. This update has been checked in offline replay only and still needs live raid testing.

### 1.12.0

Each Team debuff targets row shows the ability name, direction marker, player in class colour and time left when available. Different debuffs on one player can take separate rows, within six rows overall. Rows marked Possible remain candidates. A complete readable Well of Sorrow ranking shares one Power Overwhelming heading. +N counts others at the set threshold or higher, and bars scale to the top stack count, not a danger threshold. Out of combat, /fra listtest shows a mixed demo. Live visibility awaits confirmation.

### 1.11.0

Forever Raid Alerts 1.11.0 covers team debuff targets for the four existing Hyjal groups and for Power Overwhelming in the Well of Sorrow. What each list can show depends on the data the game makes readable during an encounter. Outside combat, open /fra > Appearance > Team debuff targets to change these settings.

The Hyjal groups are Heaven's Wrath, Lunar Fire and Umbral Fire, Mycosis, and Soul Rip. When all the required data is readable, the list uses confirmed matches. When only the game can filter by exact spell ID, the list follows raid order and the game displays the real stacks. When exact filtering is unavailable, the list can show possible matches based on effect type or duration, and these are clearly marked. Possible matches are on for new settings only. If the option was already off, it stays off. The list shows up to six rows and may not include every affected player.

Team tracking for Power Overwhelming is off when the minimum is 0. Set a minimum above 0 to turn it on. The list places the highest stacks first only when all the required stacks and player identities are readable. Otherwise, no ranking is shown. The personal fallback has its own switch and is on by default. It needs both the team list and the personal bar turned on, and it uses the normal personal filter. It may include other effects on your character, so check the actual spell name. The addon does not estimate stacks or advise when to clear them.

The base classifications tested on Forever build 71542 are conditional, so expect possible matches on Hyjal and a personal fallback at Well of Sorrow. Exact native rows can still include stacks below the chosen minimum and are never a ranking. A native bar can accent any matching personal effect, not only Power Overwhelming. The separate personal fallback is hidden in strict and all sources modes. The personal bar itself remains unchanged. Adjust spacing and the minimum outside combat. A blank list does not prove that nobody was targeted. The slash command reports the active display path, not whether an icon has actually appeared.

Type /fra listtest to preview the list with example rows. Type /fra list for a local diagnostic that contains no player names. The preview does not confirm how the list behaves in a real encounter. Native filtering and live encounters still need to be verified in game.

### 1.10.2

Player names in the team debuff target list now use class colours, or white when the class or colour is unavailable. The Trial label no longer appears on individual rows, including in the preview, though the setting itself is still marked as a trial. Possible matches still show Possible. The list's location and your settings have not changed.

### 1.10.1

In Forever Raid Alerts 1.10.1, the default position of the team debuff target list is 40 pixels higher on a 1920 × 1080 screen. Saved positions are unchanged. If you want the new position, leave combat, open /fra > Appearance and use Reset on the Team debuff targets scale row.

### 1.10.0

Forever Raid Alerts v1.10.0 adds a trial list of raid members affected by selected Hyjal debuffs. It also adds a personal warning for Rain of Arrows from Blackthorne Rangers and trial improvements to several existing alerts. In game verification is still pending.

The team debuff target list is on by default for all roles. It covers Heaven's Wrath, Mycosis, Lunar Fire and Umbral Fire, and Soul Rip when the game allows exact filtering. It shows up to six rows in raid order with one aura per member. Each row shows a name, an aura icon and the time left when available. The list does not respond to clicks and plays no sound. To change it, leave combat, type /fra and open Appearance. You can preview and unlock the list there to move it, change its scale, adjust row spacing or reset it.


A new personal warning covers Rain of Arrows from Blackthorne Rangers. This version also includes trial improvements for Savage Slam, Tranquility, Beseech the Mists and Crushing Brambles, along with trial tick marks for Lunar Cascade and Haunt. These trial features work only when the game provides the signals they need.

### 1.9.1

Version 1.9.1 for the Forever client. Menus and alerts follow the client language (Chinese or English). Eight encounters of Hyjal Summit (3337 to 3341, 3344 to 3346) and Onyxia have been fought with 1.6.4. General Drakkisath and The Beast in Upper Blackrock Spire were fought once each with 1.6.1. Timing for all nine Barrow Deeps encounters is based on public logs and local combat records, and version 1.9.1 has not yet been tested in game.

Default filter now follows the DBM 12.1.30 exclusion list, excludes player and pet sources, and is applied once to existing profiles.
Personal debuff icons now show in all PvE instances, including trash, pending client testing.

Type /fra, then open Appearance and Position, then Personal debuff filter. The first time you load after upgrading, the filter is set once to DBM default, which ignores player and pet sources and ten excluded spells. After that, your choices are kept, and any options you disabled stay off. All sources still keeps the common exclusions, and the optional extra slot may not show Power Overwhelming (1293537). If you use DBM, its settings are not changed. The grouped layout shows five base slots and the independent layout shows eight. Other tank behaviour is unchanged.

### 1.9.0

- Adds a shared raid layout with five personal icons, an emphasized bottom timer and a separate solid boss cast bar.
- DBM personal icons can be hidden temporarily without saving any changes to DBM.

### 1.8.11

- Boss Frames now shows Onyxia ticks at 65% and 40% on the boss health bar.
- The gold highlight and preparation text start at 68% and 43% with the default 3-point lead, adjustable from 1 to 5 points.

The lead slider in /fra > Boss Frames is shared by every boss that uses health markers. Guard timing and audio are unchanged. Do not stop damage before Onyxia actually lands, and keep dodging Deep Breath. Boss identity restrictions may prevent markers from showing or cause a wrong match when the addon relies on the boss flag. In-game testing is pending.

### 1.8.10

- Pick normal or emphasized bars in Bars to edit under /fra > Appearance. Each group has its own size, style and texture.
- Imprecise timings stay on normal bars with no range annotations and count down to the earliest possible cast.
- Two emphasis slots highlight at 5 seconds by default and become stronger in the final 2 seconds, with no new audio. Health markers in Boss Frames replace misleading countdowns for Sonya's health-based transitions, and existing live warnings remain.

New installations show emphasized bars separately. Existing users keep their choice, including the merged layout. To split them, enable Show emphasized bars separately in /fra > Appearance, then unlock the bars to drag them into place.

### 1.8.9

- Health markers now appear in /fra > Boss Frames for selected Hyjal Summit and The Barrow Deeps bosses
- Amber warnings are on by default with a 3 point lead you can set from 1 to 5, and marks are estimates with no voice alerts
- Sonya's 25 percent mark is her third intermission, and Avatar arrives later once it ends

Open /fra and choose Boss Frames to show health markers and amber warnings for selected Hyjal Summit and The Barrow Deeps bosses. Not every boss is covered. Warnings are on by default and glow 1 to 5 percentage points before each mark, with 3 as the default. Use Preview and drag out of combat to place your frames, or Reset frame defaults to start over. Marks are estimates and add no voice alerts. Unknown bosses may show no markers, and restricted game data may leave static ticks only. Sonya has intermissions at 75, 50 and 25 percent. Avatar arrives later, after the third intermission ends. Optional health diagnostics log only access and display call status, never raw health values. In-game validation is still pending.

### 1.8.8

- Sonya Darkhallow's predicted Mark of the Raven plays a prep tone in wide windows and a beam voice in narrow windows.
- The game triggers the run voice on the personal contact debuff. Personal text shows only when your client publicly confirms the debuff, so it is not a lock-on call. Elder Minderel's Lucent Beam contact now uses a dodge cue.
- Sonya intermission, Avatar advice and Umbrinoth dispel wording are clearer. Previous switches, /fra and timers are unchanged. In-game validation is pending.

Forever Raid Alerts predicts Sonya Darkhallow's Mark of the Raven. In wide windows you hear a prep tone, and in narrow windows you hear a beam voice. The run voice is separate. The game triggers it when the contact debuff lands on you. Personal text appears only when your client publicly confirms that debuff, so it never means the beam is locked on to you. Elder Minderel's Lucent Beam contact now plays a dodge cue. Your switches, /fra commands and timers work as before.

### 1.8.7

- For Umbrinoth, Marks of the Legion pre-warnings now arrive earlier, and wide Infernal Slash forecasts show prep text with a low-priority tone when sounds are allowed. Rain of Chaos gives an earlier raid damage warning, and the next forecast can adjust from a confirmed cast-to-channel transition. Nether Tear, Might of the Legion and Cave In bars can appear up to 45 seconds early.
- For Sonya Darkhallow, uncertain Mark of the Raven forecasts now use a prep cue. Separately, the Avatar reminder now includes positioning for damage dealers.
- A duplicate view-only row is now hidden only when it matches a visible target or focus, and it keeps its position when you switch. Your original settings remain unchanged.

Type /fra to review bar lead times. If your player lead is shorter, it takes priority over the bar lead. This release adds no new settings. Timer projections are estimates, so keep watching for actual casts. These changes were tested with replays, and live verification is still pending.

### 1.8.6

- Boss Frames tracking trial gives confirmed multi-boss members reserved view-only positions, and one missing source no longer moves other identified bosses. In-game validation is pending.
- Fixed a failed buff query on target stopping focus checks, and the reverse.
- Optional diagnostics in Records and trials now sample enemy level, raid markers, identification and whether buffs and player or pet debuffs can be read in multi-boss fights. Only limited public spell IDs are kept, with no names or GUIDs. No new settings.

Open /fra and choose Boss Frames. In multi-boss fights, confirmed members hold reserved view-only positions, and one missing source does not move other identified bosses. Before pulling, selecting or focusing a boss can help when its identity is readable and you keep the same target or focus. The addon does not reassign your targets and cannot promise tracking after a nameplate is lost. Unconfirmed plates may move when they are reacquired, and unidentified or missing units may be hidden. Observed rows can show buffs and your own or pet debuffs when the game allows, and they have no dynamic click targets. Target and focus remain interactive, with right-click to focus and mouseover support. The preview shows target and focus only. To fall back to target and focus, turn off the tracking trial in Boss Frames. Existing optional diagnostics in Records and trials can be disabled at any time and do not promise live access to restricted values. In-game validation is pending.

### 1.8.5

- View-only backup boss rows now hide when data is missing, and Zul'Farrak bosses are matched by public creature IDs when available. Interactive rows keep the existing target and focus mouseover macros and right-click to set focus.
- Added more Zul'Farrak spell data and corrected the Healing Ward ID based on combat logs. This requires the dungeon spell ID trial and readable IDs, and no new fixed timers were added.
- Optional existing diagnostics can now tell restricted sources apart, and these new diagnostics keep no raw names or IDs. Live testing is still pending.

Open /fra > Boss Frames and make sure enemy nameplates are enabled.

### 1.8.4

- This data update adds all eight Zul'Farrak encounter entries, including the gong-summoned Gahz'rilla and Hydromancer Velratha. Tracking requires client encounter events and readable sources, and in-game testing is still pending.
- When fallback tracking is available, the pyramid pair and Chief Ukorz Sandscalp with Ruuzlu are tracked separately on extra rows that are for viewing only. Your existing mouseover macros still work on your target and focus frames, so use target or focus for mouseover actions.
- Your existing dungeon trial settings are kept, and Zul'Farrak uses the existing shared toggle for dungeon and raid tracking.

Turn on enemy nameplates in the game options so more sources can be readable during Zul'Farrak. Then type /fra and open Boss Frames to set up how the boss frames are shown.

### 1.8.3

- View-only backup tracking now extends beyond Council of Thorns to other supported raids and dungeons.
- Rows keep tracking through target changes using available sources such as enemy nameplates or party targets, and your personal debuffs stay updated.
- Your previous tracker setting carries over, and click or mouseover works on real units only. In-game testing is still pending.

Open /fra > Boss Frames and turn on enemy nameplates for the best coverage. Without a live source a row may show no data, and a missing icon does not prove a debuff is absent.

### 1.8.2

- Adds localized watch rows for all four Council of Thorns members when there are no native boss frames. These rows are display only and need a readable live source, while target and focus bars still support clicks and mouseover.
- New profiles now start with tank target rows turned off.
- Improves aura recovery and the diagnostic budget, shows raid markers when readable and lists your earlier expiring personal debuffs first when supported. These changes are pending in-game testing.

Open /fra > Boss Frames to set up these rows. Watching all four bosses for your own debuffs depends on the data the game actually provides, so use your target and focus frames for control. An effect shown as unavailable does not mean the debuff is missing. Existing profiles keep their current tank target settings.

### 1.8.1

- Right-click a live Boss Frames health bar to set focus without changing targets, and Shift+right-click only the Focus bar to clear it
- Right-click is on by default and toggles separately from left-click in /fra > Boss Frames
- Existing click-cast bindings may take priority, changes apply out of combat, and in-game testing is still pending

If the Focus bar is hidden, type /clearfocus to clear your focus.

### 1.8.0

- Version 1.8.0 adds trial boss frames in /fra > Boss frames. They are on in dungeons and raids and optional in the open world.
- The full health bar works with mouseover macros, and left-clicking targets the unit. Enemy buffs are shown separately from your debuffs and your pet's debuffs, and both refresh when targets change.
- Unit availability varies, and different sources may show the same enemy. Settings apply after combat. Limited anonymous frame diagnostics follow the target recording setting. In-game validation is still pending.

Choose Preview and drag to move the frames, then select Save position. Adjust bar width, bar height, name size and icon size under Health bars and icons. Boss frames never choose a target for you. After roster changes, a group member may move to a different slot, so check which tank each row follows. An empty icon row does not prove an effect is absent, since the game may hide some auras.

### 1.7.10

- Sonya Darkhallow's Shadow Barrage no longer resets the forecast for the same phase when a nameplate returns, Mark of the Raven and early Fan of Knives warnings have been revised, and the forecast now tells players to prepare for the Avatar of Vengeance and attack it only once it appears.
- Del'lynar Songwood's Inexorable Advance warnings are adjusted for when a paired Arcane Orb is missing.
- The target advice trial now checks exact buff IDs where permitted. An empty row does not prove a target has no shield, and targeting is never automatic.
- Your existing settings are kept. Changes were verified in simulations and against recorded fights, and in-game testing is still pending.

### 1.7.9

- Fixed successive timer bars disappearing at the same instant on several bosses.
- Well of Sorrow's Merciless Flood is now a preparation cue, so watch the actual cast for defensives. Summon Tears and spread now have separate warnings.
- Adjusted the early Fixate forecast on Khalith and reduced false Totemic Resurgence warnings on Elder Tangleclaw.
- Higher-priority voice clips now try to cut off the addon's own previous clip where the game permits. Existing settings are retained. Simulated and checked against logs, pending in-game testing.

### 1.7.8

- v1.7.8 adds an optional damage dealer target and focus buff display and advice trial for Council of Thorns, Time-Lost Battalion, Sylvestris Dusksong, Gharalis the Abyssal, Nythus the Dreambound and Sonya Darkhallow. It never changes your target, alerts require readable game data, and an empty row does not prove there is no shield.
- Baelin's forecast now plays a preparation tone and reminds you to check Barkskin.
- Tracker Stillwind advice now tells you to get to the middle, and an incorrect immunity claim was removed.
- Turn the trial on or off in /fra > Records and trials, and adjust placement and icons in Appearance. Your existing preferences are kept. This release was tested in simulations only, and in-game testing is still pending.

Turn on the damage dealer advice trial in Records and trials, and use Appearance to adjust placement and icons. It covers the same six fights as the release notes, keeps forecasts when readings are restricted, and lets you set your focus manually. Advice appears only for confirmed targets and never switches your target automatically, and buff rows may include unrelated icons.

### 1.7.7

- Checked all nine Barrow Deeps encounters against 134 additional public fights. In-game testing is pending.
- Umbrinoth now distinguishes rifts from Cave In. Extended Marks of the Legion timers and added estimates for simultaneous rifts, imps and berserk at about 8½ minutes. Watch for imps about 7 and 12 seconds after multiple rifts open. Switch when they appear.
- Sonya Darkhallow's second opening Fan of Knives is now expected around 46 seconds. An earlier phase change cancels the old warning. Extended Fan of Knives, Forceful Kick and Mark of the Raven timers.
- Adjusted Del'lynar's Arcane Orb, Arcane Cascade and Inexorable Advance timers and extended Elder Tangleclaw's totem timers. An early Fixate channel on Khalith now triggers a message.
- Updated estimates for Well of Sorrow, Amethrax, Torment of the Sayaad and Chillhowl. Existing settings are preserved.

Use /fra and select Bosses to adjust bars, messages and sounds. Forecasts remain available when cast recognition is off. Watch for the actual rifts before switching targets.

### 1.7.6

- Check the Wild King's form. Spread away from the tank and each other for Chain Lightning in thunder lizard form, break spider cocoons and prepare for fear in raven form. The addon lists the actions without assuming which form is active.
- Dreamfall now gives the whole raid an earlier preparation cue. The Convoke the Spirits forecast also starts earlier. Timers are estimates.
- Kill Nythus's brambles to free allies. The brambles cannot be stunned. Fixed a repeated dream call and a missing Breath of Decay warning after a missed cast signal.
- The Well of Sorrow enrage is now estimated at about five minutes. Updated the healer tips for Tracker Stillwind.

Use /fra and select Bosses to adjust bars, messages and sounds. Form abilities use a general preparation call. Read the message and check the boss before moving. Some older Hyjal Summit and Barrow Deeps estimates still need observations after the [December 16 hotfixes](https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-16-2026/2403040).

- Hunters now get a separate Tiger's Fury alert in Council of Thorns. Check Baelin Ashleaf for the buff before using Tranquilizing Shot. Tanks and healers see a timer only. Other damage dealers get no alert.
- The estimated timer appears 10 seconds in advance by default and highlights the last 3 seconds. The voice cue does not confirm the buff. Interrupting Mave's Tranquility is a separate task.
- Hurricane and Treant timings follow combat logs recorded after the December 16 hotfix. Fixed duplicate cat form warnings. Ferocious Bite now warns once per group of three bites.

In /fra, select Bosses, Council of Thorns and Tiger's Fury. Toggle the bar, message or sound separately. Hunters can preview the cue on this row. Shorter global lead and emphasis settings still apply. The timer first alerts about 22 seconds into the fight, then every 70.4 seconds. Check the buff before shooting. The addon cannot confirm whether someone else already removed it. See [Blizzard's December 16 hotfixes](https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-16-2026/2403040).

- Time-Lost Battalion retains the forecast bars for Fel Kindling and Metamorphosis. The addon now waits for a matching cast to finish before calling for action on the later Kindling and on Metamorphosis. The shield call remains separate.
- The Lightning Aura trial checks for both bosses together and the timing of two yells. Charged Shot updates one message and keeps its defensive call.
- Unstable Dream no longer repeats the same cue within five seconds. The Summon Totem forecast uses a tone. The call to switch targets follows detection of the totems.
- Uncertain forecasts such as Enrage, Dreamfall and Convoke the Spirits use preparation text and a tone. Updated text clarifies when to interrupt Shriek or split Infernal Slash.

Under Bosses in /fra, previews play the tone for tone-only alerts and an action sample for mixed alerts. Forecasts retain their timing ranges. Trials can be turned off under Records and trials. A missing signal or a disabled trial can leave just the preparation cue.

- Elder Minderel retains estimated Lunar Rage bars. Move warnings now use cast or channel signals instead of fixed times. A missed signal may leave only the bar.
- The addon uses the phase transition yell and a cast to anticipate the first Cyclone. A forecast and its confirmation share one message and avoid repeating a dodge cue within five seconds. The first Crystal has an estimated bar only.
- Druid of the Claw alerts follow waves. Personal alerts distinguish Lucent Beam from Moonfire, with a defensive reminder for Moonfire.
- The target debuff probe pauses after three consecutive errors reading the first entry. It retries next fight. Personal debuff sounds are independent.

- Six distinct tones replace the ready check sound for general notices, upcoming abilities, raid damage, movement, personal debuffs and urgent warnings. Tank swaps use the urgent tone.
- Open /fra and select Bosses. Where an ability has a matching personal alert, each row has its own switch and preview. Personal alerts can also be previewed under Sounds. Playing a sample leaves saved settings unchanged.
- Lunar Mark and Umbral Mark now call for a move to the edge when the mark lands on you. Healers should wait for the marked player to reach the edge before dispelling. Chaos Brand calls for a move away from the group.
- With experimental dungeon spell detection enabled, two interruptible casts have interrupt cues. Saved settings and fight records are preserved.

Labels describe the intended action. Wording depends on the voice pack. A sample may differ from a broad prediction. Disabling the voice pack leaves tones enabled. Turn off the relevant row to mute it. Changes to personal alerts may take effect after combat.

- **Performance recording.** Open /fra and select Records and trials, then Addon performance. Recording is on by default. The summary covers loading, the first settings window build, out-of-combat samples and the last recorded fight.
- **Sampling.** The addon reads its own combat metrics at the start and end of a fight. It does not poll every frame. Automatic memory readings are cached and cannot measure growth during a fight. A manual refresh checks all addons and is available outside combat once every 30 seconds.
- **Testing.** Version 1.9.1 has been tested with simulations and recorded fights. In-game behaviour and attribution of the client encounter average remain unverified. Instance loading is unchanged.

Elapsed load time includes initialization and may include other client work. The two counts show how often this addon took over 5 ms or 10 ms per client update between the two samples. They overlap. Session peak covers the time since login or reload. The client average is omitted for fights under 5 seconds, unchanged readings, missing data or a zero end value.

A dash means no usable reading. The out-of-combat averages cover the last 60 client updates at sampling time. The addon keeps the latest such sample inside and outside instances. Manual memory refresh may briefly add load.

Show last recording includes the performance summary when available. The last 40 fight records are kept. Changing the switch during a fight cannot start or resume a partial sample. Reset everything restores the default without deleting saved fights.

### Earlier versions

- **Ability timers (1.7.0).** If a schedule fails, the addon continues processing other abilities. If encounter recognition fails to start, available fixed timers still run.
- **End of combat (1.7.0).** The addon cancels pending encounter timers and clears combat state even if the recorder fails to close the fight.
- **Installation and settings (1.7.0).** Install one addon as before. Saved settings, disabled alerts and recorded fights are preserved. Use /fra to browse registered encounters and preview sounds.
- **Testing (1.7.0).** Version 1.7.0 has been tested with simulated failures and recorded fights. It has not been tested in game.

- **Timer updates (1.6.7).** Bar-only rounds stay quiet when rescheduled. A narrower estimate for the same round keeps later rounds and does not repeat alerts already delivered. When the addon recognises a cast, the new schedule determines which text and sound alerts apply.
- **Installation and settings (1.6.7).** Encounter files are now grouped by instance. Install one addon as before. Existing settings, disabled alerts and recorded fights are preserved.
- **Testing.** Version 1.6.7 has been tested with recorded fights and simulations. It has not been tested in game.

- Barrow Deeps, all nine encounters (1.6.6). New: Torment of the Sayaad, Del'lynar Songwood, Umbrinoth and Sonya Darkhallow. The alerts of the first five encounters were checked one by one, and missing ones were added. Every encounter has timer bars, large text and voice by role, and a briefing card with three lines for tanks, healers and damage dealers.
- Bars for the whole fight (1.6.6). The times come from 195 public combat logs and from 7 fights we logged ourselves on 10 December, and the bars run to the end of the longest recorded fight of each encounter. Among the rounds planned from the pull, one seen in fewer than 3 fights, or one with a range wider than 12 seconds, has only a bar. After a cast is recognised, the later rounds are planned again from that cast. Abilities that have large text or voice get them back once their times have been corrected. Umbrinoth is a hidden boss with few records, so many of its times are estimates.
- Prompts at once (1.6.6). Totems appearing and Totemic Resurgence (Elder Tangleclaw), the end of the Coiled Gallows cast (Khalith the Dreadspinner), the portal (Umbrinoth), Enveloping Shadows (Sonya Darkhallow) and Snowlder Toss (Chillhowl). When Enveloping Shadows is recognised late, only the times after it are corrected. When the start of Frigid Squall cannot be told, its earlier expected times stay.
- Sounds for debuffs on you and for tank swaps (1.6.6). The Barrow Deeps have 20 sounds for debuffs on you, 16 of them new. Jagged Wounds (Amethrax) uses the tank swap voice, when the other tank gains it and when its stacks increase. Del'lynar Songwood and Sonya Darkhallow have a tank swap sound. Each can be turned off on the Sounds page.
- Settings (1.6.6). Existing settings are kept, and new alerts and recognition are on by default. Recognition can be turned off on the Records and trials page; the fixed times then still run. Shadow Barrage, Mark of the Raven and Avatar of Vengeance (Sonya Darkhallow) and the imps (Umbrinoth) are only planned after a recognition.
- Not yet tested in the game (1.6.6). None of the nine encounters has been fought with this version. The simulation assumes that every event the addon needs arrives in the game. Hyjal Summit, Onyxia's Lair and Upper Blackrock Spire are the same as in 1.6.5.

- Bars for the whole fight (1.6.5). Some repeating abilities of Hyjal Summit and the Barrow Deeps stopped showing bars late in a fight. Their rounds now run to the end of the recorded fights. A round seen in fewer than 3 fights is an estimate. In a fight much longer than the records, the last rounds can still have no bar.
- Later rounds follow the fight (1.6.5). When an ability is recognised, its later rounds are planned again from the moment it was cast. A round that was already announced is not announced twice. Mountain's Curse (Time-Lost Battalion) and Furious Smash (Chillhowl) are exceptions: they are announced again at the better time. For abilities whose neighbouring rounds overlap in time, such as Moonfire in the Elder Minderel fight, the prompt of the next round can come before the current round is cast.
- Cast recognition (1.6.5). The client can send two start events for one boss cast. The addon now counts from the first one. When the boss gives up a cast and starts again, it counts from the later one. Soul Tether (Kathris the Haunted) was missed twice in recorded fights because of this.
- Anara Chillwind (1.6.5). The fight opens with either Lunar Mark or Lunar Fire. The addon tells which from the first cast and corrects the times again at Astral Bulwark and Singularity. During Lunar Fire and Umbral Fire healers see "Hold the dispel until the tank is far". The voice for Singularity is now "Run out".
- Kathris the Haunted (1.6.5). New bar for the next Soul Tether. Before the souls reach the boss, tanks and healers are told to save defensives and damage dealers to kill the remaining souls.
- Time-Lost Battalion (1.6.5). Prismatic Aegis has a prompt at the moment it starts, and the end of Metamorphosis is an alert of its own. Mountain's Curse is expected again after every Boulder Toss and Avalanche Wave that is recognised (healers only).
- Onyxia (1.6.5). Deep Breath is recognised. During the air phase the addon expects when the lair guards ignite their weapons and cast Shock Nova. The cast after she lands ends that.
- Hyjal Summit coverage. The abilities of all 13 encounters and their adds were checked one by one and the missing alerts were added: tank swaps, knockbacks, dodges, dispels, interrupts, target switches and phase changes.
- Voice by role. One ability can have a different voice clip for tanks, healers and damage dealers. On Wild Slash, for example, tanks hear a heavy hit warning, damage dealers and healers get only the bar and the large text.
- When bars appear. Some new and adjusted Hyjal Summit bars appear at most 25 seconds early. A shorter lead time in the settings still applies; a lead time of 0 means 25 seconds for these bars.
- Recognition from boss casts. New: Boulder Toss and Avalanche Wave (Time-Lost Battalion), Charged Shot, Unstable Dream and Wild Form. Boulder Toss and Avalanche Wave are told apart by the order and spacing of the boss yell and the cast start.
- Phase changes. In phase 2 of Elder Minderel the addon recognises Cyclone and Prismatic Affliction and plans the later alerts from the first Cyclone. When Gharalis first falls it announces Kathris and expects the boss to revive; after the second fall it expects Piercing Wail.
- Add waves. "Bear Form" in the Time-Lost Battalion fight is now called "Add wave": from about 20 seconds after the pull, every 60 seconds. A row you had switched off stays off.
- Tank swaps. Triggers follow public combat logs. Phasic Rend and Rotting Breath on the other tank prompt a taunt when the stack count rises; Umbral Fire and Breath of Decay when the debuff is applied. Shrouding Bolt has a new trial "swap soon" clip.
- Sounds for debuffs on you. 24 are new and 13 use another clip, for example bleed, poison, curse and silence instead of a general debuff warning.
- Existing settings are kept. New alerts are on by default.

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
- Recognition from boss casts. For Chillhowl, Elder Tangleclaw and Amethrax in the Barrow Deeps and for Gharalis the Abyssal in Hyjal Summit, the casts and channels of the boss are used to re-plan the expected times of the abilities that follow. When the Frigid Squall channel of Chillhowl is recognised, large text and a voice clip are shown at once. Its expected times are re-planned only when the conditions listed under Recognition prompts are met; otherwise the earlier expected times stay. The Frigid Squall row on the Bosses page has a new "Live" switch for that clip, on by default. The Sound switch of Frigid Squall is off by default, so its expected alerts are silent; that does not affect the clip. The clip is silenced as well only when the Sound switch has been changed by hand and left off.
- Recognition from damage on group members. It works in the Barrow Deeps and, from 1.6.5 on, in the Old Gloomlurker encounter, where Gruesome Wail is recognised when the whole raid takes physical damage at the same moment. In Well of Sorrow a hit of Merciless Flood is recognised from the frost damage group members take, and the next Merciless Flood is re-planned from it. In Elder Tangleclaw, fire damage on group members shows damage dealers the large text "Fire Totem is up" with a voice clip. From 1.6.6 on, frost damage gives healers and damage dealers a Water Totem prompt. Both are for the 10-player raid only and come at most once in 20 seconds. There is no Fire Totem prompt for 20 seconds after the large text for new totems or for Totemic Resurgence.
- Expected times after recognition. Re-planned alerts keep the "Expected" label. When a trial switch is turned off during a fight, the expected times of every ability that switch had taken over in that fight are cancelled at once and are not shown again in that fight. From 1.6.2 on, a reset to defaults during a fight keeps the expected times that recognition has planned.
- Test scope. At its release, 1.6.0 had only had local simulated tests and replay checks against historical records; nothing had been tested in the game. What each rule needs is described under Recognition prompts, and what is still to be tested under the known limits.

- Research capture. In boss fights in Hyjal Summit, The Barrow Deeps and Onyxia's Lair the recorder writes four more kinds of rows: health changes of group members and the damage types they were hurt by (`grp`), nameplates appearing and disappearing (`np+`, `np-`), target and focus changes (`tgt`, `foc`), and the group size at each roster update (`roster`). They are stored in a separate array `xrows` of each session. No player names and no damage amounts are stored. Research capture is on by default and can be turned off with "Research capture (damage types on group members, nameplates)" on the Records and trials page. The data is stored for later study only; the recognition in a fight does not read it.
- Tracker Stillwind continuation. In Tracker Stillwind (3343) Multi-Shot and Howling Wind were opening lists (6 and 4 items). Public records show a cycle of about 92 seconds, so this version keeps scheduling after the list ends: 2 more items for Multi-Shot (about 284.4 to 289.0 s and 305.1 to 309.6 s) and 4 more for Howling Wind (about 239.9 to 242.3 s, 269.1 to 271.4 s, 331.8 to 335.2 s and 361.0 to 364.3 s). Continuation items follow the same path as list items and carry the "Expected" label.
- Neither change has been tested in the game; they have only had local simulated tests. What is still to be tested is listed under the known limits.

- The settings window is redone with a dark, flat look and a navigation list on the left. Sliders and drop-down menus replace the plus and minus buttons and the cycling buttons. The Bosses page has a search box, and the Overview page has three status cards: whether alerts are on, the role in effect and the voice pack. The entry points are unchanged: the addon category in the game settings, or `/fra`.
- Mechanic audition. The "Play" button on each ability row requests the clip for your current role. An ability without a voice for your role plays nothing and the result text says so. When the voice pack lacks the clip, the built-in sound is requested. In a fight a prediction with a wide range may play a "get ready" clip or the built-in sound instead; the audition does not imitate that. It also works for abilities whose sound switch is off, and the result text says so. Nothing plays in collect-only mode. In a boss fight, when a press falls back to the built-in sound, the recording gets one more row, `probe|sound`.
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
- Briefing card: shown automatically after a clear wipe, with three lines for your role. It stays until you click it or the next pull starts; nothing is shown at the pull. A kill, an unreadable result and an encounter without a script show nothing. All 13 Hyjal Summit encounters and the nine Barrow Deeps encounters (3483 to 3491) have one. `/fra brief` and the "Show briefing card" button on the Bosses page open it at any time, in combat too. The "Show the briefing card after a wipe" box on the Bosses page turns the automatic display off.
- Expected bars: abilities that follow the pull clock get a bar marked "Expected", some with a short action line for your role. Times come from local and public combat logs, fitted on the pull clock since 1.3.4: a repeating cycle, a list of expected times or bars timed from another ability. Some Hyjal Summit timings are estimates based on limited data. They can differ from the actual cast. At the start of the expected range, the addon selects a voice clip for your role. Some roles receive only a bar and large text. A second request within 2.0 seconds plays only if it has higher priority.
- Raid boss cast display: name, icon, duration and target of boss casts where the game provides them, whether or not the boss is targeted. No sound. One cast at a time; see the limits in the status list above.
- Two voice tiers. A prediction with a range of 3.0 seconds or less plays its normal clip. A wider range plays a "get ready" clip instead: "interruptsoon" for interrupts, "scattersoon" for scatter, "swapsoon" for the Anara tank swap prediction. "defensive" and "attacktotem" have no such clip, so a wide range plays the built-in sound. The large text shows the action line of the mechanism for your role first, and reads "Prepare a defensive" or "Totem incoming" only when there is none. A live confirmation has no range and plays the normal clip. The meaning of the new clips is taken from the file names and has not been heard; pick the clip and use "Play" on the Sounds page to check them.
- Voice priority. A voice request less than 2.0 seconds after the previous one, with a priority not higher than the previous one, is not played. Priority is decided by class first (exact timing: interrupt, defensive, totem, switch; above movement; above announcement), then by severity. A failed request does not occupy the gap.
- Large text fallback. When the voice is skipped by the gap, refused by the client, missing from the pack, no voice pack is available, or a wide range has no sentence, and the large text was not shown, the large text with an action is added once. It is not added when the player turned the timer voice off or chose "Not used" for the voice pack, when the mechanism has no voice key, or when the player switched that mechanism's large text off.
- The dungeon target cast sound has two choices left, "Built-in sound" and "None". The old "Voice: interrupt" value becomes the built-in sound, and the three dungeon trial items (alerts by spell ID, cast display, debuff sounds) are switched off once when a profile from 1.3.5 or earlier is upgraded; a 1.3.6 profile keeps its values in this version.
- Each mechanism row on the Bosses page has a grey line that states how far the alerts reach: opening only N times, opening N times and then repeating on the cycle, repeats, when recognised, or after another mechanism. A mechanism that repeats on the cycle also shows the time its expected alerts end. Dungeon spell entries read "When recognised by spell ID". Amethrax Crystal Breaker has the opening 2 only and nothing after them.
- Sounds for chosen debuffs on you, played by the game. With an installed DBM voice pack (VV, Rurutia or VEM) that has the matching clip, the clip plays; otherwise the built-in sound plays. The Sounds page can turn this off and shows how many entries use a clip.
- Soul Tether recognition (Kathris the Haunted): the cast is recognised from the order and spacing of its events (a yell shortly after the cast start, a channel 3 seconds later). It shows the large text "The souls are about to appear" and a 30 second bar and plays the "ghostsoon" clip. The Shattered Souls are expected 4.7 to 5.4 seconds after the match; then the large text "Switch to the Shattered Souls" appears; tanks and damage dealers hear the "killspirit" clip and healers the "aesoon" clip of the Malady risk. The shape evidence comes from six local sessions with 11 Soul Tethers only. The offset comes from public records (the souls appear 8.0 to 8.1 seconds after the cast starts); the local logs do not check the moment they appear. In 3 fights with 1.6.4 it recognised 6 of 8 Soul Tethers. The trial item on the Records and trials page turns the recognition off; turning it off after a match cancels the Shattered Souls prompt that has not come due yet.
- Tank swap sounds: when your role is tank and another tank is in the group, the game plays a sound when a chosen debuff lands on that tank. Registered only in that case, and only when the raid has tank roles or main-tank marks. In Hyjal Summit, 1291147 and 1258572 trigger a sound when the stack count increases. The other tank swap sounds trigger when the debuff is applied. Shrouding Bolt uses "swapsoon" and the others use "tauntboss". The built-in sound plays if the clip is unavailable. From 1.6.6 on, Jagged Wounds of Amethrax (1303673) uses a voice clip and plays when the other tank gains the debuff and when its stacks increase. Del'lynar Songwood (1298674) and Sonya Darkhallow (1292387) have a tank swap sound too. Untested in real raids.
- Debuff icon bars: icons of the debuffs on you and, when your role is tank, on the other tank, with stack counts and remaining time. The game draws them. Personal debuff icons show in all PvE instances, even outside boss encounters. Other tank tracking is limited to the three supported raids. The game draws stacks and remaining time.
- Onyxia (Onyxia's Lair, encounter 1084): a briefing card with three lines per role, shown after a wipe and available from the Bosses page. A sound for Bellowing Roar (22686) on you: the game plays it when you gain the debuff, with the "fearyou" clip registered first when debuff voice is on and the selected voice pack and that clip are on the addon's checked list (DBM-VPVV, DBM-VPRurutia, DBM-VPVEM); in every other case, including a pack outside that list or a failed registration, the built-in sound is used (what is actually heard is unverified); it can be switched off on the Sounds page. From 1.6.5 on, a Deep Breath that is recognised shows large text and plays a voice clip. The first Fireball that is recognised plans when the lair guards ignite their weapons and cast Shock Nova, and the 1.5 second cast after she lands ends that plan. The boss cast display and the debuff icon bars work on this map as before. The encounter list on the Bosses page now has four groups: Hyjal Summit, The Barrow Deeps, Onyxia's Lair and five-man candidate spells.
- Encounter recorder, now with the inputs of the alerts that follow a timetable: see "Recorder" below.
- The default timer bar width changed from 220 to 280 in 1.3.4 (not a change in this version). A saved width of exactly 220 was migrated to 280 then; other widths stayed.

General Drakkisath and The Beast in Upper Blackrock Spire have been tested in one fight each. Eight encounters of Hyjal Summit (3337 to 3341, 3344 to 3346) and Onyxia have been fought with 1.6.4. The changes of 1.6.5 have only been checked with replays of recorded fights. The list above shows what each encounter has.

Large text (1.4.0): the `out|...|text|show` and `text|fallback` rows mean the text was requested for display. The recording does not show how long a text stayed on screen, nor when it was updated by a newer message of the same mechanism, pushed out by a newer message or cleared.

Recorder (1.3.8): a fight started in collect-only mode also records `rule` rows (suppressed, resync, pattern, resumed) and `shadow` rows. A fight that stays in collect-only mode to the end still has no `out` rows; one where alerts are turned on part-way has `out` rows from that moment. When alerts are turned off, the `out` rows of the immediate clean-up come after the `cfg` row that turned them off, and no new `out` row follows until alerts are turned on again. The `enabled` field in the session header is still the value at the pull; changes during the fight are `cfg` rows.

Recorder: each encounter writes one session. Alerts that follow a timetable (clock: cycles, lists, follow-ups) now have their settings and the result of every sound request recorded; a complete, untruncated session can be used for offline replay research, while edge cases of live scheduling (a setting change, a cancel and a timer firing at the same moment) and the part of a timetable voided by shape recognition or signal calibration are judged per session. Signal calibration and shape recognition keep their existing raw cast and yell rows and nothing is added; whether they can be replayed is judged per session. The boss cast display (raidcast, anon) and five-man recognition by spell ID cannot be replayed and nothing is added for them. This version has no offline check tool. Use the complete saved-variables file for offline work. The text shown by `/fra log` keeps the old header and rows; when a session has `xrows`, a separator line `--- xrows ---`, one capture status line and all `xrows` are appended at the end, and a session without `xrows` exports as before.
New in the session header: schema (2), lead, voice, voicePack (the pack actually in use, false when none), timerVoice, channel, castText, castSound, mechSet (the mechanism switches set explicitly for this encounter, false included) and trial.pattern. New rows: `cfg|item|value` when a setting changes during an encounter (written before the rows the change causes; `cfg|role` means the effective role changed and the engine read it; `cfg|voice` has the pack in use after the change as its second column; `cfg|reset` is reset to defaults, followed by the resulting voice row; `collect=1` has the same effect on the output as `enabled=0`, and the two are not independent states); `snd|mechanism|round|basis|voice key|result|reason|attempts` after the matching out row for each timetable sound request, where the last column is the voice attempt (none, ok, refused, missing) and the built-in attempt (none, ok, failed), `ok` means the client accepted the play request, `refused` means the call raised or acceptance could not be confirmed, and neither says whether the player heard anything; `EMOTE|text readable|name readable` for a boss emote, holding only 1 or 0, never the text or the name. The ordinary `rows` array holds at most 6000 rows; after that nothing more is written and the time of the cut is marked.

Research capture (1.5.1): when it is on, the data of raid boss fights is written to a separate array `xrows` and does not use the rows of `rows`. Each row starts with the seconds since the pull, the row type, a sequence number inside the encounter and the number of rows `rows` held at that moment. `grp` holds the member numbers of one segment of one frame: the members whose health changed, and for each damage type the members hurt. A frame is kept, with all its segments, when it has at least one damage event or at least 3 different members with a health change. `np+` holds the unit token, hostile flag, level, classification and combat flag of a nameplate that appeared, and `np-` the unit token of one that was removed. `tgt` and `foc` hold, for a changed target or focus, whether the unit exists, whether it is hostile, its level and its classification. `roster` holds the group size at a roster update; after a roster update the same member number may belong to a different member. Members are told apart by a number that holds only inside one encounter, and no name is read. The sequence number of a `grp` row is taken from the first event of its segment, and some rows are written later than they happened, so the sequence number decides the order of arrival. At most 6000 `grp` rows and at most 1500 other rows are kept per encounter, counted separately. When the rest of the `grp` limit cannot hold all segments of a frame, the whole frame is dropped and no more `grp` is written in that encounter. The status, the cut times and the counters are in the `xcap` table of the session header. Turning research capture off during a fight stops it for that fight; turning it on again takes effect from the next boss fight. The switch writes no `cfg` row. Only the 40 newest sessions are kept, and only the 30 newest sessions that have `xrows` keep them; older sessions lose only `xrows`, and their ordinary rows and capture status stay. When a session has `xrows`, the text shown by `/fra log` adds a line `--- xrows ---`, one status line and all `xrows` at the end; a session without them exports as before.

Known limits: Expected times are counted mostly from the pull and can drift late in a fight. Some times are guesses, among them the boss arrivals and Prismatic Aegis in the Time-Lost Battalion fight, Storm Leap and Ruination in the Sylvestris Dusksong fight, and Dreamfall and Convoke the Spirits in the last fight. Recognition can miss or misname an ability when the client drops a cast start, when a yell arrives late or when another boss-level unit casts for a long time. Prismatic Affliction and Cyclone can be mistaken for each other. Raids swap tanks in different ways; a stack alert fires when the count rises, not at a fixed number. When two voice requests are less than 2 seconds apart, the second one does not play unless it has the higher priority, and the large text is shown instead where enabled. Sounds for debuffs are played by the game and can overlap with other clips. The Haunt prompt and the eight new debuff sounds of 1.6.3 have not been tested in the game. The cast recognition of Haunt and Soul Tether does not read the spell ID. When the client drops or delays a cast start event a Haunt can be missed, and when another boss-level unit in the same fight starts a channel it can be recognised wrongly. In a replay of the real events of 6 fights kept by the local recorder on 12 December 2026, all 17 Haunts were recognised, all 11 Soul Tethers re-planned the next Haunt and nothing was recognised wrongly. The expected ranges come from the same local logs and 14 public combat logs and have not been checked against independent samples. The spell IDs of the eight debuffs come from the debuff pages of public combat logs; Fel Fire is also in local combat logs. Whether the sounds play when the debuffs land is still to be tested. Missed, wrong and repeated alerts: when an ability is not recognised and its expected times were never taken over by recognition, the times planned at the pull are shown as before. Once recognition has taken them over, a later event that is missed does not always bring the original schedule back. When an ability is recognised wrongly, a wrong prompt may be shown or the later expected times may be planned at the wrong moment. The channel calibration of Bandalar and Ancient of Decay does not read the spell ID. When a hostile boss-level unit starts a channel between 5 seconds before the expected range and 2 seconds after it, it is taken as Force of Nature (Bandalar) or Putrefaction (Ancient of Decay) and the expected times are planned again; large text is usually shown at once and the sound plays if it is on. A channel within 20 seconds after the expected range of the previous round, and outside that time span of the next round, only plans the expected times again, without an alert. A channel at any other moment is only recorded. After one channel has been handled, further channels within 20 seconds are not handled. A channel of another ability inside the time span can give a wrong alert, and when the expected alert was already shown and a channel that meets the conditions for an alert arrives afterwards, the same round may be alerted a second time. Each of these can be turned off on the Records and trials page. Wrong and missed recognitions in Upper Blackrock Spire: in General Drakkisath and The Beast the cast rules do not tell who is casting. A cast start of an add, a hostile pet or a controlled hostile unit is taken as the ability of the boss and uses up the 5 seconds in which nothing is recognised again, so a real cast of the boss right after it may show no Flamestrike prompt or may not re-plan Fireball. The damage rules do not tell where damage comes from. In General Drakkisath any nature damage on a group member is taken as Thunderclap. In The Beast two unrelated fire hits on two members at the same moment are taken as Flamebreak, and a Flamebreak that hits only 1 member is not recognised (2 of 11 casts in the combat logs). How five-man bosses report their level is not confirmed, so the addon records the level of a unit and does not use it to decide whether the unit is a boss. In the two fights tested, cast events and damage events of group members arrived, hostility and level of units were readable and the recorded cast times agreed with the combat log. Still to be checked: whether the longer switch labels fit in the settings window, and the timing of the prompts and wrong recognitions over more fights. None of the raid rules of the two recognition trials has been tested in the game. The 1.6.6 rules of the Barrow Deeps were simulated with 195 public combat logs, assuming that every event the addon needs arrives. Public logs show when casts, debuffs and damage happened. They cannot show that cast and channel events of the bosses, nameplates of totems and damage on group members arrive in the game, or that the damage type is readable. In the logs Ravish starts and ends at the same moment, so the game may send no event for it; its fixed times are then shown. The timing of the prompts and the effect on frame rate are still to be tested. Errors of recognition in the Barrow Deeps: when the target of Fixate (Khalith the Dreadspinner) dies and the channel ends early, the next one comes before its expected time; 29 of 264 in the public logs were outside the range. Summon Totem of Elder Tangleclaw depends on the health of the boss; 6 of 91 were outside the range, and a prompt is shown when the totems appear. When the first Amethyst Attunement of Amethrax starts late, an additional Geode Pulse comes about 30 seconds after the pull (2 of 26 fights); it has no alert. When Del'lynar Songwood skips the second Arcane Orb of a pair, the next Inexorable Advance has only a bar, with no large text and no voice (6 of 83). When the nameplate of Sonya Darkhallow is not on the screen, a cast of the effigy can be taken as a new Enveloping Shadows. The Water Totem is recognised from frost damage, so its prompt can come late. Time offsets and misses of recognition: when the boss cannot be seen at the moment Frigid Squall starts and its event arrives only during the channel, the first start that is used can be up to about 10 seconds late, and the expected times after it are late by the same amount. When only the event repeated during a Chain Lightning cast of Elder Tangleclaw arrives, the start can be up to 3 seconds late, and so is the bar of the next Chain Lightning. When the client splits the damage of one Merciless Flood over two neighbouring frames, each frame may hold fewer than 6 hurt members; the flood is then not recognised and the earlier expected times stay. Another frost damage source in that fight hurts up to 5 members at the same moment, 1 below the threshold. When the signal that Gharalis the Abyssal has left does not arrive, Rotting Spit is still planned while the boss is away, and those expected times pass with no cast. The replay of public records has no such signal: 20 of 55 expected ranges that ran out had no cast in them. In the 1 recorder session, which has the signal, none did. Neither of the two 1.5.1 changes has been tested in the game either. Still to be tested: how accurate the Tracker Stillwind continuation is (the longest public sample is 267 seconds, and the part past the sample is extrapolated from the cycle); whether each event type arrives in a raid, whether the events of your own `raidN` token arrive and whether their fields are readable; the real grouping of events into frames and their order; how the settings page and the export window behave with a very large number of rows; and the effect on frame rate (the accumulated time alone cannot show there is none). None of the five 1.5.0 changes has been tested in the game; they have only had local simulated tests and checks against historical logs. Still to be tested: how the self-drawn sliders, drop-down menus, input boxes and scroll bars behave in the Forever client; how text wraps and is cut off with the real Chinese and English fonts; and what `GetAuraDataByIndex` returns for hostile targets in a raid, which is what the target debuff probe collects (an error in the probe itself only adds one `probe|taura|fail` row). Likewise, none of the five 1.4.0 changes has been tested in the game. Still to be tested: the size, clipping, scroll bar position and mouse wheel behaviour of the two columns in the real client, where the left column sits when the window opens, whether long encounter names are cut off, how the confirmation window looks, the click area of check box text, how large text looks when many alerts come together, and what the role line shows in a real group. The two voice tiers, the clip meanings, the priority and large text fallback, the Shattered Souls countdown, the dungeon cast sound after the upgrade and the briefing card after a wipe are all untested. The briefing card does not appear by itself in combat. Alerts are still not restored after a reload in combat. The channel calibration of Bandalar and Ancient of Decay is on by default from 1.6.2 on and untested in raids. The dungeon target cast display uses a tone. The separate spell detection trial can call out two interruptible casts by spell ID.

Settings: `/fra` opens a dark, flat window with a navigation list of five pages (Overview, Bosses, Appearance, Sounds, Records and trials). The Overview page has three status cards (alerts, role in effect, voice pack), shows the role in effect under "My role" and asks for confirmation before "Reset everything". The Bosses page has a search box and two columns that scroll on their own, and each ability row has a "Play" button. Scales, bar width and the timing values are sliders; font, texture and "Timer bar style" are drop-down menus. The Sounds page has a "Voice clip audition" section. The Records and trials page has the switches for the target debuff probe and the research capture. On the Appearance page the display areas can be unlocked, dragged, scaled, centred and reset. Unlocking shows a position toolbar (Done, Cancel, Reset positions) and hides the settings window until you finish; the window and the unlocked state are never shown together. The boss cast area is separate from 1.3.0 on. Positions lock when an encounter starts. The two debuff icon bars (yours and the other tank's) are drawn by the game; the addon cannot alert at a stack count. They can be switched off in the "Debuff icons" section of the Appearance page and moved like the other areas. Personal debuff icons show in all PvE instances, even outside boss encounters. Other tank tracking is limited to the three supported raids. The game draws stacks and remaining time.

Collect-only mode: type `/fra collect` to hide every alert and keep recording, `/fra collect off` to restore. When restored in the middle of a fight, bars that are due and still running come back; large text and sounds that are past do not. After the raid, `/reload` or log out normally, then send `WTF\Account\<account>\SavedVariables\ForeverRaidAlerts.lua` to the raid leader.

Install with WowUp (Forever, "Install from URL", this repository) or unzip the release file into `Interface\AddOns`. The addon has no dependencies. Settings from 0.6.x are not migrated.

## 许可 License

保留所有权利，见 LICENSE。All rights reserved, see LICENSE.

local _, ns = ...
local en = {
    title="Forever Raid Alerts", open="Open settings", search="Search raids or bosses", noResults="No matching bosses",
    mechanics="Encounter alerts", notes="Tactics", preview="Listen", personal="Personal audio", bubble="Crushing Waters", muted="Sound is disabled in DBM", inCombat="Listen outside combat", defaultSound="DBM default warning sound", packSound="Voice pack: %s", enabled="Enable encounter alerts",
    reset="Reset encounter", bar="Timer bar", warning="Warning", pending="No verified alerts for this encounter yet.",
    upstream="Handled by DBM", unknown="Muted until DBM compatibility is verified", fixate="Spider Fixate",
    
    priority="Totem kill order", mark="Automatically mark visible totems", up="Up", down="Down",
    markHelp="Two totems get Skull and Cross. Four get Skull, Cross, Triangle and Square. Each wave keeps its marks. If the cast is hidden, the raid leader can confirm a new wave with /fra totems 2 or /fra totems 4. Reserve these icons for totems.",
    waveIdle="Waiting for a summon",
    overlap="Waiting for overlapping totem waves to separate",
    waiting="Waiting for the complete wave", unreadable="Target data unavailable", manual="Manual marks take priority", marked="Wave marks sent",
    fire="Fire", wind="Wind", water="Water", earth="Earth", enrage="Enrage",
    wellPersonal="Power Overwhelming",
    snow="Avoid ice while pulled in during Frigid Squall. Stay out of the boss’s front for Furious Smash.",
    spider="Keep Khalith slowed and kite clear of webs. Free cocooned players and cleanse poison.",
    giant="Active tank backs to the outer wall. Take the three punches in A/B/A order. Cover the third with mitigation. If the taunt is resisted, heal the original tank.",
    elder="Four totems spawn at about 30%. With Fire and Water up, ranged free the trapped healer while melee stay on Fire.",
    well="Leave three separate tear pools for marked players. Step into a green pool to clear stacks. Choose when to clear based on health and the next flood.",
}
local zh = {
    title="永恒团本警报", open="打开设置", search="搜索团本或首领", noResults="没有匹配的首领",
    mechanics="首领提醒", notes="战术要点", preview="试听", personal="个人语音", bubble="水泡囚禁", muted="DBM 警报音已关闭或不可用", inCombat="脱战后可试听", defaultSound="当前使用 DBM 默认警报音", packSound="当前语音包：%s", enabled="启用本场提醒",
    reset="恢复本场默认", bar="计时条", warning="警报", pending="本场尚无已核实的提醒。",
    upstream="由 DBM 提示", unknown="DBM 兼容性待核对，当前静默", fixate="小蜘蛛点名",
    
    priority="图腾击杀顺序", mark="自动标记可识别的图腾", up="上移", down="下移",
    markHelp="两根用骷髅、叉号；四根依次加三角、方块。请为图腾预留这些图标，每波标好后固定。读不到召唤时，团长可在新一波出现时输入 /fra totems 2 或 /fra totems 4 确认根数。",
    waveIdle="等待首领召唤图腾",
    overlap="同类图腾同时在场，等待确认目标",
    waiting="等待识别本波全部图腾", unreadable="当前无法读取目标", manual="保留手动标记", marked="已发送本波标记",
    fire="火", wind="风", water="水", earth="土", enrage="狂暴",
    wellPersonal="悲伤之井点名",
    snow="暴风雪牵引时避开冰面；重击前离开首领正面。",
    spider="给小蜘蛛保持减速。被追的人绕开蛛网，队友被裹住时打破蛛茧。",
    giant="当前坦克背靠外墙。三拳按甲、乙、甲接，第三拳留减伤；嘲讽抵抗时治疗继续保原坦。",
    elder="约三成血量同时处理四图腾。火、水同场且治疗被困时，远程破泡，近战继续拆火。",
    well="三只泪怪分开击杀，给点名者各留一个绿池。踩池清层，按血量和下一次洪水决定时机。",
}
ns.L = ns.chinese and zh or en
ns.tactics = {[3491]="snow",[3489]="spider",[3484]="giant",[3486]="elder",[3483]="well"}
ns.zhSpells = {
    [15847]="扫尾",[18435]="火息术",[1250316]="自然之力",[1250381]="纠缠根须",
    [1271848]="恐怖哀嚎",[1315307]="祈唤迷雾",[1290729]="邪能引火",[1291019]="恶魔变形",
    [1272758]="弹射",[1272771]="充能射击",[1271351]="月之印记",[1286114]="星辰坠落",
    [1288490]="辉光射线",[1288850]="冰冻箭",[1285990]="呼啸之风",[1258277]="腐败打击",
    [1258572]="腐烂吐息",[1263086]="沸腾尖啸",[1263129]="凶猛撕咬",[1269546]="尖啸",
    [1289435]="折磨心智",[1280634]="宁静",[1289129]="飓风",[1270262]="翡翠闪电",
    [1315237]="腐朽吐息",[1269045]="梦境坠落",[1292327]="恐惧穿刺",[1292328]="毁灭疫病",
    [1305867]="晶簇脉冲",[1322304]="碎晶重拳",[1298801]="召唤图腾",[1302131]="闪电链",
    [1302770]="投掷雪球",[1302623]="霜覆猛击",[1293569]="无情洪水",[1293400]="召唤泪怪",
    [1271352]="暗影印记",[1269585]="恐惧尖啸",[1269624]="恶毒侵染",[1269868]="野蛮猛击",
    [1269904]="闪电链",[1302882]="凛冽狂风",[1304936]="狂怒重击",[1302496]="图腾复苏",
}

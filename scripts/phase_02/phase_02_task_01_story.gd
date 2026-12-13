extends RefCounted

## 第二阶段 · 任务一剧情数据
##
## 纯剧情数据。控制器只负责呈现、分支和持久化，文本与演出逻辑保持解耦，
## 方便策划直接在这里校对文案，也方便之后接入本地化表。


static func build() -> Array[Dictionary]:
	var story: Array[Dictionary] = []

	story.append(_scene("subway", "地铁·早高峰", "08:17", ""))
	story.append(_line("narration", "地铁进站的减速声伴随着轻微的失重感传来。你靠在车厢角落，感觉自己连抬起眼皮的力气都快没了。", "", "", [], "", "metro_start"))
	story.append(_line("thought", "每天工作十六小时，连轴转了快三个月……资本家果然是不把人当人的。"))
	story.append(_line("thought", "我拿着姜组长二分之一的工资，却要干她两倍的活。我的人力价格简直比便利店打折的紫菜包饭还便宜。前途真是一片光明啊～"))
	story.append(_line("narration", "手机屏幕幽幽地亮着。你机械地刷着INS，指尖突然在一张海报上停住——那是新组合CR:OWN的出道官宣。"))
	story.append(_line("narration", "你下意识地点了赞，然后双指放大宣传照，反反复复地看了好几遍。直到这一刻，那个折磨了你无数个日夜的出道计划，终于有了点实感。"))
	story.append(_line("narration", "评论区已经被粉丝的留言填满了。"))
	story.append(_line("narration", "'终于官宣了！'"))
	story.append(_line("narration", "'拜托主打歌一定要是首好歌啊！'"))
	story.append(_line("narration", "'这组的概念也太好看了吧！'"))
	story.append(_line("narration", "看着这些迅速叠加的期待。某种无形的重量悄悄压在了你的肩膀上。"))
	story.append(_choice("commute_attitude", "你盯着那张官宣海报，决定——", [
		_option("share", "（截图发到相亲相爱一家人群）妈！你女儿带的团官宣了！", [
			_line("narration", "你把截图甩进了“相亲相爱一家人”的微信群，还配了个放烟花的表情包。"),
			_line("narration", "没过半分钟，你妈回了一个闪烁着七彩光芒的“为你点赞”中老年表情包。看着那绚烂的特效，你突然觉得肩上的担子更重了。你锁上屏幕，把手机塞回口袋。")
		]),
		_option("lock", "（锁上屏幕）深呼吸，继续给资本家卖命。", [
			_line("narration", "你果断锁上屏幕，把那份不切实际的悸动塞回口袋。"),
			_line("thought", "清醒点，这可是资本家的事业。你只是个随时能被替换的赛博牛马，还是留着点体力应付接下来的硬仗吧。")
		])
	]))
	story.append(_line("narration", "不一会儿，你兜里的手机又震了一下。伴随着震动，你的记忆被强行拉回三天前。", "", "", [], "", "metro_fade_and_vibrate"))

	story.append(_scene("practice_night", "公司·练习室", "14:06", "练习文件下发"))
	story.append(_line("narration", "那天下午，你的MimeowWork也弹出了同样的提示音。", "", "", ["mimeowwork"]))
	story.append(_line("narration", "那是A&R部门助理发来的一份主打歌Demo音频。你扫了一眼文件名：CR_OWN_Title_FINAL.mp3。", "", "", ["ar", "demo"]))
	story.append(_line("thought", "都标了FINAL了，这肯定就是最终版的Guide吧。", "", "", ["guide"]))
	story.append(_line("narration", "你连一秒钟都没多想，顺手就把文件转发进了CR:OWN的成员群里。"))
	story.append(_modal(
		"training_phone_schedule",
		"CR:OWN · 三日声乐训练",
		"尚未分配 Part，全员完整练习整首主打歌",
		["09:00–12:00　成员分房间独立声乐训练", "13:00–18:00　逐句死磕整首歌唱法", "19:00–22:00　个人自主练习及语音反馈"]
	))
	story.append(_line("narration", "由于此时还没有分 Part，大家甚至不需要合体排练舞蹈。全员都必须把整首主打歌从头到尾完整啃下来。"))
	story.append(_line("narration", "接下来的三天，公司地下三层的声乐走廊热闹非凡。隔音门阻绝不了高音的拉锯战，成员们各自锁在狭小的 1:1 个人声乐教室里，跟着导师死磕每一个音节和每一处气音。", "", "", ["vocal_training"]))
	story.append(_line("narration", "作为刚入职的随行经纪人，你的腿快要在两条走廊之间跑断了。"))
	story.append(_line("narration", "给刚练完高音的主唱送温蜂蜜水；把润喉糖递给对着歌词本抓耳挠腮的 Rap 担当；某个房间门缝里传出低气压时，再默默把冷气温度调高两度。"))
	story.append(_line("narration", "你的工作就是做个没有感情的后勤机器：订轻食盒饭、拎着几杯冰美式狂奔、修好接触不良的音响，以及签收成箱的润喉糖。"))
	story.append(_line("narration", "姜恩彩踩着高跟鞋来巡视过一次。只有上了班的人才知道，小时候在电视剧里看到的精致都市白领，都是怎样的狠人。", "", "jiang"))
	story.append(_line("dialogue", "把大家各自练习的视频都用手机录下来存档，回头发给声乐老师看看进度。眼力见都是这么练出来的，明白吗？", "姜恩彩", "jiang"))
	story.append(_line("narration", "感谢姜组长的谆谆教诲。从那以后，举着手机穿梭在各个隔音教室门外录视频，就成了你这几天的肌肉记忆。手机相册里塞满了这份珍贵的“存档”。"))
	story.append(_line("narration", "你亲眼看着他们有多拼命。哪怕彼此见不到面，他们也在暗暗较劲——谁都不想在后续与制作人见面的正式分 Part 环节落于人后。"))
	story.append(_line("narration", "{member_0}嗓子都快哑了，嘴里含着润喉糖还在对着歌词本找调子；{member_1}蹲在角落里，一遍遍跟着 Demo 扒 Flow，连吃饭都戴着耳机。", "", "member_0"))
	story.append(_line("narration", "甚至到了凌晨两点，宿舍群里还会叮咚作响，弹出他们清唱练习的语音矩阵。"))
	story.append(_line("thought", "整整三天，每个人都把整首歌背得滚瓜烂熟了……抛开我那本就少得可怜的工资不谈，就冲着这帮家伙这股狠劲儿，也绝不能让他们的心血白费啊。"))
	story.append(_line("thought", "……好吧，其实工资也是抛不开的。"))

	story.append(_scene("subway", "地铁", "08:43", "回到今天"))
	story.append(_line("narration", "“叮——”列车到站的提示音把你从三天的回忆里拉了回来。你猛地站直身体，随着出站的人潮匆匆挤进公司大楼。"))
	story.append(_scene("lounge", "公司·休息室", "13:29", "制作人见面日"))
	story.append(_line("narration", "一到公司，你就彻底变成了无休止运转的陀螺。你一口气搬了四大箱轻食盒饭，又跑了三家咖啡店才凑齐大家习惯喝的无糖冰美式。"))
	story.append(_line("narration", "一点半，你强行把还在练习室里啃面包的成员们赶进了化妆间。"))
	story.append(_line("dialogue", "好了好了，赶紧去收拾头发和妆容！下午可是要见主打歌的制作人老师，公司对这次见面非常重视，大家都精神点！", "你"))
	story.append(_line("narration", "两点整，姜恩彩踩着极其规律的高跟鞋声出现在休息室。", "", "jiang"))
	story.append(_line("dialogue", "小{player}，过来。", "姜恩彩", "jiang"))
	story.append(_choice("approach_jiang", "姜恩彩朝你招了招手。", [
		_option("reluctant", "不情不愿地过去", [
			_line("narration", "你不情不愿地走过去，仿佛走慢一点，就能让你的工作晚一点到来似的。")
		]),
		_option("quick", "快速过去", [
			_line("narration", "你连忙赶过去，乖巧地站在姜恩彩旁边等着。")
		])
	]))
	story.append(_line("narration", "你朝她移动的过程中，姜恩彩看都没看你一眼。她正一边快速翻看手里的文件，一边拿着手机和 A&R 部门通话。", "", "jiang"))
	story.append(_line("dialogue", "……对，材料我都看过了。不过你们 A&R 传来的文件，能不能把版本号和修改日期写清楚？发个“FINAL”过来，鬼知道是哪天的 FINAL？算了，先这样。", "姜恩彩", "jiang"))
	story.append(_line("narration", "她挂断电话，推了推墨镜，终于转头看向你。", "", "jiang"))
	story.append(_line("dialogue", "下午进了录音室，你站在我左后方三步。制作人老师说话时，你负责递水和准备五份纸质歌词本。眼色要活，别像个木头一样杵着，明白吗？", "姜恩彩", "jiang"))
	story.append(_line("thought", "不愧是姜组长，气场和业务能力都让人没话说……"))
	story.append(_choice("ask_version", "你怎么回答？", [
		_option("understood", "明白了", [
			_line("narration", "你连连点头。"),
			_line("dialogue", "明白了，姜组长。", "你")
		]),
		_option("ask", "还有问题", [
			_line("narration", "你犹豫了一下，最后还是把刚才产生的疑问提了出来。"),
			_line("dialogue", "这个我明白。不过，我刚才听您跟 A&R 打电话，似乎提到了文件……是有什么问题吗？", "你"),
			_line("dialogue", "没什么大事。A&R 最近新来的实习生，连 Demo 文件名必须包含修改日期和版本号都不懂，光写了个 FINAL 就发过来了。", "姜恩彩", "jiang"),
			_line("dialogue", "原来 Demo 名称还有这讲究啊？当时他们发给我的时候，也没标日期和版本号。", "你"),
			_line("dialogue", "对，这很重要。制作人随时可能在最终版之后再改一版。与其反复删 FINAL，不如每个版本都用编号。", "姜恩彩", "jiang"),
			_line("dialogue", "算了，只要发过来的版本是对的就行。我们没义务替 A&R 带实习生。", "姜恩彩", "jiang")
		])
	]))
	story.append(_line("narration", "姜恩彩低下头，在手机屏幕上点了点。你的手机随即发出一阵震动。"))
	story.append({"kind": "memory_phone"})
	story.append(_line("dialogue", "看清日程了吗？18:30 必须准时收工赶往拍摄棚。今晚的封面拍摄绝对不能迟到，留给我们分 Part 的时间只有一个半小时。", "姜恩彩", "jiang"))

	story.append(_scene("hallway", "录音室A门外", "16:25", "正式 Part 分配"))
	story.append(_line("narration", "狭长的走廊里弥漫着吸音棉和电子设备散发出的微热气息。成员们穿着清一色的黑白练习服，在门外站成一排。"))
	story.append(_line("narration", "有人疯狂揉捏自己的嗓子，有人对着手机里的 Guide 默默对口型，连呼吸都压得很轻。空气里弥漫着无形的窒息感。", "", "member_1"))
	story.append(_line("dialogue", "都给我有点眼力见。AM00 老师是业界顶级制作人，这次能请到他操刀主打歌，是公司的底牌。", "姜恩彩", "jiang"))
	story.append(_line("dialogue", "进了这扇门，不管是试音还是听 Direct，都拿出百分之二百的专注。小{player}，站我左后方三步。", "姜恩彩", "jiang"))
	story.append(_line("dialogue", "明白，姜组长。", "你"))

	story.append(_scene("studio", "录音控制室", "16:30", "高压试音"))
	story.append(_line("narration", "重型防尘隔音门被从里面推开。进门的第一秒，姜恩彩立刻带着众人站定脚步，极其利落地弯下腰。", "", "jiang"))
	story.append(_line("dialogue", "AM00 老师，您好！我们带 CR:OWN 的孩子们来做首次 Part 分配和声线摸底了。", "姜恩彩", "jiang"))
	story.append(_line("narration", "成员们齐刷刷呈九十度鞠躬，声音紧绷却响亮：“1、2！你好，我们是 CR:OWN！请老师多关照！”", "", "member_2"))
	story.append(_line("narration", "巨大的控制台后，主制作人 AM00 只是微微侧头，扶了扶耳机。目光从厚重的眼镜片后扫过这群谨小慎微的新人。", "", "am00_center"))
	story.append(_line("dialogue", "嗯。坐吧。时间紧迫，问候流程就省了。材料递给我，直接开始。", "AM00", "am00"))
	story.append(_line("narration", "你迅速上前，双手呈上准备好的五份纸质歌词本和温蜂蜜水，然后无声退回姜恩彩身后。"))
	story.append(_line("dialogue", "我习惯在分 Part 前先看你们在麦克风前的抗压能力。不放伴奏，从第一段 Verse 开始，按照歌词顺序轮流进 Booth 清唱。", "AM00", "am00", ["booth"]))
	story.append(_line("narration", "气氛瞬间拉紧到极点。所有人都明白，这不只是分 Part，更是一场决定谁能拿到 Killing Part 的高压考核。"))
	story.append(_line("narration", "{member_0}吸了一口气，推开厚重的玻璃门走进 Booth。戴上监听耳机的瞬间，他的眼神里满是紧张。", "", "member_0"))
	story.append(_line("dialogue", "开麦。唱第一句。", "AM00", "am00"))
	story.append(_line("narration", "清透的人声在安静的录音间里漾开。音阶随着呼吸稳稳攀升，又在关键尾音处顺滑地向下收拢，不偏不倚踩在第二拍的正拍上。", "", "member_0"))
	story.append(_line("narration", "啪。控制台前，制作人猛地按下内线对讲开关，巨大的切断音在耳麦里炸开。", "", "", [], "impact"))
	story.append(_line("dialogue", "等一下。音阶往下走？节奏落正拍？", "AM00", "am00"))
	story.append(_line("dialogue", "老、老师……？", "{member_0}", "member_0"))
	story.append(_line("dialogue", "重唱。注意第一句的 Target Note。", "AM00", "am00", ["target_note"]))
	story.append(_line("narration", "{member_0}捏紧歌词本，额头渗出细汗，重新开嗓——依然往下解决，依旧是正拍切入。", "", "member_0"))
	story.append(_line("dialogue", "停。你这里为什么往下滑？向上顶的高音呢？抢八分音符的切分感去哪了？下一个！", "AM00", "am00", [], "shake"))
	story.append(_line("narration", "{member_1}怀着巨大的心理压力走进 Booth，手心全是汗。歌声到了同一个尾音，竟像完全复刻前一个人的轨迹，再次自然地向下滑落，重音也砸在正拍上。", "", "member_1"))
	story.append(_line("dialogue", "咔！又是一个往下滑的？第三个也别唱了！是不是也是往下滑？！姜组长，你们这是什么意思？！", "AM00", "am00", [], "shake"))
	story.append(_line("narration", "制作人将推子重重一拍，摘下耳机砸在控制台上，发出“砰”的一声巨响。整个录音室的气压骤降至冰点，静得能听见呼吸声。", "", "", [], "impact"))
	story.append(_line("narration", "成员们缩着肩膀，低头站成一排，眼眶泛红。满脸都是受了天大委屈、却根本不敢辩解的恐惧。", "", "member_2"))
	story.append(_line("dialogue", "我花了几周重写 Bridge、砍掉 Second Verse 的四小节，为了给他们拉开音域，连 Key 都调了，还加了全新的 Vocal Guide！", "AM00", "am00"))
	story.append(_line("dialogue", "你们倒好，连最基本的 Melody 都没吃准！全员在同一个地方躲高音、错节奏！到底是业务能力有问题，还是态度有问题？！", "AM00", "am00", [], "shake"))
	story.append(_line("thought", "等等……Bridge 改了？Key 调了？抢八分音符？"))
	story.append(_line("thought", "不对劲！这三天我亲眼看着他们死磕那份文件。一群又努力又聪明的孩子，怎么可能全员在同一个地方犯一模一样的低级错误？！"))
	story.append(_line("thought", "肯定是中间的哪个工作环节出了大问题。如果能找到证据证明不是成员们的责任，或许还能挽回制作人的第一印象。"))
	story.append(_line("narration", "制作人霍地站起身，脸色铁青地整理资料，显然准备直接取消今天的行程。"))
	story.append(_line("dialogue", "连最基础的 Guide 都没听熟，今天这 Part 没法分了。等你们什么时候把态度端正了，再来找我！", "AM00", "am00"))
	story.append(_line("narration", "姜恩彩几乎瞬间跨出半步，挡在制作人和成员之间。她脊背极直，却毫不犹豫地九十度鞠躬。", "", "jiang"))
	story.append(_line("dialogue", "AM00 老师，请您先消消气！这是我们团队准备工作出现的严重疏忽，给您添麻烦了，真的非常抱歉！", "姜恩彩", "jiang"))
	story.append(_line("narration", "她一边用极其熟练的职场姿态压住场面，一边将双手背在身侧，对你疯狂比划手势，并丢来一个冷冽严厉的眼神。", "", "jiang"))
	story.append(_line("dialogue", "小{player}！愣着干什么？还不快把孩子们带去隔壁休息室喝口水、顺顺气！", "姜恩彩", "jiang"))
	story.append(_choice("leave_studio", "你瞬间接收到了姜恩彩为你撑开的安全窗口。", [
		_option("understood", "明白！", [
			_line("dialogue", "明白了，姜组长。", "你"),
			_line("narration", "你朝姜恩彩点点头，转身无声地向成员们使了个眼色，然后率先走出录音室。")
		])
	]))

	story.append(_scene("lounge", "休息室", "16:55", "危机处理"))
	story.append(_line("narration", "成员们立刻心领神会，乖乖跟了上来。你安排他们先坐下休息。"))
	story.append(_line("narration", "看着他们一个个情绪低落的样子，你心中充满疑问。但很多事情，不是现在该想的。"))
	story.append(_line("narration", "随行经纪人的职责，是确保艺人的工作顺利完成。任何会影响工作进程的因素，都需要立刻解决；其余的问题，都得往后延。"))
	story.append(_line("narration", "现在，姜恩彩正在外面拖住制作人。你终于得到片刻，仔细分析当前局面。"))
	story.append(_topic_loop("situation_review", "先把局面拆开来看。", [
		_topic("emotion", "情绪问题", [
			_line("narration", "很显然，现在制作人和成员们的情绪都很差。这会严重影响接下来的工作效率。"),
			_line("thought", "或许，应该先试着安抚他们一下？")
		]),
		_topic("time", "时间问题", [
			_line("narration", "当前进展不顺。如果不能快速回到正轨，需要的时间就会比预期更长。"),
			_line("narration", "后面还紧接着别的工作安排。这里不能按时结束，之后的行程也会受影响。"),
			_line("thought", "要不，提前做出一些行程上的调整？")
		]),
		_topic("impression", "第一印象", [
			_line("narration", "你隐约觉得事情不对。成员们练习时的努力，你看在眼里；他们的天赋，你也很清楚。"),
			_line("thought", "一群又努力又聪明的孩子，怎么会搞砸成这样——会不会是过程中的环节出了问题？"),
			_line("narration", "如果真能证明不是成员的责任，或许能够扭转制作人心中糟糕的第一印象。")
		])
	]))
	story.append(_line("narration", "仔细分析局面后，对于接下来要做的事，你心中有了更清晰的轮廓。"))
	story.append(_line("narration", "你看了一眼手机：现在是 17:00。封面拍摄将在 19:30 开始；考虑到通勤，你们必须在 18:30 前结束这里的任务。"))
	story.append(_line("thought", "也就是说，我必须在一个半小时内，尽最大努力处理好所有问题。或许还能说服拍摄负责人推迟一些，多争取一点时间……"))

	story.append(_line("narration", "你脑海中迅速回放这三天发生的一切。"))
	story.append(_line("thought", "三天的死磕、凌晨的清唱矩阵、AM00 老师刚才怒斥的重写 Bridge 和调过的 Key……"))
	story.append(_line("thought", "两版完全对不上的旋律……除非他们练的，根本就不是 AM00 老师手里的那个版本！"))
	story.append(_line("narration", "一个大胆的猜测在你脑海中成型。你深吸一口气，转身快步走出休息室。"))

	story.append(_scene("hallway", "走廊", "17:03", "向姜恩彩汇报"))
	story.append(_line("narration", "走廊角落里，姜恩彩双手抱臂，眉头紧锁地盯着墙上的挂钟，高跟鞋焦躁地点着地面。", "", "jiang"))
	story.append(_line("dialogue", "我让你在里面安抚孩子们的情绪，你跑出来干什么？要是没想出怎么把剩下行程圆回来的办法，就别来烦我。", "姜恩彩", "jiang"))
	story.append(_choice("deduction_opening", "面对姜恩彩的质问，你选择——", [
		_option("version", "我怀疑是大家练的 Demo 版本不对！", [
			_line("dialogue", "姜组长，我怀疑根本不是孩子们练错了，而是他们这三天练的 Demo，和老师今天拿来的版本完全对不上！", "你")
		]),
		_option("cause", "我找到刚才惹怒制作人的原因了！", [
			_line("dialogue", "姜组长，我找到刚才惹怒制作人的原因了！不是孩子们态度有问题，是他们拿到的练习文件本身就有问题！", "你")
		])
	]))
	story.append(_line("narration", "姜恩彩停下脚上的动作，转过头。墨镜后的眼神锐利地扫向你。", "", "jiang"))
	story.append(_line("dialogue", "版本对不上？你的意思是，公司花重金打造的出道企划，连主打歌分发都能搞出这种乌龙？你知不知道，在 AM00 老师面前找这种低级借口，一旦被拆穿会是什么下场？", "姜恩彩", "jiang"))
	story.append(_line("dialogue", "我不是在找借口。您仔细想想，这三天我一直盯着他们练。每个人都练得滚瓜烂熟，甚至连向下滑音的错误都一模一样……这绝不是巧合，只能说明参考文件就是那样的！", "你"))
	story.append(_line("dialogue", "这只能证明，他们很努力地练了一个错误的版本。文件是 A&R 直接下发的；如果真是错的，为什么一开始没人发现？", "姜恩彩", "jiang"))
	story.append(_line("dialogue", "你有什么根据证明这是 A&R 的问题，而不是孩子们自己听错了调子？", "姜恩彩", "jiang"))
	story.append(_choice("deduction_evidence", "面对姜恩彩要求提供根据，你选择——", [
		_option("phone", "提醒她刚才在休息室接的那通电话", [
			_line("dialogue", "您还记得两点钟在休息室时，接过一通 A&R 部门的电话吗？", "你")
		]),
		_option("intern", "提醒她 A&R 实习生不懂命名规范", [
			_line("dialogue", "您还记得下午跟我抱怨过，A&R 那个新实习生连文件命名规范都不懂吗？", "你")
		])
	]))
	story.append(_line("narration", "姜恩彩微微一怔，似乎想起了什么。", "", "jiang"))
	story.append(_line("dialogue", "您当时说，A&R 传来的文件连版本号和修改日期都没有，只写了个 FINAL。结合 AM00 老师刚才说的，他这几天才改了 Key 和 Bridge……", "你"))
	story.append(_line("dialogue", "我怀疑那个实习生发给我们的，根本就是前几天的早期废案，只是被随手套了个 FINAL 的名字！", "你"))
	story.append(_line("narration", "走廊陷入短暂死寂。姜恩彩脸上的焦躁逐渐退去，取而代之的是一种极度危险的冷静。她的手指轻轻敲着手臂。", "", "jiang"))
	story.append(_line("dialogue", "……只写了 FINAL 的废案。逻辑上确实说得通。", "姜恩彩", "jiang"))
	story.append(_line("dialogue", "但 AM00 正在气头上。光凭我们两张嘴进去说“A&R 发错了”，他只会觉得我们在甩锅。我们需要铁证，或者……一个能把这口锅严丝合缝背起来的人。", "姜恩彩", "jiang"))
	story.append(_line("dialogue", "你觉得现在该怎么办？", "姜恩彩", "jiang"))
	story.append(_choice("deduction_action", "面对姜恩彩关于下一步行动的提问，你选择——", [
		_option("audio", "把我们手里的音频放给 AM00 老师听！", [
			_line("dialogue", "我们现在就进去，把手机里那份名为 FINAL 的音频直接放给老师听。只要他一听，就能证明那不是最新的 V7。", "你"),
			_line("dialogue", "不够。只放音频，他依然可以质疑是我们经纪团队接收时弄混了。要撇清责任，就得让源头自己来认。", "姜恩彩", "jiang")
		]),
		_option("confront", "直接把那个 A&R 实习生带过来对峙！", [
			_line("dialogue", "既然是那个 A&R 实习生闯的祸，就直接把她带过来！让她在 AM00 老师面前亲口承认自己发错了文件！", "你"),
			_line("dialogue", "脑子转得还算快。没错，既然是 A&R 闯的祸，就让他们自己来擦屁股。", "姜恩彩", "jiang")
		])
	]))
	story.append(_line("narration", "姜恩彩放下抱着的双臂，站直身体。她推了推墨镜，嘴角勾起一抹令人胆寒的冷笑。", "", "jiang"))
	story.append(_line("dialogue", "好啊。A&R 那帮连文件都不会命名的饭桶，倒是让我们背了个好大的黑锅。小{player}，你看好孩子们，我去 A&R 提人。", "姜恩彩", "jiang"))
	story.append(_line("narration", "她转身刚迈出一步，又停下来微微侧头。", "", "jiang"))
	story.append(_line("dialogue", "不过你最好祈祷，你的推理百分之百正确。如果人带来了，最后只是我们的孩子业务能力不行……你和我今天就可以一起收拾东西滚出公司。", "姜恩彩", "jiang"))
	story.append(_line("dialogue", "我确定，组长。", "你"))
	story.append(_line("narration", "姜恩彩没再废话，踩着高跟鞋，带着一阵肃杀的冷风大步流星地离开。"))
	story.append(_line("narration", "不到十分钟，走廊尽头再次传来“哒、哒”的急促声响。姜恩彩回来了，身后跟着一个面如死灰、浑身发抖的年轻女生。", "", "intern"))
	story.append(_line("narration", "那正是 A&R 刚入职不久的实习生赵幼琳。你的记忆飘到几天前，你们在食堂相遇的那次——"))

	story.append(_scene("cafeteria", "公司食堂", "前日午休时分", "短暂回忆"))
	story.append(_line("narration", "中午的公司食堂人满为患。你好不容易在角落找到位置，坐下来准备开吃，满脑子都是下午的行程。"))
	story.append(_line("dialogue", "……抱歉打扰了，前辈。请问这个位置有人坐吗？", "？？", "intern"))
	story.append(_line("narration", "你抬头，看见一个面容清秀的年轻女生站在桌边，一手托着餐盘，一手指向对面的空位。"))
	story.append(_line("narration", "她胸前挂着橙色工牌——那是实习生工牌的统一颜色。正式职工的工牌都是蓝白色。"))
	story.append(_line("narration", "她注意到你的视线，低下头腼腆地笑着，嘴角边开出两个梨涡。", "", "intern"))
	story.append(_line("dialogue", "前辈好，我是 A&R 部门的实习生，我叫赵幼琳。", "赵幼琳", "intern"))

	story.append(_scene("studio", "录音室A", "17:13", "当面对质"))
	story.append(_line("narration", "回忆被录音室大门撞开的声音截断。姜恩彩微微侧身，将几乎快哭出来的赵幼琳推到控制台前。", "", "jiang", [], "impact"))
	story.append(_line("dialogue", "AM00 老师，打扰了。关于刚才孩子们表现出的“失误”，我已经查清原因。我想，由当事人亲自向您汇报会比较清楚。", "姜恩彩", "jiang"))
	story.append(_line("narration", "接下来的五分钟，你见识到什么叫真正的“职场公开处刑”。"))
	story.append(_line("narration", "赵幼琳结结巴巴、带着哭腔交代了自己如何误将废弃的 V5 版本命名为 FINAL，并发给经纪团队的全过程。", "", "intern"))
	story.append(_line("narration", "AM00 坐在宽大的转椅上，连姿势都没有换一下。他冷冷看着瑟瑟发抖的实习生，空气里弥漫着令人窒息的高压。"))
	story.append(_line("dialogue", "所以，因为你连最基础的文件管理规范都不懂，不仅浪费了这三个新人整整三天的声乐训练，还差点浪费我一下午的录音档期？", "AM00", "am00"))
	story.append(_line("dialogue", "对不起！真的非常对不起！是我工作失误……", "赵幼琳", "intern"))
	story.append(_line("narration", "AM00 没有喊停，实习生只能维持九十度鞠躬。冷汗顺着她的额头滴在控制台前的地毯上。"))
	story.append(_line("narration", "你在一旁看得心惊肉跳，转头瞥了姜恩彩一眼。她只是面无表情地双手抱臂，仿佛这种残酷的精神施压是再正常不过的行业规范。", "", "jiang"))
	story.append(_line("thought", "这就是 K-POP 工业流水线吗……任何一个微小的螺丝钉松动，迎来的都是毫不留情的碾压。"))
	story.append(_line("thought", "姜组长也好，AM00 老师也罢，他们早已习惯用恐惧和高压来维持这台机器的完美运转。"))
	story.append(_line("narration", "终于，AM00 似乎觉得这场立威已经足够。他挥了挥手，像赶走一只苍蝇一样让赵幼琳出去。"))
	story.append(_line("narration", "尽管赵幼琳起身时仍旧低着头，但在她转身的一瞬间，你还是看见了她泛红眼眶里积攒的泪水。", "", "intern"))
	story.append(_choice("intern_empathy", "那一瞬间，你心里闪过的是——", [
		_option("guilty", "有些内疚", [
			_line("thought", "虽然这件事的确是她的失误，但我是不是……原本可以换一种解决方式？")
		]),
		_option("not_guilty", "有什么好内疚的？", [
			_line("narration", "你压下心头一闪而过的情绪。"),
			_line("thought", "想什么呢？本来就是她失职，捅了这么大的篓子。我只是做了份内的事而已。")
		])
	]))
	story.append(_line("dialogue", "既然是一场误会，态度问题就不存在了。但事实是，你们现在脑子里装的，全是错的 V5。", "AM00", "am00"))
	story.append(_line("narration", "AM00 抬起手腕看了看表，目光如利刃般扫过所有人。"))
	story.append(_line("dialogue", "现在是 17:15。距离你们 18:30 出发去拍封面，还有一小时十五分钟。", "AM00", "am00"))
	story.append(_line("dialogue", "我把 V7 的 Guide 放三遍。你们坐在这里听，听完立刻进 Booth 重新试音分 Part。能吃透多少，看你们自己的本事。", "AM00", "am00"))
	story.append(_line("narration", "伴随着 AM00 按下播放键，全新的 V7 版本旋律在录音室里轰然响起。"))
	story.append(_line("narration", "没有人抱怨时间太紧，也没有人敢有半点分心。几个孩子死死盯着歌词本，嘴唇快速开合，在心里疯狂重构那条全新的旋律线。", "", "member_0"))
	story.append(_line("narration", "在这短短的七十五分钟里，你亲眼见证了这群尚未出道的新人，在绝境高压下爆发出的恐怖消化能力。"))
	story.append(_scene("studio", "录音室A", "18:28", "八倍速的灾难片"))
	story.append(_line("narration", "接下来的时间，简直像按下八倍速的灾难片。他们重新进棚、试音、死磕每一个改动的切分音，终于在 18:28 踩着死线，勉强敲定主打歌的 Part 分配。"))
	story.append(_scene("commute", "大楼前", "18:31", "任务一 · 收束"))
	story.append(_line("narration", "紧接着，他们就被你像塞行李一样火急火燎地塞进保姆车，连一口水都没来得及多喝。"))
	story.append(_line("narration", "看着他们在车座上累得东倒西歪，你当时天真地以为：搞定了主打歌分 Part 这个大危机，接下来总该能稍微喘口气了吧。"))
	story.append(_line("immersive", "但事实证明，打工人的幻想，永远会被资本家的日程表无情碾碎。", "", "", [], "fade_text"))
	story.append(_line("immersive", "那场惊心动魄的录音室风波根本不是什么高潮。它仅仅只是“出道地狱模式”的一个热身。", "", "", [], "fade_text"))
	story.append({"kind": "finish"})

	return story


static func _scene(background: String, location: String, clock: String, chapter: String) -> Dictionary:
	return {
		"kind": "scene",
		"background": background,
		"location": location,
		"clock": clock,
		"chapter": chapter
	}


static func _line(
	mode: String,
	text: String,
	speaker: String = "",
	portrait: String = "",
	terms: Array = [],
	effect: String = "",
	audio_cue: String = ""
) -> Dictionary:
	return {
		"kind": "line",
		"mode": mode,
		"text": text,
		"speaker": speaker,
		"portrait": portrait,
		"terms": terms,
		"effect": effect,
		"audio_cue": audio_cue
	}


static func _choice(choice_id: String, prompt: String, options: Array[Dictionary]) -> Dictionary:
	return {"kind": "choice", "id": choice_id, "prompt": prompt, "options": options}


static func _option(option_id: String, text: String, branch: Array[Dictionary]) -> Dictionary:
	return {"id": option_id, "text": text, "branch": branch}


static func _topic_loop(loop_id: String, prompt: String, topics: Array[Dictionary]) -> Dictionary:
	return {"kind": "topic_loop", "id": loop_id, "prompt": prompt, "topics": topics}


static func _topic(topic_id: String, text: String, branch: Array[Dictionary]) -> Dictionary:
	return {"id": topic_id, "text": text, "branch": branch}


static func _modal(modal_type: String, title: String, subtitle: String, rows: Array[String]) -> Dictionary:
	return {
		"kind": "modal",
		"modal_type": modal_type,
		"title": title,
		"subtitle": subtitle,
		"rows": rows
	}

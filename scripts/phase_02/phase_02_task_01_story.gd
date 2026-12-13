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
	story.append(_line("narration", "你朝姜恩彩点点头。玻璃门刚一合上，{member_0}就摘下了耳机。"))

	story.append(_scene("lounge", "休息室", "16:55", "危机处理"))
	story.append(_line("narration", "成员们立刻心领神会，乖乖跟了上来。你安排他们先坐下休息。"))
	story.append(_line("narration", "看着他们一个个情绪低落的样子，你心中充满疑问。但很多事情，不是现在该想的。"))
	story.append(_line("narration", "随行经纪人的职责，是确保艺人的工作顺利完成。任何会影响工作进程的因素，都需要立刻解决；其余的问题，都得往后延。"))
	story.append(_line("narration", "现在，姜恩彩正在外面拖住制作人。你终于得到片刻，仔细分析当前局面。"))
	story.append(_choice("first_move", "五分钟。先做什么？", [
		_option("team", "先听听成员的耳返", [
			_line("dialogue", "别急着道歉。你们练习时，最后两拍怎么唱？", "你"),
			_line("narration", "{member_1}在桌上敲了两下，另外两个人同时哼出一个下行的尾音。"),
			_line("dialogue", "我录下来了。连耳机里的伴奏也录进去了。", "{member_1}", "member_1")
		]),
		_option("file", "翻出三天前的群聊附件", [
			_line("narration", "CR_OWN_Title_FINAL.mp3。发送时间是三天前的 14:06，文件名里连个日期都没有。"),
			_line("thought", "制作人说他改过调。要是我们手里这份，是他改调之前的呢？")
		])
	]))
	story.append(_scene("hallway", "录音室门外", "17:03", "核对版本"))
	story.append(_line("dialogue", "组长，我想听一遍棚里的版本。三个人唱错同一个音，连错的拍子都一样。", "你"))
	story.append(_line("dialogue", "我去找 A&R。你把群里那一版准备好。", "姜恩彩", "jiang"))
	story.append(_line("narration", "十分钟后，走廊尽头响起一串急促的脚步。跟在组长身后的实习生，你在食堂见过。", "", "intern"))

	story.append(_scene("cafeteria", "公司食堂", "前日午休时分", "短暂回忆"))
	story.append(_line("narration", "中午的公司食堂人满为患。你好不容易在角落找到位置，坐下来准备开吃，满脑子都是下午的行程。"))
	story.append(_line("dialogue", "……抱歉打扰了，前辈。请问这个位置有人坐吗？", "？？", "intern"))
	story.append(_line("narration", "你抬头，看见一个面容清秀的年轻女生站在桌边，一手托着餐盘，一手指向对面的空位。"))
	story.append(_line("narration", "她胸前挂着橙色工牌——那是实习生工牌的统一颜色。正式职工的工牌都是蓝白色。"))
	story.append(_line("narration", "她注意到你的视线，低下头腼腆地笑着，嘴角边开出两个梨涡。", "", "intern"))
	story.append(_line("dialogue", "前辈好，我是 A&R 部门的实习生，我叫赵幼琳。", "赵幼琳", "intern"))

	story.append(_scene("studio", "录音室A", "17:13", "核对版本"))
	story.append({"kind": "studio_case"})
	story.append(_line("dialogue", "旧版到此为止。V7 从副歌进，先别抢着分 Part。我要听清每一个人。", "AM00", "am00", [], "impact"))
	story.append({"kind": "studio_aftermath"})
	story.append(_scene("commute", "保姆车", "18:31", "封面拍摄途中"))
	story.append(_line("narration", "保姆车驶出地库。工作群里，三个人在 V7 的附件下面依次回了一个勾。"))
	story.append(_line("immersive", "下次再有人说“只改一下时间”，我一定先看一眼排期表。", "", "", [], "fade_text"))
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

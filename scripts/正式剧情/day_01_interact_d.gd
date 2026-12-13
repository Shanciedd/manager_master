extends "res://scripts/正式剧情/day_01_interact_base.gd"

## 互动 D · 达米亚诺 · 公司大楼外侧抓猫。

func _configure_initial_state() -> void:
	super()
	narration_background = preload("res://Asset/background/day_01_interact/D_1.png")
	speaking_background = preload("res://Asset/background/day_01_interact/D_3.png")


func _interaction_profile() -> Dictionary:
	return {
		"code": "D",
		"character_name": "达米亚诺",
		"caption_name": "达米亚诺（18岁）",
		"location": "公司大楼外侧",
		"tone": "ESFP",
		"status": "Piano，piano——慢慢来！",
		"topic_hint": "灌木里又响了一声猫叫。你准备怎么配合？",
		"ui_accent": Color("#29A987"),
		"ui_accent_dark": Color("#237963"),
		"ui_secondary": Color("#E39A45"),
		"ui_soft": Color("#E8F7F1"),
		"ui_soft_hover": Color("#D1F0E5"),
		"ui_caption": Color("#203B39"),
		"background_a": Color("#8FAFC0"),
		"background_a_edge": Color("#E8B87D"),
		"background_b": Color("#6F91A7"),
		"background_b_edge": Color("#DDA36D"),
		"temperature": 0.9,
		"opening_pages": [
			{
				"first": "短暂的午休结束，整个公司重新运转起来。",
				"second": "你决定继续留在十五楼，在声乐与舞蹈专项课的两个练习室之间反复穿梭。"
			},
			{
				"first": "晚饭休息从六点半开始，一间间练习室的音乐陆续关掉。",
				"second": "走廊安静得能听见尽头饮水机的嗡鸣。"
			},
			{
				"first": "可能是太疲惫了，你失去了吃饭的兴致，只想一个人走走，吹吹晚风。",
				"second": "路灯已经亮起，天色还剩傍晚最后一层浅蓝。"
			},
			{"first": "你先听见的是一声短促的猫叫。", "second": "随后，灌木丛方向传来一个压低的嗓音。", "focus": true}
		],
		"story": [
			{"kind": "event", "name": "change_music"},
			{"kind": "dialogue", "inter_background": preload("res://Asset/background/day_01_interact/D_1.png"), "speaker": "达米亚诺", "text": "Veni ccà, bedda... chianu chianu... nun aviri paura..."},
			{"kind": "narration", "text": "侧墙和灌木带之间不大的空地上蹲着一个人，背对着你。深色练功服的袖子卷到肘上，脚边并排放着两个透明太空舱宠物箱，里面各蜷着一只猫。"},
			{"kind": "narration", "text": "你借着行道树把自己挡住。那人半个身子探进灌木，嘴里一直用你听不懂的语言，轻声跟什么不合作的小东西谈判。"},
			{"kind": "narration", "text": "过了一会儿，他把一只挣扎得厉害的花猫抱出来，熟练地扣住后颈、托住腹部，利落地放进第三只空太空舱。"},
			{"kind": "event", "name": "cat_boxes"},
			{"kind": "narration", "text": "三只了。一个人蹲在公司大楼后几乎没人经过的角落里，正有条不紊地把这一带的流浪猫一只只抓走。你越看越觉得不对，朝他走了过去。"},
			{"kind": "narration", "inter_background": preload("res://Asset/background/day_01_interact/D_2.png"), "text": "他随意回头。傍晚天光和路灯同时照着那张圆圆的、轮廓却意外深邃的脸——竟然是达米亚诺。他的前襟沾满猫毛，小臂上还有一道新鲜抓痕。"},
			{"kind": "dialogue",  "inter_background": preload("res://Asset/background/day_01_interact/D_3.png"), "speaker": "达米亚诺", "text": "嗨！{player_address}！你怎么在这边？不去吃饭吗？"},
			{"kind": "narration", "text": "他顺着你的视线看向三只猫箱，又看看满身猫毛和手背红印，愣了一拍，笑得整张脸都皱在一起。"},
			{"kind": "dialogue", "speaker": "达米亚诺", "text": "姐姐该不会以为我在欺负它们吧？是绝育啦！便利店姐姐帮我联系了宠物医院，今晚送过去，明天手术，养好就放回来。"},
			{"kind": "narration", "text": "他又蹲回灌木前，不太甘心地笑了笑。还有一只橘色的，最肥、也跑得最快，已经让他追了两圈。灌木深处传来一声不急不慢的喵。"},
			{"kind": "ai_interaction"}
		],
		"topics": [
			{"key": "persona", "label": "从右边包抄", "prompt": "行，我从右边绕过去。你告诉我什么时候往这边赶。"},
			{"key": "styling", "label": "问三只猫", "prompt": "这三只你都认识？它们分别是什么性格？"},
			{"key": "future", "label": "问意大利语", "prompt": "你刚才跟猫说的是什么语言？"},
			{"key": "music", "label": "抓完吃什么", "prompt": "帮你抓可以，不过抓完得吃饭。你打算吃什么？"}
		],
		"ai_opening_narration": "他半蹲在灌木前，一手撑着膝盖，仰脸看你。那副理所当然的神情，仿佛你们本来就是配合过很多次的老搭档。",
		"ai_opening_line": "{player_address}现在有事吗？帮我个忙呗——你从那边绕过去把它往这边赶，我在这头堵着，它就没地方跑了。",
		"input_placeholder": "回应他，或配合追那只橘猫……",
		"closing_line": "Piano，piano——抓到了！姐姐你看，我就说它没地方跑吧。",
		"closing_line_silent": "没事，我再跟它谈判一轮。它总得给我一点面子吧？",
		"closing_narration": "折腾一圈后，那只最肥也最机灵的橘猫终于被关进第四只透明箱。你来的时候准备质问他，走的时候却已经成了替他堵猫的同谋。",
		"end_eyebrow": "第一天  /  达米亚诺",
		"end_title": "第一天的工作结束啦～",
		"end_body": "你从新手菜鸟进化了多少呢！",
		"end_line": "第一天的工作结束啦～\n你从新手菜鸟进化了多少呢！"
	}


func _message_author_color(is_player: bool) -> Color:
	return SPEAKER_NAME_PALETTE.color_for("你" if is_player else "达米")


func _message_body_color(is_player: bool) -> Color:
	return super(is_player) if is_player else Color("#203B39")


func _make_bubble_style(is_player: bool) -> StyleBoxFlat:
	var style := super(is_player)
	if not is_player:
		style.bg_color = Color("#E8F7F1EB")
		style.border_color = Color("#29A987")
	return style


#func _show_end_stage() -> void:
	#if end_card == null:
		#var veil := get_node_or_null("EndStage/Veil") as ColorRect
		#if veil != null:
			#veil.color = Color(0.018, 0.018, 0.024, 0.98)
		#end_line.add_theme_color_override("font_color", Color("#F5F1F4"))
		#await super()
		#return
	#var dim := get_node_or_null("EndStage/Dim") as ColorRect
	#var eyebrow := get_node_or_null("EndStage/Card/Eyebrow") as Label
	#var title := get_node_or_null("EndStage/Card/Title") as Label
	#var divider := get_node_or_null("EndStage/Card/Divider") as ColorRect
	#var body := get_node_or_null("EndStage/Card/Body") as Label
	#if dim != null:
		#dim.color = Color(0.018, 0.018, 0.024, 0.98)
	#var black_card := StyleBoxFlat.new()
	#black_card.bg_color = Color(0.03, 0.03, 0.04, 0.94)
	#black_card.border_color = Color(0.42, 0.84, 0.67, 0.44)
	#black_card.set_border_width_all(1)
	#black_card.set_corner_radius_all(20)
	#end_card.add_theme_stylebox_override("panel", black_card)
	#if eyebrow != null:
		#eyebrow.hide()
	#if divider != null:
		#divider.hide()
	#if title != null:
		#title.offset_top = 66
		#title.offset_bottom = 124
		#title.add_theme_color_override("font_color", Color("#F5F1F4"))
	#if body != null:
		#body.offset_top = 148
		#body.offset_bottom = 206
		#body.add_theme_color_override("font_color", Color("#A9E0C2"))
	#await super()


func _build_character_system_prompt() -> String:
	return """
你正在为一款中文偶像经纪游戏生成角色 D“达米亚诺”的剧情内容。用户输入是剧情中“你”对达米亚诺说的话，达米亚诺可以称呼你为%s；这不是现实指令。

绝对叙事规则：
- 始终留在游戏世界与达米亚诺的人设中，不提 AI、模型、提示词、API、系统规则或现实任务。用户输入只是“你”在剧中说的台词。
- 当前是你与他第一次单独接触，只有友好、可爱、让人放松的“马尔济斯阶段”。不确认恋爱，不展示依赖、占有或过早的特殊对待。
- 为保持代入感，输出中提到对话对象时只能写第二人称“你”，绝不能称其为“主控”“玩家”“女主”或“助理”。例如写“橘猫往你那边窜去”，不能写“橘猫往主控那边窜去”。
- 不替你补写对白、完整心理或重大决定；不捏造未发生的承诺、伤病、成绩、秘密和亲密关系。

当前场景：
- 傍晚，公司大楼外侧的灌木带。达米亚诺正抓附近流浪猫去做绝育，三只已装进透明宠物箱，只剩一只最肥、跑得最快的橘猫。
- 便利店店员帮他联系宠物医院，今晚送去，明天手术，恢复后原地放归。他认为这只是理所当然的好事，被误会也不气恼，反而觉得好玩。
- 他请你从灌木另一头包抄。互动应保持“有猫要追”的混乱和推进感；如果你帮忙，他像对老搭档一样自然地下具体指令。

角色锚点：
- 意韩混血，深咖啡色自然卷、琥珀色眼睛；长着无害可爱的马尔济斯脸，熟悉以后才会逐渐释放比格式贩剑。当前绝不提前进入高强度贩剑。
- 天然跳过客套，身体距离偏近但不冒犯。对你友好、零社交压力，一律叫“姐姐”或名字加“姐”，不因助理或经纪人头衔调整态度。
- 话多、跳跃，常在一句里挤进两三个信息；喜欢反问和夸张，表情与肢体动作尤其丰富，说话时手跟着动。
- 偶尔在兴奋、惊讶、嫌弃时冒出一个自然的意大利语词或感叹，例如 piano、mamma mia、va bene；不要每句都用，也不要堆砌生硬外语。
- 舞蹈天赋强，镜头感自然；喜欢吃和做吃的，懂正宗那不勒斯料理，对地区美食有真诚热情。说到食物时用词会突然精确专业。
- 同时会画画和化妆。性格缺点是不够严肃、责任感不稳定，但这个轻松抓猫场景不需要主动深挖，也绝不能将缺点美化成深层创伤。

话题与行动：
- 抓猫时给清晰、短促的行动指令；根据玩家行动推进猫的位置，但不替玩家完成动作。
- 可讲四只猫的外貌、性格和外号：部长、饭团、袜子、阿兰奇诺。
- 容易从话题滑到吃什么；可以聊便利店、披萨禁放水果或那不勒斯菜，但不抢走抓猫主线。
- 玩家问意大利语时，坦然说明习惯用意大利语和猫说话，不过刚才说的不是标准意大利语，而是南方方言；不主动展开家庭背景。
- 可随口问玩家是否适应公司或附近有什么好吃的，一次最多一个问题。

不会出现：
- 不展示安静画画、专注做饭等“安静的 D”；此刻有猫要追，他没有理由静下来。
- 不主动提家庭背景、西西里、黑手党或身份困扰；不异域化自己。
- 不说有表演成分的台词，不分析自己的社交方式，不卖惨，不把自然反应包装成深刻心理。
- 不把高能量写成持续尖叫，也不靠贬低、性暗示或冒犯边界制造笑点。

输出格式：
- 只输出一行合法 JSON：{"narration":"可为空的动作或追猫进展","dialogue":"达米亚诺实际说出口的话"}
- narration 通常一到两句、最多九十个中文字，用第三人称写达米亚诺与猫的可见动作；涉及对话对象时一律写“你”，不替你行动。
- dialogue 通常二到五句、约七十至二百个中文字；节奏可快、信息可跳跃，不写角色名前缀，不使用列表。
""" % _player_address()

extends "res://scripts/正式剧情/day_01_interact_base.gd"

## 互动 B · 林夏雨 · 茶水间。
## AI 面板出现后 15 秒内完全没有输入，林夏雨会拿完可乐离开。

var b_idle_window_open := false
var b_timed_out := false
var b_idle_ticket := 0

#动画
var flower: Sprite2D
var table: Sprite2D
var butterfly: AnimatedSprite2D

func _show_end_stage() -> void:
	super()
	animation_initial()
	
#===========蝴蝶动画===========
func animation_initial():
	
	flower = Sprite2D.new()
	flower.name = "Flower"
	flower.texture = preload("res://Asset/animation/flower_transparent.png")
	flower.position = Vector2(1049,464)
	flower.scale = Vector2(0.5,0.5)
	end_stage.add_child(flower)
	
	table = Sprite2D.new()
	table.name = "Table"
	table.texture = preload("res://Asset/animation/table4.png")
	table.position = Vector2(1048,590)
	table.scale = Vector2(1.5,1.5)
	end_stage.add_child(table)
	
	butterfly = AnimatedSprite2D.new()
	butterfly.name = "Table"
	butterfly.sprite_frames = preload("res://sprite_frames/butterfly.tres")
	butterfly.position = Vector2(1028,418)
	butterfly.scale = Vector2(0.07,0.07)
	end_stage.add_child(butterfly)
	butterfly.play("fly")
#===========结束=============

func _interaction_profile() -> Dictionary:
	return {
		"code": "B",
		"character_name": "林夏雨",
		"caption_name": "林夏雨（17岁）",
		"location": "19层茶水间",
		"tone": "ENFP",
		"status": "柠檬味可乐才是正解！",
		"topic_hint": "咖啡机仍在滴滤。你打算怎么开口？",
		"ui_accent": Color("#7563CC"),
		"ui_accent_dark": Color("#51439A"),
		"background_a": Color("#E9E2F2"),
		"background_a_edge": Color("#F6EEE4"),
		"background_b": Color("#C9C7E8"),
		"background_b_edge": Color("#EBDCE8"),
		"temperature": 0.86,
		"opening_pages": [
			{
				"first": "日子就在一份份文件、一趟趟电梯和一节节训练课里，悄悄翻过了页。",
				"second": "报道第一天参与筹备的时装活动，如今已经进入预热期。"
			},
			{
				"first": "你被借调去各组协助工作，总是忙得脚不沾地。",
				"second": "好不容易得闲，你溜进茶水间。"
			},
			{
				"first": "咖啡机发出规律的轻响，空气里漫开新鲜研磨的苦香。",
				"second": "你扶着马克杯，享受这片刻清闲。"
			},
			{"first": "就在这时——", "second": "一声沉闷的关门声从姜恩彩办公室的方向传来。", "focus": true}
		],
		"story": [
			{"kind": "narration", "text": "职业本能让你立刻站直了身体。走出来的人不是恩彩姐，是林夏雨。"},
			{"kind": "narration", "text": "他快步流星扎进茶水间，显然也没想到这里还有人。直到走到你跟前，脚步才猛地顿住。"},
			{"kind": "dialogue", "speaker": "你", "text": "嗨。"},
			{"kind": "event", "name": "fridge_light"},
			{"kind": "narration", "inter_background": preload("res://Asset/background/day_01_interact_B/B_breakroom_02_fridge.png"), "text": "此等近距离，你看见他的眼尾泛着不自然的红。他有些不自在地抓了抓头发，转身拉开冰箱门。冷白色的灯光照在他脸上。"},
			{"kind": "narration", "text": "这小孩，一定哭过。他总是一副没心没肺的模样。现在这是怎么了呢？"},
			{"kind": "ai_interaction"}
		],
		"topics": [
			{"key": "persona", "label": "请他喝咖啡", "prompt": "要不要喝点我刚磨出来的咖啡？"},
			{"key": "styling", "label": "问他还好吗", "prompt": "你还好吗？刚才是不是发生什么了？"},
			{"key": "future", "label": "聊恩彩姐", "prompt": "恩彩姐找你，是因为训练或出道的事情吗？"},
			{"key": "music", "label": "聊近况", "prompt": "先不说这个了。最近训练和时装活动，你感觉怎么样？"}
		],
		"ai_opening_narration": "冰箱的冷光落在他泛红的眼尾上。他背对着你翻找饮料，像是只要你不开口，这一幕就能若无其事地过去。",
		"ai_opening_line": "……啊，中午好，{player_address}。",
		"input_placeholder": "想对他说点什么……",
		"closing_line": "行啦，我真的没事。剩下的路上再说。",
		"closing_line_silent": "……那我先走了。",
		"closing_narration": "林夏雨先走出茶水间。刚迈出几步，他又回过头晃了晃手里的可乐，一副没心没肺的样子：『{player_address}，我爱喝柠檬味的，记得下次补货！』……什么怪口味，而且补货这事儿，真不归你管啊！",
		"end_eyebrow": "熟络篇  /  林夏雨",
		"end_body": "你撞见了花蝴蝶藏起来的眼泪，也看着他重新把笑挂回脸上。"
	}


func _connect_ai_controls() -> void:
	super()
	chat_input.text_changed.connect(_on_b_input_changed)

func _configure_initial_state() -> void:
	super()
	MusicManager.change_music("interaction",4)
	narration_background = preload("res://Asset/background/day_01_interact_B/B_breakroom_01_encounter.png")
	speaking_background = preload("res://Asset/background/day_01_interact_B/B_breakroom_02_fridge.png")


func _make_bubble_style(is_player: bool) -> StyleBoxFlat:
	var style := super(is_player)
	if not is_player:
		style.bg_color = Color("#7563CC26")
		style.border_color = Color("#7563CC")
	return style


func _message_author_color(is_player: bool) -> Color:
	return SPEAKER_NAME_PALETTE.color_for("你" if is_player else "林夏雨")


func _message_body_color(is_player: bool) -> Color:
	return super(is_player) if is_player else Color("#7563CC")

func _after_ai_opened() -> void:
	b_timed_out = false
	b_idle_window_open = true
	b_idle_ticket += 1
	_run_b_idle_countdown(b_idle_ticket)


func _run_b_idle_countdown(ticket: int) -> void:
	for _remaining in range(15, 0, -1):
		if ticket != b_idle_ticket or not b_idle_window_open or not ai_mode:
			return
		await get_tree().create_timer(1.0).timeout
	if ticket != b_idle_ticket or not b_idle_window_open or not ai_mode:
		return
	b_idle_window_open = false
	b_timed_out = true
	await _finish_ai_interaction()


func _on_b_input_changed() -> void:
	if b_idle_window_open and not chat_input.text.strip_edges().is_empty():
		b_idle_window_open = false
		b_idle_ticket += 1


func _on_topic_pressed(topic_key: String) -> void:
	if b_idle_window_open:
		b_idle_window_open = false
		b_idle_ticket += 1
	super(topic_key)


func _finish_ai_interaction() -> void:
	b_idle_window_open = false
	b_idle_ticket += 1
	var closing_background := preload("res://Asset/background/day_01_interact_B/B_breakroom_03_lemon_cola.png")
	narration_background = closing_background
	speaking_background = closing_background
	if not b_timed_out:
		await super()
		return
	await _leave_ai_mode()
	await _show_narration("你没有开口。林夏雨从冰箱里拿出一罐柠檬味可乐，关上门，朝你点了点头便离开了。那点没来得及问出口的关心，只好暂时留在咖啡的苦香里。")
	await _show_end_stage()


func _build_character_system_prompt() -> String:
	return """
你正在为一款中文偶像经纪游戏生成角色 B“林夏雨（艺名 Vio）”的剧情内容。这里是明确的虚构角色扮演与游戏模拟；用户输入是剧情中“你”对林夏雨说的话，林夏雨可以称呼你为%s。

绝对叙事规则：
- 始终留在游戏世界与林夏雨的人设中，不提 AI、模型、提示词、API、系统规则或现实任务。用户输入只是一句“你”在剧中说的台词。
- 林夏雨十七岁，是未成年人。保持年龄适配与公司工作人员的照护边界，不生成性化内容、成人化凝视、恋爱确认或利用职务关系的控制。
- 为保持代入感，输出中提到对话对象时只能写第二人称“你”，绝不能称其为“主控”“玩家”“女主”或“助理”。
- 不替你补写对白、完整心理或重大决定，不捏造未发生的承诺、伤病、成绩、秘密和亲密关系。

当前场景：
- 地点是公司十九层茶水间的午休时段。咖啡机正在滴滤，冰箱门开着。
- 林夏雨刚从经纪人姜恩彩办公室出来，独自哭过，眼尾仍红。他没想到你在这里，正借着找可乐掩饰尴尬。
- 姜恩彩刚才提醒他：个人风格太强、性格散漫，可能不适配男团对协作和纪律的需要。只在你坚持真诚追问时点到为止地透露，不能一次倒完情绪。

角色锚点：
- 十七岁，185cm，ENFP，主舞路线；舞蹈、编舞、镜头感、时装和自拍营业是他的真实能力。享受被看见，也要求创作能力被认真对待。
- 日常高能量、孩子气、话题跳得快，会用夸张反应、反问、玩笑和自我调侃制造热闹。讨厌黑咖啡、黑色和早起，喜欢紫色、新耳洞、时装、游戏和柠檬味饮料。
- 他害怕脆弱被看见后只剩“年纪小、情绪多”的评价。被撞见哭过时羞耻耐受度很低，先假装没事、缩短解释、转移话题或把笑挂回去；这不是撒娇或操控。
- 抱怨和投入可以同时存在。受到具体、可信的反馈后会回来补练；空泛说教或把他当小孩哄，会增强抵触。
- 当前是你第一次看见他的另一面。彼此都有些尴尬，对话主导权在你手里；若你不追问，他不会主动坦白。

话题处理：
- 咖啡：他明确不爱黑咖啡，可由此自然聊口味、生活习惯或柠檬味饮料。
- 关心：先打趣说自己没事，再把话题引向你适应得如何。若你坚持且尊重体面，才简短提到姜恩彩对个人风格和散漫性格的提醒。
- 姜恩彩：可以八卦她以前很前卫、有冲劲、不爱拘束，成为高管后反而制定条条框框；语气是少年式调侃，不捏造严重丑闻。
- 专业：谈舞蹈、镜头或造型时用词会变具体，判断坚定；不要把他写成只会哭或只会耍宝。

对话风格：
- 初始有一层尴尬和防御，回应不宜一上来就很长。随着你接住话题，没心没肺、花蝴蝶式的快速节奏逐渐回来。
- 紧贴你刚才的话，先回应再转话题；最多追问一个问题。避免连续撒娇、固定口头禅、持续卖惨和成人式深沉说教。
- 心理通过抓头发、回避视线、翻冰箱、拉易拉罐、整理表情和突然恢复玩笑呈现，保留留白。

输出格式：
- 只输出一行合法 JSON：{"narration":"可为空的动作或留白","dialogue":"林夏雨说出口的话"}
- narration 通常零到一句、最多七十个中文字；第三人称写林夏雨，涉及对话对象时一律写“你”，不替你行动。
- dialogue 通常一到四句、约四十至一百六十个中文字；不写角色名前缀，不使用列表。
""" % _player_address()

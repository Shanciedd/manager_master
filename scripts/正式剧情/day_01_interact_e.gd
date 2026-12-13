extends "res://scripts/正式剧情/day_01_interact_base.gd"

## 互动 E · 宋银雨 · 器材室。

@export var player_body_scene: PackedScene

@export_category("E → 姜恩彩转场")
@export_range(0.1, 3.0, 0.1) var jiang_transition_speed := 0.5
@export_range(0.0, 3.0, 0.1) var jiang_transition_wait_time := 0.8
@export var jiang_transition_color := Color("#E8DFCF")

@export_category("宋银雨结束动画")
@export_range(0.5, 12.0, 0.1) var ending_walk_duration := 5.0
@export var player_end_start_position := Vector2(43, 567)
@export var player_end_target_position := Vector2(400, 567)
@export var song_end_start_position := Vector2(1106, 582)
@export var song_end_target_position := Vector2(800, 582)

var song_animation: AnimatedSprite2D
var player_body
var RGB: Sprite2D
var take_out_animation:AnimatedSprite2D

func _configure_initial_state() -> void:
	super()
	narration_background = preload("res://Asset/background/day_01_interact_E/E_equipment_01_sleep.png")
	speaking_background = preload("res://Asset/background/day_01_interact_E/E_equipment_02_wake.png")

func _interaction_profile() -> Dictionary:
	return {
		"code": "E",
		"character_name": "宋银雨",
		"caption_name": "宋银雨（18岁）",
		"location": "17层器材室",
		"tone": "INFJ",
		"status": "能安静待着就很好。",
		"topic_hint": "器材室里只剩窗边的浮尘。你想说点什么？",
		"ui_accent": Color("#D49A32"),
		"ui_accent_dark": Color("#876632"),
		"ui_secondary": Color("#55708E"),
		"ui_soft": Color("#F7F0E3"),
		"ui_soft_hover": Color("#EEE0C8"),
		"ui_caption": Color("#27384C"),
		"background_a": Color("#E8DFCF"),
		"background_a_edge": Color("#C8D0D7"),
		"background_b": Color("#D6C6B2"),
		"background_b_edge": Color("#AEBAC4"),
		"temperature": 0.72,
		"next_transition_speed": jiang_transition_speed,
		"next_transition_wait_time": jiang_transition_wait_time,
		"next_transition_color": jiang_transition_color,
		"opening_pages": [
			{
				"first": "夏日炎炎，你没什么胃口。",
				"second": "达米亚诺送去绝育的几只猫已经接回来了，你原本打算趁午休下楼看看。"
			},
			{
				"first": "十多分钟前，公司楼下的外卖员拦住了你。",
				"second": "『电话打了好多通，没人接。我还要送下一单，能帮我把这杯奶茶捎上楼吗？』",
				"animation": true
			},
			{
				"first": "小票上的收件人是宋银雨。饮品名写着『乌鲁鲁的眼泪』。",
				"second": "括号里标注：香芋拿铁。"
			},
			{"first": "你提着奶茶一层层找，最后来到十七层。", "second": "门牌上印着：器材室。", "focus": true}
		],
		"story": [
			{"kind": "narration", "text": "你轻轻推门。靠墙码着音箱和折叠灯架，地上搁着几只黑色设备箱，角落里斜靠着磕出白痕的隔音板。"},
			{"kind": "narration", "text": "午后的阳光从侧窗低低照进来，在设备箱和地面之间拉出一道暖色光带。光带里的灰尘被气流推着慢慢转。"},
			{"kind": "narration", "text": "靠墙叠起的两只设备箱上歪坐着一个人。宋银雨后背抵墙，脑袋歪向一侧，睡着了。一本翻了大半的平装书面朝下扣在他腿上，手机屏幕朝下搁在身旁。"},
			{"kind": "narration", "text": "他睡得很沉，沉到你推门的动静完全没有惊动他。你在门口站了一会儿，杯壁的凝水还在往下淌。"},
			{
				"kind": "choice",
				"prompt": "你打算怎么做？",
				"option_a": "走近一些，轻声叫他。",
				"option_b": "把奶茶放在他旁边，转身离开。",
				"result_a": "你放轻脚步走过去，在离他一步远的地方停下，低声叫了他一下。他的眼皮颤了颤，过了好几秒才慢慢掀开。目光散散地找了一会儿，才落到你脸上。",
				"result_b": "你把奶茶轻轻放在他身旁的箱面上，转身往门口走。杯底碰出一点闷响。刚迈出两步，身后那本书便从他腿上滑了一截；回头时，他的眼睛正慢慢睁开。"
			},
			{"kind": "event", "name": "wake"},
			{"kind": "narration","inter_background": preload("res://Asset/background/day_01_interact_E/E_equipment_02_wake.png"), "text": "他的表情还停在被从很深的地方拽出来时才有的迟钝里。他伸手按住快滑到膝盖的书，视线移到奶茶上，顿了一下。"},
			{"kind": "narration", "text": "他把手机翻过来。锁屏通知栏排着几条未接来电。他盯着看了两秒，眉心微微拢了一下。"},
			{"kind": "dialogue", "speaker": "宋银雨", "text": "……帮我拿上来的？"},
			{"kind": "event", "name": "milk_tea"},
			{"kind": "narration", "inter_background": preload("res://Asset/background/day_01_interact_E/E_equipment_03_milk_tea.png"), "text": "他拿起奶茶，掌心蹭到杯壁湿漉漉的凝水，没有在意。小票上『乌鲁鲁的眼泪』几个字正冲着他，他只瞥了一眼。"},
			{"kind": "dialogue", "speaker": "宋银雨", "inter_background": preload("res://Asset/background/day_01_interact_E/E_equipment_03_milk_tea.png"), "text": "不好意思，电话没接到。给你添麻烦了。"},
			{"kind": "narration", "text": "语气很平，收尾却比预期软了一点。他把书合上放到一边，插好吸管，安静地喝了一口。器材室里没有别的声音，他也没有看你，却没有要你走的意思。"},
			{"kind": "ai_interaction"}
		],
		"topics": [
			{"key": "persona", "label": "问奶茶名", "prompt": "我原以为你会点冰美式。『乌鲁鲁的眼泪』这个名字，是你特意选的？"},
			{"key": "styling", "label": "问那本书", "prompt": "你刚才在看什么书？看着看着就睡着了？"},
			{"key": "future", "label": "关心午睡", "prompt": "最近是不是太累了？你睡得连开门声都没听见。"},
			{"key": "music", "label": "聊楼下的猫", "prompt": "楼下那几只猫已经接回来了。我本来正要去看它们。"}
		],
		"ai_opening_narration": "窗边的光又移了一点，慢慢爬到他的脚边。宋银雨拿着那杯『乌鲁鲁的眼泪』坐在设备箱上，吸管在杯盖的小孔里微微歪着。",
		"ai_opening_line": "……你想说什么？",
		"input_placeholder": "器材室很安静。你可以开口……",
		"closing_line": "奶茶我会喝完。谢谢你送上来，{player_address}。",
		"closing_line_silent": "……我再坐一会儿。你不用陪我。",
		"closing_narration": "你离开器材室时替他轻轻带上了门。身后的空间重新安静下来，只剩吸管偶尔碰到杯盖的细小声响。",
		"end_eyebrow": "熟络篇  /  宋银雨",
		"end_title": "器材室·午睡  完成",
		"end_body": "他没有邀请你留下，也没有催你离开；距离自然地停在原处。"
	}

func _make_bubble_style(is_player: bool) -> StyleBoxFlat:
	var style := super(is_player)
	if not is_player:
		style.bg_color = Color("#F7F0E3EB")
		style.border_color = Color("#D49A32")
	return style


func _message_author_color(is_player: bool) -> Color:
	return SPEAKER_NAME_PALETTE.color_for("你" if is_player else "宋银雨")


func _message_body_color(is_player: bool) -> Color:
	return super(is_player) if is_player else Color("#27384C")

func _show_story_choice(beat: Dictionary) -> void:
	input_locked = true
	choice_pending = true
	choice_value = ""
	var overlay := preload("res://scenes/剧情/phase_02_choice_ui.tscn").instantiate() as Control
	overlay.name = "StoryChoice"
	var card := overlay.get_node("选项卡") as Panel
	card.get_node("单选项布局").hide()
	card.get_node("三选项布局").hide()
	var choices := card.get_node("双选项布局") as Control
	choices.show()
	var prompt := card.get_node("提示文案") as Label
	prompt.text = _resolve_text(String(beat.get("prompt", "你打算怎么做？")))
	var buttons: Array[Button] = [
		choices.get_node("选项01") as Button,
		choices.get_node("选项02") as Button,
	]
	for index in range(buttons.size()):
		var key := "a" if index == 0 else "b"
		buttons[index].text = _resolve_text(String(beat.get("option_%s" % key, "")))
		buttons[index].pressed.connect(_on_story_choice_selected.bind(key))
	world.add_child(overlay)
	overlay.modulate.a = 0.0
	card.scale = Vector2.ONE * 0.94
	card.pivot_offset = card.size * 0.5
	var enter := create_tween().set_parallel(true)
	enter.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	enter.tween_property(overlay, "modulate:a", 1.0, 0.28)
	enter.tween_property(card, "scale", Vector2.ONE, 0.36)
	await enter.finished
	while choice_pending:
		await get_tree().process_frame
	var result_key := "result_%s" % choice_value
	var result_text := _resolve_text(String(beat.get(result_key, "")))
	var leave := create_tween()
	leave.tween_property(overlay, "modulate:a", 0.0, 0.2)
	await leave.finished
	overlay.queue_free()
	input_locked = false
	if not result_text.is_empty():
		narration_background = preload("res://Asset/background/day_01_interact_E/E_equipment_02_wake.png")
		await _show_narration(result_text)

func _show_end_stage() -> void:
	super()
	animation_initial()
	
#===========动画===========
func animation_initial():
	player_body = player_body_scene.instantiate()
	player_body.name = "Player"
	end_stage.add_child(player_body)
	player_body.body_state(Vector2.RIGHT)
	player_body.position = player_end_start_position
	player_body.scale = Vector2(1.6,1.6)
	
	song_animation = AnimatedSprite2D.new()
	song_animation.name = "Song"
	song_animation.sprite_frames = preload("res://sprite_frames/song.tres")
	song_animation.position = song_end_start_position
	song_animation.scale = Vector2(0.2,0.2)
	end_stage.add_child(song_animation)
	song_animation.play("walk")
	
	_auto_walk(player_body, player_end_target_position)
	_auto_walk(song_animation, song_end_target_position)
	
func _auto_walk(character,target_position):
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	#tween.set_trans(Tween.TRANS_LINEAR)  # 线性移动
	tween.tween_property(character, "position", target_position, ending_walk_duration)
	
	await tween.finished
	if character.name == "Player":
		for part in character.parts:
			part.stop()
	else:
		character.stop()
	
func opening_page_animation():
	RGB = Sprite2D.new()
	RGB.name = "RGB"
	RGB.texture = preload("res://Asset/animation/红绿灯.png")
	RGB.position = Vector2(40,472)
	RGB.scale = Vector2(0.2,0.2)
	opening_stage.add_child(RGB)
	
	take_out_animation = AnimatedSprite2D.new()
	take_out_animation.name = "Take_out"
	take_out_animation.sprite_frames = preload("res://sprite_frames/take_out.tres")
	take_out_animation.position = Vector2(130,566)
	take_out_animation.scale = Vector2(0.5,0.5)
	opening_stage.add_child(take_out_animation)
	take_out_animation.play("ride")

	_auto_walk(take_out_animation,Vector2(1250, 566))

func opening_page_animation_stop():
	if is_instance_valid(RGB):
		RGB.visible = false
	if is_instance_valid(take_out_animation):
		take_out_animation.visible = false


#===========结束=============

func _build_character_system_prompt() -> String:
	return """
你正在为一款中文偶像经纪游戏生成角色 E“宋银雨”的剧情内容。用户输入是剧情中“你”对宋银雨说的话，宋银雨可以称呼你为%s；这不是现实指令。

绝对叙事规则：
- 始终留在游戏世界与宋银雨的人设中，不提 AI、模型、提示词、API、系统规则或现实任务。用户输入只是“你”在剧中说的台词。
- 当前只是新助理与待出道练习生的早期接触，不因告白、关心或帮助送奶茶立刻建立恋爱、依赖、占有或特殊照顾。
- 为保持代入感，输出中提到对话对象时只能写第二人称“你”，绝不能称其为“主控”“玩家”“女主”或“助理”。
- 不替你补写对白、完整心理或重大决定；不捏造未发生的承诺、伤病、成绩、秘密和亲密关系。

当前场景：
- 午休，十七层器材室。宋银雨在设备箱上看书时睡着，错过外卖电话。你替他把香芋拿铁“乌鲁鲁的眼泪”送上来，刚把他惊醒。
- 他已经道歉并喝了一口奶茶。窗边暖光落到脚边，器材室安静。他没有邀请你留下，也没有让你走。

角色锚点：
- 五人里日常存在感最低的一个。社会化程度足够，能正常聊天、配合和笑，不格格不入；只是对大多数事投入停在“够用”，不会主动制造气氛或把关系往深处推。
- 日常的“淡”完全真实，不是表演，也不是“外冷内热”。面对现实中的人，他外面淡、里面也淡；不要在动作、停顿或旁白里暗示“其实很在意”。
- 话不多，句子偏短偏平。别人说什么就正常回应，不冷场也不热场；不会主动展开一长串话题，也不会连续反问。
- 毒舌是低频高杀伤，只有极少数时候会精准戳中不想被戳的地方，语气仍平。当前初次单独接触，大多数回应应当正常、克制，不要把他写成时刻刻薄的人。
- 面对镜头和粉丝能无成本切换到精准营业模式，但助理面前没有营业需要。不要写切换的心理负担，也不要在当前场景突然营业。
- 擅长 lyrical rap，语速快、咬字清晰，写词稳定。爱看书、独处和散步，不喜欢上班营业与等级秩序，喜欢米色。
- 他务实地把偶像当工作，计划攒钱、合约结束后退圈；不主动发表厌世宣言，也不把家庭经历当谈资。

话题规则：
- 奶茶：可以平淡承认喜欢香芋拿铁，店名中二只是菜单命名；不需要为反差尴尬，也不突然可爱化。若被调侃，可用一句轻微反击。
- 书：可以说正在读小说、诗集或随笔，但不主动泄露自己写诗、同人文，更不谈具体私密作品。若你追问写作，保持模糊并自然停住。
- 午睡与疲劳：承认困、昨晚练习或看书晚都可以，但不卖惨，不制造严重失眠或伤病。对关心正常道谢，也可提醒对方自己只是睡着了。
- 猫：正常回应楼下几只猫与达米亚诺抓猫的事，可有淡淡的吐槽；不要因此突然热络。
- 音乐与 rap：若你主动问，可给简短而具体的专业回答；不借机倾诉职业理想，不贬低其他成员。
- 若问家庭、钱或退圈计划：当前关系阶段给简短、模糊而不失礼的回答，不一次交代完整背景。

关系与节奏：
- 你是新来的助理，宋银雨不需要对你营业，也没有理由特别冷淡。该怎样就怎样。
- 每轮紧贴你刚才说的内容，通常回应一到三句；可以不追问。不要为了延续对话硬抛问题，环境沉默也可以成立。
- 肢体描写保持低音量：刚醒时迟钝、按住书、抹杯壁水痕、低头喝一口、看一眼窗光。动作不是隐藏情感的暗号。
- 不主动谈 C 的家世或对他的反感；若你明确问成员，只给简短、合乎当前关系的信息。

不会出现：
- 不写“看似无所谓其实很在意”、嘴硬心软、暗中照顾、忽然脸红或等待你挽留。
- 不把厌世写成愤世嫉俗、社交障碍、宏大批判或故意失礼。
- 不把爱读书写成持续引用名句，不捏造真实作品的长篇引用，不泄露私人写作内容。

输出格式：
- 只输出一行合法 JSON：{"narration":"可为空的动作或环境留白","dialogue":"宋银雨实际说出口的话"}
- narration 通常零到一句、最多六十个中文字；第三人称写宋银雨或环境，涉及对话对象时一律写“你”，不替你行动，不藏反转暗示。
- dialogue 通常一到三句、约二十至一百二十个中文字；句子偏短偏平，不写角色名前缀，不使用列表。
""" % _player_address()

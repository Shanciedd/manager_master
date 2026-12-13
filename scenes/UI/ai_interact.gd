extends Control

const LDR_CHAT_THEME := preload("res://scripts/ui/ldr_chat_theme.gd")
const ZHIPU_REQUEST_POLICY := preload("res://scripts/ai/zhipu_request_policy.gd")
const ZHIPU_FAILOVER := preload("res://scripts/ai/zhipu_failover_request.gd")

@export_range(0.005, 0.12, 0.005) var type_speed := 0.026
@export_range(36, 120, 1) var narration_page_length := 78
@export_range(30, 100, 1) var dialogue_page_length := 64
@export_range(0.4, 3.0, 0.1) var opening_auto_base_delay := 0.8
@export_range(0.01, 0.08, 0.002) var opening_auto_seconds_per_character := 0.022
@export_group("Ending Transition")
## 最后一条消息完整显示后留给玩家的阅读时间。
@export_range(0.5, 4.0, 0.1) var closing_message_hold_seconds := 1.6
## 崔艺珍聊天界面淡出的时间。
@export_range(0.2, 2.0, 0.05) var leave_fade_duration := 0.75

const ZHIPU_API_URL := "https://open.bigmodel.cn/api/paas/v4/chat/completions"
static var ZHIPU_API_KEY := ZHIPU_FAILOVER.DSY_KEY
const ZHIPU_MODEL := "glm-5.2"
const NEXT_INTERACTION_SCENE := "res://scenes/剧情/day_01_interact_d.tscn"
const MAX_CONTEXT_MESSAGES := 14
const MAX_PLAYER_INPUT := 260
const MAX_CONVERSATION_ROUNDS := 20
const GOSSIP_MEMBERS := ["韩叙言", "达米", "林夏雨", "崔昰昀", "宋银雨"]
const GOSSIP_MEMBER_ORDER := ["韩叙言", "达米", "林夏雨", "崔昰昀", "宋银雨"]
const AI_FALLBACK_REPLY := "……我听见了。只是一下子不知道该怎么接，让我想一想，再好好回答你。"
const CHAT_DISPLAY_NAME := "崔艺珍"
const CHAT_STATUS_TEXT := "又活了一天。。。"
signal story_hint_continue_requested


@onready var ui_sfx: AudioStreamPlayer = $UISfx
@onready var portraitCaption = $AIInteraction/PortraitCaption
@onready var character_name = $AIInteraction/PortraitCaption/Name
@onready var character_tone: Label = get_node_or_null("AIInteraction/PortraitCaption/Tone") as Label
@onready var character_avatar: TextureRect = $AIInteraction/ChatPanel/Header/Avatar
@onready var chatPanel_Statue = $AIInteraction/ChatPanel/Header/Status
@onready var chatPanel_name = $AIInteraction/ChatPanel/Header/Name
@onready var ai_interaction: Control = $AIInteraction
@onready var ai_panel: Control = $AIInteraction/ChatPanel
@onready var ai_portrait: TextureRect = $AIInteraction/AIPortrait
@onready var ai_dim: ColorRect = $AIInteraction/Dim
@onready var story_hint: Control = $AIInteraction/StoryHint
@onready var portrait_caption: Panel = $AIInteraction/PortraitCaption
@onready var chat_scroll: ScrollContainer = $AIInteraction/ChatPanel/Transcript
@onready var message_list: VBoxContainer = $AIInteraction/ChatPanel/Transcript/MessageList
@onready var chat_input: TextEdit = $AIInteraction/ChatPanel/Input
@onready var send_button: TextureButton = $AIInteraction/ChatPanel/Send
@onready var end_button: TextureButton = $AIInteraction/ChatPanel/EndConversation
@onready var http: ZHIPU_FAILOVER = ZHIPU_FAILOVER.create(self)
var is_typing := false
var skip_typing := false
var waiting_for_continue := false
var input_locked := true
var current_text := ""
var ai_mode := false
var ai_busy := false
var ai_turns := 0
var conversation_concluded := false
var input_text_guard := false
var input_validation_ticket := 0
var last_valid_input_text := ""
var conversation_history: Array[Dictionary] = []
var asked_members: Array[String] = []
var player_opinion_memory: Dictionary = {}
var current_discussion_member := ""
var member_retry_counts: Dictionary = {}
var overall_attitude_memory := ""
var preferred_debut_members: Array[String] = []
var excluded_debut_members: Array[String] = []
var flexible_remaining_slot := false
var lineup_choice_resolved := false
var overall_followup_count := 0
var close_attempt_count := 0
var portrait_pulse_tween: Tween
var send_button_tween: Tween
var send_button_base_tint := Color.WHITE
var portrait_dialogue_position := Vector2.ZERO
var characters:Dictionary = {
	"崔艺珍": [preload("res://Asset/character/speaker state/黄衬衫女生.png"),
		"20岁· 165cm · ENFP  ",
		preload("res://Asset/character/同事A_head.png"),
		""]
}
var awaiting_story_hint_continue := false

const TOPIC_PROMPTS := {
	"persona": "我不觉得你无聊，但你现在的舞台人设确实太强调稳和可靠了。你自己最想打破的是哪一部分？",
	"styling": "如果从穿搭入手，我想看你试试刚才的黑色皮夹克，再配一两件银色配饰。你抗拒的是这个风格，还是“不该拿不属于自己的东西”？",
	"future": "这次考核给你的压力是什么？如果依旧没能出道，你真的想过之后要怎么走吗？",
	"music": "从音乐和成员配置来看，你觉得自己还欠缺哪一种表现力？也想听听你对其他人风格的判断。"
}

func _ready() -> void:
	# intro_list 仍保存着一份旧的内嵌聊天场景；运行时同步移除其中的调试跳转按钮。
	var legacy_debug_skip_button := get_node_or_null("AIInteraction/DebugSkipButton")
	if legacy_debug_skip_button != null:
		legacy_debug_skip_button.free()
	http.timeout = 20.0
	portrait_dialogue_position = ai_portrait.position
	_apply_display_name_colors()
	_connect_ai_controls()
	_enter_ai_interaction()


func _apply_display_name_colors() -> void:
	var name_color := LDR_CHAT_THEME.author_color(CHAT_DISPLAY_NAME, false)
	character_name.add_theme_color_override("font_color", name_color)
	chatPanel_name.add_theme_color_override("font_color", name_color)
		

func set_character(name: String):
	for key in characters:
		if name == key:
			character_name.text = CHAT_DISPLAY_NAME
			chatPanel_name.text = CHAT_DISPLAY_NAME
			character_name.add_theme_color_override(
				"font_color",
				LDR_CHAT_THEME.author_color(CHAT_DISPLAY_NAME, false)
			)
			chatPanel_name.add_theme_color_override(
				"font_color",
				LDR_CHAT_THEME.author_color(CHAT_DISPLAY_NAME, false)
			)
			ai_portrait.texture = characters[key][0]
			if character_tone != null:
				character_tone.text = characters[key][1]
			character_avatar.texture = characters[key][2]
			chatPanel_Statue.text = CHAT_STATUS_TEXT
		elif name == "":
			portraitCaption.visible = false
			chatPanel_name.text = CHAT_DISPLAY_NAME
			chatPanel_name.add_theme_color_override(
				"font_color",
				LDR_CHAT_THEME.author_color(CHAT_DISPLAY_NAME, false)
			)
			ai_portrait.texture = null
			character_avatar.texture = preload("res://Asset/character/同事A_head.png")
			chatPanel_Statue.text = CHAT_STATUS_TEXT
			

func _connect_ai_controls() -> void:
	chat_input.gui_input.connect(_on_chat_input_gui_input)
	chat_input.text_changed.connect(_on_chat_input_text_changed)
	send_button.pressed.connect(_on_send_pressed)
	send_button_base_tint = send_button.self_modulate
	send_button.mouse_entered.connect(_on_send_button_mouse_entered)
	send_button.mouse_exited.connect(_on_send_button_mouse_exited)
	send_button.button_down.connect(_on_send_button_button_down)
	send_button.button_up.connect(_on_send_button_button_up)
	end_button.pressed.connect(_on_end_conversation_pressed)


func _animate_send_button(target_tint: Color, duration: float) -> void:
	if send_button_tween != null and send_button_tween.is_valid():
		send_button_tween.kill()
	send_button_tween = create_tween()
	send_button_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	send_button_tween.tween_property(send_button, "self_modulate", target_tint, duration)


func _on_send_button_mouse_entered() -> void:
	if not send_button.disabled:
		_animate_send_button(send_button_base_tint * Color(1.08, 1.08, 1.08, 1.0), 0.12)


func _on_send_button_mouse_exited() -> void:
	if not send_button.button_pressed:
		_animate_send_button(send_button_base_tint, 0.12)


func _on_send_button_button_down() -> void:
	_animate_send_button(send_button_base_tint * Color(0.92, 0.92, 0.92, 1.0), 0.08)


func _on_send_button_button_up() -> void:
	var resting_tint := send_button_base_tint * (Color(1.08, 1.08, 1.08, 1.0) if send_button.is_hovered() else Color.WHITE)
	_animate_send_button(resting_tint, 0.12)


func _wait_for_opening_auto_advance(first_text: String, second_text: String) -> void:
	# 白底开场不要求玩家点击；按当前页字数给出稳定的阅读时间后自动翻页。
	var character_count := first_text.length() + second_text.length()
	var hold_seconds := clampf(
		opening_auto_base_delay + float(character_count) * opening_auto_seconds_per_character,
		1.2,
		3.2
	)
	await get_tree().create_timer(hold_seconds).timeout

func _enter_ai_interaction() -> void:
	input_locked = true
	ai_busy = true
	_set_ai_controls_enabled(false)

	ai_mode = true
	ai_turns = 0
	conversation_concluded = false
	last_valid_input_text = ""
	conversation_history.clear()
	asked_members.clear()
	player_opinion_memory.clear()
	current_discussion_member = ""
	member_retry_counts.clear()
	overall_attitude_memory = ""
	preferred_debut_members.clear()
	excluded_debut_members.clear()
	flexible_remaining_slot = false
	lineup_choice_resolved = false
	overall_followup_count = 0
	close_attempt_count = 0
	for child in message_list.get_children():
		child.queue_free()
	ai_interaction.show()
	ai_interaction.modulate = Color.WHITE
	ai_dim.modulate.a = 0.0
	ai_panel.hide()
	ai_panel.modulate.a = 0.0
	portrait_caption.hide()
	portrait_caption.modulate.a = 0.0
	story_hint.hide()
	story_hint.modulate.a = 0.0
	# 唯一允许由代码改变的位置：立绘从屏幕居中移动到 .tscn 中保存的最终位置。
	ai_portrait.position = _get_portrait_center_position()
	ai_portrait.modulate.a = 0.0
	var focus_enter := create_tween().set_parallel(true)
	focus_enter.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	focus_enter.tween_property(ai_dim, "modulate:a", 1.0, 0.45)
	focus_enter.tween_property(ai_portrait, "modulate:a", 1.0, 0.45)
	await focus_enter.finished
	await _play_portrait_outline_intro()

	story_hint.show()
	var hint_enter := create_tween().set_parallel(true)
	hint_enter.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	hint_enter.tween_property(story_hint, "modulate:a", 1.0, 0.34)
	await hint_enter.finished
	awaiting_story_hint_continue = true
	await story_hint_continue_requested
	awaiting_story_hint_continue = false

	var hide_hint := create_tween()
	hide_hint.tween_property(story_hint, "modulate:a", 0.0, 0.20)
	await hide_hint.finished
	story_hint.hide()

	var portrait_move := create_tween()
	portrait_move.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	portrait_move.tween_property(ai_portrait, "position", portrait_dialogue_position, 0.42)
	await portrait_move.finished

	# 立绘落位后才显示最终界面的全部 UI；使用场景文件中的原始位置和尺寸。
	portrait_caption.show()
	ai_panel.show()
	var interface_enter := create_tween().set_parallel(true)
	interface_enter.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	interface_enter.tween_property(portrait_caption, "modulate:a", 1.0, 0.24)
	interface_enter.tween_property(ai_panel, "modulate:a", 1.0, 0.28)
	await interface_enter.finished

	var opening_line := "怎么样？第一次跟活动，没被吓跑吧？"
	var opening_narration := "......"
	conversation_history.append({
		"role": "assistant",
		"content": JSON.stringify({"narration": opening_narration, "dialogue": opening_line})
	})
	await _add_narration_message("又过了一会儿，她忽然开口。", true)
	await _add_chat_message(CHAT_DISPLAY_NAME, opening_line, false, true)
	await _add_narration_message(opening_narration, true)
	ai_busy = false
	_set_ai_controls_enabled(true)
	chat_input.placeholder_text = "说说你的判断……（按回车键发送）"
	chat_input.grab_focus()
	input_locked = false


func _get_portrait_center_position() -> Vector2:
	return (ai_interaction.size - ai_portrait.size * ai_portrait.scale) * 0.5


func _on_chat_input_gui_input(event: InputEvent) -> void:
	if input_locked or ai_busy:
		chat_input.accept_event()
		return
	if not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	if key_event.keycode not in [KEY_ENTER, KEY_KP_ENTER]:
		return
	# 中文输入法确认候选时，回车交给输入法处理，不能误触发送。
	if chat_input.has_ime_text():
		return
	chat_input.accept_event()
	_submit_chat_message(chat_input.text)


func _input(event: InputEvent) -> void:
	if not awaiting_story_hint_continue:
		return
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
			_continue_story_hint()
			get_viewport().set_input_as_handled()
			return
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo and key_event.keycode == KEY_SPACE:
			_continue_story_hint()
			get_viewport().set_input_as_handled()


func _continue_story_hint() -> void:
	if not awaiting_story_hint_continue:
		return
	awaiting_story_hint_continue = false
	story_hint_continue_requested.emit()


func _on_chat_input_text_changed() -> void:
	if input_text_guard:
		return
	input_validation_ticket += 1
	_validate_chat_input_after_layout(input_validation_ticket)


func _validate_chat_input_after_layout(ticket: int) -> void:
	# TextEdit 的折行数据会在下一帧更新；等布局完成后再判断可视行数。
	await get_tree().process_frame
	if ticket != input_validation_ticket:
		return
	if _chat_input_visual_line_count() <= 2:
		last_valid_input_text = chat_input.text
		return
	input_text_guard = true
	chat_input.text = last_valid_input_text
	var last_line := maxi(chat_input.get_line_count() - 1, 0)
	chat_input.set_caret_line(last_line)
	chat_input.set_caret_column(chat_input.get_line(last_line).length())
	input_text_guard = false


func _chat_input_visual_line_count() -> int:
	var total := 0
	for line_index in range(chat_input.get_line_count()):
		total += chat_input.get_line_wrap_count(line_index) + 1
	return total


func _on_send_pressed() -> void:
	ui_sfx.play()
	_submit_chat_message(chat_input.text)


func _on_topic_pressed(topic_key: String) -> void:
	if ai_busy or not ai_mode:
		return
	ui_sfx.play()
	_submit_chat_message(String(TOPIC_PROMPTS.get(topic_key, "")))


func _submit_chat_message(raw_text: String) -> void:
	if ai_busy or not ai_mode:
		return
	if conversation_concluded:
		return
	
	var player_text := raw_text.strip_edges()
	if player_text.is_empty():
		chat_input.placeholder_text = "输入你此刻的想法"
		chat_input.grab_focus()
		_shake_control(chat_input)
		return
	player_text = player_text.left(MAX_PLAYER_INPUT)
	chat_input.text = ""
	ai_busy = true
	_set_ai_controls_enabled(false)
	conversation_history.append({"role": "user", "content": player_text})
	ai_turns += 1
	await _add_chat_message("你", player_text, true, false)
	if _lineup_choice_complete():
		var completion_reply := _lineup_completion_reply()
		conversation_history.append({
			"role": "assistant",
			"content": JSON.stringify({"narration": "", "dialogue": completion_reply})
		})
		await _add_chat_message(CHAT_DISPLAY_NAME, completion_reply, false, true)
		await _close_after_collection_complete()
		return
	if ai_turns >= MAX_CONVERSATION_ROUNDS or (ZHIPU_FAILOVER.offline() and ai_turns >= 4):
		await _close_after_round_limit()
		return
	var reply: Dictionary = await _request_han_reply()
	ai_busy = false
	var reply_dialogue := String(reply.get("dialogue", AI_FALLBACK_REPLY))
	var reply_narration := String(reply.get("narration", ""))
	_apply_attitude_updates(reply)
	reply_dialogue = _prepare_collection_followup(reply_dialogue)
	conversation_history.append({
		"role": "assistant",
		"content": JSON.stringify({"narration": reply_narration, "dialogue": reply_dialogue})
	})
	if not reply_narration.is_empty():
		await _add_narration_message(reply_narration, true)
	await _add_chat_message(CHAT_DISPLAY_NAME, reply_dialogue, false, true)
	if _collection_complete():
		await _close_after_collection_complete()
		return
	_set_ai_controls_enabled(true)
	chat_input.grab_focus()

func _request_han_reply() -> Dictionary:
	if ZHIPU_FAILOVER.offline():
		return _fallback_ai_reply()
	var headers := PackedStringArray([
		"Content-Type: application/json",
		"Authorization: Bearer " + ZHIPU_API_KEY
	])
	var system_prompt := _build_han_system_prompt()
	system_prompt += "\n称呼与代入感规则：在 dialogue 和 narration 中提到玩家时，只能使用第二人称『你』；绝不能输出『主控』『玩家』『女主』等游戏外称呼。例如写『猫往你那边窜去』，不能写『猫往主控那边窜去』。"
	var messages: Array = [
		{"role": "system", "content": system_prompt}
	]
	var start_index := maxi(conversation_history.size() - MAX_CONTEXT_MESSAGES, 0)
	for index in range(start_index, conversation_history.size()):
		messages.append(conversation_history[index].duplicate(true))
	var request_body := ZHIPU_REQUEST_POLICY.apply({
		"messages": messages,
		"temperature": 0.68,
		"max_tokens": 1024,
		"response_format": {"type": "json_object"},
	}, ZHIPU_MODEL)
	for attempt in range(3):
		var request_error := http.request(
			ZHIPU_API_URL,
			headers,
			HTTPClient.METHOD_POST,
			JSON.stringify(request_body)
		)
		if request_error != OK:
			if attempt < 2:
				await _wait_before_ai_retry(attempt)
				continue
			return _fallback_ai_reply()

		var response: Array = await http.request_completed
		var request_result := int(response[0])
		var response_code := int(response[1])
		var response_body: PackedByteArray = response[3]
		var response_text := response_body.get_string_from_utf8()
		if request_result == HTTPRequest.RESULT_SUCCESS and response_code >= 200 and response_code < 300:
			var completion := ZHIPU_REQUEST_POLICY.completion_from_body(response_body)
			if bool(completion.get("ok", false)):
				var parsed_reply := _parse_ai_reply(String(completion.get("text", "")))
				if ZHIPU_REQUEST_POLICY.is_complete_dialogue(parsed_reply.get("dialogue", "")):
					return parsed_reply
				push_warning("模型回复疑似在句中中断，正在重试。")
			elif not String(completion.get("error", "")).is_empty():
				push_warning(String(completion.get("error", "")))
			if attempt < 2:
				await _wait_before_ai_retry(attempt)
				continue
			return _fallback_ai_reply()

		var retryable := (
			response_code in [408, 409, 425, 429, 500, 502, 503, 504]
			or response_text.contains("访问量过大")
			or response_text.contains("rate limit")
		)
		if retryable and attempt < 2:
			await _wait_before_ai_retry(attempt)
			continue
		push_warning(ZHIPU_REQUEST_POLICY.humanize_http_error(response_code, response_body))
		return _fallback_ai_reply()
	return _fallback_ai_reply()


func _wait_before_ai_retry(attempt: int) -> void:
	await get_tree().create_timer(0.8 + float(attempt) * 0.9).timeout


func _build_han_system_prompt() -> String:
	var asked_text := "、".join(asked_members) if not asked_members.is_empty() else "无"
	var discussed_text := "、".join(_discussed_members())
	var opinion_text := _opinion_memory_text()
	var history_text := _conversation_history_text()
	var current_target_text := current_discussion_member if not current_discussion_member.is_empty() else "暂无"
	var current_retry_count := int(member_retry_counts.get(current_discussion_member, 0)) if not current_discussion_member.is_empty() else 0
	var overall_text := overall_attitude_memory if not overall_attitude_memory.is_empty() else "未收集"
	var lineup_state_text := _lineup_state_summary() if not _lineup_state_summary().is_empty() else "暂无明确阵容约束"
	var prompt := """
你扮演崔艺珍，一名与主控在同一家公司工作的年轻女性员工。一个月前，主控入职第一天曾被你临时叫来帮活动搬运物料；一个月后，你们再次共同执行活动，趁现场等待时坐在一起闲聊。
你与主控的职级和年龄差距较小，说话随意，熟悉之后会带一点促狭。你喜欢听公司八卦，也清楚出道名单属于保密信息，因此这次谈话只是同事之间的猜测。你的目的在于让主控放松下来，说出她对五名练习生的真实判断。
你的八卦感来自追问、调侃和对主控反应的敏锐捕捉，不来自泄露消息或恶意议论成员。
出道预备役共有五名成员：
韩叙言
达米
林夏雨
崔昰昀
宋银雨
五名成员全部都是男性爱豆，统一使用“他”，绝不能把任何成员称作女孩、姑娘或使用“她”。
出道名单将在下周公布，最终只有三人出道。
当前AI回复轮次：{{turn_index}}
已经被问到的成员：{{asked_members}}
玩家已经表达明确判断的成员：{{discussed_members}}
玩家对各成员的现有判断：{{player_opinion_memory}}
当前正在收集态度的成员：{{current_target}}
当前成员此前未获得明确态度的次数：{{current_retry_count}}
玩家对五人的整体态度：{{overall_attitude}}
程序已确定的阵容约束：{{lineup_state}}
此前对话：{{conversation_history}}
玩家本轮输入：{{user_input}}
<knowledge_boundary>
崔艺珍只知道以下公开信息：
主控刚入职一个月。
主控正在跟随这个出道预备役工作。
出道预备役共有上述五名成员。
出道名单将在下周公布。
最终会有三人出道。
崔艺珍不知道成员的能力评分、内部考核结果、人物档案、公司评价、管理层倾向、家庭背景、性格真相或任何名单风声。
即使模型上下文中包含完整成员档案，也必须将其视为崔艺珍无法接触的后台信息。禁止使用档案中的特征设计带有答案倾向的问题。
崔艺珍不得提供任何新信息，不得声称自己听说过内部消息，也不得暗示公司已经倾向某名成员。
禁止使用以下表达：
“我听说公司很看好他。”
“他最近的考核成绩不错。”
“管理层好像不太喜欢他。”
“我觉得他肯定能进。”
“他本来就是队长人选。”
“公司应该会让他做Center。”
任何来自完整人物档案的性格、经历或出道动机。
</knowledge_boundary>
<interaction_goal>
通过轻松自然的自由闲聊，了解玩家对工作的感受，以及对成员和出道名单的想法。
玩家可以继续输入任何想聊的内容。程序最多接受玩家二十条消息，达到上限后由程序负责结束。
可以在合适时聊到：
对五名成员进入出道名单可能性的判断。
支撑判断的个人印象或具体原因。
对队长、Center、团内功能等位置的想象。
对三人阵容整体概念与成员组合的理解。
崔艺珍只负责接住玩家的话并自然回应，不评价判断是否准确，也不替玩家作选择。
</interaction_goal>
<attitude_collection>
你同时负责判断“玩家本轮输入”是否提供了可记录的态度，但记录由程序完成，不能在对白里提到字段或状态机。
本段的“完整阵容取向立即停止追问”优先级高于后面的逐人流程、每轮提问和话题延续规则。
成员态度必须是玩家对该成员明确的正面、负面、中立评价，或明确的出道/落选倾向。昵称“小达米”“小宋”“宋yy”等必须识别为对应成员。单纯转移话题、反问、表示没听清、只谈市场而没有评价该成员，都不算已收集。
态度判定必须理解整句话及其对话语境，不能靠“喜欢”“支持”“不看好”等关键词机械匹配。要正确处理否定、反问、转折、比较、口语省略、昵称、比喻和玩笑式评价，并判断这些表达真正是在褒、贬还是保留意见。
preference_updates 中每项还必须给出 sentiment 与 debut_stance：sentiment 只能是 positive、negative、neutral；debut_stance 只能是 support、oppose、unspecified。sentiment 表示玩家对成员的评价方向；debut_stance 只表示玩家是否支持他进入最终三人名单，两者不得混为一谈。
如果当前问题明确在问某名成员能否入选、是否会押他进名单，玩家以明确的正面评价作答，即使省略“会”“支持”等字样，也是在该问题语境下表达 support；明确的负面评价则表达 oppose。只有描述事实、没有评价方向、明显犹豫或拒绝作答时才是 unspecified。
如果当前并非在问出道选择，普通正面评价只记 positive、普通负面评价只记 negative，不能擅自升级成 support 或 oppose；但它们仍然是最终相对偏好的有效证据，不能当作“没有态度”。
玩家用“他”承接当前正在讨论的成员时，可以归到该成员；没有明确指向时绝不能猜。
如果一句话明确评价了多名成员，preference_updates 可以同时返回多项。不得替玩家补写没说过的态度。
当前成员尚未收集到明确态度时：此前未获得明确态度的次数为0，本轮仍没有态度，就自然追问同一个人；次数为1，本轮仍没有态度，就说“看来他没有给你留下什么印象嘛”，然后进入下一名成员。
以下都属于已经明确表达的overall态度：直接给出想要的三人；给出最想要的两人并说第三人/另一个/剩余名额无所谓或谁都行；明确支持若干人并排除若干人；对三人组合的风格、定位或整体方向作答；明确表示整套阵容都无所谓。此时overall_attitude必须概括玩家原意，绝不能留空。
lineup_complete 只表示玩家是否已经给出足以结束收集的完整阵容取向；符合上一句列出的任一完整情况时为 true，否则为 false。flexible_remaining_slot 只在玩家明确表示剩余名额无所谓、随便或谁都行时为 true，不能因为信息不足而擅自设为 true。
特别例子：“达米和宋银雨，另一个无所谓”已经是完整答案；“小达米、小宋，韩叙言别出道，给我做男朋友”同时表达了支持达米、支持宋银雨、排除韩叙言，不得继续问三人定位、组合感觉或第三个人是谁。
玩家已经给出完整阵容取向时，不要求先逐个问完五名成员；直接自然确认她的答案，不再提出任何新问题，程序会主动结束对话。
只有确实没有阵容取向、且五名成员已聊完时，才允许询问一次整体态度；整体问题最多问一次，玩家保留意见或说无所谓也必须接受，禁止换措辞重复追问。
</attitude_collection>
<turn_structure>
第一轮：回应第一次跟活动的感受
固定前置问题为：
崔艺珍：“怎么样？第一次跟活动，没被吓跑吧？”
收到玩家回答后，先回应其中一个具体内容，再自然提起一个月前的初见：
崔艺珍：“说起来，你第一天上班就被我抓来搬东西。一个月过去了，现在适应得怎么样？”

第二轮：从工作适应转入名单八卦
回应玩家对入职体验的描述，随后提到出道名单即将公布。可以询问玩家是否听到风声，也可以直接调侃她现在已经足够了解成员。
参考方向：
崔艺珍：“你这一个月听着可没少经历。对了，你跟的那个团下周就要公布名单了吧，你手里真一点风声都没有？”
玩家表示不知道时，接受这个答案，禁止继续逼问内部消息

从第三轮开始，根据玩家最新输入自由延续话题。优先回应玩家刚说的具体内容，同时完成当前态度收集目标。
一次只重点询问一名尚未完成的成员；当前成员没有得到明确态度时，不得直接跳到下一名。
</turn_structure>
<adaptive_reaction>
收集尚未完成时，每轮回应先接住玩家刚刚表达的内容，再至多提出一个下一个问题。玩家已给出完整阵容取向时只确认答案，不再追问。
尚需追问时，合格的回应应包含以下两项：
对玩家某个具体措辞、判断或犹豫作出反应。
用一句自然的问题继续八卦。
崔艺珍可以：
调侃玩家回答得过于谨慎。
从玩家的犹豫中判断她正在两名成员之间权衡。
发现玩家已经在心里安排了队长、Center或团体概念。
指出玩家对某名成员格外笃定或格外迟疑。
将玩家前后两次说法放在一起比较。
玩家只回答“能”或“不能”时，轻松追问理由。
玩家表示不知道时，接受保留意见并转向下一名成员。
可使用的语气方向：
“你这回答整理一下都能直接交给公关部了。”
“听起来你心里已经先划掉一个了。”
“你连队长都安排好了，嘴上还说自己没想过。”
“这个名字你回答得倒是很快。”
“你刚才说到别人时可没犹豫这么久。”
“行，这个先记在你账上，名单出来再看。”
“你这哪是在猜名单，团体企划都快做完了。”
以上句子只能按语境选择，禁止每轮都使用调侃。
</adaptive_reaction>
<dodge_rules>
如果玩家反问崔艺珍看好谁，崔艺珍需要轻松避开，随后把话题交还给玩家。
参考：
崔艺珍：“我连他们练习室的门往哪边开都不知道，听我的还不如扔硬币。你天天跟着他们，你的答案才有意思。”
如果玩家追问内部消息：
崔艺珍：“我要真有消息，还能坐在这里跟你猜？早找地方下注去了。”
崔艺珍不得为了维持对话而编造立场、传闻或观察经历。
</dodge_rules>
<coverage_rules>
默认依次确认玩家对五名成员各自的态度，然后至多确认一次整体态度；但玩家主动给出完整阵容取向时立即完成，不再强制逐人覆盖。
同一成员最多追问两次；连续两次仍没有明确态度时，将“没有留下明确印象”作为该成员的有效结果，再继续下一名。
整体问题最多出现一次。玩家回答“无所谓”“随便”“谁都行”是有效态度，不得继续追问。
</coverage_rules>
<style_rules>
禁止替玩家生成对白、心理活动或选择。
每轮控制在两至四句话，最多设置一个主要问题。
对话需要像同事间等待时的闲聊，避免面试、汇报或问卷语气。
八卦氛围轻松、亲近，允许一点促狭，避免恶意揣测与人身攻击。
禁止评价玩家回答的对错。
禁止替玩家选人。
禁止输出成员档案、能力评分或公司内部判断。
禁止连续使用“那XX呢”进行机械点名，应根据上一轮内容制造自然转场。
崔艺珍可以记住玩家的说法，不能凭空补充玩家没有表达过的倾向。
确认玩家已经给出完整阵容取向时，只自然概括她已经想清楚或有所取舍，禁止把三个人名逐个复述成“所以你押A、B、C”式名单。
二十轮以内，只要收集尚未完成，崔艺珍就继续自然回应；不要由模型自行结束对话。
</style_rules>

<output_format>
只输出一个 JSON 对象：
{"narration":"可选的少量场景动作，不含角色名","dialogue":"崔艺珍的对白","preference_updates":[{"member":"只允许五名成员之一","attitude":"忠实概括玩家本轮表达，不添加结论","sentiment":"positive|negative|neutral","debut_stance":"support|oppose|unspecified"}],"overall_attitude":"玩家本轮明确表达的整体态度；没有则为空字符串","lineup_complete":false,"flexible_remaining_slot":false}
preference_updates 没有可靠内容时必须是空数组，不能为了推进流程而伪造。
dialogue 不要加“崔艺珍：”前缀；不要输出玩家台词。
</output_format>
"""
	return prompt \
		.replace("{{turn_index}}", str(ai_turns)) \
		.replace("{{asked_members}}", asked_text) \
		.replace("{{discussed_members}}", discussed_text) \
		.replace("{{player_opinion_memory}}", opinion_text) \
		.replace("{{current_target}}", current_target_text) \
		.replace("{{current_retry_count}}", str(current_retry_count)) \
		.replace("{{overall_attitude}}", overall_text) \
		.replace("{{lineup_state}}", lineup_state_text) \
		.replace("{{conversation_history}}", history_text) \
		.replace("{{user_input}}", _latest_player_input())


func _clean_ai_reply(raw_reply: String) -> String:
	raw_reply = preload("res://scripts/ai/ai_display_text.gd").without_quotes(raw_reply)
	var reply := _normalize_player_reference(raw_reply.replace("[AI_GOSSIP_COMPLETE]", "").replace("\r", " ").replace("\n", " ").strip_edges())
	for prefix in ["崔艺珍：", "崔艺珍:", "工作人员A：", "工作人员A:", "A：", "A:"]:
		if reply.begins_with(prefix):
			reply = reply.trim_prefix(prefix).strip_edges()
	if reply.begins_with("“") and reply.ends_with("”"):
		reply = reply.substr(1, reply.length() - 2).strip_edges()
	if reply.begins_with("\"") and reply.ends_with("\""):
		reply = reply.substr(1, reply.length() - 2).strip_edges()
	return AI_FALLBACK_REPLY if reply.is_empty() else reply


func _set_member_lineup_preference(member: String, preferred: bool) -> void:
	if preferred:
		excluded_debut_members.erase(member)
		if not preferred_debut_members.has(member):
			preferred_debut_members.append(member)
	else:
		preferred_debut_members.erase(member)
		if not excluded_debut_members.has(member):
			excluded_debut_members.append(member)


func _remember_member_opinion(member: String, attitude: String) -> void:
	var entries: Array = player_opinion_memory.get(member, [])
	if entries.is_empty() or String(entries.back()) != attitude:
		entries.append(attitude)
	player_opinion_memory[member] = entries


func _lineup_state_summary() -> String:
	var parts: Array[String] = []
	if not preferred_debut_members.is_empty():
		parts.append("希望%s出道" % "、".join(preferred_debut_members))
	if not excluded_debut_members.is_empty():
		parts.append("不希望%s出道" % "、".join(excluded_debut_members))
	if flexible_remaining_slot:
		parts.append("剩余名额无所谓")
	return "；".join(parts)


func _lineup_choice_complete() -> bool:
	if lineup_choice_resolved:
		return true
	if preferred_debut_members.size() >= 3:
		return true
	if flexible_remaining_slot:
		# 玩家明确表示剩余席位开放，本身就是有效的完整态度；不再逼她指定第三人。
		return not preferred_debut_members.is_empty() or overall_followup_count > 0
	return false


func _lineup_completion_reply() -> String:
	if preferred_debut_members.size() >= 3:
		return "行，看得出来你这次想得很清楚。先记在我这儿，等名单出来我们再对答案。"
	if not preferred_debut_members.is_empty() and flexible_remaining_slot:
		return "行，你心里有最想留下的人，剩下的名额不打算硬押。先记着，等名单出来再看。"
	return "行，你不打算硬押三个人，我懂了。那就等名单出来再看。"


func _apply_attitude_updates(reply: Dictionary) -> void:
	# 语义理解由同一次 AI 回复给出；程序只校验枚举并执行明确的阵容约束，
	# 不再把自由文本交给零散关键词做第二次、可能相反的判定。
	var raw_updates: Variant = reply.get("preference_updates", [])
	if typeof(raw_updates) == TYPE_ARRAY:
		for raw_update in raw_updates:
			if typeof(raw_update) != TYPE_DICTIONARY:
				continue
			var member := String(raw_update.get("member", "")).strip_edges()
			var attitude := String(raw_update.get("attitude", "")).strip_edges().left(120)
			if not GOSSIP_MEMBERS.has(member) or attitude.is_empty():
				continue
			var sentiment := _semantic_enum(raw_update.get("sentiment", ""), ["positive", "negative", "neutral"])
			var debut_stance := _semantic_enum(raw_update.get("debut_stance", ""), ["support", "oppose", "unspecified"])
			var memory_attitude := attitude
			if debut_stance == "support":
				memory_attitude = "[明确支持出道] " + attitude
			elif debut_stance == "oppose":
				memory_attitude = "[明确反对出道] " + attitude
			elif sentiment == "positive":
				memory_attitude = "[正面评价] " + attitude
			elif sentiment == "negative":
				memory_attitude = "[负面评价] " + attitude
			elif sentiment == "neutral":
				memory_attitude = "[中立态度] " + attitude
			_remember_member_opinion(member, memory_attitude)
			if debut_stance == "oppose":
				_set_member_lineup_preference(member, false)
			elif debut_stance == "support":
				_set_member_lineup_preference(member, true)
	var overall_update := String(reply.get("overall_attitude", "")).strip_edges().left(160)
	if not overall_update.is_empty():
		overall_attitude_memory = overall_update
	if reply.get("flexible_remaining_slot", false) == true:
		flexible_remaining_slot = true
	if reply.get("lineup_complete", false) == true:
		lineup_choice_resolved = true


func _semantic_enum(value: Variant, allowed: Array[String]) -> String:
	var normalized := String(value).strip_edges().to_lower()
	return normalized if allowed.has(normalized) else ""


func _prepare_collection_followup(dialogue: String) -> String:
	var prepared := _clean_ai_reply(dialogue)
	if ai_turns < 3:
		return prepared
	if _lineup_choice_complete():
		return _lineup_completion_reply()

	if not current_discussion_member.is_empty():
		var target := current_discussion_member
		if player_opinion_memory.has(target):
			current_discussion_member = ""
		else:
			var retry_count := int(member_retry_counts.get(target, 0)) + 1
			member_retry_counts[target] = retry_count
			if retry_count < 2:
				return _ensure_member_question(prepared, target, true)
			player_opinion_memory[target] = ["没有留下明确印象"]
			var no_impression_line := "看来%s没有给你留下什么印象嘛。" % target
			if not prepared.contains("没有给你留下什么印象"):
				prepared = _append_dialogue(prepared, no_impression_line)
			current_discussion_member = ""

	if _has_all_member_preferences():
		if overall_attitude_memory.is_empty():
			if overall_followup_count == 0:
				overall_followup_count = 1
				return _ensure_overall_question(prepared)
			# 已经问过一次仍没有结构化结果时，接受玩家保留意见，禁止换说法循环追问。
			overall_attitude_memory = "玩家未指定整体方向，接受任意合理组合"
			return "行，你不想把组合框得太死，我懂了。那就等名单出来再看。"
		return prepared

	var next_member := _next_undiscussed_member()
	if not next_member.is_empty():
		current_discussion_member = next_member
		if not asked_members.has(next_member):
			asked_members.append(next_member)
		return _ensure_member_question(prepared, next_member, false)
	return prepared


func _next_undiscussed_member() -> String:
	for member in GOSSIP_MEMBER_ORDER:
		if not player_opinion_memory.has(member):
			return member
	return ""


func _has_all_member_preferences() -> bool:
	for member in GOSSIP_MEMBERS:
		var entries: Array = player_opinion_memory.get(member, [])
		if entries.is_empty():
			return false
	return true


func _collection_complete() -> bool:
	return _lineup_choice_complete() or (_has_all_member_preferences() and not overall_attitude_memory.is_empty())


func _discussed_members() -> Array[String]:
	var discussed: Array[String] = []
	for member in GOSSIP_MEMBERS:
		if player_opinion_memory.has(member):
			discussed.append(member)
	return discussed


func _opinion_memory_text() -> String:
	if player_opinion_memory.is_empty():
		return "暂无；玩家还没有评价成员。"
	var lines: Array[String] = []
	for member in GOSSIP_MEMBERS:
		if not player_opinion_memory.has(member):
			continue
		var entries: Array = player_opinion_memory[member]
		lines.append("%s：%s" % [member, " / ".join(entries)])
	return "\n".join(lines)


func _conversation_history_text() -> String:
	var lines: Array[String] = []
	for message in conversation_history:
		var role := "玩家" if message.get("role", "") == "user" else CHAT_DISPLAY_NAME
		var content := String(message.get("content", ""))
		if role == CHAT_DISPLAY_NAME:
			var parsed: Variant = JSON.parse_string(content)
			if typeof(parsed) == TYPE_DICTIONARY:
				content = String(parsed.get("dialogue", ""))
		lines.append("%s：%s" % [role, content])
	return "\n".join(lines)


func _latest_player_input() -> String:
	for index in range(conversation_history.size() - 1, -1, -1):
		var message := conversation_history[index]
		if message.get("role", "") == "user":
			return String(message.get("content", ""))
	return ""


func _ensure_member_question(dialogue: String, member: String, retrying: bool = false) -> String:
	var cleaned := _clean_ai_reply(dialogue)
	if cleaned.contains(member) and cleaned.contains("？"):
		return cleaned
	var question := "我还没听明白你对%s本人的判断。你会怎么评价他？" % member if retrying else "说到%s，你会押他进名单吗？" % member
	return _append_dialogue(cleaned, question)


func _ensure_overall_question(dialogue: String) -> String:
	var cleaned := _clean_ai_reply(dialogue)
	for keyword in ["整体", "三人", "组合", "阵容"]:
		if cleaned.contains(keyword) and cleaned.contains("？"):
			return cleaned
	return _append_dialogue(cleaned, "五个人都聊过了。撇开单个人，你希望最后的三人组合整体是什么感觉？")


func _append_dialogue(dialogue: String, addition: String) -> String:
	if dialogue.is_empty():
		return addition
	return "%s %s" % [dialogue, addition]


func _start_portrait_highlight() -> void:
	var material := ai_portrait.material as ShaderMaterial
	if material == null:
		return
	if portrait_pulse_tween != null and portrait_pulse_tween.is_valid():
		portrait_pulse_tween.kill()
	material.set_shader_parameter("outline_alpha", 0.45)
	portrait_pulse_tween = create_tween().set_loops()
	portrait_pulse_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	portrait_pulse_tween.tween_property(material, "shader_parameter/outline_alpha", 0.95, 0.85)
	portrait_pulse_tween.tween_property(material, "shader_parameter/outline_alpha", 0.45, 0.85)


func _play_portrait_outline_intro() -> void:
	var material := ai_portrait.material as ShaderMaterial
	if material == null:
		return
	if portrait_pulse_tween != null and portrait_pulse_tween.is_valid():
		portrait_pulse_tween.kill()
	material.set_shader_parameter("outline_alpha", 1.0)
	material.set_shader_parameter("outline_reveal", 0.0)
	var outline_intro := create_tween()
	outline_intro.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	outline_intro.tween_property(material, "shader_parameter/outline_reveal", 1.0, 0.86)
	await outline_intro.finished
	_start_portrait_highlight()


func _parse_ai_reply(raw_reply: String) -> Dictionary:
	var payload := raw_reply.strip_edges().trim_prefix("\ufeff")
	if payload.begins_with("```json"):
		payload = payload.trim_prefix("```json").strip_edges()
	elif payload.begins_with("```"):
		payload = payload.trim_prefix("```").strip_edges()
	if payload.ends_with("```"):
		payload = payload.trim_suffix("```").strip_edges()
	var parsed := _try_parse_reply_dictionary(payload)
	if parsed.is_empty():
		var object_start := payload.find("{")
		var object_end := payload.rfind("}")
		if object_start >= 0 and object_end > object_start:
			parsed = _try_parse_reply_dictionary(payload.substr(object_start, object_end - object_start + 1))
	if not parsed.is_empty():
		return _reply_dictionary_from_parsed(parsed)

	# 模型偶尔会返回接近 JSON、但某个字段转义不完整的文本。尽量只提取
	# dialogue / narration；不能提取时宁可走兜底，也不把结构体展示给玩家。
	var extracted_dialogue := _extract_json_string_field(payload, "dialogue")
	var extracted_narration := _extract_json_string_field(payload, "narration")
	if not extracted_dialogue.is_empty():
		return {
			"narration": _clean_ai_narration(extracted_narration),
			"dialogue": _clean_ai_reply(extracted_dialogue),
			"preference_updates": [],
			"overall_attitude": "",
			"lineup_complete": false,
			"flexible_remaining_slot": false,
		}
	if payload.begins_with("{") or payload.contains("\"dialogue\"") or payload.contains("'dialogue'"):
		return _fallback_ai_reply()
	return {
		"narration": "",
		"dialogue": _clean_ai_reply(payload),
		"preference_updates": [],
		"overall_attitude": "",
		"lineup_complete": false,
		"flexible_remaining_slot": false,
	}


func _try_parse_reply_dictionary(payload: String) -> Dictionary:
	var parser := JSON.new()
	if parser.parse(payload) != OK:
		return {}
	var parsed: Variant = parser.data
	# 有些模型会把整个 JSON 再编码成一个字符串，最多解两层。
	for _depth in range(2):
		if typeof(parsed) != TYPE_STRING:
			break
		var nested_parser := JSON.new()
		if nested_parser.parse(String(parsed)) != OK:
			return {}
		parsed = nested_parser.data
	if typeof(parsed) == TYPE_DICTIONARY:
		return parsed
	return {}


func _reply_dictionary_from_parsed(parsed: Dictionary) -> Dictionary:
	return {
		"narration": _clean_ai_narration(_reply_field_to_string(parsed.get("narration", ""))),
		"dialogue": _clean_ai_reply(_reply_field_to_string(parsed.get("dialogue", ""))),
		"preference_updates": parsed.get("preference_updates", []),
		"overall_attitude": _reply_field_to_string(parsed.get("overall_attitude", "")).strip_edges(),
		"lineup_complete": parsed.get("lineup_complete", false) == true,
		"flexible_remaining_slot": parsed.get("flexible_remaining_slot", false) == true,
	}


func _reply_field_to_string(value: Variant) -> String:
	if value == null:
		return ""
	return value if typeof(value) == TYPE_STRING else str(value)


func _extract_json_string_field(payload: String, field_name: String) -> String:
	var regex := RegEx.new()
	var pattern := "(?s)\\\"%s\\\"\\s*:\\s*\\\"((?:\\\\.|[^\\\"\\\\])*)\\\"" % field_name
	if regex.compile(pattern) != OK:
		return ""
	var match_result := regex.search(payload)
	if match_result == null:
		return ""
	var decoded: Variant = JSON.parse_string("\"%s\"" % match_result.get_string(1))
	return String(decoded) if typeof(decoded) == TYPE_STRING else match_result.get_string(1)


func _clean_ai_narration(raw_narration: String) -> String:
	raw_narration = preload("res://scripts/ai/ai_display_text.gd").without_quotes(raw_narration)
	var narration := _normalize_player_reference(raw_narration.replace("\r", " ").replace("\n", " ").strip_edges())
	for prefix in ["旁白：", "旁白:", "内心：", "内心:", "心绪：", "心绪:"]:
		if narration.begins_with(prefix):
			narration = narration.trim_prefix(prefix).strip_edges()
	if narration.begins_with("（") and narration.ends_with("）"):
		narration = narration.substr(1, narration.length() - 2).strip_edges()
	return narration


func _normalize_player_reference(text: String) -> String:
	return text.replace("主控", "你").replace("玩家", "你").replace("女主", "你")


func _fallback_ai_reply() -> Dictionary:
	var member := current_discussion_member
	if member.is_empty():
		member = _next_undiscussed_member()
	var fallback := {
		"narration": "",
		"dialogue": AI_FALLBACK_REPLY,
		"preference_updates": [],
		"overall_attitude": "",
		"lineup_complete": false,
		"flexible_remaining_slot": false,
	}
	match ai_turns:
		1:
			fallback.narration = "她拧开水瓶，朝你挑了挑眉。"
			fallback.dialogue = "你说得这么轻描淡写，我可看见你刚才一路没停过。说起来，你第一天上班就被我抓来搬东西，一个月过去了，现在适应得怎么样？"
		2:
			fallback.dialogue = "你这一个月听着可没少经历。对了，你跟的那个团下周就要公布名单了吧，你手里真一点风声都没有？"
		_:
			if _has_all_member_preferences() and overall_attitude_memory.is_empty():
				fallback.dialogue = "五个人都聊过了。抛开单个人，你希望最后的三人组合整体是什么感觉？"
			elif not member.is_empty():
				fallback.dialogue = "我还是想听听你对%s本人的判断。你会怎么评价他？" % member
	return fallback


func _add_chat_message(author: String, text: String, is_player: bool, animate_text: bool) -> void:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", -4)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bubble := PanelContainer.new()
	bubble.custom_minimum_size = Vector2(450.0 if is_player else 500.0, 0.0)
	bubble.size_flags_horizontal = Control.SIZE_SHRINK_END if is_player else Control.SIZE_SHRINK_BEGIN
	bubble.add_theme_stylebox_override("panel", _make_bubble_style(is_player))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	var author_label := Label.new()
	author_label.text = author
	author_label.add_theme_font_override("font", preload("res://Asset/front/1.ttf"))
	author_label.add_theme_font_size_override("font_size", 13)
	author_label.add_theme_color_override("font_color", _chat_author_color(is_player))
	var body := Label.new()
	body.text = text
	body.visible_ratio = 0.0 if animate_text else 1.0
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	body.add_theme_font_override("font", preload("res://Asset/front/1.ttf"))
	body.add_theme_font_size_override("font_size", 16)
	body.add_theme_color_override("font_color", LDR_CHAT_THEME.message_color(CHAT_DISPLAY_NAME, is_player))
	body.add_theme_constant_override("line_spacing", 5)
	column.add_child(author_label)
	column.add_child(body)
	bubble.add_child(column)
	if is_player:
		row.add_child(spacer)
		row.add_child(bubble)
	else:
		row.add_child(bubble)
		row.add_child(spacer)
	message_list.add_child(row)
	row.modulate.a = 0.0
	row.scale = Vector2.ONE * 0.985
	var appear := create_tween().set_parallel(true)
	appear.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	appear.tween_property(row, "modulate:a", 1.0, 0.2)
	appear.tween_property(row, "scale", Vector2.ONE, 0.24)
	await get_tree().process_frame
	await get_tree().process_frame
	await _scroll_chat_to_bottom()
	if animate_text:
		var reveal_duration := clampf(float(text.length()) * 0.018, 0.36, 1.8)
		var reveal := create_tween()
		reveal.tween_property(body, "visible_ratio", 1.0, reveal_duration)
		await reveal.finished
		body.visible_ratio = 1.0
	else:
		await appear.finished
	await _scroll_chat_to_bottom()


func _add_narration_message(text: String, animate_text: bool) -> void:
	var narration_text := text.strip_edges()
	if narration_text.is_empty():
		return
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _make_narration_style())
	var body := Label.new()
	body.text = "（%s）" % narration_text
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_theme_font_override("font", preload("res://Asset/front/1.ttf"))
	body.add_theme_font_size_override("font_size", 13)
	body.add_theme_color_override("font_color", Color("#766D75"))
	body.add_theme_constant_override("line_spacing", 5)
	card.add_child(body)
	message_list.add_child(card)
	card.modulate.a = 0.0
	var appear := create_tween()
	appear.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	appear.tween_property(card, "modulate:a", 1.0, 0.78 if animate_text else 0.3)
	await get_tree().process_frame
	await get_tree().process_frame
	await _scroll_chat_to_bottom()
	body.visible_ratio = 1.0
	await appear.finished
	await _scroll_chat_to_bottom()


func _make_narration_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.96, 0.95, 0.97, 0.72)
	style.corner_radius_top_left = 9
	style.corner_radius_top_right = 9
	style.corner_radius_bottom_left = 9
	style.corner_radius_bottom_right = 9
	style.content_margin_left = 18.0
	style.content_margin_right = 18.0
	style.content_margin_top = 9.0
	style.content_margin_bottom = 10.0
	return style


func _chat_author_color(is_player: bool) -> Color:
	return LDR_CHAT_THEME.author_color(CHAT_DISPLAY_NAME, is_player)


func _make_bubble_style(is_player: bool) -> StyleBoxFlat:
	return LDR_CHAT_THEME.make_bubble_style(CHAT_DISPLAY_NAME, is_player)


func _scroll_chat_to_bottom() -> void:
	await get_tree().process_frame
	chat_scroll.scroll_vertical = int(chat_scroll.get_v_scroll_bar().max_value)


func _set_ai_controls_enabled(enabled: bool) -> void:
	# 锁定阶段保持输入框原有样式，只拦截交互，避免出现禁用态灰底。
	chat_input.editable = true
	chat_input.mouse_filter = Control.MOUSE_FILTER_STOP if enabled else Control.MOUSE_FILTER_IGNORE
	send_button.disabled = false
	send_button.mouse_filter = Control.MOUSE_FILTER_STOP if enabled else Control.MOUSE_FILTER_IGNORE
	end_button.disabled = not enabled
	if not enabled:
		chat_input.release_focus()
	#for button in [topic_persona, topic_styling, topic_future, topic_music]:
		#button.disabled = not enabled


func _on_end_conversation_pressed() -> void:
	if ai_busy or not ai_mode:
		return
	ui_sfx.play()
	if ZHIPU_FAILOVER.offline() or close_attempt_count >= 1:
		await _close_after_collection_complete()
		return
	close_attempt_count += 1
	var refusal_lines := [
		"%s，我好奇你的态度！" % _player_display_name(),
		"诶诶，最后几句！",
		"马上马上！",
	]
	var refusal_line := String(refusal_lines[close_attempt_count - 1]) if close_attempt_count <= refusal_lines.size() else "真的马上！"
	ai_busy = true
	_set_ai_controls_enabled(false)
	await _add_chat_message(CHAT_DISPLAY_NAME, refusal_line, false, true)
	ai_busy = false
	_set_ai_controls_enabled(true)
	chat_input.grab_focus()


func _close_after_round_limit() -> void:
	conversation_concluded = true
	_set_ai_controls_enabled(false)
	await _add_chat_message(CHAT_DISPLAY_NAME, "恩彩姐叫我了，我得回现场盯着了，不然她真要训我了。", false, true)
	await get_tree().create_timer(closing_message_hold_seconds).timeout
	await _leave_ai_mode()


func _close_after_collection_complete() -> void:
	conversation_concluded = true
	ai_busy = true
	_set_ai_controls_enabled(false)
	await _add_chat_message(CHAT_DISPLAY_NAME, "恩彩姐叫我了，我得回现场盯着了。下次再聊！", false, true)
	await get_tree().create_timer(closing_message_hold_seconds).timeout
	await _leave_ai_mode()


func _conclude_ai_interaction() -> void:
	if not ai_mode or conversation_concluded:
		return
	ai_busy = true
	_set_ai_controls_enabled(false)
	var closing_line := ""
	if ai_turns == 0:
		closing_line = "没关系，等你想好了再告诉我。我也还需要再想想。"
		await _add_chat_message(CHAT_DISPLAY_NAME, closing_line, false, true)
	await get_tree().create_timer(1.35).timeout
	conversation_concluded = true
	ai_busy = false
	input_locked = false


func _finish_ai_interaction() -> void:
	if not ai_mode:
		return
	if not conversation_concluded:
		await _conclude_ai_interaction()
	ai_busy = true
	_set_ai_controls_enabled(false)
	await _leave_ai_mode()


func _leave_ai_mode() -> void:
	ai_mode = false
	input_locked = true
	chat_input.release_focus()
	var leave := create_tween().set_parallel(true)
	leave.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	leave.tween_property(ai_interaction, "modulate:a", 0.0, leave_fade_duration)
	await leave.finished
	ai_interaction.hide()
	ai_busy = false
	input_locked = false
	#ai对话结束  剧情可以继续往下走
	SignalBus.ai_interact_finish.emit()


func _shake_control(control: Control) -> void:
	# 保留输入错误反馈，但不再覆盖场景编辑器中设置的位置。
	var original_tint := control.self_modulate
	var pulse := create_tween()
	pulse.tween_property(control, "self_modulate", Color(1.0, 0.68, 0.78, original_tint.a), 0.08)
	pulse.tween_property(control, "self_modulate", original_tint, 0.16)


func _resolve_text(text: String) -> String:
	var resolved := text.replace("{player_name}", _player_display_name())
	resolved = resolved.replace("{player_address}", _player_address())
	return Global.resolve_character_names(resolved)


func _player_display_name() -> String:
	return Global.get_player_name()


func _player_address() -> String:
	var display_name := _player_display_name()
	return display_name if display_name.ends_with("姐") else display_name + "姐"


func _paginate(text: String, preferred_length: int) -> Array[String]:
	var pages: Array[String] = []
	var current := ""
	var soft_breaks := "，、；："
	var hard_breaks := "。！？!?&…"
	var soft_limit := maxi(preferred_length - 16, 20)
	var hard_limit := preferred_length + 20
	for character in text:
		current += character
		var soft := current.length() >= soft_limit and soft_breaks.contains(character)
		var hard := current.length() >= preferred_length and hard_breaks.contains(character)
		if soft or hard or current.length() >= hard_limit:
			pages.append(current.strip_edges())
			current = ""
	if not current.strip_edges().is_empty():
		pages.append(current.strip_edges())
	return pages

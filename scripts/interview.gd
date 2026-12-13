extends Control

const UI := preload("res://scripts/ui/mimeow_theme.gd")
const SPEAKER_NAME_PALETTE := preload("res://scripts/ui/speaker_name_palette.gd")
const CONTINUE_HINT_STYLE := preload("res://scripts/ui/continue_hint_style.gd")
const ZHIPU_REQUEST_POLICY := preload("res://scripts/ai/zhipu_request_policy.gd")
const ZHIPU_FAILOVER := preload("res://scripts/ai/zhipu_failover_request.gd")
const INTERVIEW_PROMPTS := preload("res://scripts/onbroading/interview_prompts.gd")

const TYPE_SPEED := 0.045
const PROMPT_TYPE_SPEED := 0.035
const ZHIPU_API_URL := "https://open.bigmodel.cn/api/paas/v4/chat/completions"
static var ZHIPU_API_KEY := ZHIPU_FAILOVER.DSY_KEY if not ZHIPU_FAILOVER.DSY_KEY.is_empty() else ZHIPU_FAILOVER.CYJ_KEY
const ZHIPU_MODEL := "glm-5.2"

const CONFIRM_CLICK_PADDING := 12.0
const AI_DIALOGUE_MAX_LENGTH := 60
const AI_QUESTION_MAX_LENGTH := 36
const PROMPT_PART_LENGTH := AI_DIALOGUE_MAX_LENGTH
const DIALOGUE_PAGE_LENGTH := 66
const AI_COMPLETION_TOKEN_LIMIT := 420
const NAME_MAX_LENGTH := 5
const OFFER_SCENE := "res://scenes/剧情/offer.tscn"

const STAGE_INSTRUCTIONS := {
	"reason": "本轮必须提出第 1 问。方向：为什么选择这一行，以及对艺人随行经纪人工作的真实认知。ask_question 必须为 true。",
	"q1": "本轮必须提出第 2 问。方向：职业素养与抗压能力，可结合 16 小时工作制、随叫随到或艺人突发状况。ask_question 必须为 true。",
	"q2": "本轮必须提出第 3 问。方向自定，可考察现场应变或职业价值观，但必须承接刚才的回答。ask_question 必须为 true。",
	"q3": "第 3 问已经回答完毕。本轮禁止提问，part2 只写一句克制的总结性陈述，ask_question 必须为 false，question 必须为空。"
}

const FALLBACK_QUESTIONS := {
	"reason": "你为什么选择艺人随行经纪人这份工作，又如何理解它真正的职责？",
	"q1": "遇到连续十六小时的行程和临时变动时，你会怎样保证自己不掉链子？",
	"q2": "如果艺人在上台前突然拒绝配合既定行程，你会怎么处理？"
}

@onready var background: TextureRect = $background
@onready var background2: TextureRect = $background2

@onready var dialogue_box: Panel = $DialogueBox
@onready var dialogue_text: Label = $DialogueBox/DialogueText
@onready var speaker_name: Label = $DialogueBox/SpeakerName
@onready var continue_hint: Label = $ContinueHint

@onready var flash: ColorRect = $Effects/Flash
@onready var scene_stamp: Panel = $SceneStamp
@onready var scene_stamp_title: Label = $SceneStamp/Title
@onready var opening_fade: ColorRect = $OpeningFade
@onready var top_cinematic_bar: ColorRect = $TopCinematicBar
@onready var bottom_cinematic_bar: ColorRect = $BottomCinematicBar

@onready var name_box: Control = $nameBox
@onready var name_frame: TextureRect = $nameBox/UI_Frame
@onready var name_prompt: Label = $nameBox/UI_Frame/PromptLabel
@onready var name_input: LineEdit = $nameBox/UI_Frame/NameInputClip/nameInput
@onready var name_button: TextureButton = $nameBox/nameConfirm

@onready var age_box: Control = $Agebox
@onready var age_frame: TextureRect = $Agebox/UI_Frame
@onready var age_prompt: Label = $Agebox/UI_Frame/PromptLabel
@onready var age_input: LineEdit = $Agebox/UI_Frame/ageInput
@onready var age_button: TextureButton = $Agebox/ageConfirm

@onready var reason_box: Control = $ReasonBox
@onready var reason_prompt: Label = $ReasonBox/PromptLabel
@onready var reason_input: TextEdit = $ReasonBox/ReasonInput
@onready var reason_button: TextureButton = $ReasonBox/reasonConfirm
@onready var reason_hint: Label = $ReasonBox/hint
@onready var question_bubble: Control = $ReasonBox/QuestionBubble
@onready var question_bubble_text: Label = $ReasonBox/QuestionBubble/Question

@onready var http: ZHIPU_FAILOVER = ZHIPU_FAILOVER.create(self)

signal continue_requested
signal name_confirmed(value: String)
signal answer_confirmed(value: String)
signal question_choice_confirmed(has_question: bool)

var is_busy := false
var is_waiting_for_continue := false

var is_typing := false
var skip_typing := false
var current_typing_text := ""
var is_ai_thinking := false

var dialogue_home_position := Vector2.ZERO
var button_tweens: Dictionary = {}
var button_base_scales: Dictionary = {}
var interview_history: Array[String] = []
var current_interviewer_question := ""
var last_valid_answer_text := ""
var is_restoring_answer := false
var answer_validation_queued := false
var choice_box: Control
var choice_card: PanelContainer


func _ready() -> void:
	http.timeout = 30.0
	Global.interview_hired = true
	interview_history.clear()

	# 开场先隐藏所有输入框
	name_box.hide()
	age_box.hide()
	reason_box.hide()
	question_bubble.hide()

	# 对话框由开场镜头带入
	dialogue_box.show()

	# 开场不显示说话人
	speaker_name.text = ""
	speaker_name.hide()

	# 背景初始化
	background.show()
	background2.show()
	background.modulate.a = 1.0
	background2.modulate.a = 0.0

	_style_interview()
	_configure_effects()
	_remove_input_backgrounds()

	# 回车、鼠标与键盘确认都走同一套提交入口。
	name_input.text_submitted.connect(_on_name_submitted)
	name_input.text_changed.connect(_on_name_text_changed)
	name_input.text_change_rejected.connect(_on_name_text_change_rejected)
	reason_input.text_changed.connect(_on_reason_text_changed)
	reason_input.gui_input.connect(_on_reason_input_gui_input)
	name_button.pressed.connect(save_name)
	reason_button.pressed.connect(save_reason)
	name_input.max_length = NAME_MAX_LENGTH
	name_input.expand_to_text_length = false
	_configure_reason_input()

	_connect_interaction_effects()
	_build_question_choice_box()
	scene_stamp_title.text = "艺人经纪部面试"

	await play_opening_sequence()
	await _run_interview()


func _process(_delta: float) -> void:
	# max_length 只约束已经提交给 LineEdit 的文字。macOS 中文输入法的
	# 拼音预编辑串由 IME 单独绘制，因此到达上限后需要主动关闭预编辑。
	if name_box.visible and name_input.has_focus():
		var input_rect := name_input.get_global_rect()
		get_window().set_ime_position(Vector2i(
			int(input_rect.position.x),
			int(input_rect.end.y + 6.0)
		))
		if name_input.text.length() >= NAME_MAX_LENGTH and name_input.has_ime_text():
			name_input.cancel_ime()
			name_input.caret_column = mini(name_input.text.length(), NAME_MAX_LENGTH)

	# TextEdit 会自动把插入点卷到可视区域。回答框不允许滚动，因此始终
	# 固定在左上角；若输入法预编辑串已经迫使视图滚动，也立即撤销预编辑。
	if reason_box.visible and reason_input.has_focus():
		if reason_input.scroll_vertical > 0.0 or reason_input.scroll_horizontal > 0:
			if reason_input.has_ime_text():
				reason_input.cancel_ime()
			_queue_reason_text_validation()
		_reset_reason_scroll()


func _configure_reason_input() -> void:
	# 任意长的连续字符也必须在框内折行，避免产生横向滚动。
	reason_input.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	reason_input.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	reason_input.scroll_past_end_of_file = false
	reason_input.scroll_smooth = false

	# 滚动条仅由 TextEdit 内部管理，隐藏并禁止其接收鼠标事件。
	var vertical_bar := reason_input.get_v_scroll_bar()
	var horizontal_bar := reason_input.get_h_scroll_bar()
	vertical_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	horizontal_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vertical_bar.modulate.a = 0.0
	horizontal_bar.modulate.a = 0.0
	_reset_reason_scroll()


func _reset_reason_scroll() -> void:
	reason_input.scroll_vertical = 0.0
	reason_input.scroll_horizontal = 0


func _style_interview() -> void:
	dialogue_box.get_node("box").hide()
	dialogue_box.add_theme_stylebox_override("panel",UI.box(Color("#faf9fff8"),UI.PAPER,1,5))
	dialogue_text.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
	dialogue_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	dialogue_text.set_anchors_preset(Control.PRESET_TOP_LEFT)
	speaker_name.set_anchors_preset(Control.PRESET_TOP_LEFT)
	dialogue_text.position = Vector2(40,48)
	dialogue_text.size = Vector2(816,92)
	speaker_name.position = Vector2(40,14)
	speaker_name.size = Vector2(340,36)
	speaker_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	name_frame.texture = null
	name_box.position.y = 176
	scene_stamp.add_theme_stylebox_override("panel",UI.box(UI.INK,UI.INK,0))
	scene_stamp_title.add_theme_font_override("font",UI.face())
	scene_stamp_title.add_theme_font_size_override("font_size",17)
	continue_hint.position = Vector2(768,531)
	continue_hint.add_theme_font_override("font",UI.face())
	continue_hint.add_theme_color_override("font_color",UI.PLUM)
	var name_card := UI.panel(name_box,Rect2(367,237,418,174),UI.PAPER)
	name_box.move_child(name_card,0)
	UI.panel(name_card,Rect2(120,87,174,48),Color("#e8e8f5"),UI.PLUM,0)
	reason_box.get_node("UI_Frame").hide()
	var reply_card := UI.panel(reason_box,Rect2(260,445,632,167),UI.PAPER)
	reason_box.move_child(reply_card,0)
	reason_input.position = Vector2(292,501)
	reason_input.size = Vector2(461,89)
	reason_prompt.position = Vector2(295,464)
	reason_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	for node in [dialogue_text,speaker_name,reason_input,reason_prompt,name_prompt,name_input,question_bubble_text]:
		node.add_theme_font_override("font",UI.face())
		node.add_theme_color_override("font_color",UI.INK)
	for button in [name_button,reason_button]:
		button.self_modulate.a = 0.
		button.ignore_texture_size = true
		button.size = Vector2(86,41)
		UI.panel(button,Rect2(0,0,86,41),UI.INK,UI.INK,0)
		UI.label(button,Rect2(0,0,86,41),"确认",16,UI.PAPER,true)
	name_button.position = Vector2(679,329)
	reason_button.position = Vector2(780,549)
	reason_input.add_theme_font_size_override("font_size",17)
	reason_input.add_theme_color_override("selection_color",UI.MINT)


func _configure_effects() -> void:
	dialogue_home_position = dialogue_box.position

	name_box.pivot_offset = name_box.size * 0.5
	age_box.pivot_offset = age_box.size * 0.5
	reason_box.pivot_offset = reason_box.size * 0.5

	background.scale = Vector2.ONE
	background.modulate = Color.WHITE
	background2.scale = Vector2.ONE
	background2.modulate = Color(1, 1, 1, 0)
	dialogue_box.position = dialogue_home_position
	dialogue_box.scale = Vector2.ONE
	dialogue_box.modulate.a = 0.0
	scene_stamp.position += Vector2(-18, 0)
	scene_stamp.modulate.a = 0.0
	flash.modulate.a = 0.0
	continue_hint.hide()


func _connect_interaction_effects() -> void:
	for button: BaseButton in [name_button, age_button, reason_button]:
		button_base_scales[button] = button.scale
		button.pivot_offset = button.size * 0.5
		button.mouse_entered.connect(_animate_button_hover.bind(button, true))
		button.mouse_exited.connect(_animate_button_hover.bind(button, false))
		button.button_down.connect(_animate_button_press.bind(button, true))
		button.button_up.connect(_animate_button_press.bind(button, false))

	for input in [name_input, age_input, reason_input]:
		input.focus_entered.connect(_animate_input_focus.bind(input, true))
		input.focus_exited.connect(_animate_input_focus.bind(input, false))


func _remove_input_backgrounds() -> void:
	# 三个输入框无论普通、聚焦还是只读状态，都不绘制主题底框。
	# 同时关闭文本选择底色，避免点击或选中文字时出现灰色填充。
	for input in [name_input, age_input, reason_input]:
		input.caret_blink = true
		input.caret_blink_interval = 0.53
		var transparent_style := StyleBoxEmpty.new()
		input.add_theme_stylebox_override("normal", transparent_style)
		input.add_theme_stylebox_override("focus", transparent_style)
		input.add_theme_stylebox_override("read_only", transparent_style)
		input.add_theme_color_override("selection_color", Color("#c5d6ff"))
		input.add_theme_color_override(
			"caret_color",
			Color(0.44705883, 0.44313726, 0.44313726, 1)
		)
		input.add_theme_color_override(
			"font_selected_color",
			input.get_theme_color("font_color")
		)


func play_opening_sequence() -> void:
	await get_tree().create_timer(0.12).timeout

	var reveal := create_tween().set_parallel(true)
	reveal.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	reveal.tween_property(opening_fade, "modulate:a", 0.0, 0.58)
	await get_tree().create_timer(0.32).timeout

	var stamp_in := create_tween().set_parallel(true)
	stamp_in.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	stamp_in.tween_property(scene_stamp, "position:x", scene_stamp.position.x + 18.0, 0.42)
	stamp_in.tween_property(scene_stamp, "modulate:a", 1.0, 0.3)

	await get_tree().create_timer(0.58).timeout

	var settle := create_tween().set_parallel(true)
	settle.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	settle.tween_property(top_cinematic_bar, "position:y", -top_cinematic_bar.size.y, 0.65)
	settle.tween_property(bottom_cinematic_bar, "position:y", bottom_cinematic_bar.size.y, 0.65).as_relative()
	settle.tween_property(dialogue_box, "modulate:a", 1.0, 0.38).set_delay(0.08)
	await settle.finished

	opening_fade.hide()
	top_cinematic_bar.hide()
	bottom_cinematic_bar.hide()

	var stamp_out := create_tween().set_parallel(true)
	stamp_out.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	stamp_out.tween_property(scene_stamp, "modulate:a", 0.0, 0.55).set_delay(1.15)
	stamp_out.tween_property(scene_stamp, "position:y", scene_stamp.position.y - 8.0, 0.55).set_delay(1.15)

# -------------------------
# 打字机效果
# -------------------------
func type_text(text: String):
	_stop_continue_hint()
	current_typing_text = text
	dialogue_text.text = ""
	dialogue_text.modulate.a = 0.62

	var line_in := create_tween().set_parallel(true)
	line_in.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	line_in.tween_property(dialogue_text, "modulate:a", 1.0, 0.18)

	is_typing = true
	skip_typing = false

	for i in range(text.length()):
		if skip_typing:
			break

		dialogue_text.text = text.substr(0, i + 1)
		await get_tree().create_timer(TYPE_SPEED).timeout

	if skip_typing:
		dialogue_text.text = text

	is_typing = false
	skip_typing = false
	current_typing_text = ""

# -------------------------
# 单独设置 SpeakerName
# -------------------------
func show_speaker(new_name: String) -> void:
	# 空字符串代表隐藏说话人
	if new_name == "":
		speaker_name.text = ""
		speaker_name.hide()
		return

	# 同一个说话人连续说话时，不做任何变化
	if speaker_name.visible and speaker_name.text == new_name:
		return

	# 说话人切换只淡入，避免带动对话框产生抖动感。
	speaker_name.text = new_name
	speaker_name.add_theme_color_override(
		"font_color",
		SPEAKER_NAME_PALETTE.color_for(new_name)
	)
	speaker_name.show()
	speaker_name.modulate.a = 0.0

	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(speaker_name, "modulate:a", 1.0, 0.22)


# -------------------------
# 点击或空格
# -------------------------
func wait_for_continue() -> void:
	is_waiting_for_continue = true
	_start_continue_hint()
	await continue_requested
	is_waiting_for_continue = false
	_stop_continue_hint()


func _start_continue_hint() -> void:
	_stop_continue_hint()
	continue_hint.text = "›"
	continue_hint.show()


func _stop_continue_hint() -> void:
	continue_hint.hide()


func _input(event: InputEvent) -> void:
	var pressed_continue := false

	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton

		if (
			mouse_event.button_index == MOUSE_BUTTON_LEFT
			and mouse_event.pressed
		):
			# 直接由场景根节点识别确认区域，绕过 Control 的 GUI 命中链。
			# 即使弹窗里有全屏透明控件，确认按钮也能可靠提交。
			if _try_handle_confirm_click(mouse_event.position):
				get_viewport().set_input_as_handled()
				return
			pressed_continue = true

	elif event is InputEventKey:
		var key_event := event as InputEventKey

		if (
			key_event.keycode == KEY_SPACE
			and key_event.pressed
			and not key_event.echo
		):
			pressed_continue = true

	if not pressed_continue:
		return

	# 正在打字时，点击或空格只负责显示完整文字
	if is_typing:
		skip_typing = true
		dialogue_text.text = current_typing_text
		get_viewport().set_input_as_handled()
		return

	# 文字已经全部显示时，点击或空格进入下一段
	if is_waiting_for_continue:
		is_waiting_for_continue = false
		continue_requested.emit()
		get_viewport().set_input_as_handled()


func _try_handle_confirm_click(mouse_position: Vector2) -> bool:
	if is_busy:
		return false

	if (
		name_box.visible
		and name_input.editable
		and not name_button.disabled
		and name_button.get_global_rect().grow(CONFIRM_CLICK_PADDING).has_point(mouse_position)
	):
		save_name()
		return true

	if (
		reason_box.visible
		and reason_input.editable
		and not reason_button.disabled
		and reason_button.get_global_rect().grow(CONFIRM_CLICK_PADDING).has_point(mouse_position)
	):
		save_reason()
		return true

	return false


# -------------------------
# 切换背景
# -------------------------
func switch_to_background2():
	background2.modulate = Color(1, 1, 1, 0)

	var flash_tween := create_tween()
	flash_tween.tween_property(flash, "modulate:a", 0.16, 0.08)
	flash_tween.tween_property(flash, "modulate:a", 0.0, 0.24)

	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(background, "modulate:a", 0.0, 0.5)
	tween.tween_property(background2, "modulate:a", 1.0, 0.42).set_delay(0.05)

	await tween.finished


# -------------------------
# 切回正常背景
# -------------------------
func switch_to_background():
	var flash_tween := create_tween()
	flash_tween.tween_property(flash, "modulate:a", 0.1, 0.08)
	flash_tween.tween_property(flash, "modulate:a", 0.0, 0.22)

	var tween_back := create_tween().set_parallel(true)
	tween_back.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween_back.tween_property(background, "modulate:a", 1.0, 0.48)
	tween_back.tween_property(background2, "modulate:a", 0.0, 0.42)

	await tween_back.finished


func _set_input_focus(_active: bool) -> void:
	# 输入界面保持原画亮度，不再添加全屏灰色聚焦遮罩。
	pass


func _show_dialogue_box() -> void:
	if dialogue_box.visible and dialogue_box.modulate.a > 0.95:
		dialogue_box.position = dialogue_home_position
		dialogue_box.scale = Vector2.ONE
		return

	dialogue_box.show()
	dialogue_box.position = dialogue_home_position
	dialogue_box.scale = Vector2.ONE
	dialogue_box.modulate.a = 0.0

	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(dialogue_box, "modulate:a", 1.0, 0.24)
	await tween.finished


func _hide_dialogue_box() -> void:
	if not dialogue_box.visible:
		return

	_stop_continue_hint()
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(dialogue_box, "modulate:a", 0.0, 0.18)
	await tween.finished
	dialogue_box.hide()
	dialogue_box.position = dialogue_home_position
	dialogue_box.scale = Vector2.ONE


func _dismiss_input_box(box: Control) -> void:
	var home_position := box.position
	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(box, "modulate:a", 0.0, 0.2)
	tween.tween_property(box, "scale", Vector2.ONE * 0.97, 0.24)
	tween.tween_property(box, "position", home_position + Vector2(0, 10), 0.24)
	await tween.finished
	box.hide()
	box.position = home_position
	box.scale = Vector2.ONE
	_set_input_focus(false)


func _shake_control(control: Control) -> void:
	var home_x := control.position.x
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(control, "position:x", home_x - 9.0, 0.055)
	tween.tween_property(control, "position:x", home_x + 8.0, 0.07)
	tween.tween_property(control, "position:x", home_x - 5.0, 0.065)
	tween.tween_property(control, "position:x", home_x, 0.06)
	await tween.finished


func _animate_button_hover(button: BaseButton, hovered: bool) -> void:
	if button.disabled:
		return
	if button_tweens.has(button) and button_tweens[button].is_valid():
		button_tweens[button].kill()

	var base_scale: Vector2 = button_base_scales.get(button, Vector2.ONE)
	var target_scale := base_scale * (1.035 if hovered else 1.0)
	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(button, "scale", target_scale, 0.18)
	tween.tween_property(button, "modulate", Color(1.0, 0.92, 1.0, 1.0) if hovered else Color.WHITE, 0.16)
	button_tweens[button] = tween


func _animate_button_press(button: BaseButton, pressed: bool) -> void:
	if button.disabled:
		return
	if button_tweens.has(button) and button_tweens[button].is_valid():
		button_tweens[button].kill()

	var base_scale: Vector2 = button_base_scales.get(button, Vector2.ONE)
	var target_scale := base_scale * (0.975 if pressed else 1.035)
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(button, "scale", target_scale, 0.09 if pressed else 0.16)
	button_tweens[button] = tween


func _animate_input_focus(input: Control, _focused: bool) -> void:
	input.modulate = Color.WHITE


func _play_confirmation_feedback(button: BaseButton) -> void:
	if button_tweens.has(button) and button_tweens[button].is_valid():
		button_tweens[button].kill()

	var base_scale: Vector2 = button_base_scales.get(button, Vector2.ONE)
	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(button, "scale", base_scale * 1.07, 0.12)
	tween.tween_property(button, "modulate", Color(0.78, 1.0, 0.94, 1.0), 0.1)
	tween.chain().tween_property(button, "scale", base_scale, 0.12)
	tween.parallel().tween_property(button, "modulate", Color.WHITE, 0.12)
	button_tweens[button] = tween

	var soft_flash := create_tween()
	soft_flash.tween_property(flash, "modulate:a", 0.08, 0.06)
	soft_flash.tween_property(flash, "modulate:a", 0.0, 0.16)
	await tween.finished
	button.scale = base_scale
	button.modulate = Color.WHITE


# -------------------------
# 显示输入框
# -------------------------
func show_input_box(box: Control, input: TextEdit):
	box.show()
	box.modulate.a = 0.0
	var home_position := box.position
	box.position = home_position + Vector2(0, 16)
	box.scale = Vector2.ONE * 0.96

	is_restoring_answer = true
	input.text = ""
	is_restoring_answer = false
	last_valid_answer_text = ""
	answer_validation_queued = false
	_reset_reason_scroll()
	input.editable = false
	reason_button.show()
	reason_button.disabled = true
	reason_button.modulate = Color.WHITE
	reason_button.scale = button_base_scales.get(reason_button, Vector2.ONE)
	_set_input_focus(true)

	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(box, "modulate:a", 1.0, 0.3)
	tween.tween_property(box, "position", home_position, 0.38)
	tween.tween_property(box, "scale", Vector2.ONE, 0.38)

	await tween.finished

	input.editable = true
	reason_button.disabled = false
	input.grab_focus()


func _reveal_identity_controls(input: LineEdit, button: TextureButton) -> void:
	input.show()
	button.show()
	input.modulate.a = 0.0
	button.modulate.a = 0.0
	button.scale = button_base_scales.get(button, Vector2.ONE)

	var controls_in := create_tween().set_parallel(true)
	controls_in.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	controls_in.tween_property(input, "modulate:a", 1.0, 0.22)
	controls_in.tween_property(button, "modulate:a", 1.0, 0.22).set_delay(0.08)
	await controls_in.finished

	input.editable = true
	button.disabled = false
	input.grab_focus()


func show_name_box() -> void:
	var prompt_text := "你的名字"

	# 问到姓名时，才显示整套姓名 UI
	name_box.show()
	name_box.modulate.a = 0.0
	var home_position := name_box.position
	name_box.position = home_position + Vector2(0, 18)
	name_box.scale = Vector2.ONE * 0.94
	_set_input_focus(true)

	name_prompt.text = ""
	name_input.text = ""
	name_input.editable = false
	name_button.disabled = true

	# 输入框和按钮先隐藏
	name_input.hide()
	name_button.hide()

	# 信息框以聚焦弹窗的节奏进入
	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(name_box, "modulate:a", 1.0, 0.32)
	tween.tween_property(name_box, "position", home_position, 0.46)
	tween.tween_property(name_box, "scale", Vector2.ONE, 0.46)

	await tween.finished
	await get_tree().create_timer(0.2).timeout

	# PromptLabel 打字机效果
	for i in range(prompt_text.length()):
		name_prompt.text = prompt_text.substr(0, i + 1)
		await get_tree().create_timer(PROMPT_TYPE_SPEED).timeout

	await get_tree().create_timer(0.2).timeout

	# 提示文字结束后，显示输入框和按钮
	await _reveal_identity_controls(name_input, name_button)


# =========================================================
# 面试流程：流程计数只由代码控制，AI 只负责一轮中的两段台词。
# =========================================================
func _run_interview() -> void:
	await get_tree().create_timer(0.12).timeout

	await _say("面试官", "你好，我是Mimeow Entertainment 艺人经纪部部长，是今天的主面试官。")
	await _say("面试官", "感谢你来参加面试，请你先做一个简单的自我介绍吧。")
	await _say("你", "部长您好，我叫……")

	var submitted_name := await _request_player_name()
	Global.set_player_name(submitted_name)

	await _say(
		"你",
		"我叫%s，今年六月毕业于庆熙大学的视觉传播与信息研究专业。" % Global.get_player_name()
	)
	await _say("你", "我想要应聘的职位是艺人随行经纪人，我相信自己能够胜任这个职位，因为……")

	var player_input := await _request_answer(
		"你为什么适合带团？",
		""
	)
	Global.player_reason = player_input

	for stage in ["reason", "q1", "q2", "q3"]:
		var may_continue := await _process_ai_turn(stage, player_input)
		if not may_continue:
			return
		if stage != "q3":
			player_input = await _request_answer(
				"请回答面试官的问题",
				"",
				current_interviewer_question
			)

	await _say("面试官", "好的，那么我要问的问题到这里就结束了，感谢你的回答。")
	await _say("面试官", "你还有什么问题吗？")

	var has_question := await _request_question_choice()
	if has_question:
		var player_question := await _request_answer(
			"你想问部长什么？",
			""
		)
		var may_finish := await _process_ai_turn("player_ask", player_question)
		if not may_finish:
			return
		await _say("面试官", "希望我的回答能够帮助到你。")

	await _play_interview_ending()


func _say(speaker: String, text: String, record_history: bool = true) -> void:
	await _show_dialogue_box()
	show_speaker(speaker)
	for page in _paginate_dialogue(text):
		await type_text(page)
		await wait_for_continue()
	if record_history:
		_append_history(speaker, text)


func _paginate_dialogue(text: String) -> Array[String]:
	# 以最窄的 1152×648 对话框为上限。即使不同机器的字体度量略有
	# 差异，单页也不会进入第四行以下；长回复会分页而不是被 UI 截断。
	var pages: Array[String] = []
	var current := ""
	var preferred_breaks := "。！？!?；;…"
	var hard_limit := DIALOGUE_PAGE_LENGTH + 10
	for character in text:
		current += character
		var preferred_break := (
			current.length() >= DIALOGUE_PAGE_LENGTH
			and preferred_breaks.contains(character)
		)
		if preferred_break or current.length() >= hard_limit:
			pages.append(current.strip_edges())
			current = ""
	if not current.strip_edges().is_empty():
		pages.append(current.strip_edges())
	if pages.is_empty():
		pages.append("")
	return pages


func _append_history(speaker: String, text: String) -> void:
	interview_history.append("%s：%s" % [speaker, text])


func _history_as_text() -> String:
	if interview_history.is_empty():
		return "（尚无历史台词）"
	return "\n".join(PackedStringArray(interview_history))


func _request_player_name() -> String:
	await get_tree().create_timer(0.28).timeout
	await _hide_dialogue_box()
	await show_name_box()
	var submitted_name: String = await name_confirmed
	dialogue_text.text = ""
	await _show_dialogue_box()
	return submitted_name


const INTERVIEW_IDEAS := [
	[["现场协调","我习惯把每段行程的负责人、时间和备选方案都确认一遍。"],["观察成员","我会留意成员排练中的小变化，尽早发现他们没说出口的困难。"]],
	[["保护边界","我想让艺人安心上台，也会把工作和私人生活的界线守好。"],["幕后调度","我喜欢幕后工作。我会让每个部门拿到同一份准确的日程。"]],
	[["分工交接","先确认还能轮岗的人，写好交接单，给突发状况留下余量。"],["重新排期","按开场时间倒排行程，先通知受影响的团队，再确认新的接送时间。"]],
	[["先听原因","先让他到安静的地方，确认身体和情绪，再和现场商量能否换序。"],["先稳现场","请同事陪着他，我去和舞台导演确定最晚的上场时间和替补方案。"]],
	[["工作分工","临时改期时，随行经纪人可以直接决定哪些事情？"],["新人培训","第一次独立带团前，有机会跟着前辈跑现场吗？"]]
]
var answer_round := 0
var drafts: Array[Button] = []

func _fill_draft(value: String) -> void:
	if not reason_input.text.strip_edges().is_empty() and reason_input.text != str(reason_input.get_meta("draft","")):
		reason_input.grab_focus()
		return
	if not reason_input.editable or is_busy:
		return
	reason_input.text = value
	reason_input.set_meta("draft",value)
	_move_reason_caret_to_end()
	_queue_reason_text_validation()
	reason_input.grab_focus()


func _request_answer(
	prompt_text: String,
	hint_text: String = "",
	question_to_remember: String = ""
) -> String:
	await get_tree().create_timer(0.18).timeout
	await _hide_dialogue_box()
	reason_prompt.text = prompt_text
	reason_hint.text = hint_text
	for old in drafts:
		old.queue_free()
	drafts.clear()
	for i in 2:
		var idea: Array = INTERVIEW_IDEAS[mini(4,answer_round)][i]
		var chip := UI.button(reason_box,Rect2(435+149*i,389,135,39),idea[0],_fill_draft.bind(idea[1]),Color("#ffffffed"),16)
		drafts.append(chip)
	answer_round += 1
	_set_question_bubble(question_to_remember)
	reason_input.placeholder_text = "在这里输入你的回答…"
	await show_input_box(reason_box, reason_input)
	var submitted_answer: String = await answer_confirmed
	dialogue_text.text = ""
	await _show_dialogue_box()
	return submitted_answer


func _set_question_bubble(question: String) -> void:
	var clean_question := _sanitize_line(question, 90)
	question_bubble.visible = not clean_question.is_empty()
	if clean_question.is_empty():
		question_bubble_text.text = ""
		return
	question_bubble_text.text = clean_question


func _on_name_submitted(_text: String) -> void:
	await save_name()


func _on_name_text_changed(new_text: String) -> void:
	if new_text.length() > NAME_MAX_LENGTH:
		name_input.text = new_text.left(NAME_MAX_LENGTH)
	name_input.caret_column = mini(name_input.text.length(), NAME_MAX_LENGTH)
	if name_input.text.length() >= NAME_MAX_LENGTH and name_input.has_ime_text():
		name_input.cancel_ime()


func _on_name_text_change_rejected(_rejected_substring: String) -> void:
	# 第六个字符被 max_length 拒绝时，立即清掉仍在屏幕上的 IME 预编辑串。
	if name_input.has_ime_text():
		name_input.cancel_ime()
	name_input.caret_column = mini(name_input.text.length(), NAME_MAX_LENGTH)


func save_name() -> void:
	if is_busy or not name_box.visible:
		return

	var name_text := name_input.text.strip_edges()
	if name_text.is_empty():
		name_input.placeholder_text = "请先填写姓名"
		name_input.grab_focus()
		await _shake_control(name_frame)
		return

	# 在任何退场动画或信号恢复之前完成写入，后续 intro 场景始终能读到
	# 刚确认的姓名。
	Global.set_player_name(name_text)
	is_busy = true
	name_input.editable = false
	name_button.disabled = true
	await _play_confirmation_feedback(name_button)
	await _dismiss_input_box(name_box)
	is_busy = false
	name_confirmed.emit(name_text)


func _on_reason_text_changed() -> void:
	if reason_input.has_meta("draft") and reason_input.text != reason_input.get_meta("draft"):
		reason_input.remove_meta("draft")
	if is_restoring_answer:
		return
	_queue_reason_text_validation()


func _queue_reason_text_validation() -> void:
	if answer_validation_queued:
		return
	answer_validation_queued = true
	_validate_reason_text_fits.call_deferred()


func _validate_reason_text_fits() -> void:
	answer_validation_queued = false
	if is_restoring_answer or not is_instance_valid(reason_input):
		return

	# 折行布局在 TextEdit 内部完成。总可见行数一旦超过控件能完整容纳
	# 的行数，就恢复到上一次仍能完整显示的内容，不让插入点进入滚动区。
	var text_fits := (
		reason_input.get_total_visible_line_count()
		<= reason_input.get_visible_line_count()
	)
	if text_fits:
		last_valid_answer_text = reason_input.text
	else:
		is_restoring_answer = true
		reason_input.text = last_valid_answer_text
		_move_reason_caret_to_end()
		is_restoring_answer = false

	_reset_reason_scroll()


func _move_reason_caret_to_end() -> void:
	var last_line := maxi(reason_input.get_line_count() - 1, 0)
	reason_input.set_caret_line(last_line)
	reason_input.set_caret_column(reason_input.get_line(last_line).length())


func _on_reason_input_gui_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ENTER and (event.ctrl_pressed or event.meta_pressed):
		reason_input.accept_event()
		save_reason()
		return
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			_reset_reason_scroll()
			reason_input.accept_event()


func save_reason() -> void:
	if is_busy or not reason_box.visible:
		return

	var answer_text := reason_input.text.strip_edges()
	if answer_text.is_empty():
		reason_input.placeholder_text = "请先写下你的回答"
		reason_input.grab_focus()
		await _shake_control(reason_input)
		return

	is_busy = true
	reason_input.editable = false
	reason_button.disabled = true
	await _play_confirmation_feedback(reason_button)
	await _dismiss_input_box(reason_box)
	is_busy = false
	answer_confirmed.emit(answer_text)


# =========================================================
# 有 / 没有了：场景原先没有选项节点，运行时创建以保持资源兼容。
# =========================================================
func _build_question_choice_box() -> void:
	choice_box = Control.new()
	choice_box.name = "QuestionChoiceBox"
	choice_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	choice_box.mouse_filter = Control.MOUSE_FILTER_STOP
	choice_box.hide()
	add_child(choice_box)

	var veil := ColorRect.new()
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.color = Color(0.035, 0.027, 0.075, 0.26)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	choice_box.add_child(veil)

	choice_card = PanelContainer.new()
	choice_card.set_anchors_preset(Control.PRESET_CENTER)
	choice_card.offset_left = -235.0
	choice_card.offset_top = -82.0
	choice_card.offset_right = 235.0
	choice_card.offset_bottom = 82.0
	choice_card.pivot_offset = Vector2(235.0, 82.0)
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = Color(0.985, 0.965, 0.985, 0.98)
	card_style.border_width_left = 2
	card_style.border_width_top = 2
	card_style.border_width_right = 2
	card_style.border_width_bottom = 2
	card_style.border_color = Color(0.82, 0.45, 0.69, 0.86)
	card_style.corner_radius_top_left = 12
	card_style.corner_radius_top_right = 12
	card_style.corner_radius_bottom_left = 12
	card_style.corner_radius_bottom_right = 12
	card_style.shadow_color = Color(0.05, 0.025, 0.09, 0.28)
	card_style.shadow_size = 12
	choice_card.add_theme_stylebox_override("panel", card_style)
	choice_box.add_child(choice_card)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 34)
	margin.add_theme_constant_override("margin_top", 25)
	margin.add_theme_constant_override("margin_right", 34)
	margin.add_theme_constant_override("margin_bottom", 25)
	choice_card.add_child(margin)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 18)
	margin.add_child(content)

	var title := Label.new()
	title.text = "你还有什么问题吗？"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", name_prompt.get_theme_font("font"))
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", Color(0.22, 0.2, 0.29, 1.0))
	content.add_child(title)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	content.add_child(row)
	row.add_child(_create_choice_button("有", true))
	row.add_child(_create_choice_button("没有了", false))


func _create_choice_button(label_text: String, value: bool) -> Button:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = Vector2(150, 48)
	button.add_theme_font_override("font", name_prompt.get_theme_font("font"))
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", Color(0.22, 0.19, 0.27, 1.0))
	button.add_theme_color_override("font_hover_color", Color.WHITE)

	var normal_style := StyleBoxFlat.new()
	normal_style.bg_color = Color(0.96, 0.88, 0.94, 1.0)
	normal_style.corner_radius_top_left = 8
	normal_style.corner_radius_top_right = 8
	normal_style.corner_radius_bottom_left = 8
	normal_style.corner_radius_bottom_right = 8
	normal_style.border_width_left = 1
	normal_style.border_width_top = 1
	normal_style.border_width_right = 1
	normal_style.border_width_bottom = 1
	normal_style.border_color = Color(0.78, 0.43, 0.66, 0.72)
	button.add_theme_stylebox_override("normal", normal_style)

	var hover_style := normal_style.duplicate() as StyleBoxFlat
	hover_style.bg_color = Color(0.72, 0.32, 0.58, 1.0)
	button.add_theme_stylebox_override("hover", hover_style)
	button.add_theme_stylebox_override("pressed", hover_style)
	button.pressed.connect(_on_question_choice_pressed.bind(value))
	return button


func _request_question_choice() -> bool:
	await get_tree().create_timer(0.18).timeout
	await _hide_dialogue_box()
	choice_box.show()
	choice_card.modulate.a = 0.0
	choice_card.scale = Vector2.ONE * 0.94
	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(choice_card, "modulate:a", 1.0, 0.24)
	tween.tween_property(choice_card, "scale", Vector2.ONE, 0.32)
	await tween.finished
	var has_question: bool = await question_choice_confirmed
	var dismiss := create_tween().set_parallel(true)
	dismiss.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	dismiss.tween_property(choice_card, "modulate:a", 0.0, 0.16)
	dismiss.tween_property(choice_card, "scale", Vector2.ONE * 0.97, 0.18)
	await dismiss.finished
	choice_box.hide()
	is_busy = false
	dialogue_text.text = ""
	await _show_dialogue_box()
	return has_question


func _on_question_choice_pressed(has_question: bool) -> void:
	if is_busy or not choice_box.visible:
		return
	is_busy = true
	question_choice_confirmed.emit(has_question)


# =========================================================
# AI 一轮：一次请求同时生成玩家润色台词与面试官反应。
# =========================================================
func _process_ai_turn(stage: String, player_input: String) -> bool:
	is_busy = true
	show_speaker("面试官")
	is_ai_thinking = true
	_animate_thinking_indicator()
	await switch_to_background2()

	var turn := await _request_ai_turn(stage, player_input)
	current_interviewer_question = (
		str(turn.get("question", ""))
		if bool(turn.get("ask_question", false))
		else ""
	)
	is_ai_thinking = false
	await switch_to_background()
	is_busy = false

	await _say("你", str(turn.get("part1", player_input)))
	await _say("面试官", str(turn.get("part2", "")))
	Global.boss_ai_reply = str(turn.get("part2", ""))

	if str(turn.get("verdict", "pass")) == "fail":
		Global.interview_hired = false
		var fail_reason := str(turn.get("reason", "未提供原因"))
		push_warning("面试提前结束：%s" % fail_reason)
		_go_to_offer()
		return false

	return true


func _request_ai_turn(stage: String, player_input: String) -> Dictionary:
	if ZHIPU_FAILOVER.offline():
		return _fallback_ai_turn(stage,player_input)
	var turn := await _call_zhipu(stage, player_input, false)
	# AI 只允许生成一页对白。超长或未润色时要求模型重写，
	# 不再把超长结果拦腰分页成残句。
	if _ai_turn_needs_rewrite(turn, player_input):
		push_warning("AI 面试台词超出单页上限或未润色，正在要求重写。")
		turn = await _call_zhipu(stage, player_input, true)

	turn = _prepare_turn_for_display(turn, stage, player_input)
	if _ai_turn_exceeds_single_page(turn):
		push_warning("AI 重写后仍超出单页上限，已改用单页备用台词。")
		turn = _prepare_turn_for_display(_fallback_ai_turn(stage, player_input), stage, player_input)
	elif (
		str(turn.get("verdict", "pass")) == "pass"
		and _same_after_trimming(str(turn.get("part1", "")), player_input)
	):
		turn["part1"] = _fallback_polish(player_input, stage)

	return turn


func _ai_turn_needs_rewrite(turn: Dictionary, player_input: String) -> bool:
	return (
		_ai_turn_exceeds_single_page(turn)
		or (
			str(turn.get("verdict", "pass")) == "pass"
			and _same_after_trimming(str(turn.get("part1", "")), player_input)
		)
	)


func _ai_turn_exceeds_single_page(turn: Dictionary) -> bool:
	return (
		_sanitize_line(str(turn.get("part1", ""))).length() > AI_DIALOGUE_MAX_LENGTH
		or _sanitize_line(str(turn.get("part2", ""))).length() > AI_DIALOGUE_MAX_LENGTH
	)


func _call_zhipu(stage: String, player_input: String, corrective_retry: bool) -> Dictionary:
	var headers := PackedStringArray([
		"Content-Type: application/json",
		"Authorization: Bearer " + ZHIPU_API_KEY
	])
	var request_body := ZHIPU_REQUEST_POLICY.apply({
		"messages": [
			{"role": "system", "content": INTERVIEW_PROMPTS.SYSTEM_PROMPT},
			{
				"role": "user",
				"content": _build_user_prompt(stage, player_input, corrective_retry)
			}
		],
		"temperature": 0.58,
		"max_tokens": AI_COMPLETION_TOKEN_LIMIT,
		"response_format": {"type": "json_object"}
	}, ZHIPU_MODEL)

	var error := http.request(
		ZHIPU_API_URL,
		headers,
		HTTPClient.METHOD_POST,
		JSON.stringify(request_body)
	)
	if error != OK:
		push_warning("无法发送智谱请求，错误码：%s" % error)
		return _fallback_ai_turn(stage, player_input)

	var response: Array = await http.request_completed
	var request_result := int(response[0])
	var response_code := int(response[1])
	var response_body: PackedByteArray = response[3]
	if request_result != HTTPRequest.RESULT_SUCCESS:
		push_warning("智谱请求未成功完成：%s" % request_result)
		return _fallback_ai_turn(stage, player_input)
	if response_code < 200 or response_code >= 300:
		push_warning(ZHIPU_REQUEST_POLICY.humanize_http_error(response_code, response_body))
		return _fallback_ai_turn(stage, player_input)

	var completion := ZHIPU_REQUEST_POLICY.completion_from_body(response_body)
	if not bool(completion.get("ok", false)):
		push_warning(String(completion.get("error", "模型没有返回正文，请重 roll。")))
		return _fallback_ai_turn(stage, player_input)

	var reply := String(completion.get("text", ""))
	return _parse_ai_turn(reply, stage, player_input)


func _build_user_prompt(stage: String, player_input: String, corrective_retry: bool) -> String:
	if stage == "player_ask":
		var ask_prompt := """mode: player_ask
stage: player_ask
player_name: %s

现在是面试结尾的反问环节。面试官刚刚问了「你还有什么问题吗」，面试者只有这一次提问机会。player_input 是面试者提出的问题，可能不止一个。

【面试历史记录】（按时间顺序；「你」=面试者，「面试官」=主面试官）
%s

player_input: %s

【本轮指令】
① part1：保持疑问句形式，把 player_input 补全为礼貌、具体的完整问句。禁止改成陈述句，禁止使用面试官口吻，禁止出现面试者自己的名字。
② part2：面试官逐一回答这些问题，诚实、具体、带一点行业人的坦率。绝不反问面试者。ask_question 必须为 false，question 必须为空。
③ 单页硬上限：part1 和 part2 各自不得超过 %d 个字符（标点、英文和空格也计入），禁止用未完句省略。
""" % [Global.get_player_name(), _history_as_text(), player_input, AI_DIALOGUE_MAX_LENGTH]
		if corrective_retry:
			ask_prompt += "\n【纠正】上一版未通过校验。part1 必须实质润色并保持疑问句，part1、part2 都必须在 %d 个字符内写完整，不得编造事实。" % AI_DIALOGUE_MAX_LENGTH
		return ask_prompt

	var prompt := """mode: interview
stage: %s
player_name: %s

【面试历史记录】（按时间顺序；「你」=面试者，「面试官」=主面试官）
%s

（面试者的最新输入，待你处理）
player_input: %s

【本轮指令】%s

【任务提醒】先把 player_input 润色成 part1：指代具体化、补全省略、拔高表达、展开逻辑，把玩家呈现为优秀、有竞争力的面试者；verdict=pass 时禁止逐字照抄或只补标点，且不得编造事实。再严格按【本轮指令】写 part2，是否提问和提问方向都以它为准。part2 必须紧扣 part1 与历史中的具体内容。
【单页硬上限】part1 和 part2 各自不得超过 %d 个字符（标点、英文和空格也计入），必须在上限内写完整，禁止生成需要分页的台词。
""" % [
		stage,
		Global.get_player_name(),
		_history_as_text(),
		player_input,
		str(STAGE_INSTRUCTIONS.get(stage, "禁止自行增减问题。")),
		AI_DIALOGUE_MAX_LENGTH
	]
	if corrective_retry:
		prompt += "\n【纠正】上一版未通过校验。part1 必须完成实质润色，且 part1、part2 都必须在 %d 个字符内写成完整台词，不能编造经历。" % AI_DIALOGUE_MAX_LENGTH
	return prompt


func _parse_ai_turn(raw_reply: String, stage: String, player_input: String) -> Dictionary:
	var json_text := raw_reply.strip_edges()
	var object_start := json_text.find("{")
	var object_end := json_text.rfind("}")
	if object_start >= 0 and object_end > object_start:
		json_text = json_text.substr(object_start, object_end - object_start + 1)

	var parsed: Variant = JSON.parse_string(json_text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("面试 AI 未返回合法 JSON：%s" % raw_reply)
		return _fallback_ai_turn(stage, player_input)

	var verdict := str(parsed.get("verdict", "pass")).to_lower().strip_edges()
	for field in ["reason", "part1", "part2", "question"]:
		parsed[field] = preload("res://scripts/ai/ai_display_text.gd").without_quotes(str(parsed.get(field, "")))
	if verdict != "pass" and verdict != "fail":
		push_warning("面试 AI 返回了无效 verdict：%s" % verdict)
		verdict = "pass"
	var ask_value: Variant = parsed.get("ask_question", false)
	if typeof(ask_value) != TYPE_BOOL:
		push_warning("面试 AI 返回的 ask_question 不是布尔值。")
		ask_value = false

	return {
		"verdict": verdict,
		"reason": _sanitize_line(str(parsed.get("reason", "")), 100),
		# 字数要求由 prompt 约束；本地端不再 left() 硬裁，
		# 避免模型超长时在第二页把句子拦腰截断。
		"part1": _sanitize_line(str(parsed.get("part1", ""))),
		"part2": _sanitize_line(str(parsed.get("part2", ""))),
		"ask_question": bool(ask_value),
		"question": _sanitize_line(str(parsed.get("question", "")), AI_QUESTION_MAX_LENGTH)
	}


func _prepare_turn_for_display(turn: Dictionary, stage: String, player_input: String) -> Dictionary:
	var result := turn.duplicate(true)
	var verdict := str(result.get("verdict", "pass"))
	if verdict == "fail":
		result["part1"] = player_input
		result["part2"] = _sanitize_line(str(result.get("part2", "")))
		if str(result["part2"]).is_empty():
			result["part2"] = "我想我们没有继续谈下去的必要了。今天的面试就到这里吧。"
		result["ask_question"] = false
		result["question"] = ""
		return result

	var part1 := _sanitize_line(str(result.get("part1", "")))
	if part1.is_empty():
		part1 = _fallback_polish(player_input, stage)
	if stage == "player_ask" and not part1.ends_with("？") and not part1.ends_with("?"):
		part1 = _sanitize_line(part1.trim_suffix("。").trim_suffix("！") + "？")
	result["part1"] = part1

	var part2 := _sanitize_line(str(result.get("part2", "")))
	var should_ask := stage in ["reason", "q1", "q2"]
	var model_asked := bool(result.get("ask_question", false))
	if should_ask:
		if not model_asked:
			push_warning("AI 的 ask_question 与阶段 %s 不符，代码已补齐本轮问题。" % stage)
		# 气泡必须复现玩家刚刚看到的面试官原句，而不是模型另给的摘要措辞。
		var spoken_question := _extract_trailing_question(part2)
		var question := spoken_question
		if question.is_empty():
			question = _sanitize_line(str(result.get("question", "")), AI_QUESTION_MAX_LENGTH)
		if question.is_empty():
			question = str(FALLBACK_QUESTIONS.get(stage, "你会怎么处理？"))
		if part2.is_empty():
			part2 = "我听明白了。不过说得漂亮是一回事，真正遇到现场压力又是另一回事。"
		if "？" not in part2 and "?" not in part2:
			part2 = _append_question_within_single_page(part2, question)
		result["ask_question"] = true
		result["question"] = question
	else:
		if model_asked:
			push_warning("AI 在禁止提问的阶段 %s 继续追问，代码已执行收束兜底。" % stage)
		if stage == "q3" and (model_asked or "？" in part2 or "?" in part2):
			part2 = "你的回答我已经了解了。能不能把这些判断真正带进行程现场，就留给之后的表现来证明吧。"
		elif stage == "player_ask" and part2.is_empty():
			part2 = "这个问题问得很实际。具体安排会随艺人行程和团队分工调整，职责与紧急联络边界会在入职说明中写清楚。"
		elif part2.is_empty():
			part2 = "你的回答我已经了解了。至少，你对这份工作的分量有自己的判断。"
		result["ask_question"] = false
		result["question"] = ""

	result["part2"] = _sanitize_line(part2)
	return result


func _append_question_within_single_page(reaction: String, question: String) -> String:
	var clean_question := question
	if not clean_question.ends_with("？") and not clean_question.ends_with("?"):
		clean_question += "？"
	var clean_reaction := _sanitize_line(reaction)
	var combined := "%s%s%s" % [clean_reaction, " " if not clean_reaction.is_empty() else "", clean_question]
	# 容错路径也必须保持单页；空间不够时优先保留必须说出的完整问句。
	return combined if combined.length() <= AI_DIALOGUE_MAX_LENGTH else clean_question


func _extract_trailing_question(text: String) -> String:
	var question_end := maxi(text.rfind("？"), text.rfind("?"))
	if question_end < 0:
		return ""
	var question_start := -1
	var text_before_question_end := text.left(question_end)
	for separator in ["。", "！", "!", "；", ";"]:
		question_start = maxi(question_start, text_before_question_end.rfind(separator))
	return _sanitize_line(
		text.substr(question_start + 1, question_end - question_start),
		AI_QUESTION_MAX_LENGTH
	)


func _same_after_trimming(first: String, second: String) -> bool:
	return first.strip_edges() == second.strip_edges()


func _fallback_polish(player_input: String, stage: String) -> String:
	var clean_input := _sanitize_line(player_input)
	for suffix in ["。", "！", "!", "？", "?"]:
		clean_input = clean_input.trim_suffix(suffix)
	if stage == "player_ask":
		var ask_prefix := "部长，我想请教一下："
		var question := _ellipsize(clean_input, PROMPT_PART_LENGTH - ask_prefix.length() - 1)
		return "%s%s？" % [ask_prefix, question]
	var answer_prefix := "我的想法是："
	var answer_suffix := "。我会把这份判断落实到艺人随行经纪人的具体工作中。"
	var answer := _ellipsize(
		clean_input,
		PROMPT_PART_LENGTH - answer_prefix.length() - answer_suffix.length()
	)
	return "%s%s%s" % [answer_prefix, answer, answer_suffix]


func _ellipsize(text: String, max_length: int) -> String:
	if text.length() <= max_length:
		return text
	if max_length <= 1:
		return "…" if max_length == 1 else ""
	return text.left(max_length - 1).strip_edges() + "…"


func _fallback_ai_turn(stage: String, player_input: String) -> Dictionary:
	if _is_clearly_invalid_input(player_input):
		return {
			"verdict": "fail",
			"reason": "输入明显敷衍或无意义",
			"part1": player_input,
			"part2": "……如果你并不打算认真参加面试，我们就没有继续谈下去的必要了。",
			"ask_question": false,
			"question": ""
		}

	if stage == "player_ask":
		return {
			"verdict": "pass",
			"reason": "",
			"part1": _fallback_polish(player_input, stage),
			"part2": "这个问题问得很实际。具体安排会随艺人行程和团队分工调整，职责、休息和紧急联络边界都会在入职说明中写清楚。",
			"ask_question": false,
			"question": ""
		}

	if stage == "q3":
		return {
			"verdict": "pass",
			"reason": "",
			"part1": _fallback_polish(player_input, stage),
			"part2": "你的回答我已经了解了。能不能把这些判断真正带进行程现场，就留给之后的表现来证明吧。",
			"ask_question": false,
			"question": ""
		}

	var fallback_question := str(FALLBACK_QUESTIONS.get(stage, "遇到现场变动时，你会怎么处理？"))
	return {
		"verdict": "pass",
		"reason": "",
		"part1": _fallback_polish(player_input, stage),
		"part2": fallback_question,
		"ask_question": true,
		"question": fallback_question
	}


func _is_clearly_invalid_input(player_input: String) -> bool:
	var compact := player_input.to_lower().strip_edges()
	for mark in [" ", "\t", "\n", "。", "！", "!", "？", "?", "~", "～"]:
		compact = compact.replace(mark, "")
	if compact.length() <= 1:
		return true
	return compact in ["不知道", "随便", "无所谓", "啊啊啊", "哈哈哈", "不想回答", "拒绝回答"]


func _sanitize_line(raw_text: String, max_length: int = -1) -> String:
	var text := raw_text.replace("\r", " ").replace("\n", " ").replace("\t", " ").strip_edges()
	while "  " in text:
		text = text.replace("  ", " ")
	for prefix in ["面试官：", "面试官:", "你：", "你:"]:
		if text.begins_with(prefix):
			text = text.trim_prefix(prefix).strip_edges()
	if max_length >= 0:
		return text.left(max_length).strip_edges()
	return text


func _play_interview_ending() -> void:
	Global.interview_hired = true
	await _say("面试官", "那么，今天的面试就到此结束了。感谢你的参与，%s。" % Global.get_player_name())
	await _say("面试官", "我们会在七天内做出最终的决定，请耐心等待我们的邮件。再见。")
	await _say("你", "谢谢您，希望有机会和您一起工作。再见。")
	_go_to_offer()


func _go_to_offer() -> void:
	SceneManager.change_scene(
		"01",
		OFFER_SCENE,
		{
			"pattern": "fade",
			"speed": 0.5,
			"color": Color.html("#000000")
		}
	)


func _animate_thinking_indicator() -> void:
	dialogue_text.modulate.a = 0.72
	var frames := [".", "..", "..."]
	var frame_index := 0
	while is_ai_thinking:
		dialogue_text.text = frames[frame_index % frames.size()]
		frame_index += 1
		await get_tree().create_timer(0.32).timeout
	dialogue_text.modulate.a = 1.0

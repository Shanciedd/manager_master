extends Control

signal finished

const WEEKDAY_NAMES := ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
const CHINESE_WEEKDAY_NAMES := ["日", "一", "二", "三", "四", "五", "六"]
const CHARACTER_CREATOR_SCENE := "res://scenes/UI/character_creator.tscn"
const MAIN_MENU_SCENE := "res://scenes/UI/check_in_v_2.tscn"


# =========================================================
# 内容设置
# =========================================================

@export_category("日期内容")

@export var weekday_text: String = "Mon"
@export var month_text: String = "12"
@export var day_text: String = "21"


@export_category("Offer 内容")

@export var fallback_player_name: String = "momo"
@export var name_format: String = "亲爱的 %s"




# =========================================================
# 时间设置
# =========================================================

@export_category("日期动画")

@export var date_fade_duration: float = 0.45
@export var date_type_speed: float = 0.11
@export var date_item_interval: float = 0.22
@export var date_hold_duration: float = 0.85


@export_category("Offer 动画")

@export var transition_duration: float = 0.50
@export var paper_drop_duration: float = 0.62
@export var paper_drop_distance: float = 430.0
@export var text_reveal_duration: float = 2.20
@export var name_type_speed: float = 0.075
@export var stamp_delay: float = 0.20


@export_category("背景视差")

@export var midground_speed: float = 8.0
@export var foreground_speed: float = 16.0


@export_category("正文 Shader")

@export var shader_hidden_value: float = -0.08
@export var shader_visible_value: float = 1.0


@export_category("报到日转场")

@export var report_transition_duration: float = 0.70
@export var report_line_fade_duration: float = 0.90
@export var report_line_interval: float = 0.70


# =========================================================
# 节点
# =========================================================

@onready var typing_audio: AudioStreamPlayer = $typing

@onready var background: TextureRect = $Background
@onready var midground_1: TextureRect = $Midground1
@onready var midground_2: TextureRect = $Midground2
@onready var foreground_1: TextureRect = $Foreground1
@onready var foreground_2: TextureRect = $Foreground2
@onready var offer_panel: Control = $offer_panel

@onready var date_root: Control = $Date

@onready var weekday_card: Control = $"Date/星期"
@onready var weekday_value: Label = $"Date/星期/spec"

@onready var month_card: Control = $"Date/月份"
@onready var month_value: Label = $"Date/月份/spec"

@onready var day_card: Control = $"Date/日期"
@onready var day_value: Label = $"Date/日期/spec"

@onready var dimmer: ColorRect = $Dimmer

@onready var offer_stage: Control = $OfferStage
@onready var paper_rig: Control = $OfferStage/PaperRig

@onready var shadow: Control = $OfferStage/PaperRig/Shadow
@onready var paper: TextureRect = $OfferStage/PaperRig/Paper
@onready var native_text: Control = $OfferStage/PaperRig/NativeText
@onready var stamp: TextureRect = $OfferStage/PaperRig/Stamp
@onready var name_label: Label = $OfferStage/PaperRig/NameLabel

@onready var hello_text: Label = $OfferStage/PaperRig/NativeText/HelloText
@onready var company_intro: Label = $OfferStage/PaperRig/NativeText/CompanyIntro
@onready var offer_details: Label = $OfferStage/PaperRig/NativeText/OfferDetails
@onready var info_heading: Label = $OfferStage/PaperRig/NativeText/InfoHeading
@onready var info_list: Label = $OfferStage/PaperRig/NativeText/InfoList
@onready var onboarding_text: Label = $OfferStage/PaperRig/NativeText/OnboardingText
@onready var confirmation_text: Label = $OfferStage/PaperRig/NativeText/ConfirmationText
@onready var welcome_text: Label = $OfferStage/PaperRig/NativeText/WelcomeText
@onready var closing_text: Label = $OfferStage/PaperRig/NativeText/ClosingText
@onready var footer_text: Label = $OfferStage/PaperRig/NativeText/FooterText

@onready var continue_hint: Label = $OfferStage/ContinueHint

@onready var report_day_stage: Control = $ReportDayStage
@onready var report_first_line: Label = $ReportDayStage/FirstLine
@onready var report_accent: ColorRect = $ReportDayStage/Accent
@onready var report_second_line: Label = $ReportDayStage/SecondLine
@onready var report_continue_hint: Label = $ReportDayStage/ContinueHint

@onready var stamp_audio: AudioStreamPlayer = $Audio/Stamp
@onready var name_type_audio: AudioStreamPlayer = $Audio/NameType


# =========================================================
# 内部状态
# =========================================================

var date_home_position: Vector2
var paper_home_position: Vector2
var shadow_home_position: Vector2
var stamp_home_position: Vector2

var is_typing: bool = false
var skip_typing: bool = false
var sequence_finished: bool = false
var report_day_ready: bool = false
var report_day_transitioning: bool = false
var transition_started: bool = false
var text_material: ShaderMaterial
var is_hired: bool = true
var midground_width: float = 1.0
var foreground_width: float = 1.0

var hint_tween: Tween
var report_hint_tween: Tween


# =========================================================
# 初始化
# =========================================================

func _ready() -> void:
	preload("res://scripts/ui/location_light.gd").dress(background,.63)
	for line in [report_first_line,report_second_line,name_label,weekday_value,month_value,day_value]:
		line.add_theme_font_override("font",preload("res://scripts/ui/mimeow_theme.gd").face())
	for block in native_text.get_children():
		if block is Label: block.add_theme_font_override("font",preload("res://scripts/ui/mimeow_theme.gd").face(400))
	preload("res://scripts/ui/story_frame.gd").standalone_hint(continue_hint)
	preload("res://scripts/ui/story_frame.gd").standalone_hint(report_continue_hint)
	await get_tree().process_frame

	is_hired = _get_interview_hired()
	_configure_offer_copy()
	_load_current_date()
	_prepare_scrolling_layers()
	_capture_original_positions()
	_prepare_pivots()
	_prepare_text_shader()
	_reset_scene()

	await _play_offer_sequence()


func _process(delta: float) -> void:
	_scroll_layer_pair(midground_1, midground_2, midground_width, midground_speed * delta)
	_scroll_layer_pair(foreground_1, foreground_2, foreground_width, foreground_speed * delta)


func _prepare_scrolling_layers() -> void:
	midground_width = maxf(midground_1.size.x, 1.0)
	foreground_width = maxf(foreground_1.size.x, 1.0)
	midground_1.position.x = 0.0
	midground_2.position.x = midground_width
	foreground_1.position.x = 0.0
	foreground_2.position.x = foreground_width


func _scroll_layer_pair(
	first: TextureRect,
	second: TextureRect,
	layer_width: float,
	movement: float
) -> void:
	first.position.x -= movement
	second.position.x -= movement

	if first.position.x <= -layer_width:
		first.position.x = second.position.x + layer_width
	if second.position.x <= -layer_width:
		second.position.x = first.position.x + layer_width


func _get_interview_hired() -> bool:
	return Global.interview_hired


func _configure_offer_copy() -> void:
	if is_hired:
		return

	# 未录用分支复用同一张信纸和揭示动画，只替换为拒信正文。
	name_format = "亲爱的 %s ："
	_set_rejection_paragraph(hello_text, 62.0, 18.0, "您好！")
	_set_rejection_paragraph(
		company_intro,
		100.0,
		34.0,
		"感谢您参与Mimeow Entertainment艺人经纪助理岗位的\n面试。"
	)
	_set_rejection_paragraph(
		offer_details,
		148.0,
		52.0,
		"我们结合现阶段公司人才和岗位需求，经过综合评价与慎重考虑，\n本次项目中无法与你合作，真诚希望你能够理解我们的决定。"
	)
	_set_rejection_paragraph(
		info_heading,
		228.0,
		82.0,
		"我们会妥善保管你的信息，也欢迎你持续关注Mimeow\nEntertainment未来的招聘动态。职业生涯是一段持久的修行，\n我们由衷希望你秉持初心，积极努力，不断精益求精，今后仍有机会\n与你共事！"
	)
	_set_rejection_paragraph(
		info_list,
		340.0,
		24.0,
		"愿你前程似锦，未来无限美好。"
	)
	_set_rejection_paragraph(
		onboarding_text,
		397.0,
		20.0,
		"Mimeow Entertainment招聘团队"
	)
	_set_rejection_paragraph(confirmation_text, 430.0, 20.0, "祝好！")
	_set_rejection_paragraph(welcome_text, 0.0, 0.0, "")
	_set_rejection_paragraph(closing_text, 0.0, 0.0, "")
	_set_rejection_paragraph(footer_text, 0.0, 0.0, "")


func _set_rejection_paragraph(
	label: Label,
	top: float,
	height: float,
	text: String
) -> void:
	label.text = text
	label.visible = not text.is_empty()
	if text.is_empty():
		return

	label.position = Vector2(0.0, top)
	label.size = Vector2(native_text.size.x, height)
	# 中文没有空格分词，必须允许按任意字符换行，避免正文溢出信纸。
	label.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY


func _load_current_date() -> void:
	# 使用玩家设备的本地系统日期。
	var current_date := Time.get_date_dict_from_system(false)

	weekday_text = WEEKDAY_NAMES[int(current_date["weekday"])]
	month_text = "%02d" % int(current_date["month"])
	day_text = "%02d" % int(current_date["day"])

	if is_hired:
		var onboarding_date := "%04d年%02d月%02d日（周%s）09:30" % [
			int(current_date["year"]),
			int(current_date["month"]),
			int(current_date["day"]),
			CHINESE_WEEKDAY_NAMES[int(current_date["weekday"])],
		]
		info_list.text = info_list.text.replace(
			"  年  月  日（周一）09:30",
			onboarding_date
		)


func _capture_original_positions() -> void:
	date_home_position = date_root.position
	paper_home_position = paper_rig.position
	shadow_home_position = shadow.position
	stamp_home_position = stamp.position


func _prepare_pivots() -> void:
	date_root.pivot_offset = date_root.size * 0.5

	weekday_card.pivot_offset = weekday_card.size * 0.5
	month_card.pivot_offset = month_card.size * 0.5
	day_card.pivot_offset = day_card.size * 0.5

	paper_rig.pivot_offset = paper_rig.size * 0.5
	stamp.pivot_offset = stamp.size * 0.5


func _prepare_text_shader() -> void:
	if not native_text.material is ShaderMaterial:
		text_material = null
		return

	# 每个 Offer 实例使用独立材质，避免修改共享的 Shader 参数。
	text_material = native_text.material.duplicate() as ShaderMaterial
	native_text.material = text_material
	_update_text_reveal_bounds()


func _update_text_reveal_bounds() -> void:
	if text_material == null:
		return

	var viewport_height := get_viewport_rect().size.y
	if viewport_height <= 0.0:
		return

	var text_rect := native_text.get_global_rect()
	text_material.set_shader_parameter(
		&"reveal_start_y",
		text_rect.position.y / viewport_height
	)
	text_material.set_shader_parameter(
		&"reveal_end_y",
		text_rect.end.y / viewport_height
	)


func _reset_scene() -> void:
	typing_audio.stop()
	name_type_audio.stop()
	stamp_audio.stop()

	sequence_finished = false
	report_day_ready = false
	report_day_transitioning = false
	transition_started = false
	is_typing = false
	skip_typing = false

	if hint_tween != null:
		hint_tween.kill()
		hint_tween = null

	if report_hint_tween != null:
		report_hint_tween.kill()
		report_hint_tween = null

	# 日期
	date_root.visible = true
	date_root.position = date_home_position + Vector2(0.0, 14.0)
	date_root.scale = Vector2.ONE
	_set_alpha(date_root, 0.0)

	weekday_value.text = ""
	month_value.text = ""
	day_value.text = ""

	weekday_card.scale = Vector2.ONE
	month_card.scale = Vector2.ONE
	day_card.scale = Vector2.ONE

	# 遮罩
	dimmer.visible = true
	_set_alpha(dimmer, 0.0)

	# Offer
	offer_stage.visible = false
	_set_alpha(offer_stage, 1.0)

	paper_rig.position = paper_home_position
	paper_rig.scale = Vector2.ONE
	paper_rig.rotation_degrees = 0.0
	_set_alpha(paper_rig, 1.0)

	shadow.position = shadow_home_position
	_set_alpha(shadow, 0.0)

	name_label.text = ""
	_set_alpha(name_label, 1.0)

	stamp.position = stamp_home_position
	stamp.scale = Vector2.ONE
	stamp.rotation_degrees = 0.0
	_set_alpha(stamp, 0.0)

	continue_hint.visible = true
	_set_alpha(continue_hint, 0.0)

	# Offer 后的报到日内心独白。
	report_day_stage.visible = false
	_set_alpha(report_day_stage, 0.0)
	_set_alpha(report_first_line, 0.0)
	_set_alpha(report_accent, 0.0)
	_set_alpha(report_second_line, 0.0)
	_set_alpha(report_continue_hint, 0.0)

	# Label 直接在主画布渲染，Shader 只根据屏幕纵坐标修改透明度。
	if text_material != null:
		_set_text_reveal(shader_hidden_value)
		_set_alpha(native_text, 1.0)
	else:
		_set_alpha(native_text, 0.0)


# =========================================================
# 主播放流程
# =========================================================
func _play_offer_sequence() -> void:
	await _play_date_intro()
	await _transition_to_offer()
	await _drop_offer_paper()

	# 先打出“亲爱的 玩家名”
	await _type_offer_greeting()

	# 再用 Shader 从上到下展开 Offer 原生正文
	await _reveal_offer_text()

	# 只有录用信盖章；拒信保持正式信函样式，不展示录用章。
	if is_hired:
		await _stamp_offer()
	await _show_continue_hint()

	sequence_finished = true
	
	
	

# =========================================================
# 第一阶段：日期
# =========================================================

func _play_date_intro() -> void:
	var appear_tween := create_tween()
	appear_tween.set_parallel(true)

	appear_tween.tween_property(
		date_root,
		"position",
		date_home_position,
		date_fade_duration
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	appear_tween.tween_property(
		date_root,
		"modulate:a",
		1.0,
		date_fade_duration
	)

	await appear_tween.finished
	await _wait(0.18)

	# Mon → 月 → 日属于同一段连续打字。
	# 声音只在开头播放一次，中间不会重启。
	if typing_audio.stream != null:
		typing_audio.play()

	await _type_into_label(
		weekday_value,
		weekday_text,
		date_type_speed
	)

	await _pulse_date_card(weekday_card)
	await _wait(date_item_interval)

	await _type_into_label(
		month_value,
		month_text,
		date_type_speed
	)

	await _pulse_date_card(month_card)
	await _wait(date_item_interval)

	await _type_into_label(
		day_value,
		day_text,
		date_type_speed
	)

	# 日期文字全部打完，进入后续动画前停止。
	typing_audio.stop()

	await _pulse_date_card(day_card)
	await _wait(date_hold_duration)


func _pulse_date_card(card: Control) -> void:
	var tween := create_tween()

	tween.tween_property(
		card,
		"scale",
		Vector2(1.06, 1.06),
		0.08
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	tween.tween_property(
		card,
		"scale",
		Vector2.ONE,
		0.13
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	await tween.finished


# =========================================================
# 第二阶段：从日期切换到 Offer
# =========================================================

func _transition_to_offer() -> void:
	typing_audio.stop()
	
	var transition_tween := create_tween()
	transition_tween.set_parallel(true)

	# 日期向后缩小并上移。
	transition_tween.tween_property(
		date_root,
		"position",
		date_home_position + Vector2(0.0, -22.0),
		transition_duration
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)

	transition_tween.tween_property(
		date_root,
		"scale",
		Vector2(0.94, 0.94),
		transition_duration
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)

	transition_tween.tween_property(
		date_root,
		"modulate:a",
		0.0,
		transition_duration * 0.85
	)

	# 背景压暗，突出 Offer。
	transition_tween.tween_property(
		dimmer,
		"modulate:a",
		0.53,
		transition_duration
	)

	await transition_tween.finished

	date_root.visible = false
	await _wait(0.08)


# =========================================================
# 第三阶段：Offer 落下
# =========================================================

func _drop_offer_paper() -> void:
	MusicManager.cue("paper")
	offer_stage.visible = true

	paper_rig.position = paper_home_position + Vector2(0.0, -paper_drop_distance)
	paper_rig.scale = Vector2(0.92, 0.92)
	paper_rig.rotation_degrees = -2.8
	_set_alpha(paper_rig, 0.0)

	shadow.position = shadow_home_position + Vector2(0.0, 18.0)
	_set_alpha(shadow, 0.0)

	# 第一段：从上方落下，稍微越过最终位置。
	var drop_tween := create_tween()
	drop_tween.set_parallel(true)

	drop_tween.tween_property(
		paper_rig,
		"position",
		paper_home_position + Vector2(0.0, 13.0),
		paper_drop_duration
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	drop_tween.tween_property(
		paper_rig,
		"scale",
		Vector2(1.018, 1.018),
		paper_drop_duration
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	drop_tween.tween_property(
		paper_rig,
		"rotation_degrees",
		0.65,
		paper_drop_duration
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	drop_tween.tween_property(
		paper_rig,
		"modulate:a",
		1.0,
		0.18
	)

	drop_tween.tween_property(
		shadow,
		"modulate:a",
		0.34,
		paper_drop_duration
	)

	drop_tween.tween_property(
		shadow,
		"position",
		shadow_home_position + Vector2(0.0, 7.0),
		paper_drop_duration
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	await drop_tween.finished

	# 第二段：纸张轻微回弹到最终位置。
	var settle_tween := create_tween()
	settle_tween.set_parallel(true)

	settle_tween.tween_property(
		paper_rig,
		"position",
		paper_home_position,
		0.22
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	settle_tween.tween_property(
		paper_rig,
		"scale",
		Vector2.ONE,
		0.22
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	settle_tween.tween_property(
		paper_rig,
		"rotation_degrees",
		0.0,
		0.22
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	settle_tween.tween_property(
		shadow,
		"position",
		shadow_home_position,
		0.22
	)

	settle_tween.tween_property(
		shadow,
		"modulate:a",
		0.24,
		0.22
	)

	await settle_tween.finished
	await _wait(0.18)


# =========================================================
# 第四阶段：原生正文 Shader 展开
# =========================================================
func _reveal_offer_text() -> void:
	# 正文出现时不允许残留任何 typing 声音。
	typing_audio.stop()
	name_type_audio.stop()

	if text_material != null:
		_update_text_reveal_bounds()
		var reveal_tween := create_tween()
		reveal_tween.tween_method(
			Callable(self, "_set_text_reveal"),
			shader_hidden_value,
			shader_visible_value,
			text_reveal_duration
		).set_trans(Tween.TRANS_LINEAR)

		await reveal_tween.finished
	else:
		var fade_tween := create_tween()
		fade_tween.tween_property(
			native_text,
			"modulate:a",
			1.0,
			text_reveal_duration
		).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

		await fade_tween.finished

	await _wait(0.25)


func _set_text_reveal(value: float) -> void:
	if text_material == null:
		return

	text_material.set_shader_parameter(&"reveal", value)


# =========================================================
# 第五阶段：玩家名字
# =========================================================
func _type_offer_greeting() -> void:
	var player_name := _get_player_name()
	var greeting_text := name_format % player_name

	# “亲爱的 XXX”是一整段连续打字，声音只播放一次。
	if name_type_audio.stream != null:
		name_type_audio.play()

	await _type_into_label(
		name_label,
		greeting_text,
		name_type_speed
	)

	name_type_audio.stop()
	await _wait(0.28)

func _get_player_name() -> String:
	var global_node := get_node_or_null("/root/Global")

	if global_node != null:
		if global_node.has_method("get_player_name"):
			return String(global_node.call("get_player_name"))
		var value = global_node.get("player_name")

		if value != null:
			var player_name := str(value).strip_edges()

			if not player_name.is_empty():
				return player_name

	return fallback_player_name


# =========================================================
# 第六阶段：盖章
# =========================================================

func _stamp_offer() -> void:
	MusicManager.cue("stamp")
	stamp.position = stamp_home_position + Vector2(-7.0, -24.0)
	stamp.scale = Vector2(1.65, 1.65)
	stamp.rotation_degrees = -9.0
	_set_alpha(stamp, 0.0)

	var prepare_tween := create_tween()
	prepare_tween.set_parallel(true)

	prepare_tween.tween_property(
		stamp,
		"modulate:a",
		1.0,
		0.06
	)

	prepare_tween.tween_property(
		stamp,
		"position",
		stamp_home_position + Vector2(0.0, -5.0),
		0.10
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	prepare_tween.tween_property(
		stamp,
		"scale",
		Vector2(1.18, 1.18),
		0.10
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	prepare_tween.tween_property(
		stamp,
		"rotation_degrees",
		-2.0,
		0.10
	)

	await prepare_tween.finished

	# 印章真正落下的瞬间播放声音。
	if stamp_audio.stream != null:
		stamp_audio.pitch_scale = randf_range(0.96, 1.03)
		stamp_audio.play()

	var impact_tween := create_tween()
	impact_tween.set_parallel(true)

	impact_tween.tween_property(
		stamp,
		"position",
		stamp_home_position,
		0.075
	).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)

	impact_tween.tween_property(
		stamp,
		"scale",
		Vector2(0.88, 0.88),
		0.075
	).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)

	impact_tween.tween_property(
		stamp,
		"rotation_degrees",
		1.0,
		0.075
	)

	impact_tween.tween_property(
		paper_rig,
		"position",
		paper_home_position + Vector2(0.0, 4.0),
		0.075
	)

	await impact_tween.finished

	# 印章回弹。
	var rebound_tween := create_tween()
	rebound_tween.set_parallel(true)

	rebound_tween.tween_property(
		stamp,
		"scale",
		Vector2(1.045, 1.045),
		0.11
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	rebound_tween.tween_property(
		stamp,
		"rotation_degrees",
		-0.35,
		0.11
	)

	rebound_tween.tween_property(
		paper_rig,
		"position",
		paper_home_position,
		0.11
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	await rebound_tween.finished

	var final_tween := create_tween()
	final_tween.set_parallel(true)

	final_tween.tween_property(
		stamp,
		"scale",
		Vector2.ONE,
		0.13
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	final_tween.tween_property(
		stamp,
		"rotation_degrees",
		0.0,
		0.13
	)

	await final_tween.finished

	# 很轻的纸张震动，让盖章更有落点。
	var shake_tween := create_tween()

	shake_tween.tween_property(
		paper_rig,
		"position",
		paper_home_position + Vector2(2.0, 0.0),
		0.035
	)

	shake_tween.tween_property(
		paper_rig,
		"position",
		paper_home_position + Vector2(-1.5, 0.0),
		0.045
	)

	shake_tween.tween_property(
		paper_rig,
		"position",
		paper_home_position,
		0.055
	)

	await shake_tween.finished
	await _wait(0.30)


# =========================================================
# 第七阶段：继续提示
# =========================================================

func _show_continue_hint() -> void:
	var appear_tween := create_tween()

	appear_tween.tween_property(
		continue_hint,
		"modulate:a",
		0.82,
		0.35
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	await appear_tween.finished

	hint_tween = create_tween()
	hint_tween.set_loops()

	hint_tween.tween_property(
		continue_hint,
		"modulate:a",
		0.38,
		0.72
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	hint_tween.tween_property(
		continue_hint,
		"modulate:a",
		0.82,
		0.72
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


# =========================================================
# 第八阶段：Offer 后的报到日内心独白
# =========================================================

func _show_report_day_copy() -> void:
	if report_day_transitioning or report_day_ready:
		return

	report_day_transitioning = true
	report_day_stage.visible = true
	_set_alpha(report_day_stage, 0.0)
	_set_alpha(report_first_line, 0.0)
	_set_alpha(report_accent, 0.0)
	_set_alpha(report_second_line, 0.0)
	_set_alpha(report_continue_hint, 0.0)

	var stage_tween := create_tween()
	stage_tween.set_parallel(true)
	stage_tween.tween_property(
		offer_stage,
		"modulate:a",
		0.0,
		report_transition_duration
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	stage_tween.tween_property(
		report_day_stage,
		"modulate:a",
		1.0,
		report_transition_duration
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)

	await stage_tween.finished
	offer_stage.visible = false

	var first_line_tween := create_tween()
	first_line_tween.set_parallel(true)
	first_line_tween.tween_property(
		report_first_line,
		"modulate:a",
		1.0,
		report_line_fade_duration
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	first_line_tween.tween_property(
		report_accent,
		"modulate:a",
		0.72,
		report_line_fade_duration
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	await first_line_tween.finished
	await _wait(report_line_interval)

	var second_line_tween := create_tween()
	second_line_tween.tween_property(
		report_second_line,
		"modulate:a",
		1.0,
		report_line_fade_duration
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	await second_line_tween.finished
	await _wait(0.25)

	var hint_appear_tween := create_tween()
	hint_appear_tween.tween_property(
		report_continue_hint,
		"modulate:a",
		0.82,
		0.3
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await hint_appear_tween.finished

	report_hint_tween = create_tween()
	report_hint_tween.set_loops()
	report_hint_tween.tween_property(
		report_continue_hint,
		"modulate:a",
		0.38,
		0.72
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	report_hint_tween.tween_property(
		report_continue_hint,
		"modulate:a",
		0.82,
		0.72
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	report_day_transitioning = false
	report_day_ready = true

# =========================================================
# 通用打字
# =========================================================

func _type_into_label(
	label: Label,
	full_text: String,
	speed: float
) -> void:
	is_typing = true
	skip_typing = false

	label.text = ""

	for index in range(full_text.length()):
		if skip_typing:
			label.text = full_text
			break

		label.text = full_text.substr(0, index + 1)
		await get_tree().create_timer(speed).timeout

	label.text = full_text

	is_typing = false
	skip_typing = false


# =========================================================
# 输入
# =========================================================

func _input(event: InputEvent) -> void:
	if not _is_continue_input(event):
		return

	get_viewport().set_input_as_handled()

	# 打字过程中点击或按 Space：
	# 立即显示当前这一段的全部文字。
	if is_typing:
		skip_typing = true
		return

	# 报到日文字显示完成后，再进入角色创建。
	if report_day_ready:
		report_day_ready = false

		if report_hint_tween != null:
			report_hint_tween.kill()
			report_hint_tween = null

		finished.emit()
		_transition_to_character_creator()
		return

	# 录用信进入报到日转场；拒信结束后返回主菜单。
	if sequence_finished:
		sequence_finished = false

		if hint_tween != null:
			hint_tween.kill()
			hint_tween = null

		if not is_hired:
			_transition_to_main_menu()
			return

		_show_report_day_copy()


func _transition_to_main_menu() -> void:
	if transition_started:
		return

	transition_started = true
	# 拒信结束后不进入角色创建/入职剧情，也不额外触发自动存档。
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)


func _transition_to_character_creator() -> void:
	if transition_started:
		return

	transition_started = true
	SceneManager.change_scene(
		"02",
		CHARACTER_CREATOR_SCENE,
		{
			"pattern": "fade",
			"speed": 0.5,
			"color": Color.html("#000000")
		}
	)
	


func _is_continue_input(event: InputEvent) -> bool:
	if event is InputEventKey:
		return event.pressed and not event.echo and event.keycode == KEY_SPACE

	if event is InputEventMouseButton:
		return event.pressed and event.button_index == MOUSE_BUTTON_LEFT

	return false


# =========================================================
# 工具函数
# =========================================================

func _set_alpha(item: CanvasItem, alpha: float) -> void:
	var current_modulate := item.modulate
	current_modulate.a = alpha
	item.modulate = current_modulate


func _wait(duration: float) -> void:
	if duration <= 0.0:
		return

	await get_tree().create_timer(duration).timeout

extends Control

const SPEAKER_NAME_PALETTE := preload("res://scripts/ui/speaker_name_palette.gd")
const CINEMATIC_WIPE := preload("res://scripts/ui/cinematic_wipe.gd")

## 入职剧情第三幕：电话、楼层导览、回家邮件与成员档案。
## 设计分辨率 1152 × 648；场景完全自洽，不负责跳转到其他场景。

signal next_requested
signal archive_prompt_decided(action: String)
signal archive_closed
signal sequence_finished

@export_range(0.005, 0.2, 0.005) var type_speed := 0.028
@export_range(40, 140, 1) var narration_page_length := 82
@export_range(30, 120, 1) var dialogue_page_length := 68

const BASE_SIZE := Vector2(1152.0, 648.0)
const NEXT_SCENE := "res://scenes/剧情/day_01.tscn"

const FONT: FontFile = preload("res://Asset/front/1.ttf")
const BACKGROUND_TEXTURES := {
	"lounge": preload("res://Asset/background/intro_02/休息室.png"),
	"corridor": preload("res://Asset/background/intro_02/走廊.png"),
	"cafeteria": preload("res://Asset/background/intro_03/食堂.png"),
	"exterior": preload("res://Asset/background/intro_03/公司大楼外景_傍晚.jpg"),
	"home": preload("res://Asset/background/intro_03/家_晚_亮.png"),
	"home_dark": preload("res://Asset/background/intro_03/家_晚.png")
}

const FOLDER_IDS: Array[String] = ["A", "B", "C", "D", "E"]
const STORY := [
	{
		"kind": "narration",
		"text": "姜恩彩大概也觉得介绍环节可以到此为止了。"
	},
	{
		"kind": "narration",
		"text": "她的手从皮包里抽出来，指尖刚按下锁屏键想看眼时间，手机冷不丁地震了。"
	},
	{"kind": "event", "name": "phone_vibrate"},
	{
		"kind": "narration",
		"text": "“嗡、嗡。”闷哑的震动声贴着她的掌心传来。百叶窗的碎光扫过屏幕，上面亮起一串没存名字的号码。"
	},
	{
		"kind": "narration",
		"text": "她划开接听的动作干脆利落，可手机贴到耳边的瞬间，那股连头发丝都绷紧的职场节奏，忽然就松了。"
	},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "嗯，知道。"},
	{
		"kind": "narration",
		"text": "她转了半个身，半背对着沙发。声音压低了半个八度，刚才在电梯里那股子念备忘录的冷硬，被什么东西不动声色地化开了。"
	},
	{
		"kind": "narration",
		"text": "她空出只手，无意识地将一绺碎发别到耳后，肩头的线条也跟着微微往下沉了沉。"
	},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "……嗯，还没完，快了。"},
	{
		"kind": "narration",
		"text": "你站在离她两步远的地方，听不清电话那头的内容。空调风口正咝咝吐着冷气。"
	},
	{"kind": "event", "name": "mystery_voice"},
	{
		"kind": "narration",
		"text": "就在她停顿换气的间隙，一小截男声顺着听筒的缝隙漏了出来。很轻，几乎只有一个尾音的残片。"
	},
	{
		"kind": "narration",
		"text": "但这音色出奇地抓耳，像是一根极其熟悉的弦在脑子里轻轻拨了一下。"
	},
	{
		"kind": "narration",
		"text": "你偏了偏头，下意识地想去辨认。可姜恩彩余光一扫，立刻把手机换到了另一侧耳朵，身子也顺势转了回来。"
	},
	{
		"kind": "dialogue",
		"speaker": "姜恩彩",
		"text": "行了，你们自己先互相熟悉一下。"
	},
	{
		"kind": "narration",
		"text": "她切回了那个雷厉风行的语调，但眼角那点没来得及收干净的柔和，还是透露了一丝不属于工作的温度。"
	},
	{
		"kind": "dialogue",
		"speaker": "姜恩彩",
		"text": "群我拉好了，有事儿直接在群里喊我。你们先熟悉熟悉，我有点事得先走。"
	},
	{
		"kind": "narration",
		"text": "没给任何人接话的空当，她随意地朝屋里抬了下手算作告别，转身推门。"
	},
	{"kind": "event", "name": "departure"},
	{
		"kind": "narration",
		"text": "高跟鞋“笃、笃”地敲着光洁的地板，脚步声明显比领你穿过走廊时轻快。门板向外拉开，走廊里那股掺着人工柠檬味的空气重新倒灌进来。"
	},
	{
		"kind": "narration",
		"text": "就在门缝即将撞上的最后一秒，电话里的人似乎又说了句什么。这次漏出来的声音清晰了一点，混着一声极其短暂的轻笑——"
	},
	{"kind": "event", "name": "laugh_and_slam"},
	{"kind": "event", "name": "ice_clink"},
	{
		"kind": "narration",
		"text": "走廊里的脚步声迅速远去。身后的茶几上传来一声冰块撞击杯壁的轻响。你转过身，对上了屋子里五道重新聚焦的视线。"
	},
	{
		"kind": "narration",
		"text": "接下来的时间，练习生们给你简单介绍了公司布局。"
	},
	{"kind": "event", "name": "tour_start"},
	{"kind": "event", "name": "tour_floor", "floor": "15"},
	{
		"kind": "narration",
		"text": "你们当前所在的15楼，是他们五个出道预备役的固定活动区域。"
	},
	{"kind": "event", "name": "tour_floor", "floor": "09-14"},
	{
		"kind": "narration",
		"text": "其他练习生则在9—14层训练。"
	},
	{"kind": "event", "name": "tour_floor", "floor": "16-18"},
	{
		"kind": "narration",
		"text": "16—18楼集中储存服装、器材和各种活动物料，也是你以后少不了来回跑的地方。"
	},
	{"kind": "event", "name": "tour_floor", "floor": "19"},
	{
		"kind": "narration",
		"text": "至于19楼，则是艺人经纪部所在。你的固定工位和姜恩彩的办公室都在那里。"
	},
	{"kind": "event", "name": "tour_floor", "floor": "22"},
	{
		"kind": "narration",
		"text": "介绍到22楼时，几个人明显眼神放光：“食堂！”"
	},
	{
		"kind": "narration",
		"text": "至于其他楼层，他们只是摆了摆手。大家都没权限。"
	},
	{"kind": "event", "name": "tour_end"},
	{
		"kind": "background",
		"target": "exterior",
		"title": "MIMEOW ENTERTAINMENT",
		"subtitle": "傍晚 · 下班时间"
	},
	{
		"kind": "narration",
		"text": "离开公司时，天色已经暗了下来。一整天的时间，你几乎都花在了认路上。"
	},
	{
		"kind": "background",
		"target": "home",
		"title": "HOME",
		"subtitle": "夜晚",
		"duration": 3.60
	},
	{
		"kind": "narration",
		"text": "回到家，你踢掉鞋，整个人陷进沙发，开始揉按发酸发胀的脚背。"
	},
	{"kind": "event", "name": "home_darken"},
	{
		"kind": "narration",
		"text": "困意一点点漫上来，你正准备任由自己睡过去，脑海里却忽然闪过姜恩彩的脸。"
	},
	{"kind": "event", "name": "drowsy_blink"},
	{"kind": "event", "name": "mail_ping"},
	{"kind": "narration", "text": "呀，邮件！"},
	{
		"kind": "narration",
		"text": "首先，你查收了成员们的档案。"
	},
	{"kind": "event", "name": "archive_unlock"},
	{
		"kind": "narration",
		"text": "然后，你看了看日程表。日程表并没有你想象的那么复杂，反而按部就班，复制粘贴般地机械。"
	},
	{
		"kind": "narration",
		"text": "练习生们每天上午10:30—12:30进行集中训练，课程内容将根据阶段安排，在舞蹈、声乐、镜头表现等项目之间轮换。"
	},
	{
		"kind": "narration",
		"text": "中午统一休息一个半小时，然后就是一直持续到18:30的下午专项训练。所有练习生原则上不得缺席。"
	},
	{
		"kind": "narration",
		"text": "而你的工作时间则从每天上午9:00开始，下班时间不定，且需随时待命。"
	},
	{
		"kind": "narration",
		"text": "作为经纪助理，你的首要任务是陪伴成员的训练日常。与此同时，大量日常事务正等着你处理——"
	},
	{
		"kind": "narration",
		"text": "整理艺人资料、录入训练记录、跟进邮件往来、协助制作行程文件、对接各部门需求，以及处理经纪人临时交办的各项工作……总之，需随时保持机动状态。"
	},
	{"kind": "narration", "text": "加油吧……{player_name}！"},
	{"kind": "event", "name": "ending"}
]

var world: Control
var background_clip: Control
var background_current: TextureRect
var background_next: TextureRect
var mood_overlay: ColorRect
var manager_portrait: TextureRect
var choi_portrait: TextureRect
var speaker_portraits: Dictionary = {}
var impact_root: Control

var narration_box: TextureRect
var narration_body: RichTextLabel
var dialogue_box: TextureRect
var dialogue_body: RichTextLabel
var dialogue_speaker: Label
var hint: Label

var floor_panel: Panel
var floor_rows: Dictionary = {}
var floor_statuses: Dictionary = {}

var location_card: Panel
var location_company_copy: Control
var location_home_copy: Control
var schedule_chip: Panel

var email_card: Panel
var email_open_button: Button
var email_later_button: Button
var email_stamp_texture: TextureRect
var email_stamp_base_position := Vector2.ZERO
var email_stamp_tween: Tween

var archive_quick_layer: TextureRect
var archive_quick_button: Button
var archive_overlay: Control
var archive_background: ColorRect
var archive_detail_backdrop: TextureRect
var archive_index_root: Control
var archive_detail_root: Control
var archive_back_button: TextureButton
var archive_close_button: TextureButton
var archive_folder_layers: Dictionary = {}
var archive_folder_buttons: Dictionary = {}
var archive_folder_tweens: Dictionary = {}
var archive_detail_groups: Dictionary = {}
var archive_detail_layers: Array[TextureRect] = []

var fade_overlay: ColorRect
var drowsy_overlay: ColorRect
var drowsy_material: ShaderMaterial
var ending_stage: Control
var ending_first_line: Label
var ending_accent: ColorRect
var ending_second_line: Label

var _current_background_key := "lounge"
var _typing := false
var _skip_typing := false
var _waiting_for_advance := false
var _advance_buffered := false
var _input_locked := false
var _last_input_time := -1000
var _archive_open := false
var _archive_mode := "index"
var _archive_hover_id := ""
var _archive_unlocked := false
var _archive_prompt_ready := false
var _active_detail_id := ""
var _story_finished := false
var _transition_started := false


func _ready() -> void:
	_build_scene()
	preload("res://scripts/ui/story_frame.gd").pair(
		narration_box, narration_body, dialogue_box, dialogue_body, dialogue_speaker, hint,
		self, func(): next_requested.emit()
	)
	_prepare_scene()
	call_deferred("_run_story")


func _process(_delta: float) -> void:
	if not _archive_open or _archive_mode != "detail":
		return

	var normalized := get_local_mouse_position() / BASE_SIZE
	var offset := (normalized - Vector2(0.5, 0.5)) * Vector2(10.0, 7.0)
	for index in range(archive_detail_layers.size()):
		var layer := archive_detail_layers[index]
		if is_instance_valid(layer):
			var strength := 0.22 + float(index) * 0.18
			layer.position = layer.position.lerp(offset * strength, 0.075)


func _input(event: InputEvent) -> void:
	# Pointer events can be consumed by a visible Control before _unhandled_input.
	# Route story clicks here, while leaving actual archive controls exclusive.
	if not (event is InputEventMouseButton or event is InputEventScreenTouch):
		return
	if _archive_open or _archive_prompt_ready or _pointer_hits_archive_button(event):
		return
	_handle_story_advance(event)


func _unhandled_input(event: InputEvent) -> void:
	if _archive_open:
		if event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			if _archive_mode == "detail":
				_back_to_archive_index()
			else:
				_close_archive()
		return

	# Pointer events were already routed in _input, before GUI consumption.
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		return
	_handle_story_advance(event)


func _handle_story_advance(event: InputEvent) -> void:
	if _input_locked or not _is_advance_event(event):
		return

	var now := Time.get_ticks_msec()
	if now - _last_input_time < 120:
		return
	_last_input_time = now
	get_viewport().set_input_as_handled()

	if _typing:
		_skip_typing = true
	elif _waiting_for_advance:
		next_requested.emit()
	else:
		_advance_buffered = true


func _pointer_hits_archive_button(event: InputEvent) -> bool:
	if not _archive_unlocked or archive_quick_button == null:
		return false
	if not archive_quick_button.is_visible_in_tree():
		return false
	var pointer_position := Vector2.ZERO
	if event is InputEventMouseButton:
		pointer_position = (event as InputEventMouseButton).position
	elif event is InputEventScreenTouch:
		pointer_position = (event as InputEventScreenTouch).position
	return archive_quick_button.get_global_rect().has_point(pointer_position)


func _is_advance_event(event: InputEvent) -> bool:
	if event is InputEventMouseButton:
		return event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if event is InputEventScreenTouch:
		return event.pressed
	return event.is_action_pressed("ui_accept")


func _build_scene() -> void:
	world = Control.new()
	world.name = &"World"
	world.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(world)
	_full_rect(world)

	background_clip = Control.new()
	background_clip.name = &"BackgroundClip"
	background_clip.clip_contents = true
	background_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world.add_child(background_clip)
	_full_rect(background_clip)

	background_current = _make_texture_rect(
		BACKGROUND_TEXTURES["lounge"],
		background_clip
	)
	background_current.name = &"BackgroundCurrent"
	background_current.pivot_offset = BASE_SIZE * 0.5

	background_next = _make_texture_rect(null, background_clip)
	background_next.name = &"BackgroundNext"
	background_next.pivot_offset = BASE_SIZE * 0.5
	background_next.hide()

	mood_overlay = ColorRect.new()
	mood_overlay.name = &"MoodOverlay"
	mood_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mood_overlay.color = Color(0.03, 0.05, 0.10, 0.06)
	background_clip.add_child(mood_overlay)
	_full_rect(mood_overlay)

	manager_portrait = get_node("姜恩彩人物立绘") as TextureRect
	choi_portrait = get_node("崔艺珍人物立绘") as TextureRect
	speaker_portraits = {
		"姜恩彩": manager_portrait,
		"崔艺珍": choi_portrait
	}
	dialogue_box = get_node("姜恩彩对话框") as TextureRect
	dialogue_body = get_node("姜恩彩对话框/对话内容") as RichTextLabel

	_build_dialogue_ui()
	_build_floor_guide()
	_build_location_ui()
	_build_email_ui()
	_build_archive_ui()
	impact_root = get_node("特效容器") as Control
	_build_drowsy_overlay()
	fade_overlay = get_node("转场遮罩") as ColorRect
	_build_ending_ui()


func _build_drowsy_overlay() -> void:
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;

uniform float amount : hint_range(0.0, 1.0) = 0.0;
uniform float blink : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float vignette = smoothstep(0.32, 1.02, length(p * vec2(0.72, 1.0)));
	float lid_edge = 1.0 - blink * 0.92;
	float eyelids = smoothstep(lid_edge, lid_edge + 0.18, abs(p.y));
	float darkness = clamp(vignette * amount * 0.78 + eyelids * blink, 0.0, 0.86);
	COLOR = vec4(0.012, 0.010, 0.018, darkness);
}
"""
	drowsy_material = ShaderMaterial.new()
	drowsy_material.shader = shader
	drowsy_material.set_shader_parameter("amount", 0.0)
	drowsy_material.set_shader_parameter("blink", 0.0)

	drowsy_overlay = get_node("困倦遮罩") as ColorRect
	drowsy_overlay.material = drowsy_material


func _build_ending_ui() -> void:
	ending_stage = get_node("报到日结尾") as Control
	ending_first_line = get_node("报到日结尾/主标题") as Label
	ending_accent = get_node("报到日结尾/粉色分隔线") as ColorRect
	ending_second_line = get_node("报到日结尾/副标题") as Label


func _build_dialogue_ui() -> void:
	narration_box = get_node("旁白框") as TextureRect
	narration_body = get_node("旁白框/旁白内容") as RichTextLabel
	hint = get_node("继续提示") as Label
	dialogue_speaker = get_node("姜恩彩对话框/姜恩彩名字") as Label
	dialogue_speaker.add_theme_color_override(
		"font_color",
		SPEAKER_NAME_PALETTE.color_for("姜恩彩")
	)


func _build_floor_guide() -> void:
	floor_panel = get_node("楼层指南") as Panel
	floor_rows.clear()
	floor_statuses.clear()
	var row_names := {
		"22": "楼层22",
		"19": "楼层19",
		"16-18": "楼层16-18",
		"15": "楼层15",
		"09-14": "楼层09-14"
	}
	for floor_id in row_names:
		var row := floor_panel.get_node(String(row_names[floor_id])) as Panel
		floor_rows[floor_id] = {
			"panel": row,
			"selection": row.get_node("选中框") as Panel,
			"base_position": row.position
		}
		floor_statuses[floor_id] = floor_panel.get_node("当前定位%s" % floor_id) as Label


func _build_location_ui() -> void:
	location_card = get_node("地点卡") as Panel
	location_company_copy = get_node("地点卡/公司文案") as Control
	location_home_copy = get_node("地点卡/家文案") as Control
	schedule_chip = get_node("日程便签") as Panel


func _build_email_ui() -> void:
	email_card = get_node("邮件弹窗") as Panel
	email_open_button = get_node("邮件弹窗/查看档案") as Button
	email_later_button = get_node("邮件弹窗/继续阅读") as Button
	email_stamp_texture = get_node("邮件弹窗/新邮件印章/TextureRect") as TextureRect
	email_stamp_base_position = email_stamp_texture.position
	archive_quick_layer = get_node("档案快捷图标") as TextureRect
	archive_quick_button = get_node("档案快捷按钮") as Button
	email_open_button.pressed.connect(_on_archive_prompt_open)
	email_later_button.pressed.connect(_on_archive_prompt_later)
	archive_quick_button.pressed.connect(_on_quick_archive_pressed)
	archive_quick_button.mouse_entered.connect(_on_quick_archive_hover.bind(true))
	archive_quick_button.mouse_exited.connect(_on_quick_archive_hover.bind(false))


func _build_archive_ui() -> void:
	archive_overlay = get_node("档案界面") as Control
	archive_background = get_node("档案界面/纯黑背景") as ColorRect
	archive_detail_backdrop = get_node("档案界面/详情背景") as TextureRect
	archive_index_root = get_node("档案界面/目录") as Control
	archive_detail_root = get_node("档案界面/详情") as Control
	archive_close_button = get_node("档案界面/关闭") as TextureButton
	archive_back_button = get_node("档案界面/返回档案") as TextureButton
	archive_folder_layers.clear()
	archive_folder_buttons.clear()
	archive_detail_groups.clear()
	for character_id in FOLDER_IDS:
		var folder_layer := archive_index_root.get_node("Folder%s" % character_id) as TextureRect
		var hitbox := archive_index_root.get_node("Hit%s" % character_id) as Button
		archive_folder_layers[character_id] = folder_layer
		archive_folder_buttons[character_id] = hitbox
		archive_detail_groups[character_id] = archive_detail_root.get_node(character_id) as Control
		hitbox.mouse_entered.connect(_on_folder_hovered.bind(character_id))
		hitbox.mouse_exited.connect(_on_folder_unhovered.bind(character_id))
		hitbox.pressed.connect(_on_folder_pressed.bind(character_id))
	archive_close_button.pressed.connect(_close_archive)
	archive_back_button.pressed.connect(_back_to_archive_index)


func _prepare_scene() -> void:
	set_process(true)
	narration_box.hide()
	dialogue_box.hide()
	hint.hide()
	floor_panel.hide()
	location_card.hide()
	schedule_chip.hide()
	email_card.hide()
	archive_quick_layer.hide()
	archive_quick_button.hide()
	archive_overlay.hide()
	archive_detail_root.hide()
	archive_back_button.hide()
	ending_stage.hide()
	ending_stage.modulate = Color.WHITE
	ending_first_line.modulate = Color(1, 1, 1, 0)
	ending_accent.modulate = Color(1, 1, 1, 0)
	ending_second_line.modulate = Color(1, 1, 1, 0)

	manager_portrait.hide()
	manager_portrait.modulate = Color.WHITE
	choi_portrait.hide()
	choi_portrait.modulate = Color.WHITE
	drowsy_overlay.show()
	drowsy_material.set_shader_parameter("amount", 0.0)
	drowsy_material.set_shader_parameter("blink", 0.0)

	fade_overlay.show()
	fade_overlay.modulate = Color.WHITE


func _run_story() -> void:
	await _opening_transition()

	for beat in STORY:
		var kind := String(beat["kind"])
		match kind:
			"narration":
				await _show_narration_pages(
					_resolve_story_text(String(beat["text"]))
				)
			"dialogue":
				await _show_dialogue_pages(
					String(beat["speaker"]),
					_resolve_story_text(String(beat["text"]))
				)
			"background":
				await _switch_background(
					String(beat["target"]),
					float(beat.get("duration", 0.72)),
					String(beat.get("title", "")),
					String(beat.get("subtitle", ""))
				)
			"event":
				await _run_story_event(beat)


func _run_story_event(beat: Dictionary) -> void:
	match String(beat["name"]):
		"phone_vibrate":
			await _phone_vibrate()
		"mystery_voice":
			await _mystery_voice()
		"phone_shift":
			await _phone_shift()
		"departure":
			await _departure_sequence()
		"laugh_and_slam":
			await _laugh_and_slam()
		"ice_clink":
			await _ice_clink()
		"tour_start":
			await _start_floor_tour()
		"tour_floor":
			await _focus_floor(String(beat["floor"]))
		"tour_end":
			await _end_floor_tour()
		"mail_ping":
			await _mail_ping()
		"drowsy_blink":
			await _drowsy_blink()
		"home_darken":
			await _transition_home_to_night()
		"archive_unlock":
			await _show_archive_unlock()
		"schedule_header":
			await _show_schedule_chip()
		"ending":
			await _ending_transition()


func _opening_transition() -> void:
	_input_locked = true
	# 正常主线由全局方向幕布揭场；本地淡入只留给单独调试本场景。
	if SceneManager.is_transitioning:
		fade_overlay.modulate.a = 0.0
		fade_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# Polling avoids a missed-signal deadlock if a very fast transition finishes
		# between scene setup and this deferred coroutine reaching its await.
		while SceneManager.is_transitioning:
			await get_tree().process_frame
		fade_overlay.hide()
		_input_locked = false
		return
	var opening := create_tween()
	opening.set_parallel(true)
	opening.set_trans(Tween.TRANS_QUAD)
	opening.set_ease(Tween.EASE_OUT)
	opening.tween_property(fade_overlay, "modulate:a", 0.0, 0.85)
	await opening.finished
	fade_overlay.hide()
	_input_locked = false


func _show_narration_pages(text: String) -> void:
	_hide_speaker_portraits()
	dialogue_box.hide()
	narration_box.show()
	for page in _paginate(text, narration_page_length):
		await _type_and_wait(narration_body, page)


func _show_dialogue_pages(speaker: String, text: String) -> void:
	_hide_speaker_portraits()
	var portrait := speaker_portraits.get(speaker) as TextureRect
	if portrait != null:
		portrait.modulate = Color.WHITE
		portrait.show()
	dialogue_speaker.text = Global.get_character_name(speaker)
	dialogue_speaker.add_theme_color_override(
		"font_color",
		SPEAKER_NAME_PALETTE.color_for(Global.get_character_name(speaker))
	)
	narration_box.hide()
	dialogue_box.show()
	for page in _paginate(text, dialogue_page_length):
		await _type_and_wait(dialogue_body, page)


func _hide_speaker_portraits() -> void:
	for portrait_value in speaker_portraits.values():
		var portrait := portrait_value as TextureRect
		if portrait != null:
			portrait.hide()


func _type_and_wait(label: RichTextLabel, text: String) -> void:
	hint.hide()
	label.text = text
	label.visible_characters = 0
	_skip_typing = false
	_typing = true

	var total_characters := text.length()
	var duration := maxf(type_speed * float(total_characters), 0.01)
	var typing_tween := create_tween()
	typing_tween.tween_property(
		label,
		"visible_characters",
		total_characters,
		duration
	)

	while typing_tween.is_running():
		await get_tree().process_frame
		if _skip_typing:
			typing_tween.kill()
			label.visible_characters = -1
			break

	label.visible_characters = -1
	_typing = false
	await _wait_for_next()


func _wait_for_next() -> void:
	hint.show()
	_waiting_for_advance = true
	var pulse := create_tween().set_loops()
	pulse.set_trans(Tween.TRANS_SINE)
	pulse.tween_property(hint, "modulate:a", 0.48, 0.65)
	pulse.tween_property(hint, "modulate:a", 1.0, 0.65)

	if _advance_buffered:
		_advance_buffered = false
	else:
		await next_requested

	if pulse.is_running():
		pulse.kill()
	hint.modulate.a = 1.0
	_waiting_for_advance = false
	hint.hide()


func _switch_background(
	target: String,
	duration: float = 0.65,
	title: String = "",
	subtitle: String = ""
) -> void:
	if not BACKGROUND_TEXTURES.has(target):
		push_warning("intro_03 未知背景：%s" % target)
		return

	_input_locked = true
	_hide_text_boxes()

	if target == "exterior":
		MusicManager.change_music("evening", 4)
	
	if _current_background_key == "exterior" and target == "home":
		await _wipe_background_cut(target, duration)
		if not title.is_empty():
			await _show_location_card(title, subtitle)
		_input_locked = false
		return

	var direction := _background_push_direction(target)
	background_next.texture = BACKGROUND_TEXTURES[target]
	background_next.show()
	background_next.position = direction
	background_next.rotation = signf(direction.x) * 0.0025
	background_next.modulate = Color(1, 1, 1, 0.08)
	background_next.scale = Vector2.ONE * 1.055
	background_current.position = Vector2.ZERO
	background_current.scale = Vector2.ONE * 1.015

	var transition := create_tween()
	transition.set_parallel(true)
	transition.set_trans(Tween.TRANS_QUINT)
	transition.set_ease(Tween.EASE_OUT)
	transition.tween_property(background_current, "modulate:a", 0.0, duration * 0.64)
	transition.tween_property(background_current, "position", -direction * 0.46, duration)
	transition.tween_property(background_current, "scale", Vector2.ONE * 1.045, duration)
	transition.tween_property(background_next, "modulate:a", 1.0, duration * 0.54)
	transition.tween_property(background_next, "position", Vector2.ZERO, duration)
	transition.tween_property(background_next, "rotation", 0.0, duration)
	transition.tween_property(background_next, "scale", Vector2.ONE, duration * 1.18)
	await transition.finished

	var old_background := background_current
	background_current = background_next
	background_next = old_background
	background_next.hide()
	background_next.modulate = Color.WHITE
	background_next.position = Vector2.ZERO
	background_next.rotation = 0.0
	background_next.scale = Vector2.ONE
	background_current.position = Vector2.ZERO
	background_current.rotation = 0.0
	_current_background_key = target
	_set_mood_for_background(target)

	if not title.is_empty():
		await _show_location_card(title, subtitle)
	_input_locked = false


func _background_push_direction(target: String) -> Vector2:
	match target:
		"corridor":
			return Vector2(-46.0, 0.0)
		"cafeteria":
			return Vector2(42.0, 8.0)
		"exterior":
			return Vector2(0.0, 34.0)
		_:
			return Vector2(38.0, 0.0)


func _wipe_background_cut(target: String, duration: float) -> void:
	var wipe_time := clampf(duration * 0.62, 0.32, 0.52)
	await CINEMATIC_WIPE.wipe_swap(
		self,
		Callable(self, "_commit_background_cut").bind(target),
		{
			"color": Color("#15101C"),
			"direction": -1.0,
			"slant": -0.10,
			"softness": 0.028,
			"cover_time": wipe_time,
			"reveal_time": wipe_time,
		}
	)


func _commit_background_cut(target: String) -> void:
	background_current.texture = BACKGROUND_TEXTURES[target]
	background_current.modulate = Color.WHITE
	background_current.position = Vector2.ZERO
	background_current.scale = Vector2.ONE
	_current_background_key = target
	_set_mood_for_background(target)


func _set_mood_for_background(target: String) -> void:
	match target:
		"exterior":
			mood_overlay.color = Color(0.025, 0.04, 0.09, 0.10)
		"home":
			mood_overlay.color = Color(0.12, 0.06, 0.01, 0.025)
		"home_dark":
			mood_overlay.color = Color(0.07, 0.035, 0.015, 0.08)
		"corridor":
			mood_overlay.color = Color(0.02, 0.04, 0.08, 0.05)
		_:
			mood_overlay.color = Color(0.03, 0.05, 0.10, 0.04)


func _show_location_card(title: String, _subtitle: String) -> void:
	location_home_copy.visible = title == "HOME"
	location_company_copy.visible = not location_home_copy.visible
	location_card.show()
	location_card.position.x = -34.0
	location_card.modulate = Color(1, 1, 1, 0)

	var enter := create_tween()
	enter.set_parallel(true)
	enter.set_trans(Tween.TRANS_EXPO)
	enter.set_ease(Tween.EASE_OUT)
	enter.tween_property(location_card, "position:x", 34.0, 0.55)
	enter.tween_property(location_card, "modulate:a", 1.0, 0.38)
	await enter.finished
	await get_tree().create_timer(0.72).timeout

	var exit := create_tween()
	exit.set_parallel(true)
	exit.set_trans(Tween.TRANS_QUAD)
	exit.set_ease(Tween.EASE_IN)
	exit.tween_property(location_card, "position:x", 68.0, 0.34)
	exit.tween_property(location_card, "modulate:a", 0.0, 0.28)
	await exit.finished
	location_card.hide()


func _phone_vibrate() -> void:
	_input_locked = true
	await _shake_background(2.8)
	await get_tree().create_timer(0.10).timeout
	await _shake_background(2.4)
	_input_locked = false


func _transition_home_to_night() -> void:
	_input_locked = true
	_hide_text_boxes()
	background_next.texture = BACKGROUND_TEXTURES["home_dark"]
	background_next.show()
	background_next.position = Vector2.ZERO
	background_next.scale = Vector2.ONE
	background_next.modulate = Color(1, 1, 1, 0)
	background_current.position = Vector2.ZERO
	background_current.scale = Vector2.ONE
	background_current.modulate = Color.WHITE

	var nightfall := create_tween()
	nightfall.set_parallel(true)
	nightfall.set_trans(Tween.TRANS_SINE)
	nightfall.set_ease(Tween.EASE_IN_OUT)
	nightfall.tween_property(background_current, "modulate:a", 0.0, 4.20)
	nightfall.tween_property(background_next, "modulate:a", 1.0, 4.20)
	await nightfall.finished

	var old_background := background_current
	background_current = background_next
	background_next = old_background
	background_next.hide()
	background_next.modulate = Color.WHITE
	background_next.position = Vector2.ZERO
	background_next.scale = Vector2.ONE
	_current_background_key = "home_dark"
	_set_mood_for_background("home_dark")
	_input_locked = false


func _mystery_voice() -> void:
	_input_locked = true
	_hide_text_boxes()
	var wave_root := Control.new()
	wave_root.position = Vector2(736.0, 148.0)
	wave_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	impact_root.add_child(wave_root)

	for index in range(9):
		var bar := ColorRect.new()
		bar.position = Vector2(float(index) * 8.0, 18.0)
		bar.size = Vector2(3.0, 4.0)
		bar.pivot_offset = Vector2(1.5, 2.0)
		bar.color = Color(0.88, 0.91, 0.90, 0.72)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wave_root.add_child(bar)
		var height := 2.0 + float((index * 5) % 7)
		var wave := create_tween()
		wave.set_trans(Tween.TRANS_SINE)
		wave.set_ease(Tween.EASE_IN_OUT)
		wave.tween_property(bar, "scale:y", height, 0.16).set_delay(float(index) * 0.018)
		wave.tween_property(bar, "scale:y", 0.2, 0.22)

	wave_root.modulate.a = 0.0
	var fade_wave := create_tween()
	fade_wave.tween_property(wave_root, "modulate:a", 1.0, 0.12)
	fade_wave.tween_interval(0.26)
	fade_wave.tween_property(wave_root, "modulate:a", 0.0, 0.28)
	await fade_wave.finished
	wave_root.queue_free()
	_input_locked = false


func _phone_shift() -> void:
	await get_tree().process_frame


func _departure_sequence() -> void:
	_input_locked = true
	_hide_text_boxes()
	manager_portrait.hide()
	await _switch_background("corridor", 0.52)
	_input_locked = false


func _laugh_and_slam() -> void:
	_input_locked = true
	_hide_text_boxes()
	background_current.texture = BACKGROUND_TEXTURES["lounge"]
	background_current.modulate = Color.WHITE
	background_current.scale = Vector2.ONE
	_current_background_key = "lounge"
	_set_mood_for_background("lounge")
	await get_tree().process_frame
	_input_locked = false


func _ice_clink() -> void:
	_input_locked = true
	_hide_text_boxes()
	await get_tree().process_frame
	_input_locked = false


func _start_floor_tour() -> void:
	_input_locked = true
	_hide_text_boxes()
	floor_panel.show()
	floor_panel.position.x = 906.0
	floor_panel.modulate = Color(1, 1, 1, 0)
	var enter := create_tween()
	enter.set_parallel(true)
	enter.set_trans(Tween.TRANS_EXPO)
	enter.set_ease(Tween.EASE_OUT)
	enter.tween_property(floor_panel, "position:x", 844.0, 0.54)
	enter.tween_property(floor_panel, "modulate:a", 1.0, 0.34)
	await enter.finished
	_input_locked = false


func _focus_floor(floor_id: String) -> void:
	_input_locked = true
	_hide_text_boxes()
	for key in floor_rows:
		var data: Dictionary = floor_rows[key]
		var row: Panel = data["panel"]
		var selection: Panel = data["selection"]
		var selected := String(key) == floor_id
		selection.visible = selected
		var status: Label = floor_statuses[key]
		status.visible = selected
		var base_position: Vector2 = data["base_position"]
		var row_tween := create_tween()
		row_tween.set_trans(Tween.TRANS_BACK)
		row_tween.set_ease(Tween.EASE_OUT)
		row_tween.tween_property(
			row,
			"position:x",
			base_position.x - 12.0 if selected else base_position.x,
			0.28
		)

	if floor_id == "22":
		await _switch_background("cafeteria", 0.48)
		_input_locked = true
	await get_tree().create_timer(0.30).timeout
	_input_locked = false


func _end_floor_tour() -> void:
	_input_locked = true
	_hide_text_boxes()
	var exit := create_tween()
	exit.set_parallel(true)
	exit.set_trans(Tween.TRANS_QUAD)
	exit.set_ease(Tween.EASE_IN)
	exit.tween_property(floor_panel, "position:x", 906.0, 0.34)
	exit.tween_property(floor_panel, "modulate:a", 0.0, 0.26)
	await exit.finished
	floor_panel.hide()
	_input_locked = false


func _mail_ping() -> void:
	_input_locked = true
	_hide_text_boxes()
	for index in range(3):
		_spawn_ring(
			Vector2(804.0, 329.0),
			Color(0.36, 0.88, 0.93, 0.62),
			float(index) * 0.10
		)
	_spawn_kinetic_word("1 NEW MAIL", Vector2(838.0, 276.0), Color("#BDF7F3"), 13)
	await get_tree().create_timer(0.72).timeout
	_input_locked = false


func _drowsy_blink() -> void:
	_input_locked = true
	_hide_text_boxes()
	drowsy_material.set_shader_parameter("amount", 0.0)
	drowsy_material.set_shader_parameter("blink", 0.0)

	var first_blink := create_tween()
	first_blink.set_parallel(true)
	first_blink.set_trans(Tween.TRANS_SINE)
	first_blink.set_ease(Tween.EASE_IN_OUT)
	first_blink.tween_property(
		drowsy_material,
		"shader_parameter/amount",
		0.34,
		1.35
	)
	first_blink.tween_property(
		drowsy_material,
		"shader_parameter/blink",
		0.74,
		1.20
	)
	await first_blink.finished

	var reopen := create_tween()
	reopen.set_parallel(true)
	reopen.set_trans(Tween.TRANS_SINE)
	reopen.set_ease(Tween.EASE_IN_OUT)
	reopen.tween_property(drowsy_material, "shader_parameter/blink", 0.10, 1.35)
	reopen.tween_property(drowsy_material, "shader_parameter/amount", 0.20, 1.35)
	await reopen.finished
	await get_tree().create_timer(0.45).timeout

	var sleepy_flutter := create_tween()
	sleepy_flutter.set_trans(Tween.TRANS_SINE)
	sleepy_flutter.set_ease(Tween.EASE_IN_OUT)
	sleepy_flutter.tween_property(drowsy_material, "shader_parameter/blink", 0.46, 0.60)
	sleepy_flutter.tween_property(drowsy_material, "shader_parameter/blink", 0.0, 1.0)
	sleepy_flutter.parallel().tween_property(drowsy_material, "shader_parameter/amount", 0.0, 1.0)
	await sleepy_flutter.finished
	drowsy_material.set_shader_parameter("amount", 0.0)
	drowsy_material.set_shader_parameter("blink", 0.0)
	_input_locked = false


func _show_archive_unlock() -> void:
	_input_locked = true
	_hide_text_boxes()
	_archive_unlocked = true
	_archive_prompt_ready = false
	email_open_button.disabled = false
	email_later_button.disabled = false
	email_open_button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	email_later_button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	email_card.show()
	email_card.position = Vector2(700.0, 132.0)
	email_card.modulate = Color(1, 1, 1, 0)
	email_card.scale = Vector2.ONE * 0.96
	email_card.pivot_offset = email_card.size * 0.5
	_start_email_stamp_bounce()

	var enter := create_tween()
	enter.set_parallel(true)
	enter.set_trans(Tween.TRANS_BACK)
	enter.set_ease(Tween.EASE_OUT)
	enter.tween_property(email_card, "position:y", 112.0, 0.46)
	enter.tween_property(email_card, "modulate:a", 1.0, 0.28)
	enter.tween_property(email_card, "scale", Vector2.ONE, 0.46)
	await enter.finished
	email_open_button.mouse_filter = Control.MOUSE_FILTER_STOP
	email_later_button.mouse_filter = Control.MOUSE_FILTER_STOP
	_archive_prompt_ready = true

	var decision: String = await archive_prompt_decided
	_archive_prompt_ready = false
	var hide_card := create_tween()
	hide_card.set_parallel(true)
	hide_card.tween_property(email_card, "modulate:a", 0.0, 0.22)
	hide_card.tween_property(email_card, "position:y", 100.0, 0.28)
	await hide_card.finished
	_stop_email_stamp_bounce()
	email_card.hide()
	_show_archive_quick_icon()

	if decision == "open":
		await _present_archive()
	_input_locked = false


func _start_email_stamp_bounce() -> void:
	if email_stamp_tween != null and email_stamp_tween.is_valid():
		email_stamp_tween.kill()
	email_stamp_texture.position = email_stamp_base_position
	email_stamp_tween = create_tween().set_loops()
	email_stamp_tween.tween_property(
		email_stamp_texture,
		"position:y",
		email_stamp_base_position.y - 4.0,
		0.18
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	email_stamp_tween.tween_property(
		email_stamp_texture,
		"position:y",
		email_stamp_base_position.y,
		0.24
	).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	email_stamp_tween.tween_interval(0.55)


func _stop_email_stamp_bounce() -> void:
	if email_stamp_tween != null and email_stamp_tween.is_valid():
		email_stamp_tween.kill()
	email_stamp_texture.position = email_stamp_base_position


func _show_schedule_chip() -> void:
	_input_locked = true
	_hide_text_boxes()
	schedule_chip.show()
	schedule_chip.position.y = 18.0
	schedule_chip.modulate = Color(1, 1, 1, 0)
	var show_chip := create_tween()
	show_chip.set_parallel(true)
	show_chip.set_trans(Tween.TRANS_EXPO)
	show_chip.set_ease(Tween.EASE_OUT)
	show_chip.tween_property(schedule_chip, "position:y", 34.0, 0.42)
	show_chip.tween_property(schedule_chip, "modulate:a", 1.0, 0.30)
	await show_chip.finished
	_input_locked = false


func _ending_transition() -> void:
	_story_finished = true
	_input_locked = true
	_hide_text_boxes()

	if schedule_chip.visible:
		var chip_out := create_tween()
		chip_out.tween_property(schedule_chip, "modulate:a", 0.0, 0.28)
		await chip_out.finished
		schedule_chip.hide()

	archive_quick_button.hide()
	archive_quick_layer.hide()
	ending_stage.show()
	ending_stage.modulate = Color(1, 1, 1, 0)
	ending_first_line.modulate = Color(1, 1, 1, 0)
	ending_accent.modulate = Color(1, 1, 1, 0)
	ending_second_line.modulate = Color(1, 1, 1, 0)

	var stage_in := create_tween()
	stage_in.set_trans(Tween.TRANS_QUAD)
	stage_in.set_ease(Tween.EASE_IN_OUT)
	stage_in.tween_property(ending_stage, "modulate:a", 1.0, 0.70)
	await stage_in.finished

	var first_in := create_tween()
	first_in.set_parallel(true)
	first_in.set_trans(Tween.TRANS_QUAD)
	first_in.set_ease(Tween.EASE_OUT)
	first_in.tween_property(ending_first_line, "modulate:a", 1.0, 0.90)
	first_in.tween_property(ending_accent, "modulate:a", 1.0, 0.90)
	await first_in.finished
	await get_tree().create_timer(0.70).timeout

	var second_in := create_tween()
	second_in.set_trans(Tween.TRANS_QUAD)
	second_in.set_ease(Tween.EASE_OUT)
	second_in.tween_property(ending_second_line, "modulate:a", 1.0, 0.90)
	await second_in.finished
	sequence_finished.emit()
	_transition_to_next_scene()


func _transition_to_next_scene() -> void:
	if _transition_started:
		return
	_transition_started = true
	_input_locked = true
	
	MusicManager.change_music("daytime",4)
	SceneManager.change_scene(
		"06",
		NEXT_SCENE,
		{
			"pattern": "horizontal",
			"speed": 0.74,
			"wait_time": 0.10,
			"color": Color.html("#F2D9C7")
		}
	)


func _on_archive_prompt_open() -> void:
	if not _archive_prompt_ready:
		return
	archive_prompt_decided.emit("open")


func _on_archive_prompt_later() -> void:
	if not _archive_prompt_ready:
		return
	archive_prompt_decided.emit("later")


func _show_archive_quick_icon() -> void:
	archive_quick_layer.show()
	archive_quick_button.show()
	archive_quick_layer.modulate = Color(1, 1, 1, 0)
	archive_quick_layer.scale = Vector2.ONE
	var fade_in := create_tween()
	fade_in.set_trans(Tween.TRANS_QUAD)
	fade_in.set_ease(Tween.EASE_OUT)
	fade_in.tween_property(archive_quick_layer, "modulate:a", 1.0, 0.24)


func _on_quick_archive_hover(_hovered: bool) -> void:
	if not _archive_unlocked:
		return
	archive_quick_layer.scale = Vector2.ONE
	archive_quick_layer.modulate = Color.WHITE


func _on_quick_archive_pressed() -> void:
	if (
		not _archive_unlocked
		or _archive_open
		or _input_locked
		or _typing
		or not _waiting_for_advance
		or _story_finished
	):
		return
	_open_archive_from_quick()


func _open_archive_from_quick() -> void:
	var narration_was_visible := narration_box.visible
	var dialogue_was_visible := dialogue_box.visible
	var hint_was_visible := hint.visible
	_input_locked = true
	await _present_archive()
	if narration_was_visible:
		narration_box.show()
	if dialogue_was_visible:
		dialogue_box.show()
	if hint_was_visible:
		hint.show()
	_input_locked = false


func _present_archive() -> void:
	_archive_open = true
	_archive_mode = "index"
	_archive_hover_id = ""
	_hide_text_boxes()
	_reset_archive_index()
	archive_overlay.show()
	archive_overlay.modulate = Color(1, 1, 1, 0)
	archive_overlay.scale = Vector2.ONE * 1.018
	archive_overlay.pivot_offset = BASE_SIZE * 0.5

	var enter := create_tween()
	enter.set_parallel(true)
	enter.set_trans(Tween.TRANS_QUAD)
	enter.set_ease(Tween.EASE_OUT)
	enter.tween_property(archive_overlay, "modulate:a", 1.0, 0.36)
	enter.tween_property(archive_overlay, "scale", Vector2.ONE, 0.52)
	await enter.finished
	await archive_closed


func _reset_archive_index() -> void:
	_clear_archive_detail()
	archive_detail_backdrop.hide()
	archive_index_root.show()
	archive_detail_root.hide()
	archive_back_button.hide()
	archive_close_button.show()
	_archive_mode = "index"
	for index in range(FOLDER_IDS.size()):
		var character_id: String = FOLDER_IDS[index]
		var layer: TextureRect = archive_folder_layers[character_id]
		var button: Button = archive_folder_buttons[character_id]
		layer.show()
		layer.position = Vector2.ZERO
		layer.scale = Vector2.ONE
		layer.modulate = Color.WHITE
		layer.z_index = 10 + FOLDER_IDS.size() - 1 - index
		button.disabled = false


func _on_folder_hovered(character_id: String) -> void:
	if not _archive_open or _archive_mode != "index":
		return
	_archive_hover_id = character_id
	_animate_folder_stack(character_id)


func _on_folder_unhovered(character_id: String) -> void:
	if _archive_hover_id != character_id or _archive_mode != "index":
		return
	_archive_hover_id = ""
	_animate_folder_stack("")


func _animate_folder_stack(selected_id: String) -> void:
	var selected_index := FOLDER_IDS.find(selected_id)
	for index in range(FOLDER_IDS.size()):
		var character_id: String = FOLDER_IDS[index]
		var layer: TextureRect = archive_folder_layers[character_id]
		if archive_folder_tweens.has(character_id):
			var old_tween: Tween = archive_folder_tweens[character_id]
			if old_tween.is_running():
				old_tween.kill()

		var target_position := Vector2.ZERO
		var target_scale := Vector2.ONE
		var target_alpha := 1.0
		if selected_index >= 0:
			if index < selected_index:
				target_position.x = -10.0 - float(selected_index - index - 1) * 2.0
			elif index > selected_index:
				target_position.x = 12.0 + float(index - selected_index - 1) * 2.0
			else:
				target_position = Vector2(48.0, -9.0)
				target_scale = Vector2.ONE * 1.035
				target_alpha = 1.0
			if index != selected_index:
				target_alpha = 0.84

		layer.z_index = 80 if index == selected_index else 10 + FOLDER_IDS.size() - 1 - index
		var tween := create_tween()
		tween.set_parallel(true)
		tween.set_trans(Tween.TRANS_EXPO)
		tween.set_ease(Tween.EASE_OUT)
		tween.tween_property(layer, "position", target_position, 0.30)
		tween.tween_property(layer, "scale", target_scale, 0.30)
		tween.tween_property(layer, "modulate:a", target_alpha, 0.22)
		archive_folder_tweens[character_id] = tween


func _on_folder_pressed(character_id: String) -> void:
	if _archive_mode != "index":
		return
	_open_archive_detail(character_id)


func _open_archive_detail(character_id: String) -> void:
	_archive_mode = "transition"
	_active_detail_id = character_id
	for key in archive_folder_buttons:
		var button: Button = archive_folder_buttons[key]
		button.disabled = true

	var selected_index := FOLDER_IDS.find(character_id)
	var scatter := create_tween()
	scatter.set_parallel(true)
	scatter.set_trans(Tween.TRANS_QUAD)
	scatter.set_ease(Tween.EASE_IN)
	for index in range(FOLDER_IDS.size()):
		var key: String = FOLDER_IDS[index]
		var layer: TextureRect = archive_folder_layers[key]
		var destination := Vector2(
			210.0 if index == selected_index else (-90.0 if index < selected_index else 90.0),
			-16.0 if index == selected_index else 12.0
		)
		scatter.tween_property(layer, "position", destination, 0.34)
		scatter.tween_property(layer, "modulate:a", 0.0, 0.26)
		if index == selected_index:
			scatter.tween_property(layer, "scale", Vector2.ONE * 1.08, 0.34)
	await scatter.finished

	archive_index_root.hide()
	archive_detail_backdrop.show()
	archive_detail_backdrop.modulate = Color.WHITE
	archive_detail_root.show()
	archive_back_button.show()
	_create_archive_detail(character_id)

	var reveal := create_tween()
	reveal.set_parallel(true)
	reveal.set_trans(Tween.TRANS_EXPO)
	reveal.set_ease(Tween.EASE_OUT)
	for index in range(archive_detail_layers.size()):
		var layer := archive_detail_layers[index]
		var start_offset := Vector2(-34.0, 0.0)
		if index == 1:
			start_offset = Vector2(46.0, 12.0)
		elif index == 2:
			start_offset = Vector2(0.0, 24.0)
		layer.position = start_offset
		layer.modulate = Color(1, 1, 1, 0)
		layer.scale = Vector2.ONE * (0.985 if index == 0 else 1.018)
		layer.pivot_offset = BASE_SIZE * 0.5
		reveal.tween_property(layer, "position", Vector2.ZERO, 0.58 + float(index) * 0.08).set_delay(float(index) * 0.08)
		reveal.tween_property(layer, "modulate:a", 1.0, 0.34).set_delay(float(index) * 0.08)
		reveal.tween_property(layer, "scale", Vector2.ONE, 0.58 + float(index) * 0.08).set_delay(float(index) * 0.08)
	await reveal.finished
	_archive_mode = "detail"


func _create_archive_detail(character_id: String) -> void:
	_clear_archive_detail()
	_active_detail_id = character_id
	var detail_group: Control = archive_detail_groups[character_id]
	detail_group.show()
	for child in detail_group.get_children():
		var layer := child as TextureRect
		if layer != null:
			archive_detail_layers.append(layer)


func _back_to_archive_index() -> void:
	if _archive_mode != "detail":
		return
	_archive_mode = "transition"
	var hide_detail := create_tween()
	hide_detail.set_parallel(true)
	hide_detail.set_trans(Tween.TRANS_QUAD)
	hide_detail.set_ease(Tween.EASE_IN)
	for index in range(archive_detail_layers.size()):
		var layer := archive_detail_layers[index]
		hide_detail.tween_property(
			layer,
			"position",
			Vector2(-26.0, 14.0) if index != 1 else Vector2(38.0, 0.0),
			0.28
		)
		hide_detail.tween_property(layer, "modulate:a", 0.0, 0.22)
	await hide_detail.finished

	_clear_archive_detail()
	archive_detail_backdrop.hide()
	archive_detail_root.hide()
	archive_back_button.hide()
	archive_index_root.show()
	_archive_mode = "index"
	_archive_hover_id = ""

	for index in range(FOLDER_IDS.size()):
		var character_id: String = FOLDER_IDS[index]
		var layer: TextureRect = archive_folder_layers[character_id]
		var button: Button = archive_folder_buttons[character_id]
		layer.show()
		layer.position = Vector2(0.0, 22.0)
		layer.scale = Vector2.ONE * 0.98
		layer.modulate = Color(1, 1, 1, 0)
		layer.z_index = 10 + FOLDER_IDS.size() - 1 - index
		button.disabled = false

		var return_tween := create_tween()
		return_tween.set_parallel(true)
		return_tween.set_trans(Tween.TRANS_BACK)
		return_tween.set_ease(Tween.EASE_OUT)
		return_tween.tween_property(layer, "position", Vector2.ZERO, 0.42).set_delay(float(index) * 0.045)
		return_tween.tween_property(layer, "scale", Vector2.ONE, 0.42).set_delay(float(index) * 0.045)
		return_tween.tween_property(layer, "modulate:a", 1.0, 0.24).set_delay(float(index) * 0.045)


func _close_archive() -> void:
	if not _archive_open or _archive_mode == "transition":
		return
	_archive_mode = "transition"
	var exit := create_tween()
	exit.set_parallel(true)
	exit.set_trans(Tween.TRANS_QUAD)
	exit.set_ease(Tween.EASE_IN)
	exit.tween_property(archive_overlay, "modulate:a", 0.0, 0.28)
	exit.tween_property(archive_overlay, "scale", Vector2.ONE * 0.985, 0.34)
	await exit.finished
	archive_overlay.hide()
	archive_overlay.scale = Vector2.ONE
	_clear_archive_detail()
	_archive_open = false
	_archive_mode = "index"
	archive_closed.emit()


func _clear_archive_detail() -> void:
	for layer in archive_detail_layers:
		if is_instance_valid(layer):
			layer.position = Vector2.ZERO
			layer.scale = Vector2.ONE
			layer.modulate = Color.WHITE
	archive_detail_layers.clear()
	for detail_group in archive_detail_groups.values():
		(detail_group as Control).hide()
	_active_detail_id = ""


func _spawn_kinetic_word(
	text_value: String,
	position_value: Vector2,
	color_value: Color,
	font_size: int
) -> void:
	var word := Label.new()
	word.text = text_value
	word.position = position_value
	word.size = Vector2(180.0, 62.0)
	word.pivot_offset = Vector2(36.0, 25.0)
	word.mouse_filter = Control.MOUSE_FILTER_IGNORE
	word.add_theme_font_override("font", FONT)
	word.add_theme_font_size_override("font_size", font_size)
	word.add_theme_color_override("font_color", color_value)
	word.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.05, 0.62))
	word.add_theme_constant_override("outline_size", 4)
	impact_root.add_child(word)
	word.modulate.a = 0.0
	word.scale = Vector2.ONE * 0.62

	var animation := create_tween()
	animation.set_parallel(true)
	animation.set_trans(Tween.TRANS_BACK)
	animation.set_ease(Tween.EASE_OUT)
	animation.tween_property(word, "modulate:a", 1.0, 0.12)
	animation.tween_property(word, "scale", Vector2.ONE, 0.24)
	animation.tween_property(word, "position:y", position_value.y - 10.0, 0.48)
	animation.chain().tween_property(word, "modulate:a", 0.0, 0.34).set_delay(0.18)
	animation.finished.connect(word.queue_free)


func _spawn_ring(center: Vector2, color_value: Color, delay: float) -> void:
	var ring := Panel.new()
	ring.position = center - Vector2(14.0, 14.0)
	ring.size = Vector2(28.0, 28.0)
	ring.pivot_offset = ring.size * 0.5
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.add_theme_stylebox_override(
		"panel",
		_panel_style(Color.TRANSPARENT, color_value, 16, 2)
	)
	impact_root.add_child(ring)
	ring.modulate.a = 0.0
	ring.scale = Vector2.ONE * 0.40

	var pulse := create_tween()
	pulse.set_parallel(true)
	pulse.set_trans(Tween.TRANS_QUAD)
	pulse.set_ease(Tween.EASE_OUT)
	pulse.tween_property(ring, "scale", Vector2.ONE * 2.45, 0.55).set_delay(delay)
	pulse.tween_property(ring, "modulate:a", 0.78, 0.10).set_delay(delay)
	pulse.chain().tween_property(ring, "modulate:a", 0.0, 0.32)
	pulse.finished.connect(ring.queue_free)


func _shake_world(amount: float) -> void:
	var origin := world.position
	var shake := create_tween()
	shake.set_trans(Tween.TRANS_SINE)
	shake.tween_property(world, "position", origin + Vector2(amount, -amount * 0.35), 0.035)
	shake.tween_property(world, "position", origin + Vector2(-amount * 0.75, amount * 0.25), 0.055)
	shake.tween_property(world, "position", origin + Vector2(amount * 0.35, -amount * 0.12), 0.05)
	shake.tween_property(world, "position", origin, 0.08)
	await shake.finished


func _shake_background(amount: float) -> void:
	var origin_position := background_current.position
	var origin_scale := background_current.scale
	background_current.pivot_offset = BASE_SIZE * 0.5
	background_current.scale = origin_scale * 1.008
	var shake := create_tween()
	shake.set_trans(Tween.TRANS_SINE)
	shake.set_ease(Tween.EASE_IN_OUT)
	shake.tween_property(
		background_current,
		"position",
		origin_position + Vector2(amount, -amount * 0.28),
		0.045
	)
	shake.tween_property(
		background_current,
		"position",
		origin_position + Vector2(-amount * 0.82, amount * 0.22),
		0.065
	)
	shake.tween_property(
		background_current,
		"position",
		origin_position + Vector2(amount * 0.36, -amount * 0.10),
		0.055
	)
	shake.tween_property(background_current, "position", origin_position, 0.075)
	shake.tween_property(background_current, "scale", origin_scale, 0.08)
	await shake.finished


func _hide_text_boxes() -> void:
	manager_portrait.hide()
	narration_box.hide()
	dialogue_box.hide()
	hint.hide()


func _resolve_story_text(text: String) -> String:
	return Global.resolve_character_names(
		text.replace("{player_name}", Global.get_player_name())
	)


func _paginate(text: String, preferred_length: int) -> Array[String]:
	var pages: Array[String] = []
	var current := ""
	var soft_breaks := "，、；："
	var hard_breaks := "。！？!?…"
	var soft_limit := maxi(preferred_length - 18, 20)
	var hard_limit := preferred_length + 22

	for character in text:
		current += character
		var can_break_soft := current.length() >= soft_limit and soft_breaks.contains(character)
		var can_break_hard := current.length() >= preferred_length and hard_breaks.contains(character)
		var must_break := current.length() >= hard_limit
		if can_break_soft or can_break_hard or must_break:
			pages.append(current.strip_edges())
			current = ""

	if not current.strip_edges().is_empty():
		pages.append(current.strip_edges())
	return pages


func _make_texture_rect(texture: Texture2D, parent: Node) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = texture
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(rect)
	_full_rect(rect)
	return rect


func _panel_style(
	background_color: Color,
	border_color: Color,
	radius: int,
	border_width: int
) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background_color
	style.border_color = border_color
	style.border_width_left = border_width
	style.border_width_top = border_width
	style.border_width_right = border_width
	style.border_width_bottom = border_width
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.anti_aliasing = true
	return style


func _full_rect(control: Control) -> void:
	control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

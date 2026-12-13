extends Control

## 第二阶段 · 任务 2《同一个人，两个房间》
## 设计分辨率 1152×648。练习室角色和任务栏在场景树中保留可编辑占位节点。

signal story_choice_selected(value: int)

const AI_SERVICE_SCRIPT := preload("res://scripts/phase_02/phase_02_ai_service.gd")
const CLUE_CATALOG := preload("res://scripts/phase_02/phase_02_task_02_clue_catalog.gd")
const GLOSSARY := preload("res://scripts/phase_02/phase_02_glossary.gd")
const LDR_CHAT_THEME := preload("res://scripts/ui/ldr_chat_theme.gd")
const SPEAKER_NAME_PALETTE := preload("res://scripts/ui/speaker_name_palette.gd")
const CONTINUE_HINT_STYLE := preload("res://scripts/ui/continue_hint_style.gd")
const BATHROOM_BACKGROUND := preload("res://Asset/phase_02/background/公司卫生间.jpeg")
const TASKBAR_TEXTURE := preload("res://Asset/任务栏·.png")
const LI_PIXEL_TEXTURE := preload("res://Asset/phase_02/character/李智妍像素小人.png")
const LI_SPEAKER_TEXTURE := preload("res://Asset/phase_02/character/李智妍半身绘.png")
const DIRECTOR_PIXEL_TEXTURE := preload("res://Asset/phase_02/character/郑多温像素小人.png")
const DIRECTOR_SPEAKER_TEXTURE := preload("res://Asset/phase_02/character/郑多温.png")
const MAP_BACKGROUND_TEXTURE := preload("res://Asset/phase_02/map/阶段二地图-背景.png")
const MAP_REST_TEXTURE := preload("res://Asset/phase_02/map/阶段二地图-休息室.png")
const MAP_HALL_TEXTURE := preload("res://Asset/phase_02/map/阶段二地图-走廊.png")
const MAP_PRACTICE_TEXTURE := preload("res://Asset/phase_02/map/阶段二地图-练舞室.png")
const MAP_ELEVATOR_TEXTURE := preload("res://Asset/phase_02/map/阶段二地图-电梯.png")
const HUD_LOCATION_TIME_TEXTURE := preload("res://Asset/phase_02/ui/场景+时间.png")
const HUD_COUNTDOWN_TEXTURE := preload("res://Asset/phase_02/ui/倒计时.png")
const HUD_NOTICE_TEXTURE := preload("res://Asset/phase_02/ui/提示红点.png")
const HUD_CLOSE_TEXTURE := preload("res://Asset/phase_02/ui/叉.png")
const SOLUTION_DECOR_TEXTURE := preload("res://Asset/phase_02/ui/装饰ui01.png")
const UI_PHONE_ICON := preload("res://Asset/UI/功能图标/手机.png")
const UI_NOTEBOOK_ICON := preload("res://Asset/UI/功能图标/笔记本.png")
const PHONE_TEXTURE := preload("res://Asset/UI/手机系统/手机-2.png")
const PHONE_MIMEOW_ICON := preload("res://Asset/UI/手机系统/手机-3.png")
const PHONE_CONTACT_ICON := preload("res://Asset/phase_02/ui/通讯录图标.png")
const PHONE_CONTACT_SEARCH_BACKGROUND := preload("res://Asset/phase_02/ui/通讯录-搜索背景.png")
const PHONE_CONTACT_SEARCH_BUTTON := preload("res://Asset/phase_02/ui/通讯录-搜索按键.png")
const PHONE_CONTACT_CARDS := {
	"jiang": preload("res://Asset/phase_02/ui/通讯录-姜恩彩.png"),
	"li": preload("res://Asset/phase_02/ui/通讯录-李智妍.png"),
	"jayden": preload("res://Asset/phase_02/ui/通讯录-JAYDEN.png"),
}
const PHONE_CALL_PANEL := preload("res://Asset/UI/手机系统/手机-17.png")
const PHONE_ACCEPT_ART := preload("res://Asset/UI/手机系统/手机-15.png")
const PHONE_REJECT_ART := preload("res://Asset/UI/手机系统/手机-14.png")
const PHONE_HANGUP_ART := preload("res://Asset/UI/手机系统/手机-18.png")
const THOUGHT_BUBBLE_TEXTURE := preload("res://Asset/UI/小气泡.png")
const PHONE_BLUR_SHADER := preload("res://scripts/phase_02/phone_background_blur.gdshader")
const PLAYER_BODY_SCENE := preload("res://scenes/character/player_control/player_body.tscn")
const NARRATION_TEXTURE := preload("res://Asset/UI/对话框-系统.png")
const DIALOGUE_TEXTURE := preload("res://Asset/UI/对话框2.png")
const FONT := preload("res://Asset/front/1.ttf")
const UI_SFX := preload("res://Asset/audio/ui_button.mp3")
const NPC_INTERACTION_SCENE := preload("res://scenes/剧情/phase_02_task_02_npc_interaction.tscn")
const PRODUCTION_CREDITS_SCENE := preload("res://scenes/剧情/production_credits.tscn")
const ARRANGE_RPG_SCENE := "res://scenes/剧情/phase_02_task_02_arrange_rpg.tscn"
const ARRANGE_CONTEXT_KEY := "phase_02_task_02_arrange_context"
const MEMBER_TEXTURES := {
	"A": preload("res://Asset/character/A像素小人.png"),
	"B": preload("res://Asset/character/B像素小人.png"),
	"C": preload("res://Asset/character/C像素小人.png"),
	"D": preload("res://Asset/character/D像素小人.png"),
	"E": preload("res://Asset/character/E像素小人.png")
}

const MEMBER_SPEAKER_TEXTURES := {
	"A": preload("res://Asset/character/speaker state/A-s.png"),
	"B": preload("res://Asset/character/speaker state/B-s.png"),
	"C": preload("res://Asset/character/speaker state/C-s.png"),
	"D": preload("res://Asset/character/speaker state/D-s.png"),
	"E": preload("res://Asset/character/speaker state/E-s.png")
}

const TOTAL_TASK_SECONDS := 30.0 * 60.0
const PLAYER_SPEED := 185.0
const INTERACTION_DISTANCE := 118.0
const INTERACTION_PAGE_PREFERRED_LENGTH := 96
const WORLD_MEMBER_IDS := ["A", "B", "C", "D", "E"]

const LOCATION_LABELS := {
	"rest_room": "休息室",
	"hallway": "走廊",
	"practice_room": "练习室"
}

const TRAVEL_SECONDS := {
	"rest_room:hallway": 30.0,
	"hallway:rest_room": 30.0,
	"practice_room:hallway": 30.0,
	"hallway:practice_room": 30.0,
	"rest_room:practice_room": 40.0,
	"practice_room:rest_room": 40.0
}

# v3.0.6：JAYDEN 本人不接电话。第四次拨号接通后，先由陌生女声开场，
# 再用继续键逐条推进三段旁白，之后才开放玩家输入。
const JAYDEN_CALL_OPENING_NARRATION: Array[String] = [
	"电话终于接通。",
	"对面传来的是一道陌生的女声，并不是 JAYDEN。",
	"她没有说明自己是谁，也没有透露手机主人，似乎在等你先开口。"
]

const BREAK_TIME_STATUS_NARRATION := "——你有些纳闷。明明你已经在 MimeowWork 上将四点到五点设为休息时间，李智妍也能看到你现在处于非工作状态。"

const FACT_LABELS := {
	"ar_claim": "李智妍声称 JAYDEN 九点临时加塞",
	"no_written_notice": "改期只有口头通知，没有审批留痕",
	"schedule_free": "已查询 JAYDEN 今晚行程或录音棚排期",
	"jayden_denial": "姜恩彩代接电话并否认 JAYDEN 今晚有录音",
	"written_trace": "已通过书面渠道要求确认变更",
	"director_agreed": "舞蹈总监接受了可执行的补测安排",
	"focus_ready": "核心录音成员确认了个人安排",
	"ar_backed_down": "李智妍撤回口头改期要求"
}

var ai_service: Node
var members: Array[String] = []
var focus_member_id := "C"
var contact_holder_id := "A"
var facts: Array[String] = ["ar_claim", "no_written_notice"]
var consulted: Array[String] = []
var unlocked_notes: Array[String] = []
var notebook_has_unread := false
var contact_unlocked := false
var remaining_seconds := TOTAL_TASK_SECONDS
var task_started := false
var ai_busy := false
var deadline_forced := false
var ending_shown := false
var action_count := 0
var pulse_elapsed := 0.0
var current_location := "practice_room"

var actor_nodes: Dictionary = {}
var nearest_actor := ""
var player_actor: Node2D
var player_visual: Node2D
var world_background: TextureRect
var world_location_art: TextureRect
var world_location_label: Label
var location_background_nodes: Dictionary = {}
var interaction_mode := "room"
var current_room_target := ""
var selected_room_targets: Array[String] = []
var current_phone_target := ""
var session_transcripts: Dictionary = {}
var interaction_action_mode := "dialogue"
var room_reply_queue: Array = []
var room_reply_index := 0
var room_reply_streaming := false
var room_reply_ready := false
var room_player_prompt_visible := false
var interaction_stream_preview: Array = []
var interaction_stream_session_key := ""
var dialogue_history: Array[Dictionary] = []

var hud_clock: Label
var hud_time_left: Label
var clue_label: Label
var clue_button: Button
var free_action_button: Button
var solution_entry_button: BaseButton
var notebook_button: BaseButton
var phone_button: BaseButton
var map_button: BaseButton
var rpg_hud: Control
var map_overlay: Control
var hud_location_label: Label
var map_location_label: Label
var notebook_notification_dots: Array[Control] = []
var interaction_hint: Label
var proximity_ring: Panel
var toast_panel: Panel
var toast_label: Label
var ui_sfx: AudioStreamPlayer

var intro_overlay: Control
var interaction_overlay: Control
var phone_overlay: Control
var notebook_overlay: Control
var notebook_hovered_card: Control
var notice_overlay: Control
var notice_close_button: Button
var clue_overlay: Control
var clue_progress_label: Label
var clue_progress_fill: Panel
var clue_list_container: VBoxContainer
var ending_overlay: Control
var ending_continue_button: Button
var demo_ending_overlay: Control
var demo_ending_content: Control
var production_credits: ProductionCredits
var world_narration_overlay: Control
var world_narration_body: RichTextLabel
var world_narration_return_to_phone := false
var loading_overlay: Control

var story_background: TextureRect
var story_phone_art: Control
var story_phone_base_position := Vector2.ZERO
var story_phone_blur: ColorRect
var story_reading_blur: ColorRect
var story_phone_screen: Control
var story_phone_avatar_panel: Panel
var story_phone_incoming_hint: Label
var story_phone_reject_thought: Control
var story_phone_accept_thought: Control
var story_phone_reject_button: Button
var story_phone_accept_button: Button
var story_section: Label
var story_title: Label
var story_body: RichTextLabel
var story_choices: Control
var story_choice_layouts: Dictionary = {}
var story_custom_input: TextEdit
var story_custom_send: Button
var story_notebook_button: Button
var story_phone_status: Label
var story_phone_name: Label
var story_phone_avatar: TextureRect
var story_phone_body: RichTextLabel
var story_phone_choices: VBoxContainer
var story_phone_continue_hint: Label
var story_phone_call_icon: Label
var story_phone_privacy: RichTextLabel
var story_phone_accept: TextureRect
var story_phone_reject: TextureRect
var story_phone_hangup: TextureRect
var story_scene_tint: ColorRect
var story_location_panel: Control
var story_location_label: Label
var story_clock_label: Label
var story_narration_box: TextureRect
var story_narration_body: RichTextLabel
var story_dialogue_box: TextureRect
var story_dialogue_speaker: Label
var story_dialogue_body: RichTextLabel
var protagonist_italic_font: FontVariation
var story_continue_hint: Label
var story_continue_button: Button
var story_choice_overlay: Control
var story_choice_prompt: Label
var story_input_overlay: Control
var story_custom_input_frame: TextureRect
var story_custom_prompt: Label
var story_custom_gray_material: ShaderMaterial
var story_schedule_overlay: Control
var story_schedule_card: Panel
var story_schedule_title_sticker: Control
var story_schedule_timeline: ColorRect
var story_schedule_rows: Array[Control] = []
var story_schedule_decorations: Array[Control] = []
var story_schedule_ambient_tweens: Array[Tween] = []
var story_is_typing := false
var story_skip_typing := false
var story_is_waiting := false
var current_story_mode := "schedule"
var inner_monologue := ""
var last_phone_counterpart_text := ""
var notebook_story_visibility: Dictionary = {}

var interaction_composer: Control
var interaction_dialogue: Control
var interaction_dialogue_speaker: Label
var interaction_dialogue_body: RichTextLabel
var interaction_continue_button: Button
var interaction_speaker_portrait: TextureRect
var interaction_dialogue_mode_button: Button
var interaction_free_action_mode_button: Button
var interaction_selector_panel: Panel
var interaction_target_hint: Label
var interaction_target_buttons: HBoxContainer
var interaction_status_hint: Label
var interaction_thinking_hint: Label
var interaction_thinking_tween: Tween
var interaction_target_button_map: Dictionary = {}
# 仅供旧聊天气泡 helper 保持兼容；Task02 现改为底部对话框逐条展示。
var transcript_scroll: ScrollContainer
var room_message_list: VBoxContainer
var interaction_input: TextEdit
var send_button: BaseButton
var close_interaction_button: BaseButton

var clues_found: Array[String] = []
var clue_notice_queue: Array[String] = []
var active_clue_notice := ""
var director_talk_count := 0
var director_hint_checked := false
var jayden_waiting_decision := false

var phone_status: Label
var phone_desktop: Control
var phone_home: Control
var phone_contact_search_button: TextureButton
var phone_contact_drawer: Control
var phone_contact_cards: Dictionary = {}
var phone_contact_action_panel: Panel
var phone_contact_action_name: Label
var phone_contact_action_call: Button
var phone_contact_action_sms: Button
var phone_selected_contact_id := ""
var phone_contacts_expanded := false
var phone_work: Control
var phone_work_list: VBoxContainer
var phone_session: Control
var phone_session_name: Label
var phone_session_state: Label
var phone_session_icon: Label
var phone_session_transcript: RichTextLabel
var phone_session_scroll: ScrollContainer
var phone_session_input: TextEdit
var phone_session_send: Button
var phone_session_back: Button
var phone_nav_home: Button
var phone_session_hangup: TextureButton
var phone_session_wait: Button
var phone_session_give_up: Button
var jayden_call_attempts := 0
var jayden_call_blocked := false
var jayden_call_connected := false
var jayden_call_opening_index := -1
# P6 主动提交／超时强制提交表单。
var solution_overlay: Control
var record_at_seven: OptionButton
var focus_plan_input: TextEdit
var director_plan_input: TextEdit
var members_plan_input: TextEdit
var other_plan_input: TextEdit
var solution_close_button: Button
var solution_submit_button: Button



func _ready() -> void:
	members = Global.get_debut_member_ids()
	focus_member_id = Global.get_phase_2_focus_member_id()
	contact_holder_id = members[0]
	unlocked_notes = GLOSSARY.get_seen()
	notebook_has_unread = GLOSSARY.has_unread()
	ai_service = AI_SERVICE_SCRIPT.new()
	add_child(ai_service)
	_build_scene()
	_disable_native_tooltips(self)
	_update_hud()
	call_deferred("_show_intro")


func _process(delta: float) -> void:
	if ending_shown:
		return
	if task_started:
		_enforce_deadline()
		pulse_elapsed += delta
		_update_hud()
	if not _world_is_interactive():
		return
	_move_player(delta)
	_update_nearest_actor()


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if intro_overlay != null and intro_overlay.visible and event.keycode in [KEY_SPACE, KEY_ENTER]:
		get_viewport().set_input_as_handled()
		if story_is_typing:
			story_skip_typing = true
		elif story_is_waiting and not story_choice_overlay.visible and not story_input_overlay.visible:
			story_choice_selected.emit(0)
		return
	if world_narration_overlay != null and world_narration_overlay.visible and event.keycode in [KEY_SPACE, KEY_ENTER]:
		_close_world_narration()
		get_viewport().set_input_as_handled()
		return
	if event.keycode == KEY_ESCAPE:
		_close_top_overlay()
		return
	if not _world_is_interactive():
		return
	match event.keycode:
		KEY_E, KEY_ENTER:
			if not nearest_actor.is_empty():
				_open_room_interaction(nearest_actor)
		KEY_P:
			_open_phone()
		KEY_N:
			_open_notebook()
		KEY_M:
			_open_map()


func _input(event: InputEvent) -> void:
	## Task02 的全屏 RPG 输入层较多，笔记打开时由本场景直接完成命中，
	## 避免底层透明 Control 抢走卡片检索标和右上角关闭键的鼠标事件。
	if notebook_overlay == null or not notebook_overlay.visible:
		return
	if event is InputEventMouseMotion:
		_update_task02_notebook_hover((event as InputEventMouseMotion).position)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		get_viewport().set_input_as_handled()
		if (event as InputEventMouseButton).pressed:
			_activate_task02_notebook_at((event as InputEventMouseButton).position)


func _update_task02_notebook_hover(viewport_position: Vector2) -> void:
	var preview_layer := notebook_overlay.get_node_or_null("沉浸预览") as Control
	var next_card: Control = null
	if preview_layer == null or not preview_layer.visible:
		next_card = _task02_notebook_card_at(viewport_position)
	if next_card == notebook_hovered_card:
		return
	if is_instance_valid(notebook_hovered_card):
		notebook_overlay.call("_drop_card", notebook_hovered_card)
	notebook_hovered_card = next_card
	if is_instance_valid(notebook_hovered_card):
		notebook_overlay.call("_lift_card", notebook_hovered_card)


func _activate_task02_notebook_at(viewport_position: Vector2) -> void:
	var preview_layer := notebook_overlay.get_node_or_null("沉浸预览") as Control
	if preview_layer != null and preview_layer.visible:
		var preview_close := preview_layer.get_node_or_null("返回词条堆叠") as Control
		if _control_contains_viewport_point(preview_close, viewport_position):
			_reset_task02_notebook_hover()
			notebook_overlay.call("request_back")
		return
	var stack_close := notebook_overlay.get_node_or_null("退出笔记") as Control
	if _control_contains_viewport_point(stack_close, viewport_position):
		_close_notebook()
		return
	var card := _task02_notebook_card_at(viewport_position)
	if card == null:
		return
	_reset_task02_notebook_hover()
	notebook_overlay.call("_open_preview", String(card.name).trim_prefix("词条_"))


func _task02_notebook_card_at(viewport_position: Vector2) -> Control:
	var stack_root := notebook_overlay.get_node_or_null("词条叠放区") as Control
	if stack_root == null:
		return null
	for order_index in range(GLOSSARY.ORDER.size() - 1, -1, -1):
		var entry_id := String(GLOSSARY.ORDER[order_index])
		var card := stack_root.get_node_or_null("词条_%s" % entry_id) as Control
		if card == null or not card.is_visible_in_tree():
			continue
		var tab := card.get_node_or_null("检索标") as Control
		if _control_contains_viewport_point(tab, viewport_position):
			return card
	return null


func _control_contains_viewport_point(control: Control, viewport_position: Vector2) -> bool:
	if control == null or not control.is_visible_in_tree():
		return false
	var local_position := control.get_global_transform_with_canvas().affine_inverse() * viewport_position
	return Rect2(Vector2.ZERO, control.size).has_point(local_position)


func _reset_task02_notebook_hover() -> void:
	if is_instance_valid(notebook_hovered_card):
		notebook_overlay.call("_drop_card", notebook_hovered_card)
	notebook_hovered_card = null


func _build_scene() -> void:
	_build_intro_overlay()
	_build_notebook_overlay()
	ui_sfx = AudioStreamPlayer.new()
	ui_sfx.stream = UI_SFX
	ui_sfx.volume_db = -9.0
	add_child(ui_sfx)


func _build_world() -> void:
	# 三个地点背景是场景树中的 TextureRect，方便直接在编辑器里替换、裁切或调整层级。
	location_background_nodes = {
		"rest_room": get_node_or_null("阶段二RPG可编辑UI/地点背景/休息室背景"),
		"hallway": get_node_or_null("阶段二RPG可编辑UI/地点背景/走廊背景"),
		"practice_room": get_node_or_null("阶段二RPG可编辑UI/地点背景/练习室背景")
	}
	world_background = location_background_nodes.get("practice_room") as TextureRect
	var editable_layout := get_node_or_null("可编辑场景布局") as CanvasItem
	if editable_layout != null:
		for decoration_name in ["练习室背景", "场景调色", "地面柔光"]:
			var decoration := editable_layout.get_node_or_null(decoration_name) as CanvasItem
			if decoration != null:
				decoration.hide()

	# 场景里保留五个可调占位，但本环节只显示第一阶段最终出道的三人。
	for slot_index in range(5):
		var slot := get_node_or_null("可编辑场景布局/成员%d_占位" % (slot_index + 1)) as Node2D
		if slot != null:
			slot.hide()
	var positions := [Vector2(280, 373), Vector2(507, 393), Vector2(737, 370)]
	for index in range(mini(members.size(), positions.size())):
		_create_member_actor(String(members[index]), positions[index], index)
	_create_director_actor(Vector2(932, 350))
	_create_player_actor(Vector2(575, 528))

	proximity_ring = Panel.new()
	proximity_ring.size = Vector2(92, 30)
	proximity_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	proximity_ring.z_index = 8
	proximity_ring.add_theme_stylebox_override("panel", _outline_style(Color(0.98, 0.62, 0.86, 0.78), 15, 2))
	proximity_ring.hide()
	add_child(proximity_ring)
	_set_location("practice_room", false)


func _build_hud() -> void:
	rpg_hud = get_node_or_null("阶段二RPG可编辑UI/场景HUD") as Control
	if rpg_hud == null:
		push_error("找不到场景树中的阶段二 HUD。")
		return
	rpg_hud.hide()
	hud_clock = rpg_hud.get_node_or_null("时钟文字") as Label
	hud_location_label = rpg_hud.get_node_or_null("地点文字") as Label
	hud_time_left = rpg_hud.get_node_or_null("倒计时文字") as Label
	phone_button = rpg_hud.get_node_or_null("手机入口") as BaseButton
	notebook_button = rpg_hud.get_node_or_null("笔记本入口") as BaseButton
	map_button = rpg_hud.get_node_or_null("地图入口") as BaseButton
	solution_entry_button = rpg_hud.get_node_or_null("提交方案入口") as BaseButton
	interaction_hint = rpg_hud.get_node_or_null("操作提示") as Label
	if phone_button != null:
		phone_button.pressed.connect(_open_phone)
	if notebook_button != null:
		notebook_button.pressed.connect(_open_notebook)
		_add_notebook_notification_dot(notebook_button)
	if map_button != null:
		map_button.pressed.connect(_open_map)
	if solution_entry_button != null:
		solution_entry_button.pressed.connect(_open_solution_form.bind(false))

	# 两个调查入口靠右排列在「提交方案」图标下方，并与图标右边缘对齐。
	var investigation_entry_position := Vector2(962, 116)
	if solution_entry_button != null:
		investigation_entry_position = Vector2(
			solution_entry_button.position.x + solution_entry_button.size.x - 174.0,
			solution_entry_button.position.y + solution_entry_button.size.y + 8.0
		)
	free_action_button = _new_hud_board_button("自由行动", "action")
	free_action_button.name = "自由行动入口"
	free_action_button.position = investigation_entry_position
	free_action_button.pressed.connect(_open_free_action_input)
	rpg_hud.add_child(free_action_button)
	clue_button = _new_hud_board_button("线索 0/%d" % CLUE_CATALOG.CLUES.size(), "clue")
	clue_button.name = "线索与提示入口"
	clue_button.position = investigation_entry_position + Vector2(0, 38)
	clue_button.pressed.connect(_open_clue_overlay)
	rpg_hud.add_child(clue_button)
	toast_panel = Panel.new()
	toast_panel.position = Vector2(376, 12)
	toast_panel.size = Vector2(400, 44)
	toast_panel.z_index = 1000
	toast_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.10, 0.075, 0.14, 0.97), Color(0.98, 0.55, 0.79, 0.55), 13, 1))
	toast_panel.hide()
	add_child(toast_panel)
	toast_label = _new_label("", 14, Color("#FFF8FC"), HORIZONTAL_ALIGNMENT_CENTER)
	toast_label.position = Vector2(16, 7)
	toast_label.size = Vector2(368, 28)
	toast_panel.add_child(toast_label)


func _add_full_canvas_art(parent: Control, node_name: String, texture: Texture2D) -> TextureRect:
	var art := TextureRect.new()
	art.name = node_name
	_full_rect(art)
	art.texture = texture
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_SCALE
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(art)
	return art


func _new_flat_hotspot(node_name: String, rect: Rect2, _tooltip: String) -> Button:
	var button := Button.new()
	button.name = node_name
	button.position = rect.position
	button.size = rect.size
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return button


func _new_icon_hotspot(node_name: String, texture: Texture2D, rect: Rect2, _tooltip: String) -> Button:
	var button := _new_flat_hotspot(node_name, rect, "")
	var icon := TextureRect.new()
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon.texture = texture
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_SCALE
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(icon)
	return button


func _disable_native_tooltips(node: Node) -> void:
	if node is Control:
		(node as Control).tooltip_text = ""
	for child in node.get_children():
		_disable_native_tooltips(child)


func _set_location(location_id: String, announce := true) -> void:
	if not LOCATION_LABELS.has(location_id):
		return
	current_location = location_id
	for background_id in location_background_nodes:
		var background := location_background_nodes[background_id] as CanvasItem
		if background != null:
			background.visible = background_id == location_id
	var editable_layout := get_node_or_null("可编辑场景布局") as CanvasItem
	var rest_room_layout := get_node_or_null("休息室场景人物") as CanvasItem
	var in_practice_room := location_id == "practice_room"
	if editable_layout != null:
		editable_layout.visible = in_practice_room
	if rest_room_layout != null:
		rest_room_layout.visible = location_id == "rest_room"
	if not in_practice_room:
		nearest_actor = ""
		if proximity_ring != null:
			proximity_ring.hide()
	if player_actor != null:
		player_actor.position = Vector2(575, 528)
	if hud_location_label != null:
		hud_location_label.text = String(LOCATION_LABELS[location_id])
	if map_location_label != null:
		map_location_label.text = String(LOCATION_LABELS[location_id])
	if interaction_hint != null:
		interaction_hint.text = "在%s　·　地点移动：地图（M）　·　手机：P　·　笔记：N" % LOCATION_LABELS[location_id]
	_update_hud()
	# 地点切换不再弹出文字提示；地图和背景本身已经明确反馈当前位置。


func _move_to_location(location_id: String) -> void:
	if not task_started or ai_busy or deadline_forced or ending_shown:
		return
	if location_id == current_location:
		return
	var key := "%s:%s" % [current_location, location_id]
	var travel_seconds := float(TRAVEL_SECONDS.get(key, 0.0))
	if travel_seconds <= 0.0:
		_show_toast("当前地点无法直达，请先经过走廊")
		return
	_begin_action("move", location_id)
	_spend_seconds(travel_seconds)
	ai_service.record_external_event("地点移动", "%s → %s" % [LOCATION_LABELS[current_location], LOCATION_LABELS[location_id]], "移动耗时 %d 秒。" % int(travel_seconds))
	_set_location(location_id)
	_close_map()
	if remaining_seconds <= 0.0 and not deadline_forced and solution_overlay != null:
		deadline_forced = true
		call_deferred("_open_solution_form", true)


func _create_member_actor(character_id: String, position: Vector2, index: int) -> void:
	var actor := get_node_or_null("可编辑场景布局/成员%d_占位" % (index + 1)) as Node2D
	if actor == null:
		actor = Node2D.new()
		actor.name = "成员%d_占位" % (index + 1)
		actor.position = position
		actor.z_index = 10 + index
		add_child(actor)
	actor.show()
	var sprite := actor.get_node_or_null("像素小人") as Sprite2D
	if sprite == null:
		sprite = Sprite2D.new()
		sprite.name = "像素小人"
		actor.add_child(sprite)
	sprite.texture = MEMBER_TEXTURES[character_id]
	sprite.scale = Vector2.ONE * 0.205
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var visual_anchor := _actor_visual_anchor(actor)
	_add_actor_nameplate(actor, Global.get_character_name(character_id), character_id == focus_member_id, visual_anchor)
	_add_actor_click_target(actor, character_id, visual_anchor)
	actor_nodes[character_id] = actor


func _create_director_actor(position: Vector2) -> void:
	var actor := get_node_or_null("休息室场景人物/舞蹈总监_占位") as Node2D
	if actor == null:
		actor = Node2D.new()
		actor.name = "舞蹈总监_占位"
		actor.position = position
		actor.z_index = 14
		var rest_room_layout := get_node_or_null("休息室场景人物")
		if rest_room_layout != null:
			rest_room_layout.add_child(actor)
		else:
			add_child(actor)
	var old_placeholder := actor.get_node_or_null("总监美术占位") as Control
	if old_placeholder != null:
		old_placeholder.hide()
	var sprite := actor.get_node_or_null("像素小人") as Sprite2D
	if sprite == null:
		sprite = Sprite2D.new()
		sprite.name = "像素小人"
		actor.add_child(sprite)
	var director_atlas := AtlasTexture.new()
	director_atlas.atlas = DIRECTOR_PIXEL_TEXTURE
	director_atlas.region = Rect2(435, 66, 363, 479)
	sprite.texture = director_atlas
	sprite.position = Vector2(0, -42)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var visual_anchor := _actor_visual_anchor(actor)
	_add_actor_nameplate(actor, "舞蹈总监·郑多温", false, visual_anchor)
	_add_actor_click_target(actor, "director", visual_anchor)
	actor_nodes["director"] = actor


func _create_player_actor(position: Vector2) -> void:
	player_actor = get_node_or_null("主控场景布局/主控_占位") as Node2D
	if player_actor == null:
		player_actor = Node2D.new()
		player_actor.name = "主控_占位"
		player_actor.position = position
		player_actor.z_index = 22
		var player_layout := get_node_or_null("主控场景布局")
		if player_layout != null:
			player_layout.add_child(player_actor)
		else:
			add_child(player_actor)
	# 与办公室 V2 共用同一个 PlayerBody：正面、背面、侧面和四组分层行走动画
	# 都从这里取得，之后办公室换装系统升级时不必再为本关做第二套静态拼图。
	player_visual = player_actor.get_node_or_null("PlayerBody") as Node2D
	if player_visual == null:
		player_visual = PLAYER_BODY_SCENE.instantiate() as Node2D
		player_visual.name = "PlayerBody"
		player_actor.add_child(player_visual)
	player_visual.position = Vector2(-1.0, -62.0)
	var layered_sprite := player_visual.get_node("Node2D") as Node2D
	layered_sprite.scale = Vector2.ONE * 0.27
	var plate := _new_label(_player_display_name(), 12, Color("#FFF8FC"), HORIZONTAL_ALIGNMENT_CENTER)
	plate.name = "主控姓名"
	# 角色脚底约在本节点 y=6；文字基线紧贴脚下，与 NPC 姓名间距一致。
	plate.position = Vector2(-72, 2)
	plate.size = Vector2(144, 24)
	plate.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.07, 0.94))
	plate.add_theme_constant_override("outline_size", 5)
	player_actor.add_child(plate)


func _actor_visual_anchor(actor: Node2D) -> Vector2:
	# 立绘可以直接在场景编辑器里移动；姓名、点击区和靠近判定都以实际立绘为准。
	# 若之后需要单独微调判定，可在人物节点下添加名为“交互锚点”的 Marker2D。
	var custom_anchor := actor.get_node_or_null("交互锚点") as Node2D
	if custom_anchor != null:
		return custom_anchor.position
	var sprite := actor.get_node_or_null("像素小人") as Sprite2D
	if sprite != null:
		return sprite.position
	var director_art := actor.get_node_or_null("总监美术占位") as Control
	if director_art != null:
		return director_art.position + director_art.size * Vector2(0.5, 0.73)
	return Vector2.ZERO


func _actor_interaction_position(actor: Node2D) -> Vector2:
	return actor.to_global(_actor_visual_anchor(actor))


func _add_actor_nameplate(actor: Node2D, display_name: String, is_focus: bool, visual_anchor: Vector2) -> void:
	var label := _new_label(("录音成员 · " if is_focus else "") + display_name, 12, Color("#FFF8FC"), HORIZONTAL_ALIGNMENT_CENTER)
	label.position = visual_anchor + Vector2(-86, 53)
	label.size = Vector2(172, 25)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_color_override("font_outline_color", Color(0.04, 0.025, 0.06, 0.96))
	label.add_theme_constant_override("outline_size", 5)
	actor.add_child(label)


func _add_actor_click_target(actor: Node2D, actor_id: String, visual_anchor: Vector2) -> void:
	var click := Button.new()
	click.name = "交互点击区"
	click.position = visual_anchor + Vector2(-53, -94)
	click.size = Vector2(106, 153)
	click.flat = true
	click.focus_mode = Control.FOCUS_NONE
	click.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	click.pressed.connect(_on_actor_clicked.bind(actor_id))
	actor.add_child(click)


func _move_player(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if player_visual != null and player_visual.has_method("body_state"):
		player_visual.call("body_state", direction)
	if direction.length_squared() <= 0.001:
		return
	player_actor.position += direction.normalized() * PLAYER_SPEED * delta
	player_actor.position.x = clampf(player_actor.position.x, 70.0, 1082.0)
	player_actor.position.y = clampf(player_actor.position.y, 285.0, 565.0)


func _update_nearest_actor() -> void:
	var best_id := ""
	var best_distance := INTERACTION_DISTANCE
	for actor_id in actor_nodes:
		var is_available := (
			(String(actor_id) == "director" and current_location == "rest_room")
			or (String(actor_id) != "director" and current_location == "practice_room")
		)
		if not is_available:
			continue
		var actor := actor_nodes[actor_id] as Node2D
		var distance := player_actor.global_position.distance_to(_actor_interaction_position(actor))
		if distance < best_distance:
			best_distance = distance
			best_id = String(actor_id)
	nearest_actor = best_id
	if nearest_actor.is_empty():
		if interaction_hint != null:
			interaction_hint.text = "靠近人物后，粉色标记会显示可沟通对象　手机：P　笔记：N"
		proximity_ring.hide()
	else:
		if interaction_hint != null:
			interaction_hint.text = "按E与%s沟通" % _actor_display_name(nearest_actor)
		proximity_ring.global_position = _actor_interaction_position(actor_nodes[nearest_actor] as Node2D) + Vector2(-46, 35)
		proximity_ring.show()
		var alpha := 0.48 + sin(pulse_elapsed * 4.2) * 0.2
		proximity_ring.modulate.a = alpha


func _on_actor_clicked(actor_id: String) -> void:
	if not _world_is_interactive():
		return
	var actor := actor_nodes.get(actor_id) as Node2D
	if actor == null or player_actor.global_position.distance_to(_actor_interaction_position(actor)) >= INTERACTION_DISTANCE:
		_show_toast("再靠近%s一些" % _actor_display_name(actor_id))
		return
	_open_room_interaction(actor_id)


func _world_is_interactive() -> bool:
	return task_started and not ai_busy and not ending_shown and not _any_overlay_visible()


func _any_overlay_visible() -> bool:
	for overlay in [intro_overlay, interaction_overlay, phone_overlay, notebook_overlay, notice_overlay, clue_overlay, world_narration_overlay, map_overlay, solution_overlay, loading_overlay, ending_overlay]:
		if overlay != null and overlay.visible:
			return true
	return false


func _build_intro_overlay() -> void:
	intro_overlay = Control.new()
	intro_overlay.name = "前置剧情_沿用正式剧情UI"
	_full_rect(intro_overlay)
	intro_overlay.z_index = 190
	intro_overlay.hide()
	add_child(intro_overlay)

	var story_base := ColorRect.new()
	_full_rect(story_base)
	story_base.color = Color("#C9D5DA")
	story_base.mouse_filter = Control.MOUSE_FILTER_STOP
	intro_overlay.add_child(story_base)

	story_background = TextureRect.new()
	_full_rect(story_background)
	story_background.texture = BATHROOM_BACKGROUND
	story_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	story_background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	story_background.mouse_filter = Control.MOUSE_FILTER_STOP
	intro_overlay.add_child(story_background)

	story_scene_tint = ColorRect.new()
	_full_rect(story_scene_tint)
	story_scene_tint.color = Color(0.12, 0.10, 0.16, 0.16)
	story_scene_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intro_overlay.add_child(story_scene_tint)
	story_phone_blur = get_node("剧情UI布局/手机界面背景虚化") as ColorRect
	story_phone_blur.reparent(intro_overlay)
	story_phone_blur.z_index = 106
	story_phone_blur.hide()

	story_phone_art = _build_story_phone_art()
	story_phone_art.z_index = 110
	story_reading_blur = get_node("剧情UI布局/手机阅读背景虚化") as ColorRect
	story_reading_blur.reparent(intro_overlay)
	story_reading_blur.z_index = 109
	story_reading_blur.hide()

	var story_front_hud := get_node("剧情UI布局/前段剧情HUD") as Control
	story_front_hud.reparent(intro_overlay)
	story_front_hud.z_index = 25
	story_front_hud.show()
	story_location_panel = story_front_hud.get_node("场景时间") as Control
	story_location_label = story_location_panel.get_node("地点文字") as Label
	story_clock_label = story_location_panel.get_node("时间文字") as Label
	story_section = story_location_label
	story_title = _new_label("", 1, Color.TRANSPARENT, HORIZONTAL_ALIGNMENT_LEFT)
	story_title.hide()
	intro_overlay.add_child(story_title)

	story_narration_box = TextureRect.new()
	_full_rect(story_narration_box)
	story_narration_box.z_index = 110
	story_narration_box.texture = NARRATION_TEXTURE
	story_narration_box.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	story_narration_box.stretch_mode = TextureRect.STRETCH_SCALE
	story_narration_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intro_overlay.add_child(story_narration_box)
	story_narration_body = _new_rich_label("", 18, Color("#0E0D0F"))
	story_narration_body.position = Vector2(244, 439)
	story_narration_body.size = Vector2(661, 157)
	story_narration_body.add_theme_constant_override("line_separation", 8)
	story_narration_box.add_child(story_narration_body)

	story_dialogue_box = TextureRect.new()
	_full_rect(story_dialogue_box)
	story_dialogue_box.z_index = 110
	story_dialogue_box.texture = DIALOGUE_TEXTURE
	story_dialogue_box.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	story_dialogue_box.stretch_mode = TextureRect.STRETCH_SCALE
	story_dialogue_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intro_overlay.add_child(story_dialogue_box)
	story_dialogue_speaker = _new_label("", 24, Color("#E984B4"), HORIZONTAL_ALIGNMENT_CENTER)
	story_dialogue_speaker.position = Vector2(237, 386)
	story_dialogue_speaker.size = Vector2(134, 38)
	story_dialogue_speaker.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.56))
	story_dialogue_speaker.add_theme_constant_override("outline_size", 2)
	story_dialogue_box.add_child(story_dialogue_speaker)
	story_dialogue_body = _new_rich_label("", 18, Color("#0E0D0F"))
	story_dialogue_body.position = Vector2(279, 440)
	story_dialogue_body.size = Vector2(626, 141)
	story_dialogue_body.add_theme_constant_override("line_separation", 8)
	protagonist_italic_font = FontVariation.new()
	protagonist_italic_font.base_font = FONT
	var italic_transform := Transform2D.IDENTITY
	italic_transform.y = Vector2(-0.16, 1.0)
	protagonist_italic_font.variation_transform = italic_transform
	story_narration_body.add_theme_font_override("italics_font", protagonist_italic_font)
	story_dialogue_body.add_theme_font_override("italics_font", protagonist_italic_font)
	story_dialogue_box.add_child(story_dialogue_body)
	story_body = story_narration_body

	story_continue_hint = _new_label(
		CONTINUE_HINT_STYLE.TEXT,
		CONTINUE_HINT_STYLE.FONT_SIZE,
		Color("#6B5969"),
		HORIZONTAL_ALIGNMENT_RIGHT
	)
	story_continue_hint.position = Vector2(736, 582)
	story_continue_hint.size = Vector2(174, 28)
	story_continue_hint.z_index = 120
	story_continue_hint.hide()
	intro_overlay.add_child(story_continue_hint)
	story_continue_button = Button.new()
	story_continue_button.position = Vector2(0, 92)
	story_continue_button.size = Vector2(980, 556)
	story_continue_button.z_index = 119
	story_continue_button.flat = true
	story_continue_button.focus_mode = Control.FOCUS_NONE
	story_continue_button.pressed.connect(_on_story_continue_pressed)
	story_continue_button.hide()
	intro_overlay.add_child(story_continue_button)

	story_choice_overlay = get_node("剧情UI布局/可编辑剧情选项UI") as Control
	story_choice_overlay.reparent(intro_overlay)
	story_choice_overlay.z_index = 170
	story_choice_overlay.hide()
	var choice_card := story_choice_overlay.get_node("选项卡") as Panel
	story_choice_prompt = choice_card.get_node("提示文案") as Label
	story_choice_layouts = {
		1: choice_card.get_node("单选项布局"),
		2: choice_card.get_node("双选项布局"),
		3: choice_card.get_node("三选项布局")
	}
	for layout in story_choice_layouts.values():
		for child in (layout as Control).get_children():
			if child is Button:
				var choice_button := child as Button
				choice_button.pressed.connect(_on_story_choice_pressed.bind(choice_button.get_index()))
		(layout as Control).hide()

	story_input_overlay = get_node("剧情UI布局/自定义心声输入UI") as Control
	story_input_overlay.reparent(intro_overlay)
	story_input_overlay.z_index = 160
	story_input_overlay.hide()
	story_custom_input_frame = story_input_overlay.get_node("输入框背景") as TextureRect
	story_custom_prompt = story_input_overlay.get_node("提示文字") as Label
	story_custom_input = story_input_overlay.get_node("心声输入框") as TextEdit
	story_custom_send = story_input_overlay.get_node("确认按钮") as Button
	story_custom_gray_material = _create_story_custom_gray_material()
	story_custom_input_frame.material = story_custom_gray_material
	story_custom_send.material = story_custom_gray_material
	story_custom_input.add_theme_stylebox_override("read_only", StyleBoxEmpty.new())
	story_custom_input.focus_entered.connect(_on_story_custom_input_focus_entered)
	story_custom_input.text_changed.connect(_on_story_custom_input_changed)
	story_custom_send.pressed.connect(_on_story_custom_send)

	_build_story_schedule_overlay()

	story_notebook_button = story_front_hud.get_node("笔记本入口") as Button
	story_notebook_button.pressed.connect(_open_notebook)
	var story_notebook_notice := story_notebook_button.get_node("提示红点美术") as TextureRect
	story_notebook_notice.visible = notebook_has_unread
	notebook_notification_dots.append(story_notebook_notice)
	story_notebook_button.visible = not unlocked_notes.is_empty()
	story_narration_box.hide()
	story_dialogue_box.hide()


func _build_story_schedule_overlay() -> void:
	story_schedule_overlay = Control.new()
	story_schedule_overlay.name = "可视化日程表"
	_full_rect(story_schedule_overlay)
	story_schedule_overlay.z_index = 105
	story_schedule_overlay.hide()
	intro_overlay.add_child(story_schedule_overlay)
	story_schedule_rows.clear()
	story_schedule_decorations.clear()
	var cyan_back := ColorRect.new()
	_full_rect(cyan_back)
	cyan_back.color = Color("#CAE7EB")
	cyan_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	story_schedule_overlay.add_child(cyan_back)
	var upper_glow := ColorRect.new()
	upper_glow.position = Vector2(0, 0)
	upper_glow.size = Vector2(1152, 190)
	upper_glow.color = Color(0.94, 0.98, 0.98, 0.58)
	upper_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	story_schedule_overlay.add_child(upper_glow)
	var lower_wave := Polygon2D.new()
	lower_wave.polygon = PackedVector2Array([Vector2(0, 525), Vector2(240, 566), Vector2(454, 534), Vector2(720, 610), Vector2(932, 548), Vector2(1152, 588), Vector2(1152, 648), Vector2(0, 648)])
	lower_wave.color = Color("#E6B3CF")
	story_schedule_overlay.add_child(lower_wave)
	var purple_slash := Polygon2D.new()
	purple_slash.polygon = PackedVector2Array([Vector2(0, 72), Vector2(184, 0), Vector2(224, 0), Vector2(0, 126)])
	purple_slash.color = Color("#8D82B8")
	story_schedule_overlay.add_child(purple_slash)
	for side in range(2):
		for row_index in range(7):
			for column_index in range(6):
				var dot := Panel.new()
				var dot_size := 4.0 + float((row_index + column_index) % 3)
				var base_x := 42.0 if side == 0 else 1034.0
				dot.position = Vector2(base_x + column_index * 13.0, 176.0 + row_index * 13.0)
				dot.size = Vector2(dot_size, dot_size)
				dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
				dot.add_theme_stylebox_override("panel", _panel_style(Color(0.49, 0.61, 0.67, 0.22), Color.TRANSPARENT, 6, 0))
				story_schedule_overlay.add_child(dot)
	_add_schedule_star(Vector2(82, 92), 44, Color("#EFD47F"), -0.16)
	_add_schedule_star(Vector2(1012, 78), 30, Color("#D889B3"), 0.12)
	_add_schedule_star(Vector2(72, 442), 27, Color("#9B90C2"), -0.08)
	_add_schedule_star(Vector2(1040, 442), 40, Color("#F6E9B8"), 0.14)
	var card_shadow := Panel.new()
	card_shadow.position = Vector2(190, 50)
	card_shadow.size = Vector2(792, 552)
	card_shadow.add_theme_stylebox_override("panel", _panel_style(Color(0.31, 0.29, 0.42, 0.42), Color("#8D82AC"), 22, 3))
	story_schedule_overlay.add_child(card_shadow)
	story_schedule_card = Panel.new()
	story_schedule_card.name = "今日日程卡"
	story_schedule_card.position = Vector2(180, 40)
	story_schedule_card.size = Vector2(792, 552)
	story_schedule_card.pivot_offset = Vector2(396, 276)
	var card_style := _panel_style(Color("#FBFAF5"), Color("#8D82AC"), 22, 3)
	card_style.shadow_color = Color(0.24, 0.22, 0.32, 0.24)
	card_style.shadow_size = 12
	story_schedule_card.add_theme_stylebox_override("panel", card_style)
	story_schedule_overlay.add_child(story_schedule_card)
	var header_band := Panel.new()
	header_band.position = Vector2(16, 18)
	header_band.size = Vector2(760, 68)
	header_band.add_theme_stylebox_override("panel", _panel_style(Color("#D5EEF0"), Color("#9B90B7"), 14, 2))
	story_schedule_card.add_child(header_band)
	story_schedule_title_sticker = Control.new()
	story_schedule_title_sticker.position = Vector2(30, 6)
	story_schedule_title_sticker.size = Vector2(350, 64)
	story_schedule_title_sticker.pivot_offset = Vector2(175, 32)
	story_schedule_card.add_child(story_schedule_title_sticker)
	var sticker_shadow := Panel.new()
	sticker_shadow.position = Vector2(7, 7)
	sticker_shadow.size = Vector2(336, 54)
	sticker_shadow.add_theme_stylebox_override("panel", _panel_style(Color("#E7B1CE"), Color("#9B90B7"), 9, 2))
	story_schedule_title_sticker.add_child(sticker_shadow)
	var sticker := Panel.new()
	sticker.position = Vector2(0, 0)
	sticker.size = Vector2(336, 54)
	sticker.add_theme_stylebox_override("panel", _panel_style(Color("#FFFBEA"), Color("#9B90B7"), 9, 2))
	story_schedule_title_sticker.add_child(sticker)
	var title := _new_label("今日练习安排", 25, Color("#61577D"), HORIZONTAL_ALIGNMENT_CENTER)
	title.position = Vector2(18, 5)
	title.size = Vector2(300, 42)
	sticker.add_child(title)
	var title_star := _new_label("★", 23, Color("#D889B3"), HORIZONTAL_ALIGNMENT_CENTER)
	title_star.position = Vector2(298, -5)
	title_star.size = Vector2(42, 42)
	sticker.add_child(title_star)
	var hours_badge := Panel.new()
	hours_badge.position = Vector2(565, 29)
	hours_badge.size = Vector2(178, 40)
	hours_badge.add_theme_stylebox_override("panel", _panel_style(Color("#8175A9"), Color("#F7F3FA"), 20, 2))
	story_schedule_card.add_child(hours_badge)
	var hours := _new_label("8:00—24:00", 15, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	hours.position = Vector2(12, 3)
	hours.size = Vector2(154, 34)
	hours_badge.add_child(hours)
	var time_header := _new_label("时间", 13, Color("#6B6085"), HORIZONTAL_ALIGNMENT_CENTER)
	time_header.position = Vector2(44, 84)
	time_header.size = Vector2(150, 24)
	story_schedule_card.add_child(time_header)
	var plan_header := _new_label("安排", 13, Color("#6B6085"), HORIZONTAL_ALIGNMENT_LEFT)
	plan_header.position = Vector2(270, 84)
	plan_header.size = Vector2(180, 24)
	story_schedule_card.add_child(plan_header)
	story_schedule_timeline = ColorRect.new()
	story_schedule_timeline.position = Vector2(235, 136)
	story_schedule_timeline.size = Vector2(4, 320)
	story_schedule_timeline.color = Color("#D590B4")
	story_schedule_timeline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	story_schedule_card.add_child(story_schedule_timeline)
	var schedule_rows := [
		["8:00 ~ 9:30", "个人声乐练习时间"],
		["9:30 ~ 10:30", "团体声乐练习时间"],
		["10:30 ~ 11:00", "休息"],
		["11:00 ~ 16:00", "团体舞蹈练习时间"],
		["16:00 ~ 17:00", "休息"],
		["17:00 ~ 24:00", "个人舞蹈+人声灌录"]
	]
	var accent_colors := [Color("#81C6CE"), Color("#A69ACB"), Color("#E3C472"), Color("#81C6CE"), Color("#E3C472"), Color("#D48AAF")]
	for index in range(schedule_rows.size()):
		var row := Control.new()
		row.name = "日程_%d" % (index + 1)
		row.position = Vector2(24, 106 + index * 66)
		row.size = Vector2(744, 58)
		row.set_meta("base_position", row.position)
		story_schedule_card.add_child(row)
		story_schedule_rows.append(row)
		var accent: Color = accent_colors[index]
		var time_shadow := Panel.new()
		time_shadow.position = Vector2(5, 10)
		time_shadow.size = Vector2(182, 42)
		time_shadow.add_theme_stylebox_override("panel", _panel_style(accent, Color("#8D82AC"), 20, 1))
		row.add_child(time_shadow)
		var time_panel := Panel.new()
		time_panel.position = Vector2(0, 5)
		time_panel.size = Vector2(182, 42)
		time_panel.add_theme_stylebox_override("panel", _panel_style(Color("#8175A9"), Color("#F8F5FA"), 20, 2))
		row.add_child(time_panel)
		var time_label := _new_label(String(schedule_rows[index][0]), 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		time_label.position = Vector2(8, 3)
		time_label.size = Vector2(166, 36)
		time_panel.add_child(time_label)
		var node := Panel.new()
		node.position = Vector2(197, 11)
		node.size = Vector2(34, 34)
		node.pivot_offset = Vector2(17, 17)
		node.add_theme_stylebox_override("panel", _panel_style(Color("#FFFDF6"), accent, 17, 3))
		row.add_child(node)
		var node_star := _new_label("★", 15, accent, HORIZONTAL_ALIGNMENT_CENTER)
		node_star.position = Vector2(2, 1)
		node_star.size = Vector2(30, 30)
		node.add_child(node_star)
		var plan_shadow := Panel.new()
		plan_shadow.position = Vector2(246, 6)
		plan_shadow.size = Vector2(474, 52)
		plan_shadow.add_theme_stylebox_override("panel", _panel_style(accent, Color("#8D82AC"), 12, 1))
		row.add_child(plan_shadow)
		var plan_panel := Panel.new()
		plan_panel.position = Vector2(238, 0)
		plan_panel.size = Vector2(474, 52)
		var plan_fill := Color("#F6E7EF") if index == 5 else Color("#FFFDF7")
		plan_panel.add_theme_stylebox_override("panel", _panel_style(plan_fill, Color("#8D82AC"), 12, 2))
		row.add_child(plan_panel)
		var plan_label := _new_label(String(schedule_rows[index][1]), 16, Color("#3F3264"), HORIZONTAL_ALIGNMENT_LEFT)
		plan_label.position = Vector2(24, 4)
		plan_label.size = Vector2(424, 44)
		plan_panel.add_child(plan_label)
	_set_control_tree_mouse_filter(story_schedule_overlay, Control.MOUSE_FILTER_IGNORE)


func _add_schedule_star(star_position: Vector2, font_size: int, color: Color, angle: float) -> void:
	var star := _new_label("★", font_size, color, HORIZONTAL_ALIGNMENT_CENTER)
	star.position = star_position
	star.size = Vector2(font_size + 16, font_size + 16)
	star.pivot_offset = star.size * 0.5
	star.rotation = angle
	star.set_meta("base_rotation", angle)
	star.add_theme_color_override("font_outline_color", Color.WHITE)
	star.add_theme_constant_override("outline_size", 3)
	story_schedule_overlay.add_child(star)
	story_schedule_decorations.append(star)


func _build_story_phone_art() -> Control:
	var view := get_node("剧情UI布局/来电手机UI") as Control
	story_phone_base_position = view.position
	view.reparent(intro_overlay)
	view.hide()
	story_phone_screen = view.get_node("手机屏幕") as Control
	story_phone_avatar_panel = story_phone_screen.get_node("头像框") as Panel
	story_phone_avatar = story_phone_avatar_panel.get_node("李智妍头像") as TextureRect
	story_phone_name = story_phone_screen.get_node("联系人姓名") as Label
	story_phone_status = story_phone_screen.get_node("通话状态") as Label
	story_phone_call_icon = story_phone_screen.get_node("通话状态点") as Label
	story_phone_body = story_phone_screen.get_node("通话正文") as RichTextLabel
	story_phone_choices = story_phone_screen.get_node("通话选项") as VBoxContainer
	story_phone_continue_hint = story_phone_screen.get_node("继续提示") as Label
	story_phone_privacy = story_phone_screen.get_node("休息时间") as RichTextLabel
	story_phone_incoming_hint = story_phone_screen.get_node("来电中提示") as Label
	story_phone_reject_thought = view.get_node("拒接内心气泡") as Control
	story_phone_accept_thought = view.get_node("接听内心气泡") as Control
	story_phone_reject = view.get_node("拒接按钮美术") as TextureRect
	story_phone_accept = view.get_node("接听按钮美术") as TextureRect
	story_phone_hangup = view.get_node("挂断按钮美术") as TextureRect
	story_phone_reject_button = view.get_node("拒接热区") as Button
	story_phone_reject_button.pressed.connect(_on_incoming_phone_pressed.bind(0))
	story_phone_accept_button = view.get_node("接听热区") as Button
	story_phone_accept_button.pressed.connect(_on_incoming_phone_pressed.bind(1))
	return view


func _create_incoming_thought_bubble(thought_text: String, action_text: String, bubble_position: Vector2, flip_horizontal: bool, action_color: Color) -> Control:
	var bubble := Control.new()
	bubble.position = bubble_position
	bubble.size = Vector2(190, 143)
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bubble_atlas := AtlasTexture.new()
	bubble_atlas.atlas = THOUGHT_BUBBLE_TEXTURE
	bubble_atlas.region = Rect2(414, 184, 323, 242)
	var art := TextureRect.new()
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.texture = bubble_atlas
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_SCALE
	art.flip_h = flip_horizontal
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.add_child(art)
	var italic_font := FontVariation.new()
	italic_font.base_font = FONT
	var italic_transform := Transform2D.IDENTITY
	italic_transform.y = Vector2(-0.16, 1.0)
	italic_font.variation_transform = italic_transform
	var thought := _new_label(thought_text, 12, Color("#4A4654"), HORIZONTAL_ALIGNMENT_CENTER)
	thought.position = Vector2(23, 27)
	thought.size = Vector2(144, 53)
	thought.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	thought.add_theme_font_override("font", italic_font)
	thought.add_theme_constant_override("line_spacing", 2)
	thought.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.add_child(thought)
	var action := _new_label(action_text, 12, action_color, HORIZONTAL_ALIGNMENT_CENTER)
	action.position = Vector2(25, 89)
	action.size = Vector2(140, 25)
	action.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.82))
	action.add_theme_constant_override("outline_size", 2)
	action.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.add_child(action)
	return bubble


func _full_phone_art(texture: Texture2D) -> TextureRect:
	var layer := TextureRect.new()
	_full_rect(layer)
	layer.texture = texture
	layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	layer.stretch_mode = TextureRect.STRETCH_SCALE
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return layer


func _cropped_phone_art(texture: Texture2D, region: Rect2, position: Vector2) -> TextureRect:
	var atlas := AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = region
	var layer := TextureRect.new()
	layer.position = position
	layer.size = region.size
	layer.texture = atlas
	layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	layer.stretch_mode = TextureRect.STRETCH_SCALE
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return layer


func _set_story_mode(mode: String) -> void:
	current_story_mode = mode
	var phone_visible := mode in ["phone", "incoming_phone"]
	story_phone_art.visible = phone_visible
	story_location_panel.visible = mode not in ["phone", "incoming_phone"]
	story_background.show()
	# 前置剧情始终发生在同一间卫生间；手机只是叠加层，不替换场景背景。
	story_background.texture = BATHROOM_BACKGROUND
	story_background.modulate = Color.WHITE
	story_phone_blur.visible = mode == "incoming_phone"
	story_reading_blur.hide()
	if mode == "phone":
		story_phone_art.position = story_phone_base_position
	match mode:
		"bathroom":
			story_location_label.text = "公司卫生间"
			story_clock_label.text = "16:00"
			story_scene_tint.color = Color.TRANSPARENT
		"incoming_phone":
			story_location_label.text = "公司卫生间"
			story_clock_label.text = "16:09"
			story_scene_tint.color = Color(0.18, 0.20, 0.23, 0.18)
		"phone":
			story_location_label.text = "MimeowWork"
			story_clock_label.text = "网络语音通话"
			story_scene_tint.color = Color(0.06, 0.08, 0.12, 0.12)
		_:
			story_location_label.text = "练习日程"
			story_clock_label.text = "16:00"
			story_scene_tint.color = Color(0.08, 0.06, 0.11, 0.18)
	story_narration_box.hide()
	story_dialogue_box.hide()
	story_choice_overlay.hide()
	story_input_overlay.hide()
	if mode == "incoming_phone":
		story_schedule_overlay.modulate = Color.WHITE
		story_schedule_overlay.show()
	else:
		story_schedule_overlay.hide()
	story_continue_hint.hide()
	story_continue_button.hide()
	story_phone_body.hide()
	story_phone_choices.hide()
	story_phone_continue_hint.hide()


func _configure_story_phone_incoming(allow_reject: bool) -> void:
	story_phone_name.text = "李智妍"
	story_phone_name.add_theme_color_override(
		"font_color",
		SPEAKER_NAME_PALETTE.color_for("李智妍")
	)
	story_phone_status.text = "语音来电……"
	story_phone_call_icon.hide()
	story_phone_body.hide()
	story_phone_choices.hide()
	story_phone_continue_hint.hide()
	story_phone_privacy.show()
	story_phone_incoming_hint.hide()
	story_phone_reject.visible = allow_reject
	story_phone_reject_thought.visible = allow_reject
	story_phone_reject_button.visible = allow_reject
	story_phone_accept.show()
	story_phone_accept_thought.show()
	story_phone_accept_button.show()
	story_phone_hangup.hide()


func _configure_story_phone_connected() -> void:
	story_phone_avatar_panel.position = Vector2(20, 17)
	story_phone_avatar_panel.size = Vector2(52, 52)
	story_phone_avatar.position = Vector2.ZERO
	story_phone_avatar.size = Vector2(52, 52)
	story_phone_name.position = Vector2(86, 13)
	story_phone_name.size = Vector2(215, 30)
	story_phone_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	story_phone_name.text = "李智妍"
	story_phone_name.add_theme_color_override(
		"font_color",
		SPEAKER_NAME_PALETTE.color_for("李智妍")
	)
	story_phone_status.position = Vector2(86, 42)
	story_phone_status.size = Vector2(215, 24)
	story_phone_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	story_phone_status.text = "通话中"
	story_phone_call_icon.position = Vector2(300, 15)
	story_phone_call_icon.size = Vector2(38, 26)
	story_phone_call_icon.show()
	story_phone_call_icon.add_theme_color_override("font_color", Color("#ED5FA8"))
	story_phone_privacy.hide()
	story_phone_incoming_hint.hide()
	story_phone_reject.hide()
	story_phone_reject_thought.hide()
	story_phone_reject_button.hide()
	story_phone_accept.hide()
	story_phone_accept_thought.hide()
	story_phone_accept_button.hide()
	story_phone_hangup.show()


func _await_incoming_phone(allow_reject: bool) -> int:
	_set_story_mode("incoming_phone")
	last_phone_counterpart_text = ""
	_configure_story_phone_incoming(allow_reject)
	story_phone_art.position = story_phone_base_position + Vector2(0, 648)
	story_phone_art.modulate.a = 0.96
	var enter := create_tween().set_parallel(true)
	enter.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	enter.tween_property(story_phone_art, "position:y", story_phone_base_position.y, 0.48)
	enter.tween_property(story_phone_art, "modulate:a", 1.0, 0.3)
	await enter.finished
	var vibrate := create_tween()
	for offset in [-7.0, 6.0, -5.0, 4.0, 0.0]:
		vibrate.tween_property(story_phone_art, "position:x", story_phone_base_position.x + offset, 0.045)
	await vibrate.finished
	story_is_waiting = true
	var selected: int = await story_choice_selected
	story_is_waiting = false
	if selected == 0:
		var leave := create_tween()
		leave.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		leave.tween_property(story_phone_art, "position:y", story_phone_base_position.y + 648.0, 0.3)
		await leave.finished
		_set_story_mode("bathroom")
		return 0
	_set_story_mode("phone")
	_configure_story_phone_connected()
	return 1


func _on_incoming_phone_pressed(index: int) -> void:
	if current_story_mode != "incoming_phone" or not story_is_waiting:
		return
	story_phone_reject_button.disabled = true
	story_phone_accept_button.disabled = true
	story_choice_selected.emit(index)
	story_phone_reject_button.disabled = false
	story_phone_accept_button.disabled = false


func _story_page(section_text: String, title_text: String, body_text: String, choices: Array[String], mode: String, is_inner_thought := false) -> int:
	_set_story_mode(mode)
	story_location_panel.visible = mode != "phone" and not section_text.is_empty()
	_set_story_section(section_text)
	story_title.text = title_text
	var as_dialogue := section_text == "只有你听见"
	await _present_story_text("你" if as_dialogue else "", body_text, as_dialogue, is_inner_thought)
	return await _present_story_choices(choices, mode, title_text)


func _set_story_section(section_text: String) -> void:
	if section_text.is_empty():
		return
	var section_parts := section_text.split(" · ", false, 1)
	story_location_label.text = String(section_parts[0])
	if section_parts.size() > 1:
		story_clock_label.text = String(section_parts[1])


func _present_schedule_table() -> void:
	_set_story_mode("schedule")
	story_location_panel.hide()
	story_narration_box.hide()
	story_dialogue_box.hide()
	for ambient in story_schedule_ambient_tweens:
		if ambient != null:
			ambient.kill()
	story_schedule_ambient_tweens.clear()
	story_schedule_overlay.show()
	story_schedule_overlay.modulate.a = 0.0
	story_schedule_card.position = Vector2(180, 58)
	story_schedule_card.scale = Vector2(0.91, 0.91)
	story_schedule_title_sticker.rotation = -0.085
	story_schedule_title_sticker.scale = Vector2(0.82, 0.82)
	story_schedule_title_sticker.modulate.a = 0.0
	story_schedule_timeline.size = Vector2(4, 0)
	for index in range(story_schedule_rows.size()):
		var row := story_schedule_rows[index]
		var base_position: Vector2 = row.get_meta("base_position", row.position)
		row.position = base_position + Vector2(-30 if index % 2 == 0 else 30, 0)
		row.pivot_offset = row.size * 0.5
		row.scale = Vector2(0.97, 0.97)
		row.modulate.a = 0.0
	for decoration in story_schedule_decorations:
		decoration.scale = Vector2(0.72, 0.72)
		decoration.modulate.a = 0.0
	var enter := create_tween().set_parallel(true)
	enter.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	enter.tween_property(story_schedule_overlay, "modulate:a", 1.0, 0.20)
	enter.tween_property(story_schedule_card, "position", Vector2(180, 40), 0.34)
	enter.tween_property(story_schedule_card, "scale", Vector2.ONE, 0.34)
	enter.tween_property(story_schedule_title_sticker, "rotation", -0.015, 0.38).set_delay(0.06)
	enter.tween_property(story_schedule_title_sticker, "scale", Vector2.ONE, 0.34).set_delay(0.06)
	enter.set_trans(Tween.TRANS_CUBIC)
	enter.tween_property(story_schedule_title_sticker, "modulate:a", 1.0, 0.20).set_delay(0.06)
	for decoration_index in range(story_schedule_decorations.size()):
		var decoration := story_schedule_decorations[decoration_index]
		enter.set_trans(Tween.TRANS_BACK)
		enter.tween_property(decoration, "scale", Vector2.ONE, 0.28).set_delay(0.08 + decoration_index * 0.04)
		enter.set_trans(Tween.TRANS_CUBIC)
		enter.tween_property(decoration, "modulate:a", 1.0, 0.18).set_delay(0.08 + decoration_index * 0.04)
	await enter.finished
	var timeline := create_tween()
	timeline.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	timeline.tween_property(story_schedule_timeline, "size", Vector2(4, 320), 0.48)
	for index in range(story_schedule_rows.size()):
		var row := story_schedule_rows[index]
		var base_position: Vector2 = row.get_meta("base_position", row.position)
		var delay := index * 0.055
		var row_enter := create_tween().set_parallel(true)
		row_enter.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		row_enter.tween_property(row, "position", base_position, 0.30).set_delay(delay)
		row_enter.tween_property(row, "scale", Vector2.ONE, 0.30).set_delay(delay)
		row_enter.set_trans(Tween.TRANS_CUBIC)
		row_enter.tween_property(row, "modulate:a", 1.0, 0.19).set_delay(delay)
	await get_tree().create_timer(0.64).timeout
	if not story_schedule_rows.is_empty():
		var final_row := story_schedule_rows[-1]
		var final_pulse := create_tween()
		final_pulse.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		final_pulse.tween_property(final_row, "scale", Vector2(1.007, 1.007), 0.12)
		final_pulse.tween_property(final_row, "scale", Vector2.ONE, 0.16)
	for decoration_index in range(story_schedule_decorations.size()):
		var decoration := story_schedule_decorations[decoration_index]
		var twinkle := decoration.create_tween().set_loops()
		twinkle.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		twinkle.tween_property(decoration, "scale", Vector2(1.05, 1.05), 0.72 + decoration_index * 0.08)
		twinkle.tween_property(decoration, "scale", Vector2.ONE, 0.72 + decoration_index * 0.08)
		story_schedule_ambient_tweens.append(twinkle)
	var default_hint_position := story_continue_hint.position
	story_continue_hint.position = Vector2(736, 548)
	await _await_story_continue()
	story_continue_hint.position = default_hint_position


func _present_schedule_summary() -> void:
	story_location_panel.hide()
	story_dialogue_box.hide()
	story_choice_overlay.hide()
	story_input_overlay.hide()
	story_reading_blur.show()
	story_reading_blur.modulate.a = 0.0
	var blur_in := create_tween()
	blur_in.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	blur_in.tween_property(story_reading_blur, "modulate:a", 1.0, 0.30)
	await blur_in.finished
	story_narration_box.show()
	story_narration_box.modulate.a = 0.0
	var box_in := create_tween()
	box_in.tween_property(story_narration_box, "modulate:a", 1.0, 0.18)
	await box_in.finished
	story_body = story_narration_body
	var lead_text := "不光是声乐，舞蹈也跟了上来。\n练习时间从之前的每天八小时变成了惊人的"
	await _story_type_into(story_narration_body, lead_text)
	story_continue_button.hide()
	var effect_text := "每天十六小时。"
	var effect_labels: Array[Label] = []
	var shake_tweens: Array[Tween] = []
	var last_line := "练习时间从之前的每天八小时变成了惊人的"
	var effect_x := story_narration_body.position.x + FONT.get_string_size(last_line, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x - 2.0
	var effect_y := story_narration_body.position.y + FONT.get_height(18) + 3.0
	var cursor_x := effect_x
	var target_scales := [0.96, 1.05, 1.18, 1.26, 1.12, 1.02, 0.82]
	var vertical_offsets := [1.0, -2.0, 2.0, -4.0, 1.0, -1.0, 5.0]
	var base_rotations := [-0.045, 0.025, -0.065, 0.055, -0.030, 0.040, 0.0]
	for index in range(effect_text.length()):
		var character := effect_text.substr(index, 1)
		var is_period := index == effect_text.length() - 1
		var font_size := 19 if is_period else 27
		var glyph_color := Color("#655A83") if index < 2 else Color("#C75088")
		if is_period:
			glyph_color = Color("#0E0D0F")
		var glyph := _new_label(character, font_size, glyph_color, HORIZONTAL_ALIGNMENT_CENTER)
		glyph.name = "十六小时特效字_%d" % index
		glyph.position = Vector2(cursor_x, effect_y + float(vertical_offsets[index]))
		glyph.size = Vector2(30, 38)
		glyph.pivot_offset = glyph.size * 0.5
		glyph.rotation = float(base_rotations[index])
		glyph.scale = Vector2(0.28, 0.28)
		glyph.modulate.a = 0.0
		glyph.z_index = 4
		glyph.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.92))
		glyph.add_theme_constant_override("outline_size", 3)
		story_narration_box.add_child(glyph)
		effect_labels.append(glyph)
		var target_scale := Vector2.ONE * float(target_scales[index])
		glyph.set_meta("effect_base_position", glyph.position)
		glyph.set_meta("effect_target_scale", target_scale)
		var pop := glyph.create_tween().set_parallel(true)
		pop.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		pop.tween_property(glyph, "scale", target_scale * 1.18, 0.24).set_delay(index * 0.055)
		pop.set_trans(Tween.TRANS_CUBIC)
		pop.tween_property(glyph, "modulate:a", 1.0, 0.12).set_delay(index * 0.055)
		cursor_x += 22.0 if is_period else 28.0
	await get_tree().create_timer(0.62).timeout
	for index in range(effect_labels.size() - 1):
		var glyph := effect_labels[index]
		var base_position: Vector2 = glyph.get_meta("effect_base_position")
		var shake := glyph.create_tween().set_loops()
		shake.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		var duration := 0.055 + float(index % 3) * 0.012
		shake.tween_property(glyph, "position", base_position + Vector2(2.0 + index % 2, -2.0), duration)
		shake.tween_property(glyph, "position", base_position + Vector2(-2.0, 2.0 + index % 2), duration)
		shake.tween_property(glyph, "position", base_position + Vector2(1.0, 1.0), duration)
		shake.tween_property(glyph, "position", base_position, duration)
		shake_tweens.append(shake)
	await _await_story_continue()
	for shake in shake_tweens:
		if shake != null:
			shake.kill()
	for glyph in effect_labels:
		glyph.queue_free()
	story_narration_body.text = ""
	var page_turn := create_tween()
	page_turn.tween_property(story_narration_box, "modulate:a", 0.0, 0.10)
	await page_turn.finished
	var next_page := create_tween()
	next_page.tween_property(story_narration_box, "modulate:a", 1.0, 0.12)
	await next_page.finished
	await _story_type_into(story_narration_body, "[i]果然，资本是不把人当人的。。。[/i]")
	await _await_story_continue()
	story_narration_body.text = ""
	story_narration_box.hide()


func _close_schedule_sequence() -> void:
	for ambient in story_schedule_ambient_tweens:
		if ambient != null:
			ambient.kill()
	story_schedule_ambient_tweens.clear()
	story_schedule_overlay.hide()
	story_reading_blur.hide()


func _present_mood_choices() -> int:
	story_location_panel.hide()
	story_narration_box.hide()
	story_dialogue_box.hide()
	story_title.text = "镜子不会向上汇报"
	return await _present_story_choices(
		["这种层层压榨的职场游戏真是无聊透顶！", "底层员工真是没人权，我一定要爬上去！", "【请输入文本】"],
		"bathroom",
		story_title.text
	)


func _phone_page(speaker: String, body_text: String, choices: Array[String] = []) -> int:
	_set_story_mode("phone")
	_configure_story_phone_connected()
	story_title.text = speaker
	var blocks := _parse_phone_blocks(body_text)
	if blocks.is_empty():
		if speaker == "旁白" or speaker == "电话收尾":
			await _present_story_text("旁白", body_text, false)
		elif speaker in ["主控", "你"]:
			await _present_story_text(speaker, body_text, true)
		else:
			_remember_phone_counterpart(body_text)
			await _present_story_text(speaker, body_text, true)
	else:
		for block in blocks:
			var block_speaker := String(block.get("speaker", ""))
			var block_text := String(block.get("text", ""))
			if block_speaker == "主控":
				await _present_story_text(block_speaker, block_text, true)
			elif block_speaker == "旁白":
				await _present_story_text(block_speaker, block_text, false)
			else:
				_remember_phone_counterpart(block_text)
				await _present_story_text(block_speaker, block_text, true)
	return await _present_story_choices(choices, "phone", speaker)


func _remember_phone_counterpart(text_value: String) -> void:
	text_value = _member_display_text(text_value)
	var display_text := text_value.replace("\r", "")
	while display_text.contains("\n\n"):
		display_text = display_text.replace("\n\n", "\n")
	# 选项页会复述对方刚说完的最后一页。这里必须沿用通话正文的语义分页，
	# 否则按固定字数重新截取时，摘要可能从“位？”之类的残句开始。
	var pages := _phone_paginate(display_text, 44)
	last_phone_counterpart_text = pages[-1] if not pages.is_empty() else display_text.strip_edges()


func _present_story_text(speaker: String, text_value: String, dialogue: bool, is_inner_thought := false) -> void:
	if speaker not in ["你", "主控"] or is_inner_thought:
		speaker = _member_display_text(speaker)
		text_value = _member_display_text(text_value)
	story_choice_overlay.hide()
	story_input_overlay.hide()
	story_continue_hint.hide()
	story_phone_continue_hint.hide()
	story_continue_button.hide()
	var phone_mode := current_story_mode == "phone"
	var is_protagonist := dialogue and speaker in ["你", "主控"]
	var in_phone_screen := phone_mode and dialogue and not is_protagonist
	story_reading_blur.visible = phone_mode and not in_phone_screen and not is_protagonist
	if in_phone_screen:
		story_narration_box.hide()
		story_dialogue_box.hide()
		story_phone_choices.hide()
		_show_phone_text(last_phone_counterpart_text)
		story_body = story_phone_body
	else:
		if phone_mode and is_protagonist:
			# 主控说话时，下方沿用彩色角色对话框；手机仍停在李智妍的上一句。
			_show_phone_text(last_phone_counterpart_text)
		else:
			story_phone_body.hide()
		story_narration_box.visible = not dialogue
		story_dialogue_box.visible = dialogue
		story_body = story_dialogue_body if dialogue else story_narration_body
		if dialogue:
			story_dialogue_speaker.text = "你" if speaker in ["你", "主控"] else speaker
			story_dialogue_speaker.add_theme_color_override(
				"font_color",
				SPEAKER_NAME_PALETTE.color_for(speaker)
			)
	var display_text := text_value.replace("\r", "")
	while display_text.contains("\n\n"):
		display_text = display_text.replace("\n\n", "\n")
	if is_protagonist or is_inner_thought:
		display_text = _strip_outer_speech_quotes(display_text)
	var preferred_length := 48 if in_phone_screen else (96 if is_protagonist else (60 if dialogue else 72))
	var pages := _phone_paginate(display_text, preferred_length) if in_phone_screen else _story_paginate(display_text, preferred_length, true)
	for page in pages:
		# 主控真正说出口的台词使用正体；只有明确标记为内心活动的文字使用斜体。
		var presented_page := "[i]%s[/i]" % page if is_inner_thought else page
		await _story_type_into(story_body, presented_page)
		await _await_story_continue()
		story_body.text = ""
	story_narration_box.hide()
	story_dialogue_box.hide()
	story_phone_body.hide()
	story_reading_blur.hide()


func _show_phone_text(text_value: String) -> void:
	story_phone_body.position = Vector2(22, 98)
	story_phone_body.size = Vector2(321, 184)
	story_phone_body.text = _bbcode_escape(text_value) if not text_value.is_empty() else "……"
	story_phone_body.visible_characters = -1
	story_phone_body.show()


func _strip_outer_speech_quotes(text_value: String) -> String:
	var cleaned_lines: Array[String] = []
	for raw_line in text_value.split("\n", true):
		var line := String(raw_line).strip_edges()
		if line.length() >= 2 and ((line.begins_with("“") and line.ends_with("”")) or (line.begins_with("\"") and line.ends_with("\""))):
			line = line.substr(1, line.length() - 2).strip_edges()
		cleaned_lines.append(line)
	return "\n".join(cleaned_lines).strip_edges()


func _story_type_into(label: RichTextLabel, text_value: String) -> void:
	label.text = text_value
	label.visible_characters = 0
	label.modulate.a = 0.72
	story_is_typing = true
	story_skip_typing = false
	story_continue_button.show()
	var fade := create_tween()
	fade.tween_property(label, "modulate:a", 1.0, 0.16)
	var character_count := label.get_total_character_count()
	for index in range(character_count):
		if story_skip_typing:
			break
		label.visible_characters = index + 1
		await get_tree().create_timer(0.008).timeout
	label.visible_characters = -1
	story_is_typing = false
	story_skip_typing = false


func _await_story_continue() -> void:
	story_is_waiting = true
	story_continue_button.show()
	var hint := story_phone_continue_hint if story_body == story_phone_body else story_continue_hint
	hint.show()
	hint.modulate.a = 0.52
	var pulse := create_tween().set_loops()
	pulse.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pulse.tween_property(hint, "modulate:a", 1.0, 0.58)
	pulse.tween_property(hint, "modulate:a", 0.52, 0.58)
	await story_choice_selected
	pulse.kill()
	story_is_waiting = false
	hint.hide()
	story_continue_button.hide()


func _present_story_choices(choices: Array[String], mode: String, title_text: String) -> int:
	if choices.is_empty():
		return 0
	if mode != "phone" and choices.size() == 1 and _is_story_continue_label(choices[0]):
		return 0
	if mode == "phone":
		story_reading_blur.hide()
		story_phone_continue_hint.hide()
		story_continue_button.hide()
		for child in story_phone_choices.get_children():
			story_phone_choices.remove_child(child)
			child.queue_free()
		story_phone_body.position = Vector2(22, 92)
		story_phone_body.size = Vector2(321, 76)
		story_phone_body.text = _bbcode_escape(last_phone_counterpart_text) if not last_phone_counterpart_text.is_empty() else "……"
		story_phone_body.visible_characters = -1
		story_phone_body.show()
		story_phone_accept.hide()
		story_phone_reject.hide()
		story_phone_hangup.show()
		for index in range(choices.size()):
			var phone_button := Button.new()
			phone_button.custom_minimum_size = Vector2(321, 48)
			phone_button.text = _strip_outer_speech_quotes(choices[index])
			phone_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			phone_button.add_theme_font_override("font", FONT)
			phone_button.add_theme_font_size_override("font_size", 13)
			phone_button.add_theme_color_override("font_color", Color("#315563"))
			phone_button.add_theme_stylebox_override("normal", _panel_style(Color("#EAF6F8"), Color("#92C8D5"), 9, 1))
			phone_button.add_theme_stylebox_override("hover", _panel_style(Color("#D9EFF4"), Color("#D15A88"), 9, 2))
			phone_button.add_theme_stylebox_override("pressed", _panel_style(Color("#CDE8EE"), Color("#B94C7C"), 9, 2))
			phone_button.pressed.connect(_on_story_choice_pressed.bind(index))
			story_phone_choices.add_child(phone_button)
		story_phone_choices.show()
		story_is_waiting = true
		var phone_selected: int = await story_choice_selected
		story_is_waiting = false
		story_phone_choices.hide()
		story_phone_body.hide()
		if story_phone_status.text.contains("通话中"):
			story_phone_hangup.show()
		return phone_selected
	story_continue_button.hide()
	story_continue_hint.hide()
	story_choice_prompt.text = "✦ 你此刻在想—— ✦" if title_text == "镜子不会向上汇报" else "✦ 你打算怎么做？ ✦"
	for layout in story_choice_layouts.values():
		(layout as Control).hide()
	story_choices = story_choice_layouts.get(mini(choices.size(), 3)) as Control
	if story_choices == null:
		return 0
	story_choices.show()
	var visible_buttons: Array[Button] = []
	for child in story_choices.get_children():
		if child is Button:
			visible_buttons.append(child as Button)
	for index in mini(choices.size(), visible_buttons.size()):
		var button := visible_buttons[index]
		button.text = _strip_outer_speech_quotes(choices[index])
		button.button_pressed = false
		button.disabled = false
	story_choice_overlay.show()
	story_choice_overlay.modulate.a = 0.0
	var enter := create_tween()
	enter.tween_property(story_choice_overlay, "modulate:a", 1.0, 0.18)
	story_is_waiting = true
	var selected: int = await story_choice_selected
	if enter != null and enter.is_running():
		enter.kill()
	story_is_waiting = false
	story_choice_overlay.hide()
	return selected


func _on_story_continue_pressed() -> void:
	if story_is_typing:
		story_skip_typing = true
		return
	if story_is_waiting and not story_choice_overlay.visible and not story_input_overlay.visible:
		story_choice_selected.emit(0)


func _on_story_choice_pressed(index: int) -> void:
	if not story_is_waiting or ai_busy:
		return
	_play_click()
	if story_choices != null:
		for child in story_choices.get_children():
			if child is Button:
				(child as Button).disabled = true
	for child in story_phone_choices.get_children():
		(child as Button).disabled = true
	story_choice_selected.emit(index)


func _request_custom_monologue() -> String:
	_set_story_mode("bathroom")
	story_location_label.text = "公司卫生间"
	story_clock_label.text = "16:00"
	story_title.text = "只有镜子听得见"
	story_narration_box.hide()
	story_dialogue_box.hide()
	story_choice_overlay.hide()
	story_input_overlay.show()
	_set_story_custom_submitted(false)
	story_custom_input.placeholder_text = "输入文本……"
	story_custom_input.clear()
	story_custom_input.grab_focus()
	story_is_waiting = true
	await story_choice_selected
	story_is_waiting = false
	story_input_overlay.hide()
	return inner_monologue


func _on_story_custom_input_changed() -> void:
	story_custom_input.placeholder_text = "输入文本……" if story_custom_input.text.is_empty() and not story_custom_input.has_focus() else ""


func _on_story_custom_input_focus_entered() -> void:
	# 点击输入框时立即清掉提示，避免提示字和玩家输入叠在一起。
	story_custom_input.placeholder_text = ""


func _create_story_custom_gray_material() -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
uniform float submitted : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 source = texture(TEXTURE, UV);
	float luminance = dot(source.rgb, vec3(0.299, 0.587, 0.114));
	vec3 light_gray = mix(vec3(luminance), vec3(0.88), 0.38);
	source.rgb = mix(source.rgb, light_gray, submitted);
	COLOR = source * COLOR;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("submitted", 0.0)
	return material


func _set_story_custom_submitted(submitted: bool) -> void:
	story_custom_gray_material.set_shader_parameter("submitted", 1.0 if submitted else 0.0)
	story_custom_input.editable = not submitted
	story_custom_input.mouse_filter = Control.MOUSE_FILTER_IGNORE if submitted else Control.MOUSE_FILTER_STOP
	story_custom_send.disabled = submitted
	story_custom_prompt.add_theme_color_override("font_color", Color("#A4A4AA") if submitted else Color("#50546E"))
	story_custom_input.add_theme_color_override("font_color", Color("#A4A4AA") if submitted else Color("#50546E"))
	story_custom_input.add_theme_color_override("font_readonly_color", Color("#A4A4AA"))
	if submitted:
		story_custom_input.release_focus()


func _on_story_custom_send() -> void:
	if not story_is_waiting or ai_busy:
		return
	var user_text := story_custom_input.text.strip_edges()
	if user_text.is_empty():
		story_custom_input.placeholder_text = "至少写下一句话。这里没有人会听见。"
		_shake(story_custom_input)
		return
	_play_click()
	ai_busy = true
	# 保留已提交的输入画面，但对话框与按钮统一变为浅灰色、不可再次操作。
	# 不使用 Godot 默认的深灰只读框，也不额外展示加载文案。
	_set_story_custom_submitted(true)
	var generated_monologue: String = await ai_service.request_inner_monologue(user_text)
	inner_monologue = _strip_outer_speech_quotes(generated_monologue)
	ai_busy = false
	story_choice_selected.emit(99)


func _parse_phone_blocks(text_value: String) -> Array[Dictionary]:
	var blocks: Array[Dictionary] = []
	if not text_value.contains("[b]"):
		return blocks
	for raw_segment in text_value.split("[b]", false):
		var segment := String(raw_segment)
		var end_tag := segment.find("[/b]")
		if end_tag < 0:
			continue
		var speaker := segment.substr(0, end_tag).strip_edges()
		var content := segment.substr(end_tag + 4).strip_edges()
		if not speaker.is_empty() and not content.is_empty():
			blocks.append({"speaker": speaker, "text": content})
	return blocks


func _phone_paginate(text_value: String, preferred_length: int) -> Array[String]:
	# 通话框较窄，长台词必须分页；但固定字数硬切会把“地位？”、
	# “还是第一套最好”这类完整语义拆到两页。先按句子切分，超长句再按
	# 逗号等分句标点切分，最后才对没有任何标点的异常长片段兜底硬切。
	var semantic_units := _split_phone_units(text_value, "。！？!?…\n")
	var pages: Array[String] = []
	var current := ""
	for unit in semantic_units:
		if _phone_text_length(unit) <= preferred_length:
			var candidate := current + unit
			if not current.is_empty() and _phone_text_length(candidate) > preferred_length:
				pages.append(current.strip_edges())
				current = unit
			else:
				current = candidate
			continue
		if not current.strip_edges().is_empty():
			pages.append(current.strip_edges())
			current = ""
		var clauses := _split_phone_units(unit, "，,；;：:")
		var clause_units: Array[String] = []
		for clause in clauses:
			if _phone_text_length(clause) <= preferred_length:
				clause_units.append(clause)
			else:
				clause_units.append_array(_story_paginate(clause, preferred_length, false))
		pages.append_array(_pack_phone_units(clause_units, preferred_length))

	if not current.strip_edges().is_empty():
		pages.append(current.strip_edges())
	return pages


func _pack_phone_units(units: Array[String], preferred_length: int) -> Array[String]:
	var pages: Array[String] = []
	var current := ""
	for unit in units:
		var candidate := current + unit
		if not current.is_empty() and _phone_text_length(candidate) > preferred_length:
			pages.append(current.strip_edges())
			current = unit
		else:
			current = candidate
	if not current.strip_edges().is_empty():
		pages.append(current.strip_edges())
	return pages


func _phone_text_length(text_value: String) -> int:
	return text_value.replace("\n", "").length()


func _split_phone_units(text_value: String, boundary_marks: String) -> Array[String]:
	var units: Array[String] = []
	var current := ""
	var closing_marks := "”’）》】」』〕〉］｝\"'"
	var cursor := 0
	while cursor < text_value.length():
		var character := text_value.substr(cursor, 1)
		if character == "\r":
			cursor += 1
			continue
		if character == "\n":
			if boundary_marks.contains("\n"):
				if not current.strip_edges().is_empty():
					units.append(current.strip_edges() + "\n")
					current = ""
				elif not units.is_empty() and not units[-1].ends_with("\n"):
					units[-1] += "\n"
			cursor += 1
			continue
		current += character
		var next_character := text_value.substr(cursor + 1, 1) if cursor + 1 < text_value.length() else ""
		var midway_through_ellipsis := character == "…" and next_character == "…"
		if boundary_marks.contains(character) and not midway_through_ellipsis:
			while not next_character.is_empty() and closing_marks.contains(next_character):
				cursor += 1
				current += next_character
				next_character = text_value.substr(cursor + 1, 1) if cursor + 1 < text_value.length() else ""
			if not current.strip_edges().is_empty():
				units.append(current.strip_edges())
			current = ""
		cursor += 1
	if not current.strip_edges().is_empty():
		units.append(current.strip_edges())
	return units


func _story_paginate(text_value: String, preferred_length: int, break_on_paragraph := true) -> Array[String]:
	var pages: Array[String] = []
	var current := ""
	var visible_count := 0
	var active_format_depth := 0
	var sentence_end_pending := false
	var minimum_sentence_length := maxi(int(preferred_length * 0.55), 20)
	var clause_length := maxi(int(preferred_length * 0.82), 28)
	var paired_tags := ["b", "i", "u", "color", "font", "font_size"]
	# 中文句末标点和右引号／右括号应作为一个结尾整体，不能把“。”拆成
	# 上一页的句号和下一页单独一个右引号。容量截断也遵守行首、行尾禁则。
	var sentence_marks := "。！？!?…"
	var closing_marks := "，。！？!?；：、…—”’）》】」』〕〉］｝"
	var opening_marks := "“‘（《【「『〔〈［｛"
	var cursor := 0
	while cursor < text_value.length():
		var character := text_value.substr(cursor, 1)
		if character == "[":
			var tag_end := text_value.find("]", cursor)
			if tag_end >= cursor:
				var tag_text := text_value.substr(cursor, tag_end - cursor + 1)
				current += tag_text
				var tag_body := tag_text.substr(1, tag_text.length() - 2).strip_edges().to_lower()
				var is_closing := tag_body.begins_with("/")
				var tag_name := tag_body.trim_prefix("/").split("=", false, 1)[0].split(" ", false, 1)[0]
				if tag_name in paired_tags:
					active_format_depth = maxi(active_format_depth - 1, 0) if is_closing else active_format_depth + 1
				elif tag_name == "lb":
					visible_count += 1
				cursor = tag_end + 1
				continue
		current += character
		if character != "\n":
			visible_count += 1
		var next_character := text_value.substr(cursor + 1, 1) if cursor + 1 < text_value.length() else ""
		var midway_through_ellipsis := character == "…" and next_character == "…"
		if sentence_marks.contains(character):
			sentence_end_pending = true
		elif sentence_end_pending and not closing_marks.contains(character):
			sentence_end_pending = false
		var next_belongs_to_ending := not next_character.is_empty() and closing_marks.contains(next_character)
		var paragraph_break := break_on_paragraph and character == "\n" and visible_count >= 16
		var sentence_break := visible_count >= minimum_sentence_length and sentence_end_pending and not midway_through_ellipsis and not next_belongs_to_ending
		var clause_break := visible_count >= clause_length and "；：".contains(character) and not next_belongs_to_ending
		# 容量兜底也不在左引号后、右引号前截断；极长单句会在普通文字处安全翻页。
		var capacity_break := (
			visible_count >= preferred_length
			and not "，、\n".contains(character)
			and not opening_marks.contains(character)
			and not next_belongs_to_ending
			and next_character != "\n"
			and not midway_through_ellipsis
		)
		if active_format_depth == 0 and (paragraph_break or sentence_break or clause_break or capacity_break):
			if not current.strip_edges().is_empty():
				pages.append(current.strip_edges())
			current = ""
			visible_count = 0
			sentence_end_pending = false
		cursor += 1
	if not current.strip_edges().is_empty():
		pages.append(current.strip_edges())
	return pages


func _is_story_continue_label(label_text: String) -> bool:
	for fragment in [
		"继续", "翻到", "去卫生间", "收拾干净", "看清镜子", "……等一下",
		"拿出手机", "查看来电", "看一眼她为什么", "离开卫生间", "认命地",
		"接起电话", "听她", "等她", "进入训练室", "嗯，知道了", "……也是"
	]:
		if label_text.contains(fragment):
			return true
	return false


func _story_choice_card_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#F4C5DE")
	style.border_color = Color("#E36AA8")
	style.set_border_width_all(3)
	style.set_corner_radius_all(18)
	style.shadow_color = Color(0.18, 0.10, 0.22, 0.38)
	style.shadow_size = 14
	return style


func _story_choice_inner_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#FFFDF2")
	style.border_color = Color("#83C4DE")
	style.set_border_width_all(3)
	style.set_corner_radius_all(13)
	style.shadow_color = Color(0.98, 0.83, 0.42, 0.48)
	style.shadow_size = 4
	return style


func _story_choice_button_style(_index: int, hovered: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#F6EAF3") if hovered else Color("#EEF5F5")
	style.border_color = Color("#DF6AA5") if hovered else Color("#91C5D0")
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.shadow_color = Color(0.24, 0.18, 0.26, 0.16)
	style.shadow_size = 3
	return style


func _choice_bar_style(texture: Texture2D) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = texture
	style.content_margin_left = 72.0
	style.content_margin_right = 54.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	return style


func _run_intro_sequence() -> void:
	await _story_page(
		"",
		"练习表忽然变厚了",
		"出道专辑主打歌的分part定下来之后，成员们肉眼可见地变得更忙了。\n在上周和制作人见面、做指引录音之前的那三天里，他们三个一直分别在独立的声乐训练室，与各自的声乐老师单独练习整首歌，也不需要做任何舞蹈的训练；",
		["翻到今天的安排"],
		"schedule"
	)
	await _story_page(
		"",
		"",
		"现在part分下来了，团体练习也就提上了日程——",
		["翻到今天的安排"],
		"schedule"
	)
	await _present_schedule_table()
	await _present_schedule_summary()
	var mood_choice := await _present_mood_choices()
	_close_schedule_sequence()
	if mood_choice == 0:
		inner_monologue = "这种无聊的游戏到底什么时候才能毁灭啊？？好想生活在上帝其实是卡尔·马克思的平行世界里……退一万步说，他就不能自己当上帝创造一个世界然后给我发邀请链接吗？\n真是懈怠啊。就算不会编程，现在AI这么厉害，vibe coding 也做不到吗？没活到 AI 出现的时代……？呀，就不能自己想办法多活几年吗？"
		ai_service.record_external_event("主控", "选择心声：厌恶层层压榨", inner_monologue.left(120))
	elif mood_choice == 1:
		inner_monologue = "我拿着她二分之一的工资，却要干她两倍的活……这么一算，我的人力价格是她的四分之一……是这么算的吧？四分之一……啊……我的劳动就这么不值钱吗？\n不过换个方式想，只要像姜组长那样好好地干三年，等那三个小子火起来了，我是不是也就能价格翻四倍？嗯嗯，进步的空间很大，前途一片光明啊～"
		ai_service.record_external_event("主控", "选择心声：想要向上爬", inner_monologue.left(120))
	else:
		inner_monologue = await _request_custom_monologue()
	await _story_page(
		"公司卫生间",
		"水声盖过碎碎念",
		_bbcode_escape(inner_monologue),
		["把洗手台收拾干净"],
		"bathroom",
		true
	)
	await _story_page(
		"公司卫生间 · 16:07",
		"不属于你的痕迹",
		"你就这样一边碎碎念着，一边清理着洗手台上姜恩彩掉下来的假睫毛和粉底液的痕迹。\n擦手纸落入垃圾桶的那一刻，你无意间抬起头，和镜中的自己视线相遇。",
		["看清镜子里的人"],
		"bathroom"
	)
	await _story_page(
		"公司卫生间",
		"粉底也遮不住",
		"连续多日的高负荷工作以及严重的睡眠缺乏已经让你变得肉眼可见地憔悴，无论什么粉底液都掩盖不了的那种——\n不过其实你也没上粉底。\n这种工作节奏下谁还有心思化妆啊！ 又不是艺人，谁会在意你美不美？",
		["……等一下"],
		"bathroom"
	)
	await _story_page(
		"公司卫生间",
		"一个不合时宜的问题",
		"[color=#ED5FA8]不过话说回来，已经下午四点了，姜恩彩为什么还要化妆呢？[/color]\n——你一怔，疑惑立即占据了你的大脑。\n就在此时，一阵激烈的电吉他响起",
		["拿出手机"],
		"bathroom"
	)
	_unlock_note("mimeowwork")
	story_notebook_button.show()
	await _story_page(
		"公司卫生间 · 16:08",
		"工作铃声",
		"这是你的MimeowWork工作铃声。\n你擦了擦手，从兜里拿出手机。\n来电显示上，赫然写着「A&R 李专员」。",
		["查看来电信息"],
		"bathroom"
	)
	_unlock_note("ar")
	await _story_page(
		"公司卫生间 · 16:08",
		"李智妍 · A&R 协调专员",
		"李智妍，Artists and Repertoire（艺人与曲目）部门的协调专员，是负责这次和你对接与你们团的出道专辑制作有关的工作事宜的专员——\n作为协调专员，她的职级是比你高一级的，和姜恩彩同级。\n在A&R部门，专员和代表是同一级的，是部门的中坚力量，负责执行级别的全流程跟进。\n除了筛选成百上千首Demo、组合歌词征集这些对外协调的工作，还要全程跟进录音室、指导配唱，并对接后期混音与母带制作。\nA&R 部门最基础的职级是助理，通常由实习生担任，处理行政基础事务。\n如管理音乐版权资料库、整理Demo歌词文本、协调录音室档期、为海外制作人处理差旅签证，以及协助完成专辑内页的版权信息登记。",
		["看一眼她为什么这时打来"],
		"bathroom"
	)
	await _story_page(
		"公司卫生间 · 16:09",
		"她看得见你正在休息",
		BREAK_TIME_STATUS_NARRATION,
		["查看来电"],
		"bathroom"
	)
	var answer_choice := await _await_incoming_phone(true)
	ai_service.record_external_event("主控", "处理休息时间来电", "先静音拒接。" if answer_choice == 0 else "判断可能有急事，立即接听。")
	if answer_choice == 0:
		await _story_page(
			"公司卫生间",
			"静音",
			"都说了现在是休息时间，工作电话没接到也很正常吧？\n你按下静音键，喧闹的铃声顿时消失了。\n哼着轻快的小曲，你揣起手机，转身往外走，思考着晚上吃点什么。",
			["离开卫生间"],
			"bathroom"
		)
		await _story_page(
			"公司卫生间 · 16:09",
			"又是那阵电吉他",
			"还没走两步，兜里又响起了一阵劲爆的电吉他。\n[color=#ED5FA8]到底有完没完了啊！[/color]",
			["认命地拿出手机"],
			"bathroom"
		)
		await _await_incoming_phone(false)
	await _phone_page(
		"旁白",
		"[b]旁白[/b]\n你叹了口气。\n你知道，姜恩彩的MimeowWork上同样显示着此时是她的休息时间。不同的是，她要一直休息到明天早上八点才会上班，而你休息一小时后就要接着工作到晚上十二点。\n如果有关于你们团的、不得不在这一个小时内处理的问题，显然，任何人都会觉得，联系一个在[color=#ED5FA8]「组间休息」[/color]状态的你远远优于联系处于[color=#ED5FA8]「彻底下班」[/color]状态的姜恩彩。\n你认命地接起了电话。"
	)
	await _present_story_choices(["“喂，是李专员吗？”"], "phone", "主控")
	await _phone_page("主控", "[b]主控[/b]\n“喂，是李专员吗？”\n[b]旁白[/b]\n你的声音里透露着浓浓的疲惫。")
	var first_reply := await _phone_page(
		"李智妍",
		"[b]旁白[/b]\n李智妍的声音在电话那头响起，带着一丝故作亲昵的别扭：\n[b]李智妍[/b]\n小%s呀，我们 %s 的录音能不能提前到七点钟呀？" % [_player_display_name(), Global.get_character_name(focus_member_id)],
		["可是 %s 原定的录音时间是今晚九点啊？" % Global.get_character_name(focus_member_id), "早点下班我倒是没意见，可我担心舞蹈总监那边对 %s 还有别的安排呢。" % Global.get_character_name(focus_member_id)]
	)
	if first_reply == 0:
		ai_service.record_external_event("主控", "回应李智妍", "追问核心成员原定九点的录音时间。")
		await _phone_page("主控", "“可是 %s 原定的录音时间是今晚九点啊？”" % Global.get_character_name(focus_member_id))
	else:
		ai_service.record_external_event("主控", "回应李智妍", "提醒改期可能撞上舞蹈总监的安排。")
		await _phone_page("主控", "“早点下班我倒是没意见，可我担心舞蹈总监那边对 %s 还有别的安排呢。”" % Global.get_character_name(focus_member_id))
	_unlock_note("jayden")
	_unlock_note("eleven")
	_unlock_note("culture")
	var process_choice := await _phone_page(
		"李智妍",
		"是这样的，JAYDEN 老师他临时加塞了一个今晚的录音安排，说是九点……我知道，九点是原定的我们 %s 的录音开始时间，但在 JAYDEN 老师那边我也说不上话呀。\n哎，我也跟 JAYDEN 老师提过了，可人家根本不在乎嘛。我也是没办法，只能来麻烦小%s你了。\n咱们大家都是打工人，小%s你就理解一下我吧。这次当我欠你个人情，别说出去啊。" % [Global.get_character_name(focus_member_id), _player_display_name(), _player_display_name()],
		["不能说出去……难道这个调整没有经过上级部门审批同意吗？", "在非工作时间打电话给我，为了这种不符合流程的事情？你去拿到审批之后再按照正规流程给我发通知吧。"]
	)
	if process_choice == 0:
		ai_service.record_external_event("主控", "质疑口头改期", "先确认调整未经上级审批，再尝试理解李智妍承受的压力。")
		await _run_call_branch_a()
	else:
		ai_service.record_external_event("主控", "拒绝口头改期", "强硬要求李智妍拿到审批并按正规流程通知。")
		await _run_call_branch_b()
	await _run_call_convergence()


func _run_call_branch_a() -> void:
	await _phone_page(
		"主控／李智妍",
		"[b]主控[/b]\n“不能说出去……难道说，李专员刚刚提到的这个时间调整，并没有经过上级部门审批同意吗？”\n[b]李智妍[/b]\n哎一古，这种事小%s你自己心里清楚就好，不要讲出来嘛。\n这么临时的调整，就算是 JAYDEN 老师提出的，公司也当然不可能同意的呀。" % _player_display_name(),
		["那你为什么还要……"]
	)
	await _phone_page(
		"主控／李智妍",
		"[b]主控[/b]\n“既然是不符合规定的流程，就不是李专员的责任范围了呀，何必还要去担这个风险呢？”\n[b]李智妍[/b]\n果然呀，年轻人就是天真……\n小%s呀，你想想看，JAYDEN老师现在在公司里是个什么地位？\n在K-POP界是个什么地位？他提出的要求，我们这种基层的幕后职员哪里敢拒绝呢？" % _player_display_name(),
		["有这么夸张吗？"]
	)
	await _phone_page(
		"主控／李智妍",
		"[b]主控[/b]\n“啊…… JAYDEN 老师应该不是那样的人吧……”\n[b]李智妍[/b]\n韩国人不骗韩国人。我这么跟你说吧，小%s。以JAYDEN老师现在的地位，已经在团队制曲工作上有一定话语权了。\n只要他为难我，只需要动动嘴皮子，提出五百套不同的修改意见让我去执行，最后来一句「还是第一套最好」，就能让我半个月白干。\n小%s呀，真的，这样的事在公司乃至整个行业里都太常见了。\n你要是实在头铁想试试，我也拦不住你，但只能对JAYDEN如实告知咯。" % [_player_display_name(), _player_display_name()],
		["那我自己去跟 JAYDEN 老师谈谈吧……"]
	)
	await _phone_page(
		"主控／李智妍",
		"[b]主控[/b]\n“哎，实在是为难李专员了。要不这样，你把 JAYDEN 老师的联系方式给我，我去直接跟他商量一下。”\n[b]李智妍[/b]\n你去跟 JAYDEN 老师商量？天呐，小%s你想什么呢！我好歹在这里工作两年了，JAYDEN 老师连我的话都不听，怎么可能听你一个新人的呢？千万别啊，小%s。" % [_player_display_name(), _player_display_name()]
	)


func _run_call_branch_b() -> void:
	await _phone_page(
		"主控／李智妍",
		"[b]主控[/b]\n“哦，不能讲？你也知道这种事情讲出去不光彩啊？”\n“非得打乱我的休息时间，就为了这种不符合流程的事情？你去拿到审批之后再按照正规流程给我发通知吧。”\n[b]李智妍[/b]\n呀，你这丫头是不想在这个公司干下去了吗？怎么跟前辈说话呢？我会让你们姜组长好好教教你礼仪的！",
		["哦莫，好害怕～"]
	)
	await _phone_page(
		"主控／李智妍",
		"[b]主控[/b]\n“哦莫哦莫，吓死我了——怎么有人敢这么吹牛的？真是吓我一大跳。”\n“你去呗，你有那个胆子吗？你之所以拿这种不合规的事情来问我，不就是因为不敢跟姜组长打电话吗？”\n[b]李智妍[/b]\n………你以为我不敢？我给你打电话，是因为你们姜组长已经下班了！",
		["你这人怎么这么双标？"]
	)
	await _phone_page(
		"主控／李智妍",
		"[b]主控[/b]\n“我现在也处于休息时间啊！你怎么还是照样跟我打电话呢？不就是觉得我是那个软柿子呗？私密马赛智妍酱，惹到我，你算是踢到钢板了。”\n[b]李智妍[/b]\n你？！……我、我要去向我们总监投诉你！\n我们总监会去跟你们经纪部的总监交涉，你就等着吧！",
		["呃……投诉理由是？"]
	)
	await _phone_page(
		"主控／旁白",
		"[b]主控[/b]\n“得了吧，连姜组长你都不敢惹，还敢去闹到总监那一层去？投诉我的理由是什么——拒绝了你未经批准的违规请求？行啊，你去吧，我批准你去。”\n[b]旁白[/b]\n电话那头陷入了长长的沉默。你没有立刻挂断，而是沉浸在打了一场胜仗的喜悦之中，还想看看这个手下败将会做出怎样最后的挣扎。\n终于，李智妍再度开口。\n这一次，她的态度发生了一百八十度大转变。",
		[]
	)
	await _phone_page(
		"李智妍",
		"小%s呀，你就帮帮姐姐吧。你知道的，JAYDEN老师提出的要求，姐姐这种基层的幕后职员怎么敢拒绝呢？" % _player_display_name(),
		["终于有点求人的态度了？"]
	)
	await _phone_page(
		"主控／李智妍",
		"[b]主控[/b]\n“你早这么说不就完了？说吧，有什么不敢拒绝的？”\n[b]李智妍[/b]\n……\n我这么跟你说吧，小%s。以JAYDEN老师现在的地位，已经在团队制曲工作上有一定话语权了。\n只要他为难我，只需要动动嘴皮子，提出五百套不同的修改意见让我去执行，最后来一句「还是第一套最好」，就能让我半个月白干。" % _player_display_name(),
		["关我什么事？"]
	)
	await _phone_page(
		"主控／李智妍",
		"[b]主控[/b]\n“少拿这种说教的语气跟我说话，你说的那些跟我有什么关系？”\n[b]旁白[/b]\n电话那头传来一阵深呼吸的声音。\n[b]李智妍[/b]\n别这样嘛，小%s。大家都是同事，抬头不见低头见的，咱们以后还少不了要一起工作呢。\n[b]主控[/b]\n“原来你也知道啊。那你是不是该为自己刚刚的无礼行为道个歉？”\n[b]李智妍[/b]\n……对不起。请原谅我先前的失礼。\n[b]主控[/b]\n“行吧，我接受你的道歉。”\n[b]李智妍[/b]\n非常感谢，小%s。那么我的请求……" % [_player_display_name(), _player_display_name()],
		["我先去找 JAYDEN 谈谈。"]
	)
	await _phone_page(
		"主控／李智妍",
		"[b]主控[/b]\n“不着急。你把 JAYDEN 的电话给我，我去找他谈谈。”\n[b]李智妍[/b]\n天呐，你怎么可以直呼 JAYDEN 老师的名字？千万别这样，小%s。在你真正学会该有的职场礼仪之前，我是绝不可能让你直接和 JAYDEN 老师对话的。再说了，我好歹已经在这里工作了两年，JAYDEN 老师连我的话都听不进去，更不可能听你的了。" % _player_display_name()
	)


func _run_call_convergence() -> void:
	await _phone_page(
		"电话收尾",
		"[b]主控[/b]\n“也是。”\n[b]旁白[/b]\n你无奈地叹一口气——这已经是你今天第不知道几百次叹气了。\n李智妍连忙补上一句：\n[b]李智妍[/b]\n你也别太担心，小%s，先去跟成员还有舞蹈老师那边沟通一下，说不定调整起来不会太麻烦呢。\n[b]主控[/b]\n“那行吧，等我确定好了再联系你。”\n[b]旁白[/b]\n你说。\n[b]李智妍[/b]\n好，一定要在五点之前打电话告诉我哦！如果有什么困难，我好提前去跟 JAYDEN 老师那边通报。\n[b]主控[/b]\n“嗯，知道了。”" % _player_display_name()
	)
	story_phone_status.text = "通话结束 · 16:18"
	story_phone_hangup.hide()
	ai_service.record_external_event("李智妍", "接听临时改期电话", "要求把核心成员九点录音提前到七点；没有审批留痕；玩家需在五点前答复。")
	GameState.variables[ARRANGE_CONTEXT_KEY] = ai_service.export_memory()
	SceneManager.change_scene(
		"PHASE02-TASK02-ARRANGE",
		ARRANGE_RPG_SCENE,
		{"pattern": "fade", "speed": 0.4, "wait_time": 0.15, "color": Color("#21182B")}
	)


func _build_interaction_overlay() -> void:
	interaction_overlay = NPC_INTERACTION_SCENE.instantiate() as Control
	add_child(interaction_overlay)
	interaction_overlay.hide()
	interaction_composer = interaction_overlay.get_node("底部输入区") as Control
	interaction_dialogue = interaction_overlay.get_node("底部对话框") as Control
	interaction_dialogue_speaker = interaction_overlay.get_node("底部对话框/说话人") as Label
	interaction_dialogue_body = interaction_overlay.get_node("底部对话框/正文") as RichTextLabel
	interaction_continue_button = interaction_overlay.get_node("底部对话框/继续") as Button
	interaction_speaker_portrait = interaction_overlay.get_node("说话人立绘") as TextureRect
	interaction_dialogue_mode_button = interaction_overlay.get_node("底部输入区/交互选择条/对话模式") as Button
	interaction_free_action_mode_button = interaction_overlay.get_node("底部输入区/交互选择条/自由行动模式") as Button
	interaction_selector_panel = interaction_overlay.get_node("底部输入区/交互选择条") as Panel
	interaction_target_hint = interaction_overlay.get_node("底部输入区/交互选择条/对象提示") as Label
	interaction_target_buttons = interaction_overlay.get_node("底部输入区/交互选择条/对象按钮") as HBoxContainer
	interaction_input = interaction_overlay.get_node("底部输入区/消息输入") as TextEdit
	interaction_status_hint = interaction_overlay.get_node("底部输入区/交互选择条/状态提示") as Label
	send_button = interaction_overlay.get_node("底部输入区/发送") as BaseButton
	close_interaction_button = interaction_overlay.get_node("结束谈话") as BaseButton
	interaction_dialogue.visibility_changed.connect(_sync_interaction_close_position)
	_sync_interaction_close_position()
	interaction_thinking_hint = _new_label(
		"对方正在思考中……",
		12,
		Color("#8A7E88"),
		HORIZONTAL_ALIGNMENT_LEFT
	)
	interaction_thinking_hint.name = "思考提示"
	interaction_thinking_hint.position = Vector2(256, 586)
	interaction_thinking_hint.size = Vector2(310, 25)
	interaction_thinking_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	interaction_thinking_hint.hide()
	interaction_dialogue.add_child(interaction_thinking_hint)
	send_button.pressed.connect(_send_interaction)
	close_interaction_button.pressed.connect(_close_interaction)
	interaction_continue_button.pressed.connect(_continue_room_reply)
	interaction_dialogue_mode_button.pressed.connect(_set_interaction_action_mode.bind("dialogue"))
	interaction_free_action_mode_button.pressed.connect(_set_interaction_action_mode.bind("free_action"))


func _sync_interaction_close_position() -> void:
	var panel: Control = interaction_dialogue.get_node("对话面板") if interaction_dialogue.visible else interaction_composer.get_node("输入面板")
	close_interaction_button.position = panel.position + Vector2(panel.size.x - close_interaction_button.size.x - 16.0, 12.0)


func _build_phone_overlay() -> void:
	phone_overlay = Control.new()
	phone_overlay.name = "手机_沉浸式界面"
	_full_rect(phone_overlay)
	phone_overlay.z_index = 200
	phone_overlay.hide()
	add_child(phone_overlay)
	var phone_background_blur := ColorRect.new()
	phone_background_blur.name = "手机背景虚化"
	_full_rect(phone_background_blur)
	phone_background_blur.color = Color.WHITE
	phone_background_blur.mouse_filter = Control.MOUSE_FILTER_STOP
	var blur_material := ShaderMaterial.new()
	blur_material.shader = PHONE_BLUR_SHADER
	blur_material.set_shader_parameter("blur_lod", 3.4)
	phone_background_blur.material = blur_material
	phone_overlay.add_child(phone_background_blur)
	phone_overlay.add_child(_full_phone_art(PHONE_TEXTURE))
	phone_overlay.add_child(_full_phone_art(PHONE_CALL_PANEL))

	var screen := Control.new()
	screen.name = "手机屏幕"
	screen.position = Vector2(406, 132)
	screen.size = Vector2(365, 439)
	phone_overlay.add_child(screen)

	phone_desktop = Control.new()
	phone_desktop.name = "手机桌面"
	_full_rect(phone_desktop)
	screen.add_child(phone_desktop)
	phone_status = _new_label("16:30", 10, Color("#D9EBF0"), HORIZONTAL_ALIGNMENT_RIGHT)
	phone_status.position = Vector2(275, 5)
	phone_status.size = Vector2(64, 24)
	phone_desktop.add_child(phone_status)
	var contact_icon := _cropped_phone_art(PHONE_CONTACT_ICON, Rect2(439, 165, 81, 111), Vector2(40, 48))
	contact_icon.name = "通讯录图标"
	contact_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	phone_desktop.add_child(contact_icon)
	var contact_button := Button.new()
	contact_button.name = "通讯录入口"
	contact_button.position = Vector2(40, 48)
	contact_button.size = Vector2(81, 111)
	contact_button.flat = true
	contact_button.focus_mode = Control.FOCUS_NONE
	contact_button.pressed.connect(_open_phone_contacts)
	phone_desktop.add_child(contact_button)
	var mimeow_icon := _cropped_phone_art(PHONE_MIMEOW_ICON, Rect2(439, 165, 81, 111), Vector2(157, 48))
	mimeow_icon.name = "咪喵图标"
	mimeow_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	phone_desktop.add_child(mimeow_icon)
	var mimeow_button := Button.new()
	mimeow_button.name = "咪喵入口"
	mimeow_button.position = Vector2(157, 48)
	mimeow_button.size = Vector2(81, 111)
	mimeow_button.flat = true
	mimeow_button.focus_mode = Control.FOCUS_NONE
	mimeow_button.pressed.connect(_open_mimeow_work)
	phone_desktop.add_child(mimeow_button)

	phone_home = Control.new()
	phone_home.name = "通讯录"
	_full_rect(phone_home)
	phone_home.hide()
	screen.add_child(phone_home)
	var search_background := _cropped_phone_art(
		PHONE_CONTACT_SEARCH_BACKGROUND,
		Rect2(425, 132, 330, 130),
		Vector2(18, 0)
	)
	search_background.name = "搜索背景"
	search_background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	phone_home.add_child(search_background)
	var search_atlas := AtlasTexture.new()
	search_atlas.atlas = PHONE_CONTACT_SEARCH_BUTTON
	search_atlas.region = Rect2(666, 179, 78, 78)
	phone_contact_search_button = TextureButton.new()
	phone_contact_search_button.name = "通讯录搜索按钮"
	phone_contact_search_button.position = Vector2(258, 47)
	phone_contact_search_button.size = Vector2(78, 78)
	phone_contact_search_button.texture_normal = search_atlas
	phone_contact_search_button.ignore_texture_size = true
	phone_contact_search_button.stretch_mode = TextureButton.STRETCH_SCALE
	phone_contact_search_button.pressed.connect(_expand_phone_contact_drawer)
	phone_home.add_child(phone_contact_search_button)
	_configure_phone_icon_motion(phone_contact_search_button)

	phone_contact_drawer = Control.new()
	phone_contact_drawer.name = "联系人抽屉"
	_full_rect(phone_contact_drawer)
	phone_contact_drawer.hide()
	phone_home.add_child(phone_contact_drawer)
	_add_phone_contact_card("jiang", Rect2(436, 262, 304, 90), Vector2(30, 130))
	_add_phone_contact_card("li", Rect2(436, 356, 304, 90), Vector2(30, 224))
	_add_phone_contact_card("jayden", Rect2(436, 448, 304, 92), Vector2(30, 316))
	_build_phone_contact_action_panel()

	phone_work = Control.new()
	phone_work.name = "MimeowWork"
	_full_rect(phone_work)
	phone_work.hide()
	screen.add_child(phone_work)
	var work_title := _new_label("MimeowWork · 人员检索", 18, Color("#91DCF5"), HORIZONTAL_ALIGNMENT_CENTER)
	work_title.position = Vector2(22, 9)
	work_title.size = Vector2(321, 36)
	phone_work.add_child(work_title)
	var work_caption := _new_label("选择要查看的同事", 11, Color("#BFD9E2"), HORIZONTAL_ALIGNMENT_LEFT)
	work_caption.position = Vector2(28, 48)
	work_caption.size = Vector2(300, 24)
	phone_work.add_child(work_caption)
	phone_work_list = VBoxContainer.new()
	phone_work_list.position = Vector2(22, 78)
	phone_work_list.size = Vector2(321, 326)
	phone_work_list.add_theme_constant_override("separation", 10)
	phone_work.add_child(phone_work_list)
	_add_mimeow_work_row("jayden", "JAYDEN", "ELEVEN · 队长\n仅可查询行程，无直接联系权限")
	_add_mimeow_work_row("jiang", "姜恩彩", "chief manager")
	_add_mimeow_work_row("li", "李智妍", "A&R 协调专员")

	phone_session = Control.new()
	_full_rect(phone_session)
	phone_session.hide()
	screen.add_child(phone_session)
	phone_session_name = _new_label(
		"李智妍",
		18,
		SPEAKER_NAME_PALETTE.color_for("李智妍"),
		HORIZONTAL_ALIGNMENT_CENTER
	)
	phone_session_name.position = Vector2(70, 8)
	phone_session_name.size = Vector2(226, 32)
	phone_session.add_child(phone_session_name)
	phone_session_icon = _new_label("●", 16, Color("#D9537E"), HORIZONTAL_ALIGNMENT_RIGHT)
	phone_session_icon.position = Vector2(298, 8)
	phone_session_icon.size = Vector2(42, 28)
	phone_session.add_child(phone_session_icon)
	phone_session_state = _new_label("通话中 · 网络语音", 11, Color("#D0E0E5"), HORIZONTAL_ALIGNMENT_CENTER)
	phone_session_state.position = Vector2(22, 39)
	phone_session_state.size = Vector2(321, 22)
	phone_session.add_child(phone_session_state)
	var session_rule := HSeparator.new()
	session_rule.position = Vector2(22, 66)
	session_rule.size = Vector2(321, 4)
	phone_session.add_child(session_rule)
	phone_session_scroll = ScrollContainer.new()
	phone_session_scroll.position = Vector2(22, 76)
	phone_session_scroll.size = Vector2(321, 154)
	phone_session_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	phone_session.add_child(phone_session_scroll)
	phone_session_transcript = _new_rich_label("", 13, Color("#EEF8FA"))
	phone_session_transcript.custom_minimum_size = Vector2(299, 146)
	phone_session_transcript.fit_content = true
	phone_session_scroll.add_child(phone_session_transcript)
	phone_session_input = TextEdit.new()
	phone_session_input.position = Vector2(22, 240)
	phone_session_input.size = Vector2(224, 76)
	phone_session_input.placeholder_text = "输入通话内容……"
	phone_session_input.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	phone_session_input.add_theme_font_override("font", FONT)
	phone_session_input.add_theme_font_size_override("font_size", 13)
	phone_session_input.add_theme_color_override("font_color", Color("#354F5B"))
	phone_session_input.add_theme_color_override("font_placeholder_color", Color("#8CA0A8"))
	phone_session_input.add_theme_stylebox_override("normal", _panel_style(Color("#F4FAFB"), Color("#BBD6DF"), 9, 1))
	phone_session_input.add_theme_stylebox_override("focus", _panel_style(Color.WHITE, Color("#51A8C0"), 9, 2))
	phone_session.add_child(phone_session_input)
	phone_session_send = _new_button("发送", Vector2(91, 76), Color("#278EB5"))
	phone_session_send.position = Vector2(252, 240)
	phone_session_send.pressed.connect(_send_interaction)
	phone_session.add_child(phone_session_send)
	var hangup_atlas := AtlasTexture.new()
	hangup_atlas.atlas = PHONE_HANGUP_ART
	hangup_atlas.region = Rect2(545, 437, 76, 98)
	phone_session_hangup = TextureButton.new()
	phone_session_hangup.position = Vector2(145, 326)
	phone_session_hangup.size = Vector2(76, 98)
	phone_session_hangup.texture_normal = hangup_atlas
	phone_session_hangup.ignore_texture_size = true
	phone_session_hangup.stretch_mode = TextureButton.STRETCH_SCALE
	phone_session_hangup.pressed.connect(_return_to_phone_home)
	phone_session.add_child(phone_session_hangup)
	phone_session_wait = _new_button("继续等待", Vector2(138, 44), Color("#278EB5"))
	phone_session_wait.position = Vector2(28, 350)
	phone_session_wait.pressed.connect(_continue_waiting_for_jayden)
	phone_session_wait.hide()
	phone_session.add_child(phone_session_wait)
	phone_session_give_up = _new_button("挂断", Vector2(138, 44), Color("#92536E"))
	phone_session_give_up.position = Vector2(178, 350)
	phone_session_give_up.pressed.connect(_give_up_jayden_call)
	phone_session_give_up.hide()
	phone_session.add_child(phone_session_give_up)

	phone_session_back = Button.new()
	phone_session_back.name = "返回上一层"
	phone_session_back.position = Vector2(420, 566)
	phone_session_back.size = Vector2(82, 54)
	phone_session_back.flat = true
	phone_session_back.focus_mode = Control.FOCUS_NONE
	phone_session_back.pressed.connect(_phone_back)
	phone_overlay.add_child(phone_session_back)
	phone_nav_home = Button.new()
	phone_nav_home.name = "回到手机桌面"
	phone_nav_home.position = Vector2(548, 566)
	phone_nav_home.size = Vector2(84, 54)
	phone_nav_home.flat = true
	phone_nav_home.focus_mode = Control.FOCUS_NONE
	phone_nav_home.pressed.connect(_phone_to_desktop)
	phone_overlay.add_child(phone_nav_home)


func _add_phone_contact_card(contact_id: String, source_region: Rect2, card_position: Vector2) -> void:
	var card := Control.new()
	card.name = "联系人名片_%s" % contact_id
	card.position = card_position
	card.size = source_region.size
	card.pivot_offset = source_region.size * 0.5
	phone_contact_drawer.add_child(card)
	var texture: Texture2D = PHONE_CONTACT_CARDS.get(contact_id)
	var artwork := _cropped_phone_art(texture, source_region, Vector2.ZERO)
	artwork.name = "名片美术"
	artwork.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	card.add_child(artwork)
	var hit_area := Button.new()
	hit_area.name = "打开名片"
	_full_rect(hit_area)
	hit_area.flat = true
	hit_area.focus_mode = Control.FOCUS_NONE
	hit_area.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	hit_area.pressed.connect(_open_phone_contact_card.bind(contact_id))
	hit_area.mouse_entered.connect(_set_phone_contact_card_hover.bind(card, true))
	hit_area.mouse_exited.connect(_set_phone_contact_card_hover.bind(card, false))
	card.add_child(hit_area)
	phone_contact_cards[contact_id] = card
	if contact_id == "jayden":
		card.visible = contact_unlocked


func _build_phone_contact_action_panel() -> void:
	phone_contact_action_panel = Panel.new()
	phone_contact_action_panel.name = "名片操作面板"
	phone_contact_action_panel.position = Vector2(30, 157)
	phone_contact_action_panel.size = Vector2(304, 178)
	phone_contact_action_panel.z_index = 20
	phone_contact_action_panel.add_theme_stylebox_override(
		"panel",
		_panel_style(Color("#F9FDFF"), Color("#177EAE"), 10, 2)
	)
	phone_contact_action_panel.hide()
	phone_home.add_child(phone_contact_action_panel)
	var eyebrow := _new_label("选择联系方式", 11, Color("#5AAFC8"), HORIZONTAL_ALIGNMENT_CENTER)
	eyebrow.position = Vector2(20, 15)
	eyebrow.size = Vector2(264, 22)
	phone_contact_action_panel.add_child(eyebrow)
	phone_contact_action_name = _new_label("联系人", 22, Color("#146996"), HORIZONTAL_ALIGNMENT_CENTER)
	phone_contact_action_name.name = "联系人姓名"
	phone_contact_action_name.position = Vector2(20, 39)
	phone_contact_action_name.size = Vector2(264, 38)
	phone_contact_action_panel.add_child(phone_contact_action_name)
	phone_contact_action_call = _new_button("拨打电话", Vector2(124, 48), Color("#177EAE"))
	phone_contact_action_call.name = "拨打电话"
	phone_contact_action_call.position = Vector2(20, 94)
	phone_contact_action_call.pressed.connect(_start_selected_phone_contact.bind("call"))
	phone_contact_action_panel.add_child(phone_contact_action_call)
	phone_contact_action_sms = _new_button("发送消息", Vector2(124, 48), Color("#D05A91"))
	phone_contact_action_sms.name = "发送消息"
	phone_contact_action_sms.position = Vector2(160, 94)
	phone_contact_action_sms.pressed.connect(_start_selected_phone_contact.bind("sms"))
	phone_contact_action_panel.add_child(phone_contact_action_sms)
	var close_button := Button.new()
	close_button.name = "关闭名片操作"
	close_button.text = "×"
	close_button.position = Vector2(268, 5)
	close_button.size = Vector2(30, 30)
	close_button.flat = true
	close_button.focus_mode = Control.FOCUS_NONE
	close_button.add_theme_font_override("font", FONT)
	close_button.add_theme_font_size_override("font_size", 18)
	close_button.add_theme_color_override("font_color", Color("#177EAE"))
	close_button.pressed.connect(_close_phone_contact_action_panel)
	phone_contact_action_panel.add_child(close_button)


func _expand_phone_contact_drawer() -> void:
	if ai_busy or phone_contacts_expanded:
		return
	_play_click()
	phone_contacts_expanded = true
	_refresh_phone_contacts()
	phone_contact_drawer.show()
	phone_contact_drawer.position = Vector2(0, -24)
	phone_contact_drawer.modulate.a = 0.0
	var reveal := phone_contact_drawer.create_tween().set_parallel(true)
	reveal.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	reveal.tween_property(phone_contact_drawer, "position", Vector2.ZERO, 0.30)
	reveal.set_trans(Tween.TRANS_CUBIC)
	reveal.tween_property(phone_contact_drawer, "modulate:a", 1.0, 0.18)


func _collapse_phone_contact_drawer() -> void:
	phone_contacts_expanded = false
	phone_selected_contact_id = ""
	phone_contact_action_panel.hide()
	var collapse := phone_contact_drawer.create_tween().set_parallel(true)
	collapse.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	collapse.tween_property(phone_contact_drawer, "position", Vector2(0, -16), 0.14)
	collapse.tween_property(phone_contact_drawer, "modulate:a", 0.0, 0.12)
	collapse.chain().tween_callback(phone_contact_drawer.hide)


func _open_phone_contact_card(contact_id: String) -> void:
	if ai_busy or (contact_id == "jayden" and not contact_unlocked):
		return
	_play_click()
	phone_selected_contact_id = contact_id
	phone_contact_action_name.text = _actor_display_name(contact_id)
	phone_contact_action_sms.visible = contact_id != "jayden"
	phone_contact_action_call.position.x = 90.0 if contact_id == "jayden" else 20.0
	phone_contact_action_panel.show()
	phone_contact_action_panel.pivot_offset = phone_contact_action_panel.size * 0.5
	phone_contact_action_panel.scale = Vector2(0.94, 0.94)
	phone_contact_action_panel.modulate.a = 0.0
	var reveal := phone_contact_action_panel.create_tween().set_parallel(true)
	reveal.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	reveal.tween_property(phone_contact_action_panel, "scale", Vector2.ONE, 0.20)
	reveal.set_trans(Tween.TRANS_CUBIC)
	reveal.tween_property(phone_contact_action_panel, "modulate:a", 1.0, 0.14)


func _close_phone_contact_action_panel() -> void:
	if phone_contact_action_panel == null or not phone_contact_action_panel.visible:
		return
	_play_click()
	phone_selected_contact_id = ""
	phone_contact_action_panel.hide()


func _start_selected_phone_contact(mode: String) -> void:
	if phone_selected_contact_id.is_empty():
		return
	var contact_id := phone_selected_contact_id
	phone_selected_contact_id = ""
	phone_contact_action_panel.hide()
	_start_phone_contact(contact_id, mode)


func _set_phone_contact_card_hover(card: Control, hovered: bool) -> void:
	if not is_instance_valid(card):
		return
	var target_scale := Vector2(1.025, 1.025) if hovered else Vector2.ONE
	var target_tint := Color(1.05, 1.05, 1.05, 1.0) if hovered else Color.WHITE
	var motion := card.create_tween().set_parallel(true)
	motion.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	motion.tween_property(card, "scale", target_scale, 0.12)
	motion.tween_property(card, "self_modulate", target_tint, 0.12)


func _add_mimeow_work_row(person_id: String, display_name: String, detail: String) -> void:
	var row := Button.new()
	row.custom_minimum_size = Vector2(321, 82)
	row.text = "%s\n%s" % [display_name, detail]
	row.focus_mode = Control.FOCUS_NONE
	row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	row.add_theme_font_override("font", FONT)
	row.add_theme_font_size_override("font_size", 15)
	row.add_theme_color_override("font_color", Color("#EAF8FC"))
	row.add_theme_color_override("font_hover_color", Color.WHITE)
	row.add_theme_stylebox_override("normal", _panel_style(Color("#56646C"), Color("#80CFE8"), 10, 1))
	row.add_theme_stylebox_override("hover", _panel_style(Color("#657781"), Color("#A8E8F8"), 10, 2))
	row.add_theme_stylebox_override("pressed", _panel_style(Color("#44545D"), Color("#60B9D7"), 10, 2))
	row.pressed.connect(_search_mimeow_work.bind(person_id))
	phone_work_list.add_child(row)


func _open_mimeow_work() -> void:
	if ai_busy:
		return
	_end_phone_session()
	_play_click()
	interaction_mode = "room"
	current_phone_target = ""
	phone_desktop.hide()
	phone_home.hide()
	phone_session.hide()
	phone_work.show()
	phone_work.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(phone_work, "modulate:a", 1.0, 0.18)


func _search_mimeow_work(person_id: String) -> void:
	if ai_busy:
		return
	if deadline_forced or ending_shown or person_id not in ["jayden", "jiang", "li", "studio"]:
		return
	_begin_action("search", person_id)
	_play_click()
	action_count += 1
	_spend_seconds(10)
	match person_id:
		"jayden":
			_discover_clue("jayden_schedule")
		"jiang":
			_discover_clue("jae_schedule")
		"studio":
			_discover_clue("studio_schedule")
		"li":
			_show_notice(
				"MimeowWork 查询结果",
				"李智妍今日正常出勤，当前仍在工作时间内。没有发现新线索。"
			)
	_update_hud()


func _build_notebook_overlay() -> void:
	notebook_overlay = get_node("共享词条笔记") as Control
	notebook_overlay.connect("closed", Callable(self, "_on_shared_notebook_closed"))
	notebook_overlay.connect("read_state_changed", Callable(self, "_on_shared_notebook_read"))


func _build_notice_overlay() -> void:
	notice_overlay = _new_overlay("通知")
	var card := _new_modal_card(notice_overlay, Rect2(226, 112, 700, 424), Color("#FFFDF2"))
	var card_style := _panel_style(Color("#FFFDF2"), Color("#8175A9"), 18, 3)
	card_style.shadow_color = Color(0.12, 0.08, 0.20, 0.46)
	card_style.shadow_size = 15
	card_style.shadow_offset = Vector2(7, 9)
	card.add_theme_stylebox_override("panel", card_style)

	var header_band := Panel.new()
	header_band.name = "青蓝标题带"
	header_band.position = Vector2(16, 16)
	header_band.size = Vector2(668, 92)
	header_band.add_theme_stylebox_override("panel", _panel_style(Color("#D5EEF0"), Color("#8D82AC"), 13, 2))
	card.add_child(header_band)
	var header_pixels := _new_label("■  ■  ■", 10, Color("#81C6CE"), HORIZONTAL_ALIGNMENT_RIGHT)
	header_pixels.position = Vector2(556, 8)
	header_pixels.size = Vector2(86, 22)
	header_band.add_child(header_pixels)

	var sticker_shadow := Panel.new()
	sticker_shadow.name = "标题贴纸阴影"
	sticker_shadow.position = Vector2(42, 38)
	sticker_shadow.size = Vector2(402, 64)
	sticker_shadow.add_theme_stylebox_override("panel", _panel_style(Color("#E7B1CE"), Color("#8D82AC"), 8, 2))
	card.add_child(sticker_shadow)
	var title_sticker := Panel.new()
	title_sticker.name = "标题贴纸"
	title_sticker.position = Vector2(34, 30)
	title_sticker.size = Vector2(402, 64)
	title_sticker.add_theme_stylebox_override("panel", _panel_style(Color("#FFFBEA"), Color("#8175A9"), 8, 2))
	card.add_child(title_sticker)
	var eyebrow := _new_label("MANAGER NOTE  /  NEW RECORD", 10, Color("#A36C91"), HORIZONTAL_ALIGNMENT_LEFT)
	eyebrow.position = Vector2(18, 3)
	eyebrow.size = Vector2(340, 18)
	title_sticker.add_child(eyebrow)
	var title := _new_label("", 24, Color("#5F557B"), HORIZONTAL_ALIGNMENT_LEFT)
	title.name = "标题"
	title.position = Vector2(53, 49)
	title.size = Vector2(354, 39)
	card.add_child(title)

	var saved_badge := Panel.new()
	saved_badge.name = "收录状态"
	saved_badge.position = Vector2(520, 36)
	saved_badge.size = Vector2(138, 52)
	saved_badge.add_theme_stylebox_override("panel", _panel_style(Color("#8175A9"), Color("#FFF8E9"), 10, 2))
	card.add_child(saved_badge)
	var saved_caption := _new_label("●  已收录", 14, Color("#FFFBEA"), HORIZONTAL_ALIGNMENT_CENTER)
	saved_caption.position = Vector2(8, 5)
	saved_caption.size = Vector2(122, 40)
	saved_badge.add_child(saved_caption)

	var body_card := Panel.new()
	body_card.name = "记录纸张"
	body_card.position = Vector2(30, 126)
	body_card.size = Vector2(640, 204)
	body_card.add_theme_stylebox_override("panel", _panel_style(Color("#FAFFFF"), Color("#81C6CE"), 11, 2))
	card.add_child(body_card)
	var body_spine := ColorRect.new()
	body_spine.name = "粉色书脊"
	body_spine.position = Vector2(0, 11)
	body_spine.size = Vector2(7, 182)
	body_spine.color = Color("#D889B3")
	body_spine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body_card.add_child(body_spine)
	var body := _new_rich_label("", 15, Color("#4B4164"))
	body.name = "正文"
	body.position = Vector2(52, 143)
	body.size = Vector2(596, 168)
	body.add_theme_constant_override("line_separation", 8)
	card.add_child(body)

	var notebook_tag := Panel.new()
	notebook_tag.name = "线索收录标签"
	notebook_tag.position = Vector2(30, 350)
	notebook_tag.size = Vector2(400, 48)
	notebook_tag.add_theme_stylebox_override("panel", _panel_style(Color("#FFF4C9"), Color("#E3C472"), 8, 2))
	card.add_child(notebook_tag)
	var notebook_icon := _new_label("★", 17, Color("#D889B3"), HORIZONTAL_ALIGNMENT_CENTER)
	notebook_icon.position = Vector2(10, 6)
	notebook_icon.size = Vector2(30, 34)
	notebook_tag.add_child(notebook_icon)
	var notebook_copy := _new_label("已加入线索与提示清单", 12, Color("#6B6085"), HORIZONTAL_ALIGNMENT_LEFT)
	notebook_copy.position = Vector2(45, 5)
	notebook_copy.size = Vector2(335, 36)
	notebook_tag.add_child(notebook_copy)

	notice_close_button = _new_button("知道了", Vector2(184, 48), Color("#8175A9"))
	notice_close_button.position = Vector2(486, 350)
	notice_close_button.add_theme_font_size_override("font_size", 15)
	notice_close_button.add_theme_stylebox_override("normal", _panel_style(Color("#8175A9"), Color("#E7B1CE"), 9, 2))
	notice_close_button.add_theme_stylebox_override("hover", _panel_style(Color("#D889B3"), Color("#FFF8E9"), 9, 2))
	notice_close_button.add_theme_stylebox_override("pressed", _panel_style(Color("#61577D"), Color("#81C6CE"), 9, 2))
	notice_close_button.pressed.connect(_close_notice)
	card.add_child(notice_close_button)


func _build_clue_overlay() -> void:
	clue_overlay = _new_overlay("线索与提示清单")
	clue_overlay.z_index = 430
	var card := _new_modal_card(clue_overlay, Rect2(142, 42, 868, 564), Color("#FBFAF5"))
	var card_style := _panel_style(Color("#FBFAF5"), Color("#8D82AC"), 22, 3)
	card_style.shadow_color = Color(0.15, 0.10, 0.22, 0.42)
	card_style.shadow_size = 16
	card_style.shadow_offset = Vector2(7, 9)
	card.add_theme_stylebox_override("panel", card_style)

	# 与开场日程表共用奶油纸张、青蓝标题带和粉色贴纸的视觉语言。
	var header_band := Panel.new()
	header_band.position = Vector2(18, 18)
	header_band.size = Vector2(832, 82)
	header_band.add_theme_stylebox_override("panel", _panel_style(Color("#D5EEF0"), Color("#9B90B7"), 14, 2))
	card.add_child(header_band)
	var title_shadow := Panel.new()
	title_shadow.position = Vector2(37, 35)
	title_shadow.size = Vector2(404, 54)
	title_shadow.add_theme_stylebox_override("panel", _panel_style(Color("#E7B1CE"), Color("#8D82AC"), 9, 2))
	card.add_child(title_shadow)
	var title_sticker := Panel.new()
	title_sticker.position = Vector2(30, 28)
	title_sticker.size = Vector2(404, 54)
	title_sticker.add_theme_stylebox_override("panel", _panel_style(Color("#FFFBEA"), Color("#8D82AC"), 9, 2))
	card.add_child(title_sticker)
	var eyebrow := _new_label("MANAGER LOG  /  调查档案", 11, Color("#A36C91"), HORIZONTAL_ALIGNMENT_LEFT)
	eyebrow.position = Vector2(20, 3)
	eyebrow.size = Vector2(330, 18)
	title_sticker.add_child(eyebrow)
	var title := _new_label("线索与提示清单", 23, Color("#61577D"), HORIZONTAL_ALIGNMENT_LEFT)
	title.position = Vector2(19, 17)
	title.size = Vector2(330, 34)
	title_sticker.add_child(title)
	var title_star := _new_label("★", 22, Color("#D889B3"), HORIZONTAL_ALIGNMENT_CENTER)
	title_star.position = Vector2(357, 3)
	title_star.size = Vector2(36, 36)
	title_sticker.add_child(title_star)

	var progress_badge := Panel.new()
	progress_badge.position = Vector2(635, 29)
	progress_badge.size = Vector2(188, 58)
	progress_badge.add_theme_stylebox_override("panel", _panel_style(Color("#8175A9"), Color("#FFF8E9"), 13, 2))
	card.add_child(progress_badge)
	var progress_caption := _new_label("COLLECTED  ·  已收录", 10, Color("#EDE8F7"), HORIZONTAL_ALIGNMENT_CENTER)
	progress_caption.position = Vector2(10, 4)
	progress_caption.size = Vector2(168, 18)
	progress_badge.add_child(progress_caption)
	clue_progress_label = _new_label("0 / %d" % CLUE_CATALOG.CLUES.size(), 19, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	clue_progress_label.position = Vector2(10, 21)
	clue_progress_label.size = Vector2(168, 30)
	progress_badge.add_child(clue_progress_label)
	var progress_track := Panel.new()
	progress_track.position = Vector2(30, 105)
	progress_track.size = Vector2(808, 8)
	progress_track.add_theme_stylebox_override("panel", _panel_style(Color("#E7DFE8"), Color("#C8BDD2"), 4, 1))
	card.add_child(progress_track)
	clue_progress_fill = Panel.new()
	clue_progress_fill.position = Vector2(1, 1)
	clue_progress_fill.size = Vector2(0, 6)
	clue_progress_fill.add_theme_stylebox_override("panel", _panel_style(Color("#D889B3"), Color.TRANSPARENT, 3, 0))
	progress_track.add_child(clue_progress_fill)

	var list_back := Panel.new()
	list_back.position = Vector2(20, 121)
	list_back.size = Vector2(828, 367)
	list_back.add_theme_stylebox_override("panel", _panel_style(Color("#EEF6F5"), Color("#9B90B7"), 14, 2))
	card.add_child(list_back)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(31, 132)
	scroll.size = Vector2(805, 345)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	card.add_child(scroll)
	clue_list_container = VBoxContainer.new()
	clue_list_container.custom_minimum_size = Vector2(780, 0)
	clue_list_container.add_theme_constant_override("separation", 9)
	scroll.add_child(clue_list_container)
	var scrollbar := scroll.get_v_scroll_bar()
	scrollbar.custom_minimum_size.x = 12
	scrollbar.add_theme_stylebox_override("scroll", _clue_scrollbar_style(Color("#DDD4E2"), Color("#CFC4D7")))
	scrollbar.add_theme_stylebox_override("grabber", _clue_scrollbar_style(Color("#9B90B7"), Color("#8175A9")))
	scrollbar.add_theme_stylebox_override("grabber_highlight", _clue_scrollbar_style(Color("#D889B3"), Color("#A85E8B")))
	scrollbar.add_theme_stylebox_override("grabber_pressed", _clue_scrollbar_style(Color("#8175A9"), Color("#61577D")))

	var note_card := Panel.new()
	note_card.position = Vector2(30, 502)
	note_card.size = Vector2(635, 40)
	note_card.add_theme_stylebox_override("panel", _panel_style(Color("#FFFBEA"), Color("#E4C77B"), 9, 1))
	card.add_child(note_card)
	var note_icon := _new_label("★", 15, Color("#D889B3"), HORIZONTAL_ALIGNMENT_CENTER)
	note_icon.position = Vector2(10, 5)
	note_icon.size = Vector2(28, 28)
	note_card.add_child(note_icon)
	var note := _new_label("只收录你亲自发现的内容；NPC 不会知道这里的提示。", 12, Color("#6B6085"), HORIZONTAL_ALIGNMENT_LEFT)
	note.position = Vector2(42, 4)
	note.size = Vector2(575, 30)
	note_card.add_child(note)
	var close := _new_button("收起清单", Vector2(148, 40), Color("#8175A9"))
	close.position = Vector2(690, 502)
	close.add_theme_color_override("font_color", Color("#FFFBEA"))
	close.add_theme_stylebox_override("normal", _panel_style(Color("#8175A9"), Color("#E7B1CE"), 9, 2))
	close.add_theme_stylebox_override("hover", _panel_style(Color("#D889B3"), Color("#FFF8E9"), 9, 2))
	close.add_theme_stylebox_override("pressed", _panel_style(Color("#61577D"), Color("#D5EEF0"), 9, 2))
	close.pressed.connect(_close_clue_overlay)
	card.add_child(close)
	_refresh_clue_board()


func _refresh_clue_board() -> void:
	if clue_button != null:
		clue_button.text = "线索 %d/%d" % [clues_found.size(), CLUE_CATALOG.CLUES.size()]
	if clue_progress_label != null:
		clue_progress_label.text = "%d / %d" % [clues_found.size(), CLUE_CATALOG.CLUES.size()]
	if clue_progress_fill != null:
		var progress_ratio := float(clues_found.size()) / float(maxi(CLUE_CATALOG.CLUES.size(), 1))
		clue_progress_fill.size.x = 806.0 * progress_ratio
	if clue_list_container == null:
		return
	for child in clue_list_container.get_children():
		clue_list_container.remove_child(child)
		child.queue_free()
	for index in range(CLUE_CATALOG.CLUES.size()):
		var clue: Dictionary = CLUE_CATALOG.CLUES[index]
		var discovered := clues_found.has(String(clue["id"]))
		var row := _build_clue_row(index, clue, discovered)
		clue_list_container.add_child(row)


func _build_clue_row(index: int, clue: Dictionary, discovered: bool) -> PanelContainer:
	var accent_colors := [Color("#81C6CE"), Color("#D889B3"), Color("#E3C472"), Color("#A69ACB")]
	var accent: Color = accent_colors[index % accent_colors.size()]
	var row := PanelContainer.new()
	row.custom_minimum_size = Vector2(770, 72 if discovered else 62)
	var row_style := _panel_style(
		Color("#FFFDF7") if discovered else Color("#ECE9EF"),
		accent if discovered else Color("#C9C1CE"),
		10,
		2 if discovered else 1
	)
	row_style.content_margin_left = 10
	row_style.content_margin_right = 12
	row_style.content_margin_top = 9
	row_style.content_margin_bottom = 9
	row_style.shadow_color = Color(accent.r, accent.g, accent.b, 0.22) if discovered else Color(0.18, 0.14, 0.22, 0.10)
	row_style.shadow_size = 3 if discovered else 1
	row.add_theme_stylebox_override("panel", row_style)

	var layout := HBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	row.add_child(layout)
	var number_badge := PanelContainer.new()
	number_badge.custom_minimum_size = Vector2(54, 44)
	var badge_fill := Color("#8175A9") if discovered else Color("#D4CED8")
	var badge_border := accent if discovered else Color("#BDB4C3")
	var badge_style := _panel_style(badge_fill, badge_border, 8, 2)
	badge_style.shadow_size = 0
	number_badge.add_theme_stylebox_override("panel", badge_style)
	layout.add_child(number_badge)
	var number := _new_label("%02d" % [index + 1], 16, Color("#FFFBEA") if discovered else Color("#8E8594"), HORIZONTAL_ALIGNMENT_CENTER)
	number.custom_minimum_size = Vector2(50, 40)
	number_badge.add_child(number)

	var copy := VBoxContainer.new()
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy.add_theme_constant_override("separation", 1)
	layout.add_child(copy)
	var state := _new_label("已收录  ·  EVIDENCE" if discovered else "记录未解锁", 10, accent.darkened(0.28) if discovered else Color("#9C939F"), HORIZONTAL_ALIGNMENT_LEFT)
	state.custom_minimum_size = Vector2(0, 17)
	copy.add_child(state)
	var body := Label.new()
	body.text = String(clue["content"]) if discovered else "继续调查，新的发现会自动记录在这里。"
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.custom_minimum_size = Vector2(620, 28)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_override("font", FONT)
	body.add_theme_font_size_override("font_size", 13)
	body.add_theme_color_override("font_color", Color("#4B4164") if discovered else Color("#AAA2AC"))
	body.add_theme_constant_override("line_spacing", 4)
	copy.add_child(body)

	var status := _new_label("✓" if discovered else "···", 18, accent if discovered else Color("#B7AFBA"), HORIZONTAL_ALIGNMENT_CENTER)
	status.custom_minimum_size = Vector2(34, 42)
	layout.add_child(status)
	return row


func _clue_scrollbar_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := _panel_style(background, border, 6, 1)
	style.content_margin_left = 3
	style.content_margin_right = 3
	style.shadow_size = 0
	return style


func _open_clue_overlay() -> void:
	if not task_started or ai_busy or _any_overlay_visible():
		return
	_play_click()
	_refresh_clue_board()
	clue_overlay.show()
	_animate_overlay_in(clue_overlay)


func _close_clue_overlay() -> void:
	if clue_overlay == null or not clue_overlay.visible:
		return
	_play_click()
	clue_overlay.hide()


func _build_map_overlay() -> void:
	map_overlay = get_node_or_null("阶段二RPG可编辑UI/地图页面") as Control
	if map_overlay == null:
		push_error("找不到场景树中的阶段二地图页面。")
		return
	map_overlay.hide()
	map_location_label = map_overlay.get_node_or_null("当前地点") as Label
	var rest := map_overlay.get_node_or_null("休息室入口") as Button
	var hallway := map_overlay.get_node_or_null("走廊入口") as Button
	var studio := map_overlay.get_node_or_null("练习室入口") as Button
	var elevator := map_overlay.get_node_or_null("电梯间入口") as Button
	var close := map_overlay.get_node_or_null("关闭地图") as Button
	if rest != null:
		rest.pressed.connect(_move_to_location.bind("rest_room"))
	if hallway != null:
		hallway.pressed.connect(_move_to_location.bind("hallway"))
	if studio != null:
		studio.pressed.connect(_move_to_location.bind("practice_room"))
	if elevator != null:
		elevator.pressed.connect(_show_elevator_notice)
	if close != null:
		close.pressed.connect(_close_map)


func _add_map_destination(node_name: String, location_id: String, rect: Rect2) -> void:
	var destination := _new_flat_hotspot(node_name + "入口", rect, "前往%s" % LOCATION_LABELS[location_id])
	destination.pressed.connect(_move_to_location.bind(location_id))
	map_overlay.add_child(destination)


func _open_map() -> void:
	if not task_started or ai_busy or _any_overlay_visible():
		return
	_play_click()
	map_location_label.text = "当前所在地：%s" % LOCATION_LABELS[current_location]
	map_overlay.show()
	_animate_overlay_in(map_overlay)


func _close_map() -> void:
	if map_overlay == null or not map_overlay.visible:
		return
	_play_click()
	map_overlay.hide()


func _show_elevator_notice() -> void:
	_show_toast("电梯间功能开发中")


func _build_world_narration_overlay() -> void:
	world_narration_overlay = Control.new()
	world_narration_overlay.name = "现场旁白"
	_full_rect(world_narration_overlay)
	world_narration_overlay.z_index = 420
	world_narration_overlay.hide()
	add_child(world_narration_overlay)
	var dim := ColorRect.new()
	_full_rect(dim)
	dim.color = Color(0.04, 0.03, 0.06, 0.20)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	world_narration_overlay.add_child(dim)
	var art := TextureRect.new()
	_full_rect(art)
	art.texture = NARRATION_TEXTURE
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_SCALE
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world_narration_overlay.add_child(art)
	world_narration_body = _new_rich_label("", 18, Color("#0E0D0F"))
	world_narration_body.position = Vector2(244, 439)
	world_narration_body.size = Vector2(661, 157)
	world_narration_body.add_theme_constant_override("line_separation", 8)
	if protagonist_italic_font != null:
		world_narration_body.add_theme_font_override("italics_font", protagonist_italic_font)
	art.add_child(world_narration_body)
	var hint := _new_label(
		CONTINUE_HINT_STYLE.TEXT,
		CONTINUE_HINT_STYLE.FONT_SIZE,
		Color("#6B5969"),
		HORIZONTAL_ALIGNMENT_RIGHT
	)
	hint.position = Vector2(736, 582)
	hint.size = Vector2(174, 28)
	world_narration_overlay.add_child(hint)
	var continue_button := Button.new()
	continue_button.position = Vector2(0, 92)
	continue_button.size = Vector2(1152, 556)
	continue_button.flat = true
	continue_button.focus_mode = Control.FOCUS_NONE
	continue_button.pressed.connect(_close_world_narration)
	world_narration_overlay.add_child(continue_button)


func _build_solution_overlay() -> void:
	solution_overlay = _new_overlay("提交方案")
	var card := _new_modal_card(solution_overlay, Rect2(112, 22, 928, 604), Color("#FFF9F1"))
	card.name = "最终协调方案手账"
	var card_style := _panel_style(Color("#FFF9F1"), Color("#65467E"), 9, 3)
	card_style.shadow_color = Color(0.12, 0.07, 0.18, 0.52)
	card_style.shadow_size = 14
	card_style.shadow_offset = Vector2(7, 8)
	card.add_theme_stylebox_override("panel", card_style)
	var inner_frame := Panel.new()
	inner_frame.position = Vector2(10, 10)
	inner_frame.size = Vector2(908, 584)
	inner_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner_frame.add_theme_stylebox_override("panel", _outline_style(Color("#CFA3C6"), 6, 1))
	card.add_child(inner_frame)

	var header_band := Panel.new()
	header_band.name = "方案页眉"
	header_band.position = Vector2(18, 18)
	header_band.size = Vector2(892, 92)
	header_band.add_theme_stylebox_override("panel", _panel_style(Color("#DDF4F2"), Color("#71538B"), 6, 2))
	card.add_child(header_band)
	for stripe_data in [
		[Color("#E56FA7"), 0.0, 236.0],
		[Color("#79C6D1"), 236.0, 220.0],
		[Color("#E7C264"), 456.0, 196.0],
		[Color("#A996C9"), 652.0, 240.0],
	]:
		var stripe := ColorRect.new()
		stripe.position = Vector2(float(stripe_data[1]), 86)
		stripe.size = Vector2(float(stripe_data[2]), 6)
		stripe.color = stripe_data[0]
		stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
		header_band.add_child(stripe)
	var icon_back := Panel.new()
	icon_back.position = Vector2(28, 23)
	icon_back.size = Vector2(66, 58)
	icon_back.add_theme_stylebox_override("panel", _panel_style(Color("#FFF8E8"), Color("#E56FA7"), 4, 2))
	header_band.add_child(icon_back)
	var header_icon := _cropped_phone_art(SOLUTION_DECOR_TEXTURE, Rect2(0, 0, 114, 114), Vector2(-8, -12))
	header_icon.name = "协调方案像素图标"
	header_icon.size = Vector2(82, 82)
	header_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon_back.add_child(header_icon)
	var eyebrow := _new_label("FINAL CHECK  /  MANAGER NOTE", 10, Color("#A14E7B"), HORIZONTAL_ALIGNMENT_LEFT)
	eyebrow.position = Vector2(112, 18)
	eyebrow.size = Vector2(380, 18)
	header_band.add_child(eyebrow)
	var title := _new_label("最终协调方案", 25, Color("#4E3563"), HORIZONTAL_ALIGNMENT_LEFT)
	title.position = Vector2(110, 33)
	title.size = Vector2(340, 36)
	header_band.add_child(title)
	var subtitle := _new_label("只记录已查证的信息与实际达成的安排", 11, Color("#75657D"), HORIZONTAL_ALIGNMENT_LEFT)
	subtitle.position = Vector2(112, 66)
	subtitle.size = Vector2(390, 18)
	header_band.add_child(subtitle)
	var evidence_tag := Panel.new()
	evidence_tag.position = Vector2(530, 30)
	evidence_tag.size = Vector2(152, 36)
	evidence_tag.add_theme_stylebox_override("panel", _panel_style(Color("#FFF5D8"), Color("#D5A944"), 4, 2))
	header_band.add_child(evidence_tag)
	var evidence_text := _new_label("★ EVIDENCE ONLY", 10, Color("#80632B"), HORIZONTAL_ALIGNMENT_CENTER)
	evidence_text.position = Vector2(6, 3)
	evidence_text.size = Vector2(140, 30)
	evidence_tag.add_child(evidence_text)
	solution_close_button = _new_button("↩ 继续调查", Vector2(174, 46), Color("#73578B"))
	solution_close_button.position = Vector2(700, 25)
	solution_close_button.add_theme_font_size_override("font_size", 13)
	solution_close_button.add_theme_stylebox_override("normal", _panel_style(Color("#73578B"), Color("#E4A7C8"), 5, 2))
	solution_close_button.add_theme_stylebox_override("hover", _panel_style(Color("#D568A1"), Color("#FFF5D8"), 5, 2))
	solution_close_button.add_theme_stylebox_override("pressed", _panel_style(Color("#533B68"), Color("#8FD3D9"), 5, 2))
	solution_close_button.pressed.connect(_close_solution)
	header_band.add_child(solution_close_button)

	var choice_row := Panel.new()
	choice_row.name = "01_录音时间确认"
	choice_row.position = Vector2(18, 120)
	choice_row.size = Vector2(892, 68)
	choice_row.add_theme_stylebox_override("panel", _solution_row_style(Color("#E3C472"), true))
	card.add_child(choice_row)
	var choice_number := _solution_number_badge("01", Color("#E3C472"))
	choice_number.position = Vector2(10, 10)
	choice_row.add_child(choice_number)
	var choice_caption := _new_label("◆ 录音时间确认", 10, Color("#96742B"), HORIZONTAL_ALIGNMENT_LEFT)
	choice_caption.position = Vector2(72, 7)
	choice_caption.size = Vector2(292, 18)
	choice_row.add_child(choice_caption)
	var choice_label := _new_label("是否让%s于七点准时去录制？" % Global.get_character_name(focus_member_id), 14, Color("#4B4164"), HORIZONTAL_ALIGNMENT_LEFT)
	choice_label.position = Vector2(72, 24)
	choice_label.size = Vector2(300, 34)
	choice_row.add_child(choice_label)
	record_at_seven = OptionButton.new()
	record_at_seven.position = Vector2(382, 9)
	record_at_seven.size = Vector2(498, 50)
	record_at_seven.add_item("请选择")
	record_at_seven.add_item("是 · 七点前往录音棚")
	record_at_seven.add_item("否 · 按下方方案安排")
	record_at_seven.add_theme_font_override("font", FONT)
	record_at_seven.add_theme_font_size_override("font_size", 13)
	record_at_seven.add_theme_color_override("font_color", Color("#4B4164"))
	record_at_seven.add_theme_color_override("font_hover_color", Color("#744B78"))
	record_at_seven.add_theme_color_override("font_pressed_color", Color("#4B4164"))
	record_at_seven.add_theme_stylebox_override("normal", _solution_input_style(Color("#E3C472"), false))
	record_at_seven.add_theme_stylebox_override("hover", _solution_input_style(Color("#81C6CE"), true))
	record_at_seven.add_theme_stylebox_override("pressed", _solution_input_style(Color("#D889B3"), true))
	record_at_seven.add_theme_stylebox_override("focus", _outline_style(Color("#D889B3"), 9, 2))
	choice_row.add_child(record_at_seven)
	var choice_popup := record_at_seven.get_popup()
	choice_popup.add_theme_font_override("font", FONT)
	choice_popup.add_theme_font_size_override("font_size", 13)
	choice_popup.add_theme_color_override("font_color", Color("#4B4164"))
	choice_popup.add_theme_color_override("font_hover_color", Color("#4B4164"))
	choice_popup.add_theme_stylebox_override("panel", _solution_input_style(Color("#A69ACB"), false))
	choice_popup.add_theme_stylebox_override("hover", _solution_input_style(Color("#D889B3"), true))

	focus_plan_input = _add_solution_field(card, 198, 2, "对于 %s，有什么额外安排？" % Global.get_character_name(focus_member_id), "准备、交通、回程、补测或休息安排……", Color("#70BEC9"))
	director_plan_input = _add_solution_field(card, 276, 3, "对于郑多温的额外安排", "中心位测试、替补走位、次日补测时间……", Color("#D96A9F"))
	members_plan_input = _add_solution_field(card, 354, 4, "对于另外两名成员，有什么额外安排？", "继续排练的内容、等待方式或同步机制……", Color("#9582BE"))
	other_plan_input = _add_solution_field(card, 432, 5, "是否还有别的事要做？", "审批留痕、录音棚确认、后续汇报……", Color("#D8AD47"))

	var footer_note := Panel.new()
	footer_note.name = "提交前确认"
	footer_note.position = Vector2(18, 520)
	footer_note.size = Vector2(620, 56)
	footer_note.add_theme_stylebox_override("panel", _panel_style(Color("#FCEBF3"), Color("#D77AA7"), 5, 2))
	card.add_child(footer_note)
	var note_star := _new_label("!", 16, Color("#FFF8E8"), HORIZONTAL_ALIGNMENT_CENTER)
	note_star.position = Vector2(12, 11)
	note_star.size = Vector2(32, 32)
	note_star.add_theme_stylebox_override("normal", _panel_style(Color("#D65F98"), Color("#714F86"), 4, 2))
	footer_note.add_child(note_star)
	var note := _new_label("提交前请确认：方案中的信息都来自你的实际调查。", 12, Color("#6B6085"), HORIZONTAL_ALIGNMENT_LEFT)
	note.position = Vector2(56, 8)
	note.size = Vector2(550, 40)
	footer_note.add_child(note)
	solution_submit_button = _new_button("确认并提交  ✓", Vector2(254, 56), Color("#CF4E89"))
	solution_submit_button.position = Vector2(656, 520)
	solution_submit_button.add_theme_font_size_override("font_size", 15)
	solution_submit_button.add_theme_stylebox_override("normal", _panel_style(Color("#D75491"), Color("#704B86"), 5, 3))
	solution_submit_button.add_theme_stylebox_override("hover", _panel_style(Color("#EA77AA"), Color("#8BD2D8"), 5, 3))
	solution_submit_button.add_theme_stylebox_override("pressed", _panel_style(Color("#A83D73"), Color("#FFF4D5"), 5, 3))
	solution_submit_button.pressed.connect(_submit_solution)
	card.add_child(solution_submit_button)


func _add_solution_field(
	card: Panel,
	y: float,
	index: int,
	title: String,
	placeholder: String,
	accent: Color
) -> TextEdit:
	var row := Panel.new()
	row.name = "%02d_协调安排" % index
	row.position = Vector2(18, y)
	row.size = Vector2(892, 70)
	row.add_theme_stylebox_override("panel", _solution_row_style(accent, false))
	card.add_child(row)
	var number_badge := _solution_number_badge("%02d" % index, accent)
	number_badge.position = Vector2(10, 11)
	row.add_child(number_badge)
	var caption := _new_label("◆ 协调安排", 10, accent.darkened(0.26), HORIZONTAL_ALIGNMENT_LEFT)
	caption.position = Vector2(72, 7)
	caption.size = Vector2(292, 18)
	row.add_child(caption)
	var label := _new_label(title, 13, Color("#4B4164"), HORIZONTAL_ALIGNMENT_LEFT)
	label.position = Vector2(72, 23)
	label.size = Vector2(292, 40)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(label)
	var input := TextEdit.new()
	input.position = Vector2(382, 6)
	input.size = Vector2(498, 58)
	input.placeholder_text = placeholder
	input.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	input.add_theme_font_override("font", FONT)
	input.add_theme_font_size_override("font_size", 13)
	input.add_theme_color_override("font_color", Color("#40364D"))
	input.add_theme_color_override("font_placeholder_color", Color("#9F96A3"))
	input.add_theme_color_override("caret_color", Color("#D45B96"))
	input.add_theme_stylebox_override("normal", _solution_input_style(accent, false))
	input.add_theme_stylebox_override("focus", _solution_input_style(Color("#D889B3"), true))
	row.add_child(input)
	return input


func _solution_row_style(accent: Color, highlighted: bool) -> StyleBoxFlat:
	var style := _panel_style(
		Color("#FFF2CD") if highlighted else accent.lightened(0.78),
		accent,
		5,
		2
	)
	style.shadow_color = Color(0.20, 0.12, 0.28, 0.17)
	style.shadow_size = 2
	style.shadow_offset = Vector2(3, 3)
	return style


func _solution_number_badge(text_value: String, accent: Color) -> Panel:
	var badge := Panel.new()
	badge.size = Vector2(48, 48)
	var badge_style := _panel_style(Color("#624879"), accent, 4, 2)
	badge_style.shadow_size = 0
	badge.add_theme_stylebox_override("panel", badge_style)
	var label := _new_label(text_value, 15, Color("#FFF7DF"), HORIZONTAL_ALIGNMENT_CENTER)
	label.position = Vector2(2, 2)
	label.size = Vector2(44, 44)
	badge.add_child(label)
	return badge


func _solution_input_style(accent: Color, focused: bool) -> StyleBoxFlat:
	var style := _panel_style(
		Color("#FFFCF6") if not focused else Color("#FFF0F8"),
		accent,
		4,
		2
	)
	style.content_margin_left = 13
	style.content_margin_right = 13
	style.content_margin_top = 9
	style.content_margin_bottom = 9
	style.shadow_color = Color(0.20, 0.12, 0.28, 0.20)
	style.shadow_size = 3 if focused else 1
	style.shadow_offset = Vector2(2, 2)
	return style


func _build_loading_overlay() -> void:
	loading_overlay = _new_overlay("处理中")
	var card := _new_modal_card(loading_overlay, Rect2(376, 246, 400, 156), Color("#2D2435"))
	var title := _new_label("正在整理所有人的回答…", 19, Color("#FFF7FC"), HORIZONTAL_ALIGNMENT_CENTER)
	title.position = Vector2(24, 30)
	title.size = Vector2(352, 34)
	card.add_child(title)
	var detail := _new_label("事实核查　·　协调安排　·　执行风险", 13, Color("#DEB7D0"), HORIZONTAL_ALIGNMENT_CENTER)
	detail.position = Vector2(24, 78)
	detail.size = Vector2(352, 26)
	card.add_child(detail)
	var dots := _new_label("···", 24, Color("#F278B1"), HORIZONTAL_ALIGNMENT_CENTER)
	dots.position = Vector2(24, 108)
	dots.size = Vector2(352, 30)
	card.add_child(dots)
	var tween := dots.create_tween().set_loops()
	tween.tween_property(dots, "modulate:a", 0.25, 0.55)
	tween.tween_property(dots, "modulate:a", 1.0, 0.55)


func _build_ending_overlay() -> void:
	ending_overlay = _new_overlay("结局")
	var card := _new_modal_card(ending_overlay, Rect2(126, 52, 900, 544), Color("#F9F5F8"))
	var eyebrow := _new_label("任务结局", 13, Color("#C25288"), HORIZONTAL_ALIGNMENT_LEFT)
	eyebrow.name = "眉题"
	eyebrow.position = Vector2(34, 24)
	eyebrow.size = Vector2(180, 24)
	card.add_child(eyebrow)
	var title := _new_label("", 32, Color("#342536"), HORIZONTAL_ALIGNMENT_LEFT)
	title.name = "标题"
	title.position = Vector2(32, 50)
	title.size = Vector2(620, 46)
	card.add_child(title)
	var grade := _new_label("", 20, Color("#C64E87"), HORIZONTAL_ALIGNMENT_CENTER)
	grade.name = "评价"
	grade.position = Vector2(714, 44)
	grade.size = Vector2(150, 46)
	grade.add_theme_stylebox_override("normal", _panel_style(Color("#F6E3EE"), Color("#D36B9C"), 19, 1))
	card.add_child(grade)
	var scores := _new_rich_label("", 14, Color("#6A5365"))
	scores.name = "分数"
	scores.position = Vector2(34, 110)
	scores.size = Vector2(832, 32)
	card.add_child(scores)
	var verdict := _new_rich_label("", 16, Color("#4B3A48"))
	verdict.name = "判定"
	verdict.position = Vector2(34, 158)
	verdict.size = Vector2(832, 100)
	card.add_child(verdict)
	var divider := HSeparator.new()
	divider.position = Vector2(34, 420)
	divider.size = Vector2(832, 4)
	card.add_child(divider)
	var epilogue := _new_rich_label("", 16, Color("#4B3A48"))
	epilogue.name = "尾声"
	epilogue.position = Vector2(34, 286)
	epilogue.size = Vector2(832, 130)
	card.add_child(epilogue)
	var consequences := _new_rich_label("", 14, Color("#775C70"))
	consequences.name = "后果"
	consequences.position = Vector2(34, 428)
	consequences.size = Vector2(526, 84)
	consequences.scroll_active = true
	consequences.scroll_following = false
	_style_vertical_scrollbar(consequences.get_v_scroll_bar(), Color("#D46A9E"))
	card.add_child(consequences)
	var replay := _new_button("重新处理", Vector2(136, 46), Color("#9A6AA0"))
	replay.position = Vector2(580, 458)
	replay.pressed.connect(_replay_task)
	card.add_child(replay)
	ending_continue_button = _new_button("继续  ▸", Vector2(136, 46), Color("#D45F98"))
	ending_continue_button.position = Vector2(730, 458)
	ending_continue_button.add_theme_stylebox_override("hover", _panel_style(Color("#EC7FB2"), Color("#FFF2C7"), 10, 2))
	ending_continue_button.pressed.connect(_show_demo_ending)
	card.add_child(ending_continue_button)
	_build_demo_ending_overlay()


func _build_demo_ending_overlay() -> void:
	demo_ending_overlay = Control.new()
	demo_ending_overlay.name = "DEMO结束画面"
	_full_rect(demo_ending_overlay)
	demo_ending_overlay.z_index = 1200
	demo_ending_overlay.hide()
	add_child(demo_ending_overlay)
	var black := ColorRect.new()
	_full_rect(black)
	black.color = Color("#060408")
	black.mouse_filter = Control.MOUSE_FILTER_STOP
	demo_ending_overlay.add_child(black)
	production_credits = PRODUCTION_CREDITS_SCENE.instantiate() as ProductionCredits
	demo_ending_overlay.add_child(production_credits)
	production_credits.hide()

	demo_ending_content = Control.new()
	demo_ending_content.name = "结束画面内容"
	demo_ending_content.position = Vector2(306, 210)
	demo_ending_content.size = Vector2(540, 228)
	demo_ending_content.pivot_offset = demo_ending_content.size * 0.5
	demo_ending_overlay.add_child(demo_ending_content)
	var glow := Panel.new()
	glow.position = Vector2(12, 12)
	glow.size = Vector2(516, 204)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var glow_style := _panel_style(Color(0.09, 0.055, 0.12, 0.58), Color("#7F557D"), 18, 1)
	glow_style.shadow_color = Color(0.82, 0.32, 0.60, 0.18)
	glow_style.shadow_size = 22
	glow.add_theme_stylebox_override("panel", glow_style)
	demo_ending_content.add_child(glow)
	var eyebrow := _new_label("PHASE 02  ·  COMPLETE", 11, Color("#E678AA"), HORIZONTAL_ALIGNMENT_CENTER)
	eyebrow.position = Vector2(56, 38)
	eyebrow.size = Vector2(428, 24)
	demo_ending_content.add_child(eyebrow)
	var upper_rule := HSeparator.new()
	upper_rule.position = Vector2(116, 75)
	upper_rule.size = Vector2(308, 3)
	demo_ending_content.add_child(upper_rule)
	var message := _new_label("DEMO 到此结束，感谢游玩。", 27, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	message.name = "结束语"
	message.position = Vector2(34, 84)
	message.size = Vector2(472, 58)
	demo_ending_content.add_child(message)
	var thanks := _new_label("THANK YOU FOR PLAYING", 10, Color("#9C8F9C"), HORIZONTAL_ALIGNMENT_CENTER)
	thanks.position = Vector2(70, 151)
	thanks.size = Vector2(400, 22)
	demo_ending_content.add_child(thanks)
	for sparkle_data in [[Vector2(52, 58), "✦"], [Vector2(470, 58), "✦"], [Vector2(84, 164), "·"], [Vector2(446, 164), "·"]]:
		var sparkle := _new_label(String(sparkle_data[1]), 17, Color("#EFC3D9"), HORIZONTAL_ALIGNMENT_CENTER)
		sparkle.position = sparkle_data[0]
		sparkle.size = Vector2(24, 24)
		demo_ending_content.add_child(sparkle)


func _show_demo_ending() -> void:
	if demo_ending_overlay == null or demo_ending_overlay.visible:
		return
	_play_click()
	if ending_continue_button != null:
		ending_continue_button.disabled = true
	demo_ending_content.hide()
	production_credits.show()
	demo_ending_overlay.show()
	demo_ending_overlay.modulate.a = 0.0
	var fade := create_tween()
	fade.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	fade.tween_property(demo_ending_overlay, "modulate:a", 1.0, 0.38)
	await fade.finished
	ending_overlay.hide()
	await production_credits.play()
	production_credits.hide()
	demo_ending_content.show()
	demo_ending_content.modulate.a = 0.0
	demo_ending_content.scale = Vector2.ONE * 0.94
	var reveal := create_tween().set_parallel(true)
	reveal.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	reveal.tween_property(demo_ending_content, "scale", Vector2.ONE, 0.56)
	reveal.set_trans(Tween.TRANS_CUBIC)
	reveal.tween_property(demo_ending_content, "modulate:a", 1.0, 0.38)


func _show_intro() -> void:
	intro_overlay.show()
	intro_overlay.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(intro_overlay, "modulate:a", 1.0, 0.35)
	await tween.finished
	await _run_intro_sequence()


func _on_start_task() -> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(intro_overlay, "modulate:a", 0.0, 0.28)
	await tween.finished
	intro_overlay.hide()
	intro_overlay.modulate.a = 1.0
	task_started = true
	var free_roam_root := get_node_or_null("阶段二RPG可编辑UI") as Control
	if free_roam_root != null:
		free_roam_root.show()
	if rpg_hud != null:
		rpg_hud.show()
	_set_location("practice_room", false)
	_show_toast("行动时间 30:00 · 只有切换地点会消耗时间")


func _open_room_interaction(primary_id: String) -> void:
	if not task_started or ai_busy or deadline_forced or ending_shown:
		return
	if not _available_room_targets().has(primary_id):
		return
	_play_click()
	interaction_mode = "room"
	current_room_target = primary_id
	selected_room_targets = [primary_id]
	current_phone_target = ""
	_rebuild_interaction_target_buttons()
	_set_interaction_action_mode("dialogue")
	interaction_overlay.show()
	_animate_overlay_in(interaction_overlay)
	interaction_input.grab_focus()


func _open_free_action_input() -> void:
	if not task_started or ai_busy or _any_overlay_visible():
		return
	_play_click()
	interaction_mode = "room"
	current_room_target = ""
	selected_room_targets.clear()
	current_phone_target = ""
	_rebuild_interaction_target_buttons()
	_set_interaction_action_mode("free_action")
	interaction_overlay.show()
	_animate_overlay_in(interaction_overlay)
	interaction_input.grab_focus()


func _available_room_targets() -> Array[String]:
	if current_location == "rest_room":
		return ["director"]
	if current_location == "practice_room":
		return members.duplicate()
	return []


func _rebuild_interaction_target_buttons() -> void:
	interaction_target_button_map.clear()
	for child in interaction_target_buttons.get_children():
		interaction_target_buttons.remove_child(child)
		child.queue_free()
	for actor_id in _available_room_targets():
		var display_name := _actor_display_name(actor_id)
		var button := _new_interaction_target_button(display_name)
		if members.has(actor_id):
			button.custom_minimum_size.x = 140
			button.size_flags_horizontal = Control.SIZE_FILL
		button.name = "对话对象_%s" % actor_id
		button.toggle_mode = true
		button.button_pressed = selected_room_targets.has(actor_id)
		button.pressed.connect(_toggle_room_target.bind(actor_id))
		interaction_target_buttons.add_child(button)
		interaction_target_button_map[actor_id] = button
	_update_selected_room_targets()


func _toggle_room_target(actor_id: String) -> void:
	var button := interaction_target_button_map.get(actor_id) as Button
	if button == null:
		return
	if ai_busy:
		button.set_pressed_no_signal(selected_room_targets.has(actor_id))
		return
	if button.button_pressed:
		if not selected_room_targets.has(actor_id):
			selected_room_targets.append(actor_id)
	else:
		selected_room_targets.erase(actor_id)
	_update_selected_room_targets()


func _update_selected_room_targets() -> void:
	var selected_names: Array[String] = []
	for actor_id in selected_room_targets:
		selected_names.append(_actor_display_name(actor_id))
	current_room_target = selected_room_targets[0] if not selected_room_targets.is_empty() else ""
	if selected_names.is_empty():
		interaction_status_hint.text = "请先勾选至少一位对话对象"
	else:
		interaction_status_hint.text = "已选 %d 人：%s" % [selected_names.size(), "、".join(selected_names)]


func _set_interaction_action_mode(mode: String) -> void:
	if ai_busy:
		return
	interaction_action_mode = mode
	if interaction_speaker_portrait != null:
		interaction_speaker_portrait.hide()
	var is_dialogue := mode == "dialogue"
	interaction_dialogue_mode_button.set_pressed_no_signal(is_dialogue)
	interaction_free_action_mode_button.set_pressed_no_signal(not is_dialogue)
	interaction_target_hint.visible = is_dialogue
	interaction_target_buttons.visible = is_dialogue
	interaction_input.placeholder_text = "输入要对他们说的话……" if is_dialogue else "输入想查的资料、想找的人或想做的事……"
	interaction_status_hint.text = (
		interaction_status_hint.text
		if is_dialogue
		else "自由行动会由旁白判定；行动不会被当作对 NPC 说的话"
	)
	interaction_composer.show()
	interaction_dialogue.hide()
	interaction_input.grab_focus()


func _speaker_texture_for_actor(actor_id: String) -> Texture2D:
	if actor_id == "li":
		return LI_SPEAKER_TEXTURE
	if actor_id == "director":
		return DIRECTOR_SPEAKER_TEXTURE
	return MEMBER_SPEAKER_TEXTURES.get(actor_id) as Texture2D


func _interaction_avatar_for_actor(actor_id: String) -> Texture2D:
	var source: Texture2D = (
		LI_PIXEL_TEXTURE
		if actor_id == "li"
		else (
			DIRECTOR_PIXEL_TEXTURE
			if actor_id == "director"
			else MEMBER_TEXTURES.get(actor_id) as Texture2D
		)
	)
	if source == null:
		return null
	var atlas := AtlasTexture.new()
	atlas.atlas = source
	if actor_id == "li":
		atlas.region = Rect2(413, 83, 288, 467)
	elif actor_id == "director":
		atlas.region = Rect2(435, 66, 363, 479)
	else:
		atlas.region = Rect2(404, 30, 360, 360)
	return atlas


func _interaction_role_text(actor_id: String) -> String:
	if actor_id == "director":
		return "舞蹈总监 · 负责中心位测试"
	if actor_id == focus_member_id:
		return "核心录音成员 · 今晚原定九点录音"
	return "出道练习生 · 正在参加团体练习"


func _close_interaction() -> void:
	if ai_busy:
		return
	_play_click()
	interaction_input.release_focus()
	if interaction_speaker_portrait != null:
		interaction_speaker_portrait.hide()
	interaction_overlay.hide()
	interaction_input.text = ""
	current_room_target = ""
	selected_room_targets.clear()
	room_reply_queue.clear()
	room_reply_index = 0
	room_reply_streaming = false
	room_reply_ready = false
	room_player_prompt_visible = false
	_set_interaction_thinking(false)
	interaction_continue_button.show()
	interaction_stream_preview.clear()
	interaction_stream_session_key = ""
	_try_show_next_clue_notice()


func _interaction_streaming_enabled() -> bool:
	return false


func _player_reply_gate_enabled() -> bool:
	# 自由协调 RPG 覆写为 true：先展示玩家台词，AI 完成后再让玩家点击继续。
	return false


func _send_interaction() -> void:
	if ai_busy or deadline_forced or ending_shown:
		return
	var in_phone := interaction_mode in ["call", "sms"] and phone_session.visible
	if not in_phone and interaction_action_mode == "free_action":
		await _send_free_action()
		return
	var active_input: TextEdit = phone_session_input if in_phone else interaction_input
	var active_send: BaseButton = phone_session_send if in_phone else send_button
	var active_close: BaseButton = phone_session_back if in_phone else close_interaction_button
	var player_text := active_input.text.strip_edges()
	if player_text.is_empty():
		_show_toast("先写下你要说的话或要做的事")
		_shake(active_input)
		return
	var targets: Array = selected_room_targets.duplicate() if interaction_mode == "room" else [current_phone_target]
	if targets.is_empty():
		_show_toast("当前谈话对象无效，请重新点击人物")
		return
	if String(targets[0]).is_empty():
		_show_toast("当前谈话对象无效，请重新点击人物")
		return
	if interaction_mode == "room":
		targets = targets.filter(func(id): return _available_room_targets().has(id))
		if targets.is_empty():
			return
	if current_phone_target == "jayden" and (not jayden_call_connected or jayden_call_blocked or jayden_call_opening_index >= 0):
		return
	_begin_action("talk", player_text)
	var session_key := _room_session_key_for_targets(targets) if interaction_mode == "room" else "%s:%s" % [interaction_mode, current_phone_target]
	active_input.text = ""
	_append_transcript(session_key, "你", player_text, true, "")
	_load_transcript(session_key)
	var gate_room_reply := not in_phone and _player_reply_gate_enabled()
	if gate_room_reply:
		_show_pending_player_message(player_text)
	if current_phone_target == "jiang" and interaction_mode == "sms":
		await _handle_jiang_contact(session_key, player_text)
		return
	ai_busy = true
	active_send.disabled = true
	active_close.disabled = true
	active_input.editable = false
	if in_phone:
		phone_session_state.text = "通话中 · 对方正在回应……" if interaction_mode == "call" else "等待回复"
	else:
		interaction_status_hint.text = "对方正在回应……"
	var stream_callback := Callable()
	if _interaction_streaming_enabled() and not gate_room_reply:
		interaction_stream_session_key = session_key
		interaction_stream_preview.clear()
		if not in_phone:
			room_reply_streaming = true
		stream_callback = Callable(self, "_on_interaction_stream_update").bind(
			in_phone, session_key
		)
	var result: Dictionary = await ai_service.request_interaction(
		interaction_mode,
		targets,
		player_text,
		_task_state_for_ai(),
		stream_callback
	)
	var used_fallback := bool(result.get("fallback_used", false))
	var display_replies: Array = []
	if used_fallback:
		_cancel_interaction_reply_stream(in_phone, session_key)
		ai_busy = false
		active_send.disabled = false
		active_close.disabled = false
		active_input.editable = true
		active_input.text = player_text
		var failed_lines: Array = session_transcripts.get(session_key, [])
		if not failed_lines.is_empty():
			failed_lines.pop_back()
		if not dialogue_history.is_empty() and String(dialogue_history[-1].get("session", "")) == session_key:
			dialogue_history.pop_back()
		_load_transcript(session_key)
		var fallback_reason := String(
			result.get("fallback_reason", "暂未收到有效回复。")
		).strip_edges()
		push_warning("Task02 AI interaction failed: %s" % fallback_reason)
		if in_phone:
			phone_session_state.text = "模型连接失败 · 可重试"
		else:
			_update_selected_room_targets()
		_show_toast("%s 请重试；本轮未扣时。" % fallback_reason.trim_suffix("。"))
		return
	for raw_reply in result.get("replies", []):
		if typeof(raw_reply) == TYPE_DICTIONARY:
			display_replies.append((raw_reply as Dictionary).duplicate(true))
	var result_effects: Dictionary = (
		result.get("effects", {})
		if typeof(result.get("effects", {})) == TYPE_DICTIONARY
		else {}
	)
	var jayden_line_identified := bool(result_effects.get("identified", false))
	for item in display_replies:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var reply_speaker := String(item.get("speaker", "对方"))
		if in_phone and current_phone_target == "jayden" and not jayden_line_identified and reply_speaker == "姜恩彩":
			reply_speaker = "？"
			item["narration"] = String(item.get("narration", "")).replace("姜恩彩", "电话那头的女人")
		_append_transcript(session_key, reply_speaker, String(item.get("dialogue", "")), false, String(item.get("narration", "")))
	interaction_stream_preview.clear()
	interaction_stream_session_key = ""
	var room_stream_completed := false
	if not in_phone and room_reply_streaming:
		_complete_room_reply_stream(display_replies)
		room_stream_completed = true
	if not used_fallback:
		_apply_interaction_effects(result, targets, player_text)
		if interaction_mode == "room" and targets.has("director"):
			director_talk_count += 1
			await _maybe_fire_director_stall_hint()
		action_count += 1
		var speech_cost := _speech_seconds(player_text)
		for reply in result.get("replies", []):
			if String(reply.get("speaker", "")) != "旁白":
				speech_cost += _speech_seconds(String(reply.get("dialogue", "")))
		_spend_seconds(speech_cost)
	_load_transcript(session_key)
	ai_busy = false
	active_send.disabled = false
	active_close.disabled = false
	active_input.editable = true
	if in_phone:
		if current_phone_target == "jayden" and jayden_call_blocked:
			phone_session_state.text = "通话已结束"
			_hide_jayden_call_decisions()
			phone_session_input.hide()
			phone_session_send.hide()
			phone_session_hangup.show()
		elif used_fallback:
			phone_session_state.text = "模型连接失败 · 可重试"
		else:
			phone_session_state.text = "通话中 · 网络语音" if interaction_mode == "call" else "在线"
	else:
		if gate_room_reply:
			_prepare_room_replies_for_continue(display_replies)
		elif not room_stream_completed:
			_present_room_replies(display_replies)
	if in_phone:
		_try_show_next_clue_notice()
	if in_phone and not (current_phone_target == "jayden" and jayden_call_blocked):
		active_input.grab_focus()


func _send_free_action() -> void:
	var player_text := interaction_input.text.strip_edges().left(360)
	if player_text.is_empty():
		_show_toast("先写下你想做的事")
		_shake(interaction_input)
		return
	_begin_action("free_action", player_text)
	interaction_input.text = ""
	ai_busy = true
	send_button.disabled = true
	close_interaction_button.disabled = true
	interaction_input.editable = false
	interaction_status_hint.text = "正在判定行动结果……"
	var allowed := _free_action_allowed_clue_ids()
	var result: Dictionary = await ai_service.request_free_action(
		player_text,
		_task_state_for_ai(),
		CLUE_CATALOG.p4_list(clues_found),
		allowed
	)
	var result_replies: Array = []
	if bool(result.get("fallback_used", false)):
		ai_busy = false
		send_button.disabled = false
		close_interaction_button.disabled = false
		interaction_input.editable = true
		interaction_input.text = player_text
		_show_toast("行动判定失败，请重试；本轮未扣时。")
		return
	if bool(result.get("move_intent", false)):
		result_replies = [{"speaker": "旁白", "dialogue": "要移动地点，请关闭输入区后使用地图。", "narration": ""}]
	else:
		_spend_seconds(float(result.get("time_cost", 0)))
		action_count += 1
		var discovered: Array[String] = []
		var raw_ids: Variant = result.get("clue_ids", [])
		if raw_ids is Array:
			for raw_id in raw_ids:
				var clue_id := String(raw_id)
				if CLUE_CATALOG.ids().has(clue_id) and not discovered.has(clue_id):
					discovered.append(clue_id)
		if bool(result.get("unlock_jayden", false)):
			_unlock_jayden_contact()
		for clue_id in discovered:
			_discover_clue(clue_id, false)
		if discovered.is_empty():
			result_replies = [{"speaker": "旁白", "dialogue": String(result.get("narration", "")), "narration": ""}]
		else:
			for clue_id in discovered:
				result_replies.append({"speaker": "旁白", "dialogue": CLUE_CATALOG.content(clue_id), "narration": ""})
	ai_busy = false
	send_button.disabled = false
	close_interaction_button.disabled = false
	interaction_input.editable = true
	_present_room_replies(result_replies)


func _free_action_allowed_clue_ids() -> Array[String]:
	var allowed: Array[String] = []
	if not clues_found.has("studio_schedule"):
		allowed.append("studio_schedule")
	return allowed


func _handle_jiang_contact(session_key: String, player_text: String) -> void:
	ai_busy = true
	phone_session_send.disabled = true
	phone_session_back.disabled = true
	phone_session_input.editable = false
	phone_session_state.text = "等待回复……"
	_spend_seconds(180 + _speech_seconds(player_text))
	var outcome := "消息已送达；等待一百八十秒后仍是未读状态。"
	ai_service.record_external_event("姜恩彩", player_text, outcome)
	_append_transcript(session_key, "旁白", "消息已送达。等待 180 秒后，状态仍停在未读。", false, "")
	_discover_clue("jae_unreachable")
	action_count += 1
	_load_transcript(session_key)
	ai_busy = false
	phone_session_state.text = "离线 · 180 秒仍未读"
	phone_session_icon.add_theme_color_override("font_color", Color("#9AA8AE"))
	phone_session_hangup.hide()
	phone_session_send.disabled = false
	phone_session_back.disabled = false
	phone_session_input.editable = true
	phone_session_input.grab_focus()


func _room_session_key_for_targets(targets: Array) -> String:
	var ids: Array[String] = []
	for target in targets:
		ids.append(String(target))
	ids.sort()
	return "room:%s" % "+".join(ids)


func _on_interaction_stream_update(
	value: Variant, metadata: Dictionary, in_phone: bool, session_key: String
) -> void:
	if session_key != interaction_stream_session_key:
		return
	var display_replies: Array = []
	if value is Array:
		for raw_item in value:
			if not raw_item is Dictionary:
				continue
			var item: Dictionary = (raw_item as Dictionary).duplicate(true)
			if (
				in_phone
				and current_phone_target == "jayden"
				and not bool(metadata.get("identified", false))
				and String(item.get("speaker", "")) == "姜恩彩"
			):
				item["speaker"] = "？"
				item["narration"] = String(item.get("narration", "")).replace(
					"姜恩彩", "电话那头的女人"
				)
			display_replies.append(item)
	if in_phone:
		var updated_preview: Array = []
		for item in display_replies:
			updated_preview.append(
				{
					"speaker": String(item.get("speaker", "对方")),
					"dialogue": String(item.get("dialogue", item.get("text", ""))),
					"player": false,
					"narration": String(item.get("narration", "")),
				}
			)
		if JSON.stringify(updated_preview) == JSON.stringify(interaction_stream_preview):
			return
		interaction_stream_preview = updated_preview
		_load_transcript(session_key)
		return
	_set_streamed_room_replies(display_replies)


func _cancel_interaction_reply_stream(in_phone: bool, session_key: String) -> void:
	interaction_stream_preview.clear()
	interaction_stream_session_key = ""
	if in_phone:
		_load_transcript(session_key)
		return
	room_reply_streaming = false
	room_reply_ready = false
	room_player_prompt_visible = false
	room_reply_queue.clear()
	room_reply_index = 0
	interaction_speaker_portrait.hide()
	interaction_dialogue.hide()
	_set_interaction_thinking(false)
	interaction_continue_button.disabled = false
	interaction_continue_button.show()
	interaction_composer.show()


func _complete_room_reply_stream(value: Variant) -> void:
	_set_streamed_room_replies(value)
	room_reply_streaming = false
	if room_reply_queue.is_empty():
		_present_room_replies([])
		return
	_show_current_room_reply()


func _set_streamed_room_replies(value: Variant) -> void:
	var updated_queue := _room_reply_items(value)
	if JSON.stringify(updated_queue) == JSON.stringify(room_reply_queue):
		return
	var had_replies := not room_reply_queue.is_empty()
	room_reply_queue = updated_queue
	if room_reply_queue.is_empty():
		room_reply_index = 0
		interaction_speaker_portrait.hide()
		interaction_dialogue.hide()
		interaction_composer.show()
		return
	if not had_replies:
		room_reply_index = 0
	else:
		room_reply_index = mini(room_reply_index, room_reply_queue.size() - 1)
	interaction_composer.hide()
	interaction_dialogue.show()
	_show_current_room_reply()


func _room_reply_items(value: Variant) -> Array:
	value = ai_service.resolve_display_payload(value, _task_state_for_ai())
	var result: Array = []
	var source_index := 0
	if value is Array:
		for raw_item in value:
			if raw_item is Dictionary:
				var item: Dictionary = raw_item
				var dialogue := String(item.get("dialogue", item.get("text", ""))).strip_edges()
				var narration := String(item.get("narration", "")).strip_edges()
				if not narration.is_empty():
					_append_room_text_pages(
						result, "旁白", narration, source_index, "narration", {}
					)
				if not dialogue.is_empty():
					_append_room_text_pages(
						result,
						String(item.get("speaker", "对方")),
						dialogue,
						source_index,
						"dialogue",
						item
					)
			source_index += 1
	return result


func _append_room_text_pages(
	queue: Array,
	speaker: String,
	text_value: String,
	source_index: int,
	page_kind: String,
	template: Dictionary
) -> void:
	var pages := _phone_paginate(text_value, INTERACTION_PAGE_PREFERRED_LENGTH)
	if pages.is_empty():
		return
	var page_group := "%d:%s" % [source_index, page_kind]
	for page_index in range(pages.size()):
		var page: Dictionary = template.duplicate(true)
		page["speaker"] = speaker
		page["dialogue"] = pages[page_index]
		page["narration"] = ""
		page["_page_group"] = page_group
		page["_page_index"] = page_index
		page["_page_count"] = pages.size()
		queue.append(page)


func _room_reply_has_next_page(index: int) -> bool:
	if index < 0 or index + 1 >= room_reply_queue.size():
		return false
	var current: Dictionary = room_reply_queue[index]
	var next: Dictionary = room_reply_queue[index + 1]
	var group := String(current.get("_page_group", ""))
	return not group.is_empty() and group == String(next.get("_page_group", ""))


func _present_room_replies(value: Variant) -> void:
	room_reply_streaming = false
	room_reply_ready = true
	room_player_prompt_visible = false
	room_reply_queue = _room_reply_items(value)
	if room_reply_queue.is_empty():
		room_reply_queue.append({"speaker": "旁白", "dialogue": "暂时没有得到新的回应。", "narration": ""})
	room_reply_index = 0
	interaction_composer.hide()
	interaction_dialogue.show()
	_show_current_room_reply()


func _show_pending_player_message(player_text: String) -> void:
	room_reply_streaming = false
	room_reply_ready = false
	room_player_prompt_visible = true
	room_reply_queue.clear()
	room_reply_index = 0
	interaction_composer.hide()
	interaction_dialogue.show()
	interaction_speaker_portrait.hide()
	interaction_dialogue_speaker.text = "你"
	interaction_dialogue_speaker.add_theme_color_override("font_color", Color.WHITE)
	# 玩家说出口的内容保持正体；这里不包裹 [i]。
	interaction_dialogue_body.text = _bbcode_escape(player_text)
	interaction_dialogue_body.visible_characters = -1
	interaction_continue_button.hide()
	if interaction_thinking_hint != null:
		interaction_thinking_hint.text = "对方正在思考中……"
	_set_interaction_thinking(true)


func _prepare_room_replies_for_continue(value: Variant) -> void:
	room_reply_queue = _room_reply_items(value)
	if room_reply_queue.is_empty():
		room_reply_queue.append({"speaker": "旁白", "dialogue": "暂时没有得到新的回应。", "narration": ""})
	room_reply_index = 0
	room_reply_ready = true
	_set_interaction_thinking(false)
	interaction_continue_button.disabled = false
	interaction_continue_button.text = "继续 ▸"
	_reveal_interaction_continue()


func _show_current_room_reply() -> void:
	if room_reply_index < 0 or room_reply_index >= room_reply_queue.size():
		_finish_room_reply_sequence()
		return
	var item: Dictionary = ai_service.resolve_display_payload(room_reply_queue[room_reply_index], _task_state_for_ai())
	var speaker := String(item.get("speaker", "旁白"))
	var narration := _player_named_narration(String(item.get("narration", "")).strip_edges())
	var dialogue := String(item.get("dialogue", item.get("text", ""))).strip_edges()
	if speaker == "旁白":
		dialogue = _player_named_narration(dialogue)
	interaction_dialogue_speaker.text = "【%s】" % speaker
	interaction_dialogue_speaker.add_theme_color_override("font_color", Color.WHITE)
	var speaker_actor_id := _actor_id_from_name(speaker)
	var speaker_texture: Texture2D = _speaker_texture_for_actor(speaker_actor_id) if not speaker_actor_id.is_empty() else null
	interaction_speaker_portrait.texture = speaker_texture
	interaction_speaker_portrait.visible = speaker_texture != null
	var blocks: Array[String] = []
	if not narration.is_empty() and narration != "等待":
		# 普通旁白不使用斜体；斜体只留给显式的主控内心活动。
		blocks.append("[color=#7B6B77]%s[/color]" % _bbcode_escape(narration))
	blocks.append(_bbcode_escape(dialogue))
	interaction_dialogue_body.text = "\n".join(blocks)
	_set_interaction_thinking(false)
	interaction_continue_button.show()
	var waiting_for_next := room_reply_streaming and room_reply_index + 1 >= room_reply_queue.size()
	interaction_continue_button.disabled = waiting_for_next
	interaction_continue_button.text = (
		"生成中…"
		if waiting_for_next
		else (
			"下一页 ▸"
			if _room_reply_has_next_page(room_reply_index)
			else ("继续 ▸" if room_reply_index + 1 < room_reply_queue.size() else "回应 ▸")
		)
	)


func _continue_room_reply() -> void:
	if room_player_prompt_visible:
		if not room_reply_ready:
			return
		_play_click()
		room_player_prompt_visible = false
		_show_current_room_reply()
		return
	if room_reply_streaming and room_reply_index + 1 >= room_reply_queue.size():
		return
	_play_click()
	room_reply_index += 1
	if room_reply_index >= room_reply_queue.size():
		_finish_room_reply_sequence()
	else:
		_show_current_room_reply()


func _finish_room_reply_sequence() -> void:
	room_reply_streaming = false
	room_reply_queue.clear()
	room_reply_index = 0
	room_reply_ready = false
	room_player_prompt_visible = false
	interaction_speaker_portrait.hide()
	interaction_dialogue.hide()
	interaction_continue_button.disabled = false
	interaction_continue_button.show()
	_set_interaction_thinking(false)
	interaction_composer.show()
	if interaction_action_mode == "dialogue":
		_update_selected_room_targets()
	else:
		interaction_status_hint.text = "继续输入自由行动，或切回对话"
	interaction_input.grab_focus()
	_try_show_next_clue_notice()


func _set_interaction_thinking(active: bool) -> void:
	if interaction_thinking_tween != null and interaction_thinking_tween.is_valid():
		interaction_thinking_tween.kill()
	if interaction_thinking_hint == null:
		return
	interaction_thinking_hint.modulate.a = 1.0
	interaction_thinking_hint.visible = active
	if not active:
		return
	interaction_thinking_tween = interaction_thinking_hint.create_tween().set_loops()
	interaction_thinking_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	interaction_thinking_tween.tween_property(interaction_thinking_hint, "modulate:a", 0.48, 0.62)
	interaction_thinking_tween.tween_property(interaction_thinking_hint, "modulate:a", 1.0, 0.62)


func _reveal_interaction_continue() -> void:
	interaction_continue_button.show()
	interaction_continue_button.pivot_offset = interaction_continue_button.size * 0.5
	interaction_continue_button.modulate.a = 0.0
	interaction_continue_button.scale = Vector2.ONE * 0.9
	var reveal := interaction_continue_button.create_tween().set_parallel(true)
	reveal.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	reveal.tween_property(interaction_continue_button, "scale", Vector2.ONE, 0.28)
	reveal.set_trans(Tween.TRANS_CUBIC)
	reveal.tween_property(interaction_continue_button, "modulate:a", 1.0, 0.18)


func _append_transcript(session_key: String, speaker: String, dialogue: String, is_player: bool, narration: String) -> void:
	if not is_player:
		speaker = _member_display_text(speaker)
		dialogue = _member_display_text(dialogue)
		narration = _member_display_text(narration)
	var lines: Array = session_transcripts.get(session_key, [])
	var entry := {
		"session": session_key,
		"time": _current_task_clock_text(),
		"location": current_location,
		"speaker": speaker,
		"dialogue": dialogue,
		"player": is_player,
		"narration": narration
	}
	lines.append(entry.duplicate(true))
	session_transcripts[session_key] = lines
	dialogue_history.append(entry)


func _load_transcript(session_key: String) -> void:
	var lines: Array = session_transcripts.get(session_key, []).duplicate(true)
	if session_key == interaction_stream_session_key:
		lines.append_array(interaction_stream_preview)
	lines = ai_service.resolve_display_payload(lines, _task_state_for_ai())
	var phone_output := interaction_mode in ["call", "sms"] and phone_session != null and phone_session.visible
	if phone_output:
		var output: RichTextLabel = phone_session_transcript
		if lines.is_empty():
			output.text = ""
		else:
			var blocks: Array[String] = []
			for item in lines:
				if String(item.get("speaker", "")) == "系统":
					continue
				var is_player := bool(item.get("player", false))
				var speaker_color := SPEAKER_NAME_PALETTE.hex_for(
					"你" if is_player else String(item.get("speaker", ""))
				)
				var item_speaker := String(item.get("speaker", ""))
				var narration := _player_named_narration(String(item.get("narration", "")))
				var dialogue := String(item.get("dialogue", ""))
				if item_speaker == "旁白":
					dialogue = _player_named_narration(dialogue)
				var block := "[color=%s][b]【%s】[/b][/color]\n%s" % [speaker_color, _bbcode_escape(item_speaker), _bbcode_escape(dialogue)]
				if not narration.is_empty() and narration != "等待":
					block = "[color=#93838F]【旁白】\n%s[/color]\n%s" % [_bbcode_escape(narration), block]
				blocks.append(block)
			output.text = "\n\n".join(blocks) if not blocks.is_empty() else ""
		call_deferred("_scroll_transcript_bottom")


func _rebuild_room_message_bubbles(lines: Array) -> void:
	for child in room_message_list.get_children():
		room_message_list.remove_child(child)
		child.queue_free()
	var visible_count := 0
	for item in lines:
		if String(item.get("speaker", "")) == "系统":
			continue
		var dialogue := String(item.get("dialogue", "")).strip_edges()
		if dialogue.is_empty():
			continue
		var narration := String(item.get("narration", "")).strip_edges()
		if not narration.is_empty() and narration != "等待":
			dialogue = "（%s）\n%s" % [narration, dialogue]
		_add_room_message_bubble(dialogue, bool(item.get("player", false)))
		visible_count += 1
	if visible_count == 0:
		var accent := LDR_CHAT_THEME.accent_color(current_room_target)
		var empty_hint := _new_label("还没有说话。直接输入你想说的内容。", 16, Color(accent.r, accent.g, accent.b, 0.72), HORIZONTAL_ALIGNMENT_CENTER)
		empty_hint.custom_minimum_size = Vector2(563, 74)
		room_message_list.add_child(empty_hint)


func _add_room_message_bubble(text_value: String, is_player: bool) -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(563, 0)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", -4)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bubble := PanelContainer.new()
	var text_width := _room_message_text_width(text_value)
	bubble.custom_minimum_size = Vector2(text_width + 32.0, 54.0)
	bubble.size_flags_horizontal = Control.SIZE_SHRINK_END if is_player else Control.SIZE_SHRINK_BEGIN
	bubble.add_theme_stylebox_override("panel", _room_message_bubble_style(is_player))
	var body := Label.new()
	body.text = text_value
	body.custom_minimum_size.x = text_width
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_override("font", FONT)
	body.add_theme_font_size_override("font_size", 18)
	body.add_theme_color_override("font_color", LDR_CHAT_THEME.message_color(current_room_target, is_player))
	body.add_theme_constant_override("line_spacing", 5)
	bubble.add_child(body)
	if is_player:
		row.add_child(spacer)
		row.add_child(bubble)
	else:
		row.add_child(bubble)
		row.add_child(spacer)
	room_message_list.add_child(row)


func _room_message_text_width(text_value: String) -> float:
	var widest := 0.0
	for line in text_value.split("\n"):
		widest = maxf(widest, FONT.get_string_size(String(line), HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x)
	return clampf(widest, 88.0, 420.0)


func _room_message_bubble_style(is_player: bool) -> StyleBoxFlat:
	return LDR_CHAT_THEME.make_bubble_style(current_room_target, is_player)


func _scroll_transcript_bottom() -> void:
	await get_tree().process_frame
	var phone_output := interaction_mode in ["call", "sms"] and phone_session != null and phone_session.visible
	var active_scroll: ScrollContainer = phone_session_scroll if phone_output else transcript_scroll
	if is_instance_valid(active_scroll):
		active_scroll.scroll_vertical = int(active_scroll.get_v_scroll_bar().max_value)


func _apply_interaction_effects(result: Dictionary, targets: Array, player_text: String) -> void:
	for target in targets:
		var actor_id := String(target)
		if actor_id == "director" or members.has(actor_id):
			_add_consulted(actor_id)
	var effects: Dictionary = result.get("effects", {}) if typeof(result.get("effects", {})) == TYPE_DICTIONARY else {}
	if bool(effects.get("unlock_contact", false)):
		_unlock_jayden_contact()
	if bool(effects.get("asked_dating", false)):
		_discover_clue("jae_dating")
	if targets.has("jayden") and bool(effects.get("identified", false)):
		phone_session_name.text = "姜恩彩"
		phone_session_name.add_theme_color_override(
			"font_color", SPEAKER_NAME_PALETTE.color_for("姜恩彩")
		)
	if targets.has("jayden") and bool(effects.get("hang_up", false)):
		jayden_waiting_decision = false
		jayden_call_blocked = true
		jayden_call_connected = false
	var proposed_facts: Variant = effects.get("new_facts", [])
	if typeof(proposed_facts) == TYPE_ARRAY:
		for raw_fact in proposed_facts:
			var fact := String(raw_fact)
			if _effect_is_logical(fact, targets, player_text):
				_add_fact(fact)
	_update_hud()


func _effect_is_logical(fact: String, targets: Array, text: String) -> bool:
	match fact:
		"schedule_free": return false
		"jayden_denial": return false
		"written_trace": return targets.has("li") and (interaction_mode == "sms" or _contains_any(text, ["书面", "邮件", "留痕", "审批"]))
		"director_agreed": return targets.has("director")
		"focus_ready": return targets.has(focus_member_id)
		"ar_backed_down": return targets.has("li") and facts.has("jayden_denial")
	return false


func _add_consulted(actor_id: String) -> void:
	if not consulted.has(actor_id):
		consulted.append(actor_id)


func _add_fact(fact: String) -> void:
	if facts.has(fact):
		return
	facts.append(fact)
	_show_toast("新进展 · %s" % FACT_LABELS.get(fact, fact))


func _unlock_jayden_contact() -> void:
	if contact_unlocked:
		return
	contact_unlocked = true
	ai_service.record_external_event("联系人", "索取JAYDEN工作号码", "说明核实目的后，成功获得联系方式。")
	_show_toast("已获取JAYDEN的工作号码")
	_discover_clue("jayden_call")
	_refresh_phone_contacts()


func _open_phone() -> void:
	if not task_started or ai_busy or deadline_forced or ending_shown:
		return
	_play_click()
	interaction_mode = "room"
	current_phone_target = ""
	phone_selected_contact_id = ""
	phone_contacts_expanded = false
	_refresh_phone_contacts()
	phone_contact_drawer.hide()
	phone_contact_action_panel.hide()
	phone_desktop.show()
	phone_home.hide()
	phone_work.hide()
	phone_session.hide()
	phone_overlay.show()
	phone_overlay.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(phone_overlay, "modulate:a", 1.0, 0.25)


func _close_phone() -> void:
	if ai_busy:
		return
	_end_phone_session()
	_play_click()
	phone_session_input.release_focus()
	phone_overlay.hide()
	phone_selected_contact_id = ""
	phone_contacts_expanded = false
	phone_contact_drawer.hide()
	phone_contact_action_panel.hide()
	phone_desktop.show()
	phone_home.hide()
	phone_work.hide()
	phone_session.hide()
	interaction_mode = "room"
	current_phone_target = ""


func _return_to_phone_home() -> void:
	if ai_busy:
		return
	_end_phone_session()
	_play_click()
	phone_session_input.release_focus()
	phone_session_input.text = ""
	if current_phone_target == "jayden":
		jayden_call_connected = false
		jayden_call_opening_index = -1
	_hide_jayden_call_decisions()
	current_phone_target = ""
	interaction_mode = "room"
	phone_selected_contact_id = ""
	phone_contacts_expanded = true
	phone_contact_action_panel.hide()
	_refresh_phone_contacts()
	phone_desktop.hide()
	phone_work.hide()
	phone_session.hide()
	_reveal_phone_contacts()


func _open_phone_contacts() -> void:
	if ai_busy:
		return
	_end_phone_session()
	_play_click()
	interaction_mode = "room"
	current_phone_target = ""
	phone_selected_contact_id = ""
	phone_contacts_expanded = false
	phone_contact_drawer.hide()
	phone_contact_action_panel.hide()
	_refresh_phone_contacts()
	phone_desktop.hide()
	phone_work.hide()
	phone_session.hide()
	_reveal_phone_contacts()


func _phone_back() -> void:
	if ai_busy:
		return
	if phone_contact_action_panel.visible:
		_close_phone_contact_action_panel()
	elif phone_session.visible:
		_return_to_phone_home()
	elif phone_work.visible:
		_play_click()
		phone_work.hide()
		phone_desktop.show()
	elif phone_home.visible:
		if phone_contacts_expanded:
			_play_click()
			_collapse_phone_contact_drawer()
		else:
			_play_click()
			phone_home.hide()
			phone_desktop.show()
	else:
		_close_phone()


func _phone_to_desktop() -> void:
	if ai_busy:
		return
	_end_phone_session()
	_play_click()
	phone_session_input.release_focus()
	phone_session_input.text = ""
	interaction_mode = "room"
	current_phone_target = ""
	phone_selected_contact_id = ""
	phone_contacts_expanded = false
	phone_contact_drawer.hide()
	phone_contact_action_panel.hide()
	phone_session.hide()
	phone_home.hide()
	phone_work.hide()
	phone_desktop.show()


func _refresh_phone_contacts() -> void:
	for contact_id in phone_contact_cards:
		var card := phone_contact_cards[contact_id] as Control
		if card == null:
			continue
		card.visible = contact_id != "jayden" or contact_unlocked


func _reveal_phone_contacts() -> void:
	phone_contact_action_panel.hide()
	phone_contact_drawer.visible = phone_contacts_expanded
	if phone_contacts_expanded:
		phone_contact_drawer.position = Vector2.ZERO
		phone_contact_drawer.modulate.a = 1.0
	phone_home.show()
	phone_home.modulate.a = 0.0
	var reveal := phone_home.create_tween()
	reveal.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	reveal.tween_property(phone_home, "modulate:a", 1.0, 0.16)


func _configure_phone_icon_motion(button: TextureButton) -> void:
	button.pivot_offset = button.size * 0.5
	button.mouse_entered.connect(_animate_phone_icon.bind(button, Vector2(1.09, 1.09), 0.12))
	button.mouse_exited.connect(_animate_phone_icon.bind(button, Vector2.ONE, 0.12))
	button.button_down.connect(_animate_phone_icon.bind(button, Vector2(0.90, 0.90), 0.07))
	button.button_up.connect(_animate_phone_icon.bind(button, Vector2.ONE, 0.10))


func _animate_phone_icon(button: TextureButton, target_scale: Vector2, duration: float) -> void:
	if not is_instance_valid(button):
		return
	var motion := button.create_tween()
	motion.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	motion.tween_property(button, "scale", target_scale, duration)


func _start_phone_contact(contact_id: String, mode: String) -> void:
	if ai_busy or deadline_forced or ending_shown or contact_id not in ["jiang", "li", "jayden"] or mode not in ["call", "sms"] or (contact_id == "jayden" and mode != "call"):
		return
	if contact_id == "jayden" and not contact_unlocked:
		_show_toast("需要先获取 JAYDEN 的工作号码")
		return
	_play_click()
	if contact_id == "jiang" and mode == "call":
		_start_jiang_busy_call()
		return
	if contact_id == "jayden" and mode == "call":
		_start_jayden_call_attempt()
		return
	jayden_call_opening_index = -1
	_hide_jayden_call_decisions()
	interaction_mode = mode
	current_phone_target = contact_id
	var display_name := _actor_display_name(contact_id)
	phone_session_name.text = display_name
	phone_session_name.add_theme_color_override(
		"font_color",
		SPEAKER_NAME_PALETTE.color_for(display_name)
	)
	phone_session_icon.text = "●"
	var is_jiang_offline := contact_id == "jiang" and mode == "sms"
	phone_session_icon.add_theme_color_override("font_color", Color("#9AA8AE") if is_jiang_offline else (Color("#D9537E") if mode == "call" else Color("#3D9BB9")))
	phone_session_state.text = "通话中 · 网络语音" if mode == "call" else ("离线" if is_jiang_offline else "在线")
	_layout_phone_session(mode)
	phone_session_hangup.disabled = false
	phone_session_input.show()
	phone_session_send.show()
	phone_session_input.placeholder_text = "输入通话内容……" if mode == "call" else "输入消息……"
	phone_session_input.text = ""
	var session_key := "%s:%s" % [mode, contact_id]
	phone_desktop.hide()
	phone_home.hide()
	phone_work.hide()
	phone_session.show()
	_load_transcript(session_key)
	phone_session.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(phone_session, "modulate:a", 1.0, 0.2)
	phone_session_input.grab_focus()


func _start_jayden_call_attempt() -> void:
	if ai_busy or deadline_forced or ending_shown or not contact_unlocked or jayden_call_connected or jayden_waiting_decision:
		return
	if jayden_call_blocked:
		_show_toast("JAYDEN 已屏蔽这个号码，无法再拨通")
		return
	_begin_action("dial", "jayden")
	interaction_mode = "call"
	current_phone_target = "jayden"
	phone_session_name.text = "JAYDEN"
	phone_session_name.add_theme_color_override("font_color", SPEAKER_NAME_PALETTE.color_for("JAYDEN"))
	phone_session_icon.text = "●"
	phone_session_icon.add_theme_color_override("font_color", Color("#D9537E"))
	_layout_phone_session("call")
	phone_session_input.hide()
	phone_session_send.hide()
	phone_session_hangup.show()
	phone_session_hangup.disabled = false
	jayden_call_connected = false
	jayden_call_opening_index = -1
	_hide_jayden_call_decisions()
	phone_desktop.hide()
	phone_home.hide()
	phone_work.hide()
	phone_session.show()
	jayden_call_attempts += 1
	action_count += 1
	_spend_seconds(60 if jayden_call_attempts <= 3 else 15)
	ai_service.record_external_event("你", "拨打 JAYDEN 第 %d 次" % jayden_call_attempts, "无人接听" if jayden_call_attempts <= 3 else "已等 15 秒，等待决定")
	if jayden_call_attempts <= 3:
		var missed_lines := [
			"铃声响到自动挂断，没有人接听。",
			"第二次拨号仍然无人接听。",
			"第三次拨号只剩下漫长的等待音。",
		]
		phone_session_state.text = "无人接听 · 60 秒"
		phone_session_transcript.text = "[color=#D7E8ED][i]%s[/i][/color]" % missed_lines[jayden_call_attempts - 1]
		return
	jayden_waiting_decision = true
	phone_session_state.text = "仍在呼叫 · 已等待 15 秒"
	phone_session_transcript.text = "[color=#D7E8ED][i]电话还在响。要继续等待，还是现在挂断？[/i][/color]"
	phone_session_hangup.hide()
	phone_session_wait.show()
	phone_session_give_up.show()


func _continue_waiting_for_jayden() -> void:
	if ai_busy or deadline_forced or ending_shown or current_phone_target != "jayden" or jayden_call_blocked:
		return
	_play_click()
	if jayden_call_connected:
		_advance_jayden_call_opening()
		return
	if not jayden_waiting_decision:
		return
	_begin_action("wait", "jayden")
	jayden_waiting_decision = false
	_spend_seconds(15)
	_hide_jayden_call_decisions()
	jayden_call_connected = true
	jayden_call_opening_index = 0
	phone_session_name.text = "？"
	phone_session_name.add_theme_color_override("font_color", Color("#D0E0E5"))
	phone_session_state.text = "继续等待 15 秒 · 通话接通"
	phone_session_input.hide()
	phone_session_send.hide()
	phone_session_hangup.hide()
	phone_session_input.text = ""
	phone_session_input.placeholder_text = "先自报家门，再说明来意……"
	var session_key := "call:jayden"
	ai_service.history.add_event("？", "喂，您好，请问有什么事？", ["jiang"], ai_service._jayden_history_channel(_task_state_for_ai()), ai_service._game_time(_task_state_for_ai()))
	_append_transcript(session_key, "？", "喂，您好，请问有什么事？", false, "")
	_load_transcript(session_key)
	phone_session_wait.text = "继续 ▸"
	phone_session_wait.position = Vector2(102, 350)
	phone_session_wait.show()


func _advance_jayden_call_opening() -> void:
	if jayden_call_opening_index < 0 or jayden_call_opening_index >= JAYDEN_CALL_OPENING_NARRATION.size():
		return
	var session_key := "call:jayden"
	_append_transcript(
		session_key,
		"旁白",
		JAYDEN_CALL_OPENING_NARRATION[jayden_call_opening_index],
		false,
		""
	)
	jayden_call_opening_index += 1
	_load_transcript(session_key)
	if jayden_call_opening_index < JAYDEN_CALL_OPENING_NARRATION.size():
		return
	jayden_call_opening_index = -1
	phone_session_wait.hide()
	phone_session_wait.text = "继续等待"
	phone_session_wait.position = Vector2(28, 350)
	phone_session_state.text = "通话中 · 网络语音"
	phone_session_input.show()
	phone_session_send.show()
	phone_session_hangup.show()
	phone_session_input.grab_focus()


func _give_up_jayden_call() -> void:
	if ai_busy or current_phone_target != "jayden" or not jayden_waiting_decision:
		return
	_play_click()
	_begin_action("hangup", "jayden")
	_end_phone_session()
	_return_to_phone_home()
	_show_toast("这次挂断后，JAYDEN 屏蔽了来电号码")


func _hide_jayden_call_decisions() -> void:
	if phone_session_wait != null:
		phone_session_wait.hide()
		phone_session_wait.text = "继续等待"
		phone_session_wait.position = Vector2(28, 350)
	if phone_session_give_up != null:
		phone_session_give_up.hide()


func _layout_phone_session(mode: String) -> void:
	if mode == "sms":
		phone_session_scroll.position = Vector2(22, 76)
		phone_session_scroll.size = Vector2(321, 280)
		phone_session_input.position = Vector2(22, 366)
		phone_session_input.size = Vector2(246, 60)
		phone_session_send.position = Vector2(276, 366)
		phone_session_send.custom_minimum_size = Vector2(67, 60)
		phone_session_send.size = Vector2(67, 60)
		phone_session_hangup.hide()
	else:
		phone_session_scroll.position = Vector2(22, 76)
		phone_session_scroll.size = Vector2(321, 154)
		phone_session_input.position = Vector2(22, 240)
		phone_session_input.size = Vector2(224, 76)
		phone_session_send.position = Vector2(252, 240)
		phone_session_send.custom_minimum_size = Vector2(91, 76)
		phone_session_send.size = Vector2(91, 76)
		phone_session_hangup.show()


func _start_jiang_busy_call() -> void:
	_begin_action("dial", "jiang")
	interaction_mode = "call"
	current_phone_target = "jiang"
	phone_session_name.text = "姜恩彩"
	phone_session_icon.text = "●"
	phone_session_icon.add_theme_color_override("font_color", Color("#D9537E"))
	phone_session_state.text = "等待接听……"
	_layout_phone_session("call")
	phone_session_transcript.text = ""
	phone_session_input.hide()
	phone_session_send.hide()
	phone_session_hangup.show()
	phone_session_hangup.disabled = true
	phone_home.hide()
	phone_work.hide()
	phone_session.show()
	phone_session.modulate.a = 0.0
	var enter := create_tween()
	enter.tween_property(phone_session, "modulate:a", 1.0, 0.2)
	ai_busy = true
	get_tree().create_timer(1.2).timeout.connect(_finish_jiang_busy_call)


func _finish_jiang_busy_call() -> void:
	if not is_instance_valid(phone_overlay) or current_phone_target != "jiang" or interaction_mode != "call":
		return
	_spend_seconds(60)
	ai_service.record_external_event("姜恩彩", "拨打工作电话", "等待六十秒仍无人接听。")
	_discover_clue("jae_unreachable")
	action_count += 1
	ai_busy = false
	phone_session_hangup.disabled = false
	phone_session_hangup.hide()
	phone_session_input.show()
	phone_session_send.show()
	phone_overlay.hide()
	phone_session.hide()
	phone_desktop.hide()
	phone_home.show()
	interaction_mode = "room"
	current_phone_target = ""
	world_narration_return_to_phone = false
	_try_show_next_clue_notice()


func _read_schedule_email() -> void:
	_open_mimeow_work()


func _open_notebook() -> void:
	unlocked_notes = GLOSSARY.get_seen()
	if ai_busy:
		return
	if unlocked_notes.is_empty():
		_show_toast("Phase02 词条笔记目前还没有收录内容")
		return
	_reset_task02_notebook_hover()
	_play_click()
	_suspend_story_ui_for_notebook()
	notebook_overlay.call("open_book")


func _close_notebook() -> void:
	if notebook_overlay == null or not notebook_overlay.visible:
		return
	_reset_task02_notebook_hover()
	_play_click()
	notebook_overlay.call("request_back")


func _on_shared_notebook_read() -> void:
	_set_notebook_unread(false)


func _on_shared_notebook_closed() -> void:
	_reset_task02_notebook_hover()
	_set_notebook_unread(false)
	_restore_story_ui_after_notebook()


func _suspend_story_ui_for_notebook() -> void:
	notebook_story_visibility.clear()
	if intro_overlay == null or not intro_overlay.visible:
		return
	for control in [
		story_narration_box, story_dialogue_box, story_choice_overlay, story_input_overlay,
		story_schedule_overlay, story_continue_hint, story_continue_button, story_phone_body,
		story_phone_choices, story_phone_continue_hint, story_reading_blur
	]:
		if control != null:
			notebook_story_visibility[control] = control.visible
			control.hide()


func _restore_story_ui_after_notebook() -> void:
	if notebook_story_visibility.is_empty() or intro_overlay == null or not intro_overlay.visible:
		notebook_story_visibility.clear()
		return
	var choice_was_visible := bool(notebook_story_visibility.get(story_choice_overlay, false))
	var input_was_visible := bool(notebook_story_visibility.get(story_input_overlay, false))
	var phone_choices_were_visible := bool(notebook_story_visibility.get(story_phone_choices, false))
	if choice_was_visible:
		story_choice_overlay.show()
	elif input_was_visible:
		story_input_overlay.show()
	elif phone_choices_were_visible:
		story_phone_body.show()
		story_phone_choices.show()
	elif current_story_mode == "incoming_phone":
		pass
	else:
		if story_body == story_phone_body and current_story_mode == "phone":
			story_phone_body.show()
		elif story_body == story_dialogue_body:
			story_dialogue_box.show()
			if current_story_mode == "phone" and bool(notebook_story_visibility.get(story_phone_body, false)):
				story_phone_body.show()
		else:
			story_narration_box.show()
		story_continue_button.visible = story_is_typing or story_is_waiting
		if story_is_waiting:
			if story_body == story_phone_body:
				story_phone_continue_hint.show()
			else:
				story_continue_hint.show()
		if current_story_mode == "phone" and story_body == story_narration_body:
			story_reading_blur.show()
	notebook_story_visibility.clear()


func _unlock_note(entry_id: String, announce := true) -> void:
	if not GLOSSARY.unlock(entry_id):
		return
	unlocked_notes = GLOSSARY.get_seen()
	_set_notebook_unread(true)
	if announce:
		var entry := GLOSSARY.get_entry(entry_id)
		_show_toast("笔记新增 · %s" % String(entry.get("tab", "")))
	_update_hud()


func _set_notebook_unread(value: bool) -> void:
	if not value:
		GLOSSARY.mark_read()
	if notebook_has_unread == value:
		for dot in notebook_notification_dots:
			if is_instance_valid(dot):
				dot.visible = value
		return
	notebook_has_unread = value
	for dot in notebook_notification_dots:
		if not is_instance_valid(dot):
			continue
		if not value:
			dot.hide()
			continue
		dot.show()
		dot.scale = Vector2(0.35, 0.35)
		dot.modulate.a = 0.0
		var pop := dot.create_tween().set_parallel(true)
		pop.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		pop.tween_property(dot, "scale", Vector2.ONE, 0.24)
		pop.set_trans(Tween.TRANS_CUBIC)
		pop.tween_property(dot, "modulate:a", 1.0, 0.14)


func _show_notice(title_text: String, body_text: String) -> void:
	var card := notice_overlay.get_child(1) as Panel
	(card.get_node("标题") as Label).text = title_text
	(card.get_node("正文") as RichTextLabel).text = body_text
	if notice_close_button != null:
		notice_close_button.text = "继续 ▸" if active_clue_notice == "jayden_record" else "知道了"
	notice_overlay.show()
	_animate_overlay_in(notice_overlay)


func _close_notice() -> void:
	_play_click()
	notice_overlay.hide()
	var closed_clue := active_clue_notice
	active_clue_notice = ""
	if notice_close_button != null:
		notice_close_button.text = "知道了"
	if closed_clue == "jayden_record" and not clues_found.has("jayden_number"):
		_discover_clue("jayden_number")
	else:
		call_deferred("_try_show_next_clue_notice")


func _discover_clue(clue_id: String, announce := true) -> void:
	if clues_found.has(clue_id) or CLUE_CATALOG.get_clue(clue_id).is_empty():
		return
	clues_found.append(clue_id)
	if clue_id in ["jayden_schedule", "studio_schedule"]:
		_add_fact("schedule_free")
		_unlock_note("eleven")
	_refresh_clue_board()
	_show_toast("线索与提示 %d/%d" % [clues_found.size(), CLUE_CATALOG.CLUES.size()])
	if announce:
		clue_notice_queue.append(clue_id)
		call_deferred("_try_show_next_clue_notice")
	if clue_id in ["jayden_schedule", "jae_schedule"]:
		_maybe_discover_schedule_followup()


func _maybe_discover_schedule_followup() -> void:
	if (
		clues_found.has("jayden_schedule")
		and clues_found.has("jae_schedule")
		and not clues_found.has("jayden_record")
	):
		_discover_clue("jayden_record")


func _try_show_next_clue_notice() -> void:
	if ai_busy or deadline_forced or ending_shown:
		return
	if notice_overlay == null or notice_overlay.visible or clue_notice_queue.is_empty():
		return
	# 底部对话还在翻页时先不抢镜，回到输入态后再展示。
	if interaction_overlay != null and interaction_overlay.visible and interaction_dialogue != null and interaction_dialogue.visible:
		return
	active_clue_notice = clue_notice_queue.pop_front()
	_show_notice("新的记录", CLUE_CATALOG.content(active_clue_notice))


func _maybe_fire_director_stall_hint() -> void:
	if director_talk_count != 5 or director_hint_checked:
		return
	director_hint_checked = true
	var agreed: bool = await ai_service.director_has_agreed(_task_state_for_ai())
	if agreed:
		if not facts.has("director_agreed"):
			facts.append("director_agreed")
	else:
		_discover_clue("director_stall")


func _member_display_text(value: String) -> String:
	if ai_service == null:
		return preload("res://scripts/ai/ai_display_text.gd").without_quotes(value)
	return ai_service.resolve_display_text(value, _task_state_for_ai())


func _show_world_narration(text_value: String, is_inner_thought := false) -> void:
	text_value = _member_display_text(text_value)
	var display_text := _bbcode_escape(_player_named_narration(_strip_outer_speech_quotes(text_value)))
	world_narration_body.text = "[i]%s[/i]" % display_text if is_inner_thought else display_text
	world_narration_body.visible_characters = -1
	world_narration_overlay.show()
	world_narration_overlay.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(world_narration_overlay, "modulate:a", 1.0, 0.22)


func _close_world_narration() -> void:
	if world_narration_overlay == null or not world_narration_overlay.visible:
		return
	world_narration_overlay.hide()
	if world_narration_return_to_phone:
		world_narration_return_to_phone = false
		_refresh_phone_contacts()
		phone_desktop.hide()
		phone_session.hide()
		phone_overlay.show()
		_reveal_phone_contacts()


func _open_solution_form(forced: bool) -> void:
	if not task_started or ai_busy or ending_shown:
		return
	if solution_overlay == null:
		return
	if forced:
		_end_phone_session(false)
		active_clue_notice = ""
		for overlay in [interaction_overlay, phone_overlay, notebook_overlay, notice_overlay, clue_overlay, world_narration_overlay, map_overlay]:
			if overlay != null:
				overlay.hide()
	_play_click()
	deadline_forced = deadline_forced or forced
	solution_close_button.visible = not deadline_forced
	if deadline_forced:
		_show_toast("17:00 · 必须立即提交方案")
	solution_overlay.show()
	_animate_overlay_in(solution_overlay)


func _close_solution() -> void:
	if deadline_forced:
		return
	_play_click()
	solution_overlay.hide()


func _submit_solution() -> void:
	if ai_busy:
		return
	if record_at_seven.selected == 0:
		_show_toast("先确认核心成员是否七点去录音")
		_shake(record_at_seven)
		return
	_play_click()
	var solution := {
		"record_at_seven": record_at_seven.selected == 1,
		"focus_plan": _field_value_or_empty(focus_plan_input),
		"director_plan": _field_value_or_empty(director_plan_input),
		"members_plan": _field_value_or_empty(members_plan_input),
		"other_plan": _field_value_or_empty(other_plan_input)
	}
	var state := _task_state_for_ai()
	state["submitted_in_time"] = remaining_seconds > 0.0
	state["elapsed_minutes"] = snappedf((TOTAL_TASK_SECONDS - remaining_seconds) / 60.0, 0.1)
	ai_busy = true
	solution_submit_button.disabled = true
	solution_overlay.hide()
	loading_overlay.show()
	_animate_overlay_in(loading_overlay)
	var ending: Dictionary = await ai_service.request_ending(solution, state)
	loading_overlay.hide()
	ai_busy = false
	if bool(ending.get("fallback_used", false)):
		solution_submit_button.disabled = false
		solution_overlay.show()
		_show_toast("结局生成失败，请重试；方案已保留。")
		return
	_show_ending(ending, solution, state)


func _show_ending(ending: Dictionary, solution: Dictionary, state: Dictionary) -> void:
	# 包括旧存档/本地结局：最后一道显示边界，落盘和屏幕使用同一份已校验文本。
	ending = ai_service.resolve_display_payload(ending, _task_state_for_ai())
	ending_shown = true
	var card := ending_overlay.get_child(1) as Panel
	(card.get_node("标题") as Label).text = String(ending.get("title", "这一晚结束了"))
	(card.get_node("评价") as Label).hide()
	(card.get_node("分数") as RichTextLabel).hide()
	(card.get_node("判定") as RichTextLabel).hide()
	var prose := card.get_node("尾声") as RichTextLabel
	prose.position = Vector2(34, 108)
	prose.size = Vector2(832, 306)
	prose.scroll_active = true
	prose.text = _bbcode_escape("\n\n".join(ending.get("ending", [])))
	var consequence_lines: Array[String] = []
	for item in ending.get("consequences", []):
		consequence_lines.append("· %s" % String(item))
	var consequences := card.get_node("后果") as RichTextLabel
	consequences.scroll_active = true
	consequences.text = _bbcode_escape("\n".join(consequence_lines))
	consequences.scroll_to_line(0)
	GameState.flags["phase_02_task_02_completed"] = true
	GameState.variables["phase_02_task_02_result"] = {
		"ending": ending.duplicate(true),
		"solution": solution.duplicate(true),
		"state": state.duplicate(true)
	}
	ending_overlay.show()
	ending_overlay.modulate.a = 0.0
	var ending_card := ending_overlay.get_child(1) as Panel
	ending_card.scale = Vector2.ONE * 0.94
	ending_card.pivot_offset = ending_card.size * 0.5
	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(ending_overlay, "modulate:a", 1.0, 0.55)
	tween.tween_property(ending_card, "scale", Vector2.ONE, 0.62)


func _replay_task() -> void:
	get_tree().reload_current_scene()


func _field_value_or_empty(input: TextEdit) -> String:
	var value := input.text.strip_edges().left(360)
	return "未填写" if value.is_empty() else value


func _task_state_for_ai() -> Dictionary:
	return {
		"focus_member": Global.get_character_name(focus_member_id),
		"focus_member_id": focus_member_id,
		"debut_members": members.duplicate(),
		"facts": facts.duplicate(),
		"fact_descriptions": _known_fact_descriptions(),
		"found_clues": clues_found.duplicate(),
		"clue_descriptions": _found_clue_descriptions(),
		"consulted": consulted.duplicate(),
		"contact_holder": contact_holder_id,
		"jayden_contact_unlocked": contact_unlocked,
		"jayden_call_attempts": jayden_call_attempts,
		"jayden_call_connected": jayden_call_connected,
		"jayden_call_blocked": jayden_call_blocked,
		"remaining_minutes": remaining_seconds / 60.0,
		"actions_taken": action_count,
		"current_location": LOCATION_LABELS.get(current_location, current_location),
		"present_npcs": _available_room_targets(),
		"member_profile_overrides": _member_profile_overrides()
	}


func _member_profile_overrides() -> Dictionary:
	var result := {}
	for member_id in members:
		if Global.debut_member_profiles.has(member_id):
			result[member_id] = String(Global.debut_member_profiles[member_id]).left(420)
	return result


func _known_fact_descriptions() -> Array[String]:
	var result: Array[String] = []
	for fact in facts:
		result.append(String(FACT_LABELS.get(fact, fact)))
	return result


func _found_clue_descriptions() -> Array[String]:
	var result: Array[String] = []
	for clue_id in clues_found:
		result.append(CLUE_CATALOG.content(clue_id))
	return result


func _spend_minutes(minutes: float) -> void:
	_spend_seconds(minutes * 60.0)


func _update_hud() -> void:
	if hud_clock == null:
		return
	var elapsed := int(TOTAL_TASK_SECONDS - remaining_seconds)
	var clock_minutes := 16 * 60 + 30 + elapsed / 60
	var clock_seconds := elapsed % 60
	hud_clock.text = "%02d:%02d" % [clock_minutes / 60, clock_minutes % 60]
	var left := maxi(int(ceil(remaining_seconds)), 0)
	hud_time_left.text = "%02d:%02d" % [left / 60, left % 60]
	hud_time_left.modulate = Color("#FF7FAE") if remaining_seconds <= 5.0 * 60.0 else Color.WHITE
	for dot in notebook_notification_dots:
		if is_instance_valid(dot):
			dot.visible = notebook_has_unread
	if phone_status != null:
		phone_status.text = hud_clock.text


func _show_toast(message: String) -> void:
	if toast_panel == null:
		return
	toast_label.text = message.left(46)
	toast_panel.show()
	toast_panel.modulate.a = 0.0
	toast_panel.position.y = 2.0
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.set_parallel(true)
	tween.tween_property(toast_panel, "modulate:a", 1.0, 0.25)
	tween.tween_property(toast_panel, "position:y", 12.0, 0.32)
	tween.set_parallel(false)
	tween.tween_interval(2.0)
	tween.tween_property(toast_panel, "modulate:a", 0.0, 0.28)
	tween.finished.connect(toast_panel.hide)


func _close_top_overlay() -> void:
	if ai_busy or ending_shown:
		return
	if notice_overlay != null and notice_overlay.visible:
		_close_notice()
	elif clue_overlay != null and clue_overlay.visible:
		_close_clue_overlay()
	elif world_narration_overlay != null and world_narration_overlay.visible:
		_close_world_narration()
	elif interaction_overlay != null and interaction_overlay.visible:
		_close_interaction()
	elif solution_overlay != null and solution_overlay.visible:
		_close_solution()
	elif phone_overlay != null and phone_overlay.visible:
		_phone_back()
	elif notebook_overlay != null and notebook_overlay.visible:
		_close_notebook()
	elif map_overlay != null and map_overlay.visible:
		_close_map()


func _new_overlay(node_name: String) -> Control:
	var overlay := Control.new()
	overlay.name = node_name
	_full_rect(overlay)
	overlay.z_index = 200
	overlay.hide()
	add_child(overlay)
	var dim := ColorRect.new()
	_full_rect(dim)
	dim.color = Color(0.035, 0.025, 0.05, 0.76)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(dim)
	return overlay


func _new_modal_card(parent: Control, rect: Rect2, color: Color) -> Panel:
	var card := Panel.new()
	card.position = rect.position
	card.size = rect.size
	card.add_theme_stylebox_override("panel", _panel_style(color, Color(0.88, 0.67, 0.82, 0.55), 20, 1))
	parent.add_child(card)
	return card


func _new_label(text_value: String, font_size: int, color: Color, alignment: HorizontalAlignment) -> Label:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = alignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label


func _new_rich_label(text_value: String, font_size: int, color: Color) -> RichTextLabel:
	var label := RichTextLabel.new()
	label.bbcode_enabled = true
	label.text = text_value
	label.scroll_active = false
	label.scroll_following = false
	label.fit_content = false
	label.clip_contents = true
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.language = "zh"
	label.add_theme_font_override("normal_font", FONT)
	label.add_theme_font_override("bold_font", FONT)
	label.add_theme_font_override("italics_font", FONT)
	label.add_theme_font_size_override("normal_font_size", font_size)
	label.add_theme_font_size_override("bold_font_size", font_size)
	label.add_theme_color_override("default_color", color)
	label.add_theme_constant_override("line_separation", 5)
	return label


func _new_feature_icon_button(texture: Texture2D, button_size: Vector2, _tooltip: String, accent: Color) -> Button:
	var button := Button.new()
	button.custom_minimum_size = button_size
	button.size = button_size
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var normal_fill := Color(0.98, 0.97, 1.0, 0.14)
	var hover_fill := Color(1.0, 0.99, 1.0, 0.24)
	var pressed_fill := Color(accent.r, accent.g, accent.b, 0.24)
	button.add_theme_stylebox_override("normal", _panel_style(normal_fill, Color(accent.r, accent.g, accent.b, 0.42), 12, 1))
	button.add_theme_stylebox_override("hover", _panel_style(hover_fill, Color(accent.r, accent.g, accent.b, 0.82), 12, 2))
	button.add_theme_stylebox_override("pressed", _panel_style(pressed_fill, Color(accent.r, accent.g, accent.b, 0.92), 12, 2))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var icon := TextureRect.new()
	icon.name = "图标"
	icon.position = Vector2(6, 5)
	icon.size = button_size - Vector2(12, 10)
	icon.texture = texture
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(icon)
	return button


func _add_notebook_notification_dot(button: BaseButton) -> void:
	var dot := TextureRect.new()
	dot.name = "新词条提示点"
	dot.position = Vector2(64, -5)
	dot.size = Vector2(37, 28)
	dot.pivot_offset = dot.size * 0.5
	dot.z_index = 12
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dot_atlas := AtlasTexture.new()
	dot_atlas.atlas = HUD_NOTICE_TEXTURE
	dot_atlas.region = Rect2(909, 4, 37, 28)
	dot.texture = dot_atlas
	dot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dot.visible = notebook_has_unread
	button.add_child(dot)
	notebook_notification_dots.append(dot)


func _new_button(text_value: String, minimum_size: Vector2, color: Color) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = minimum_size
	button.size = minimum_size
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font", FONT)
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color("#FFF9FD"))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.48))
	button.add_theme_stylebox_override("normal", _panel_style(color, color.lightened(0.14), 10, 1))
	button.add_theme_stylebox_override("hover", _panel_style(color.lightened(0.12), Color(1, 1, 1, 0.46), 10, 1))
	button.add_theme_stylebox_override("pressed", _panel_style(color.darkened(0.14), color.darkened(0.08), 10, 1))
	button.add_theme_stylebox_override("disabled", _panel_style(Color(0.45, 0.42, 0.47, 0.62), Color(0.55, 0.52, 0.57, 0.45), 10, 1))
	return button


func _new_hud_board_button(text_value: String, variant: String) -> Button:
	var is_action := variant == "action"
	var base_color := Color("#8175A9") if is_action else Color("#FFF8DF")
	var border_color := Color("#E7B1CE") if is_action else Color("#81C6CE")
	var text_color := Color("#FFFBEA") if is_action else Color("#5F557B")
	var button := _new_button(text_value, Vector2(174, 32), base_color)
	button.focus_mode = Control.FOCUS_NONE
	button.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	button.add_theme_font_size_override("font_size", 13)
	button.add_theme_color_override("font_color", text_color)
	button.add_theme_color_override("font_hover_color", Color.WHITE if is_action else Color("#8F396F"))
	button.add_theme_color_override("font_pressed_color", Color("#FFFBEA"))
	var normal_style := _panel_style(base_color, border_color, 5, 2)
	normal_style.content_margin_left = 48
	normal_style.content_margin_right = 13
	normal_style.shadow_color = Color(0.12, 0.08, 0.20, 0.30)
	normal_style.shadow_size = 3
	normal_style.shadow_offset = Vector2(2, 3)
	var hover_style := _panel_style(Color("#D889B3") if is_action else Color("#E8F5F2"), Color("#FFF4C9") if is_action else Color("#D889B3"), 5, 2)
	hover_style.content_margin_left = 48
	hover_style.content_margin_right = 13
	var pressed_style := _panel_style(Color("#61577D"), Color("#81C6CE"), 5, 2)
	pressed_style.content_margin_left = 48
	pressed_style.content_margin_right = 13
	button.add_theme_stylebox_override("normal", normal_style)
	button.add_theme_stylebox_override("hover", hover_style)
	button.add_theme_stylebox_override("pressed", pressed_style)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	var badge := Panel.new()
	badge.name = "功能章"
	badge.position = Vector2(7, 5)
	badge.size = Vector2(34, 22)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_theme_stylebox_override(
		"panel",
		_panel_style(
			Color("#FFF4C9") if is_action else Color("#D889B3"),
			Color("#81C6CE") if is_action else Color("#8175A9"),
			3,
			1
		)
	)
	button.add_child(badge)
	var badge_label := _new_label("GO" if is_action else "LOG", 9, Color("#5F557B") if is_action else Color("#FFFBEA"), HORIZONTAL_ALIGNMENT_CENTER)
	badge_label.name = "功能代号"
	badge_label.position = Vector2(2, 1)
	badge_label.size = Vector2(30, 20)
	badge_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(badge_label)
	return button


func _new_interaction_target_button(text_value: String) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = Vector2(110, 32)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font", FONT)
	button.add_theme_font_size_override("font_size", 13)
	button.add_theme_color_override("font_color", Color("#584567"))
	button.add_theme_color_override("font_hover_color", Color("#8D3D75"))
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _panel_style(Color("#FFF9EF"), Color("#78ADE4"), 4, 1))
	button.add_theme_stylebox_override("hover", _panel_style(Color("#FDE5F1"), Color("#E36FAA"), 4, 2))
	button.add_theme_stylebox_override("pressed", _panel_style(Color("#D96BA7"), Color("#8E4E99"), 4, 2))
	button.add_theme_stylebox_override("hover_pressed", _panel_style(Color("#E07BB3"), Color("#79AFE6"), 4, 2))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return button


func _panel_style(background: Color, border: Color, radius: int, border_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.border_width_left = border_width
	style.border_width_top = border_width
	style.border_width_right = border_width
	style.border_width_bottom = border_width
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.shadow_color = Color(0.04, 0.025, 0.06, 0.22)
	style.shadow_size = 8 if radius >= 12 else 2
	return style


func _outline_style(color: Color, radius: int, width: int) -> StyleBoxFlat:
	var style := _panel_style(Color(0, 0, 0, 0), color, radius, width)
	style.shadow_size = 0
	return style


func _full_rect(control: Control) -> void:
	control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	control.grow_horizontal = Control.GROW_DIRECTION_BOTH
	control.grow_vertical = Control.GROW_DIRECTION_BOTH


func _set_control_tree_mouse_filter(node: Node, filter: Control.MouseFilter) -> void:
	if node is Control:
		(node as Control).mouse_filter = filter
	for child in node.get_children():
		_set_control_tree_mouse_filter(child, filter)


func _animate_overlay_in(overlay: Control) -> void:
	overlay.modulate.a = 0.0
	var focus_node: Control = null
	if overlay.get_child_count() > 1 and overlay.get_child(1) is Control:
		focus_node = overlay.get_child(1) as Control
		focus_node.scale = Vector2.ONE * 0.965
		focus_node.pivot_offset = focus_node.size * 0.5
	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(overlay, "modulate:a", 1.0, 0.28)
	if focus_node != null:
		tween.tween_property(focus_node, "scale", Vector2.ONE, 0.36)


func _shake(control: Control) -> void:
	var start_x := control.position.x
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(control, "position:x", start_x - 7.0, 0.05)
	tween.tween_property(control, "position:x", start_x + 6.0, 0.06)
	tween.tween_property(control, "position:x", start_x, 0.08)


func _play_click() -> void:
	if ui_sfx != null:
		ui_sfx.play()


func _contains_any(text: String, values: Array) -> bool:
	var normalized := text.to_lower()
	for value in values:
		if normalized.contains(String(value).to_lower()):
			return true
	return false


func _actor_display_name(actor_id: String) -> String:
	match actor_id:
		"director": return "舞蹈总监·郑多温"
		"li": return "李智妍"
		"jiang": return "姜恩彩"
		"jayden": return "JAYDEN"
		_: return Global.get_character_name(actor_id)


func _actor_id_from_name(actor_name: String) -> String:
	if actor_name.contains("郑多温") or actor_name.contains("总监"):
		return "director"
	for member_id in members:
		if actor_name.contains(Global.get_character_name(member_id)):
			return member_id
	return ""


func _player_display_name() -> String:
	return Global.get_player_name()


func _player_named_narration(value: String) -> String:
	# 模型提示词仍可使用“玩家”作为角色职责名；真正呈现时换成面试阶段姓名。
	return value.replace("玩家", _player_display_name())


func _current_task_clock_text() -> String:
	var elapsed := maxi(int(TOTAL_TASK_SECONDS - remaining_seconds), 0)
	var clock_minutes := 16 * 60 + 30 + elapsed / 60
	return "%02d:%02d" % [clock_minutes / 60, clock_minutes % 60]


func _style_vertical_scrollbar(scrollbar: VScrollBar, accent: Color) -> void:
	if scrollbar == null:
		return
	scrollbar.custom_minimum_size.x = 10
	scrollbar.add_theme_stylebox_override("scroll", _panel_style(Color(0.24, 0.18, 0.26, 0.10), Color.TRANSPARENT, 5, 0))
	scrollbar.add_theme_stylebox_override("scroll_focus", _panel_style(Color(0.24, 0.18, 0.26, 0.14), Color.TRANSPARENT, 5, 0))
	scrollbar.add_theme_stylebox_override("grabber", _panel_style(Color(accent.r, accent.g, accent.b, 0.62), Color.TRANSPARENT, 5, 0))
	scrollbar.add_theme_stylebox_override("grabber_highlight", _panel_style(accent.lightened(0.12), Color.TRANSPARENT, 5, 0))
	scrollbar.add_theme_stylebox_override("grabber_pressed", _panel_style(accent.darkened(0.10), Color.TRANSPARENT, 5, 0))


func _bbcode_escape(value: String) -> String:
	return value.replace("[", "[lb]")


func _speech_seconds(text_value: String) -> int:
	return 0 if text_value.strip_edges().is_empty() else maxi(1, int(ceil(text_value.length() / 30.0))) * 10


func _spend_seconds(seconds: float) -> void:
	remaining_seconds = maxf(remaining_seconds - maxf(seconds, 0), 0)
	_update_hud()
	call_deferred("_enforce_deadline")


func _enforce_deadline() -> void:
	if task_started and remaining_seconds <= 0 and not ai_busy and not ending_shown and not deadline_forced:
		_open_solution_form(true)


func _end_phone_session(block_waiting := true) -> void:
	if current_phone_target != "jayden":
		return
	if jayden_waiting_decision and block_waiting:
		jayden_call_blocked = true
		ai_service.record_external_event("你", "第四次拨号等待时挂断", "号码被永久拉黑")
	jayden_waiting_decision = false
	jayden_call_connected = false
	jayden_call_opening_index = -1
	_hide_jayden_call_decisions()


func _begin_action(_kind: String, _value: String) -> void:
	# RPG 子场景负责可回滚快照；前置剧情不提供撤销入口。
	pass

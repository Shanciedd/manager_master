extends Control

const NPC_PERSONALITIES = preload("res://scripts/data/npc_personalities.gd")
const SPEAKER_NAME_PALETTE := preload("res://scripts/ui/speaker_name_palette.gd")
const OPENING_BACKGROUND = preload("res://Asset/UI/开始-背景.png")
const OPENING_MIDGROUND = preload("res://Asset/UI/开始-中景.svg")
const OPENING_FOREGROUND = preload("res://Asset/UI/开始-前景.svg")
const OPENING_BACKGROUND_NAME := "opening_parallax"
const OPENING_MIDGROUND_SPEED := 8.0
const OPENING_FOREGROUND_SPEED := 16.0
const IMMERSIVE_TEXT_POSITION := Vector2(176, 228)
const IMMERSIVE_TEXT_SIZE := Vector2(800, 192)

@export_group("New Background Framing")
@export_range(0.5, 2.0, 0.01) var office_out_zoom := 1.0
@export var office_out_offset := Vector2.ZERO
@export_range(0.5, 2.0, 0.01) var office_zoom := 1.0
@export var office_offset := Vector2.ZERO
@export_range(0.5, 2.0, 0.01) var office_2_zoom := 1.0
@export var office_2_offset := Vector2.ZERO
@export_range(0.5, 2.0, 0.01) var office_3_zoom := 1.0
@export var office_3_offset := Vector2.ZERO

@export_group("Phase 2 Transition")
## SceneManager 的播放倍率；数值越小，淡入淡出越慢。
@export_range(0.1, 2.0, 0.01) var phase_2_transition_speed := 0.38
## 画面完全变黑后停留的秒数。
@export_range(0.0, 3.0, 0.05) var phase_2_black_hold := 0.45
@export var phase_2_transition_color := Color("#21182B")

# ============ 背景相关变量 ============
@onready var background_layer = $BackgroundLayer
@onready var background_sprite = $BackgroundLayer/BackgroundSprite
@onready var camera = $Camera2D
@onready var legacy_character_image: TextureRect = $UI/Character
@onready var speaker_state_root: Control = $UI/SpeakerStateLayouts
@onready var speaker_state_nodes: Dictionary = {
	"A": $UI/SpeakerStateLayouts/A_韩叙言,
	"B": $UI/SpeakerStateLayouts/B_林夏雨,
	"C": $UI/SpeakerStateLayouts/C_崔昰昀,
	"D": $UI/SpeakerStateLayouts/D_达米,
	"E": $UI/SpeakerStateLayouts/E_宋银雨,
}
var character_image: TextureRect
@onready var character_jiang = $"UI/姜恩彩"

@export var background_images: Array[Texture2D] = [
	preload("res://Asset/background/intro_list/indor_1.png"),
	preload("res://Asset/background/intro_list/indor_2.png"),
	preload("res://Asset/background/intro_list/indor_3.png"),
	preload("res://Asset/background/intro_list/exterior.png"),
	preload("res://Asset/background/intro_list/office_out.png"),
	preload("res://Asset/background/intro_list/office.jpeg"),
	preload("res://Asset/background/intro_list/office_2.jpeg"),
	preload("res://Asset/background/intro_list/office_3.jpeg"),
	preload("res://Asset/background/intro_list/离别宿舍楼下.jpeg"),
	preload("res://Asset/background/intro_list/后台.png"),
	preload("res://Asset/background/intro_list/晚宴现场.png"),
]
var character_images: Array[Texture2D] = [
	preload("res://Asset/character/speaker state/A-s.png"),
	preload("res://Asset/character/speaker state/B-s.png"),
	preload("res://Asset/character/speaker state/C-s.png"),
	preload("res://Asset/character/speaker state/D-s.png"),
	preload("res://Asset/character/speaker state/E-s.png"),
	preload("res://Asset/character/老经纪人半身绘1.png"),
]

var current_bg_index: int = 0
var is_transitioning: bool = false
var transition_duration: float = 1.8
var character_transition_duration: float = 0.34
var dialogue_reveal_duration: float = 0.18
var camera_move_duration: float = 2.0
var camera_offset: float = 500  # 向上移动的距离
var orig_camera_position
var choice_who:String = ""
var current_background_name := OPENING_BACKGROUND_NAME
var opening_background: Node2D
var opening_base: Sprite2D
var opening_midgrounds: Array[Sprite2D] = []
var opening_foregrounds: Array[Sprite2D] = []
var opening_midground_width := 1.0
var opening_foreground_width := 1.0
var immersive_narration_active := false
var immersive_text_tween: Tween
var normal_text_position := Vector2.ZERO
var normal_text_size := Vector2.ZERO

var camera_is_recover = false

# ============ 打字音效变量 ============
#@onready var type_sound_player = $Audio/TypeSoundPlayer
#@export var type_sound: AudioStream = preload("res://Asset/audio/typing.mp3")
#var type_sound_volume: float = -12.0
#var type_sound_pitch_variation: float = 0.2
#var type_sound_enabled: bool = true
## 音效播放控制
#var type_sound_max_duration: float = 0.05  # 每个音效最多播放50毫秒
#var sound_play_timer: float = 0

# ============ 对话相关变量 ============
@onready var dialogue_box = $UI/DialogueBox
@onready var name_label = $UI/DialogueBox/NameLabel
@onready var dialogue_text_label: RichTextLabel = $UI/DialogueBox/TextLabel
@onready var narration_text_label: RichTextLabel = $UI/DialogueBox/NarrationTextLabel
var text_label: RichTextLabel
@onready var continue_indicator = $UI/DialogueBox/ContinueIndicator
@onready var narration_background = $UI/DialogueBox/NarrationBackground
@onready var dialogue_background = $UI/DialogueBox/DialogueBackground
@onready var original_dialogue_z: int = dialogue_box.z_index
@onready var story_choice_overlay: Control = $UI/StoryChoice
@onready var story_choice_prompt: Label = $"UI/StoryChoice/选项卡/提示文案"
@onready var story_choice_a: Button = $"UI/StoryChoice/选项卡/双选项布局/选项01"
@onready var story_choice_b: Button = $"UI/StoryChoice/选项卡/双选项布局/选项02"

# 对话数据
var is_continue_dialogue:bool = true
var dialogues: Array = []
var current_dialogue_index: int = 0
var is_dialogue_active: bool = false
var is_typing: bool = false
var typing_ticket: int = 0
var type_speed: float = 0.03  # 打字速度（秒/字符）
#var selected_checkboxes: Array = []  # 存储已选中的复选框
#var max_selections: int = 3  # 最多选择3个

# ============ 输入相关 ============
@onready var dialogue_input_panel = $UI/InputPanel
@onready var dialogue_input = $UI/InputPanel/Input

#var player_name: String = "主角"
#var waiting_for_name: bool = false

#========ai对话相关变量=========
@export var ai_interact_scene:PackedScene
const FAREWELL_INTERACT_SCENE := preload("res://scenes/UI/farewell_interact.tscn")
var ai_interact
var farewell_interact
var interaction_line_text := ""
var interaction_ticket := 0
var story_presenting := false
var interaction_presenting := false
var current_interaction_portrait_code := ""
var preference_resolution_running := false
var story_choice_resolving := false
# ============ 初始化 ============
func _ready():
	preload("res://scripts/ui/story_frame.gd").pair(
		narration_background, narration_text_label, dialogue_background, dialogue_text_label, name_label, continue_indicator,
		self, next_dialogue
	)
	MusicManager.change_music("daytime",4)
	character_image = legacy_character_image
	text_label = dialogue_text_label
	orig_camera_position = camera.position
	# 普通剧情 UI 的位置和尺寸以 .tscn 中手动摆放的值为准。
	normal_text_position = narration_text_label.position
	normal_text_size = narration_text_label.size
	speaker_state_root.show()
	_hide_all_speaker_states()
	_setup_opening_background()
	preload("res://scripts/ui/location_light.gd").dress(opening_base,.63)
	preload("res://scripts/ui/location_light.gd").dress(background_sprite,.5)
	_setup_background()
	_load_story_dialogues()
	# 初始隐藏输入面板
	dialogue_input_panel.visible = false  
	character_jiang.visible = false
	_setup_dialogue_ui()
	# 连接窗口大小改变信号
	get_viewport().size_changed.connect(_fit_background_to_screen)
	SignalBus.ai_interact_finish.connect(_finish_ai_interact)
	story_choice_a.pressed.connect(_on_story_choice_selected.bind("a"))
	story_choice_b.pressed.connect(_on_story_choice_selected.bind("b"))
	## 连接所有复选框的信号
	#checkbox[0].toggled.connect(_on_checkbox_toggled.bind(checkbox[0]))
	#checkbox[1].toggled.connect(_on_checkbox_toggled.bind(checkbox[1]))
	#checkbox[2].toggled.connect(_on_checkbox_toggled.bind(checkbox[2]))
	#checkbox[3].toggled.connect(_on_checkbox_toggled.bind(checkbox[3]))
	#checkbox[4].toggled.connect(_on_checkbox_toggled.bind(checkbox[4]))


func _process(delta: float) -> void:
	if opening_background.visible:
		_scroll_opening_layers(delta)


#func _on_checkbox_toggled(enabled: bool, checkbox: CheckBox):
	#if enabled:
		#selected_checkboxes.append(checkbox)
		#
		#if selected_checkboxes.size() > max_selections:
			#var oldest = selected_checkboxes[0]
			#selected_checkboxes.erase(oldest)
			#oldest.set_pressed_no_signal(false)
			#print("取消最早选择的: ", oldest.text)
	#else:
		#selected_checkboxes.erase(checkbox)


func _finish_ai_interact():
	# 只保存玩家自己的话供后台判断偏好，不把私下八卦告诉成员。
	var player_words: Array[String] = []
	for message in ai_interact.conversation_history:
		if message.get("role", "") == "user":
			player_words.append(String(message.get("content", "")))
	var player_opinions: Dictionary = ai_interact.player_opinion_memory.duplicate(true)
	var overall_attitude: String = ai_interact.overall_attitude_memory
	var preferred_members: Array[String] = ai_interact.preferred_debut_members.duplicate()
	var excluded_members: Array[String] = ai_interact.excluded_debut_members.duplicate()
	var flexible_slot: bool = ai_interact.flexible_remaining_slot
	Global.set_meta("intro_gossip_player_words", player_words)
	Global.set_meta("intro_gossip_player_opinions", player_opinions)
	Global.set_meta("intro_gossip_overall_attitude", overall_attitude)
	Global.set_meta("intro_gossip_preferred_members", preferred_members)
	Global.set_meta("intro_gossip_excluded_members", excluded_members)
	Global.set_meta("intro_gossip_flexible_slot", flexible_slot)
	ai_interact.queue_free()
	# 在离开聊天界面时立即根据玩家对五名男爱豆的实际表达确定三人名单。
	_resolve_debut_preferences(player_words, player_opinions, overall_attitude, preferred_members, excluded_members, flexible_slot)
	dialogue_box.modulate.a = 0.0
	# 进入下一句对话
	next_dialogue()


func _resolve_debut_preferences(
	player_words: Array,
	player_opinions: Dictionary,
	overall_attitude: String,
	preferred_members: Array = [],
	excluded_members: Array = [],
	flexible_slot: bool = false
) -> void:
	preference_resolution_running = true
	var farewell = _get_farewell_interact()
	await farewell.service.ensure_debut_members(
		player_words, player_opinions, overall_attitude,
		preferred_members, excluded_members, flexible_slot)
	preference_resolution_running = false

func _show_input_for_dialogue(dialogue: Dictionary):
	# 显示输入面板
	text_label.visible = false
	dialogue_input_panel.visible = true 
	# 自动聚焦到输入框
	dialogue_input.grab_focus()
	#waiting_for_name = true

func _on_input_text_submitted(new_text: String) -> void:
	dialogue_input_panel.visible = false
	text_label.visible = true
	dialogue_input.text = ""
	# 进入下一句对话
	next_dialogue()
	
# 播放打字音效
#func _play_type_sound():
	#if not type_sound_enabled:
		#return
	#
	## 随机调整音调，让声音更自然
	#type_sound_player.pitch_scale = 1.0 + randf_range(-type_sound_pitch_variation, type_sound_pitch_variation)
	#
	## 随机调整音量，模拟自然变化
	#type_sound_player.volume_db = type_sound_volume + randf_range(-2.0, 1.0)
	#
	## 播放音效
	#type_sound_player.play()
#
## 开关打字音效
#func toggle_type_sound():
	#type_sound_enabled = not type_sound_enabled
	#print("打字音效已", "开启" if type_sound_enabled else "关闭")

# ============ 背景系统 ============
func _setup_background():
	background_sprite.hide()
	background_sprite.modulate.a = 0.0
	opening_background.show()
	opening_background.modulate.a = 1.0
	dialogue_box.modulate.a = 1.0
	_fit_background_to_screen()


func _setup_opening_background() -> void:
	opening_background = Node2D.new()
	opening_background.name = &"OpeningParallax"
	background_layer.add_child(opening_background)
	background_layer.move_child(opening_background, 0)

	opening_base = _make_opening_sprite(OPENING_BACKGROUND, true)
	opening_background.add_child(opening_base)
	for texture in [OPENING_MIDGROUND, OPENING_MIDGROUND]:
		var sprite := _make_opening_sprite(texture, false)
		opening_background.add_child(sprite)
		opening_midgrounds.append(sprite)
	for texture in [OPENING_FOREGROUND, OPENING_FOREGROUND]:
		var sprite := _make_opening_sprite(texture, false)
		opening_background.add_child(sprite)
		opening_foregrounds.append(sprite)


func _make_opening_sprite(texture: Texture2D, centered: bool) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.centered = centered
	return sprite

func _fit_background_to_screen():
	var viewport_size = get_viewport().get_visible_rect().size
	_layout_opening_background(viewport_size)
	if background_sprite.texture == null:
		return
	var bg_texture_size = background_sprite.texture.get_size()

	# 新换的办公室图与活动现场图统一按完整画面等比覆盖。
	# 办公室图的二次构图可直接在 Intro_List Inspector 的 New Background Framing 调整。
	if current_bg_index in [4, 5, 6, 7, 9, 10]:
		var cover_scale: float = maxf(
			viewport_size.x / bg_texture_size.x,
			viewport_size.y / bg_texture_size.y
		)
		var framing := _background_framing(current_bg_index)
		background_sprite.scale = Vector2.ONE * cover_scale * float(framing["zoom"])
		background_sprite.position = viewport_size / 2.0 + Vector2(framing["offset"])
		return
	background_sprite.scale = Vector2.ONE
	
	 
	
	
	if bg_texture_size.y / viewport_size.y > 1:
		background_sprite.position.y = 100
	else:
		# 计算缩放比例，使背景覆盖整个屏幕
		#var scale_x = viewport_size.x / bg_texture_size.x
		#var scale_y = viewport_size.y / bg_texture_size.y
		#var scale = max(scale_x, scale_y)
		#background_sprite.scale = Vector2(scale, scale)
		background_sprite.position.y = viewport_size.y / 2
		
	background_sprite.position.x = viewport_size.x / 2


func _background_framing(index: int) -> Dictionary:
	match index:
		4:
			return {"zoom": office_out_zoom, "offset": office_out_offset}
		5:
			return {"zoom": office_zoom, "offset": office_offset}
		6:
			return {"zoom": office_2_zoom, "offset": office_2_offset}
		7:
			return {"zoom": office_3_zoom, "offset": office_3_offset}
		_:
			return {"zoom": 1.0, "offset": Vector2.ZERO}


func _layout_opening_background(viewport_size: Vector2) -> void:
	if not is_instance_valid(opening_base):
		return
	var base_size := OPENING_BACKGROUND.get_size()
	var scale_factor: float = maxf(viewport_size.x / base_size.x, viewport_size.y / base_size.y)
	opening_base.scale = Vector2.ONE * scale_factor
	opening_base.position = viewport_size / 2.0

	opening_midground_width = OPENING_MIDGROUND.get_width() * scale_factor
	var midground_height := OPENING_MIDGROUND.get_height() * scale_factor
	var midground_start_x := (viewport_size.x - opening_midground_width) / 2.0
	for index in opening_midgrounds.size():
		opening_midgrounds[index].scale = Vector2.ONE * scale_factor
		opening_midgrounds[index].position = Vector2(
			midground_start_x + opening_midground_width * index,
			(viewport_size.y - midground_height) / 2.0
		)

	opening_foreground_width = OPENING_FOREGROUND.get_width() * scale_factor
	var foreground_height := OPENING_FOREGROUND.get_height() * scale_factor
	var foreground_start_x := (viewport_size.x - opening_foreground_width) / 2.0
	for index in opening_foregrounds.size():
		opening_foregrounds[index].scale = Vector2.ONE * scale_factor
		opening_foregrounds[index].position = Vector2(
			foreground_start_x + opening_foreground_width * index,
			(viewport_size.y - foreground_height) / 2.0
		)


func _scroll_opening_layers(delta: float) -> void:
	_scroll_opening_pair(opening_midgrounds, opening_midground_width, OPENING_MIDGROUND_SPEED * delta)
	_scroll_opening_pair(opening_foregrounds, opening_foreground_width, OPENING_FOREGROUND_SPEED * delta)


func _scroll_opening_pair(sprites: Array[Sprite2D], layer_width: float, movement: float) -> void:
	if sprites.size() != 2:
		return
	for sprite in sprites:
		sprite.position.x -= movement
	if sprites[0].position.x + layer_width <= 0.0:
		sprites[0].position.x = sprites[1].position.x + layer_width
	if sprites[1].position.x + layer_width <= 0.0:
		sprites[1].position.x = sprites[0].position.x + layer_width

# 切换背景函数
func change_background(bg_index: int, duration: float = -1, incoming_is_narration: bool = true, incoming_immersive: bool = false, incoming_speaker: String = "旁白", incoming_character: String = ""):
	if bg_index < 0 or bg_index >= background_images.size():
		print("背景索引无效: ", bg_index)
		return
	
	if duration > 0:
		transition_duration = duration
	
	if is_transitioning:
		await finish_current_transition()
	
	is_transitioning = true
	
	# 淡出当前背景
	var fade_out = create_tween().set_parallel(true)
	var outgoing: CanvasItem = opening_background if current_background_name == OPENING_BACKGROUND_NAME else background_sprite
	fade_out.tween_property(outgoing, "modulate:a", 0.0, transition_duration / 2)
	if dialogue_box.visible:
		fade_out.tween_property(dialogue_box, "modulate:a", 0.0, transition_duration / 2)
	if character_image.visible:
		fade_out.tween_property(character_image, "modulate:a", 0.0, transition_duration / 2)
	if character_jiang.visible:
		fade_out.tween_property(character_jiang, "modulate:a", 0.0, transition_duration / 2)
	await fade_out.finished
	opening_background.hide()
	
	if camera_is_recover:
		camera.position = orig_camera_position
		camera.force_update_scroll()
		camera_is_recover = false
	
	# 切换背景图片
	current_bg_index = bg_index
	background_sprite.texture = background_images[bg_index]
	background_sprite.show()
	background_sprite.modulate.a = 0.0
	_set_dialogue_chrome(incoming_is_narration, incoming_immersive, incoming_speaker)
	_prepare_character_for_scene_transition(incoming_character)
	_fit_background_to_screen()
	
	# 淡入新背景
	var fade_in = create_tween().set_parallel(true)
	fade_in.tween_property(background_sprite, "modulate:a", 1.0, transition_duration / 2)
	if dialogue_box.visible:
		fade_in.tween_property(dialogue_box, "modulate:a", 1.0, transition_duration / 2)
	if character_image.visible:
		fade_in.tween_property(character_image, "modulate:a", 1.0, transition_duration / 2)
	if character_jiang.visible:
		fade_in.tween_property(character_jiang, "modulate:a", 1.0, transition_duration / 2)
	await fade_in.finished
	
	is_transitioning = false

func finish_current_transition():
	await get_tree().create_timer(transition_duration).timeout

# 通过名称切换背景
func change_background_by_name(bg_name: String, incoming_is_narration: bool = true, incoming_immersive: bool = false, incoming_speaker: String = "旁白", incoming_character: String = ""):
	if bg_name == current_background_name:
		return
	var bg_map = {
		"indor_1": 0,
		"indor_2": 1,
		"indor_3": 2,
		"exterior": 3,
		"office_out": 4,
		"office": 5,
		"office_2":6,
		"office_3":7,
		"dorm":8,
		"backstage":9,
		"banquet":10,
	}
	
	if bg_name == OPENING_BACKGROUND_NAME:
		await _change_to_opening_background(incoming_is_narration, incoming_immersive, incoming_speaker, incoming_character)
	elif bg_map.has(bg_name):
		await change_background(bg_map[bg_name], -1, incoming_is_narration, incoming_immersive, incoming_speaker, incoming_character)
		current_background_name = bg_name
	else:
		print("找不到背景: ", bg_name)


func _change_to_opening_background(incoming_is_narration: bool = true, incoming_immersive: bool = false, incoming_speaker: String = "旁白", incoming_character: String = "") -> void:
	if current_background_name == OPENING_BACKGROUND_NAME:
		return
	if is_transitioning:
		await finish_current_transition()
	is_transitioning = true
	var fade_out := create_tween().set_parallel(true)
	fade_out.tween_property(background_sprite, "modulate:a", 0.0, transition_duration / 2.0)
	if dialogue_box.visible:
		fade_out.tween_property(dialogue_box, "modulate:a", 0.0, transition_duration / 2.0)
	await fade_out.finished
	background_sprite.hide()
	opening_background.modulate.a = 0.0
	opening_background.show()
	_set_dialogue_chrome(incoming_is_narration, incoming_immersive, incoming_speaker)
	_prepare_character_for_scene_transition(incoming_character)
	_layout_opening_background(get_viewport().get_visible_rect().size)
	var fade_in := create_tween().set_parallel(true)
	fade_in.tween_property(opening_background, "modulate:a", 1.0, transition_duration / 2.0)
	if dialogue_box.visible:
		fade_in.tween_property(dialogue_box, "modulate:a", 1.0, transition_duration / 2.0)
	if character_image.visible:
		fade_in.tween_property(character_image, "modulate:a", 1.0, transition_duration / 2.0)
	if character_jiang.visible:
		fade_in.tween_property(character_jiang, "modulate:a", 1.0, transition_duration / 2.0)
	await fade_in.finished
	current_background_name = OPENING_BACKGROUND_NAME
	is_transitioning = false


func _set_dialogue_chrome(is_narration: bool, immersive: bool, speaker: String) -> void:
	name_label.text = speaker
	name_label.add_theme_color_override("font_color", _speaker_name_color(speaker))
	name_label.visible = not is_narration and not immersive
	narration_background.visible = is_narration and not immersive
	dialogue_background.visible = not is_narration and not immersive
	dialogue_box.visible = true


func _prepare_character_for_scene_transition(character_name: String) -> void:
	var character_map := {"A": 0, "B": 1, "C": 2, "D": 3, "E": 4, "老经济人": 5}
	_hide_all_speaker_states()
	character_jiang.hide()
	if not character_map.has(character_name):
		return
	var index := int(character_map[character_name])
	var character: TextureRect
	if index == 5:
		character = character_jiang
		character.texture = character_images[index]
	else:
		character = _speaker_state_node(character_name)
		if character == null:
			return
		character_image = character
	character.modulate.a = 0.0
	character.show()


func _story_character_will_change(character_name: String) -> bool:
	var character_map := {"A": 0, "B": 1, "C": 2, "D": 3, "E": 4, "老经济人": 5}
	if not character_map.has(character_name):
		return _any_speaker_state_visible() or character_jiang.visible
	var index := int(character_map[character_name])
	if index == 5:
		return not character_jiang.visible or _any_speaker_state_visible()
	var target := _speaker_state_node(character_name)
	return target == null or not target.visible or character_jiang.visible or _any_speaker_state_visible(target)


func _fade_story_visuals_out() -> void:
	var fade_out := create_tween().set_parallel(true)
	fade_out.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	fade_out.tween_property(dialogue_box, "modulate:a", 0.0, character_transition_duration / 2.0)
	if character_image.visible:
		fade_out.tween_property(character_image, "modulate:a", 0.0, character_transition_duration / 2.0)
	if character_jiang.visible:
		fade_out.tween_property(character_jiang, "modulate:a", 0.0, character_transition_duration / 2.0)
	await fade_out.finished


func _fade_story_visuals_in() -> void:
	dialogue_box.show()
	var fade_in := create_tween().set_parallel(true)
	fade_in.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	fade_in.tween_property(dialogue_box, "modulate:a", 1.0, character_transition_duration)
	if character_image.visible:
		fade_in.tween_property(character_image, "modulate:a", 1.0, character_transition_duration)
	if character_jiang.visible:
		fade_in.tween_property(character_jiang, "modulate:a", 1.0, character_transition_duration)
	await fade_in.finished

# 通过名称切换人物形象
func change_character_by_name(character_name: String):
	var character_map = {
		"A": 0,
		"B": 1,
		"C": 2,
		"D": 3,
		"E": 4,
		"老经济人": 5,
	}
	
	if character_map.has(character_name):
		await change_character(character_map[character_name])
	else:
		print("找不到人物立绘: ", character_name)

# 切换人物立绘函数
func change_character(character_index: int, duration: float = -1):
	if character_index < 0 or character_index >= character_images.size():
		print("人物立绘索引无效: ", character_index)
		return
	
	var duration_value := duration if duration > 0 else character_transition_duration
	
	if is_transitioning:
		await finish_current_transition()
	
	is_transitioning = true
	
	var character: TextureRect
	if character_index == 5:
		character = character_jiang
	else:
		character = _speaker_state_node(["A", "B", "C", "D", "E"][character_index])
		if character == null:
			is_transitioning = false
			return
	if character.visible and not _has_visible_character_except(character):
		character.modulate.a = 1.0
		if character_index < 5:
			character_image = character
		is_transitioning = false
		return

	var outgoing := _visible_characters_except(character)
	if not outgoing.is_empty():
		var fade_out := create_tween().set_parallel(true)
		for portrait in outgoing:
			fade_out.tween_property(portrait, "modulate:a", 0.0, duration_value / 2.0)
		await fade_out.finished
		for portrait in outgoing:
			portrait.hide()

	if character_index == 5:
		_hide_all_speaker_states()
		character.texture = character_images[character_index]
	else:
		character_jiang.hide()
		_hide_all_speaker_states(character)
		character_image = character
	character.modulate.a = 0.0
	character.show()
	var reveal := create_tween()
	reveal.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	reveal.tween_property(character, "modulate:a", 1.0, duration_value)
	await reveal.finished
	
	is_transitioning = false

# ============ 对话系统 ============
func _setup_dialogue_ui():
	start_dialogue()

# 加载剧情对话
func _load_story_dialogues():
	dialogues = [
		{
			"speaker": "旁白",
			"text": "这是你第一次正式跟着姜恩彩出外勤。",
			"background": OPENING_BACKGROUND_NAME,
			"immersive_narration": true,
			"auto_advance": true,
		},
		{
			"speaker": "旁白",
			"text": "筹备了许久的时装活动终于开场。",
			"immersive_narration": true,
			"auto_advance": true,
		},
		{
			"speaker": "旁白",
			"text": "原本这样的项目轮不到新人，姜恩彩却把你的名字加进了随行名单。你暗暗感谢她给你的机会。",
			"immersive_narration": true,
			"auto_advance": true,
		},
		{
			"speaker": "旁白",
			"text": "只是活动现场远没有想象中浪漫。",
			"background": "backstage"
		},
		{
			"speaker": "旁白",
			"text": "后台挤满了推着服装架来回穿梭的工作人员，品牌方不断确认艺人的到场时间，摄影师催着补拍物料，妆发老师举着卷发棒满场找人，经纪团队一边核对座位，一边处理临时变更的嘉宾名单。",
		},
		{
			"speaker": "旁白",
			"text": "你刚放下背包，就被安排去核对伴手礼、给休息室补矿泉水，又跑去确认艺人进场路线，几乎没有停下来过。",
		},
		{
			"speaker": "旁白",
			"text": "等一切终于步入正轨，内场晚宴已经开始。",
			"other_task": "change_music",
			"background": "banquet"
		},
		{
			"speaker": "旁白",
			"text": "可那扇大门里的世界并不属于你。你走出会场，一屁股坐在路边的台阶上，随时待命。",
		},
		{
			"speaker": "旁白",
			"text": "突然有人轻轻拍了拍你的肩，又顺势坐在了你身边。",
			"background": "exterior"
		},
		{
			"speaker": "旁白",
			"text": "你回过头，崔艺珍已经顺势在旁边坐下，将手里的矿泉水放到脚边。",
		},
		{
			"speaker": "崔艺珍",
			"other_task": "AIInteraction",	
		},
		{
			"speaker": "旁白",
			"text": "崔艺珍看了一眼，若有所思地念过三个名字，随后把手里的水瓶拧紧。",
		},
		{
			"speaker": "旁白",
			"text": "你们的谈话被姜恩彩的信息提示音打断。活动结束了，你们赶回现场，负责撤场。",
		},
		{
			"speaker": "旁白",
			"text": "彻底完工的时候，已经接近深夜。你摘下工作证，终于长长舒了一口气。",
			"other_task": "camera",
		},
		{
			"speaker": "旁白",
			"text": "今天是出道名单内部宣布的日子。你提前来到恩彩姐的办公室，没想到五位成员比你更早地站在门口等候。",
			"background": "office_out",
			"other_task": "camera_recover",
		},
		{
			"speaker": "你",
			"text": "早！",
		},
		{
			"speaker": "达米",
			"text": "好耶，人到齐了，大家一起进去吧！",
			"character": "D"
		},
		{
			"speaker": "旁白",
			"text": "宋银雨没说话，用关爱傻子的眼神看了他一眼，然后在一旁袖手旁观。",
		},
		{
			"speaker": "旁白",
			"text": "达米试图打开办公室的门未果。",
		},
		{
			"speaker": "宋银雨",
			"text": "你要不要猜猜，我们本来为什么要在门外等来着？",
			"character": "E"
		},
		{
			"speaker": "达米",
			"text": "不是等助理姐姐一起进去吗？",
			"character": "D"
		},
		{
			"speaker": "林夏雨",
			"text": "有没有一种可能……",
			"character": "B"
		},
		{
			"speaker": "崔昰昀",
			"text": "这个办公室的门是被锁住的。",
			"character": "C"
		},
		{
			"speaker": "达米",
			"text": "（不明所以）“哦哦。”（其实还是没懂）",
			"character": "D"
		},
		{
			"speaker": "韩叙言",
			"text": "我们要等恩彩姐来开门啦。",
			"character": "A"
		},
		{
			"speaker": "达米",
			"text": "（恍然大明白）对哦！",
			"character": "D"
		},
		{
			"speaker": "旁白",
			"text": "伴随着高跟鞋踏在地板上的声音，姜恩彩的声音远远地传来",
		},
		{
			"speaker": "姜恩彩",
			"text": "大家都到了啊。",
			"character": "老经济人"
		},
		{
			"speaker": "旁白",
			"text": "五个人一起乖乖地鞠躬，动作意外得整齐，就像排练过一样。经纪人到的时候手里拿着一个文件夹。这里面装着高层决定的名单以及每个人需要签署的各种合同。她用指纹解开了办公室的门，率先走进去。",
		},
		{
			"speaker": "旁白",
			"text": "离门最近的韩叙言没有急着进去，而是对你做出了一个「请」的手势，其他练习生也乖乖地站在原地。你朝他微笑了一下，走进去，五个练习生在你身后鱼贯而入。",
		},
		{
			"speaker": "旁白",
			"text": "经纪人早已在座位上坐好。你们在她的办公桌前方排成一排，看着她从文件夹里拿出一张文件。她扫了一眼，然后随手朝你的方向一递。",
			"background": "office",
		},
		{
			"speaker": "姜恩彩",
			"text": "%s，你来念吧。" % Global.get_player_name(),
			"character": "老经济人",
		},
		{
			"speaker": "你",
			"other_task": "选项",
			"a": "立刻接过",
			"b": "委婉推辞",
		},
		{
			"speaker": "姜恩彩",
			"text": "作为一个未来要成为艺人经纪的人，这点事你都在犹豫做不做吗？",
			"background": "office_2",
			"character": "老经济人",
		},
		{
			"speaker": "旁白",
			"text": "你接过文件，快速浏览了一遍，然后深呼吸一口气，以尽可能平静的语气念了出来",
			"background": "office"
		},
		{
			"speaker": "你",
			"text": "根据MImeow Entertainment艺人发展中心综合考核结果，并结合各阶段训练表现、专业能力评估及项目规划，经公司研究决定，现正式公布本次男子组合出道企划最终入选名单。",
		},
		{
			"speaker": "你",
			"text": "以下成员将作为Mimeow Entertainment新男子组合正式出道：{debut_members}。",
			"announce_debut": true,
		},
		{
			"speaker": "旁白",
			"text": "你心里不禁冒出一点小小的得意。",
		},
		{
			"speaker": "旁白",
			"text": "还没来得及回味，视线已经落到了他们身上。",
		},
		{
			"speaker": "旁白",
			"text": "出道的人没有欣喜若狂，只是安静地站着。没能出道的也没有半分失态。",
		},
		{
			"speaker": "旁白",
			"text": "命运尘埃落定的这一刻，竟如此平静。",
			"background": "",
			"other_task": "special",
		},
		{
			"speaker": "旁白",
			"text": "姜恩彩正从文件夹一份份拿出剩余的文件，摆在桌面上。是五份协议。其中，三份是正式签约合同，两份是合作终止确认书。",
			"background": "office",
		},
		{
			"speaker": "姜恩彩",
			"text": "都听到了？没意见就过来签字吧，笔在那儿。",
			"background": "office_3",
			"character": "老经济人",
		},
		{
			"speaker": "旁白",
			"other_task": "MemberReactions",
		},
		{
			"speaker": "旁白",
			"text": "被淘汰的两人要宿舍收拾东西，确认出道的三人也去帮忙了。你这会儿也没有别的工作，索性就在练习生宿舍楼下等着送别他们。",
			"background": "dorm",
		},
		{
			"speaker": "",
			"other_task": "FarewellInteraction",
		},
		
	]

# 开始对话
func start_dialogue():
	if dialogues.size() == 0:
		print("没有对话内容")
		return
	
	current_dialogue_index = 0
	
	_show_current_dialogue()

# 显示当前对话
func _show_current_dialogue():
	if story_presenting:
		return
	if current_dialogue_index >= dialogues.size():
		_end_dialogue()
		return
	story_presenting = true
	var dialogue = dialogues[current_dialogue_index]
	var incoming_is_narration := String(dialogue.get("speaker", "")) == "旁白"
	_select_text_label(incoming_is_narration)
	# 进入下一条内容后立刻清空上一条，任何背景/立绘淡入等待期间都不能把旧文字重新露出来。
	typing_ticket += 1
	is_typing = false
	text_label.text = ""
	text_label.visible_characters = 0
	# speaker-state 始终压在对话框上方；foreground_dialogue 只表示使用人物对白样式。
	dialogue_box.z_index = original_dialogue_z
	if dialogue.get("announce_debut", false):
		# 等玩家与崔艺珍的互动完成才读取名单；不能在加载剧情时提前写死。
		is_continue_dialogue = false
		while preference_resolution_running:
			await get_tree().process_frame
		# AI 的偏好排序供参考，最终名单由玩家亲自确认。
		var lineup := preload("res://scripts/ui/debut_lineup.gd").new()
		var layer := CanvasLayer.new()
		layer.layer = 80
		add_child(layer)
		if not preload("res://scripts/ai/zhipu_failover_request.gd").offline():
			lineup.selected = Global.get_debut_member_ids()
		layer.add_child(lineup)
		var ids: Array[String] = await lineup.confirmed
		layer.queue_free()
		Global.debut_member_ids = ids.duplicate()
		Global.list.clear()
		for id in ids:
			Global.list.append(Global.get_character_name(id))
		Global.set_meta("intro_gossip_preferred_members",Global.list.duplicate())
		Global.set_meta("intro_gossip_excluded_members",[])
		is_continue_dialogue = true
	
	 # 检查是否需要玩家输入
	if dialogue.has("need_input") and dialogue["need_input"]:
		story_presenting = false
		_show_input_for_dialogue(dialogue)
		return
	
	#检测是否需要处理其他任务
	if dialogue.has("other_task"):
		match  dialogue["other_task"]:
			"change_music":
				MusicManager.change_music("evening",4)
			"camera":
				creat_star()
				await camera_move_up_smooth()
			"camera_recover":
				MusicManager.change_music("daytime",4)
				camera_is_recover = true
				#camera.position = orig_camera_position
				#camera.force_update_scroll()
			"AIInteraction":
				dialogue_box.visible = false
				is_continue_dialogue = false
				hide_interaction_line()
				ai_interact = ai_interact_scene.instantiate()
				add_child(ai_interact)
				ai_interact.set_character(dialogue["speaker"])
				story_presenting = false
				return
			"FarewellInteraction":
				is_continue_dialogue = false
				story_presenting = false
				_get_farewell_interact().begin()
				return
			"MemberReactions":
				story_presenting = false
				await _insert_member_reactions()
				return
			"选项":
				dialogue_box.visible = false
				is_continue_dialogue = false
				_show_story_choice(dialogue)
				story_presenting = false
				return

	if is_continue_dialogue:
		var immersive_narration := bool(dialogue.get("immersive_narration", false))
		var has_scene_change: bool = dialogue.has("background") and String(dialogue["background"]) != "" and String(dialogue["background"]) != current_background_name
		var was_immersive := immersive_narration_active
		# 旁白（动作/氛围）永远不带 speaker-state；只有真正说出口的对白显示立绘。
		var incoming_character_code := "" if incoming_is_narration else String(dialogue.get("character", ""))
		var desired_narration_background_visible := incoming_is_narration and not immersive_narration
		var visual_change: bool = (
			narration_background.visible != desired_narration_background_visible
			or _story_character_will_change(incoming_character_code)
		)
		var coordinated_visual_transition: bool = not has_scene_change and visual_change
		if coordinated_visual_transition and not was_immersive and dialogue_box.visible and dialogue_box.modulate.a > 0.0:
			await _fade_story_visuals_out()
		# 姓名和正文只在新框与新立绘准备好以后出现。
		name_label.hide()
		text_label.hide()
		continue_indicator.hide()
		immersive_narration_active = immersive_narration
		_apply_narration_layout(immersive_narration)
		# 检查是否需要切换背景
		if dialogue.has("background") and dialogue["background"] != "":
			await change_background_by_name(dialogue["background"], incoming_is_narration, immersive_narration, String(dialogue["speaker"]), incoming_character_code)
		# 检查是否需要切换人物形象
		if has_scene_change:
			pass
		elif visual_change:
			_prepare_character_for_scene_transition(incoming_character_code)
		var speaker_name := String(dialogue["speaker"])
		var speaker_color := _speaker_name_color(speaker_name)
		name_label.text = speaker_name
		name_label.add_theme_color_override("font_color", speaker_color)
		text_label.show()
		continue_indicator.visible = not immersive_narration
		if dialogue["speaker"] == "旁白":
			name_label.visible = false
			dialogue_background.hide()
			narration_background.visible = not immersive_narration
		else:
			name_label.visible = true
			narration_background.hide()
			dialogue_background.visible = not narration_background.visible	
		dialogue_box.show()
		if coordinated_visual_transition:
			await _fade_story_visuals_in()
		else:
			await _reveal_dialogue_box_if_needed(immersive_narration)
		# 开始打字效果
		_type_text(dialogue["text"])
	story_presenting = false


func _apply_narration_layout(immersive: bool) -> void:
	if immersive:
		narration_text_label.position = IMMERSIVE_TEXT_POSITION
		narration_text_label.size = IMMERSIVE_TEXT_SIZE
		narration_text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		narration_text_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		narration_text_label.add_theme_font_size_override("normal_font_size", 24)
		narration_text_label.add_theme_color_override("default_color", Color("#263747"))
		narration_text_label.remove_theme_color_override("font_outline_color")
		narration_text_label.remove_theme_constant_override("outline_size")
		return

	narration_text_label.position = normal_text_position
	narration_text_label.size = normal_text_size
	narration_text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	narration_text_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	narration_text_label.add_theme_font_size_override("normal_font_size", 20)
	narration_text_label.add_theme_color_override("default_color", Color(0.050980393, 0.050980393, 0.050980393, 1))
	narration_text_label.remove_theme_color_override("font_outline_color")
	narration_text_label.remove_theme_constant_override("outline_size")


func _select_text_label(use_narration: bool) -> void:
	dialogue_text_label.hide()
	narration_text_label.hide()
	text_label = narration_text_label if use_narration else dialogue_text_label


func _reveal_dialogue_box_if_needed(immersive: bool) -> void:
	if immersive or dialogue_box.modulate.a >= 0.99:
		return
	var reveal := create_tween()
	reveal.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	reveal.tween_property(dialogue_box, "modulate:a", 1.0, dialogue_reveal_duration)
	await reveal.finished


func _get_farewell_interact():
	if not is_instance_valid(farewell_interact):
		farewell_interact = FAREWELL_INTERACT_SCENE.instantiate()
		farewell_interact.host = self
		$UI.add_child(farewell_interact)
		# 总览/模糊层在原有 DialogueBox 和 Character 后方，不覆盖原场景。
		$UI.move_child(farewell_interact, 0)
		farewell_interact.finished.connect(_finish_farewell)
	return farewell_interact


func _insert_member_reactions() -> void:
	is_continue_dialogue = false
	show_interaction_line({"speaker": "旁白", "text": "五个人接过各自的协议，办公室里响起纸页翻动的声音。"})
	var farewell = _get_farewell_interact()
	await farewell.service.ensure_debut_members()
	var context: Array = []
	for index in range(maxi(0, current_dialogue_index - 12), current_dialogue_index):
		if dialogues[index].has("text"):
			context.append({"speaker": dialogues[index]["speaker"], "text": _replace_variables(dialogues[index]["text"])})
	var reactions: Array[Dictionary] = await farewell.service.request_reactions(context)
	for index in reactions.size():
		dialogues.insert(current_dialogue_index + 1 + index, reactions[index])
	# 每人的对白都回到原剧情播放器，再由原有宿舍 background 项执行转场。
	hide_interaction_line()
	next_dialogue()


func show_interaction_line(entry: Dictionary) -> void:
	interaction_ticket += 1
	var ticket := interaction_ticket
	interaction_presenting = true
	typing_ticket += 1
	is_typing = false
	interaction_line_text = _prevent_comma_ending(String(entry.get("text", "")))
	var speaker := String(entry.get("speaker", "旁白"))
	_select_text_label(speaker == "旁白")
	dialogue_input_panel.hide()
	# speaker-state 永远位于对话框上层；各人的偏移与缩放在 Inspector 单独调整。
	dialogue_box.z_index = original_dialogue_z
	dialogue_box.hide()
	dialogue_box.modulate.a = 0.0
	text_label.hide()
	text_label.text = ""
	name_label.hide()
	continue_indicator.hide()
	narration_background.visible = speaker == "旁白"
	dialogue_background.visible = speaker != "旁白"
	character_jiang.hide()
	var character_codes := {"韩叙言": "A", "林夏雨": "B", "崔昰昀": "C", "达米": "D", "宋银雨": "E"}
	# actor 只用于标明旁白动作属于谁，不能让旁白框继承该成员的 speaker-state。
	var character_code := "" if speaker == "旁白" else String(character_codes.get(speaker, ""))
	if not character_code.is_empty():
		await show_interaction_portrait(character_code)
	else:
		_hide_all_speaker_states()
		current_interaction_portrait_code = ""
	if ticket == interaction_ticket:
		name_label.text = speaker
		name_label.visible = speaker != "旁白"
		name_label.add_theme_color_override("font_color", _speaker_name_color(speaker))
		dialogue_box.show()
		await _reveal_dialogue_box_if_needed(false)
		text_label.show()
		continue_indicator.show()
		interaction_presenting = false
		_type_text(interaction_line_text)


func show_interaction_portrait(character_code: String) -> void:
	# 使用原动画，绝不在此调整立绘大小、位置、缩放或背景。
	var ticket := interaction_ticket
	var requested_portrait := _speaker_state_node(character_code)
	if current_interaction_portrait_code == character_code and character_image == requested_portrait and character_image.visible:
		return
	while is_transitioning:
		await get_tree().process_frame
		if ticket != interaction_ticket:
			return
	character_jiang.hide()
	await change_character_by_name(character_code)
	if ticket != interaction_ticket:
		character_image.hide()
		current_interaction_portrait_code = ""
	else:
		current_interaction_portrait_code = character_code


func reveal_interaction_portrait(character_code: String, duration: float = 0.34) -> void:
	# 多人总览点击后做轻微位移、缩放与透明度交叉淡入；结束时精确还原 .tscn 布局。
	var character := _speaker_state_node(character_code)
	if character == null:
		return
	var ticket := interaction_ticket
	while is_transitioning:
		await get_tree().process_frame
		if ticket != interaction_ticket:
			return
	is_transitioning = true
	character_jiang.hide()
	_hide_all_speaker_states(character)
	character_image = character
	var target_position := character.position
	var target_scale := character.scale
	var original_pivot := character.pivot_offset
	character.pivot_offset = character.size * Vector2(0.5, 0.58)
	character.position = target_position + Vector2(14.0, 10.0)
	character.scale = target_scale * 0.985
	character.modulate.a = 0.0
	character.show()
	current_interaction_portrait_code = character_code
	var reveal := create_tween().set_parallel(true)
	reveal.tween_property(character, "modulate:a", 1.0, duration * 0.74).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	reveal.tween_property(character, "position", target_position, duration).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	reveal.tween_property(character, "scale", target_scale, duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await reveal.finished
	is_transitioning = false
	character.position = target_position
	character.scale = target_scale
	character.pivot_offset = original_pivot
	character.modulate.a = 1.0
	if ticket != interaction_ticket:
		character.hide()
		current_interaction_portrait_code = ""


func _speaker_state_node(character_code: String) -> TextureRect:
	return speaker_state_nodes.get(character_code) as TextureRect


func _hide_all_speaker_states(except_node: TextureRect = null) -> void:
	if legacy_character_image != except_node:
		legacy_character_image.hide()
	for value in speaker_state_nodes.values():
		var portrait := value as TextureRect
		if portrait != except_node:
			portrait.hide()


func _any_speaker_state_visible(except_node: TextureRect = null) -> bool:
	if legacy_character_image.visible and legacy_character_image != except_node:
		return true
	for value in speaker_state_nodes.values():
		var portrait := value as TextureRect
		if portrait.visible and portrait != except_node:
			return true
	return false


func _has_visible_character_except(except_node: TextureRect) -> bool:
	if character_jiang.visible and character_jiang != except_node:
		return true
	return _any_speaker_state_visible(except_node)


func _visible_characters_except(except_node: TextureRect) -> Array[TextureRect]:
	var result: Array[TextureRect] = []
	if character_jiang.visible and character_jiang != except_node:
		result.append(character_jiang)
	if legacy_character_image.visible and legacy_character_image != except_node:
		result.append(legacy_character_image)
	for value in speaker_state_nodes.values():
		var portrait := value as TextureRect
		if portrait.visible and portrait != except_node:
			result.append(portrait)
	return result


func complete_interaction_text() -> void:
	typing_ticket += 1
	is_typing = false
	text_label.text = _format_dialogue_text(interaction_line_text)
	text_label.visible_characters = -1


func hide_interaction_line(hide_portrait: bool = true) -> void:
	interaction_ticket += 1
	interaction_presenting = false
	typing_ticket += 1
	is_typing = false
	dialogue_box.hide()
	dialogue_box.z_index = original_dialogue_z
	dialogue_input_panel.hide()
	if hide_portrait:
		_hide_all_speaker_states()
		character_jiang.hide()
		current_interaction_portrait_code = ""


func _finish_farewell() -> void:
	farewell_interact.queue_free()
	Global.start_phase_2_task_1(
		phase_2_transition_speed,
		phase_2_black_hold,
		phase_2_transition_color
	)

func _show_story_choice(dialogue: Dictionary) -> void:
	story_choice_prompt.text = String(dialogue.get("prompt", "请选择"))
	story_choice_a.text = String(dialogue.get("a", ""))
	story_choice_b.text = String(dialogue.get("b", ""))
	story_choice_resolving = false
	story_choice_a.mouse_filter = Control.MOUSE_FILTER_STOP
	story_choice_b.mouse_filter = Control.MOUSE_FILTER_STOP
	story_choice_a.set_pressed_no_signal(false)
	story_choice_b.set_pressed_no_signal(false)
	story_choice_overlay.modulate.a = 0.0
	story_choice_overlay.show()
	var enter := create_tween()
	enter.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	enter.tween_property(story_choice_overlay, "modulate:a", 1.0, 0.2)


func _on_story_choice_selected(value: String) -> void:
	if story_choice_resolving:
		return
	story_choice_resolving = true
	story_choice_a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	story_choice_b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	story_choice_a.set_pressed_no_signal(value == "a")
	story_choice_b.set_pressed_no_signal(value == "b")
	if value == "a":
		current_dialogue_index += 1
	await get_tree().create_timer(0.08).timeout
	var leave := create_tween()
	leave.tween_property(story_choice_overlay, "modulate:a", 0.0, 0.2)
	await leave.finished
	story_choice_overlay.hide()
	story_choice_resolving = false
	next_dialogue()
	
func creat_star():
	 # 创建几个星星
	for i in range(5):
		var star = Sprite2D.new()
		star.texture = preload("res://Asset/Icon/star_big.png")
		star.position = Vector2(randf_range(40, 1000) + 100, randf_range(-80, -400))
		star.scale = Vector2(randf_range(0.3, 1), randf_range(0.3, 1))
		$BackgroundLayer.add_child(star)
		
		# 使用Tween让星星闪烁
		var tween = create_tween()
		tween.set_loops()  # 无限循环
		tween.tween_property(star, "scale", star.scale * 1.5, 1.0)
		tween.tween_property(star, "scale", star.scale, 1.0)
		tween.tween_property(star, "modulate:a", 0.2, randf_range(0.5, 1.0))
		tween.tween_property(star, "modulate:a", 1.0, randf_range(0.5, 1.0))

func camera_move_up_smooth():
	var target = camera.position + Vector2(0, -camera_offset)
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(camera, "position", target, camera_move_duration)
	await tween.finished

# 替换文本中的变量
func _replace_variables(text: String, rich_text: bool = false) -> String:
	var result = text
	result = result.replace("{debut_members}", _debut_members_text(rich_text))
	var player_name := Global.get_player_name()
	result = result.replace("{player_name}", _escape_bbcode(player_name) if rich_text else player_name)
	
	# 替换 {player_name} 为实际名字
	#result = result.replace("{player_name}", player_name)
	
	# 可以添加更多变量替换
	# result = result.replace("{other_var}", other_var)
	
	return result


func _debut_members_text(rich_text: bool) -> String:
	var names: Array[String] = []
	for raw_member in Global.list:
		var display_name := String(raw_member)
		if not rich_text:
			names.append(display_name)
			continue
		var normalized_name := NPC_PERSONALITIES.normalize_member_name(display_name)
		var color_hex := String(NPC_PERSONALITIES.THEME_COLORS.get(normalized_name, "#B95B8A"))
		names.append("[color=%s]%s[/color]" % [color_hex, _escape_bbcode(display_name)])
	return "，".join(names)


func _format_dialogue_text(text: String) -> String:
	# 剧情文本默认按普通文字处理，只有受控变量会插入 BBCode。
	return _replace_variables(_escape_bbcode(_prevent_comma_ending(text)), true)


func _escape_bbcode(text: String) -> String:
	return text.replace("[", "[lb]")


func _speaker_name_color(speaker: String) -> Color:
	return SPEAKER_NAME_PALETTE.color_for(speaker)

# 打字机效果
func _type_text(text: String):
	var formatted_text := _format_dialogue_text(text)
	# 开场三段沉浸式旁白整句淡入，停留足够阅读时间后自动淡出。
	# 后续普通旁白与人物对白才使用逐字打字机效果。
	if immersive_narration_active:
		typing_ticket += 1
		var active_ticket := typing_ticket
		var active_dialogue_index := current_dialogue_index
		is_typing = false
		text_label.text = formatted_text
		text_label.visible_characters = -1
		text_label.modulate.a = 0.0
		if immersive_text_tween != null and immersive_text_tween.is_valid():
			immersive_text_tween.kill()
		immersive_text_tween = create_tween()
		immersive_text_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		immersive_text_tween.tween_property(text_label, "modulate:a", 1.0, 0.55)
		if bool(dialogues[active_dialogue_index].get("auto_advance", false)):
			var hold_duration := clampf(0.8 + text.length() * 0.09, 2.2, 5.0)
			immersive_text_tween.tween_interval(hold_duration)
			immersive_text_tween.set_ease(Tween.EASE_IN)
			immersive_text_tween.tween_property(text_label, "modulate:a", 0.0, 0.5)
			immersive_text_tween.finished.connect(
				_finish_auto_immersive_line.bind(active_ticket, active_dialogue_index)
			)
		return
	typing_ticket += 1
	var active_ticket := typing_ticket
	is_typing = true
	text_label.modulate.a = 1.0
	text_label.text = formatted_text
	text_label.visible_characters = 0
	var character_count: int = text_label.get_total_character_count()
	
	#_play_type_sound()
	for i in character_count:
		if active_ticket != typing_ticket:
			return
		text_label.visible_characters = i + 1
		await get_tree().create_timer(type_speed).timeout
		if active_ticket != typing_ticket:
			return
		
		#如果果玩家按下空格，立即显示全部文字
		if Input.is_key_pressed(KEY_SPACE) and i < character_count - 1:
			text_label.visible_characters = -1
			break
	if active_ticket != typing_ticket:
		return
	text_label.visible_characters = -1
	is_typing = false
	#continue_indicator.visible = true


func _finish_auto_immersive_line(active_ticket: int, active_dialogue_index: int) -> void:
	if active_ticket != typing_ticket or active_dialogue_index != current_dialogue_index:
		return
	story_presenting = true
	is_continue_dialogue = false
	current_dialogue_index += 1
	text_label.modulate.a = 1.0
	story_presenting = false
	is_continue_dialogue = true
	_show_current_dialogue()


func _prevent_comma_ending(text: String) -> String:
	if text.ends_with("，") or text.ends_with(","):
		return text.left(text.length() - 1) + "。"
	return text

# 下一句对话
func next_dialogue():
	# 原动画未结束时不再启动下一页，避免旧镜头/贴图回调覆盖新场景。
	if story_presenting:
		return
	is_continue_dialogue = true
	dialogue_box.visible = true
	#if not is_dialogue_active:
		#return
	
	# 如果正在打字，先显示全部文字
	if is_typing:
		typing_ticket += 1
		text_label.text = _format_dialogue_text(dialogues[current_dialogue_index]["text"])
		text_label.visible_characters = -1
		is_typing = false
		#continue_indicator.visible = true
		return
	if immersive_narration_active:
		_fade_out_immersive_and_advance()
		return
	
	# 否则进入下一句
	current_dialogue_index += 1
	_show_current_dialogue()


func _fade_out_immersive_and_advance() -> void:
	story_presenting = true
	is_continue_dialogue = false
	if immersive_text_tween != null and immersive_text_tween.is_valid():
		immersive_text_tween.kill()
	immersive_text_tween = create_tween()
	immersive_text_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	immersive_text_tween.tween_property(text_label, "modulate:a", 0.0, 0.5)
	await immersive_text_tween.finished
	current_dialogue_index += 1
	text_label.modulate.a = 1.0
	story_presenting = false
	is_continue_dialogue = true
	_show_current_dialogue()

# 结束对话
func _end_dialogue():
	is_continue_dialogue = false
	hide_interaction_line()
	#is_dialogue_active = false
	#dialogue_box.visible = false
	#continue_indicator.visible = false
	print("对话结束")
	
	# 这里可以添加对话结束后的逻辑
	# 比如触发剧情、切换场景等

# ============ 输入处理 ============
func _input(event):
	# 标记为自动推进的开场旁白不响应点击或空格。
	if current_dialogue_index >= 0 and current_dialogue_index < dialogues.size():
		if bool(dialogues[current_dialogue_index].get("auto_advance", false)):
			return
	# 空格键处理对话
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		if is_continue_dialogue:
			next_dialogue()
	
	# 检测鼠标左键点击也可以继续
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if is_continue_dialogue:
				next_dialogue()

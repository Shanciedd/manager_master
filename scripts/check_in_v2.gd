extends Control

const DEBUG_PHASE_02_TASK_02_SCENE := "res://scenes/剧情/phase_02_task_02.tscn"

@onready var background: TextureRect = $"背景"
@onready var button_panel: Control = $"按钮"
@onready var continue_button: TextureButton = $"按钮/continue2"
@onready var quit_button: TextureButton = $"按钮/quit2"
@onready var start_button: TextureButton = $"按钮/start2"

@onready var quit_sound: AudioStreamPlayer2D = $"按钮/quit2/AudioStreamPlayer2D"
@onready var ui_sound: AudioStreamPlayer = $UISound
#@onready var background_music: AudioStreamPlayer2D = $"背景/AudioStreamPlayer2D"
@onready var intro_veil: ColorRect = $IntroVeil
@onready var quit_fade: ColorRect = $QuitFade
@onready var characters = [$character_宋, $character_崔, $character_林,$character_达,$character_韩]

@export var midground_speed := 15.0
@export var foreground_speed := 35.0
@export_range(0.5, 1.5, 0.05) var intro_duration := 0.8

var is_transitioning := false
var menu_ready := false
var layers_ready := false
var ambient_time := 0.0
var midground_width := 1.0
var foreground_width := 1.0

#动画
var idle_animations = {}  # 存储每个人物的动画参数
#var original_positions: Dictionary = {}
#var original_rotation: Dictionary = {}
#var idle_tween: Dictionary = {}
#@export var float_amplitude: float = 2.0  # 浮动幅度
#@export var float_speed: float = 1.0  # 浮动速度
#@export var sway_amplitude: float = 1.0  # 摇摆幅度
#@export var rotation_amplitude: float = 0.01  # 旋转幅度


var title_base_position: Vector2
var title_base_scale: Vector2
var title_glow_base_position: Vector2
var title_glow_base_scale: Vector2
var title_glow_base_modulate: Color
var frame_base_position: Vector2
var frame_base_scale: Vector2
var frame_glow_base_position: Vector2
var frame_glow_base_scale: Vector2
var frame_glow_base_modulate: Color
var button_base_positions: Dictionary = {}
var button_base_scales: Dictionary = {}


func _ready() -> void:
	MusicManager._play("game_start")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE	
	quit_fade.visible = false
	quit_fade.modulate.a = 0.0
	start_button.disabled = true
	quit_button.disabled = true
	continue_button.disabled = true

	_create_unique_idle_animations()
	#var last_slot = SaveManager.get_last_save_slot()
	#if last_slot != "":
		#print("有存档")
 	## 有存档，显示“继续游戏”按钮
		#continue_button.disabled = false
	#else:
		#print("没有存档")
		#continue_button.disabled = true

	start_button.mouse_entered.connect(_play_ui_sound)
	quit_button.mouse_entered.connect(_play_ui_sound)
	continue_button.mouse_entered.connect(_play_ui_sound)
	start_button.focus_entered.connect(_play_ui_sound)
	quit_button.focus_entered.connect(_play_ui_sound)
	continue_button.focus_entered.connect(_play_ui_sound)

	layers_ready = true

	call_deferred("_play_intro")
	
	#继续游戏恢复场景
	await get_tree().process_frame
	
	if not SaveManager.pending_load_data.is_empty():
		var data = SaveManager.pending_load_data
		SaveManager.pending_load_data = {}
		
		# 把数据全部交给全局状态
		GameState.restore_from_dict(data)
		
		# 然后 GameState 自己知道该加载哪个子场景、哪段对话
		GameState.resume_game()
	
	


func _process(delta: float) -> void:
	if layers_ready:
		_scroll_city_layers(delta)

	if not menu_ready:
		return

	ambient_time += delta
	var slow_wave := sin(ambient_time * 0.85)
	var soft_pulse := (sin(ambient_time * 1.45) + 1.0) * 0.5

#==============人物晃动============
func _create_unique_idle_animations():
	# 为每个人物设置不同的参数
	var params = [
		{"float_amplitude": 2.0, "float_speed": 1.0, "sway": 1.0, "rotation": 0.01},  # 人物1：正常
		{"float_amplitude": 1.5, "float_speed": 1.5, "sway": 0.5, "rotation": 0.02},  # 人物2：更快
		{"float_amplitude": 3.0, "float_speed": 0.8, "sway": 1.5, "rotation": 0.005}, # 人物3：更大浮动
		{"float_amplitude": 1.0, "float_speed": 2.0, "sway": 0.3, "rotation": 0.015}, # 人物4：小而快
		{"float_amplitude": 2.5, "float_speed": 1.2, "sway": 2.0, "rotation": 0.008}, # 人物5：摇摆多
	]
	
	for i in range(characters.size()):
		_create_idle_animation(characters[i], params[i])

func _create_idle_animation(character, params):
	var original_pos = character.position
	var original_rotation = character.rotation
	
	var tween = create_tween()
	tween.set_loops()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	
	# 使用参数
	var amplitude = params["float_amplitude"]
	var speed = params["float_speed"]
	var sway = params["sway"]
	var rot = params["rotation"]
	
	# 上下呼吸
	tween.tween_property(character, "position:y", original_pos.y - amplitude, 0.8 / speed)
	tween.tween_property(character, "position:y", original_pos.y + amplitude, 1.6 / speed)
	tween.tween_property(character, "position:y", original_pos.y, 0.8 / speed)
	
	# 左右摇摆
	var sway_tween = create_tween()
	sway_tween.set_loops()
	sway_tween.set_trans(Tween.TRANS_SINE)
	sway_tween.tween_property(character, "position:x", original_pos.x + sway, 1.0 / speed)
	sway_tween.tween_property(character, "position:x", original_pos.x - sway, 2.0 / speed)
	sway_tween.tween_property(character, "position:x", original_pos.x, 1.0 / speed)
	
	# 旋转
	var rot_tween = create_tween()
	rot_tween.set_loops()
	rot_tween.set_trans(Tween.TRANS_SINE)
	rot_tween.tween_property(character, "rotation", rot, 0.8 / speed)
	rot_tween.tween_property(character, "rotation", -rot, 1.6 / speed)
	rot_tween.tween_property(character, "rotation", 0, 0.8 / speed)

#=============结束===================

func _scroll_city_layers(delta: float) -> void:
	var midground_movement := midground_speed * delta

	var foreground_movement := foreground_speed * delta




func _play_intro() -> void:
	await get_tree().process_frame
	_prepare_intro_state()

	var duration_scale := intro_duration / 0.8
	var entrance := create_tween()
	entrance.set_parallel(true)

	entrance.tween_property(
		intro_veil,
		"modulate:a",
		0.0,
		0.58 * duration_scale
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	
	

	_animate_title_entrance(entrance, duration_scale)
	#_animate_menu_entrance(entrance, duration_scale)

	await entrance.finished
	intro_veil.visible = false
	menu_ready = true
	start_button.disabled = false
	quit_button.disabled = false
	continue_button.disabled = false





func _set_pivot_without_moving(control: Control, new_pivot: Vector2) -> void:
	# Control 改 pivot 时会改变画面位置；先反向补偿，保证原构图不跳动。
	var pivot_delta := new_pivot - control.pivot_offset
	control.position -= pivot_delta * (Vector2.ONE - control.scale)
	control.pivot_offset = new_pivot


func _prepare_intro_state() -> void:
	intro_veil.visible = true
	intro_veil.modulate.a = 1.0



func _animate_title_entrance(entrance: Tween, duration_scale: float) -> void:
	var title_delay := 0.16 * duration_scale
	var title_duration := 0.56 * duration_scale


func _menu_buttons() -> Array[TextureButton]:
	return [start_button, continue_button, quit_button]


func _play_ui_sound() -> void:
	if not menu_ready or is_transitioning:
		return
	ui_sound.play()


func _set_menu_enabled(enabled: bool) -> void:
	start_button.disabled = not enabled
	quit_button.disabled = not enabled
	continue_button.disabled = not enabled


func _on_start_pressed() -> void:
	if is_transitioning or not menu_ready:
		return

	is_transitioning = true
	menu_ready = false
	await _play_start_exit()

	SceneManager.change_scene(
		"00",
		"res://scenes/剧情/interview.tscn",
		{
			"skip_fade_out": true,
			"skip_fade_in": true,
			"wait_time": 0.0
		}
	)


func _play_start_exit() -> void:
	# 保持整张开始界面原样，只用黑色遮罩和背景音乐一起渐出。
	quit_fade.visible = true
	quit_fade.modulate.a = 0.0

	var exit_tween := create_tween()
	exit_tween.set_parallel(true)
	exit_tween.tween_property(quit_fade, "modulate:a", 1.0, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	exit_tween.tween_method(
		_set_background_music_linear_volume,
		db_to_linear(MusicManager.background_music.volume_db),
		0.0,
		1.6
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)	
	await exit_tween.finished
	MusicManager.background_music.stop()


func _set_background_music_linear_volume(linear_volume: float) -> void:
	MusicManager.background_music.volume_db = linear_to_db(maxf(linear_volume, 0.0001))


func _on_quit_pressed() -> void:
	if is_transitioning or not menu_ready:
		return

	is_transitioning = true
	menu_ready = false
	_set_menu_enabled(false)
	quit_sound.play()
	quit_fade.visible = true
	quit_fade.modulate.a = 0.0

	var exit_tween := create_tween()
	exit_tween.set_parallel(true)
	exit_tween.tween_property(quit_fade, "modulate:a", 1.0, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	exit_tween.tween_property(button_panel, "position", button_panel.position + Vector2(0.0, 24.0), 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	exit_tween.tween_property(button_panel, "modulate:a", 0.0, 0.34).set_trans(Tween.TRANS_QUAD)

	await exit_tween.finished
	await get_tree().create_timer(0.08).timeout
	get_tree().quit()


func _unhandled_input(event: InputEvent) -> void:
	if menu_ready and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_quit_pressed()


func _on_continue_pressed() -> void:
	var last_slot = SaveManager.get_last_save_slot()
	var file_path = SaveManager.SAVE_DIR + last_slot + ".tres"
	var save: SaveGame = ResourceLoader.load(file_path, "", ResourceLoader.CACHE_MODE_IGNORE)
	
	# 把存档数据暂存，等新场景就绪后取用
	SaveManager.pending_load_data = save.game_data
	
	if not save.scene_path.is_empty():
		get_tree().change_scene_to_file(save.scene_path)
	else:
		get_tree().change_scene_to_file("res://scenes/剧情/interview.tscn")



func _on_start_2_pressed() -> void:
	if is_transitioning or not menu_ready:
		return

	is_transitioning = true
	menu_ready = false
	await _play_start_exit()

	SceneManager.change_scene(
		"00",
		"res://scenes/剧情/interview.tscn",
		{
			"skip_fade_out": true,
			"skip_fade_in": true,
			"wait_time": 0.0
		}
	)


func _on_quit_2_pressed() -> void:
	if is_transitioning or not menu_ready:
		return

	is_transitioning = true
	menu_ready = false
	_set_menu_enabled(false)
	quit_sound.play()
	quit_fade.visible = true
	quit_fade.modulate.a = 0.0

	var exit_tween := create_tween()
	exit_tween.set_parallel(true)
	exit_tween.tween_property(quit_fade, "modulate:a", 1.0, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	exit_tween.tween_property(button_panel, "position", button_panel.position + Vector2(0.0, 24.0), 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	exit_tween.tween_property(button_panel, "modulate:a", 0.0, 0.34).set_trans(Tween.TRANS_QUAD)

	await exit_tween.finished
	await get_tree().create_timer(0.08).timeout
	get_tree().quit()


func _on_continue_2_pressed() -> void:
	var last_slot = SaveManager.get_last_save_slot()
	var file_path = SaveManager.SAVE_DIR + last_slot + ".tres"
	var save: SaveGame = ResourceLoader.load(file_path, "", ResourceLoader.CACHE_MODE_IGNORE)
	
	# 把存档数据暂存，等新场景就绪后取用
	SaveManager.pending_load_data = save.game_data
	
	if not save.scene_path.is_empty():
		get_tree().change_scene_to_file(save.scene_path)
	else:
		get_tree().change_scene_to_file("res://scenes/剧情/interview.tscn")


func _on_debug_phase_02_task_02_pressed() -> void:
	get_tree().change_scene_to_file(DEBUG_PHASE_02_TASK_02_SCENE)

extends Control

@onready var background: TextureRect = $"背景"
@onready var airship: TextureRect = $"飞艇"
@onready var midground_1: TextureRect = $"中景"
@onready var midground_2: TextureRect = $"中景2"
@onready var foreground_1: TextureRect = $"前景"
@onready var foreground_2: TextureRect = $"前景2"

@onready var title_glow: TextureRect = $"标题光晕"
@onready var title: TextureRect = $"标题"
@onready var button_panel: Control = $"按钮"
@onready var button_frame: TextureRect = $"按钮/按键框"
@onready var button_frame_glow: TextureRect = $"按钮/按键框光晕"
@onready var continue_button: TextureButton = $"按钮/continue2"
@onready var quit_button: TextureButton = $"按钮/quit2"
@onready var start_button: TextureButton = $"按钮/start2"

@onready var start_sound: AudioStreamPlayer2D = $"按钮/start2/AudioStreamPlayer2D"
@onready var quit_sound: AudioStreamPlayer2D = $"按钮/quit2/AudioStreamPlayer2D"
@onready var ui_sound: AudioStreamPlayer = $UISound
@onready var intro_veil: ColorRect = $IntroVeil
@onready var quit_fade: ColorRect = $QuitFade

@export var midground_speed := 15.0
@export var foreground_speed := 35.0
@export_range(0.5, 1.5, 0.05) var intro_duration := 0.8

var is_transitioning := false
var menu_ready := false
var layers_ready := false
var ambient_time := 0.0
var midground_width := 1.0
var foreground_width := 1.0

var airship_base_position: Vector2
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
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	quit_fade.visible = false
	quit_fade.modulate.a = 0.0
	start_button.disabled = true
	quit_button.disabled = true
	continue_button.disabled = true
	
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

	# 让两组城市层首尾衔接，形成持续而稳定的视差运动。
	midground_width = maxf(midground_1.size.x, 1.0)
	foreground_width = maxf(foreground_1.size.x, 1.0)
	midground_1.position.x = 0.0
	midground_2.position.x = midground_width
	foreground_1.position.x = 0.0
	foreground_2.position.x = foreground_width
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

	# 天空中的飞艇和标题使用不同频率，避免整张界面机械地一起移动。
	airship.position = airship_base_position + Vector2(
		sin(ambient_time * 0.34) * 4.0,
		slow_wave * 4.0
	)
	title.position = title_base_position + Vector2(0.0, slow_wave * 1.8)
	title.scale = title_base_scale * (1.0 + soft_pulse * 0.004)

	title_glow.position = title_glow_base_position + Vector2(0.0, slow_wave * 1.8)
	title_glow.scale = title_glow_base_scale * (1.012 + soft_pulse * 0.012)
	title_glow.modulate.a = title_glow_base_modulate.a * (0.7 + soft_pulse * 0.3)

	#button_frame_glow.position = frame_glow_base_position
	#button_frame_glow.scale = frame_glow_base_scale * (1.0 + soft_pulse * 0.006)
	#button_frame_glow.modulate.a = frame_glow_base_modulate.a * (0.65 + soft_pulse * 0.35)

	background.self_modulate = Color(
		1.0,
		0.99 + soft_pulse * 0.01,
		0.99 + soft_pulse * 0.01,
		1.0
	)


func _scroll_city_layers(delta: float) -> void:
	var midground_movement := midground_speed * delta
	midground_1.position.x -= midground_movement
	midground_2.position.x -= midground_movement

	var foreground_movement := foreground_speed * delta
	foreground_1.position.x -= foreground_movement
	foreground_2.position.x -= foreground_movement

	if midground_1.position.x <= -midground_width:
		midground_1.position.x = midground_2.position.x + midground_width
	if midground_2.position.x <= -midground_width:
		midground_2.position.x = midground_1.position.x + midground_width

	if foreground_1.position.x <= -foreground_width:
		foreground_1.position.x = foreground_2.position.x + foreground_width
	if foreground_2.position.x <= -foreground_width:
		foreground_2.position.x = foreground_1.position.x + foreground_width


func _play_intro() -> void:
	await get_tree().process_frame
	_capture_base_transforms()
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

	entrance.tween_property(
		airship,
		"position",
		airship_base_position,
		0.8 * duration_scale
	).set_delay(0.06 * duration_scale).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	entrance.tween_property(
		airship,
		"modulate:a",
		1.0,
		0.45 * duration_scale
	).set_delay(0.06 * duration_scale).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	_animate_title_entrance(entrance, duration_scale)
	#_animate_menu_entrance(entrance, duration_scale)

	await entrance.finished
	intro_veil.visible = false
	_restore_base_transforms()
	menu_ready = true
	start_button.disabled = false
	quit_button.disabled = false
	continue_button.disabled = false


func _capture_base_transforms() -> void:
	airship_base_position = airship.position

	_set_pivot_without_moving(title, title.size * 0.5)
	_set_pivot_without_moving(title_glow, title_glow.size * 0.5)
	title_base_position = title.position
	title_base_scale = title.scale
	title_glow_base_position = title_glow.position
	title_glow_base_scale = title_glow.scale
	title_glow_base_modulate = title_glow.modulate

	#button_frame.pivot_offset = Vector2(556.0, 383.0)
	#button_frame_glow.pivot_offset = Vector2(556.0, 383.0)
	#frame_base_position = button_frame.position
	#frame_base_scale = button_frame.scale
	#frame_glow_base_position = button_frame_glow.position
	#frame_glow_base_scale = button_frame_glow.scale
	#frame_glow_base_modulate = button_frame_glow.modulate

	#for button: TextureButton in _menu_buttons():
		#button_base_positions[button] = button.position
		#button_base_scales[button] = button.scale


func _set_pivot_without_moving(control: Control, new_pivot: Vector2) -> void:
	# Control 改 pivot 时会改变画面位置；先反向补偿，保证原构图不跳动。
	var pivot_delta := new_pivot - control.pivot_offset
	control.position -= pivot_delta * (Vector2.ONE - control.scale)
	control.pivot_offset = new_pivot


func _prepare_intro_state() -> void:
	intro_veil.visible = true
	intro_veil.modulate.a = 1.0

	airship.position = airship_base_position + Vector2(-42.0, -9.0)
	airship.modulate.a = 0.0

	title.position = title_base_position + Vector2(0.0, -30.0)
	title.scale = title_base_scale * 0.72
	title.modulate.a = 0.0
	title_glow.position = title_glow_base_position + Vector2(0.0, -30.0)
	title_glow.scale = title_glow_base_scale * 0.72
	title_glow.modulate.a = 0.0

	#button_frame.position = frame_base_position + Vector2(0.0, 14.0)
	#button_frame.scale = frame_base_scale * 0.94
	#button_frame.modulate.a = 0.0
	#button_frame_glow.position = frame_glow_base_position + Vector2(0.0, 14.0)
	#button_frame_glow.scale = frame_glow_base_scale * 0.94
	#button_frame_glow.modulate.a = 0.0

	#for button: TextureButton in _menu_buttons():
		#button.position = button_base_positions[button] + Vector2(0.0, 18.0)
		#button.scale = button_base_scales[button] * 0.86
		#button.modulate.a = 0.0


func _animate_title_entrance(entrance: Tween, duration_scale: float) -> void:
	var title_delay := 0.16 * duration_scale
	var title_duration := 0.56 * duration_scale

	for title_node: TextureRect in [title_glow, title]:
		var target_position := title_glow_base_position if title_node == title_glow else title_base_position
		var target_scale := title_glow_base_scale if title_node == title_glow else title_base_scale
		var target_alpha := title_glow_base_modulate.a if title_node == title_glow else 1.0

		entrance.tween_property(
			title_node,
			"position",
			target_position,
			title_duration
		).set_delay(title_delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		entrance.tween_property(
			title_node,
			"scale",
			target_scale,
			title_duration
		).set_delay(title_delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		entrance.tween_property(
			title_node,
			"modulate:a",
			target_alpha,
			0.3 * duration_scale
		).set_delay(title_delay).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


#func _animate_menu_entrance(entrance: Tween, duration_scale: float) -> void:
	#var frame_delay := 0.42 * duration_scale
	#for frame: TextureRect in [button_frame_glow, button_frame]:
		#var target_position := frame_glow_base_position if frame == button_frame_glow else frame_base_position
		#var target_scale := frame_glow_base_scale if frame == button_frame_glow else frame_base_scale
		#var target_alpha := frame_glow_base_modulate.a if frame == button_frame_glow else 1.0
#
		#entrance.tween_property(
			#frame,
			#"position",
			#target_position,
			#0.42 * duration_scale
		#).set_delay(frame_delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		#entrance.tween_property(
			#frame,
			#"scale",
			#target_scale,
			#0.42 * duration_scale
		#).set_delay(frame_delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		#entrance.tween_property(
			#frame,
			#"modulate:a",
			#target_alpha,
			#0.28 * duration_scale
		#).set_delay(frame_delay).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
#
	#var buttons := _menu_buttons()
	#for index in buttons.size():
		#var button: TextureButton = buttons[index]
		#var button_delay := (0.5 + index * 0.085) * duration_scale
		#entrance.tween_property(
			#button,
			#"position",
			#button_base_positions[button],
			#0.36 * duration_scale
		#).set_delay(button_delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		#entrance.tween_property(
			#button,
			#"scale",
			#button_base_scales[button],
			#0.36 * duration_scale
		#).set_delay(button_delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		#entrance.tween_property(
			#button,
			#"modulate:a",
			#1.0,
			#0.22 * duration_scale
		#).set_delay(button_delay).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _restore_base_transforms() -> void:
	airship.position = airship_base_position
	airship.modulate.a = 1.0
	title.position = title_base_position
	title.scale = title_base_scale
	title.modulate.a = 1.0
	title_glow.position = title_glow_base_position
	title_glow.scale = title_glow_base_scale
	title_glow.modulate = title_glow_base_modulate
	#button_frame.position = frame_base_position
	#button_frame.scale = frame_base_scale
	#button_frame.modulate.a = 1.0
	#button_frame_glow.position = frame_glow_base_position
	#button_frame_glow.scale = frame_glow_base_scale
	#button_frame_glow.modulate = frame_glow_base_modulate

	#for button: TextureButton in _menu_buttons():
		#button.position = button_base_positions[button]
		#button.scale = button_base_scales[button]
		#button.modulate.a = 1.0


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
	_set_menu_enabled(false)
	start_sound.play()
	await _play_start_exit()

	SceneManager.change_scene(
		"00",
		"res://scenes/剧情/interview.tscn",
		{
			"pattern": "fade",
			"speed": 0.5,
			"color": Color.html("#000000")
		}
	)


func _play_start_exit() -> void:
	intro_veil.color = Color(0.9, 0.97, 1.0, 1.0)
	intro_veil.visible = true
	intro_veil.modulate.a = 0.0

	var exit_tween := create_tween()
	exit_tween.set_parallel(true)
	exit_tween.tween_property(intro_veil, "modulate:a", 0.2, 0.3).set_trans(Tween.TRANS_QUAD)
	exit_tween.tween_property(title, "position", title.position + Vector2(0.0, -16.0), 0.3)
	exit_tween.tween_property(title, "scale", title.scale * 1.06, 0.3).set_trans(Tween.TRANS_BACK)
	exit_tween.tween_property(title, "modulate:a", 0.0, 0.26).set_trans(Tween.TRANS_QUAD)
	exit_tween.tween_property(title_glow, "scale", title_glow.scale * 1.12, 0.3)
	exit_tween.tween_property(title_glow, "modulate:a", 0.0, 0.24)
	exit_tween.tween_property(button_panel, "position", button_panel.position + Vector2(0.0, 18.0), 0.28)
	exit_tween.tween_property(button_panel, "modulate:a", 0.0, 0.24).set_trans(Tween.TRANS_QUAD)
	exit_tween.tween_property(airship, "position", airship.position + Vector2(24.0, -4.0), 0.35)

	await exit_tween.finished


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
	exit_tween.tween_property(title, "position", title.position + Vector2(0.0, 20.0), 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	exit_tween.tween_property(title, "modulate:a", 0.0, 0.34).set_trans(Tween.TRANS_QUAD)
	exit_tween.tween_property(title_glow, "modulate:a", 0.0, 0.3)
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
	_set_menu_enabled(false)
	start_sound.play()
	await _play_start_exit()

	SceneManager.change_scene(
		"00",
		"res://scenes/剧情/interview.tscn",
		{
			"pattern": "fade",
			"speed": 0.5,
			"color": Color.html("#000000")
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
	exit_tween.tween_property(title, "position", title.position + Vector2(0.0, 20.0), 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	exit_tween.tween_property(title, "modulate:a", 0.0, 0.34).set_trans(Tween.TRANS_QUAD)
	exit_tween.tween_property(title_glow, "modulate:a", 0.0, 0.3)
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

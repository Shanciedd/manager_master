extends Node

signal archive_closed

var archive_overlay: Control
var archive_background: ColorRect
var archive_detail_backdrop: TextureRect
var archive_index_root: Control
var archive_detail_root: Control
var archive_back_button: Button
var archive_close_button: Button
var archive_folder_layers: Dictionary = {}
var archive_folder_buttons: Dictionary = {}
var archive_folder_tweens: Dictionary = {}
var archive_detail_layers: Array[TextureRect] = []
var _archive_open := false
var _archive_mode := "index"
var _archive_hover_id := ""
var _archive_unlocked := false
var _archive_prompt_ready := false
var _active_detail_id := ""

const ARCHIVE_BACKGROUND: Texture2D = preload(
	"res://Asset/UI/intro_03_archive/大背景.png"
)
const FOLDER_IDS: Array[String] = ["A", "B", "C", "D", "E"]
const ARCHIVE_FOLDER_TEXTURES := {
	"A": preload("res://Asset/UI/intro_03_archive/人物档案图标A.png"),
	"B": preload("res://Asset/UI/intro_03_archive/人物档案图标B.png"),
	"C": preload("res://Asset/UI/intro_03_archive/人物档案图标C.png"),
	"D": preload("res://Asset/UI/intro_03_archive/人物档案图标D.png"),
	"E": preload("res://Asset/UI/intro_03_archive/人物档案图标E.png")
}
const FOLDER_X: Array[float] = [42.0, 240.0, 438.0, 636.0, 834.0]
const FONT: FontFile = preload("res://Asset/front/1.ttf")
const BASE_SIZE := Vector2(1152.0, 648.0)
const ARCHIVE_DETAIL_PATHS := {
	"A": [
		"res://Asset/UI/intro_03_archive/A-背景.png",
		"res://Asset/UI/intro_03_archive/A-人.png",
		"res://Asset/UI/intro_03_archive/A-字.png"
	],
	"B": [
		"res://Asset/UI/intro_03_archive/B-背景.png",
		"res://Asset/UI/intro_03_archive/B-人.png",
		"res://Asset/UI/intro_03_archive/B-字.png"
	],
	"C": [
		"res://Asset/UI/intro_03_archive/C-背景.png",
		"res://Asset/UI/intro_03_archive/C-人.png",
		"res://Asset/UI/intro_03_archive/C-字.png"
	],
	"D": [
		"res://Asset/UI/intro_03_archive/D-背景.png",
		"res://Asset/UI/intro_03_archive/D-人.png",
		"res://Asset/UI/intro_03_archive/D-字.png"
	],
	"E": [
		"res://Asset/UI/intro_03_archive/E-背景.png",
		"res://Asset/UI/intro_03_archive/E-人.png",
		"res://Asset/UI/intro_03_archive/E-字.png"
	]
}

#构建档案界面
func _build_archive_ui() -> void:
	archive_overlay = Control.new()
	archive_overlay.name = &"ArchiveOverlay"
	archive_overlay.z_index = 600
	archive_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(archive_overlay)
	_full_rect(archive_overlay)

	archive_background = ColorRect.new()
	archive_background.name = &"ArchiveBackground"
	archive_background.color = Color.BLACK
	archive_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	archive_overlay.add_child(archive_background)
	_full_rect(archive_background)

	archive_detail_backdrop = _make_texture_rect(ARCHIVE_BACKGROUND, archive_overlay)
	archive_detail_backdrop.name = &"ArchiveDetailBackdrop"
	archive_detail_backdrop.z_index = 1
	archive_detail_backdrop.hide()

	archive_index_root = Control.new()
	archive_index_root.name = &"ArchiveIndex"
	archive_index_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	archive_overlay.add_child(archive_index_root)
	_full_rect(archive_index_root)

	for index in range(FOLDER_IDS.size()):
		var character_id: String = FOLDER_IDS[index]
		var folder_layer := _make_texture_rect(
			ARCHIVE_FOLDER_TEXTURES[character_id],
			archive_index_root
		)
		folder_layer.name = StringName("Folder%s" % character_id)
		folder_layer.z_index = 10 + index
		folder_layer.pivot_offset = Vector2(FOLDER_X[index] + 138.0, 306.0)
		archive_folder_layers[character_id] = folder_layer

		var hitbox := Button.new()
		hitbox.name = StringName("Hit%s" % character_id)
		hitbox.position = Vector2(FOLDER_X[index], 84.0)
		hitbox.size = Vector2(198.0, 444.0)
		hitbox.flat = true
		hitbox.focus_mode = Control.FOCUS_NONE
		hitbox.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		hitbox.z_index = 120 + index
		hitbox.mouse_entered.connect(_on_folder_hovered.bind(character_id))
		hitbox.mouse_exited.connect(_on_folder_unhovered.bind(character_id))
		hitbox.pressed.connect(_on_folder_pressed.bind(character_id))
		archive_index_root.add_child(hitbox)
		archive_folder_buttons[character_id] = hitbox

	var footer := _make_label(
		"MIMEOW ENTERTAINMENT  ·  INTERNAL USE ONLY  ·  05 FILES",
		Vector2(336.0, 606.0),
		Vector2(480.0, 22.0),
		11,
		Color(1.0, 1.0, 1.0, 0.48)
	)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	archive_index_root.add_child(footer)

	archive_detail_root = Control.new()
	archive_detail_root.name = &"ArchiveDetail"
	archive_detail_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	archive_overlay.add_child(archive_detail_root)
	_full_rect(archive_detail_root)

	archive_close_button = _make_button(
		"关闭  ✕",
		Vector2(1004.0, 20.0),
		Vector2(120.0, 40.0),
		Color("#EF7895")
	)
	archive_close_button.z_index = 210
	archive_close_button.pressed.connect(_close_archive)
	archive_overlay.add_child(archive_close_button)

	archive_back_button = _make_button(
		"←  返回档案",
		Vector2(28.0, 20.0),
		Vector2(138.0, 36.0),
		Color("#5FC7B8")
	)
	archive_back_button.z_index = 210
	archive_back_button.pressed.connect(_back_to_archive_index)
	archive_overlay.add_child(archive_back_button)
	
func _full_rect(control: Control) -> void:
	control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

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

func _make_label(
	text_value: String,
	position_value: Vector2,
	size_value: Vector2,
	font_size: int,
	color_value: Color
) -> Label:
	var label := Label.new()
	label.text = text_value
	label.position = position_value
	label.size = size_value
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color_value)
	return label


func _make_button(
	text_value: String,
	position_value: Vector2,
	size_value: Vector2,
	accent: Color
) -> Button:
	var button := Button.new()
	button.text = text_value
	button.position = position_value
	button.size = size_value
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font", FONT)
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color("#FBFAF7"))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_stylebox_override(
		"normal",
		_panel_style(Color(accent, 0.78), Color(accent.lightened(0.32), 0.50), 9, 1)
	)
	button.add_theme_stylebox_override(
		"hover",
		_panel_style(Color(accent.lightened(0.10), 0.96), Color(accent.lightened(0.42), 0.90), 9, 1)
	)
	button.add_theme_stylebox_override(
		"pressed",
		_panel_style(Color(accent.darkened(0.13), 1.0), Color(accent.lightened(0.25), 0.90), 9, 1)
	)
	return button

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

func _on_folder_pressed(character_id: String) -> void:
	if _archive_mode != "index":
		return
	_open_archive_detail(character_id)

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
		layer.z_index = 10 + index
		button.disabled = false

		var return_tween := create_tween()
		return_tween.set_parallel(true)
		return_tween.set_trans(Tween.TRANS_BACK)
		return_tween.set_ease(Tween.EASE_OUT)
		return_tween.tween_property(layer, "position", Vector2.ZERO, 0.42).set_delay(float(index) * 0.045)
		return_tween.tween_property(layer, "scale", Vector2.ONE, 0.42).set_delay(float(index) * 0.045)
		return_tween.tween_property(layer, "modulate:a", 1.0, 0.24).set_delay(float(index) * 0.045)
		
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

		layer.z_index = 80 if index == selected_index else 10 + index
		var tween := create_tween()
		tween.set_parallel(true)
		tween.set_trans(Tween.TRANS_EXPO)
		tween.set_ease(Tween.EASE_OUT)
		tween.tween_property(layer, "position", target_position, 0.30)
		tween.tween_property(layer, "scale", target_scale, 0.30)
		tween.tween_property(layer, "modulate:a", target_alpha, 0.22)
		archive_folder_tweens[character_id] = tween	
		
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
	
func _clear_archive_detail() -> void:
	for layer in archive_detail_layers:
		if is_instance_valid(layer):
			layer.queue_free()
	archive_detail_layers.clear()
	_active_detail_id = ""

func _create_archive_detail(character_id: String) -> void:
	_clear_archive_detail()
	var paths: Array = ARCHIVE_DETAIL_PATHS[character_id]
	for path_value in paths:
		var texture := load(String(path_value)) as Texture2D
		var layer := _make_texture_rect(texture, archive_detail_root)
		layer.name = StringName("Detail%s" % archive_detail_layers.size())
		layer.z_index = 20 + archive_detail_layers.size()
		archive_detail_layers.append(layer)
	

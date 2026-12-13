extends TextureButton

@export_range(1.0, 1.2, 0.005) var hover_scale := 1.06
@export_range(0.8, 1.0, 0.005) var pressed_scale := 0.94
@export_range(0.0, 10.0, 0.5) var hover_lift := 3.0
@export_range(-5.0, 5.0, 0.05) var hover_rotation_degrees := -0.35
@export_range(-5.0, 5.0, 0.05) var pressed_rotation_degrees := 0.8
@export_range(0.05, 0.4, 0.01) var animation_speed := 0.14

var original_scale: Vector2
var original_position: Vector2
var original_rotation: float
var effect_tween: Tween
var is_hovered := false
var is_focused := false
var is_pressed := false


func _ready() -> void:
	_prepare_click_mask_and_pivot()

	original_scale = scale
	original_position = position
	original_rotation = rotation

	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	button_down.connect(_on_button_down)
	button_up.connect(_on_button_up)
	focus_entered.connect(_on_focus_entered)
	focus_exited.connect(_on_focus_exited)


func _prepare_click_mask_and_pivot() -> void:
	if texture_normal == null:
		return

	var bitmap := texture_click_mask

	# 如果还没有 Click Mask，就根据透明区域自动生成
	if bitmap == null:
		bitmap = BitMap.new()
		bitmap.create_from_image_alpha(
			texture_normal.get_image(),
			0.1
		)
		texture_click_mask = bitmap

	var bitmap_size := bitmap.get_size()

	var min_x := bitmap_size.x
	var min_y := bitmap_size.y
	var max_x := -1
	var max_y := -1

	# 找到按钮实际图案的边界
	for y in range(bitmap_size.y):
		for x in range(bitmap_size.x):
			if bitmap.get_bit(x, y):
				min_x = min(min_x, x)
				min_y = min(min_y, y)
				max_x = max(max_x, x)
				max_y = max(max_y, y)

	# 贴图大部分区域是透明的，把动效中心放到真正的按钮图案上。
	if max_x >= min_x and max_y >= min_y:
		var texture_pivot := Vector2(
			(min_x + max_x + 1) * 0.5,
			(min_y + max_y + 1) * 0.5
		)
		pivot_offset = texture_pivot * size / Vector2(bitmap_size)


func _animate_feedback(
	target_scale: Vector2,
	target_position: Vector2,
	target_rotation: float,
	target_tint: Color
) -> void:
	if effect_tween != null and effect_tween.is_valid():
		effect_tween.kill()

	effect_tween = create_tween()
	effect_tween.set_parallel(true)
	effect_tween.set_trans(Tween.TRANS_BACK)
	effect_tween.set_ease(Tween.EASE_OUT)
	effect_tween.tween_property(self, "scale", target_scale, animation_speed)
	effect_tween.tween_property(self, "position", target_position, animation_speed)
	effect_tween.tween_property(self, "rotation", target_rotation, animation_speed)
	effect_tween.tween_property(
		self,
		"self_modulate",
		target_tint,
		animation_speed * 0.75
	).set_trans(Tween.TRANS_QUAD)


func _refresh_feedback() -> void:
	if is_pressed:
		_animate_feedback(
			original_scale * pressed_scale,
			original_position + Vector2(0.0, 2.0),
			original_rotation + deg_to_rad(pressed_rotation_degrees),
			Color(0.96, 0.96, 0.96, 1.0)
		)
	elif is_hovered or is_focused:
		_animate_feedback(
			original_scale * hover_scale,
			original_position + Vector2(0.0, -hover_lift),
			original_rotation + deg_to_rad(hover_rotation_degrees),
			Color(1.08, 1.08, 1.08, 1.0)
		)
	else:
		_animate_feedback(
			original_scale,
			original_position,
			original_rotation,
			Color.WHITE
		)


func _on_mouse_entered() -> void:
	is_hovered = true
	_refresh_feedback()


func _on_mouse_exited() -> void:
	is_hovered = false
	_refresh_feedback()


func _on_button_down() -> void:
	is_pressed = true
	_refresh_feedback()


func _on_button_up() -> void:
	is_pressed = false
	_refresh_feedback()


func _on_focus_entered() -> void:
	is_focused = true
	_refresh_feedback()


func _on_focus_exited() -> void:
	is_focused = false
	_refresh_feedback()

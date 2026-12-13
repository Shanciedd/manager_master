extends TextureButton

## 源贴图中真正可见内容的像素范围。用于未裁边大图，避免透明区参与命中。
@export var source_content_rect := Rect2()
## 在最终显示尺寸上增加少量容错，使小图标更容易点中。
@export_range(0.0, 24.0, 1.0) var hotspot_padding := 6.0


func _has_point(point: Vector2) -> bool:
	var texture := texture_normal
	if texture == null or source_content_rect.size == Vector2.ZERO:
		return Rect2(Vector2.ZERO, size).has_point(point)
	var texture_size := Vector2(texture.get_size())
	if texture_size.x <= 0.0 or texture_size.y <= 0.0:
		return Rect2(Vector2.ZERO, size).has_point(point)
	# 本场景两枚图标都使用 KEEP_ASPECT_CENTERED；按相同规则把源图有效区映射到节点。
	var display_scale := minf(size.x / texture_size.x, size.y / texture_size.y)
	var displayed_size := texture_size * display_scale
	var displayed_origin := (size - displayed_size) * 0.5
	var hotspot := Rect2(
		displayed_origin + source_content_rect.position * display_scale,
		source_content_rect.size * display_scale
	).grow(hotspot_padding)
	return hotspot.has_point(point)

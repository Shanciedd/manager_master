extends Node

## 全项目统一的显示基准。所有剧情和 UI 都按 1152×648（16:9）制作。
const DESIGN_SIZE := Vector2i(1152, 648)
const MATTE_COLOR := Color("#1E1E23")


func _enter_tree() -> void:
	var root_window := get_tree().root
	root_window.content_scale_size = DESIGN_SIZE
	root_window.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root_window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	RenderingServer.set_default_clear_color(MATTE_COLOR)

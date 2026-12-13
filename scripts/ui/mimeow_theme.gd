extends RefCounted

## 标题和演出共享的字体、排版与焦点。
const INK := Color("#24243b")
const PLUM := Color("#575771")
const LILAC := Color("#e4e4f4")
const PAPER := Color("#faf9ff")
const MINT := Color("#c5d6ff")
const PINK := Color("#e6d5fa")
const LEMON := Color("#e9e9ff")
static var _fonts := {}

static func face(weight := 500) -> Font:
	if not _fonts.has(weight):
		var font := SystemFont.new()
		font.font_names = PackedStringArray(["Hiragino Sans GB", "PingFang SC", "Microsoft YaHei", "Noto Sans CJK SC", "Arial"])
		font.font_weight = weight
		font.fallbacks = [preload("res://Asset/front/1.ttf")]
		_fonts[weight] = font
	return _fonts[weight]

static func box(fill: Color, edge := INK, width := 2, shadow := 0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(width)
	style.set_corner_radius_all(12)
	style.anti_aliasing = true
	style.shadow_color = Color("#27254417")
	style.shadow_size = 0 if shadow == 0 else 12
	style.shadow_offset = Vector2(0, shadow) if shadow != 0 else Vector2.ZERO
	return style

static func panel(parent: Control, rect: Rect2, color := PAPER, edge := INK, shadow := 4) -> Panel:
	var node := Panel.new()
	node.position = rect.position
	node.size = rect.size
	node.add_theme_stylebox_override("panel", box(color, Color(edge, .10), 1, shadow))
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)
	return node

static func label(parent: Control, rect: Rect2, value: String, px: int, ink := INK, center := false, wrap := false) -> Label:
	var node := Label.new()
	node.position = rect.position
	node.size = rect.size
	node.text = value
	node.add_theme_font_override("font", face(400 if wrap else (600 if px > 22 else 500)))
	node.add_theme_font_size_override("font_size", px)
	node.add_theme_color_override("font_color", ink)
	if wrap:
		node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		node.add_theme_constant_override("line_spacing", 5)
	if center:
		node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)
	return node

static func button(parent: Control, rect: Rect2, value: String, callback: Callable, fill := PAPER, px := 21) -> Button:
	var node := Button.new()
	node.position = rect.position
	node.size = rect.size
	node.text = value
	node.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	node.add_theme_font_override("font", face(500))
	node.add_theme_font_size_override("font_size", px)
	for key in ["font_color", "font_pressed_color", "font_hover_color", "font_focus_color"]:
		node.add_theme_color_override(key, INK)
	node.add_theme_color_override("font_disabled_color", Color("#8b8da4"))
	node.add_theme_stylebox_override("normal", box(fill, Color("#817fa33d"), 1, 3))
	node.add_theme_stylebox_override("hover", box(LEMON, Color("#9898cc"), 1, 4))
	node.add_theme_stylebox_override("pressed", box(PINK, Color("#aaa5d5"), 1))
	node.add_theme_stylebox_override("disabled", box(Color("#ffffff55"), Color("#888aab24"),1))
	var focus := box(Color.TRANSPARENT, Color("#928ad9"), 2)
	focus.set_expand_margin_all(2.0)
	node.add_theme_stylebox_override("focus", focus)
	node.pressed.connect(callback)
	parent.add_child(node)
	return node

static func primary(node: Button) -> Button:
	for key in ["font_color","font_hover_color","font_focus_color","font_pressed_color"]:
		node.add_theme_color_override(key,PAPER)
	node.add_theme_stylebox_override("normal",box(INK,INK,0,5))
	node.add_theme_stylebox_override("hover",box(Color("#515281"),INK,0,6))
	node.add_theme_stylebox_override("pressed",box(PLUM,INK,0))
	return node


static func toggle(node: Button) -> void:
	node.add_theme_font_override("font",face())
	node.add_theme_font_size_override("font_size",15)
	for key in ["font_color","font_hover_color","font_focus_color"]:
		node.add_theme_color_override(key,INK)
	for key in ["font_pressed_color","font_hover_pressed_color"]:
		node.add_theme_color_override(key,PAPER)
	node.add_theme_stylebox_override("normal", box(Color("#eeeefa"),INK,0))
	node.add_theme_stylebox_override("hover", box(LILAC,INK,0))
	node.add_theme_stylebox_override("pressed", box(INK,INK,0))
	node.add_theme_stylebox_override("hover_pressed",box(PLUM,INK,0))

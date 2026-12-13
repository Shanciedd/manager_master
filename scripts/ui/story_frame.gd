extends Control

## 剧情框与文字同处演出的 1152 × 648 画布，沿用原节点的显隐、淡入和翻页时序。
const UI := preload("res://scripts/ui/mimeow_theme.gd")
const BOTTOM := 602.0
const ACCENT := Color("#7d7ac1")
const TEXT := Color("#22253f")
var body: RichTextLabel
var speaker: Label
var hint: Label
var paper: StyleBoxFlat
var content_height := -1
var show_cue := false
var mark := ACCENT

static func standalone_hint(cue: Label) -> void:
	cue.text = "继续  ›"
	cue.add_theme_font_override("font", UI.face(500))
	cue.add_theme_font_size_override("font_size", 15)
	cue.add_theme_constant_override("outline_size", 0)
	cue.mouse_filter = Control.MOUSE_FILTER_IGNORE

static func pair(narration: TextureRect, prose: RichTextLabel, dialogue: TextureRect,
		speech: RichTextLabel, name_tag: Label, cue: Label, host: Node, advance: Callable) -> void:
	var reader := preload("res://scripts/ui/story_reader.gd").new()
	reader.pages.append(attach(narration, prose, cue))
	reader.pages.append(attach(dialogue, speech, cue, name_tag))
	reader.advance = advance
	host.add_child(reader)

static func attach(art: TextureRect, copy: RichTextLabel, cue: Label, name_tag: Label = null) -> Control:
	art.texture = null
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var frame := new()
	frame.name = "StoryFrame"
	frame.body = copy
	frame.speaker = name_tag
	frame.hint = cue
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.add_child(frame)
	art.move_child(frame, 0)
	return frame

func _ready() -> void:
	paper = UI.box(Color("#fafafff5"), Color("#ffffffd0"), 1, 6)
	paper.set_corner_radius_all(17)
	paper.shadow_size = 20
	paper.shadow_color = Color("#171c431f")
	body.set_anchors_preset(PRESET_TOP_LEFT)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.fit_content = false
	body.scroll_active = false
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# 先排整页再逐字揭示，中文独白使用直立字形。
	body.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	for face in ["normal", "italics", "bold", "bold_italics"]:
		body.add_theme_font_override(face + "_font", UI.face(600 if face.begins_with("bold") else 400))
		body.add_theme_font_size_override(face + "_font_size", 20)
	body.add_theme_color_override("default_color", TEXT)
	body.add_theme_constant_override("line_separation", 7)
	body.add_theme_constant_override("outline_size", 0)
	body.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	body.size = Vector2(650, 156)
	if speaker:
		speaker.set_anchors_preset(PRESET_TOP_LEFT)
		speaker.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		speaker.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		speaker.add_theme_font_override("font", UI.face(600))
		speaker.add_theme_font_size_override("font_size", 17)
		speaker.add_theme_constant_override("outline_size", 0)
		speaker.size = Vector2(620, 26)
		speaker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# 原来的提示节点仍接收各段剧情的显示信号，箭头随排版定位。
	if hint:
		hint.self_modulate.a = 0
		hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	visibility_changed.connect(_refresh)
	_refresh()

func _process(_delta: float) -> void:
	if is_visible_in_tree():
		_refresh()

func _refresh() -> void:
	if not is_visible_in_tree() or not body.is_visible_in_tree():
		content_height = -1
		return
	var h := maxi(body.get_content_height(), 28)
	var ready_to_turn := hint == null or hint.is_visible_in_tree()
	var tint := speaker.get_theme_color("font_color") if speaker else ACCENT
	if content_height == h and show_cue == ready_to_turn and tint == mark and body.position.x == position.x + 62:
		return
	content_height = h
	show_cue = ready_to_turn
	mark = tint
	var pad := 28.0
	var header := 34.0 if speaker else 0.0
	var height := h + pad * 2 + header
	var left := 249.0 if speaker else 190.0
	position = Vector2(left, BOTTOM - height)
	size = Vector2(772, height)
	body.position = position + Vector2(62, pad + header + 3)
	body.size = Vector2(650, h + 2)
	if speaker:
		speaker.position = position + Vector2(62, pad - 2)
	queue_redraw()

func _draw() -> void:
	draw_style_box(paper, Rect2(Vector2.ZERO, size))
	spark(self, Vector2(34, 39 if speaker else 42), 8, mark)
	if show_cue:
		var p := Vector2(size.x - 33, size.y - 42)
		draw_polyline(PackedVector2Array([p + Vector2(-6, -3), p + Vector2(0, 3), p + Vector2(6, -3)]), ACCENT, 1.35, true)

static func spark(canvas: CanvasItem, center: Vector2, radius: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 48:
		var angle := TAU * i / 48.0
		var x := cos(angle)
		var y := sin(angle)
		points.append(center + Vector2(x * absf(x), y * absf(y)) * radius * (1.0 - .47 * absf(sin(2.0 * angle))))
	canvas.draw_colored_polygon(points, color)
	points.append(points[0])
	canvas.draw_polyline(points, color, .85, true)

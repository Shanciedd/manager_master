extends Control

const UI := preload("res://scripts/ui/mimeow_theme.gd")
const Frame := preload("res://scripts/ui/story_frame.gd")
const MIN_WIDTH := 474.0
const SPACE := 172.0
const FONT_SIZE := 19
const HOLD := .16
const GAP := 14.0
const BUTTON_HEIGHT := 58.0
@onready var card: Panel = $"选项卡"
@onready var prompt: Label = $"选项卡/提示文案"
var layouts: Array[Control] = []
var current: Array[Button] = []
var selected: Button
var hover_sound := AudioStreamPlayer.new()
var confirm_sound := AudioStreamPlayer.new()
var idle := 0.0
var focus_strength := {}
var entering: Tween

func _ready() -> void:
	hover_sound.stream = preload("res://Asset/audio/hover.mp3")
	hover_sound.volume_db = -24
	add_child(hover_sound)
	confirm_sound.stream = preload("res://Asset/audio/ui_button.mp3")
	confirm_sound.volume_db = -17
	add_child(confirm_sound)
	card.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	card.draw.connect(_draw_mark)
	prompt.add_theme_font_override("font", UI.face(500))
	prompt.add_theme_font_size_override("font_size", 23)
	prompt.add_theme_color_override("font_color", Color.WHITE)
	prompt.add_theme_constant_override("line_spacing", 5)
	prompt.add_theme_color_override("font_shadow_color", Color("#0f10234d"))
	prompt.add_theme_constant_override("shadow_offset_y", 2)
	for layer in [$"选项卡/单选项布局", $"选项卡/双选项布局", $"选项卡/三选项布局"]:
		layouts.append(layer)
		layer.visibility_changed.connect(_arrange)
		for option in layer.get_children():
			_skin(option)
	visibility_changed.connect(_arrange)
	resized.connect(_arrange)
	_arrange()

func _skin(option: Button) -> void:
	option.add_theme_font_override("font", UI.face(500))
	option.add_theme_font_size_override("font_size", 19)
	option.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	option.autowrap_mode = TextServer.AUTOWRAP_OFF
	option.mouse_entered.connect(_hover.bind(option))
	option.focus_entered.connect(_hover.bind(option))
	option.pressed.connect(_confirm.bind(option))
	focus_strength[option] = 0.0
	for key in ["font_color", "font_hover_color", "font_focus_color"]:
		option.add_theme_color_override(key, UI.INK)
	for key in ["font_pressed_color", "font_hover_pressed_color"]:
		option.add_theme_color_override(key, Color.WHITE)
	var fills := {"normal":"#fafaffef", "hover":"#f8f8ff", "pressed":"#49477b", "hover_pressed":"#565393"}
	for state in fills:
		var style := UI.box(Color(fills[state]), Color("#ffffff9c"), 1, 3)
		style.set_corner_radius_all(13)
		style.content_margin_left = 79
		style.content_margin_right = 79
		style.content_margin_top = 4
		style.content_margin_bottom = 4
		option.add_theme_stylebox_override(state, style)
	var focus := UI.box(Color.TRANSPARENT, Color("#e8e6ff"), 1)
	focus.set_corner_radius_all(16)
	focus.set_expand_margin_all(4)
	option.add_theme_stylebox_override("focus", focus)
	option.draw.connect(_draw_option.bind(option))

func _arrange() -> void:
	current.clear()
	selected = null
	if not is_visible_in_tree():
		return
	for layer in layouts:
		if not layer.visible:
			continue
		for item in layer.get_children():
			if item is Button and item.visible:
				current.append(item)
		if current.is_empty():
			continue
		# 以最长的一项定整组行宽，编号、正文与音轨各自留白。
		var px := FONT_SIZE
		var available := size.x - 96.0
		while px > 16 and _required_width(px) > available:
			px -= 1
		var width := maxf(MIN_WIDTH, _required_width(px))
		var card_width := maxf(700.0, width)
		var y := 0.0
		for button in current:
			button.add_theme_font_size_override("font_size", px)
			button.mouse_filter = MOUSE_FILTER_STOP
			button.position = Vector2(0, y)
			button.size = Vector2(width, BUTTON_HEIGHT)
			button.pivot_offset = button.size * .5
			button.scale = Vector2.ONE
			button.modulate = Color.WHITE
			focus_strength[button] = 0.0
			y += BUTTON_HEIGHT + GAP
		var title := UI.face().get_multiline_string_size(
			prompt.text, HORIZONTAL_ALIGNMENT_CENTER, card_width - 20, 23)
		var heading := maxf(40, ceilf(title.y) + 10)
		prompt.position = Vector2(10, 30)
		prompt.size = Vector2(card_width - 20, heading)
		layer.position = Vector2((card_width - width) * .5, heading + 61)
		layer.size = Vector2(width, y - GAP)
		card.size = Vector2(card_width, layer.position.y + layer.size.y)
		card.position = ((size - card.size) * .5 - Vector2(0, 9)).round()
		# 为将来的超长自定义选项兜底，始终完整显示同一行。
		card.pivot_offset = card.size * .5
		card.scale = Vector2.ONE * minf(1.0, available / width)
		card.queue_redraw()
		_enter()
		break

func _required_width(px: int) -> float:
	var longest := 0.0
	for button in current:
		var length := UI.face().get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		longest = maxf(longest, length)
	return ceilf((longest + SPACE) / 2.0) * 2.0

func _enter() -> void:
	get_tree().call_group("story_readers", "pause_auto")
	if entering and entering.is_valid():
		entering.kill()
	idle = 0
	entering = create_tween().set_parallel(true)
	entering.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	for i in current.size():
		var button := current[i]
		var y := button.position.y
		button.position.y += 11
		entering.tween_property(button, "position:y", y, .22).set_delay(i * .035)

func _hover(button: Button) -> void:
	if idle > .25 and selected == null and not hover_sound.playing:
		hover_sound.pitch_scale = .96 + button.get_index() * .06
		hover_sound.play()

func _confirm(button: Button) -> void:
	if selected != null:
		return
	selected = button
	confirm_sound.play()
	var tween := create_tween().set_parallel(true)
	for option in current:
		option.release_focus()
		option.set_pressed_no_signal(option == selected)
		option.mouse_filter = MOUSE_FILTER_IGNORE
		if option == selected:
			option.scale = Vector2.ONE * .984
			tween.tween_property(option, "scale", Vector2.ONE, HOLD)
		else:
			tween.tween_property(option, "modulate:a", .4, HOLD)

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	idle += delta
	if selected != null:
		return
	for option in current:
		var active := option.is_hovered() or option.has_focus()
		var strength := move_toward(float(focus_strength[option]), 1.0 if active else 0.0, delta * 6.5)
		if strength > 0 or focus_strength[option] != strength:
			option.scale = Vector2.ONE * (1.0 + strength * .014)
			focus_strength[option] = strength
			option.queue_redraw()

func _draw_mark() -> void:
	var x := card.size.x * .5
	Frame.spark(card, Vector2(x, 7), 9, Color("#f1f0ff"))
	for side in [-1, 1]:
		card.draw_line(Vector2(x + side*20, 7), Vector2(x + side*63, 7), Color("#e6e5ff91"), 1, true)

func _draw_option(button: Button) -> void:
	var y := button.size.y * .5
	var ink := Color("#66698f") if not button.button_pressed else Color("#edecff")
	var font := UI.face()
	var origin := Vector2(0, y + (font.get_ascent(14) - font.get_descent(14)) * .5)
	button.draw_string(font, origin, "%02d" % (button.get_index() + 1),
		HORIZONTAL_ALIGNMENT_CENTER, 61, 14, ink)
	button.draw_line(Vector2(61,y-8), Vector2(61,y+8), Color(ink, .21), 1, true)
	var intensity := float(focus_strength[button])
	var center := Vector2(button.size.x - 37, y)
	if button == selected:
		Frame.spark(button, center, 8, Color.WHITE)
		return
	var lengths := [3.0, 6.0, 9.0, 5.0, 3.0]
	for i in lengths.size():
		var h := float(lengths[i]) * (.6 + intensity * (.4 + .45 * sin(idle * 12 + i * 1.7)))
		var color := ink.lerp(Color("#7365d6"), intensity)
		button.draw_rect(Rect2(center.x + (i - 2) * 4.0, y - h, 1.65, h * 2.0), color)

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or current.is_empty() or selected != null:
		return
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.alt_pressed or event.meta_pressed or event.ctrl_pressed:
		return
	var index := int(event.keycode) - KEY_1
	if index >= 0 and index < current.size():
		var option := current[index]
		if option.mouse_filter != Control.MOUSE_FILTER_IGNORE and not option.disabled:
			get_viewport().set_input_as_handled()
			option.pressed.emit()
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("ui_up"):
		var active := current.find(get_viewport().gui_get_focus_owner())
		var down := event.is_action_pressed("ui_down")
		var next := (active + 1) % current.size() if down else (current.size() - 1 if active < 1 else active - 1)
		current[next].grab_focus()
		get_viewport().set_input_as_handled()

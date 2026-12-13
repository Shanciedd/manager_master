extends CanvasLayer

## 只响应已读完的主线文本。打字、选项、电话和任务仍由各场景处理。
const Stage := preload("res://scripts/ui/memory_stage.gd")
const UI := preload("res://scripts/ui/mimeow_theme.gd")
const LOG_KEY := "story_reading_log"
const INK := Color("#24233cf2")
const PALE := Color("#cbd0ff")
const DOCK := Rect2(514, 608, 124, 34)
var pages: Array[Control] = []
var advance: Callable
var dock: Panel
var history: ColorRect
var stage: Control
var scroll: ScrollContainer
var drag := false
var active: Control
var line := ""
var auto := false
var remaining := 0.0
var dock_timer := 0.0
var concealed := {}

func _ready() -> void:
	name = "StoryReader"
	layer = 68
	add_to_group("story_readers")
	dock = Panel.new()
	dock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dock.position = DOCK.position
	dock.size = DOCK.size
	dock.add_theme_stylebox_override("panel", UI.box(INK, Color("#ffffff33"), 1, 2))
	dock.draw.connect(_draw_controls)
	add_child(dock)
	dock.hide()

func _process(delta: float) -> void:
	if is_instance_valid(history) or not concealed.is_empty():
		return
	var page: Control = null
	for item in pages:
		if item.is_visible_in_tree() and item.body.is_visible_in_tree() and item.hint.is_visible_in_tree():
			if item.body.visible_characters < 0 or item.body.visible_characters >= item.body.get_total_character_count():
				page = item
				break
	if page == null or page.body.text.is_empty():
		dock.hide()
		active = null
		return
	var copy: String = page.body.get_parsed_text().strip_edges()
	if active != page or copy != line:
		active = page
		line = copy
		var author := "" if page.speaker == null else String(page.speaker.text)
		_record(author, copy)
		_reset_timer()
	dock_timer = maxf(0, dock_timer - delta)
	dock.visible = dock_timer > 0
	if dock.visible:
		dock.queue_redraw()
	if auto and get_window().has_focus():
		remaining -= delta
		if remaining <= 0 and advance.is_valid():
			_reset_timer()
			advance.call()

func _record(author: String, copy: String) -> void:
	if copy.is_empty():
		return
	var log: Array = GameState.variables.get(LOG_KEY, [])
	var entry := [author, copy]
	if not log.is_empty() and log.back() == entry:
		return
	log.append(entry)
	if log.size() > 80:
		log.pop_front()
	GameState.variables[LOG_KEY] = log

func _reset_timer() -> void:
	var pauses := line.count("。") + line.count("？") + line.count("！") + line.count("……")
	remaining = clampf(.95 + line.length() * .118 + pauses * .22, 1.45, 14.0)

func pause_auto() -> void:
	auto = false
	_reset_timer()

func _toggle_auto() -> void:
	auto = not auto
	dock_timer = 1.8
	_reset_timer()

func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	var click := event as InputEventMouseButton
	var pressed := key != null and key.pressed and not key.echo
	var vp := get_viewport()
	if is_instance_valid(history):
		if drag and event is InputEventMouseMotion:
			scroll.scroll_vertical -= roundi(event.relative.y)
			vp.set_input_as_handled()
			return
		if click and not click.pressed:
			drag = false
		if pressed:
			if key.keycode in [KEY_ESCAPE, KEY_L, KEY_SPACE, KEY_ENTER]:
				_close_history()
			vp.set_input_as_handled()
		elif click and click.pressed and click.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			if click.button_index == MOUSE_BUTTON_RIGHT or click.position.x < 408 or Rect2(1055,18,70,64).has_point(click.position):
				_close_history()
			elif click.position.y > 424:
				stage.tap(click.position)
			elif click.position.y > 96:
				drag = true
			vp.set_input_as_handled()
		return
	if not concealed.is_empty():
		if pressed or (click and click.pressed):
			_reveal()
		vp.set_input_as_handled()
		return
	if active == null or not active.is_visible_in_tree() or not active.hint.is_visible_in_tree():
		return
	if event is InputEventMouseMotion:
		if event.position.y > 600:
			dock_timer = 2.0
		return
	if pressed and not (key.ctrl_pressed or key.meta_pressed or key.alt_pressed):
		match key.keycode:
			KEY_A: _toggle_auto()
			KEY_L: _open_history()
			KEY_H: _conceal()
			KEY_ESCAPE: pause_auto()
			_:
				if key.keycode in [KEY_SPACE, KEY_ENTER]:
					pause_auto()
				return
		vp.set_input_as_handled()
	if click and click.pressed:
		if click.button_index == MOUSE_BUTTON_RIGHT:
			dock_timer = 3.0 if dock_timer <= 0 else 0.0
		elif click.button_index == MOUSE_BUTTON_WHEEL_UP:
			_open_history()
		elif click.button_index == MOUSE_BUTTON_LEFT and dock.visible and DOCK.has_point(click.position):
			match _slot(click.position):
				0: _open_history()
				1: _toggle_auto()
				2: _conceal()
		else:
			if click.button_index == MOUSE_BUTTON_LEFT:
				pause_auto()
			return
		vp.set_input_as_handled()

func _slot(pos: Vector2) -> int:
	return clampi(int((pos.x - DOCK.position.x) / (DOCK.size.x / 3.0)), 0, 2)

func _draw_controls() -> void:
	var mouse := get_viewport().get_mouse_position()
	var hover := _slot(mouse) if DOCK.has_point(mouse) else -1
	if hover >= 0:
		dock.draw_circle(Vector2(21 + 41 * hover, 17), 14, Color("#ffffff24"), true, -1, true)
	for i in 3:
		dock.draw_line(Vector2(14,12 + i*5), Vector2(25 if i == 2 else 28,12 + i*5), PALE, 1.1, true)
	if auto:
		for x in [59, 65]:
			dock.draw_line(Vector2(x,11), Vector2(x,23), Color.WHITE, 2, true)
	else:
		dock.draw_colored_polygon(PackedVector2Array([Vector2(58,10), Vector2(69,17), Vector2(58,24)]), Color.WHITE)
	for side in [-1,1]:
		var arc := PackedVector2Array()
		for i in 17:
			arc.append(Vector2(94+i, 17+side*5*sin(i*PI/16.0)))
		dock.draw_polyline(arc, PALE, 1.0, true)
	dock.draw_circle(Vector2(102,17), 2.2, PALE, true, -1, true)

func _conceal() -> void:
	pause_auto()
	dock.hide()
	dock_timer = 0
	for item in [active, active.body, active.speaker]:
		if item != null:
			concealed[item] = item.self_modulate
			item.self_modulate.a = 0.0

func _reveal() -> void:
	for item in concealed:
		if is_instance_valid(item):
			item.self_modulate = concealed[item]
	concealed.clear()

func _open_history() -> void:
	_conceal()
	history = ColorRect.new()
	history.size = Vector2(1152,648)
	history.color = Color("#19193588")
	add_child(history)
	var sheet := UI.panel(history, Rect2(408,0,744,648), UI.PAPER, Color.TRANSPARENT, 0)
	sheet.draw.connect(_letterhead.bind(sheet))
	UI.label(sheet, Rect2(100,24,280,48), "剧情回顾", 25)
	UI.label(sheet, Rect2(660,26,44,44), "×", 24, UI.PLUM, true)
	scroll = ScrollContainer.new()
	scroll.position = Vector2(38,100)
	scroll.size = Vector2(682,326)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sheet.add_child(scroll)
	var bar := scroll.get_v_scroll_bar()
	var track := UI.box(Color("#eeeeff"),Color.TRANSPARENT,0)
	track.content_margin_left = 2
	track.content_margin_right = 2
	bar.add_theme_stylebox_override("scroll",track)
	for style in ["grabber","grabber_highlight","grabber_pressed"]:
		var thumb := UI.box(Color("#afa8d8"),Color.TRANSPARENT,0)
		thumb.set_corner_radius_all(2)
		thumb.content_margin_left = 2
		thumb.content_margin_right = 2
		bar.add_theme_stylebox_override(style,thumb)
	var stack := VBoxContainer.new()
	stack.custom_minimum_size.x = 656
	stack.add_theme_constant_override("separation", 8)
	scroll.add_child(stack)
	var log: Array = GameState.variables.get(LOG_KEY, [])
	for entry in log:
		var row := Control.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stack.add_child(row)
		var speaker := String(entry[0])
		var copy := String(entry[1])
		var text_height := UI.face(400).get_multiline_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, 573, 18).y
		var top := 12.0 if speaker.is_empty() else 31.0
		var height := ceilf(text_height * 1.3)
		row.custom_minimum_size = Vector2(656, maxf(54, height+top+14))
		Stage.icon(row, speaker)
		if not speaker.is_empty():
			UI.label(row, Rect2(66,3,575,21), speaker, 15, Color("#635997"))
		UI.label(row, Rect2(66,top,573,height), copy, 18, UI.INK, false, true)
		row.draw.connect(_thread.bind(row, row.get_index() < log.size()-1))
	var edge := GradientTexture2D.new()
	edge.gradient = Gradient.new()
	edge.gradient.colors = PackedColorArray([UI.PAPER, Color(UI.PAPER, 0.)])
	edge.fill_to = Vector2(0,1)
	var mask := TextureRect.new()
	mask.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mask.texture = edge
	mask.size = Vector2(660,18)
	mask.position = scroll.position
	mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sheet.add_child(mask)
	stage = Stage.new()
	sheet.add_child(stage)
	var slide := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	slide.tween_property(sheet, "position:x", 408.0, .22).from(488.0)
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(scroll):
		scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value)

func _letterhead(sheet: Control) -> void:
	var center := Vector2(61,49)
	sheet.draw_circle(center, 22, Color("#363655"), true, -1, true)
	for radius in [12,15,18]:
		sheet.draw_arc(center,radius,0,TAU,48,Color("#676389"),.6,true)
	sheet.draw_circle(center,9,Color("#cec4ff"),true,-1,true)
	sheet.draw_circle(center,3,UI.PAPER,true,-1,true)
	Stage._spark(sheet,Vector2(76,34),1.65,Color("#cfa5ee"))
	sheet.draw_circle(Vector2(682,48),18,Color("#eeedf9"),true,-1,true)
	for i in 71:
		var h := 1.25 + 6.0 * pow(.5+.5*sin(i*.7),2.) * (.6+.4*sin(i*1.5))
		sheet.draw_rect(Rect2(232+5*i,50-h,2,2*h),Color("#b7b3dc").lerp(UI.PAPER,i/75.0))
	sheet.draw_line(Vector2(42,87),Vector2(701,87),Color("#dad9ef"),1)

func _thread(row: Control, more: bool) -> void:
	if more:
		row.draw_line(Vector2(23,38),Vector2(23,row.size.y+19),Color("#ceceeb"),1.5,true)

func _close_history() -> void:
	history.queue_free()
	history = null
	stage = null
	drag = false
	scroll = null
	_reveal()

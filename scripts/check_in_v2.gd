extends Control

const UI := preload("res://scripts/ui/mimeow_theme.gd")
const STAGE := preload("res://scripts/ui/cover_stage.gdshader")
const CASE := preload("res://scripts/phase_02/studio_session.gd")
const INTERVIEW := "res://scenes/剧情/interview.tscn"
const ANCHORS := [Vector2(884, 85), Vector2(680, 48), Vector2(423, 151), Vector2(393, 284), Vector2(735, 245)]
@onready var group := [$character_林, $character_宋, $character_达, $character_韩, $character_崔]
@onready var controls: Control = $"按钮"
var elapsed := 0.0
var leaving := false
var audition: Control
var start: Button
var resume: Button
var session: Button
var exit_panel: Control
var last_save: SaveGame

func _ready() -> void:
	MusicManager._play("game_start")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var shader := ShaderMaterial.new()
	shader.shader = STAGE
	$"背景".material = shader
	var grade := ShaderMaterial.new()
	grade.shader = preload("res://scripts/ui/cover_grade.gdshader")
	for index in group.size():
		var portrait: TextureRect = group[index]
		portrait.material = grade
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.size = portrait.texture.get_size() * (1.10 if index == 1 else 0.98)
		portrait.position = ANCHORS[index]
		portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for star in [$Star1, $Star2]:
		star.play()
		star.scale = Vector2.ONE * 0.36
		star.modulate = Color(2.,2.,2.,.86)
		star.z_index = 2
	$Star1.position = Vector2(1090, 372)
	$Star2.position = Vector2(550, 91)
	last_save = SaveManager.latest_playable_save()
	_build_menu()
	$IntroVeil.show()
	var reveal := create_tween().set_parallel()
	reveal.tween_property($IntroVeil, "modulate:a", 0.0, 0.38)
	reveal.tween_property(controls, "position:x", 0., 0.32).from(-38.).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	reveal.chain().tween_callback($IntroVeil.hide)

func _build_menu() -> void:
	UI.label(controls, Rect2(83,115,320,23), "M I M E O W     E N T.", 13, UI.PLUM)
	var logo := UI.label(controls,Rect2(78,153,380,94),"超级经纪人",62)
	logo.add_theme_font_override("font",UI.face(800))
	controls.draw.connect(_logo_mark)
	start = UI.primary(UI.button(controls, Rect2(82,320,276,54), "开始游戏", _start, UI.INK, 19))
	resume = UI.button(controls, Rect2(82,388,276,54), "继续游戏", _resume, Color("#ffffffaa"), 19)
	resume.disabled = last_save == null
	if last_save:
		resume.tooltip_text = last_save.timestamp.left(16).replace("T","  ")
	session = UI.button(controls, Rect2(82,456,276,54), "录音室特别篇", _open_session,Color("#ffffffab"),18)
	var sound := UI.button(controls,Rect2(259,566,98,36),"声音",_open_mix,UI.PAPER,15)
	sound.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
	sound.add_theme_color_override("font_color",UI.PLUM)
	var leave := UI.button(controls, Rect2(81,566,68,36), "退出", _confirm_exit, UI.PAPER,15)
	leave.alignment = HORIZONTAL_ALIGNMENT_LEFT
	leave.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
	leave.add_theme_color_override("font_color",UI.PLUM)
	for item in controls.get_children():
		if item is Button:
			item.mouse_entered.connect(_hover.bind(item))
			item.focus_entered.connect(_hover.bind(item))

func _logo_mark() -> void:
	var center := Vector2(380, 159)
	var rays := PackedVector2Array()
	for i in 8:
		rays.append(center + Vector2.from_angle(PI * i / 4. + .13) * (17. if i % 2 == 0 else 4.))
	controls.draw_colored_polygon(rays, Color("#8276c9"))
	controls.draw_line(Vector2(83,267),Vector2(357,267),Color("#57577135"),1.)

func _hover(item: Button) -> void:
	if not item.disabled and not leaving:
		$UISound.play()

func _process(delta: float) -> void:
	if is_instance_valid(audition):
		return
	elapsed += delta
	for i in group.size():
		group[i].position.y = ANCHORS[i].y + round(2.5 * sin(elapsed * (1.5 + i * 0.13) + 1.7 * i))

func _unhandled_input(event: InputEvent) -> void:
	if leaving or is_instance_valid(audition):
		return
	if event.is_action_pressed("ui_cancel"):
		if is_instance_valid(exit_panel):
			_cancel_exit()
		else:
			_confirm_exit()
	elif not is_instance_valid(exit_panel) and event.is_action_pressed("ui_accept"):
		_start()

func _start() -> void:
	if leaving:
		return
	if last_save:
		_confirm("开始新的经纪人生涯？", "新进度将替换上次的章节自动存档。", "开始新游戏", _begin)
	else:
		_begin()

func _begin() -> void:
	if leaving:
		return
	await _fade()
	GameState.restore_from_dict({})
	Global.reset_career()
	SceneManager.change_scene("00", INTERVIEW, {"skip_fade_out": true, "skip_fade_in": true, "wait_time": 0.0})

func _resume() -> void:
	if leaving or not last_save:
		return
	await _fade()
	GameState.restore_from_dict(last_save.game_data)
	get_tree().change_scene_to_file(last_save.scene_path)

func _open_session() -> void:
	if leaving or is_instance_valid(audition):
		return
	controls.hide()
	audition = CASE.new()
	audition.z_index = 12
	audition.standalone = true
	audition.finished.connect(_close_session)
	add_child(audition)

func _close_session(_report: Dictionary) -> void:
	audition.queue_free()
	audition = null
	controls.show()
	session.grab_focus()

func _open_mix() -> void:
	if is_instance_valid(exit_panel) or leaving: return
	_confirm("声音","","完成",_cancel_exit)
	var card: Control=exit_panel.get_child(0)
	card.position.y-=30
	card.size.y+=60
	for child in card.get_children():
		if child is Button:
			child.position.y+=60
			if child.text=="返回": child.hide()
	for key in ["Music","Effects"]:
		var y:=77 if key=="Music" else 140
		UI.label(card,Rect2(30,y,105,32),"背景音乐" if key=="Music" else "音效",17)
		var slider:=HSlider.new()
		slider.position=Vector2(156,y)
		slider.size=Vector2(276,32)
		slider.value=MusicManager.levels[key]*100.
		slider.value_changed.connect(func(v): MusicManager.level(key,v*.01))
		if key=="Effects":
			slider.drag_ended.connect(func(_changed): MusicManager.cue("mark"))
		card.add_child(slider)
		if key=="Music": slider.grab_focus()

func _confirm_exit() -> void:
	_confirm("结束今天的工作？", "下次可从最近的章节存档继续。", "退出游戏", _quit)

func _confirm(title: String, message: String, action: String, accept: Callable) -> void:
	if is_instance_valid(exit_panel) or leaving:
		return
	exit_panel = ColorRect.new()
	exit_panel.color = Color("#171030ba")
	exit_panel.z_index = 9
	exit_panel.size = Vector2(1152,648)
	add_child(exit_panel)
	controls.hide()
	var card := UI.panel(exit_panel, Rect2(342,207,468,234))
	UI.label(card, Rect2(28,27,412,42), title, 25)
	UI.label(card, Rect2(28,80,412,45), message, 18, UI.PLUM)
	UI.button(card, Rect2(246,152,190,49), action, accept, UI.PINK)
	UI.button(card, Rect2(30,152,190,49), "返回", _cancel_exit).grab_focus()

func _cancel_exit() -> void:
	MusicManager.save_mix()
	exit_panel.queue_free()
	exit_panel = null
	controls.show()
	start.grab_focus()

func _fade() -> void:
	leaving = true
	$QuitFade.show()
	MusicManager.fade_to_db(0.42, -80.)
	await create_tween().tween_property($QuitFade, "modulate:a", 1., 0.45).from(0.).finished
	MusicManager.background_music.stop()

func _quit() -> void:
	if not leaving:
		await _fade()
		get_tree().quit()

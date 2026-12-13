extends Node

const HALL := preload("res://scenes/剧情/intro_01.tscn")
const CHOICE := preload("res://scenes/剧情/phase_02_choice_ui.tscn")
var errors: Array[String] = []

func check(condition: bool, message: String) -> void:
	if not condition:
		errors.append(message)

func _ready() -> void:
	var hall := HALL.instantiate()
	add_child(hall)
	Engine.time_scale = 8.0
	for tick in 500:
		await get_tree().process_frame
		if hall.choice_pending:
			break
		if not hall.input_locked and not hall.is_typing:
			var event := InputEventKey.new()
			event.keycode = KEY_SPACE
			event.pressed = true
			hall._input(event)
	check(hall.choice_pending, "没有进入走廊分支")
	var reader = hall.get_node("StoryReader")
	check(not reader.auto, "自动播放必须在选择时暂停")
	if hall.choice_pending:
		var overlay = hall.choice_overlay
		check(overlay.current.size() == 2, "走廊应有两个选项")
		var second := InputEventKey.new()
		second.pressed = true
		second.keycode = KEY_2
		overlay._input(second)
		await get_tree().create_timer(2.0).timeout
		check(hall.narration_body.text.contains("晋升那么快"), "快捷键没有选中对应分支")
		check(GameState.variables.get("first_impression_jiang", "") == "curious", "首日选择没有保留")
		await frames()
		check(reader.active != null, "回顾未连接当前页")
		if reader.active != null:
			reader._conceal()
			check(hall.narration_body.self_modulate.a == 0., "隐藏画面时仍有文字")
			reader._reveal()
			reader._open_history()
			await frames()
			check(reader.stage.actors.size() == 5, "回顾应展示五位成员")
			var actor = reader.stage.actors[0]
			reader.stage.tap(actor.get_global_transform_with_canvas() * (actor.size * .5))
			check(reader.stage.hops[0] == 0., "小人点击无反馈")
			reader._close_history()
			check(hall.narration_body.self_modulate.a == 1., "退出回顾未恢复对话")
		var body: RichTextLabel = hall.narration_body
		var frame: Control = hall.narration_box.get_node("StoryFrame")
		check(body.get_theme_font("normal_font") is SystemFont, "正文字体未更新")
		check(body.get_theme_font("italics_font") == body.get_theme_font("normal_font"), "独白应使用直立字形")
		body.text = "[i]一定要好好从她身上学习一下！[/i]"
		await frames()
		var short := frame.size.y
		check(short < 106 and frame.get_rect().encloses(body.get_rect()), "短句排版")
		body.text = "走廊很长，早晨八点的阳光斜切进落地窗。".repeat(6)
		body.visible_characters = 1
		await frames()
		var long_height := frame.size.y
		body.visible_characters = -1
		await frames()
		check(long_height > short and frame.size.y == long_height, "长句逐字显示时发生抖动")
		check(frame.get_rect().encloses(body.get_rect()) and body.size.y >= body.get_content_height(), "长句被裁切")
	hall.queue_free()
	await frames()
	Engine.time_scale = 1.0
	var panel := CHOICE.instantiate()
	add_child(panel)
	for count in range(1,4):
		panel.hide()
		for layer in panel.layouts:
			layer.visible = layer.get_child_count() == count
			layer.get_child(0).text = "先请工作人员确认今天的行程，再和练习生一起核对录音版本。"
		panel.show()
		await frames()
		check(panel.current.size() == count, "选项数量不符")
		var bottom: float = panel.prompt.get_global_rect().end.y
		for option in panel.current:
			var region: Rect2 = option.get_global_rect()
			var font: Font = option.get_theme_font("font")
			var px: int = option.get_theme_font_size("font_size")
			var line_width := font.get_string_size(option.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
			check(line_width + 158 <= option.size.x and is_equal_approx(option.size.y, 58), "长选项应完整呈现为单行")
			check(option.size.is_equal_approx(panel.current[0].size), "同组选项的宽高不一致")
			check(region.position.y > bottom and panel.get_global_rect().encloses(region), "选项重叠或越界")
			bottom = region.end.y
	panel.queue_free()
	await frames()
	for message in errors:
		push_error(message)
	print("Story presentation: ", errors.size(), " failures")
	get_tree().quit(0 if errors.is_empty() else 1)

func frames() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame

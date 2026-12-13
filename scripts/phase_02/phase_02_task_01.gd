extends Control

## 第二阶段 · 任务一剧情
## 设计分辨率 1152×648。剧情数据与呈现层分离；所有分支在本地确定性执行。

signal advance_requested
signal choice_selected(index: int)
signal modal_closed
signal memory_phone_finished

const STORY_SOURCE := preload("res://scripts/phase_02/phase_02_task_01_story.gd")
const GLOSSARY := preload("res://scripts/phase_02/phase_02_glossary.gd")
const SPEAKER_NAME_PALETTE := preload("res://scripts/ui/speaker_name_palette.gd")
const CONTINUE_HINT_STYLE := preload("res://scripts/ui/continue_hint_style.gd")
const TASK_2_SCENE := "res://scenes/剧情/phase_02_task_02.tscn"

var FONT := preload("res://scripts/ui/mimeow_theme.gd").face(400)
const UI_SFX := preload("res://Asset/audio/ui_button.mp3")
const METRO_AMBIENCE := preload("res://Asset/audio/phase_02/metro_arrival_ambience.mp3")
const PHONE_VIBRATION := preload("res://Asset/audio/phase_02/phone_vibration_two_pulses.mp3")
const TRAINING_SCHEDULE_TEXTURE := preload("res://Asset/phase_02/ui/crown日程表.png")
const MEMORY_SCHEDULE_TEXTURE := preload("res://Asset/phase_02/ui/task01_今日日程表.png")
const MEMORY_CONTACT_TITLE_TEXTURE := preload("res://Asset/phase_02/ui/通讯录title.png")
const MEMORY_JIANG_CONTACT_TEXTURE := preload("res://Asset/phase_02/ui/姜恩彩联系人卡片.png")
const PHONE_FRAME_TEXTURE := preload("res://Asset/UI/手机系统/手机-2.png")
const PHONE_CONTACTS_ICON_TEXTURE := preload("res://Asset/phase_02/ui/通讯录图标.png")
const PHONE_MIMEOW_ICON_TEXTURE := preload("res://Asset/phase_02/ui/咪喵图标_邮箱位.png")
const BACKGROUND_BLUR_SHADER := preload("res://scripts/phase_02/phone_background_blur.gdshader")

const BACKGROUNDS := {
	"subway": preload("res://Asset/background/phase_02/地铁.jpeg"),
	"practice_night": preload("res://Asset/background/phase_02/练习室_夜.png"),
	"lounge": preload("res://Asset/phase_02/background/休息室.jpeg"),
	"hallway": preload("res://Asset/phase_02/background/走廊.jpeg"),
	"studio": preload("res://Asset/phase_02/background/录音室.jpeg"),
	"cafeteria": preload("res://Asset/background/intro_03/食堂.png"),
	"commute": preload("res://Asset/phase_02/background/保姆车.jpeg")
}

const TYPE_INTERVAL := 0.018
const MAX_PAGE_LENGTH := 126

@export_category("记忆被拉回三天前 · 转场")
@export_range(0.0, 3.0, 0.05) var memory_fade_to_black_seconds := 0.55
@export_range(0.0, 3.0, 0.05) var memory_fade_from_black_seconds := 0.72
@export_range(0.0, 1.0, 0.01) var memory_scene_reveal_shade := 0.18

const STUDIO := preload("res://scripts/phase_02/studio_session.gd")
const CASE := preload("res://scripts/phase_02/studio_case.gd")
var studio_report: Dictionary = {}
var in_studio := false
var story_queue: Array[Dictionary] = []
var story_index := 0
var choices: Dictionary = {}
var topic_seen: Dictionary = {}
var members: Array[String] = []
var finished := false

var stage: Control
var ui_layer: Control
var background: TextureRect
var scene_tint: ColorRect
var immersive_background: Control
var speaker_state_root: Control
var speaker_state_nodes: Dictionary = {}
var transition_fade: ColorRect

var narration_box: TextureRect
var narration_body: RichTextLabel
var immersive_transition: Control
var immersive_body: RichTextLabel
var dialogue_box: TextureRect
var dialogue_speaker: Label
var dialogue_body: RichTextLabel
var continue_hint: Label
var continue_button: Button

var choice_overlay: Control
var choice_prompt: Label
var choice_layouts: Dictionary = {}
var modal_overlay: Control
var modal_dim: ColorRect
var modal_card: Panel
var modal_eyebrow: Label
var modal_title: Label
var modal_subtitle: Label
var modal_rows: VBoxContainer
var modal_action: Button
var modal_phone_art: TextureRect
var modal_phone_hint: Label
var modal_phone_click_catcher: Button
var modal_blur_material: ShaderMaterial
var modal_is_phone_schedule := false
var modal_is_closing := false
var memory_phone_root: Control
var memory_phone_desktop: Control
var memory_phone_contacts: Control
var memory_phone_schedule: Control
var memory_phone_call_dialogue: TextureRect
var memory_phone_call_body: RichTextLabel
var memory_phone_mimeow_button: Button
var memory_phone_mail_button: Button
var memory_phone_call_button: Button
var memory_phone_message_button: Button
var memory_phone_continue_button: Button
var memory_phone_stage := ""
var memory_transition_pending := false

var notebook_button: Button
var notebook_dot: TextureRect
var notebook_overlay: Control
var toast: Label
var studio_meter: Control
var meter_bars: Array[ColorRect] = []
var meter_time := 0.0

var is_typing := false
var skip_typing := false
var is_waiting := false
var ui_sfx: AudioStreamPlayer
var metro_ambience: AudioStreamPlayer
var phone_vibration: AudioStreamPlayer
var metro_volume_tween: Tween


func _ready() -> void:
	members = Global.get_debut_member_ids()
	story_queue = STORY_SOURCE.build()
	stage = get_node("Stage") as Control
	ui_layer = get_node("UILayer") as Control
	_bind_editable_scene_nodes()
	_build_stage()
	_build_hud()
	_build_choice_overlay()
	_build_modal_overlay()
	preload("res://scripts/ui/story_frame.gd").pair(
		narration_box, narration_body, dialogue_box, dialogue_body, dialogue_speaker, continue_hint,
		self, _on_continue_pressed
	)
	_build_notebook()
	_build_feedback()
	_build_story_audio()
	ui_sfx = AudioStreamPlayer.new()
	ui_sfx.stream = UI_SFX
	ui_sfx.volume_db = -11.0
	add_child(ui_sfx)
	GameState.current_chapter = "PHASE02-TASK01"
	GameState.current_checkpoint = "task_01_start"
	call_deferred("_run_story")


func _process(delta: float) -> void:
	if studio_meter == null or not studio_meter.visible:
		return
	meter_time += delta
	for index in meter_bars.size():
		var bar := meter_bars[index]
		var wave := absf(sin(meter_time * 2.8 + float(index) * 0.73))
		var pulse := absf(sin(meter_time * 5.7 + float(index) * 0.31))
		var height := 5.0 + (wave * 13.0) + (pulse * 5.0)
		bar.size.y = height
		bar.position.y = 19.0 - height * 0.5


func _unhandled_input(event: InputEvent) -> void:
	if in_studio:
		return
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE:
		if notebook_overlay.visible:
			_close_notebook()
		elif modal_overlay.visible and memory_phone_stage.is_empty():
			_close_modal()
		return
	if event.keycode == KEY_N and not modal_overlay.visible and not choice_overlay.visible:
		if notebook_overlay.visible:
			_close_notebook()
		else:
			_open_notebook()
		return
	if event.keycode not in [KEY_SPACE, KEY_ENTER]:
		return
	get_viewport().set_input_as_handled()
	if notebook_overlay.visible:
		return
	if not memory_phone_stage.is_empty():
		if memory_phone_stage == "call_question" or memory_phone_stage == "call_reply":
			_advance_memory_call_dialogue()
		elif memory_phone_stage == "schedule":
			_finish_memory_phone()
		return
	if modal_overlay.visible:
		_close_modal()
	elif choice_overlay.visible:
		return
	elif is_typing:
		skip_typing = true
	elif is_waiting:
		advance_requested.emit()


func _run_story() -> void:
	while story_index < story_queue.size() and not finished:
		var event := story_queue[story_index]
		story_index += 1
		await _execute_event(event)


func _execute_event(event: Dictionary) -> void:
	match String(event.get("kind", "")):
		"scene":
			await _change_scene(event)
		"line":
			_handle_audio_cue(String(event.get("audio_cue", "")))
			_unlock_terms(event.get("terms", []))
			await _present_line(event)
		"choice":
			await _execute_choice(event)
		"topic_loop":
			await _execute_topic_loop(event)
		"modal":
			await _present_modal(event)
		"memory_phone":
			await _present_memory_phone()
		"studio_case":
			await _run_studio_case()
		"studio_aftermath":
			_insert_events(_aftermath())
		"finish":
			await _finish_task()


func _run_studio_case() -> void:
	in_studio = true
	_hide_text_ui()
	notebook_button.disabled = true
	var session := STUDIO.new()
	session.asked = choices.get("ask_version", "") == "ask"
	session.z_index = 1200
	add_child(session)
	studio_report = await session.finished
	session.queue_free()
	choices["studio"] = studio_report.title
	GameState.current_checkpoint = "task_01_studio"
	notebook_button.disabled = false
	in_studio = false


func _aftermath() -> Array:
	var result: Array = []
	var singer := 1 if choices.get("first_move") == "team" else 0
	if studio_report.minutes < 65:
		result.append(STORY_SOURCE._line("narration", "时间只够试一轮。{member_2}把独唱那行轻轻划掉，用笔圈住了三个人的和声。"))
		result.append(STORY_SOURCE._line("dialogue", "今天先把副歌定了。空下来的那段，明早我再听。", "AM00", "am00"))
	else:
		result.append(STORY_SOURCE._line("narration", "还剩一次完整试唱的时间。{member_%d}隔着玻璃比了个手势。你把他的名字填进了空着的副歌栏。" % singer))
		result.append(STORY_SOURCE._line("dialogue", CASE.REACTIONS[members[singer]], "{member_%d}" % singer, "member_%d" % singer))
	if studio_report.rapport < 0:
		result.append(STORY_SOURCE._line("narration", "你伸手去接交接单。赵幼琳避开你的目光，转身把它递给了姜恩彩。"))
	elif studio_report.rapport > 1:
		result.append(STORY_SOURCE._line("dialogue", "下次你收到文件，先找我。哪怕只改了半拍，我也会写清楚。", "赵幼琳", "intern"))
	return result


func _execute_choice(event: Dictionary) -> void:
	var options: Array = event.get("options", [])
	var selected := await _present_choice(String(event.get("prompt", "")), options)
	if selected < 0 or selected >= options.size():
		return
	var option: Dictionary = options[selected]
	var choice_id := String(event.get("id", "choice"))
	choices[choice_id] = String(option.get("id", selected))
	GameState.current_checkpoint = "task_01_%s" % choice_id
	_insert_events(option.get("branch", []))


func _execute_topic_loop(event: Dictionary) -> void:
	var loop_id := String(event.get("id", "topics"))
	var topics: Array = event.get("topics", [])
	var seen: Array = topic_seen.get(loop_id, [])
	var selected := await _present_choice(String(event.get("prompt", "")), topics, seen)
	if selected < 0 or selected >= topics.size():
		return
	var topic: Dictionary = topics[selected]
	var topic_id := String(topic.get("id", selected))
	if not seen.has(topic_id):
		seen.append(topic_id)
	topic_seen[loop_id] = seen
	var inserted: Array = (topic.get("branch", []) as Array).duplicate(true)
	if seen.size() < topics.size():
		inserted.append(event.duplicate(true))
	_insert_events(inserted)


func _insert_events(events: Array) -> void:
	for index in range(events.size() - 1, -1, -1):
		story_queue.insert(story_index, (events[index] as Dictionary).duplicate(true))


func _change_scene(event: Dictionary) -> void:
	_hide_text_ui()
	_hide_speaker_states()
	immersive_background.hide()
	var fade_in := create_tween()
	fade_in.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	var fade_to_black_seconds := memory_fade_to_black_seconds if memory_transition_pending else 0.22
	fade_in.tween_property(transition_fade, "color:a", 1.0, fade_to_black_seconds)
	await fade_in.finished
	var background_id := String(event.get("background", "black"))
	if background_id == "black":
		background.texture = null
		background.self_modulate = Color("#09070D")
	else:
		background.texture = BACKGROUNDS.get(background_id)
		preload("res://scripts/ui/location_light.gd").dress(background,1.0 if background_id=="subway" else .45,background_id=="subway")
		background.self_modulate = Color.WHITE
	studio_meter.visible = background_id == "studio"
	var reveal := create_tween()
	reveal.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var reveal_alpha := memory_scene_reveal_shade if memory_transition_pending and background_id != "black" else (0.18 if background_id != "black" else 0.52)
	var reveal_seconds := memory_fade_from_black_seconds if memory_transition_pending else 0.42
	reveal.tween_property(transition_fade, "color:a", reveal_alpha, reveal_seconds)
	await reveal.finished
	memory_transition_pending = false


func _present_line(event: Dictionary) -> void:
	var mode := String(event.get("mode", "narration"))
	var resolved_text := _resolve_text(String(event.get("text", "")))
	var pages := _paginate_text(resolved_text, MAX_PAGE_LENGTH)
	var portrait_id := String(event.get("portrait", ""))
	var line_effect := String(event.get("effect", ""))
	if mode == "dialogue" and not portrait_id.is_empty():
		_set_portrait(portrait_id)
	else:
		_hide_speaker_states()
	_apply_effect(line_effect)
	for page_index in range(pages.size()):
		var page: String = pages[page_index]
		if mode == "immersive":
			var keep_immersive_background := page_index < pages.size() - 1
			if not keep_immersive_background and story_index < story_queue.size():
				var next_event: Dictionary = story_queue[story_index]
				var next_kind := String(next_event.get("kind", ""))
				keep_immersive_background = (
					next_kind == "finish"
					or (next_kind == "line" and String(next_event.get("mode", "")) == "immersive")
				)
			await _present_immersive_page(
				page,
				line_effect == "fade_text",
				keep_immersive_background
			)
			continue
		if mode == "dialogue":
			_show_dialogue(_resolve_text(String(event.get("speaker", ""))))
			await _type_into(dialogue_body, page)
		else:
			_show_narration(mode == "thought")
			var presented_page := "[i]%s[/i]" % page if mode == "thought" else page
			await _type_into(narration_body, presented_page)
		await _wait_for_advance()
	_hide_text_ui()


func _present_immersive_page(
	text_value: String,
	fade_text: bool = false,
	keep_background_after: bool = false
) -> void:
	(get_node("UILayer/可编辑笔记本UI") as Control).hide()
	scene_tint.hide()
	transition_fade.color.a = 0.0
	narration_box.hide()
	dialogue_box.hide()
	continue_hint.hide()
	continue_button.hide()
	immersive_background.show()
	immersive_transition.show()
	if fade_text:
		immersive_body.text = text_value
		immersive_body.visible_characters = -1
		immersive_body.modulate.a = 0.0
		var fade_in := create_tween()
		fade_in.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		fade_in.tween_property(immersive_body, "modulate:a", 1.0, 0.6)
		await fade_in.finished
	else:
		immersive_body.modulate.a = 1.0
		await _type_into(immersive_body, text_value)
	is_waiting = true
	preload("res://scripts/ui/story_frame.gd").standalone_hint(continue_hint)
	continue_hint.self_modulate.a = 1.0
	continue_hint.show()
	continue_button.show()
	await advance_requested
	is_waiting = false
	continue_hint.hide()
	continue_hint.self_modulate.a = 0.0
	continue_button.hide()
	var fade_out := create_tween()
	fade_out.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	fade_out.tween_property(immersive_body, "modulate:a", 0.0, 0.5)
	await fade_out.finished
	immersive_transition.hide()
	if not keep_background_after:
		immersive_background.hide()
	immersive_body.modulate.a = 1.0


func _show_narration(is_thought: bool) -> void:
	immersive_transition.hide()
	dialogue_box.hide()
	narration_box.show()
	narration_body.add_theme_color_override("default_color", Color("#322B35") if is_thought else Color("#17151A"))
	continue_button.show()


func _show_dialogue(speaker_name: String) -> void:
	immersive_transition.hide()
	narration_box.hide()
	dialogue_box.show()
	dialogue_speaker.text = speaker_name
	var speaker_color := SPEAKER_NAME_PALETTE.color_for(speaker_name)
	dialogue_speaker.add_theme_color_override("font_color", speaker_color)
	continue_button.show()


func _type_into(label: RichTextLabel, text_value: String) -> void:
	is_typing = true
	skip_typing = false
	continue_hint.hide()
	label.text = text_value
	label.visible_characters = 0
	var total := label.get_total_character_count()
	while label.visible_characters < total:
		if skip_typing:
			break
		label.visible_characters = mini(label.visible_characters + 2, total)
		await get_tree().create_timer(TYPE_INTERVAL).timeout
	label.visible_characters = -1
	is_typing = false


func _wait_for_advance() -> void:
	is_waiting = true
	continue_hint.show()
	await advance_requested
	is_waiting = false
	continue_hint.hide()


func _on_continue_pressed() -> void:
	if notebook_overlay.visible or modal_overlay.visible or choice_overlay.visible:
		return
	if is_typing:
		skip_typing = true
	elif is_waiting:
		advance_requested.emit()


func _present_choice(prompt: String, options: Array, seen: Array = []) -> int:
	_hide_text_ui()
	choice_prompt.text = prompt
	for layout in choice_layouts.values():
		(layout as Control).hide()
	var active_layout := choice_layouts.get(mini(options.size(), 3)) as Control
	if active_layout == null:
		return -1
	active_layout.show()
	var buttons: Array[Button] = []
	for child in active_layout.get_children():
		if child is Button:
			buttons.append(child as Button)
	for index in mini(options.size(), buttons.size()):
		var option: Dictionary = options[index]
		var option_id := str(option.get("id", index))
		var was_seen := seen.has(option_id)
		var button := buttons[index]
		button.text = String(option.get("text", ""))
		button.button_pressed = was_seen
		button.disabled = false
	choice_overlay.show()
	choice_overlay.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(choice_overlay, "modulate:a", 1.0, 0.2)
	var selected: int = await choice_selected
	await get_tree().create_timer(.16).timeout
	choice_overlay.hide()
	return selected


func _on_choice_button_pressed(index: int) -> void:
	choice_selected.emit(index)


func _present_modal(event: Dictionary) -> void:
	_hide_text_ui()
	var modal_type := String(event.get("modal_type", "document"))
	if modal_type == "training_phone_schedule":
		await _present_training_phone_schedule()
		return
	modal_is_phone_schedule = false
	modal_is_closing = false
	modal_dim.material = null
	modal_dim.color = Color(0.025, 0.02, 0.04, 0.70)
	modal_card.show()
	modal_phone_art.hide()
	modal_phone_hint.hide()
	modal_phone_click_catcher.hide()
	notebook_button.disabled = true
	modal_eyebrow.text = _modal_eyebrow(modal_type)
	modal_title.text = String(event.get("title", ""))
	modal_subtitle.text = String(event.get("subtitle", ""))
	if modal_type == "audio":
		modal_eyebrow.add_theme_color_override("font_color", Color("#7ED6DC"))
		modal_title.add_theme_color_override("font_color", Color("#FFF4FC"))
		modal_subtitle.add_theme_color_override("font_color", Color("#C8BACE"))
	else:
		modal_eyebrow.add_theme_color_override("font_color", Color("#A77B9A"))
		modal_title.add_theme_color_override("font_color", Color("#4F3B50"))
		modal_subtitle.add_theme_color_override("font_color", Color("#756776"))
	modal_action.text = "播放完毕 · 继续" if modal_type == "audio" else "查看完毕 · 收起"
	_clear_container(modal_rows)
	var rows: Array = event.get("rows", [])
	for index in rows.size():
		var row_panel := Panel.new()
		row_panel.custom_minimum_size = Vector2(600, 46)
		row_panel.add_theme_stylebox_override("panel", _panel_style(
			Color(0.09, 0.08, 0.13, 0.72) if modal_type == "audio" else Color(1, 1, 1, 0.72),
			Color("#7A5A82") if modal_type == "audio" else Color("#D7C3D9"), 9, 1
		))
		var row := _new_label(String(rows[index]), 16, Color("#F5EAF7") if modal_type == "audio" else Color("#433647"), HORIZONTAL_ALIGNMENT_LEFT)
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 10)
		row.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row_panel.add_child(row)
		modal_rows.add_child(row_panel)
	modal_card.add_theme_stylebox_override("panel", _modal_style(modal_type))
	modal_overlay.show()
	modal_overlay.modulate.a = 0.0
	modal_card.scale = Vector2(0.94, 0.94)
	modal_card.pivot_offset = modal_card.size * 0.5
	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(modal_overlay, "modulate:a", 1.0, 0.3)
	tween.tween_property(modal_card, "scale", Vector2.ONE, 0.36)
	await modal_closed


func _close_modal() -> void:
	if not modal_overlay.visible or modal_is_closing:
		return
	_play_click()
	if modal_is_phone_schedule:
		modal_is_closing = true
		modal_phone_click_catcher.disabled = true
		var dismiss := create_tween().set_parallel(true)
		dismiss.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		dismiss.tween_property(modal_phone_art, "position:y", 648.0, 0.30)
		dismiss.tween_property(modal_overlay, "modulate:a", 0.0, 0.24)
		await dismiss.finished
		modal_is_phone_schedule = false
		modal_is_closing = false
		modal_phone_click_catcher.disabled = false
		modal_phone_click_catcher.hide()
		modal_phone_hint.hide()
		modal_phone_art.hide()
		modal_dim.material = null
		modal_dim.color = Color(0.025, 0.02, 0.04, 0.70)
		modal_card.show()
	modal_overlay.hide()
	modal_overlay.modulate = Color.WHITE
	notebook_button.disabled = false
	modal_closed.emit()


func _present_training_phone_schedule() -> void:
	modal_is_phone_schedule = true
	modal_is_closing = false
	notebook_button.disabled = true
	modal_card.hide()
	modal_dim.material = modal_blur_material
	modal_dim.color = Color.WHITE
	modal_phone_art.position = Vector2(0.0, 648.0)
	modal_phone_art.show()
	modal_phone_hint.show()
	modal_phone_click_catcher.disabled = false
	modal_phone_click_catcher.show()
	modal_overlay.modulate.a = 0.0
	modal_overlay.show()
	var enter := create_tween().set_parallel(true)
	enter.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	enter.tween_property(modal_overlay, "modulate:a", 1.0, 0.20)
	enter.tween_property(modal_phone_art, "position:y", 0.0, 0.42).set_trans(Tween.TRANS_BACK)
	await modal_closed


func _present_memory_phone() -> void:
	_hide_text_ui()
	_hide_speaker_states()
	phone_vibration.stop()
	phone_vibration.play()
	notebook_button.disabled = true
	modal_is_phone_schedule = false
	modal_is_closing = false
	modal_card.hide()
	modal_phone_art.hide()
	modal_phone_click_catcher.hide()
	modal_phone_hint.hide()
	modal_phone_hint.z_index = 70
	modal_dim.material = modal_blur_material
	modal_dim.color = Color.WHITE
	memory_phone_root.position = Vector2(0.0, 648.0)
	memory_phone_root.show()
	_show_memory_phone_stage("desktop")
	modal_overlay.modulate.a = 0.0
	modal_overlay.show()
	var enter := create_tween().set_parallel(true)
	enter.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	enter.tween_property(modal_overlay, "modulate:a", 1.0, 0.16)
	enter.tween_property(memory_phone_root, "position:y", 0.0, 0.38).set_trans(Tween.TRANS_BACK)
	await memory_phone_finished


func _show_memory_phone_stage(stage_name: String) -> void:
	memory_phone_stage = stage_name
	memory_phone_desktop.visible = stage_name == "desktop"
	memory_phone_contacts.visible = stage_name == "contacts"
	memory_phone_schedule.visible = stage_name == "schedule"
	memory_phone_call_dialogue.hide()
	memory_phone_continue_button.hide()
	modal_phone_hint.hide()
	if stage_name == "schedule":
		modal_phone_hint.text = CONTINUE_HINT_STYLE.TEXT
		modal_phone_hint.show()
		memory_phone_continue_button.show()


func _on_memory_mail_pressed() -> void:
	if memory_phone_stage != "desktop":
		return
	_play_click()
	_show_toast("这里什么也没有")


func _open_memory_contacts() -> void:
	if memory_phone_stage != "desktop":
		return
	_play_click()
	_show_memory_phone_stage("contacts")


func _on_memory_call_pressed() -> void:
	if memory_phone_stage != "contacts":
		return
	_play_click()
	memory_phone_stage = "call_question"
	var memory_speaker := memory_phone_call_dialogue.get_node("说话人") as Label
	memory_speaker.text = "姜恩彩"
	memory_speaker.add_theme_color_override(
		"font_color",
		SPEAKER_NAME_PALETTE.color_for("姜恩彩")
	)
	memory_phone_call_body.text = "？"
	memory_phone_call_body.visible_characters = -1
	memory_phone_call_dialogue.show()
	memory_phone_continue_button.show()


func _advance_memory_call_dialogue() -> void:
	if memory_phone_stage == "call_question":
		_play_click()
		memory_phone_stage = "call_reply"
		memory_phone_call_body.text = "我不就在这？"
		memory_phone_call_body.visible_characters = -1
	elif memory_phone_stage == "call_reply":
		_play_click()
		_show_memory_phone_stage("contacts")


func _open_memory_schedule() -> void:
	if memory_phone_stage != "contacts":
		return
	_play_click()
	_show_memory_phone_stage("schedule")


func _on_memory_phone_continue_pressed() -> void:
	if memory_phone_stage == "call_question" or memory_phone_stage == "call_reply":
		_advance_memory_call_dialogue()
	elif memory_phone_stage == "schedule":
		_finish_memory_phone()


func _finish_memory_phone() -> void:
	if memory_phone_stage != "schedule":
		return
	_play_click()
	memory_phone_stage = "closing"
	memory_phone_continue_button.hide()
	modal_phone_hint.hide()
	var dismiss := create_tween().set_parallel(true)
	dismiss.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	dismiss.tween_property(memory_phone_root, "position:y", 648.0, 0.28)
	dismiss.tween_property(modal_overlay, "modulate:a", 0.0, 0.22)
	await dismiss.finished
	memory_phone_root.hide()
	modal_overlay.hide()
	modal_overlay.modulate = Color.WHITE
	modal_dim.material = null
	modal_dim.color = Color(0.025, 0.02, 0.04, 0.70)
	modal_card.show()
	notebook_button.disabled = false
	memory_phone_stage = ""
	memory_phone_finished.emit()


func _unlock_terms(terms: Array) -> void:
	var added := 0
	for raw_term in terms:
		var term_id := String(raw_term)
		if GLOSSARY.unlock(term_id):
			added += 1
	if added <= 0:
		return
	notebook_button.show()
	notebook_dot.show()
	_show_toast("上班笔记已更新  +%d" % added)


func _open_notebook() -> void:
	if modal_overlay.visible or choice_overlay.visible or GLOSSARY.get_seen().is_empty():
		return
	_play_click()
	notebook_overlay.call("open_book")
	notebook_dot.visible = GLOSSARY.has_unread()


func _close_notebook() -> void:
	if not notebook_overlay.visible:
		return
	_play_click()
	notebook_overlay.call("request_back")



func _on_notebook_read_state_changed() -> void:
	notebook_dot.visible = GLOSSARY.has_unread()


func _finish_task() -> void:
	finished = true
	GameState.flags["phase_02_task_01_completed"] = true
	GameState.variables["phase_02_task_01_result"] = {
		"choices": choices.duplicate(true),
		"studio": studio_report.duplicate(true),
		"reviewed_topics": topic_seen.get("situation_review", []).duplicate(),
		"unlocked_terms": GLOSSARY.get_seen()
	}
	GameState.current_checkpoint = "task_01_complete"
	SceneManager.change_scene(
		"PHASE02-TASK02",
		TASK_2_SCENE,
		{"pattern": "fade", "speed": 0.55, "wait_time": 0.5, "color": Color("#160F20")}
	)


func _present_completion() -> void:
	_hide_text_ui()
	modal_eyebrow.text = "TASK COMPLETE · 任务一"
	modal_title.text = "版本风波 · 已解决"
	modal_subtitle.text = "你找到了错误文件的源头，保住了 CR:OWN 的首次 Part 分配。"
	modal_eyebrow.add_theme_color_override("font_color", Color("#A77B9A"))
	modal_title.add_theme_color_override("font_color", Color("#4F3B50"))
	modal_subtitle.add_theme_color_override("font_color", Color("#756776"))
	_clear_container(modal_rows)
	for text_value in ["✓  还原成员练习异常的共同原因", "✓  用版本命名线索锁定 A&R 分发失误", "✓  在 18:30 死线前完成主打歌 Part 分配"]:
		var row := _new_label(text_value, 17, Color("#4F4053"), HORIZONTAL_ALIGNMENT_LEFT)
		row.custom_minimum_size = Vector2(600, 42)
		row.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		modal_rows.add_child(row)
	modal_action.text = "进入任务二  ›"
	modal_card.add_theme_stylebox_override("panel", _modal_style("complete"))
	modal_overlay.show()
	modal_overlay.modulate.a = 0.0
	modal_card.scale = Vector2(0.92, 0.92)
	modal_card.pivot_offset = modal_card.size * 0.5
	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(modal_overlay, "modulate:a", 1.0, 0.38)
	tween.tween_property(modal_card, "scale", Vector2.ONE, 0.45)
	await modal_closed


func _build_stage() -> void:
	background = TextureRect.new()
	background.name = "剧情背景"
	background.z_index = -20
	_full_rect(background)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(background)

	scene_tint = ColorRect.new()
	scene_tint.z_index = -10
	_full_rect(scene_tint)
	scene_tint.color = Color(0.08, 0.055, 0.11, 0.16)
	scene_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(scene_tint)

	transition_fade = ColorRect.new()
	_full_rect(transition_fade)
	transition_fade.color = Color(0.04, 0.025, 0.06, 1.0)
	transition_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	transition_fade.z_index = 80
	stage.add_child(transition_fade)


func _build_hud() -> void:
	studio_meter = Control.new()
	studio_meter.position = Vector2(451, 28)
	studio_meter.size = Vector2(250, 38)
	studio_meter.z_index = 100
	studio_meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(studio_meter)
	var meter_panel := Panel.new()
	meter_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	meter_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.04, 0.04, 0.07, 0.72), Color(0.48, 0.71, 0.78, 0.34), 10, 1))
	studio_meter.add_child(meter_panel)
	for index in 22:
		var bar := ColorRect.new()
		bar.position = Vector2(13.0 + index * 10.3, 15.0)
		bar.size = Vector2(4.2, 8.0)
		bar.color = Color("#7ED6DC") if index % 3 else Color("#E2A3CB")
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		studio_meter.add_child(bar)
		meter_bars.append(bar)
	studio_meter.hide()


func _bind_editable_scene_nodes() -> void:
	## 角色 Speaker State、对话框与旁白框都保留在场景树，策划/美术可直接调整。
	speaker_state_root = get_node("Stage/人物SpeakerState") as Control
	immersive_background = get_node("Stage/沉浸式开场背景") as Control
	speaker_state_nodes = {
		"jiang": speaker_state_root.get_node("姜恩彩"),
		"intern": speaker_state_root.get_node("赵幼琳"),
		"am00": speaker_state_root.get_node("AM00对话"),
		"am00_center": speaker_state_root.get_node("AM00首次出场"),
		"A": speaker_state_root.get_node("A"),
		"B": speaker_state_root.get_node("B"),
		"C": speaker_state_root.get_node("C"),
		"D": speaker_state_root.get_node("D"),
		"E": speaker_state_root.get_node("E")
	}
	narration_box = get_node("UILayer/可编辑文本框UI/旁白框") as TextureRect
	narration_body = narration_box.get_node("正文") as RichTextLabel
	immersive_transition = get_node("UILayer/可编辑文本框UI/沉浸式过渡") as Control
	immersive_body = immersive_transition.get_node("正文") as RichTextLabel
	immersive_body.add_theme_font_override("normal_font", preload("res://scripts/ui/mimeow_theme.gd").face(400))
	dialogue_box = get_node("UILayer/可编辑文本框UI/对话框") as TextureRect
	dialogue_speaker = dialogue_box.get_node("说话人") as Label
	dialogue_body = dialogue_box.get_node("正文") as RichTextLabel
	continue_hint = get_node("UILayer/可编辑文本框UI/继续提示") as Label
	continue_button = get_node("UILayer/可编辑文本框UI/推进热区") as Button
	continue_button.pressed.connect(_on_continue_pressed)
	notebook_button = get_node("UILayer/可编辑笔记本UI/笔记本入口") as Button
	notebook_dot = notebook_button.get_node("提示红点美术") as TextureRect
	notebook_button.pressed.connect(_open_notebook)
	notebook_button.visible = not GLOSSARY.get_seen().is_empty()
	notebook_dot.visible = GLOSSARY.has_unread()
	_hide_speaker_states()
	_hide_text_ui()


func _build_choice_overlay() -> void:
	choice_overlay = get_node("UILayer/可编辑剧情选项UI") as Control
	var card := choice_overlay.get_node("选项卡") as Panel
	choice_prompt = card.get_node("提示文案") as Label
	choice_layouts = {
		1: card.get_node("单选项布局"),
		2: card.get_node("双选项布局"),
		3: card.get_node("三选项布局")
	}
	for layout in choice_layouts.values():
		for child in (layout as Control).get_children():
			if child is Button:
				var button := child as Button
				var option_index := button.get_index()
				button.pressed.connect(_on_choice_button_pressed.bind(option_index))
		(layout as Control).hide()
	choice_overlay.hide()


func _build_modal_overlay() -> void:
	modal_overlay = Control.new()
	modal_overlay.name = "剧情弹层"
	_full_rect(modal_overlay)
	modal_overlay.z_index = 500
	ui_layer.add_child(modal_overlay)
	modal_dim = ColorRect.new()
	modal_dim.name = "背景遮罩与虚化"
	_full_rect(modal_dim)
	modal_dim.color = Color(0.025, 0.02, 0.04, 0.70)
	modal_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	modal_overlay.add_child(modal_dim)
	modal_blur_material = ShaderMaterial.new()
	modal_blur_material.shader = BACKGROUND_BLUR_SHADER
	modal_blur_material.set_shader_parameter("blur_lod", 4.0)
	modal_card = Panel.new()
	modal_card.name = "通用剧情卡片"
	modal_card.position = Vector2(216, 92)
	modal_card.size = Vector2(720, 472)
	modal_card.z_index = 10
	modal_overlay.add_child(modal_card)
	modal_eyebrow = _new_label("", 12, Color("#A77B9A"), HORIZONTAL_ALIGNMENT_CENTER, true)
	modal_eyebrow.position = Vector2(42, 30)
	modal_eyebrow.size = Vector2(636, 22)
	modal_card.add_child(modal_eyebrow)
	modal_title = _new_label("", 27, Color("#4F3B50"), HORIZONTAL_ALIGNMENT_CENTER, true)
	modal_title.position = Vector2(42, 57)
	modal_title.size = Vector2(636, 42)
	modal_card.add_child(modal_title)
	modal_subtitle = _new_label("", 15, Color("#756776"), HORIZONTAL_ALIGNMENT_CENTER)
	modal_subtitle.position = Vector2(54, 104)
	modal_subtitle.size = Vector2(612, 48)
	modal_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	modal_card.add_child(modal_subtitle)
	modal_rows = VBoxContainer.new()
	modal_rows.position = Vector2(58, 168)
	modal_rows.size = Vector2(604, 202)
	modal_rows.add_theme_constant_override("separation", 8)
	modal_card.add_child(modal_rows)
	modal_action = _new_button("查看完毕 · 收起", 16)
	modal_action.position = Vector2(240, 395)
	modal_action.size = Vector2(240, 48)
	modal_action.pressed.connect(_close_modal)
	modal_card.add_child(modal_action)
	modal_phone_art = TextureRect.new()
	modal_phone_art.name = "CR_OWN三日训练手机日程"
	_full_rect(modal_phone_art)
	modal_phone_art.z_index = 10
	modal_phone_art.texture = TRAINING_SCHEDULE_TEXTURE
	modal_phone_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	modal_phone_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	modal_phone_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	modal_phone_art.hide()
	modal_overlay.add_child(modal_phone_art)
	modal_phone_hint = _new_label(
		"点击任意区域收起手机",
		CONTINUE_HINT_STYLE.FONT_SIZE,
		Color("#6B5969"),
		HORIZONTAL_ALIGNMENT_RIGHT
	)
	modal_phone_hint.name = "收起手机提示"
	preload("res://scripts/ui/story_frame.gd").standalone_hint(modal_phone_hint)
	modal_phone_hint.position = Vector2(690, 582)
	modal_phone_hint.size = Vector2(222, 28)
	modal_phone_hint.z_index = 20
	modal_phone_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	modal_phone_hint.hide()
	modal_overlay.add_child(modal_phone_hint)
	modal_phone_click_catcher = Button.new()
	modal_phone_click_catcher.name = "点击任意区域收起"
	_full_rect(modal_phone_click_catcher)
	modal_phone_click_catcher.z_index = 30
	modal_phone_click_catcher.focus_mode = Control.FOCUS_NONE
	modal_phone_click_catcher.flat = true
	modal_phone_click_catcher.pressed.connect(_close_modal)
	modal_phone_click_catcher.hide()
	modal_overlay.add_child(modal_phone_click_catcher)
	_build_memory_phone()
	modal_overlay.hide()


func _build_memory_phone() -> void:
	memory_phone_root = Control.new()
	memory_phone_root.name = "今日行程手机交互"
	_full_rect(memory_phone_root)
	memory_phone_root.z_index = 40
	memory_phone_root.hide()
	modal_overlay.add_child(memory_phone_root)

	memory_phone_desktop = Control.new()
	memory_phone_desktop.name = "手机桌面"
	_full_rect(memory_phone_desktop)
	memory_phone_root.add_child(memory_phone_desktop)
	_add_phone_texture(memory_phone_desktop, PHONE_FRAME_TEXTURE, "手机外框")
	_add_phone_texture(memory_phone_desktop, PHONE_CONTACTS_ICON_TEXTURE, "通讯录图标")
	_add_phone_texture(memory_phone_desktop, PHONE_MIMEOW_ICON_TEXTURE, "MimeowWork图标")
	memory_phone_mimeow_button = _add_phone_hotspot(memory_phone_desktop, Rect2(430, 154, 100, 132), "打开MimeowWork")
	memory_phone_mimeow_button.pressed.connect(_open_memory_contacts)
	memory_phone_mail_button = _add_phone_hotspot(memory_phone_desktop, Rect2(545, 154, 100, 132), "打开邮箱")
	memory_phone_mail_button.pressed.connect(_on_memory_mail_pressed)
	_add_memory_red_dot(memory_phone_desktop, Vector2(505, 154))

	memory_phone_contacts = Control.new()
	memory_phone_contacts.name = "MimeowWork联系人"
	_full_rect(memory_phone_contacts)
	memory_phone_root.add_child(memory_phone_contacts)
	_add_phone_texture(memory_phone_contacts, PHONE_FRAME_TEXTURE, "手机外框")
	_add_phone_texture(memory_phone_contacts, MEMORY_CONTACT_TITLE_TEXTURE, "通讯录标题")
	_add_phone_texture(memory_phone_contacts, MEMORY_JIANG_CONTACT_TEXTURE, "姜恩彩联系人卡片")
	memory_phone_call_button = _add_phone_hotspot(memory_phone_contacts, Rect2(615, 170, 62, 66), "呼叫姜恩彩")
	memory_phone_call_button.pressed.connect(_on_memory_call_pressed)
	memory_phone_message_button = _add_phone_hotspot(memory_phone_contacts, Rect2(680, 170, 62, 66), "查看姜恩彩信息")
	memory_phone_message_button.pressed.connect(_open_memory_schedule)
	_add_memory_red_dot(memory_phone_contacts, Vector2(720, 158))

	memory_phone_schedule = Control.new()
	memory_phone_schedule.name = "今日工作日历"
	_full_rect(memory_phone_schedule)
	memory_phone_root.add_child(memory_phone_schedule)
	_add_phone_texture(memory_phone_schedule, PHONE_FRAME_TEXTURE, "手机外框")
	_add_phone_texture(memory_phone_schedule, MEMORY_SCHEDULE_TEXTURE, "今日日程表")

	memory_phone_call_dialogue = dialogue_box.duplicate() as TextureRect
	memory_phone_call_dialogue.name = "姜恩彩通话反馈"
	memory_phone_call_dialogue.z_index = 20
	var memory_speaker := memory_phone_call_dialogue.get_node("说话人") as Label
	memory_speaker.text = "姜恩彩"
	memory_speaker.add_theme_color_override(
		"font_color",
		SPEAKER_NAME_PALETTE.color_for("姜恩彩")
	)
	memory_phone_call_body = memory_phone_call_dialogue.get_node("正文") as RichTextLabel
	memory_phone_call_dialogue.hide()
	memory_phone_root.add_child(memory_phone_call_dialogue)
	preload("res://scripts/ui/story_frame.gd").attach(
		memory_phone_call_dialogue, memory_phone_call_body, null, memory_speaker
	)

	memory_phone_continue_button = Button.new()
	memory_phone_continue_button.name = "手机阶段推进热区"
	_full_rect(memory_phone_continue_button)
	memory_phone_continue_button.z_index = 30
	memory_phone_continue_button.focus_mode = Control.FOCUS_NONE
	memory_phone_continue_button.flat = true
	memory_phone_continue_button.pressed.connect(_on_memory_phone_continue_pressed)
	memory_phone_continue_button.hide()
	memory_phone_root.add_child(memory_phone_continue_button)
	preload("res://scripts/ui/handset.gd").memory(self)


func _add_phone_texture(parent: Control, texture: Texture2D, node_name: String) -> TextureRect:
	var layer := TextureRect.new()
	layer.name = node_name
	_full_rect(layer)
	layer.texture = texture
	layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	layer.stretch_mode = TextureRect.STRETCH_SCALE
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(layer)
	return layer


func _add_phone_hotspot(parent: Control, rect: Rect2, _tooltip: String) -> Button:
	var button := Button.new()
	button.position = rect.position
	button.size = rect.size
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.flat = true
	parent.add_child(button)
	return button


func _add_memory_red_dot(parent: Control, dot_position: Vector2) -> void:
	var dot := notebook_dot.duplicate() as TextureRect
	dot.name = "未读红点"
	dot.position = dot_position
	dot.size = Vector2(28, 22)
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dot.show()
	parent.add_child(dot)


func _build_notebook() -> void:
	notebook_overlay = get_node("UILayer/共享词条笔记") as Control
	notebook_overlay.connect("read_state_changed", Callable(self, "_on_notebook_read_state_changed"))


func _build_story_audio() -> void:
	metro_ambience = AudioStreamPlayer.new()
	metro_ambience.name = "地铁环境音"
	var looped_metro := METRO_AMBIENCE.duplicate() as AudioStreamMP3
	looped_metro.loop = true
	metro_ambience.stream = looped_metro
	metro_ambience.volume_db = -60.0
	add_child(metro_ambience)

	phone_vibration = AudioStreamPlayer.new()
	phone_vibration.name = "手机两次震动"
	phone_vibration.stream = PHONE_VIBRATION
	phone_vibration.volume_db = -5.0
	add_child(phone_vibration)


func _handle_audio_cue(cue: String) -> void:
	match cue:
		"poster":
			MusicManager.cue("shutter")
			MusicManager.cue("take")
		"metro_start":
			MusicManager.fade_to_db(.42,-25.)
			_start_metro_ambience()
		"metro_fade_and_vibrate":
			_fade_metro_and_play_vibration()
			MusicManager.change_music("interaction",1.4)


func _start_metro_ambience() -> void:
	if metro_volume_tween != null and metro_volume_tween.is_valid():
		metro_volume_tween.kill()
	metro_ambience.stop()
	metro_ambience.volume_db = -1.5
	metro_ambience.play()
	metro_volume_tween = create_tween()
	metro_volume_tween.tween_interval(1.25)
	metro_volume_tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	metro_volume_tween.tween_property(metro_ambience, "volume_db", -16.0, 2.2)


func _fade_metro_and_play_vibration() -> void:
	phone_vibration.stop()
	phone_vibration.play()
	memory_transition_pending = true
	if not metro_ambience.playing:
		return
	if metro_volume_tween != null and metro_volume_tween.is_valid():
		metro_volume_tween.kill()
	metro_volume_tween = create_tween()
	metro_volume_tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	metro_volume_tween.tween_property(metro_ambience, "volume_db", -60.0, 1.35)
	metro_volume_tween.tween_callback(metro_ambience.stop)


func _build_feedback() -> void:
	toast = _new_label("", 14, Color("#FFF7FC"), HORIZONTAL_ALIGNMENT_CENTER, true)
	toast.position = Vector2(376, 12)
	toast.size = Vector2(400, 44)
	toast.z_index = 1000
	toast.add_theme_stylebox_override("normal", _panel_style(Color(0.11, 0.075, 0.13, 0.92), Color("#D989B6"), 12, 1))
	toast.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	toast.hide()
	ui_layer.add_child(toast)


func _set_portrait(portrait_id: String) -> void:
	_hide_speaker_states()
	if portrait_id.is_empty():
		return
	var node_id := portrait_id
	if portrait_id.begins_with("member_"):
		var member_index := portrait_id.trim_prefix("member_").to_int()
		if member_index >= 0 and member_index < members.size():
			node_id = members[member_index]
	if not speaker_state_nodes.has(node_id):
		return
	var active_portrait := speaker_state_nodes[node_id] as TextureRect
	active_portrait.show()
	active_portrait.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(active_portrait, "modulate:a", 1.0, 0.18)


func _hide_speaker_states() -> void:
	for node in speaker_state_nodes.values():
		(node as TextureRect).hide()


func _apply_effect(effect: String) -> void:
	match effect:
		"impact":
			var flash := ColorRect.new()
			_full_rect(flash)
			flash.z_index = 175
			flash.color = Color(0.95, 0.91, 1.0, 0.62)
			flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ui_layer.add_child(flash)
			var tween := create_tween()
			tween.tween_property(flash, "color:a", 0.0, 0.22)
			tween.finished.connect(flash.queue_free)
			_shake_stage(8.0)
		"shake":
			_shake_stage(5.0)


func _shake_stage(strength: float) -> void:
	var origin := stage.position
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(stage, "position:x", origin.x - strength, 0.045)
	tween.tween_property(stage, "position:x", origin.x + strength * 0.8, 0.055)
	tween.tween_property(stage, "position:x", origin.x, 0.07)


func _show_toast(text_value: String) -> void:
	toast.text = text_value
	toast.show()
	toast.modulate.a = 0.0
	toast.position.y = 2.0
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(toast, "modulate:a", 1.0, 0.18)
	tween.parallel().tween_property(toast, "position:y", 12.0, 0.25)
	tween.tween_interval(1.35)
	tween.tween_property(toast, "modulate:a", 0.0, 0.24)
	tween.finished.connect(toast.hide)


func _hide_text_ui() -> void:
	if narration_box != null:
		narration_box.hide()
	if immersive_transition != null:
		immersive_transition.hide()
	if dialogue_box != null:
		dialogue_box.hide()
	if continue_hint != null:
		continue_hint.hide()
	if continue_button != null:
		continue_button.hide()


func _resolve_text(text_value: String) -> String:
	var resolved := text_value.replace("{player}", Global.get_player_name())
	for index in members.size():
		resolved = resolved.replace("{member_%d}" % index, Global.get_character_name(members[index]))
	return Global.resolve_character_names(resolved)


func _paginate_text(text_value: String, preferred_length: int) -> Array[String]:
	var pages: Array[String] = []
	var current := ""
	for character in text_value:
		current += character
		var is_break := character in ["。", "！", "？", "；"]
		if (current.length() >= preferred_length and is_break) or current.length() >= preferred_length + 34:
			pages.append(current.strip_edges())
			current = ""
	if not current.strip_edges().is_empty():
		pages.append(current.strip_edges())
	if pages.is_empty():
		pages.append(text_value)
	return pages


func _modal_eyebrow(modal_type: String) -> String:
	match modal_type:
		"social": return "INS · OFFICIAL UPDATE"
		"work_chat": return "MIMEOWWORK · NEW MESSAGE"
		"schedule": return "DIEGETIC UI · SCHEDULE"
		"audio": return "STUDIO PLAYBACK · V7"
		_: return "DOCUMENT VIEWER"


func _modal_style(modal_type: String) -> StyleBoxFlat:
	if modal_type == "audio":
		return _panel_style(Color("#15121D"), Color("#7ED6DC"), 20, 2)
	if modal_type == "complete":
		return _panel_style(Color("#FFF9FC"), Color("#E28DBB"), 20, 3)
	return _panel_style(Color("#FBF8FB"), Color("#D9AFCA"), 20, 2)


func _new_button(text_value: String, font_size: int) -> Button:
	var button := Button.new()
	button.text = text_value
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font", FONT)
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", Color("#FFF7FB"))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _panel_style(Color("#8B587C"), Color("#DCA2C4"), 10, 1))
	button.add_theme_stylebox_override("hover", _panel_style(Color("#A76590"), Color("#F0BDD8"), 10, 2))
	button.add_theme_stylebox_override("pressed", _panel_style(Color("#704663"), Color("#C984AA"), 10, 1))
	return button


func _new_label(
	text_value: String,
	font_size: int,
	color: Color,
	alignment: HorizontalAlignment,
	_use_display_font: bool = false
) -> Label:
	var label := Label.new()
	label.text = text_value
	label.horizontal_alignment = alignment
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _new_rich_label(text_value: String, font_size: int, color: Color) -> RichTextLabel:
	var label := RichTextLabel.new()
	label.bbcode_enabled = false
	label.fit_content = false
	label.scroll_active = false
	label.clip_contents = true
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.language = "zh"
	label.text = text_value
	label.add_theme_font_override("normal_font", FONT)
	label.add_theme_font_size_override("normal_font_size", font_size)
	label.add_theme_color_override("default_color", color)
	return label


func _panel_style(fill: Color, border: Color, radius: int, border_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	return style


func _clear_container(container: Container) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()


func _full_rect(control: Control) -> void:
	control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	control.grow_horizontal = Control.GROW_DIRECTION_BOTH
	control.grow_vertical = Control.GROW_DIRECTION_BOTH


func _play_click() -> void:
	if ui_sfx != null:
		ui_sfx.play()

extends Control

## 复用 intro_list 的 DialogueBox、Character、打字与淡入动画。
## 输入阶段使用底部输入框；不按成员替换为整块聊天窗口。
signal finished
const CAST = preload("res://scripts/onbroading/farewell_ai.gd")
const MAX_PLAYER_TURNS := 15
const FINAL_GOODBYES := {
	"韩叙言": "时间差不多了。今天就到这里吧，回去路上注意安全。",
	"林夏雨": "再拖下去我可真舍不得走了。那就说好了，以后还要见面。",
	"崔昰昀": "该说的差不多都说完了。走吧，再磨蹭天都要黑了。",
	"达米": "那今天就先到这里啦。姐姐回去以后也要好好休息！",
	"宋银雨": "时间不早了，今天就到这里。你也早点回去。",
}
const FOCUS_PRESS_DURATION := 0.07
const FOCUS_DEPARTURE_DURATION := 0.30
const FOCUS_PORTRAIT_DURATION := 0.42
const FOCUS_GHOST_RISE := 20.0
const FOCUS_GHOST_SCALE := 1.16
const OPENING_BACKGROUND_HOLD_DURATION := 0.45
const PLAYER_DEPARTURE_LINE := "时间差不多了。今天就先到这里吧……再见，大家。"

@onready var service = $AIService
@onready var idle_timer: Timer = $IdleTimer
@onready var departure_timer: Timer = $DepartureTimer
@onready var roster: Control = $Roster
@onready var background_blur: ColorRect = $BackgroundBlur
@onready var close_button: Button = $Close
@onready var end_conversation_button: TextureButton = $EndConversation
@onready var input_panel: Control = $InputPanel
@onready var input_background: TextureRect = $InputPanel/Background
@onready var choices: Control = $InputPanel/Choices
@onready var input_controls: Control = $InputPanel/InputControls
@onready var player_input: TextEdit = $InputPanel/InputControls/Input
@onready var input_title: Label = $InputPanel/InputControls/Title
@onready var speak_button: Button = $Speak

var host: Control
var started := false
var mode := "inactive"
var selected_member := ""
var turn_count := 0
var ai_busy := false
var ending_pending := false
var settled := false
var active_events: Array[Dictionary] = []
var event_cursor := 0
var pending_by_member: Dictionary = {}
var deferred_packets: Array[Dictionary] = []
var active_packet: Dictionary = {}
var pending_scene_events: Array[Dictionary] = []
var closing_events: Array[Dictionary] = []
var closure_active := false
var conversation_revision := 0
var focus_ticket := 0
var conversation_log: Array[Dictionary] = []
var drafts: Dictionary = {}
var affection_delta: Dictionary = {}
var offended_members: Dictionary = {}
var bubbles: Dictionary = {}
var focus_active := false
var direct_departure_active := false
var initial_choice_resolving := false
var input_text_guard := false
var input_validation_ticket := 0
var last_valid_input_text := ""
var proactive_notice_member := ""


func _ready() -> void:
	hide()
	for member in CAST.MEMBERS:
		var slot: Control = roster.get_node(String(CAST.IDS[member]))
		var person: TextureButton = slot.get_node("Person")
		var bubble: TextureButton = slot.get_node("Bubble")
		# Atlas 去掉素材透明留白，不改原图、位置或节点尺寸。
		person.texture_normal = _visible_region(person.texture_normal)
		bubble.texture_normal = _visible_region(bubble.texture_normal)
		person.pressed.connect(_open_member.bind(member))
		bubble.pressed.connect(_open_member.bind(member))
		bubbles[member] = bubble
		affection_delta[member] = 0
	$InputPanel/Choices/A.pressed.connect(_choose_speak)
	$InputPanel/Choices/B.pressed.connect(_choose_silence)
	$InputPanel/InputControls/Send.pressed.connect(_submit_input)
	player_input.gui_input.connect(_input_key)
	player_input.text_changed.connect(_on_player_input_text_changed)
	close_button.pressed.connect(_close_focus)
	end_conversation_button.pressed.connect(_on_end_conversation_pressed)
	speak_button.pressed.connect(_choose_speak)
	var style:=preload("res://scripts/ui/green_room.gd")
	var ui:=preload("res://scripts/ui/mimeow_theme.gd")
	for option in [$InputPanel/Choices/A,$InputPanel/Choices/B,speak_button,close_button]:
		style.chip(option,ui.MINT)
		option.add_theme_font_size_override("font_size",19)
		if option.has_node("Number"):
			option.alignment=HORIZONTAL_ALIGNMENT_CENTER
			option.get_node("Number").hide()
	style.input_style(player_input)
	style.place(player_input,305,505,457,68)
	style.action($InputPanel/InputControls/Send,Vector2(776,506),false)
	style.action(end_conversation_button,Vector2(1082,22),true)
	style.type_label(input_title,17,ui.INK,true)
	style.place(input_title,305,466,510,35)
	input_controls.get_node("Hint").hide()
	var panel:=ui.panel(input_controls,Rect2(282,455,587,140))
	input_controls.move_child(panel,0)
	input_background.self_modulate.a=0.
	for nameplate in roster.find_children("*","Label",true,false):
		style.type_label(nameplate,17,ui.INK,true)
	idle_timer.timeout.connect(_on_idle_timeout)
	departure_timer.timeout.connect(_on_departure_timeout)


func begin() -> void:
	if started:
		return
	started = true
	initial_choice_resolving = false
	show()
	host.hide_interaction_line()
	# 先只露出宿舍背景；五人总览属于选择后的正式交互，不提前盖住背景。
	roster.hide()
	background_blur.hide()
	background_blur.modulate.a = 1.0
	focus_active = false
	close_button.hide()
	end_conversation_button.hide()
	speak_button.hide()
	input_panel.hide()
	input_panel.modulate.a = 1.0
	input_background.hide()
	choices.hide()
	choices.modulate.a = 0.0
	input_controls.hide()
	mode = "opening_background"
	direct_departure_active = false
	departure_timer.stop()

	# 至少先渲染一帧清晰背景，再直接启用屏幕虚化；选项随后出现。
	await get_tree().process_frame
	await get_tree().create_timer(OPENING_BACKGROUND_HOLD_DURATION).timeout
	if not started or mode != "opening_background":
		return
	background_blur.show()
	await get_tree().process_frame
	if not started or mode != "opening_background":
		return
	input_panel.show()
	choices.show()
	choices.modulate.a = 1.0
	mode = "choice"
	departure_timer.start()


func _choose_speak() -> void:
	if mode == "choice":
		if initial_choice_resolving:
			return
		initial_choice_resolving = true
		mode = "choice_resolving"
		_finish_initial_choice()
	elif mode != "overview":
		return
	selected_member = ""
	_show_input()


func _choose_silence() -> void:
	if mode != "choice" or initial_choice_resolving:
		return
	initial_choice_resolving = true
	mode = "choice_resolving"
	_finish_initial_choice()
	_play_silent_departure()


func _finish_initial_choice() -> void:
	# 选完恢复五人总览；背景虚化继续常驻，直到场景转场。
	choices.hide()
	choices.modulate.a = 1.0
	input_panel.hide()
	roster.show()


func _play_silent_departure() -> void:
	mode = "silent_departure"
	ending_pending = true
	direct_departure_active = true
	idle_timer.stop()
	departure_timer.stop()
	end_conversation_button.hide()
	host.hide_interaction_line()
	await host.show_interaction_line({"speaker": "你", "text": "就...再见吧大家。"})
	while host.interaction_presenting or host.is_typing:
		await get_tree().process_frame
	await get_tree().create_timer(0.9).timeout
	_finish()


func _show_input() -> void:
	if ending_pending:
		return
	host.hide_interaction_line(false)
	mode = "input"
	choices.hide()
	input_background.show()
	input_controls.show()
	input_panel.show()
	close_button.visible = focus_active
	# 单人特写只保留“小叉”返回成员总览；右上角的大叉仅用于群聊时结束整段送别。
	end_conversation_button.visible = not focus_active
	speak_button.hide()
	input_title.text = "你 → 大家" if selected_member.is_empty() else "你 → " + selected_member
	player_input.text = String(drafts.get(selected_member, ""))
	last_valid_input_text = player_input.text
	_set_input_available()
	if not ai_busy:
		player_input.grab_focus()
	if focus_active and not selected_member.is_empty() and not host.character_image.visible:
		host.show_interaction_portrait(String(CAST.IDS[selected_member]))
	_reset_idle_timer()


func _input_key(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ENTER, KEY_KP_ENTER] and not event.shift_pressed:
		if player_input.has_ime_text():
			return
		player_input.accept_event()
		_submit_input()


func _set_input_available() -> void:
	# 仅锁输入，不加遮罩或更改素材颜色。
	player_input.editable = not ai_busy and not ending_pending
	$InputPanel/InputControls/Send.disabled = not player_input.editable


func _on_player_input_text_changed() -> void:
	_reset_idle_timer()
	if input_text_guard:
		return
	input_validation_ticket += 1
	_validate_player_input_after_layout(input_validation_ticket)


func _validate_player_input_after_layout(ticket: int) -> void:
	# TextEdit 在下一帧才更新折行；按实际可见行数限制，确保整段话始终装得下输入框。
	await get_tree().process_frame
	if ticket != input_validation_ticket or not is_instance_valid(player_input):
		return
	if player_input.get_total_visible_line_count() <= player_input.get_visible_line_count():
		last_valid_input_text = player_input.text
		return
	input_text_guard = true
	player_input.text = last_valid_input_text
	var last_line := maxi(player_input.get_line_count() - 1, 0)
	player_input.set_caret_line(last_line)
	player_input.set_caret_column(player_input.get_line(last_line).length())
	input_text_guard = false


func _submit_input() -> void:
	if ai_busy or ending_pending or mode != "input":
		return
	var line := player_input.text.strip_edges()
	if line.is_empty():
		return
	var target := selected_member
	var requested_exit := _player_wants_to_leave(line)
	# 玩家选择先开口时，上一条“有人想说话”的提示和对应草稿都不再占用对话框。
	if not proactive_notice_member.is_empty():
		proactive_notice_member = ""
		host.hide_interaction_line(false)
	conversation_log.append({"speaker": "你", "text": line, "addressed_to": "大家" if target.is_empty() else target})
	conversation_revision += 1
	# 玩家插话后，尚未亮起的旧因果链全部失效，后续回复必须改用新上下文。
	deferred_packets.clear()
	departure_timer.start()
	drafts.erase(target)
	player_input.text = ""
	player_input.release_focus()
	turn_count += 1
	if turn_count >= MAX_PLAYER_TURNS:
		_begin_turn_limit_goodbye()
		return
	if requested_exit:
		_begin_direct_departure()
		return
	# 任何新的玩家发言都会打断旧的待说内容；保留旧气泡会造成 NPC 无视玩家插话。
	pending_by_member.clear()
	pending_scene_events.clear()
	_refresh_bubbles()
	if target.is_empty():
		# 对大家的新发言开启新话题，个人输入草稿也全部作废。
		drafts.clear()
	var request_revision := conversation_revision
	ai_busy = true
	idle_timer.stop()
	mode = "waiting"
	_set_input_available()
	# 等回复时保留现场，不每次插入同一段气氛旁白。动作只在AI确有内容时出现。
	var response: Dictionary = await service.request_turn(conversation_log, line, target, turn_count, false, false)
	ai_busy = false
	_set_input_available()
	if not started or direct_departure_active:
		return
	var events: Array[Dictionary] = response["events"]
	_record_affection(target, events, response.get("severe_abuse", false) == true)
	_queue_events(events, request_revision)
	if focus_active and mode == "waiting" and pending_by_member.has(selected_member):
		# 已经在和谁说话，就只接收谁的回应；其他成员仍在各自头上冒泡。
		await _read_member_packet(selected_member)
	else:
		_show_overview()


func _queue_events(events: Array[Dictionary], revision: int, allow_observer_followup: bool = true) -> void:
	var packets: Array[Dictionary] = []
	var packet_member := ""
	var packet_events: Array[Dictionary] = []
	for index in events.size():
		var entry: Dictionary = events[index].duplicate(true)
		entry.erase("logged")
		var speaker := String(entry.get("speaker", ""))
		if ending_pending and index == events.size() - 1 and speaker == "旁白":
			closing_events = [entry]
			continue
		var owner := ""
		if CAST.MEMBERS.has(speaker):
			owner = speaker
			entry["character"] = CAST.IDS[speaker]
		elif speaker == "旁白":
			var actor := String(entry.get("actor", ""))
			if CAST.MEMBERS.has(actor):
				owner = actor
		if owner.is_empty():
			_append_event_packet(packets, packet_member, packet_events, revision, allow_observer_followup)
			packet_member = ""
			packet_events.clear()
			packets.append({
				"member": "", "events": [entry], "revision": revision,
				"resume": true, "allow_observer_followup": false,
			})
			continue
		if not packet_events.is_empty() and packet_member != owner:
			_append_event_packet(packets, packet_member, packet_events, revision, allow_observer_followup)
			packet_events.clear()
		packet_member = owner
		packet_events.append(entry)
	_append_event_packet(packets, packet_member, packet_events, revision, allow_observer_followup)

	# 严格按 AI 给出的现场顺序释放：任何时刻最多只出现一个新气泡。
	for packet in packets:
		if pending_by_member.is_empty() and pending_scene_events.is_empty() and active_packet.is_empty() and deferred_packets.is_empty():
			_expose_packet(packet)
		else:
			deferred_packets.append(packet)
	_refresh_bubbles()


func _append_event_packet(packets: Array[Dictionary], member: String, packet_events: Array[Dictionary], revision: int, allow_observer_followup: bool) -> void:
	if packet_events.is_empty():
		return
	packets.append({
		"member": member,
		"events": packet_events.duplicate(true),
		"revision": revision,
		"resume": false,
		"allow_observer_followup": allow_observer_followup,
	})


func _expose_packet(packet: Dictionary) -> void:
	var member := String(packet.get("member", ""))
	if member.is_empty():
		var scene_events: Array[Dictionary] = []
		scene_events.assign(packet.get("events", []))
		pending_scene_events.append_array(scene_events)
	else:
		pending_by_member[member] = packet
	_refresh_bubbles()


func _release_next_packet() -> bool:
	if deferred_packets.is_empty():
		return false
	var packet: Dictionary = deferred_packets.pop_front()
	# 同一批事件的后句已由模型按前句生成，无需再按“旧草稿”改写。
	packet["revision"] = conversation_revision
	packet["resume"] = true
	_expose_packet(packet)
	return true


func _open_member(member: String) -> void:
	if ai_busy or mode not in ["overview", "input"] or focus_active:
		return
	if not proactive_notice_member.is_empty():
		# 系统提示只负责引导点击；进入成员特写后由真正的 NPC 台词接管对话框。
		host.hide_interaction_line(false)
		if member == proactive_notice_member:
			proactive_notice_member = ""
	if mode == "input":
		drafts[selected_member] = player_input.text
	focus_ticket += 1
	var ticket := focus_ticket
	selected_member = member
	var focus_entered := await _enter_focus(member, ticket)
	if not focus_entered or ticket != focus_ticket or not started:
		return
	if pending_by_member.has(member):
		await _read_member_packet(member)
	elif not ending_pending:
		_show_input()
	else:
		_show_overview()


func _read_member_packet(member: String) -> void:
	if not pending_by_member.has(member):
		return
	var ticket := focus_ticket
	var packet: Dictionary = pending_by_member[member]
	pending_by_member.erase(member)
	active_packet = packet
	mode = "preparing"
	_refresh_bubbles()
	if int(packet["revision"]) < conversation_revision and not packet.get("resume", false) and not ai_busy:
		# 只用已经实际读到的话更新当前点击的人，绝不把其他待说草稿当成事实。
		ai_busy = true
		var revision := conversation_revision
		host.show_interaction_portrait(String(CAST.IDS[member]))
		var revised: Array[Dictionary] = await service.refresh_member_reply(
			conversation_log.duplicate(true), member, packet["events"], ending_pending)
		packet["events"] = revised
		packet["revision"] = revision
		ai_busy = false
		_set_input_available()
		if ticket != focus_ticket or not focus_active or selected_member != member:
			return
	_play_packet(packet)


func _enter_focus(member: String, ticket: int) -> bool:
	idle_timer.stop()
	mode = "transition"
	focus_active = true
	input_panel.hide()
	player_input.release_focus()
	speak_button.hide()
	close_button.hide()
	end_conversation_button.hide()

	var slot: Control = roster.get_node(String(CAST.IDS[member]))
	var person: TextureButton = slot.get_node("Person")
	var roster_states := _snapshot_roster_visuals()
	# 用一份裁掉透明留白的像素小人做视觉接力，不改变原节点或半身立绘布局。
	var ghost := TextureRect.new()
	ghost.name = "SelectedMemberTransition"
	ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ghost.texture = person.texture_normal
	ghost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ghost.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ghost.z_index = 160
	var start_rect := _control_rect_in_self(person)
	ghost.position = start_rect.position
	ghost.size = start_rect.size
	ghost.pivot_offset = ghost.size * 0.5
	add_child(ghost)

	# 第一拍：很短的按压蓄力，让点击立即有触感。
	var press := create_tween().set_parallel(true)
	press.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	press.tween_property(ghost, "scale", Vector2.ONE * 0.96, FOCUS_PRESS_DURATION)
	press.tween_property(ghost, "position:y", start_rect.position.y + 4.0, FOCUS_PRESS_DURATION)
	await press.finished
	if not _focus_transition_is_current(ticket, member):
		_cleanup_focus_transition(ghost, roster_states)
		return false

	# 第二拍：选中角色上浮，其他成员按距离错峰退场；背景保持常驻虚化。
	var focus := create_tween().set_parallel(true)
	var selected_index := CAST.MEMBERS.find(member)
	for index in CAST.MEMBERS.size():
		var roster_member: String = CAST.MEMBERS[index]
		var roster_slot: Control = roster.get_node(String(CAST.IDS[roster_member]))
		var delay := absf(float(index - selected_index)) * 0.018
		var base_position: Vector2 = roster_states[roster_slot]["position"]
		var exit_offset := -5.0 if roster_member == member else 8.0
		var exit_scale := 0.97 if roster_member == member else 0.985
		focus.tween_property(roster_slot, "modulate:a", 0.0, 0.20).set_delay(delay)
		focus.tween_property(roster_slot, "position:y", base_position.y + exit_offset, 0.24).set_delay(delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		focus.tween_property(roster_slot, "scale", Vector2.ONE * exit_scale, 0.24).set_delay(delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	focus.tween_property(ghost, "scale", Vector2.ONE * FOCUS_GHOST_SCALE, FOCUS_DEPARTURE_DURATION).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	focus.tween_property(ghost, "position:y", start_rect.position.y - FOCUS_GHOST_RISE, FOCUS_DEPARTURE_DURATION).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	await focus.finished
	if not _focus_transition_is_current(ticket, member):
		_cleanup_focus_transition(ghost, roster_states)
		return false
	roster.hide()
	_restore_roster_visuals(roster_states)

	# 第三拍：像素小人与半身立绘交叉溶解，避免硬切和尺寸突变。
	var dissolve := create_tween().set_parallel(true)
	dissolve.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	dissolve.tween_property(ghost, "modulate:a", 0.0, 0.28)
	dissolve.tween_property(ghost, "scale", Vector2.ONE * 1.25, 0.30)
	dissolve.tween_property(ghost, "position:y", start_rect.position.y - FOCUS_GHOST_RISE - 8.0, 0.30)
	await host.reveal_interaction_portrait(String(CAST.IDS[member]), FOCUS_PORTRAIT_DURATION)
	if dissolve.is_running():
		await dissolve.finished
	if is_instance_valid(ghost):
		ghost.queue_free()
	if not _focus_transition_is_current(ticket, member):
		return false

	# 最后才放出关闭按钮，避免它抢走主视觉的第一拍。
	close_button.pivot_offset = close_button.size * 0.5
	close_button.modulate.a = 0.0
	close_button.scale = Vector2.ONE * 0.82
	close_button.show()
	var close_reveal := create_tween().set_parallel(true)
	close_reveal.tween_property(close_button, "modulate:a", 1.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	close_reveal.tween_property(close_button, "scale", Vector2.ONE, 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await close_reveal.finished
	close_button.modulate.a = 1.0
	close_button.scale = Vector2.ONE
	return _focus_transition_is_current(ticket, member)


func _snapshot_roster_visuals() -> Dictionary:
	var states := {}
	for member in CAST.MEMBERS:
		var slot: Control = roster.get_node(String(CAST.IDS[member]))
		states[slot] = {
			"position": slot.position,
			"scale": slot.scale,
			"pivot_offset": slot.pivot_offset,
			"modulate": slot.modulate,
		}
		slot.pivot_offset = slot.size * 0.5
	return states


func _restore_roster_visuals(states: Dictionary) -> void:
	for node in states:
		var slot := node as Control
		if not is_instance_valid(slot):
			continue
		var state: Dictionary = states[node]
		slot.position = state["position"]
		slot.scale = state["scale"]
		slot.pivot_offset = state["pivot_offset"]
		slot.modulate = state["modulate"]


func _cleanup_focus_transition(ghost: TextureRect, roster_states: Dictionary) -> void:
	if is_instance_valid(ghost):
		ghost.queue_free()
	_restore_roster_visuals(roster_states)


func _focus_transition_is_current(ticket: int, member: String) -> bool:
	return started and focus_ticket == ticket and selected_member == member and mode == "transition"


func _control_rect_in_self(control: Control) -> Rect2:
	var global_rect := control.get_global_rect()
	var inverse := get_global_transform_with_canvas().affine_inverse()
	var local_start := inverse * global_rect.position
	var local_end := inverse * global_rect.end
	return Rect2(local_start, local_end - local_start)


func _play_packet(packet: Dictionary) -> void:
	input_panel.hide()
	player_input.release_focus()
	active_packet = packet
	active_events.assign(packet["events"])
	event_cursor = 0
	mode = "reading"
	_show_current_event()


func _show_current_event() -> void:
	var entry: Dictionary = active_events[event_cursor]
	# 当前窗口只允许被点击的成员与旁白，不在这里切换 selected_member。
	host.show_interaction_line(entry)


func _process(_delta: float) -> void:
	if started and mode == "reading":
		_commit_current_event()


func _commit_current_event() -> void:
	if host.interaction_presenting or host.is_typing or event_cursor >= active_events.size():
		return
	var entry: Dictionary = active_events[event_cursor]
	if not entry.get("logged", false):
		conversation_log.append({
			"speaker": entry["speaker"],
			"text": entry["text"],
			"actor": entry.get("actor", ""),
		})
		entry["logged"] = true
		conversation_revision += 1


func _advance_event() -> void:
	if host.is_transitioning or host.interaction_presenting:
		return
	if host.is_typing:
		host.complete_interaction_text()
		_commit_current_event()
		return
	_commit_current_event()
	event_cursor += 1
	if event_cursor < active_events.size():
		_show_current_event()
		return
	var completed_member := String(active_packet.get("member", ""))
	var was_scene_action := completed_member.is_empty()
	var allow_observer_followup := bool(active_packet.get("allow_observer_followup", false))
	active_events.clear()
	active_packet.clear()
	var released_next := _release_next_packet()
	if not was_scene_action and allow_observer_followup and not ending_pending and not released_next:
		# 不阻塞玩家操作；其他成员只对已经实际显示过的台词做新反应。
		_request_observer_followups(completed_member, conversation_revision)
	if closure_active:
		_finish()
	elif released_next:
		# 回到五人画面后才让下一位的气泡出现，玩家仍可选择主动插话。
		_show_overview(false)
	elif ending_pending or was_scene_action:
		_show_overview()
	else:
		_show_input()


func _request_observer_followups(latest_speaker: String, revision: int) -> void:
	var reactions: Array[Dictionary] = await service.request_observer_reactions(
		conversation_log.duplicate(true), latest_speaker)
	# 玩家已经继续说话或读了别的内容时，丢弃基于旧现场生成的反应。
	if not started or revision != conversation_revision or reactions.is_empty():
		return
	_queue_events(reactions, revision, false)


func _input(event: InputEvent) -> void:
	if not started:
		return
	if mode == "awaiting_final_click" and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		get_viewport().set_input_as_handled()
		_finish()
		return
	if close_button.visible and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var local_point: Vector2 = close_button.get_global_transform_with_canvas().affine_inverse() * event.position
		if Rect2(Vector2.ZERO, close_button.size).has_point(local_point):
			_close_focus()
			get_viewport().set_input_as_handled()
			return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE and close_button.visible:
		_close_focus()
		get_viewport().set_input_as_handled()
		return
	if mode != "reading":
		return
	var advance: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		advance = true
	if advance:
		get_viewport().set_input_as_handled()
		_advance_event()


func _close_focus() -> void:
	focus_ticket += 1
	if mode == "input":
		drafts[selected_member] = player_input.text
	if mode == "preparing" and not active_packet.is_empty():
		# 更新中的草稿回到原成员名下，异步返回也不能擅自重新打开窗口。
		pending_by_member[selected_member] = active_packet
	elif mode == "reading" and not active_packet.is_empty():
		_commit_current_event()
		var first_unread := event_cursor
		if event_cursor < active_events.size() and active_events[event_cursor].get("logged", false):
			first_unread += 1
		if first_unread < active_events.size():
			var unread: Array[Dictionary] = active_events.slice(first_unread)
			var member := String(active_packet.get("member", ""))
			if member.is_empty():
				pending_scene_events.append_array(unread)
			else:
				pending_by_member[member] = {
					"member": member, "events": unread,
					"revision": conversation_revision, "resume": true,
					"allow_observer_followup": active_packet.get("allow_observer_followup", false),
				}
	active_events.clear()
	active_packet = {}
	_show_overview()


func _show_overview(show_group_input: bool = true) -> void:
	host.hide_interaction_line()
	input_panel.hide()
	player_input.release_focus()
	focus_active = false
	close_button.hide()
	end_conversation_button.visible = not ending_pending
	roster.show()
	selected_member = ""
	speak_button.visible = not ending_pending and not show_group_input
	mode = "overview"
	_refresh_bubbles()
	if ending_pending and pending_by_member.is_empty() and not ai_busy:
		_start_closure()
	elif not pending_scene_events.is_empty():
		var actions := pending_scene_events.duplicate(true)
		pending_scene_events.clear()
		_play_packet({"member": "", "events": actions})
		speak_button.hide()
	elif show_group_input and not ending_pending:
		_show_input()
	else:
		_reset_idle_timer()
	_show_proactive_speech_notice()


func _start_closure() -> void:
	host.hide_interaction_line()
	input_panel.hide()
	focus_active = false
	close_button.hide()
	end_conversation_button.hide()
	speak_button.hide()
	roster.show()
	closure_active = true
	if closing_events.is_empty():
		closing_events = [service._ending_narration()]
	_play_packet({"member": "", "events": closing_events})


func _refresh_bubbles() -> void:
	for member in bubbles:
		bubbles[member].visible = pending_by_member.has(member)


func _reset_idle_timer() -> void:
	idle_timer.stop()
	if started and not ai_busy and not ending_pending and pending_by_member.is_empty() and mode in ["overview", "input"]:
		idle_timer.start()


func _on_idle_timeout() -> void:
	if ai_busy or ending_pending or not started or not pending_by_member.is_empty():
		return
	ai_busy = true
	var revision := conversation_revision
	var response: Dictionary = await service.request_turn(conversation_log, "", "", turn_count, true, false)
	ai_busy = false
	if not started or direct_departure_active:
		return
	var events: Array[Dictionary] = response["events"]
	proactive_notice_member = _first_speaking_member(events)
	_queue_events(events, revision)
	_show_proactive_speech_notice()
	if mode in ["overview", "input"] and selected_member.is_empty() and player_input.text.strip_edges().is_empty() and not pending_scene_events.is_empty():
		_show_overview()


func _show_proactive_speech_notice() -> void:
	if (
		proactive_notice_member.is_empty()
		or not pending_by_member.has(proactive_notice_member)
		or mode not in ["overview", "input"]
		or focus_active
	):
		return
	# 旁白提示临时接管底部区域，避免输入框盖住它；此时保留五人总览和头顶气泡。
	input_panel.hide()
	player_input.release_focus()
	speak_button.hide()
	mode = "overview"
	host.show_interaction_line({
		"speaker": "旁白",
		"text": _speech_notice_text(proactive_notice_member),
	})


static func _first_speaking_member(events: Array) -> String:
	for entry in events:
		if entry is Dictionary:
			var speaker := String(entry.get("speaker", ""))
			if CAST.MEMBERS.has(speaker):
				return speaker
	return ""


static func _speech_notice_text(member: String) -> String:
	return "（%s有话想说）" % member.strip_edges()


func _on_departure_timeout() -> void:
	if started and not settled:
		_begin_direct_departure()


func _begin_turn_limit_goodbye() -> void:
	ending_pending = true
	ai_busy = false
	mode = "final_goodbye_presenting"
	_set_input_available()
	focus_ticket += 1
	idle_timer.stop()
	departure_timer.stop()
	input_panel.hide()
	player_input.release_focus()
	close_button.hide()
	end_conversation_button.hide()
	speak_button.hide()
	focus_active = false
	roster.hide()
	pending_by_member.clear()
	deferred_packets.clear()
	pending_scene_events.clear()
	proactive_notice_member = ""
	active_events.clear()
	active_packet = {}
	closing_events.clear()
	_refresh_bubbles()
	var member: String = String(CAST.MEMBERS.pick_random())
	await host.show_interaction_line({
		"speaker": member,
		"character": CAST.IDS[member],
		"text": String(FINAL_GOODBYES[member]),
		"foreground_dialogue": true,
	})
	while started and (host.interaction_presenting or host.is_typing):
		await get_tree().process_frame
	if started:
		mode = "awaiting_final_click"


func _begin_direct_departure() -> void:
	if direct_departure_active or settled:
		return
	direct_departure_active = true
	ending_pending = true
	conversation_revision += 1
	focus_ticket += 1
	idle_timer.stop()
	departure_timer.stop()
	pending_by_member.clear()
	deferred_packets.clear()
	pending_scene_events.clear()
	proactive_notice_member = ""
	active_events.clear()
	active_packet = {}
	closing_events = [service._ending_narration()]
	_refresh_bubbles()
	_start_closure()


func _on_end_conversation_pressed() -> void:
	if not started or ending_pending or mode in ["opening_background", "choice", "choice_resolving"]:
		return
	_begin_player_departure()


func _begin_player_departure() -> void:
	if direct_departure_active or settled:
		return
	direct_departure_active = true
	ending_pending = true
	conversation_revision += 1
	focus_ticket += 1
	idle_timer.stop()
	departure_timer.stop()
	pending_by_member.clear()
	deferred_packets.clear()
	pending_scene_events.clear()
	proactive_notice_member = ""
	active_events.clear()
	active_packet = {}
	closing_events.clear()
	_refresh_bubbles()
	mode = "player_departure"
	input_panel.hide()
	player_input.release_focus()
	close_button.hide()
	end_conversation_button.hide()
	speak_button.hide()
	focus_active = false
	roster.show()
	host.hide_interaction_line()
	await host.show_interaction_line({"speaker": "你", "text": PLAYER_DEPARTURE_LINE})
	while started and (host.interaction_presenting or host.is_typing):
		await get_tree().process_frame
	if not started:
		return
	await get_tree().create_timer(0.9).timeout
	if started:
		_finish()


func _record_affection(target: String, events: Array[Dictionary], severe: bool) -> void:
	if severe:
		if CAST.MEMBERS.has(target):
			offended_members[target] = true
		else:
			for member in CAST.MEMBERS:
				offended_members[member] = true
		return
	var recipients: Array[String] = []
	if CAST.MEMBERS.has(target):
		recipients.append(target)
	for entry in events:
		var member := String(entry.get("speaker", ""))
		if CAST.MEMBERS.has(member) and not recipients.has(member):
			recipients.append(member)
	for member in recipients:
		affection_delta[member] = int(affection_delta[member]) + 1


func _finish() -> void:
	if settled:
		return
	settled = true
	started = false
	focus_active = false
	proactive_notice_member = ""
	idle_timer.stop()
	departure_timer.stop()
	end_conversation_button.hide()
	host.hide_interaction_line()
	# 新手送别：正常参与或安静告别也给每位成员少量正向结算。
	for member in CAST.MEMBERS:
		if not offended_members.has(member):
			affection_delta[member] = maxi(1, int(affection_delta[member]))
	Global.set_meta("farewell_affection_delta", affection_delta.duplicate(true))
	var existing: Variant = GameState.variables.get("affection", {})
	var totals: Dictionary = existing.duplicate(true) if existing is Dictionary else {}
	for member in CAST.MEMBERS:
		totals[member] = int(totals.get(member, 0)) + int(affection_delta[member])
	GameState.variables["affection"] = totals
	GameState.flags["farewell_completed"] = true
	hide()
	finished.emit()


static func _player_wants_to_leave(line: String) -> bool:
	# 识别一句真正的结束语，不把“还没说完”“不要结束对话”或引用误判成退出。
	var ending := RegEx.new()
	ending.compile("(?:^|[，。！？,!?；;])\\s*(?:好[的吧]?|嗯|那|我|我们|大家|今天|这次|先|就|暂时|真的|也|跟你|和你|跟大家|和大家)*[，, ]*(?:拜拜|再见|回见|先走了|我先走了|我走了|走了|撤了|下次再聊|没什么话想说了|没什么想说了|没什么可说了|没话说了|没话想说了|不想说了|不想聊了|(?:说|聊)到这(?:里|儿)?|到这里|就这样|结束对话|结束道别)(?:了|吧|啊|啦|呢|哦|就好)*[。！？.!?～~ ]*(?:$|[，,])")
	return ending.search(line.strip_edges()) != null


func _visible_region(texture: Texture2D) -> Texture2D:
	if texture is AtlasTexture:
		return texture
	var atlas := AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = texture.get_image().get_used_rect()
	return atlas

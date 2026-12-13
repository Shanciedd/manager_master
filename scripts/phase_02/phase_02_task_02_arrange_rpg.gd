extends "res://scripts/phase_02/phase_02_task_02.gd"

## 第二阶段 · 任务 2 的自由协调 RPG 段。
## 该场景可独立运行；前段电话剧情只负责在切换前写入可选的 AI 记忆快照。

const INTRO_CONTEXT_KEY := "phase_02_task_02_arrange_context"
const ARRANGE_PLAYER_VISUAL_SCALE := 0.20
const NPC_MOVEMENT_RADIUS := 28.0
const NPC_MOVEMENT_OFFSET := Vector2(0, 34)
const MAP_BUTTON_HOVER_SCALE := 1.025
const MAP_BUTTON_HOVER_DURATION := 0.12
const ARRANGE_INTRO_GLOSSARY_TERMS: Array[String] = [
	"mimeowwork", "ar", "jayden", "eleven", "culture"
]

var briefing_overlay: Control
var undo_limit := MAX_UNDO_ACTIONS
var npc_movement_shapes: Dictionary = {}


func _ready() -> void:
	var studio: Dictionary = GameState.variables.get("phase_02_task_01_result", {}).get("studio", {})
	undo_limit = MAX_UNDO_ACTIONS + int(bool(studio.get("bonus", false)))
	members = Global.get_debut_member_ids()
	focus_member_id = Global.get_phase_2_focus_member_id()
	contact_holder_id = members[0]
	_restore_phase02_glossary_context()
	unlocked_notes = GLOSSARY.get_seen()
	notebook_has_unread = GLOSSARY.has_unread()
	ai_service = AI_SERVICE_SCRIPT.new()
	add_child(ai_service)
	_restore_intro_context()
	_build_arrange_scene()
	_disable_native_tooltips(self)
	_update_hud()
	call_deferred("_show_arrange_briefing")


func _interaction_streaming_enabled() -> bool:
	# 本自由协调场景按完整 reply 流式展示；不会等待整段 JSON 全部生成。
	return true


func _player_reply_gate_enabled() -> bool:
	# 玩家发言先停留在 RPG 对话框；收到完整回复后才开放粉色继续键。
	return true


func _restore_phase02_glossary_context() -> void:
	# 任务二自由协调段既可由前置剧情进入，也可在编辑器中独立运行。
	# 先恢复任务一存下的 overall 词条，再补齐进入本段前必然已读到的任务二词条。
	var task01_result: Variant = GameState.variables.get("phase_02_task_01_result", {})
	if typeof(task01_result) == TYPE_DICTIONARY:
		var restored_terms: Variant = task01_result.get("unlocked_terms", [])
		if typeof(restored_terms) == TYPE_ARRAY:
			for raw_term in restored_terms:
				GLOSSARY.unlock(String(raw_term))
	for entry_id in ARRANGE_INTRO_GLOSSARY_TERMS:
		GLOSSARY.unlock(entry_id)


func _process(delta: float) -> void:
	super(delta)
	if utility_bar != null:
		utility_bar.visible = task_started and not ending_shown
		var undo_unavailable := ai_busy or deadline_forced or action_snapshots.is_empty()
		undo_button.disabled = undo_unavailable or undo_actions_used >= undo_limit
		undo_button.text = "撤销行动 %d/%d" % [undo_actions_used, undo_limit]
		reroll_button.disabled = undo_unavailable or String(action_snapshots[-1]["kind"]) not in ["talk", "free_action"] if not action_snapshots.is_empty() else true
	_sync_player_movement()


func _move_player(_delta: float) -> void:
	# 位移和行走动画完全交给办公室共用的 PlayerControl/CharacterBody2D。
	pass


func _sync_player_movement() -> void:
	if not player_actor is CharacterBody2D:
		return
	var controller := player_actor as CharacterBody2D
	var movement_enabled := _world_is_interactive()
	controller.set_physics_process(movement_enabled)
	if not movement_enabled:
		controller.velocity = Vector2.ZERO
		if player_visual != null and player_visual.has_method("body_state"):
			player_visual.call("body_state", Vector2.ZERO)


func _create_player_actor(position: Vector2) -> void:
	super(position)
	# 办公室共用 PlayerBody 的默认显示比例是 0.2；只缩放美术，不缩放碰撞体。
	var layered_sprite := player_visual.get_node_or_null("Node2D") as Node2D
	if layered_sprite != null:
		layered_sprite.scale = Vector2.ONE * ARRANGE_PLAYER_VISUAL_SCALE


func _build_npc_movement_blockers() -> void:
	npc_movement_shapes.clear()
	for actor_id_value in actor_nodes:
		var actor_id := String(actor_id_value)
		var actor := actor_nodes[actor_id] as Node2D
		if actor == null:
			continue
		var blocker := StaticBody2D.new()
		blocker.name = "主控避让碰撞"
		blocker.collision_layer = 16
		blocker.collision_mask = 0
		actor.add_child(blocker)
		var collision := CollisionShape2D.new()
		collision.name = "主控避让范围"
		collision.position = _actor_visual_anchor(actor) + NPC_MOVEMENT_OFFSET
		var circle := CircleShape2D.new()
		circle.radius = NPC_MOVEMENT_RADIUS
		collision.shape = circle
		blocker.add_child(collision)
		npc_movement_shapes[actor_id] = collision
	_sync_npc_movement_blockers()


func _sync_npc_movement_blockers() -> void:
	for actor_id_value in npc_movement_shapes:
		var actor_id := String(actor_id_value)
		var collision := npc_movement_shapes[actor_id] as CollisionShape2D
		if collision == null:
			continue
		var active_here := (actor_id == "director" and current_location == "rest_room") or (actor_id != "director" and current_location == "practice_room")
		collision.disabled = not active_here


func _set_location(location_id: String, announce := true) -> void:
	super(location_id, announce)
	_sync_npc_movement_blockers()


func _build_arrange_scene() -> void:
	_build_world()
	_build_npc_movement_blockers()
	_build_hud()
	_build_interaction_overlay()
	_build_phone_overlay()
	_build_notebook_overlay()
	_build_notice_overlay()
	_build_clue_overlay()
	_build_world_narration_overlay()
	_build_map_overlay()
	_build_solution_overlay()
	_build_loading_overlay()
	_build_ending_overlay()
	_build_task_utilities()
	_style_hud()
	ui_sfx = AudioStreamPlayer.new()
	ui_sfx.stream = UI_SFX
	ui_sfx.volume_db = -9.0
	add_child(ui_sfx)


func _build_map_overlay() -> void:
	super()
	if map_overlay == null:
		return
	_connect_map_button_hover("休息室入口", "休息室入口美术")
	_connect_map_button_hover("走廊入口", "走廊入口美术")
	_connect_map_button_hover("练习室入口", "练习室入口美术")
	_connect_map_button_hover("电梯间入口", "电梯入口美术")
	_connect_map_button_hover("关闭地图", "地图关闭图标美术")


func _connect_map_button_hover(button_name: String, artwork_name: String) -> void:
	var button := map_overlay.get_node_or_null(button_name) as Button
	var artwork := map_overlay.get_node_or_null(artwork_name) as TextureRect
	if button == null or artwork == null:
		return
	artwork.pivot_offset = button.position + button.size * 0.5 - artwork.position
	button.mouse_entered.connect(_animate_map_button_hover.bind(artwork, true))
	button.mouse_exited.connect(_animate_map_button_hover.bind(artwork, false))
	button.pressed.connect(_reset_map_button_hover.bind(artwork))


func _animate_map_button_hover(artwork: TextureRect, hovered: bool) -> void:
	var previous_tween := artwork.get_meta("map_hover_tween", null) as Tween
	if previous_tween != null and previous_tween.is_valid():
		previous_tween.kill()
	var target_scale := Vector2.ONE * (MAP_BUTTON_HOVER_SCALE if hovered else 1.0)
	var hover_tween := artwork.create_tween()
	hover_tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	hover_tween.tween_property(artwork, "scale", target_scale, MAP_BUTTON_HOVER_DURATION)
	artwork.set_meta("map_hover_tween", hover_tween)


func _reset_map_button_hover(artwork: TextureRect) -> void:
	var previous_tween := artwork.get_meta("map_hover_tween", null) as Tween
	if previous_tween != null and previous_tween.is_valid():
		previous_tween.kill()
	artwork.scale = Vector2.ONE


func _restore_intro_context() -> void:
	var saved_context: Variant = GameState.variables.get(INTRO_CONTEXT_KEY, {})
	if typeof(saved_context) == TYPE_DICTIONARY:
		ai_service.restore_memory(saved_context)
	if ai_service.history.render_for(["li"], {}, false) == "（暂无相关记录）":
		ai_service.history.add_event("李智妍", "JAYDEN 老师临时要用九点的录音档期，把今晚录音成员的录音提前到七点。你先内部协调，五点前给我回电答复。", ["li"], "call", "16:30:00")


func _show_arrange_briefing() -> void:
	briefing_overlay = _new_overlay("协调任务说明")
	var background := briefing_overlay.get_child(0) as ColorRect
	background.color = Color("#171729ad")
	var card := UI.panel(briefing_overlay,Rect2(232,85,688,478))
	UI.label(card,Rect2(44,30,590,30),"CR:OWN      /      16:30  —  17:00",15,UI.PLUM)
	UI.label(card,Rect2(44,75,610,48),"同一个人，两个房间",30)
	UI.label(card,Rect2(44,135,598,72),"李智妍想把%s的录音从 21:00 提到 19:00。那时，三个人都该在练习室。" % Global.get_character_name(focus_member_id),20,UI.INK,false,true)
	var items := [["练习室", "确认成员状态"], ["休息室", "找郑多温核对排练"], ["手机", "查日程，给李智妍答复"]]
	for i in items.size():
		UI.label(card,Rect2(45,232+43*i,140,35),items[i][0],17,UI.PLUM)
		UI.label(card,Rect2(197,232+43*i,410,35),items[i][1],18)
	if undo_limit > MAX_UNDO_ACTIONS:
		UI.label(card,Rect2(44,384,315,51),"录音室复盘    /    撤销次数 +1",16,UI.PLUM)
	UI.primary(UI.button(card,Rect2(438,382,207,54),"开始协调",_start_arrange_task,UI.INK,19))
	briefing_overlay.z_index = 1000
	briefing_overlay.show()
	_animate_overlay_in(briefing_overlay)


func _start_arrange_task() -> void:
	MusicManager.change_music("daytime",1.1)
	_play_click()
	if briefing_overlay != null:
		briefing_overlay.hide()
	task_started = true
	_align_active_panels()
	var free_roam_root := get_node_or_null("阶段二RPG可编辑UI") as Control
	if free_roam_root != null:
		free_roam_root.show()
	if rpg_hud != null:
		rpg_hud.show()
	_set_location("practice_room", false)
	_sync_player_movement()



# 撤销和重新生成共用行动前快照，提示次数、电话状态与 AI 账本一起回滚。
const MAX_UNDO_ACTIONS := 5
const SNAPSHOT_FIELDS := [
	"facts", "consulted", "unlocked_notes", "notebook_has_unread", "contact_unlocked",
	"remaining_seconds", "action_count", "current_location", "interaction_mode",
	"current_room_target", "selected_room_targets", "current_phone_target",
	"session_transcripts", "interaction_action_mode", "clues_found", "clue_notice_queue",
	"active_clue_notice", "director_talk_count", "director_hint_checked", "jayden_call_attempts",
	"jayden_call_blocked", "jayden_call_connected", "jayden_call_opening_index",
	"jayden_waiting_decision", "phone_selected_contact_id", "phone_contacts_expanded",
	"room_reply_queue", "room_reply_index", "room_reply_ready", "room_player_prompt_visible",
	"dialogue_history", "world_narration_return_to_phone"
]
var action_snapshots: Array[Dictionary] = []
var undo_actions_used := 0
var replay_overlay: Control
var history_overlay: Control
var history_body: RichTextLabel
var history_count_label: Label
var utility_bar: VBoxContainer
var undo_button: Button
var reroll_button: Button


func _build_task_utilities() -> void:
	utility_bar = VBoxContainer.new()
	utility_bar.name = "右侧任务工具栏"
	utility_bar.position = rpg_hud.position + clue_button.position + Vector2(0, clue_button.size.y + 6)
	utility_bar.add_theme_constant_override("separation", 6)
	utility_bar.z_index = 600
	add_child(utility_bar)
	var replay_button := _new_utility_board_button("任务回放", "RE", "action")
	replay_button.pressed.connect(_open_task_replay)
	utility_bar.add_child(replay_button)
	var history_button := _new_utility_board_button("对话历史", "HIS", "clue")
	history_button.pressed.connect(_open_dialogue_history)
	utility_bar.add_child(history_button)
	undo_button = _new_utility_board_button("撤销行动 0/5", "UNDO", "action")
	undo_button.pressed.connect(_undo_action)
	utility_bar.add_child(undo_button)
	reroll_button = _new_utility_board_button("重新生成", "RETRY", "clue")
	reroll_button.pressed.connect(_reroll_action)
	utility_bar.add_child(reroll_button)
	utility_bar.hide()
	replay_overlay = _new_overlay("任务回放")
	replay_overlay.z_index = 700
	var card := _new_modal_card(replay_overlay, Rect2(226, 84, 700, 492), Color("#FBF9FB"))
	var body := _new_rich_label(_task_replay_text(), 18, Color("#554452"))
	body.position = Vector2(32, 28)
	body.size = Vector2(636, 374)
	body.scroll_active = true
	card.add_child(body)
	var close := _new_button("返回", Vector2(120, 42), Color("#73578B"))
	close.position = Vector2(546, 420)
	close.pressed.connect(replay_overlay.hide)
	card.add_child(close)
	_build_dialogue_history_overlay()


func _style_hud() -> void:
	rpg_hud.get_node("地点时间底图").hide()
	rpg_hud.get_node("倒计时底图").hide()
	var clock := UI.panel(rpg_hud,Rect2(24,18,289,51),UI.INK,UI.INK,2)
	rpg_hud.move_child(clock,0)
	for i in 3:
		var item: Label = [hud_location_label,hud_clock,hud_time_left][i]
		item.begin_bulk_theme_override()
		item.add_theme_font_override("font",UI.face())
		item.add_theme_font_size_override("font_size",18)
		item.add_theme_color_override("font_color",UI.PAPER if i != 2 else UI.MINT)
		item.end_bulk_theme_override()
		item.position = Vector2(30+i*94,22)
		item.size = Vector2(92,42)
	for i in 4:
		var entry: TextureButton = [phone_button, notebook_button,map_button,solution_entry_button][i]
		entry.position = Vector2(762+i*96,18)
		entry.size = Vector2(86,47)
		entry.self_modulate.a = 0.0
		entry.focus_mode = Control.FOCUS_ALL
		var style := UI.panel(entry,Rect2(0,0,86,47),UI.INK if i == 3 else UI.PAPER,UI.PLUM,2)
		UI.label(style,Rect2(0,0,86,47),["手机","笔记","地图","方案"][i],17,UI.PAPER if i == 3 else UI.INK,true)
		entry.mouse_entered.connect(func(): style.modulate = Color("#cfcfff"))
		entry.mouse_exited.connect(func(): style.modulate = Color.WHITE)
		entry.focus_entered.connect(func(): style.modulate = Color("#cfcfff"))
		entry.focus_exited.connect(func(): style.modulate = Color.WHITE)
	for dot in notebook_notification_dots:
		if dot.get_parent() == notebook_button:
			dot.texture = null
			dot.position = Vector2(69,6)
			dot.size = Vector2(8,8)
			UI.panel(dot,Rect2(0,0,8,8),Color("#8774d0"),UI.PAPER,0)
	free_action_button.position = Vector2(962,86)
	clue_button.position = Vector2(962,124)
	utility_bar.position = rpg_hud.position + clue_button.position + Vector2(0,38)


func _align_active_panels() -> void:
	for overlay in [solution_overlay, clue_overlay, history_overlay]:
		var card := overlay.get_child(1) as Control
		card.position.x = minf(card.position.x, utility_bar.position.x - 14.0 - card.size.x)


func _new_utility_board_button(title: String, badge_text: String, variant: String) -> Button:
	# 与 GO / LOG 共用尺寸、描边和功能章；原有焦点、信号和可用性规则不变。
	var button := _new_hud_board_button(title, variant)
	button.focus_mode = Control.FOCUS_ALL
	(button.get_node("功能章/功能代号") as Label).text = badge_text
	button.add_theme_stylebox_override("disabled",UI.box(Color("#eeeeF4ee"),Color("#d1d1df"),1))
	button.add_theme_color_override("font_disabled_color",Color("#808097"))
	return button


func _build_dialogue_history_overlay() -> void:
	history_overlay = _new_overlay("全部历史对话")
	history_overlay.z_index = 710
	var card := _new_modal_card(history_overlay, Rect2(176, 58, 800, 532), Color("#FFF9F2"))
	card.name = "对话历史手账"
	var card_style := _panel_style(Color("#FFF9F2"), Color("#C97DA6"), 16, 2)
	card_style.shadow_color = Color(0.11, 0.07, 0.15, 0.48)
	card_style.shadow_size = 16
	card_style.shadow_offset = Vector2(7, 8)
	card.add_theme_stylebox_override("panel", card_style)

	var header := Panel.new()
	header.position = Vector2(18, 18)
	header.size = Vector2(764, 78)
	header.add_theme_stylebox_override("panel", _panel_style(Color("#F8E4EF"), Color("#7FBBC8"), 8, 2))
	card.add_child(header)
	var eyebrow := _new_label("CONVERSATION ARCHIVE  /  16:30—17:00", 10, Color("#A14E7B"), HORIZONTAL_ALIGNMENT_LEFT)
	eyebrow.position = Vector2(24, 10)
	eyebrow.size = Vector2(500, 18)
	header.add_child(eyebrow)
	var title := _new_label("全部历史对话", 25, Color("#50365F"), HORIZONTAL_ALIGNMENT_LEFT)
	title.position = Vector2(22, 27)
	title.size = Vector2(360, 42)
	header.add_child(title)
	var archive_tag := _new_label("LOG  ✦", 11, Color("#FFF8EA"), HORIZONTAL_ALIGNMENT_CENTER)
	archive_tag.position = Vector2(624, 20)
	archive_tag.size = Vector2(112, 38)
	archive_tag.add_theme_stylebox_override("normal", _panel_style(Color("#C85D93"), Color("#76558A"), 5, 2))
	header.add_child(archive_tag)

	var scroll_frame := Panel.new()
	scroll_frame.position = Vector2(28, 112)
	scroll_frame.size = Vector2(744, 344)
	scroll_frame.add_theme_stylebox_override("panel", _panel_style(Color("#FFFCF7"), Color("#D9B4C7"), 8, 1))
	card.add_child(scroll_frame)
	var scroll := ScrollContainer.new()
	scroll.name = "历史滚动区"
	scroll.position = Vector2(15, 13)
	scroll.size = Vector2(714, 318)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll_frame.add_child(scroll)
	history_body = _new_rich_label("", 15, Color("#554452"))
	history_body.name = "历史正文"
	history_body.custom_minimum_size = Vector2(686, 300)
	history_body.fit_content = true
	history_body.add_theme_constant_override("line_separation", 7)
	scroll.add_child(history_body)
	_style_vertical_scrollbar(scroll.get_v_scroll_bar(), Color("#CA6597"))

	history_count_label = _new_label("共 0 条记录", 12, Color("#8E7185"), HORIZONTAL_ALIGNMENT_LEFT)
	history_count_label.position = Vector2(32, 474)
	history_count_label.size = Vector2(390, 34)
	card.add_child(history_count_label)
	var close := _new_button("返回现场", Vector2(142, 42), Color("#73578B"))
	close.position = Vector2(628, 470)
	close.pressed.connect(_close_dialogue_history)
	card.add_child(close)


func _open_dialogue_history() -> void:
	if not task_started or ai_busy or ending_shown:
		return
	_play_click()
	history_body.text = _dialogue_history_text()
	history_count_label.text = "共 %d 条记录 · 按发生顺序收录" % dialogue_history.size()
	history_overlay.show()
	_animate_overlay_in(history_overlay)
	if history_body.get_parent() is ScrollContainer:
		(history_body.get_parent() as ScrollContainer).scroll_vertical = 0


func _close_dialogue_history() -> void:
	if history_overlay == null or not history_overlay.visible:
		return
	_play_click()
	history_overlay.hide()


func _dialogue_history_text() -> String:
	if dialogue_history.is_empty():
		return "[center][color=#9A8795]\n\n还没有历史对话。\n和现场人物沟通或拨打电话后，记录会按顺序出现在这里。[/color][/center]"
	var blocks: Array[String] = []
	for raw_entry in dialogue_history:
		var entry: Dictionary = ai_service.resolve_display_payload(raw_entry, _task_state_for_ai())
		var speaker := "你" if bool(entry.get("player", false)) else String(entry.get("speaker", "旁白"))
		if speaker == "系统":
			continue
		var session_label := _history_session_label(
			String(entry.get("session", "")),
			String(entry.get("location", ""))
		)
		var time_label := String(entry.get("time", "16:30"))
		var speaker_color := SPEAKER_NAME_PALETTE.hex_for(speaker)
		var narration := _player_named_narration(String(entry.get("narration", "")).strip_edges())
		var dialogue := String(entry.get("dialogue", "")).strip_edges()
		if speaker == "旁白":
			dialogue = _player_named_narration(dialogue)
		var text_lines: Array[String] = []
		if not narration.is_empty() and narration != "等待":
			text_lines.append("[color=#8A7B86]%s[/color]" % _bbcode_escape(narration))
		if bool(entry.get("player", false)):
			text_lines.append("你：%s" % _bbcode_escape(dialogue))
		elif speaker == "旁白":
			text_lines.append(_bbcode_escape(dialogue))
		else:
			text_lines.append(_bbcode_escape(dialogue))
		blocks.append(
			"[color=#A58B9D]%s · %s[/color]  [color=%s][b]%s[/b][/color]\n%s"
			% [time_label, _bbcode_escape(session_label), speaker_color, _bbcode_escape(speaker), "\n".join(text_lines)]
		)
	return "\n\n[color=#D7B5C8]────────  ✦  ────────[/color]\n\n".join(blocks)


func _history_session_label(session_key: String, location_id := "") -> String:
	var parts := session_key.split(":", false, 1)
	if parts.size() < 2:
		return "现场"
	var channel := String(parts[0])
	var target_key := String(parts[1])
	var names: Array[String] = []
	for actor_id in target_key.split("+", false):
		names.append("舞蹈总监·郑多温" if actor_id == "director" else _actor_display_name(actor_id))
	match channel:
		"room": return "%s · %s" % [LOCATION_LABELS.get(location_id, "现场"), "、".join(names)]
		"call": return "电话 · %s" % "、".join(names)
		"sms": return "消息 · %s" % "、".join(names)
		_: return "、".join(names)


func _task_replay_text() -> String:
	return "[b]同一个人，两个房间 · 前情与目标[/b]\n\n今天 11:00～16:00，三名成员完成整支编舞的排练。姜恩彩下午四点下班，你继续负责今晚的随行工作。\n\n[b]原定安排[/b]\n17:00～21:00：三名成员分头练习，郑多温还要安排%s的中心位测试。\n21:00～约22:30：你送%s去录音棚；录完后他自行回宿舍。\n21:00～24:00：另外两名成员继续练舞，由郑多温安排；约22:30按录音进度复盘。\n\n[b]李智妍来电（她的说法）[/b]\n她说 JAYDEN 老师临时要使用九点的录音档期，要求把%s的录音提前到七点，让你先内部协调，并在五点前回电答复。这是电话中的口头要求。\n\n[b]你的任务[/b]\n在三十分钟内调查、沟通，再提交五项安排：是否七点录音、录音成员的安排、郑多温的安排、其他两名成员的安排，以及其他要做的事。" % [Global.get_character_name(focus_member_id), Global.get_character_name(focus_member_id), Global.get_character_name(focus_member_id)]


func _open_task_replay() -> void:
	if task_started and not ai_busy and not ending_shown:
		replay_overlay.show()


func _any_overlay_visible() -> bool:
	return (
		super()
		or (replay_overlay != null and replay_overlay.visible)
		or (history_overlay != null and history_overlay.visible)
		or (briefing_overlay != null and briefing_overlay.visible)
	)


func _close_top_overlay() -> void:
	if history_overlay != null and history_overlay.visible:
		_close_dialogue_history()
		return
	if replay_overlay != null and replay_overlay.visible:
		replay_overlay.hide()
		return
	super()


func _begin_action(kind: String, value: String) -> void:
	var snapshot := {"kind": kind, "value": value, "fields": {}, "controls": {}, "memory": ai_service.export_memory(), "position": player_actor.position}
	for field in SNAPSHOT_FIELDS:
		var current: Variant = get(field)
		snapshot["fields"][field] = current.duplicate(true) if current is Array or current is Dictionary else current
	for root_control in [interaction_overlay, phone_overlay, notice_overlay, world_narration_overlay, map_overlay]:
		_capture_controls(root_control, snapshot["controls"])
	snapshot["glossary_seen"] = GLOSSARY.get_seen()
	snapshot["glossary_unread"] = GLOSSARY.has_unread()
	action_snapshots.append(snapshot)


func _capture_controls(node: Node, controls: Dictionary) -> void:
	if node is Control:
		var properties := {"visible": node.visible, "position": node.position}
		if node is Label or node is RichTextLabel or node is TextEdit or node is Button:
			properties["text"] = node.text
		if node is BaseButton:
			properties["disabled"] = node.disabled
		if node is TextEdit:
			properties["editable"] = node.editable
		controls[String(get_path_to(node))] = properties
	for child in node.get_children():
		_capture_controls(child, controls)


func _restore_action(snapshot: Dictionary) -> void:
	for field in snapshot["fields"]:
		set(field, snapshot["fields"][field])
	ai_service.restore_memory(snapshot["memory"])
	GameState.variables[GLOSSARY.SEEN_KEY] = snapshot["glossary_seen"].duplicate()
	GameState.variables[GLOSSARY.UNREAD_KEY] = snapshot["glossary_unread"]
	_set_location(current_location, false)
	player_actor.position = snapshot["position"]
	_rebuild_interaction_target_buttons()
	for path in snapshot["controls"]:
		var control := get_node_or_null(NodePath(path))
		if control == null:
			continue
		for property in snapshot["controls"][path]:
			control.set(property, snapshot["controls"][path][property])
	_refresh_phone_contacts()
	_refresh_clue_board()
	_update_hud()


func _undo_action() -> void:
	if (
		ai_busy
		or deadline_forced
		or ending_shown
		or action_snapshots.is_empty()
		or undo_actions_used >= undo_limit
	):
		return
	_restore_action(action_snapshots.pop_back())
	undo_actions_used += 1
	undo_button.text = "撤销行动 %d/%d" % [undo_actions_used, undo_limit]


func _reroll_action() -> void:
	if ai_busy or deadline_forced or ending_shown or action_snapshots.is_empty():
		return
	var snapshot := action_snapshots[-1]
	if String(snapshot["kind"]) not in ["talk", "free_action"]:
		return
	action_snapshots.pop_back()
	_restore_action(snapshot)
	if String(snapshot["kind"]) == "free_action":
		interaction_input.text = String(snapshot["value"])
		await _send_free_action()
	else:
		var input := phone_session_input if interaction_mode in ["call", "sms"] else interaction_input
		input.text = String(snapshot["value"])
		await _send_interaction()

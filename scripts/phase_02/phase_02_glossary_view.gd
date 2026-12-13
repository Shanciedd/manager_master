class_name Phase02GlossaryView
extends Control

signal closed
signal read_state_changed

const GLOSSARY := preload("res://scripts/phase_02/phase_02_glossary.gd")
const CARD_SIZE := Vector2(703.0, 520.0)

@export_category("词条叠放交互")
@export_range(0.5, 1.0, 0.01) var stack_scale := 0.78
@export_range(20.0, 60.0, 1.0) var stack_step := 32.0
@export_range(2.0, 24.0, 1.0) var lift_distance := 11.0

@onready var stack_root: Control = $"词条叠放区"
@onready var stack_close_button: TextureButton = $"退出笔记"
@onready var preview_layer: Control = $"沉浸预览"
@onready var preview_card_root: Control = $"沉浸预览/抽出卡片"
@onready var preview_close_button: TextureButton = $"沉浸预览/返回词条堆叠"

var stack_cards: Dictionary = {}
var selected_entry_id := ""


func _ready() -> void:
	z_index = 600
	mouse_filter = Control.MOUSE_FILTER_STOP
	_cache_editable_cards()
	stack_close_button.pressed.connect(close_book)
	preview_close_button.pressed.connect(_close_preview)
	preview_layer.hide()
	hide()


func _unhandled_key_input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode not in [KEY_ESCAPE, KEY_N]:
		return
	get_viewport().set_input_as_handled()
	request_back()


func open_book() -> void:
	if GLOSSARY.get_seen().is_empty():
		return
	selected_entry_id = ""
	preview_layer.hide()
	stack_close_button.show()
	_rebuild_stack()
	show()
	modulate.a = 0.0
	GLOSSARY.mark_read()
	read_state_changed.emit()
	var reveal := create_tween()
	reveal.tween_property(self, "modulate:a", 1.0, 0.18)


func request_back() -> void:
	if preview_layer.visible:
		_close_preview()
	else:
		close_book()


func close_book() -> void:
	if not visible:
		return
	selected_entry_id = ""
	preview_layer.hide()
	hide()
	closed.emit()


func _cache_editable_cards() -> void:
	stack_cards.clear()
	for entry_id in GLOSSARY.ORDER:
		var card := stack_root.get_node_or_null("词条_%s" % entry_id) as Control
		if card == null:
			push_error("共享词条笔记缺少可编辑卡片节点：%s" % entry_id)
			continue
		stack_cards[entry_id] = card
		card.hide()
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_configure_card_text(card, false)
		var tab_button := card.get_node_or_null("检索标") as Button
		if tab_button == null:
			push_error("词条卡片缺少检索标按钮：%s" % entry_id)
			continue
		tab_button.mouse_entered.connect(_lift_card.bind(card))
		tab_button.mouse_exited.connect(_drop_card.bind(card))
		tab_button.pressed.connect(_open_preview.bind(entry_id))


func _rebuild_stack() -> void:
	var seen := GLOSSARY.get_seen()
	for card in stack_cards.values():
		(card as Control).hide()
	var stack_height := (CARD_SIZE.y + maxf(0.0, float(seen.size() - 1)) * stack_step) * stack_scale
	stack_root.position = Vector2(
		(1152.0 - CARD_SIZE.x * stack_scale) * 0.5,
		maxf(8.0, (648.0 - stack_height) * 0.5)
	)
	stack_root.scale = Vector2(stack_scale, stack_scale)
	for index in seen.size():
		var entry_id := seen[index]
		if not stack_cards.has(entry_id):
			continue
		var base_y := float(index) * stack_step
		var card := stack_cards[entry_id] as Control
		card.position = Vector2(0.0, base_y)
		card.z_index = index
		card.set_meta("base_y", base_y)
		card.show()


func _lift_card(card: Control) -> void:
	if not is_instance_valid(card) or preview_layer.visible:
		return
	_tween_card_y(card, float(card.get_meta("base_y", card.position.y)) - lift_distance)


func _drop_card(card: Control) -> void:
	if not is_instance_valid(card) or preview_layer.visible:
		return
	_tween_card_y(card, float(card.get_meta("base_y", card.position.y)))


func _tween_card_y(card: Control, target_y: float) -> void:
	var previous: Variant = card.get_meta("lift_tween", null)
	if previous is Tween and (previous as Tween).is_valid():
		(previous as Tween).kill()
	var motion := card.create_tween()
	motion.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	motion.tween_property(card, "position:y", target_y, 0.13)
	card.set_meta("lift_tween", motion)


func _open_preview(entry_id: String) -> void:
	MusicManager.cue("paper")
	if not stack_cards.has(entry_id):
		return
	selected_entry_id = entry_id
	_clear_preview_card()
	var card := (stack_cards[entry_id] as Control).duplicate()
	card.name = "预览_%s" % entry_id
	card.position = Vector2.ZERO
	card.scale = Vector2.ONE
	card.z_index = 0
	card.show()
	_disable_mouse_recursive(card)
	_configure_card_text(card, true)
	preview_card_root.add_child(card)
	preview_card_root.position = Vector2((1152.0 - CARD_SIZE.x) * 0.5, 64.0)
	preview_card_root.scale = Vector2(0.92, 0.92)
	preview_card_root.pivot_offset = CARD_SIZE * 0.5
	stack_close_button.hide()
	preview_layer.show()
	preview_layer.modulate.a = 0.0
	var reveal := create_tween().set_parallel(true)
	reveal.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	reveal.tween_property(preview_layer, "modulate:a", 1.0, 0.18)
	reveal.tween_property(preview_card_root, "scale", Vector2.ONE, 0.24)


func _close_preview() -> void:
	if not preview_layer.visible:
		return
	selected_entry_id = ""
	preview_layer.hide()
	stack_close_button.show()
	_clear_preview_card()


func _clear_preview_card() -> void:
	for child in preview_card_root.get_children():
		preview_card_root.remove_child(child)
		child.queue_free()


func _disable_mouse_recursive(node: Node) -> void:
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_disable_mouse_recursive(child)


func _configure_card_text(card: Control, interactive: bool) -> void:
	var body := card.get_node_or_null("正文") as RichTextLabel
	if body == null:
		return
	# WORD_SMART 在不同平台的中文断行结果并不一致；ARBITRARY 允许按
	# CJK 字符稳定换行。固定右/下安全边距并裁剪，字体度量变化也不会
	# 再把正文画出卡片；预览态若内容确实变高，仍可在框内滚动阅读。
	body.add_theme_font_override("normal_font",preload("res://scripts/ui/mimeow_theme.gd").face(400))
	body.add_theme_font_size_override("normal_font_size",16)
	body.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	body.language = "zh"
	body.fit_content = false
	body.clip_contents = true
	body.scroll_active = interactive
	body.scroll_following = false
	body.mouse_filter = (
		Control.MOUSE_FILTER_PASS if interactive
		else Control.MOUSE_FILTER_IGNORE
	)
	var safe_right := CARD_SIZE.x - 40.0
	var safe_bottom := CARD_SIZE.y - 66.0
	body.size.x = maxf(120.0, safe_right - body.position.x)
	body.size.y = maxf(56.0, minf(body.size.y, safe_bottom - body.position.y))

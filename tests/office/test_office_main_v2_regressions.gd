extends Node

const OFFICE_SCENE := preload("res://scenes/office/office_main_v2.tscn")
const PLAYER_BODY_SCENE := preload("res://scenes/character/player_control/player_body.tscn")


func _ready() -> void:
	var failures: Array[String] = []
	var original_profile := Global.capture_player_profile()
	await _test_player_appearance(failures)
	await _test_office_interaction_and_result_ui(failures)
	Global.restore_player_profile(original_profile)
	InventoryManager.items.clear()
	InventoryManager.held_item_id = ""

	if failures.is_empty():
		print("Office main V2 regressions: all checks passed.")
		get_tree().quit(0)
		return
	for failure in failures:
		push_error(failure)
	get_tree().quit(1)


func _test_player_appearance(failures: Array[String]) -> void:
	Global.selected_hair = "04"
	Global.selected_top = "03"
	Global.selected_short = "02"
	var selected_profile := Global.capture_player_profile()
	Global.selected_hair = "01"
	Global.selected_top = "01"
	Global.selected_short = "01"
	SaveManager.pending_load_data = {Global.PLAYER_PROFILE_KEY: selected_profile}
	_expect(Global.selected_hair == "04", "Saved hair selection was not restored.", failures)
	_expect(Global.selected_top == "03", "Saved top selection was not restored.", failures)
	_expect(Global.selected_short == "02", "Saved lower-body selection was not restored.", failures)

	var player_body := PLAYER_BODY_SCENE.instantiate()
	add_child(player_body)
	await get_tree().process_frame
	_expect(
		(player_body.get_node("Node2D/Hair") as AnimatedSprite2D).sprite_frames.resource_path.ends_with("hair_04.tres"),
		"Office player did not use the restored hair frames.",
		failures
	)
	_expect(
		(player_body.get_node("Node2D/Close") as AnimatedSprite2D).sprite_frames.resource_path.ends_with("top_03.tres"),
		"Office player did not use the restored top frames.",
		failures
	)
	_expect(
		(player_body.get_node("Node2D/Plants") as AnimatedSprite2D).sprite_frames.resource_path.ends_with("plants_02.tres"),
		"Office player did not use the restored lower-body frames.",
		failures
	)
	remove_child(player_body)
	player_body.free()
	SaveManager.pending_load_data = {}


func _test_office_interaction_and_result_ui(failures: Array[String]) -> void:
	var office := OFFICE_SCENE.instantiate()
	add_child(office)
	await get_tree().process_frame
	var guide_key := office.get_node("StartGuide/Root/GuideCard_01_F/KeyCap/Key") as Label
	_expect(guide_key.text == "F", "The onboarding no longer starts with the F-key card.", failures)
	_expect(
		office.get_node("StartGuide/Dim").material is ShaderMaterial,
		"The onboarding background is no longer blurred.",
		failures
	)
	office.call("_show_guide_step", 1)
	var guide_key_t := office.get_node("StartGuide/Root/GuideCard_02_T/KeyCap/Key") as Label
	_expect(
		guide_key_t.text == "T"
		and office.get_node("StartGuide/Root/GuideCard_02_T").visible,
		"The onboarding second card no longer teaches the work bag.",
		failures
	)
	office.call("_show_guide_step", 2)
	var guide_key_shift := office.get_node("StartGuide/Root/GuideCard_03_Shift/KeyCap/Key") as Label
	var guide_key_cap := office.get_node("StartGuide/Root/GuideCard_03_Shift/KeyCap") as Panel
	_expect(
		guide_key_shift.text == "SHIFT" and guide_key_cap.size == Vector2(132.0, 72.0),
		"The onboarding sprint card no longer uses the wide Shift key cap.",
		failures
	)
	office.call("_show_guide_step", 0)
	var printer := office.get_node("YShot/PickableItem_print") as Area2D
	var printer_collision := printer.get_node("CollisionShape2D") as CollisionShape2D
	var printer_shape := printer_collision.shape as RectangleShape2D
	_expect(
		printer_shape != null and printer_shape.size == Vector2(200.0, 300.0),
		"Printer interaction area no longer covers the complete artwork.",
		failures
	)
	printer.player_near = false
	var player_control := office.get_node("YShot/PlayerControl") as Node2D
	_expect(
		bool(player_control.get("inventory_hotbar_enabled")),
		"Office main V2 no longer opts into its three-slot work bag.",
		failures
	)
	player_control.global_position = printer.to_global(Vector2(-70.0, 0.0))
	_expect(
		bool(office.call("_pickable_is_in_reach", printer)),
		"The printer left-side proximity fallback no longer works.",
		failures
	)
	printer.player_near = true
	office.call("_try_pick_up", printer)
	_expect(
		int(InventoryManager.items.get("print", 0)) == 1,
		"The printer pickup path did not add a document.",
		failures
	)
	var bear_pickup := office.get_node("YShot/NoShot/PickableItem_Gift_bear") as Area2D
	var zhao := office.get_node("YShot/NoShot/Fellow") as Fellow
	var qian := office.get_node("YShot/Fellow2") as Fellow
	var sun := office.get_node("YShot/NoShot/Fellow3") as Fellow
	office.call("_activate_initial_gift_requests")
	await get_tree().process_frame
	for fellow in [qian, zhao, sun]:
		var request_icon := fellow.gift_request_icon as Sprite2D
		var art_texture: Texture2D = fellow.anim.sprite_frames.get_frame_texture(
			fellow.anim.animation,
			fellow.anim.frame
		)
		var art_top: float = (
			fellow.anim.offset.y
			- art_texture.get_height() * absf(fellow.anim.scale.y) * 0.5
		)
		_expect(
			is_equal_approx(request_icon.position.y, art_top - 29.0),
			"%s request icon is no longer anchored to the top of its artwork." % fellow._npc_id,
			failures
		)
		_expect(
			request_icon.z_index == 100 and not request_icon.z_as_relative,
			"%s request icon can be hidden behind y-sorted office furniture." % fellow._npc_id,
			failures
		)
	var gift_ring := zhao.progress_bars.get("get_gift") as TextureProgressBar
	_expect(
		gift_ring != null
		and gift_ring.size == Vector2(128.0, 128.0)
		and gift_ring.scale == Vector2.ONE * 0.4
		and gift_ring.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR,
		"The gift request is missing its thicker smooth timer ring.",
		failures
	)
	if gift_ring != null and gift_ring.texture_under != null:
		var ring_image := gift_ring.texture_under.get_image()
		_expect(
			ring_image.get_pixel(64, 3).a > 0.0
			and ring_image.get_pixel(64, 3).a < 1.0
			and ring_image.get_pixel(64, 64).a == 0.0,
			"The task timer ring no longer has its smooth circular silhouette.",
			failures
		)
	var bear_requesters: Array = office.call("_outstanding_gift_requesters", "bear")
	_expect(
		bear_requesters.size() == 1 and bear_requesters[0] == zhao,
		"The bear gift was not matched to its outstanding requester.",
		failures
	)
	TaskManager.completed_tasks["npc_zhao_get_gift"] = true
	office.call("_try_pick_up", bear_pickup)
	_expect(
		not InventoryManager.items.has("bear") and bear_pickup.visible,
		"An unrequested gift was allowed into the backpack.",
		failures
	)
	TaskManager.completed_tasks.erase("npc_zhao_get_gift")
	InventoryManager.items["bear"] = 1
	office.call("_try_pick_up", bear_pickup)
	_expect(
		int(InventoryManager.items.get("bear", 0)) == 1 and bear_pickup.visible,
		"A duplicate gift was picked up even though current demand was already covered.",
		failures
	)
	InventoryManager.items.erase("bear")
	office.call("_try_pick_up", bear_pickup)
	InventoryManager.held_item_id = "bear"
	office.call("_try_deliver_to_npc", qian)
	_expect(
		InventoryManager.held_item_id == "bear",
		"A gift was delivered to a colleague who did not request it.",
		failures
	)
	office.call("_try_deliver_to_npc", zhao)
	_expect(
		InventoryManager.held_item_id.is_empty()
		and TaskManager.is_completed_task("npc_zhao", "get_gift"),
		"The requested gift could not be delivered to the matching colleague.",
		failures
	)
	office.call("_update_gift_tasks", 9.0)
	_expect(
		TaskManager.has_active_task("get_gift", "npc_zhao")
		and not TaskManager.is_completed_task("npc_zhao", "get_gift")
		and zhao.progress_bars.has("get_gift"),
		"Gift requests did not resume after their cooldown, leaving the late round empty.",
		failures
	)
	zhao.current_task_ids.append("get_coffee")
	TaskManager.accept_task("get_coffee", "npc_zhao")
	InventoryManager.items["coffee"] = 1
	InventoryManager.held_item_id = "coffee"
	_expect(
		zhao._try_deliver(),
		"Completing a gift incorrectly blocked later assigned-task deliveries.",
		failures
	)
	var coffee_icon := zhao.sprite2Ds["get_coffee"] as Sprite2D
	coffee_icon.hide()
	zhao._on_show_task_icon("get_coffee", zhao)
	_expect(
		coffee_icon.visible,
		"A completed or timed-out task icon stayed hidden when the task was assigned again.",
		failures
	)
	for row_name in ["RowA", "RowB", "RowC"]:
		var review := office.get_node("ResultUI/Content/Rows/%s/Review" % row_name) as Label
		_expect(review.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART, "%s review text is not smart-wrapped." % row_name, failures)
		_expect(review.clip_text, "%s review text can overflow its bubble." % row_name, failures)
		_expect(review.max_lines_visible == 2, "%s review text is not limited to two lines." % row_name, failures)
	remove_child(office)
	office.free()


func _expect(condition: bool, message: String, failures: Array[String]) -> void:
	if not condition:
		failures.append(message)

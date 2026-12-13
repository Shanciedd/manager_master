extends Node

const AI_INTERACT_SCRIPT := preload("res://scenes/UI/ai_interact.gd")
const FAREWELL_AI_SCRIPT := preload("res://scripts/onbroading/farewell_ai.gd")
const FAREWELL_INTERACT_SCRIPT := preload("res://scenes/UI/farewell_interact.gd")
const FAREWELL_INTERACT_SCENE := preload("res://scenes/UI/farewell_interact.tscn")


class FarewellHostStub extends Control:
	var interaction_presenting := false
	var is_typing := false
	var is_transitioning := false
	var character_image: TextureRect
	var last_interaction_entry: Dictionary = {}
	var departure_finished := false

	func hide_interaction_line(_hide_portrait: bool = true) -> void:
		pass

	func show_interaction_line(entry: Dictionary) -> void:
		last_interaction_entry = entry.duplicate(true)
		await get_tree().process_frame


func _ready() -> void:
	var failures: Array[String] = []
	_test_contextual_positive_answer(failures)
	_test_semantic_fallback_ranking(failures)
	_test_general_selection_prompt(failures)
	_test_structured_lineup_completion(failures)
	_test_completion_reply_does_not_recite_roster(failures)
	_test_proactive_npc_notice(failures)
	await _test_farewell_opening_sequence(failures)
	if failures.is_empty():
		print("Intro list regressions: all checks passed.")
		get_tree().quit(0)
		return
	for failure in failures:
		push_error(failure)
	get_tree().quit(1)


func _test_contextual_positive_answer(failures: Array[String]) -> void:
	var interaction = AI_INTERACT_SCRIPT.new()
	interaction.current_discussion_member = "达米"
	interaction._apply_attitude_updates({
		"preference_updates": [{
			"member": "达米",
			"attitude": "觉得他像一只小狗，很讨人喜欢",
			"sentiment": "positive",
			"debut_stance": "support",
		}],
		"overall_attitude": "",
	})
	_expect(
		interaction.preferred_debut_members.has("达米"),
		"A positive contextual answer to a direct debut question was not kept as support.",
		failures
	)
	var opinions: Array = interaction.player_opinion_memory.get("达米", [])
	_expect(
		not opinions.is_empty() and String(opinions.back()).begins_with("[明确支持出道]"),
		"The structured debut stance was lost when storing the player's opinion.",
		failures
	)
	interaction.free()


func _test_semantic_fallback_ranking(failures: Array[String]) -> void:
	var service = FAREWELL_AI_SCRIPT.new()
	var ranking: Array[String] = service._fallback_preference_ranking([], {
		"达米": ["[正面评价] 觉得他亲切而有吸引力"],
		"宋银雨": ["[负面评价] 对他的印象不太好"],
	})
	_expect(
		not ranking.is_empty() and ranking[0] == "达米",
		"Semantic sentiment tags were not honored by the offline fallback ranking.",
		failures
	)
	_expect(
		ranking.find("宋银雨") > ranking.find("达米"),
		"A negative semantic opinion ranked above a positive one.",
		failures
	)
	service.free()


func _test_general_selection_prompt(failures: Array[String]) -> void:
	var service = FAREWELL_AI_SCRIPT.new()
	var prompt: String = service._debut_selection_prompt()
	for required_rule in ["禁止用孤立关键词计数", "比喻和玩笑式评价", "没有说“支持出道”不等于没有态度"]:
		_expect(prompt.contains(required_rule), "Missing general semantic rule: %s" % required_rule, failures)
	service.free()


func _test_structured_lineup_completion(failures: Array[String]) -> void:
	var interaction = AI_INTERACT_SCRIPT.new()
	interaction._apply_attitude_updates({
		"preference_updates": [],
		"overall_attitude": "最想留下两人，第三个名额谁都可以",
		"lineup_complete": true,
		"flexible_remaining_slot": true,
	})
	_expect(interaction._lineup_choice_complete(), "A complete flexible lineup was not allowed to end collection.", failures)
	_expect(interaction.flexible_remaining_slot, "The explicit flexible slot was not preserved.", failures)
	interaction.free()


func _test_completion_reply_does_not_recite_roster(failures: Array[String]) -> void:
	var interaction = AI_INTERACT_SCRIPT.new()
	interaction.preferred_debut_members.assign(["韩叙言", "达米", "林夏雨"])
	var reply: String = interaction._lineup_completion_reply()
	for member in interaction.preferred_debut_members:
		_expect(not reply.contains(member), "Completion reply recited roster member: %s" % member, failures)
	interaction.free()


func _test_proactive_npc_notice(failures: Array[String]) -> void:
	var events: Array = [
		{"speaker": "旁白", "actor": "达米", "text": "达米抬起头。"},
		{"speaker": "达米", "text": "姐姐，我有句话想说。"},
		{"speaker": "韩叙言", "text": "我也听着。"},
	]
	var member := FAREWELL_INTERACT_SCRIPT._first_speaking_member(events)
	_expect(member == "达米", "The first proactive NPC was not detected in event order.", failures)
	_expect(
		FAREWELL_INTERACT_SCRIPT._speech_notice_text(member) == "（达米有话想说）",
		"The proactive NPC notice does not use the requested narration text.",
		failures
	)


func _test_farewell_opening_sequence(failures: Array[String]) -> void:
	var host := FarewellHostStub.new()
	add_child(host)
	var interaction = FAREWELL_INTERACT_SCENE.instantiate()
	interaction.host = host
	add_child(interaction)
	interaction.finished.connect(func() -> void: host.departure_finished = true)
	interaction.begin()
	_expect(interaction.mode == "opening_background", "Farewell did not start on the clear-background beat.", failures)
	_expect(not interaction.roster.visible, "The farewell roster covered the opening background.", failures)
	_expect(not interaction.background_blur.visible, "The farewell background was blurred before its clear frame.", failures)
	_expect(not interaction.choices.visible, "Farewell choices appeared before background blur.", failures)
	await get_tree().create_timer(0.75).timeout
	_expect(interaction.mode == "choice", "Farewell choices did not follow the background blur.", failures)
	_expect(interaction.background_blur.visible, "Farewell choice did not blur the background.", failures)
	_expect(interaction.choices.visible, "Farewell choice buttons are not visible after blur.", failures)
	_expect(not interaction.roster.visible, "The normal interaction roster appeared before the opening choice.", failures)
	_expect(interaction.get_node("InputPanel/Choices/A").text == "我有些话想说……", "Farewell speak option copy changed.", failures)
	_expect(interaction.get_node("InputPanel/Choices/B").text == "我没什么想说的……", "Farewell silence option copy changed.", failures)
	interaction._choose_speak()
	_expect(interaction.mode == "input", "Choosing to speak did not resume the normal input flow.", failures)
	_expect(interaction.roster.visible, "Choosing to speak did not restore the five-member roster.", failures)
	_expect(interaction.background_blur.visible, "Background blur did not persist into normal interaction.", failures)
	_expect(not interaction.focus_active, "Group input incorrectly entered member-focus mode.", failures)
	_expect(interaction.end_conversation_button.visible, "The active farewell exit button is missing from normal interaction.", failures)
	interaction._on_end_conversation_pressed()
	_expect(interaction.mode == "player_departure", "The farewell exit button did not start player departure.", failures)
	_expect(not interaction.end_conversation_button.visible, "The farewell exit button remained active during departure.", failures)
	_expect(
		host.last_interaction_entry == {"speaker": "你", "text": FAREWELL_INTERACT_SCRIPT.PLAYER_DEPARTURE_LINE},
		"Player departure did not present the polished farewell line.",
		failures
	)
	await get_tree().create_timer(1.2).timeout
	_expect(interaction.settled, "Player departure did not settle the farewell interaction.", failures)
	_expect(host.departure_finished, "Player departure did not emit the scene-transition handoff.", failures)
	interaction.queue_free()
	host.queue_free()
	await get_tree().process_frame


func _expect(condition: bool, message: String, failures: Array[String]) -> void:
	if not condition:
		failures.append(message)

extends Node

const SERVICE := preload("res://scripts/phase_02/phase_02_ai_service.gd")
const CATALOG := preload("res://scripts/phase_02/phase_02_task_02_prompt_catalog.gd")
var failures: Array[String] = []


func _ready() -> void:
	var service := SERVICE.new()
	add_child(service)
	var configurations := 0
	# 全部有序三人名单（60）× 每个录音当事人（3），不能只测默认 ABC。
	for first in ["A", "B", "C", "D", "E"]:
		for second in ["A", "B", "C", "D", "E"]:
			for third in ["A", "B", "C", "D", "E"]:
				if first == second or first == third or second == third:
					continue
				var roster := [first, second, third]
				for focus in roster:
					var state := {"debut_members": roster, "focus_member_id": focus}
					var others := roster.filter(func(id): return id != focus)
					var expected := "%s/%s/%s/达米/宋银雨" % [
						Global.get_character_name(others[0]),
						Global.get_character_name(others[1]),
						Global.get_character_name(focus),
					]
					_check(service.resolve_display_text("A/B/C/D/E", state) == expected, "slash mapping: %s" % state)
					_check(service.resolve_display_text("Ａ／Ｂ／Ｃ／Ｄ／Ｅ", state).replace("／", "/") == expected, "fullwidth mapping: %s" % state)
					var focus_name := Global.get_character_name(focus)
					for text in ["C21点录音", "Ｃ21点录音", "成员c21点录音", "C\u200b21点录音"]:
						_check(service.resolve_display_text(text, state) == focus_name + "21点录音", "time boundary: " + text)
					var screen := "你说，C 今晚七点准时去录音棚。"
					_check(service.resolve_display_text(screen, state) == "你说，%s 今晚七点准时去录音棚。" % focus_name, "screenshot: %s" % state)
					# 接收者只有固定 C 时，不能把实际属于另一位成员的功能位 C 偷换成固定 C。
					var aliases: Dictionary = service._room_speaker_aliases(["C"], state)
					_check(not aliases.has("c") if focus != "C" else aliases.get("c") == "C", "speaker collision: %s" % state)
					configurations += 1
	var state := {"debut_members": ["C", "D", "E"], "focus_member_id": "E"}
	_check(service.resolve_display_text("{C}和C", state) == "崔昰昀和宋银雨", "Fixed Global placeholder was mistaken for a task slot.")
	var terms := "A&R A＆R A / R C位 C 位 Ｃ位 录音室A 练习室 B 方案C A段 B组 C调 JAYDEN CR:OWN AM00 V5 C01 member_C ABCDE A.txt"
	_check(service.resolve_display_text(terms, state) == terms, "Non-member terms were corrupted.")
	_check(service.resolve_display_text("成员c说，成员 D和Ｅ成员留守。", state) == "宋银雨说，达米和宋银雨留守。", "Explicit aliases failed.")
	var payload := {
		"ending": ["C今晚录音，A/B留守。"],
		"consequences": ["E等C回来。"],
		"favor": {"郑多温": {"comment": "Ｃ按时到了。", "change": 5}},
		"replies": [{"speaker": "成员C", "dialogue": "C21点来。", "narration": "D抬头。"}],
		"scene_reaction": {"actor": "C", "text": "E点头。"},
		"clue_ids": ["C01", "A"], "focus_member_id": "E",
	}
	var normalized: Dictionary = service.resolve_display_payload(payload, state)
	_check(normalized.ending == ["宋银雨今晚录音，崔昰昀/达米留守。"], "Ending display guard failed.")
	_check(normalized.favor["郑多温"].comment == "宋银雨按时到了。", "Favor comment failed.")
	_check(normalized.scene_reaction.actor == "宋银雨", "Scene reaction failed.")
	_check(normalized.clue_ids == payload.clue_ids and normalized.focus_member_id == "E", "Internal IDs were mutated.")
	_check(service.resolve_display_payload(normalized, state) == normalized, "Mapping isn't idempotent.")
	var player := {"player": true, "speaker": "你", "dialogue": "C21点，A/B/C", "narration": ""}
	_check(service.resolve_display_payload(player, state) == player, "Player input was rewritten.")
	service.history.add_event("郑多温", "C21点到，D留下。", ["director"], "room", "16:31")
	service.history.add_event("你", "C21点，A/B/C", ["director"], "room", "16:31")
	service.history.add_event("李智妍", "C有秘密。", ["li"], "call", "16:32")
	var before: Array = service.history.export_state()
	var rendered: String = service.history.render_for(["director"], service._display_names(state), false, "", Callable(service, "resolve_display_text").bind(state))
	_check(rendered.contains("宋银雨21点到，达米留下。") and rendered.contains("你：C21点，A/B/C"), "Old NPC history or player preservation failed.")
	_check(not rendered.contains("秘密") and service.history.export_state() == before, "History visibility or immutability changed.")
	var cards: String = service._build_room_cards(["director"], state)
	_check(not cards.contains("（C）") and not cards.contains("成员C") and cards.contains("今晚21:00录音当事人是宋银雨"), "Prompt still exposes conflicting ID namespaces.")
	for key in [CATALOG.P2_SYSTEM, CATALOG.P2_USER, CATALOG.P3_LI_SYSTEM, CATALOG.P3_LI_USER, CATALOG.P3_JIANG_SYSTEM, CATALOG.P3_JIANG_USER, CATALOG.P4_SYSTEM, CATALOG.P4_USER, CATALOG.P6_SYSTEM, CATALOG.P6_USER]:
		var template: String = service._member_prompt(key, {}, state)
		_check(not template.contains("成员C") and not template.contains("C 今晚") and not template.contains("A/B"), "Unexpanded prompt: " + key)
	var player_prompt: String = service._member_prompt(CATALOG.P2_USER, {"player_input": "C21点，A/B/C", "npc_cards": cards}, state)
	_check(player_prompt.contains("C21点，A/B/C"), "Prompt injection rewrote player input.")
	service.queue_free()
	await get_tree().process_frame
	if failures.is_empty():
		print("Task02 member mapping: %d roster/focus configurations and all boundary checks passed." % configurations)
		get_tree().quit(0)
	else:
		for failure in failures:
			push_error(failure)
		get_tree().quit(1)


func _check(condition: bool, message: String) -> void:
	if not condition and not failures.has(message):
		failures.append(message)

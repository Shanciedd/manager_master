extends Node

const CLEAN := preload("res://scripts/ai/ai_display_text.gd")
var failures: Array[String] = []


func _ready() -> void:
	for input in ["“你好。”", "你好。”", "“你好。", "\"你好。\"", "「『你好。』」", "‘你好。’", "'你好。'", "＂你好。＂"]:
		check(CLEAN.without_quotes(input) == "你好。", "Quote variant: " + input)
	check(CLEAN.without_quotes("她说“按「原计划」执行”。") == "她说按原计划执行。", "Nested quotes")
	check(CLEAN.without_quotes("don't / O’Connor / A&R / C位 / 【旁白】") == "don't / O’Connor / A&R / C位 / 【旁白】", "Non-quotation punctuation")
	var raw := JSON.stringify({"dialogue": "\"你好。\"", "id": "C", "agreed": true})
	var parsed: Dictionary = JSON.parse_string(raw)
	check(CLEAN.without_quotes(parsed.dialogue) == "你好。" and JSON.parse_string(raw).id == "C", "JSON must remain parseable")
	for path in [
		"res://scripts/正式剧情/day_01_interact.gd",
		"res://scripts/正式剧情/day_01_interact_base.gd",
		"res://scenes/UI/ai_interact.gd",
	]:
		var script: Script = load(path)
		var node = script.new()
		check(node._clean_ai_reply("“按「原计划」执行。”") == "按原计划执行。", path + ": dialogue")
		check(node._clean_ai_narration("他想到了“明天”。") == "他想到了明天。", path + ": narration")
		node.free()
	for path in ["res://scripts/正式剧情/day_01_interact_base.gd", "res://scenes/office/office_main_v2.gd"]:
		var script: Script = load(path)
		var node = script.new()
		check(node._sanitize_review("“你理解了「责任」。”") == "你理解了责任。", path + ": review")
		node.free()
	var farewell = preload("res://scripts/onbroading/farewell_ai.gd").new()
	check(farewell._clean_text("“我会记住『今天』。”") == "我会记住今天。", "Farewell")
	farewell.free()
	var interview = preload("res://scripts/interview.gd").new()
	var interview_reply: Dictionary = interview._parse_ai_turn(JSON.stringify({"verdict": "pass", "part1": "“你好。”", "part2": "“你如何理解「责任」？”", "question": "‘为什么？’", "ask_question": true}), "interview", "原始输入")
	check(interview_reply.part2 == "你如何理解责任？" and interview_reply.question == "为什么？", "Interview parsed prose")
	interview.free()
	var jiang = preload("res://scripts/正式剧情/day_01_interact_jiang.gd").new()
	var jiang_reply: Dictionary = jiang._reply_dictionary_from_parsed({"verdict": "pass", "part2": "“按「原计划」执行。”", "narration": "她说“可以”。", "verdict_line": "‘通过。’"})
	check(jiang_reply.dialogue == "按原计划执行。 通过。" and jiang_reply.narration == "她说可以。", "Jiang parsed prose")
	jiang.free()
	var service = preload("res://scripts/phase_02/phase_02_ai_service.gd").new()
	add_child(service)
	var state := {"debut_members": ["A", "B", "C"], "focus_member_id": "C"}
	var reply: Dictionary = service._resolve_interaction_member_references({"replies": [{"speaker": "韩叙言", "dialogue": "“按「原计划」执行。”", "narration": "他想起了“明天”。"}], "memory_summary": "“已确认。”"}, state)
	check(reply.replies[0].dialogue == "按原计划执行。" and reply.replies[0].narration == "他想起了明天。" and reply.memory_summary == "已确认。", "Phase 2 interaction and memory")
	for text in ["“我明天回来。”", "我明天回来。”"]:
		var stream_replies: Array = service._resolve_reply_member_references([{"speaker": "李智妍", "dialogue": text}], state)
		check(stream_replies[0].dialogue == "我明天回来。", "Phase 2 stream")
	check(service._normalize_inner_monologue("“" + "一".repeat(100) + "”") == "一".repeat(100), "Monologue re-added quotes")
	var player := {"player": true, "dialogue": "我说的是“明天”。"}
	check(service.resolve_display_payload(player, state) == player, "Player-authored quotes")
	service.free()
	if failures.is_empty():
		print("AI display quotes: all checks passed.")
	else:
		for failure in failures:
			push_error(failure)
	get_tree().quit(0 if failures.is_empty() else 1)


func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

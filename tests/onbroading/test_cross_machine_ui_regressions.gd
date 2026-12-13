extends Node

const INTERVIEW_SCRIPT := preload("res://scripts/interview.gd")
const INTERVIEW_PROMPTS := preload("res://scripts/onbroading/interview_prompts.gd")
const GLOSSARY_SCENE := preload("res://scenes/剧情/phase_02_glossary_view.tscn")
const JIANG_SCRIPT := preload("res://scripts/正式剧情/day_01_interact_jiang.gd")
const DAY01_B_SCRIPT := preload("res://scripts/正式剧情/day_01_interact_b.gd")
const REQUEST_POLICY := preload("res://scripts/ai/zhipu_request_policy.gd")
const SELECTOR_CASES := [
	{
		"script": preload("res://scripts/hair.gd"),
		"selected": "selected_hair",
		"keys": "hair_keys",
		"index": "current_hair_index",
		"value": "04",
	},
	{
		"script": preload("res://scripts/top.gd"),
		"selected": "selected_top",
		"keys": "top_keys",
		"index": "current_top_index",
		"value": "03",
	},
	{
		"script": preload("res://scripts/short.gd"),
		"selected": "selected_short",
		"keys": "short_keys",
		"index": "current_short_index",
		"value": "02",
	},
	{
		"script": preload("res://scripts/decoration.gd"),
		"selected": "selected_decoration",
		"keys": "dec_keys",
		"index": "current_dec_index",
		"value": "03",
	},
]


func _ready() -> void:
	var failures: Array[String] = []
	var original_profile := Global.capture_player_profile()
	_test_player_name(failures)
	_test_interview_prompt(failures)
	_test_interview_pagination(failures)
	_test_interview_ai_turn_uses_single_page_limit(failures)
	_test_selector_state(failures)
	await _test_glossary_bounds(failures)
	_test_jiang_summary_hold(failures)
	await _test_chat_typewriter_layout(failures)
	_test_day01_closing_copy(failures)
	_test_day01_generated_text_is_not_hard_cut(failures)
	_test_ai_completion_boundary(failures)
	Global.restore_player_profile(original_profile)

	if failures.is_empty():
		print("Cross-machine UI regressions: all checks passed.")
		get_tree().quit(0)
		return
	for failure in failures:
		push_error(failure)
	get_tree().quit(1)


func _test_player_name(failures: Array[String]) -> void:
	Global.set_player_name("  小葵\n")
	_expect(Global.get_player_name() == "小葵", "Confirmed player name was not stored immediately.", failures)


func _test_interview_prompt(failures: Array[String]) -> void:
	var prompt := String(INTERVIEW_PROMPTS.SYSTEM_PROMPT)
	_expect(
		"part1 和 part2 的正文各自不得超过 60 个字符" in prompt,
		"Interview system prompt does not contain the single-page 60-character hard limit.",
		failures
	)
	_expect("不超过 80 字" not in prompt, "Interview prompt still contains the old 80-character limit.", failures)


func _test_interview_pagination(failures: Array[String]) -> void:
	var interview := INTERVIEW_SCRIPT.new()
	var source := "这是一段用于验证跨机器显示边界的面试回答。".repeat(12)
	var pages: Array = interview.call("_paginate_dialogue", source)
	_expect(pages.size() > 1, "Long interview dialogue was not split into pages.", failures)
	var rebuilt := ""
	for page_value in pages:
		var page := String(page_value)
		rebuilt += page
		_expect(page.length() <= 76, "An interview dialogue page exceeded the hard character limit.", failures)
	_expect(rebuilt == source, "Interview pagination dropped dialogue text.", failures)
	interview.free()


func _test_interview_ai_turn_uses_single_page_limit(failures: Array[String]) -> void:
	var interview := INTERVIEW_SCRIPT.new()
	var oversized_turn := {
		"verdict": "pass",
		"reason": "",
		"part1": "超长的玩家润色台词。".repeat(8),
		"part2": "超长的面试官反应台词。".repeat(8),
		"ask_question": false,
		"question": "",
	}
	_expect(
		bool(interview.call("_ai_turn_exceeds_single_page", oversized_turn)),
		"Oversized interview AI dialogue was not rejected before display.",
		failures
	)
	var valid_turn := oversized_turn.duplicate(true)
	valid_turn["part1"] = "单页内的玩家台词。"
	valid_turn["part2"] = "单页内的面试官台词。"
	_expect(
		not bool(interview.call("_ai_turn_exceeds_single_page", valid_turn)),
		"Valid single-page interview AI dialogue was rejected.",
		failures
	)
	interview.free()


func _test_selector_state(failures: Array[String]) -> void:
	for selector_case in SELECTOR_CASES:
		Global.set(StringName(selector_case["selected"]), selector_case["value"])
		var selector: Node = selector_case["script"].new()
		selector.call("set_sprite_keys")
		var keys: Array = selector.get(selector_case["keys"])
		var index := int(selector.get(selector_case["index"]))
		_expect(
			index >= 0 and index < keys.size() and String(keys[index]) == selector_case["value"],
			"A clothing selector reset the saved %s value." % selector_case["selected"],
			failures
		)
		selector.free()


func _test_glossary_bounds(failures: Array[String]) -> void:
	var glossary := GLOSSARY_SCENE.instantiate()
	add_child(glossary)
	await get_tree().process_frame
	for card_value in glossary.stack_cards.values():
		var card := card_value as Control
		var body := card.get_node("正文") as RichTextLabel
		_expect(
			body.autowrap_mode == TextServer.AUTOWRAP_ARBITRARY,
			"A glossary card does not use stable CJK wrapping.",
			failures
		)
		_expect(body.clip_contents, "A glossary card can still draw outside its text frame.", failures)
		_expect(
			body.position.x + body.size.x <= 663.01,
			"A glossary body exceeds the card's right safe margin.",
			failures
		)
	var first_id := String(glossary.stack_cards.keys()[0])
	glossary.call("_open_preview", first_id)
	var preview_card := glossary.get_node("沉浸预览/抽出卡片").get_child(0) as Control
	var preview_body := preview_card.get_node("正文") as RichTextLabel
	_expect(preview_body.scroll_active, "Overflowing glossary text cannot be scrolled in preview.", failures)
	remove_child(glossary)
	glossary.free()


func _test_jiang_summary_hold(failures: Array[String]) -> void:
	var jiang := JIANG_SCRIPT.new()
	jiang.chat_input = TextEdit.new()
	jiang.send_button = Button.new()
	jiang.end_button = Button.new()
	jiang.call("_show_report_summary_continue_state")
	_expect(bool(jiang.report_summary_waiting), "Jiang's final summary no longer waits for confirmation.", failures)
	_expect(not jiang.chat_input.editable, "Jiang's summary confirmation state still accepts text input.", failures)
	_expect(not jiang.send_button.disabled, "Jiang's summary cannot be advanced after it is read.", failures)
	jiang.chat_input.free()
	jiang.send_button.free()
	jiang.end_button.free()
	jiang.free()


func _test_chat_typewriter_layout(failures: Array[String]) -> void:
	var label := Label.new()
	label.custom_minimum_size.x = 438.0
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	label.text = "这是一段足够长的聊天回复，用于确认打字动画只改变可见字符，不会改变气泡的排版高度。".repeat(4)
	add_child(label)
	await get_tree().process_frame
	var full_height := label.get_combined_minimum_size().y
	label.visible_ratio = 0.15
	await get_tree().process_frame
	_expect(
		is_equal_approx(label.get_combined_minimum_size().y, full_height),
		"Chat typewriter animation still changes the bubble height and exposes clipped text.",
		failures
	)
	remove_child(label)
	label.free()


func _test_day01_closing_copy(failures: Array[String]) -> void:
	var interaction := DAY01_B_SCRIPT.new()
	var profile: Dictionary = interaction.call("_interaction_profile")
	_expect(
		not String(profile.get("closing_line", "")).ends_with("——"),
		"Day 01 B closing copy still looks like a truncated reply.",
		failures
	)
	var long_dialogue := "这是一段应该被完整保留的角色对白。".repeat(32)
	var parsed: Dictionary = interaction.call("_parse_ai_reply", JSON.stringify({
		"narration": "",
		"dialogue": long_dialogue,
	}))
	_expect(
		String(parsed.get("dialogue", "")) == long_dialogue,
		"Day 01 chat parsing still hard-cuts long model dialogue.",
		failures
	)
	interaction.free()


func _test_day01_generated_text_is_not_hard_cut(failures: Array[String]) -> void:
	var interaction := DAY01_B_SCRIPT.new()
	var review := "这是一段要完整展示的观察回顾，即使模型没有完全遵守提示词建议的字数，客户端也不能在某个字符位置把它拦腰截断。"
	_expect(
		String(interaction.call("_sanitize_review", review)) == review,
		"Day 01 review text is still hard-cut after generation.",
		failures
	)
	interaction.free()

	var jiang := JIANG_SCRIPT.new()
	var polished_report := "提交的汇报润色文本应当完整保留，不能因为模型超过建议字数就在句子中间被客户端直接截断。".repeat(4)
	var verdict_line := "这句表态虽然超过建议长度也不能硬砍"
	var parsed: Dictionary = jiang.call("_reply_dictionary_from_parsed", {
		"verdict": "pass",
		"reason": "",
		"part1": polished_report,
		"narration": "",
		"part2": "这份汇报我听明白了，内容完整，也有具体依据。",
		"ask_question": false,
		"question": "",
		"verdict_line": verdict_line,
	})
	_expect(
		String(parsed.get("part1", "")) == polished_report,
		"Jiang's polished report is still hard-cut after generation.",
		failures
	)
	_expect(
		String(parsed.get("verdict_line", "")) == verdict_line,
		"Jiang's verdict line is still hard-cut after generation.",
		failures
	)
	jiang.free()


func _test_ai_completion_boundary(failures: Array[String]) -> void:
	var partial := REQUEST_POLICY.completion_from_data({
		"choices": [{
			"finish_reason": "length",
			"message": {"content": "这句话生成到一半，因为", "reasoning_content": ""},
		}],
	})
	_expect(
		not bool(partial.get("ok", true)),
		"A length-limited partial model response still reaches the dialogue parser.",
		failures
	)
	_expect(
		not REQUEST_POLICY.is_complete_dialogue("嘿嘿，阿兰奇诺就是")
		and REQUEST_POLICY.is_complete_dialogue("嘿嘿，阿兰奇诺就是那只最胖也最快的橘猫。"),
		"Sentence-fragment validation does not protect the chat UI.",
		failures
	)


func _expect(condition: bool, message: String, failures: Array[String]) -> void:
	if not condition:
		failures.append(message)

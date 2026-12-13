extends Node

const CATALOG_SCRIPT := preload("res://scripts/phase_02/phase_02_task_02_prompt_catalog.gd")
const HISTORY_SCRIPT := preload("res://scripts/phase_02/phase_02_task_02_prompt_history.gd")
const GATEWAY_SCRIPT := preload("res://scripts/phase_02/phase_02_task_02_ai_gateway.gd")
const SERVICE_SCRIPT := preload("res://scripts/phase_02/phase_02_ai_service.gd")
const REQUEST_POLICY := preload("res://scripts/ai/zhipu_request_policy.gd")
const CLUE_CATALOG := preload("res://scripts/phase_02/phase_02_task_02_clue_catalog.gd")
const GLOSSARY := preload("res://scripts/phase_02/phase_02_glossary.gd")
const NPC_INTERACTION_SCENE := preload("res://scenes/剧情/phase_02_task_02_npc_interaction.tscn")
const ARRANGE_SCENE := preload("res://scenes/剧情/phase_02_task_02_arrange_rpg.tscn")


class StubGateway extends Node:
	var answer: Dictionary = {"ok": true, "data": {"agreed": false}}
	var messages: Array = []
	var calls := 0
	var responses: Array[Dictionary] = []
	var stream_texts: Array[String] = []
	func request_json(input: Array, _options := {}, _required: Array = []) -> Dictionary:
		calls += 1
		messages = input.duplicate(true)
		return responses.pop_front() if not responses.is_empty() else answer.duplicate(true)
	func request_json_stream(
		input: Array,
		_options := {},
		_required: Array = [],
		on_text_changed: Callable = Callable()
	) -> Dictionary:
		for value in stream_texts:
			if on_text_changed.is_valid():
				on_text_changed.call(value)
		return request_json(input, _options, _required)


func _install_stub(service: Node) -> StubGateway:
	service.gateway.free()
	var stub := StubGateway.new()
	service.add_child(stub)
	service.gateway = stub
	return stub


func _ready() -> void:
	var failures: Array[String] = []
	_test_catalog(failures)
	_test_visibility_filter(failures)
	_test_json_tail_parser(failures)
	await _test_gateway_array_boundary(failures)
	_test_request_policy(failures)
	_test_service_member_mapping(failures)
	await _test_streaming_interaction(failures)
	_test_clue_catalog(failures)
	_test_bottom_interaction_scene(failures)
	await _test_clue_state_machine(failures)
	await _test_v310_regressions(failures)
	if failures.is_empty():
		await get_tree().process_frame
		print("Task02 prompt framework: all checks passed.")
		get_tree().quit(0)
		return
	for failure in failures:
		push_error(failure)
	get_tree().quit(1)


func _test_catalog(failures: Array[String]) -> void:
	var catalog = CATALOG_SCRIPT.new()
	var export_config := ConfigFile.new()
	export_config.load("res://export_presets.cfg")
	for section in ["preset.0", "preset.1"]:
		var include_filter := String(export_config.get_value(section, "include_filter", ""))
		_expect(
			include_filter.contains("phase_02_task_02_v3_0_6.md")
			and include_filter.contains("phase_02_task_02_v3_1_0.md"),
			"Export preset omits a Task02 prompt version needed by old/new packaged scripts.",
			failures
		)
	_expect(catalog.is_ready(), "Prompt catalog failed: %s" % catalog.error_message, failures)
	_expect(
		int(catalog.diagnostics().get("block_count", 0)) == 15,
		"Prompt catalog did not extract all 15 runtime blocks.",
		failures
	)
	_expect(
		not catalog.prompt(CATALOG_SCRIPT.P2_SYSTEM).contains("地下约会"),
		"P2 zero-truth system prompt contains the private dating truth.",
		failures
	)
	_expect(
		not catalog.member_card("B", false).contains("【私密"),
		"Unselected member card still contains its private section.",
		failures
	)
	var rendered: String = (
		catalog
		. render(
			CATALOG_SCRIPT.P2_USER,
			{
				"game_time": "16:42:00",
				"time_left": "18 分 00 秒",
				"place": "练习室",
				"selected": "郑多温",
				"npc_cards": "测试卡",
				"history": "（暂无相关记录）",
				"player_input": "测试输入",
			}
		)
	)
	for placeholder in [
		"{game_time}",
		"{time_left}",
		"{place}",
		"{selected}",
		"{npc_cards}",
		"{history}",
		"{player_input}",
	]:
		_expect(
			not rendered.contains(placeholder), "Unresolved placeholder: %s" % placeholder, failures
		)


func _test_visibility_filter(failures: Array[String]) -> void:
	var ledger = HISTORY_SCRIPT.new()
	var names := {"li": "李智妍", "director": "郑多温"}
	ledger.add_event("李智妍", "只属于李智妍的通话", ["li"], "call", "16:40:00")
	ledger.add_event("你", "玩家私下查手机", [], "free_action", "16:41:00")
	ledger.add_event("郑多温", "只属于总监的现场交谈", ["director"], "room", "16:42:00")
	var li_view: String = ledger.render_for(["li"], names, false)
	_expect(li_view.contains("只属于李智妍的通话"), "Li history lost her own event.", failures)
	_expect(not li_view.contains("玩家私下查手机"), "Private player event leaked to Li.", failures)
	_expect(not li_view.contains("只属于总监的现场交谈"), "Director event leaked to Li.", failures)
	var full_view: String = ledger.render_for([], names, true)
	_expect(full_view.contains("玩家私下查手机"), "Full history lost a private event.", failures)
	for index in range(30):
		ledger.add_event("李智妍", "事件%02d %s" % [index, "长".repeat(500)], ["li"], "call", "16:43:00")
	var capped_view: String = ledger.render_for(["li"], names, false)
	_expect(capped_view.contains("事件00") and capped_view.contains("事件29"), "Full recipient history was truncated.", failures)
	_expect(ledger.export_state().size() == 33, "History ledger lost earlier evidence.", failures)


func _test_json_tail_parser(failures: Array[String]) -> void:
	var gateway = GATEWAY_SCRIPT.new()
	var raw := "模型输出如下：\n" + '{"replies":[{"speaker":"郑多温","text":"请说明具体安排。"}],"unlock_jayden":false}'
	var parsed: Dictionary = gateway.parse_json_object(raw)
	_expect(parsed.has("replies"), "JSON tail parser did not find the P2 result object.", failures)
	_expect(
		not bool(parsed.get("unlock_jayden", true)),
		"JSON tail parser changed a boolean value.",
		failures
	)
	var p2_required_fields: Array[String] = ["replies"]
	_expect(
		bool(gateway.call("_has_contract", parsed, p2_required_fields)),
		"P2 rejected a usable model reply because an optional effect field was omitted.",
		failures
	)
	var text_payload: Dictionary = gateway.call("_payload", [], {}, false)
	var json_payload: Dictionary = gateway.call("_payload", [], {}, true)
	_expect(
		not text_payload.has("response_format"),
		"P2 text-mode payload unexpectedly enabled JSON mode.",
		failures
	)
	_expect(
		json_payload.has("response_format"),
		"Structured route payload did not enable JSON mode.",
		failures
	)
	gateway.free()


func _test_gateway_array_boundary(failures: Array[String]) -> void:
	var gateway = GATEWAY_SCRIPT.new()
	add_child(gateway)
	# 数组字面量和由 JSON/Dictionary 取出的列表都是普通 Array；网关边界必须能接收。
	var generic_required_fields: Array = ["replies", "unlock_jayden"]
	var response: Dictionary = await gateway.request_json(
		[], {"timeout": 0.01}, generic_required_fields
	)
	_expect(
		not bool(response.get("ok", true))
		and String(response.get("error", "")).contains("API Key"),
		"Gateway rejected a generic Array before reaching the request boundary.",
		failures
	)
	remove_child(gateway)
	gateway.free()


func _test_request_policy(failures: Array[String]) -> void:
	var payload := REQUEST_POLICY.apply({"messages": []}, "glm-5.2")
	_expect(String(payload.get("model", "")) == "glm-5.2", "Request policy changed the model.", failures)
	_expect(int(payload.get("max_tokens", 0)) == 6000, "Request policy did not set max_tokens to 6000.", failures)
	_expect(
		String(payload.get("thinking", {}).get("type", "")) == "disabled",
		"Request policy did not disable thinking for GLM-5.2.",
		failures
	)
	var normalized_payload := REQUEST_POLICY.apply({"messages": [], "max_tokens": 768}, "glm-5.2")
	_expect(int(normalized_payload.get("max_tokens", 0)) == 768, "Request policy ignored the route-specific output budget.", failures)
	_expect(
		String(normalized_payload.get("thinking", {}).get("type", "")) == "disabled",
		"GLM-5.2 dialogue requests did not explicitly disable thinking.",
		failures
	)
	var legacy_payload := REQUEST_POLICY.apply(
		{"messages": [], "thinking": {"type": "enabled"}}, "glm-4-air-250414"
	)
	_expect(
		not legacy_payload.has("thinking"),
		"Request policy applied the GLM-4.5+ thinking field to a legacy model.",
		failures
	)
	var exhausted := REQUEST_POLICY.completion_from_data({
		"choices": [{
			"finish_reason": "length",
			"message": {"content": "", "reasoning_content": "internal reasoning"}
		}]
	})
	_expect(
		String(exhausted.get("error", "")) == REQUEST_POLICY.THINKING_BUDGET_MESSAGE,
		"Thinking-only response was not converted to the human-readable retry message.",
		failures
	)
	var partial := REQUEST_POLICY.completion_from_data({
		"choices": [{
			"finish_reason": "length",
			"message": {"content": "这句话只生成了一半，因为", "reasoning_content": ""}
		}]
	})
	_expect(
		not bool(partial.get("ok", true))
		and String(partial.get("error", "")) == REQUEST_POLICY.TRUNCATED_COMPLETION_MESSAGE,
		"A non-empty response marked as length-limited was accepted as complete.",
		failures
	)
	_expect(
		not REQUEST_POLICY.is_complete_dialogue("嘿嘿，阿兰奇诺就是")
		and not REQUEST_POLICY.is_complete_dialogue("行啦，我真的没事。对了——")
		and REQUEST_POLICY.is_complete_dialogue("嘿嘿，阿兰奇诺就是那只最胖也最快的橘猫。"),
		"Dialogue completeness validation did not reject sentence fragments.",
		failures
	)


func _test_streaming_interaction(failures: Array[String]) -> void:
	var service = SERVICE_SCRIPT.new()
	add_child(service)
	var stub := _install_stub(service)
	var speaker := Global.get_character_name("A")
	var long_line := "这是一条不会被程序截断的完整台词。".repeat(32)
	var first_item := {"speaker": speaker, "text": long_line}
	stub.stream_texts = [
		'{"replies":[' + JSON.stringify(first_item) + ',{"speaker":"' + speaker,
		'{"replies":[' + JSON.stringify(first_item) + ']}'
	]
	stub.answer = {
		"ok": true,
		"data": {"replies": [first_item], "unlock_jayden": false},
	}
	var previews: Array = []
	var on_preview := func(replies: Array, _metadata: Dictionary) -> void:
		previews.append(replies.duplicate(true))
	var result: Dictionary = await service.request_interaction(
		"room",
		["A"],
		"请回应。",
		{
			"debut_members": ["A", "D", "E"],
			"focus_member_id": "E",
			"current_location": "练习室",
			"remaining_minutes": 30.0,
		},
		on_preview
	)
	var saw_complete_preview := false
	for preview in previews:
		if (
			preview is Array
			and not preview.is_empty()
			and String(preview[0].get("dialogue", "")) == long_line
		):
			saw_complete_preview = true
	_expect(
		saw_complete_preview,
		"A complete reply was not exposed before final JSON handling.",
		failures
	)
	var final_replies: Array = result.get("replies", [])
	_expect(
		not final_replies.is_empty()
		and String(final_replies[0].get("dialogue", "")) == long_line,
		"Player-visible generated dialogue was truncated.",
		failures
	)
	var arrange = ARRANGE_SCENE.instantiate()
	_expect(
		bool(arrange.call("_interaction_streaming_enabled")),
		"The arrange RPG scene did not opt into streamed dialogue.",
		failures
	)
	arrange.call("_append_transcript", "room:A", speaker, long_line, false, long_line)
	var saved_transcript: Array = arrange.session_transcripts.get("room:A", [])
	_expect(
		not saved_transcript.is_empty()
		and String(saved_transcript[0].get("dialogue", "")) == long_line
		and String(saved_transcript[0].get("narration", "")) == long_line,
		"The dialogue transcript still truncates player-visible text.",
		failures
	)
	arrange.free()
	remove_child(service)
	service.free()


func _test_service_member_mapping(failures: Array[String]) -> void:
	var service = SERVICE_SCRIPT.new()
	add_child(service)
	_expect(
		[
			Global.get_character_name("A"),
			Global.get_character_name("B"),
			Global.get_character_name("C"),
			Global.get_character_name("D"),
			Global.get_character_name("E"),
		] == ["韩叙言", "林夏雨", "崔昰昀", "达米", "宋银雨"],
		"The fixed A-E character mapping changed.",
		failures
	)
	_expect(
		service.FAST_MODEL == "glm-5.2",
		"Interactive dialogue drifted from the documented GLM-5.2 model.",
		failures
	)
	_expect(
		service.REQUEST_MAX_TOKENS == 6000,
		"Phase 2 drifted from the documented unified 6000-token request budget.",
		failures
	)
	_expect(
		bool(service.prompt_diagnostics().get("ready", false)),
		"Prompt service did not initialize its catalog.",
		failures
	)
	var cards: String = (
		service
		. call(
			"_build_room_cards",
			["director", "D"],
			{
				"debut_members": ["A", "D", "E"],
				"focus_member_id": "E",
				"member_profile_overrides": {},
			}
		)
	)
	_expect(
		service.call("_member_slot_map", {"debut_members": ["A", "D", "E"], "focus_member_id": "E"})
		== {"A": "A", "B": "D", "C": "E"},
		"Task roles A/B/C were confused with the fixed character IDs A-E.",
		failures
	)
	_expect(
		service.call("_normalize_inner_monologue", "“%s”" % "一".repeat(100)).length() == 100
		and service.call("_normalize_inner_monologue", "一".repeat(99)).is_empty()
		and service.call("_normalize_inner_monologue", "一".repeat(151)).is_empty(),
		"P1 did not enforce the documented 100-150 inner-character range.",
		failures
	)
	_expect(cards.contains("今晚21:00录音当事人是宋银雨"), "Focus member was not mapped to slot C.", failures)
	_expect(
		cards.contains("韩叙言、林夏雨、崔昰昀、达米、宋银雨是同期候选练习生")
		and cards.contains("任何一人都不可能把另外四人说成")
		and cards.contains("达米｜已进入三人出道组 CR:OWN"),
		"P2 room prompt lost the five-member relationship or current roster state.",
		failures
	)
	_expect(
		cards.contains("【达米 · 私密区｜仅达米本人扮演时可用】")
		and cards.contains("仅本人使用的既有关系与称呼：达米亚诺，意韩混血；与玩家相识一个月，习惯称她为姐姐")
		and cards.contains("仅本人扮演时使用的稳定性格")
		and not cards.contains("【韩叙言 · 私密区")
		and not cards.contains("【宋银雨 · 私密区")
		and not cards.contains("脚踝白天练的时候扭了一下"),
		"Runtime member cards retained an invented placeholder injury or lost personality.",
		failures
	)
	var a_only_cards: String = service.call(
		"_build_room_cards",
		["A"],
		{"debut_members": ["A", "D", "E"], "focus_member_id": "E", "member_profile_overrides": {}},
	)
	_expect(
		a_only_cards.contains("公开身份：本名达米亚诺，意韩混血")
		and not a_only_cards.contains("与玩家相识一个月")
		and not a_only_cards.contains("习惯称她为姐姐"),
		"Another member received Dami's private relationship with the player.",
		failures
	)
	_expect(
		not cards.contains("昨晚没睡好"),
		"Unselected slot-A member private data leaked into the cards.",
		failures
	)
	_expect(
		not cards.contains("证明自己的劲"),
		"Unselected slot-C member private data leaked into the cards.",
		failures
	)
	var group_cards: String = (
		service
		. call(
			"_build_room_cards",
			["director"],
			{
				"debut_members": ["A", "D", "E"],
				"focus_member_id": "E",
				"member_profile_overrides": {},
			}
		)
	)
	_expect(
		group_cards.contains("- 郑多温：")
		and group_cards.contains("【韩叙言 · 公开区】")
		and group_cards.contains("【达米 · 公开区】")
		and group_cards.contains("【宋银雨 · 公开区】")
		and not group_cards.contains("私密区｜")
		and not group_cards.contains("编舞师"),
		"Director style card is missing or removed character remains.",
		failures
	)
	_expect(
		String(service.call("_jayden_status", {"jayden_call_blocked": true})).contains("拉黑"),
		"P6 state did not preserve the blocked JAYDEN call outcome.",
		failures
	)
	var sanitized: Dictionary = (
		service
		. call(
			"_sanitize_room_result",
			{
				"replies":
				[
					{"speaker": "你", "text": "越权替玩家说话"},
					{"speaker": "旁白", "text": "郑多温抬眼看向你。"},
					{"speaker": "舞蹈总监", "text": "（皱眉）理由先说清楚，我们再商量。"},
				],
				"unlock_jayden": false,
			},
			["director"],
			"能改吗？",
			{"debut_members": ["A", "D", "E"], "focus_member_id": "E"}
		)
	)
	var replies: Array = sanitized.get("replies", [])
	_expect(replies.size() == 1, "Speaker filter kept an unauthorized reply.", failures)
	if replies.size() == 1:
		_expect(
			String(replies[0].get("speaker", "")) == "郑多温",
			"Speaker alias was not normalized for the current UI.",
			failures
		)
		_expect(
			String(replies[0].get("narration", "")).contains("皱眉"),
			"Parenthetical action was not moved into narration.",
			failures
		)
	var fallback: Dictionary = service.call(
		"_fallback_interaction",
		"room",
		["director"],
		"老师好，咱们 C 今天的进度怎么样呀，中心位测试完成了吗？",
		{},
		"测试故障",
	)
	var fallback_replies: Array = fallback.get("replies", [])
	_expect(
		bool(fallback.get("fallback_used", false))
		and fallback_replies.is_empty(),
		"Failed model request fabricated a playable response.",
		failures
	)
	remove_child(service)
	service.free()


func _test_clue_catalog(failures: Array[String]) -> void:
	var source := FileAccess.get_file_as_string("res://prompts/phase_02_task_02_v3_1_0.md")
	_expect(CLUE_CATALOG.CLUES.size() == 9, "CLUES catalog did not include all nine v3.1.0 entries.", failures)
	var seen: Array[String] = []
	for raw_clue in CLUE_CATALOG.CLUES:
		var clue: Dictionary = raw_clue
		var clue_id := String(clue.get("id", ""))
		var content := String(clue.get("content", ""))
		_expect(not clue_id.is_empty() and not seen.has(clue_id), "CLUES contains a blank or duplicate id.", failures)
		seen.append(clue_id)
		_expect(source.contains("### %s" % clue_id), "CLUES id is missing from the accepted Markdown: %s" % clue_id, failures)
		_expect(source.contains("  > %s" % content), "CLUES content drifted from the accepted Markdown: %s" % clue_id, failures)
	_expect(
		CLUE_CATALOG.p4_list([]).contains("studio_schedule")
		and not CLUE_CATALOG.p4_list(["studio_schedule"]).contains("id: studio_schedule"),
		"P4 clue list did not hide an already discovered studio_schedule clue.",
		failures
	)


func _test_bottom_interaction_scene(failures: Array[String]) -> void:
	var interaction := NPC_INTERACTION_SCENE.instantiate()
	_expect(interaction.get_node_or_null("底部输入区/消息输入") != null, "Bottom dialogue input is missing.", failures)
	_expect(interaction.get_node_or_null("底部输入区/交互选择条/对象按钮") != null, "Multi-NPC selector is missing.", failures)
	var selector := interaction.get_node_or_null("底部输入区/交互选择条") as Panel
	_expect(
		selector != null and selector.position == Vector2(128, 418) and selector.size == Vector2(896, 78),
		"The dialogue selector is no longer aligned with the bottom input artwork.",
		failures
	)
	_expect(
		interaction.get_node_or_null("底部输入区/交互选择条/状态提示") != null,
		"The compact selector status is missing.",
		failures
	)
	_expect(interaction.get_node_or_null("说话人立绘") != null, "Speaker-state portrait layer is missing.", failures)
	_expect(interaction.get_node_or_null("底部对话框/正文") != null, "Bottom response dialogue box is missing.", failures)
	var speaker_label := interaction.get_node_or_null("底部对话框/说话人") as Label
	_expect(
		speaker_label != null and speaker_label.get_theme_color("font_color") == Color.WHITE,
		"Bottom dialogue speaker name is not pure white.",
		failures
	)
	_expect(interaction.get_node_or_null("聊天窗口") == null, "Legacy full chat window still exists.", failures)
	interaction.free()


func _test_clue_state_machine(failures: Array[String]) -> void:
	var task := ARRANGE_SCENE.instantiate()
	add_child(task)
	# 逻辑测试不启动 MP3 播放，避免立即销毁场景时音频线程仍持有 playback。
	task.ui_sfx.queue_free()
	task.ui_sfx = null
	task.set_process(false)
	_install_stub(task.ai_service)
	var player_nameplate := task.get_node_or_null("主控场景布局/主控_占位/主控姓名") as Label
	var player_controller := task.get_node_or_null("主控场景布局/主控_占位") as CharacterBody2D
	var phase_two_hotbar := task.get_node_or_null("主控场景布局/主控_占位/CanvasLayer/Hotbar") as Control
	_expect(
		player_nameplate != null and player_nameplate.position == Vector2(-72, 2),
		"The Task02 player nameplate drifted away from the character artwork.",
		failures
	)
	var t_key := InputEventKey.new()
	t_key.keycode = KEY_T
	t_key.pressed = true
	if player_controller != null:
		player_controller.call("_input", t_key)
	_expect(
		player_controller != null
		and not bool(player_controller.get("inventory_hotbar_enabled"))
		and phase_two_hotbar != null
		and not phase_two_hotbar.visible,
		"Phase 2 still exposes the office inventory hotbar when the player types T.",
		failures
	)
	var director_actor := task.get_node_or_null("休息室场景人物/舞蹈总监_占位") as Node2D
	var choreographer_actor := task.get_node_or_null("可编辑场景布局/编舞师_占位") as Node2D
	task.set("current_location", "practice_room")
	var practice_targets: Array = task.call("_available_room_targets")
	task.set("current_location", "rest_room")
	var rest_targets: Array = task.call("_available_room_targets")
	_expect(director_actor != null, "The dance director is missing from the rest-room scene tree.", failures)
	_expect(
		choreographer_actor == null,
		"The choreographer should be a dialogue speaker state, not an independent overworld actor.",
		failures
	)
	_expect(
		not practice_targets.has("choreographer") and not practice_targets.has("director") and practice_targets.size() == 3
		and rest_targets == ["director"],
		"Room dialogue targets do not match the director/rest-room and choreographer/practice-room split.",
		failures
	)
	var hud := task.get_node_or_null("阶段二RPG可编辑UI/场景HUD") as Control
	var map_entry := hud.get_node_or_null("地图入口") as TextureButton if hud != null else null
	var solution_entry := hud.get_node_or_null("提交方案入口") as TextureButton if hud != null else null
	var free_action_entry := hud.get_node_or_null("自由行动入口") as Button if hud != null else null
	var clue_entry := hud.get_node_or_null("线索与提示入口") as Button if hud != null else null
	_expect(
		map_entry != null and map_entry.texture_normal != null,
		"The supplied Task02 map icon is not exposed as a scene-tree TextureButton.",
		failures
	)
	_expect(
		solution_entry != null and solution_entry.texture_normal != null,
		"The supplied Task02 solution icon is not exposed as a scene-tree TextureButton.",
		failures
	)
	_expect(
		free_action_entry != null and clue_entry != null
		and free_action_entry.size == Vector2(174, 32)
		and clue_entry.position.y - free_action_entry.position.y == 38
		and free_action_entry.has_node("功能章/功能代号")
		and clue_entry.has_node("功能章/功能代号"),
		"The two investigation entries lost their compact pixel-sticker variants.",
		failures
	)
	var solution_sheet := task.find_child("最终协调方案手账", true, false) as Panel
	var solution_pixel_icon := task.find_child("协调方案像素图标", true, false) as TextureRect
	_expect(
		solution_sheet != null and solution_sheet.position == Vector2(112, 22)
		and solution_sheet.size == Vector2(928, 604)
		and solution_pixel_icon != null,
		"The final solution form lost its compact pixel-notebook layout.",
		failures
	)
	var phone_overlay := task.get_node_or_null("手机_沉浸式界面") as Control
	var blur_layer := task.get_node_or_null("手机_沉浸式界面/手机背景虚化") as ColorRect
	_expect(phone_overlay != null, "The immersive phone overlay is missing.", failures)
	_expect(
		blur_layer != null and blur_layer.material is ShaderMaterial,
		"The phone no longer blurs the live scene background.",
		failures
	)
	_expect(
		task.get_node_or_null("手机_沉浸式界面/手机屏幕/手机桌面/通讯录图标") != null,
		"The supplied contact icon is missing from the phone desktop.",
		failures
	)
	_expect(
		task.get_node_or_null("手机_沉浸式界面/手机屏幕/手机桌面/咪喵图标") != null,
		"The former mail slot was not replaced by the Mimeow icon.",
		failures
	)
	var drawer := task.get_node_or_null("手机_沉浸式界面/手机屏幕/通讯录/联系人抽屉") as Control
	var jayden_card := task.get_node_or_null("手机_沉浸式界面/手机屏幕/通讯录/联系人抽屉/联系人名片_jayden") as Control
	_expect(
		task.get_node_or_null("手机_沉浸式界面/手机屏幕/通讯录/搜索背景") != null
		and task.get_node_or_null("手机_沉浸式界面/手机屏幕/通讯录/通讯录搜索按钮") != null,
		"The supplied contact search artwork is incomplete.",
		failures
	)
	_expect(drawer != null and not drawer.visible, "The contact drawer must start collapsed.", failures)
	_expect(jayden_card != null and not jayden_card.visible, "JAYDEN appeared before his number was unlocked.", failures)
	var overall_terms = GLOSSARY.get_seen()
	for required_term in ["mimeowwork", "ar", "jayden", "eleven", "culture"]:
		_expect(
			overall_terms.has(required_term),
			"The Phase02 overall notebook lost the Task02 intro term: %s" % required_term,
			failures
		)
	task.call("_open_notebook")
	var shared_notebook := task.get_node_or_null("共享词条笔记") as Control
	_expect(
		shared_notebook != null and shared_notebook.visible,
		"The notebook icon did not open the shared Phase02 overall glossary.",
		failures
	)
	task.call("_close_notebook")
	task.call("_expand_phone_contact_drawer")
	_expect(drawer != null and drawer.visible, "The contact search button did not expand the drawer.", failures)
	var before_seconds := float(task.get("remaining_seconds"))
	task.call("_search_mimeow_work", "jayden")
	task.call("_search_mimeow_work", "jiang")
	var found: Array = task.get("clues_found")
	_expect(found.has("jayden_schedule"), "MimeowWork did not trigger jayden_schedule.", failures)
	_expect(found.has("jae_schedule"), "MimeowWork did not trigger jae_schedule.", failures)
	_expect(found.has("jayden_record"), "The two schedule clues did not chain to jayden_record.", failures)
	_expect(
		is_equal_approx(float(task.get("remaining_seconds")), before_seconds - 20.0),
		"Each MimeowWork query must cost ten seconds.",
		failures
	)
	task.set("task_started", true)
	task.call("_process", 120.0)
	_expect(
		is_equal_approx(float(task.get("remaining_seconds")), before_seconds - 20.0),
		"Real elapsed time changed the Task02 clock.",
		failures
	)
	task.call("_move_to_location", "hallway")
	_expect(
		is_equal_approx(float(task.get("remaining_seconds")), before_seconds - 50.0),
		"Changing from the practice room to the hallway did not charge 30 seconds.",
		failures
	)
	task.set("active_clue_notice", "jayden_record")
	task.call("_show_notice", "新的记录", CLUE_CATALOG.content("jayden_record"))
	var notice_continue := task.get("notice_close_button") as Button
	var notice_card := (task.get("notice_overlay") as Control).get_child(1) as Panel
	_expect(
		notice_continue != null and notice_continue.text == "继续 ▸",
		"jayden_record did not expose the required continue action.",
		failures
	)
	_expect(
		notice_card.size == Vector2(700, 424)
		and notice_card.has_node("青蓝标题带")
		and notice_card.has_node("标题贴纸")
		and notice_card.has_node("记录纸张")
		and notice_card.has_node("线索收录标签"),
		"The record notice did not build the compact in-game stationery layout.",
		failures
	)
	task.call("_close_notice")
	found = task.get("clues_found")
	_expect(found.has("jayden_number"), "Continuing jayden_record did not unlock jayden_number.", failures)
	task.call("_unlock_jayden_contact")
	found = task.get("clues_found")
	_expect(found.has("jayden_call"), "Unlocking the contact did not trigger jayden_call.", failures)
	_expect(jayden_card != null and jayden_card.visible, "JAYDEN did not appear after his number was unlocked.", failures)
	task.call("_open_phone_contact_card", "li")
	var call_button := task.get("phone_contact_action_call") as Button
	var sms_button := task.get("phone_contact_action_sms") as Button
	_expect(call_button != null and sms_button != null, "Contact call/SMS actions are missing.", failures)
	if sms_button != null:
		sms_button.pressed.emit()
	_expect(
		String(task.get("current_phone_target")) == "li"
		and String(task.get("interaction_mode")) == "sms"
		and (task.get("phone_session") as Control).visible,
		"The contact SMS button did not open a writable Li Zhiyan message session.",
		failures
	)
	task.call("_return_to_phone_home")
	task.call("_start_phone_contact", "jiang", "sms")
	(task.get("phone_session_input") as TextEdit).text = "姜组长，请回电确认今晚录音安排。"
	task.call("_send_interaction")
	_expect(
		String((task.get("phone_session_state") as Label).text).contains("180 秒仍未读")
		and String((task.get("phone_session_transcript") as RichTextLabel).text).contains("消息已送达")
		and (task.get("clues_found") as Array).has("jae_unreachable"),
		"Jiang Encai SMS did not complete the documented 180-second unread program route.",
		failures
	)
	task.call("_return_to_phone_home")
	for attempt in range(4):
		task.call("_open_phone_contact_card", "jayden")
		if call_button != null:
			call_button.pressed.emit()
		if attempt < 3:
			_expect(
				String((task.get("phone_session_state") as Label).text).contains("60 秒"),
				"JAYDEN call attempt %d did not follow the 60-second no-answer state." % (attempt + 1),
				failures
			)
			task.call("_return_to_phone_home")
	var wait_button := task.get("phone_session_wait") as Button
	var give_up_button := task.get("phone_session_give_up") as Button
	_expect(
		wait_button != null and wait_button.visible and give_up_button != null and give_up_button.visible,
		"The fourth JAYDEN call did not expose Continue waiting / Hang up after 15 seconds.",
		failures
	)
	if wait_button != null:
		wait_button.pressed.emit()
	_expect(
		bool(task.get("jayden_call_connected"))
		and wait_button != null and wait_button.text == "继续 ▸"
		and not (task.get("phone_session_input") as TextEdit).visible,
		"The connected JAYDEN call skipped the fixed opening sequence.",
		failures
	)
	if wait_button != null:
		for _page in range(3):
			wait_button.pressed.emit()
	var opening_transcript := String((task.get("phone_session_transcript") as RichTextLabel).text)
	_expect(
		(task.get("phone_session_input") as TextEdit).visible
		and (task.get("phone_session_send") as Button).visible
		and opening_transcript.contains("喂，您好，请问有什么事？")
		and opening_transcript.contains("电话终于接通。")
		and opening_transcript.contains("陌生的女声")
		and opening_transcript.contains("等你先开口"),
		"The three-step JAYDEN opening did not finish before enabling player input.",
		failures
	)
	task.call("_return_to_phone_home")
	task.call("_open_phone_contact_card", "jayden")
	_expect(sms_button != null and not sms_button.visible, "JAYDEN incorrectly exposes an SMS action.", failures)
	task.set("director_talk_count", 5)
	await task.call("_maybe_fire_director_stall_hint")
	found = task.get("clues_found")
	_expect(found.has("director_stall"), "Five teacher talks did not trigger director_stall.", failures)
	_expect(
		not bool(task.get("ending_shown")),
		"A clue trigger started the ending before the player submitted a solution.",
		failures
	)
	_expect(task.get_node_or_null("阶段二RPG可编辑UI/场景HUD/小任务栏美术") == null, "The removed HUD task strip is still present.", failures)
	_expect(task.get_node_or_null("阶段二RPG可编辑UI/场景HUD/小任务文字") == null, "The removed HUD task text is still present.", failures)
	_expect(task.get_node_or_null("阶段二RPG可编辑UI/地图页面/展开任务栏") == null, "The removed map task entry is still present.", failures)
	_expect(task.get_node_or_null("阶段二RPG可编辑UI/大任务栏页面") == null, "The removed guided task board is still present.", failures)
	_expect(not _has_non_empty_tooltip(task), "Task02 still contains a native tooltip that can show a gray hover bar.", failures)
	var map_close_art := task.get_node("阶段二RPG可编辑UI/地图页面/地图关闭图标美术") as TextureRect
	var map_close_button := task.get_node("阶段二RPG可编辑UI/地图页面/关闭地图") as Button
	var rest_room_button := task.get_node("阶段二RPG可编辑UI/地图页面/休息室入口") as Button
	_expect(map_close_art.position == Vector2(960, 58), "The map close artwork is not anchored at the top-right bezel.", failures)
	_expect(not map_close_button.get_rect().intersects(rest_room_button.get_rect()), "The map close button overlaps the rest-room destination hotspot.", failures)
	var free_action_clues: Array[String] = task.call("_free_action_allowed_clue_ids")
	_expect(free_action_clues == ["studio_schedule"], "Free-action clue allowlist lost its typed string array.", failures)
	remove_child(task)
	task.free()


func _has_non_empty_tooltip(node: Node) -> bool:
	if node is Control and not (node as Control).tooltip_text.is_empty():
		return true
	for child in node.get_children():
		if _has_non_empty_tooltip(child):
			return true
	return false


func _expect(condition: bool, message: String, failures: Array[String]) -> void:
	if not condition:
		failures.append(message)


func _test_v310_regressions(failures: Array[String]) -> void:
	var task := ARRANGE_SCENE.instantiate()
	add_child(task)
	# 逻辑测试不启动 MP3 播放，避免立即销毁场景时音频线程仍持有 playback。
	task.ui_sfx.queue_free()
	task.ui_sfx = null
	task.set_process(false)
	task.task_started = true
	var service: Node = task.ai_service
	var stub := _install_stub(service)
	var members: Array = task.members.duplicate()
	var names: Array = service._target_display_names(members)
	var state: Dictionary = task._task_state_for_ai()
	# 在场者能听到单人交谈，另一房间不能听到；不可跨房间发起 P2。
	service._record_interaction_turn("room", [members[0]], "只对成员说的安排", {"replies": [{"speaker": names[0], "dialogue": "我听到了。"}]}, state)
	_expect(service.history.render_for([members[1]], {}, false).contains("只对成员说的安排"), "Same-room witness lost dialogue.", failures)
	_expect(not service.history.render_for(["director"], {}, false).contains("只对成员说的安排"), "Cross-room dialogue leaked to director.", failures)
	var rejected: Dictionary = await service.request_interaction("room", ["director"], "跨房间说话", state)
	_expect(rejected.get("fallback_used", false) and stub.calls == 0, "Off-site NPC request reached model.", failures)
	# 一个角色两条高度重合的同轮回复只留一条；三人全部补齐且旁白独立。
	var result: Dictionary = service._sanitize_room_result({"replies": [
		{"speaker": names[0], "text": "（皱眉）今晚练习计划每一项都必须落实好才可以。你先说说吧。"},
		{"speaker": names[0], "text": "理由呢？今晚练习计划每一项都必须落实好才可以。"},
		{"speaker": "你", "text": "我同意了"},
		{"speaker": "编舞师", "text": "我也来帮忙"}
	]}, members, "协调", state)
	_expect(result.replies.size() == 3, "Same-turn dedupe or selected-speaker completion failed.", failures)
	for reply in result.replies:
		_expect(not String(reply.dialogue).contains("（") and not String(reply.narration).is_empty(), "Speech/action split failed.", failures)
	var split: Dictionary = service._extract_leading_action("好的（皱眉），可以。(点头)", "郑多温")
	_expect(split.dialogue == "好的，可以。" and split.narration.contains("郑多温点头"), "Mid-sentence or trailing action remained in speech.", failures)
	# 玩家单方面诉求不能生成证据、号码或同意。
	task._apply_interaction_effects({"effects": {}}, ["director"], "JAYDEN 录音号码请给我，中心位明天七点补测，今晚可以了吧。")
	_expect(not task.contact_unlocked and not task.facts.has("director_agreed"), "Player keywords manufactured NPC agreement/contact.", failures)
	task._apply_interaction_effects({"effects": {}}, ["jayden"], "今晚录音安排？")
	_expect(not task.facts.has("jayden_denial"), "Question manufactured a denial.", failures)
	# 模型演出了交付号码但漏置标记：复核 NPC 行为后仍能正确解锁。
	var director_state := state.duplicate(true)
	director_state["current_location"] = "休息室"
	stub.responses = [{"ok": true, "data": {"replies": [{"speaker": "郑多温", "text": "JAYDEN 的号码我给你，你记好了。"}], "unlock_jayden": false}}, {"ok": true, "data": {"granted": true}}]
	result = await service.request_interaction("room", ["director"], "麻烦您给我 JAYDEN 的工作号码，核实录音用。", director_state)
	_expect(result.effects.unlock_contact, "Delivered number stayed locked when model omitted its effect flag.", failures)
	# P4 口述移动连 history 都不能落地；错误响应不伪造行动。
	var history_before: int = service.history.events.size()
	stub.answer = {"ok": true, "data": {"narration": "你到了隔壁", "clue_ids": ["studio_schedule"], "time_cost": 30, "move_intent": true, "unlock_jayden": true}}
	var action: Dictionary = await service.request_free_action("去隔壁", state, "", ["studio_schedule"])
	_expect(action.time_cost == 0 and not action.unlock_jayden and service.history.events.size() == history_before, "Blocked movement mutated time, history or contact.", failures)
	stub.answer = {"ok": false, "error": "模拟超时"}
	action = await service.request_free_action("查排期", state, "", ["studio_schedule"])
	_expect(action.get("fallback_used", false) and service.history.events.size() == history_before, "Failed P4 wrote history.", failures)
	# 姜恩彩身份和追问计数不得被坏回复推进；计数跨普通问题不清零。
	state["jayden_call_connected"] = true
	stub.answer = {"ok": true, "data": {"replies": [], "identified": true, "pressing": true}}
	await service.request_interaction("call", ["jayden"], "您和 JAYDEN 为什么一起？", state)
	_expect(not service.jiang_call_state.identified and service.jiang_call_state.press_count == 0, "Unusable call reply mutated identity or pressure.", failures)
	for index in range(5):
		var pressing := index in [0, 2, 4]
		stub.answer = {"ok": true, "data": {"replies": [{"speaker": "姜恩彩", "text": "请说明工作上的事。"}], "identified": true, "pressing": pressing}}
		result = await service.request_interaction("call", ["jayden"], "询问", state)
	_expect(not String(stub.messages[0].content).contains("{player_name}"), "Jiang system prompt left the player-name placeholder unresolved.", failures)
	_expect(service.jiang_call_state.press_count == 3 and result.effects.hang_up, "Third accumulated press did not force hangup.", failures)
	# 陌生来电未自报家门时，模型不能靠一个错误 identified 标记跳过保密边界。
	service.jiang_call_state = {"identified": false, "press_count": 0}
	stub.answer = {"ok": true, "data": {"replies": [{"speaker": "姜恩彩", "text": "我是姜恩彩，这是 JAYDEN 的手机。"}], "identified": true, "pressing": false}}
	result = await service.request_interaction("call", ["jayden"], "请问您是谁？", state)
	_expect(
		result.get("fallback_used", false)
		and not service.jiang_call_state.identified
		and service.jiang_call_state.press_count == 0,
		"Unidentified JAYDEN call leaked identities or mutated call state.",
		failures
	)
	# 第四次等待时所有出口同样拉黑；撤销恢复等待态和拨号计数。
	task.contact_unlocked = true
	task.jayden_call_attempts = 3
	task._start_jayden_call_attempt()
	var waiting_seconds: float = task.remaining_seconds
	task._begin_action("hangup", "jayden")
	task._phone_to_desktop()
	_expect(task.jayden_call_blocked and not task.jayden_call_connected, "Home button bypassed fourth-call blocking.", failures)
	task._undo_action()
	_expect(not task.jayden_call_blocked and task.jayden_waiting_decision and task.jayden_call_attempts == 4 and task.remaining_seconds == waiting_seconds, "Undo failed to restore fourth-call decision.", failures)
	# 第五次判定只触发一次；重生成不累加计数或时间。
	task._end_phone_session(false)
	task._set_location("rest_room", false)
	task._open_room_interaction("director")
	task.director_talk_count = 4
	stub.answer = {"ok": true, "data": {"replies": [{"speaker": "郑多温", "text": "请先把接送和练习安排说清楚。"}], "agreed": false}}
	task.interaction_input.text = "老师，能协调一下今晚的计划吗？"
	await task._send_interaction()
	var after_talk: float = task.remaining_seconds
	_expect(task.director_talk_count == 5 and task.clues_found.has("director_stall"), "Fifth director turn failed to check stall.", failures)
	await task._reroll_action()
	_expect(task.director_talk_count == 5 and task.remaining_seconds == after_talk, "Reroll double charged time or talk count.", failures)
	# 第五次已同意后不再反复检查或补发提示。
	task.clues_found.erase("director_stall")
	task.director_hint_checked = false
	stub.answer = {"ok": true, "data": {"agreed": true}}
	await task._maybe_fire_director_stall_hint()
	var checked_calls: int = stub.calls
	task.director_talk_count = 6
	stub.answer = {"ok": true, "data": {"agreed": false}}
	await task._maybe_fire_director_stall_hint()
	_expect(stub.calls == checked_calls and not task.clues_found.has("director_stall"), "Director hint was checked again after turn five.", failures)
	# 模板支持数值；旧总监标识迁移；结局保留全部段落和三人好感。
	var catalog = CATALOG_SCRIPT.new()
	_expect(catalog.render(CATALOG_SCRIPT.P3_JIANG_USER, {"press_count": 2}).contains("press_count：2"), "Numeric prompt placeholder failed.", failures)
	var ledger = HISTORY_SCRIPT.new()
	ledger.restore_state([{"speaker": "舞蹈总监", "text": "旧记录", "heard_by": ["舞蹈总监"], "channel": "room"}])
	_expect(ledger.render_for(["director"], {"director": "郑多温"}, false).contains("郑多温"), "Legacy director history was not migrated.", failures)
	var ending_data := {"ending": ["一", "二", "三", "四", "最后一段完整保留"], "favor": {"郑多温": {"change": 99, "comment": "完成协调"}, "李智妍": {"change": -99, "comment": "保持立场"}, "姜恩彩": {"change": 0, "comment": "礼貌沟通"}, "编舞师": {"change": 10, "comment": "不应出现"}}}
	var adapted: Dictionary = service._adapt_v306_ending(ending_data, service._fallback_ending({}, {}))
	_expect(not adapted.fallback_used and adapted.ending.size() == 5 and adapted.favor.size() == 3 and adapted.favor["郑多温"].change == 30 and adapted.favor["李智妍"].change == -30, "Ending lost paragraphs or failed three-person favor normalization.", failures)
	var gateway = GATEWAY_SCRIPT.new()
	var contract_fields: Array[String] = ["replies"]
	_expect(not gateway._has_contract({"replies": [], "identified": "false"}, contract_fields), "Malformed booleans/empty replies passed JSON contract.", failures)
	gateway.free()
	# 撤销额度按整局累计，快照恢复不能返还次数；第五次后继续点击无效。
	task.undo_actions_used = 4
	var before_limited_undo: float = task.remaining_seconds
	task._begin_action("move", "hallway")
	task._spend_seconds(20)
	task._undo_action()
	_expect(task.undo_actions_used == 5 and task.remaining_seconds == before_limited_undo, "Fifth global undo did not restore state or consume the final allowance.", failures)
	task._begin_action("move", "practice_room")
	task._spend_seconds(20)
	task._undo_action()
	_expect(task.undo_actions_used == 5 and task.remaining_seconds == before_limited_undo - 20, "Undo remained available after the five-use global limit.", failures)
	# 超时强制表单，错误结局保留表单且不能打完成旗标。
	task._spend_seconds(9999)
	task._enforce_deadline()
	_expect(task.deadline_forced and task.solution_overlay.visible and not task.solution_close_button.visible, "Deadline did not force an unclosable solution form.", failures)
	task.record_at_seven.select(1)
	stub.answer = {"ok": false, "error": "模拟失败"}
	await task._submit_solution()
	_expect(not task.ending_shown and task.solution_overlay.visible and not task.solution_submit_button.disabled, "Failed P6 completed the task or trapped the player.", failures)
	remove_child(task)
	task.free()

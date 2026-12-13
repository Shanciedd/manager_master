extends Node

const ARRANGE := preload("res://scenes/剧情/phase_02_task_02_arrange_rpg.tscn")

var failures: Array[String] = []


func _ready() -> void:
	Global.set_player_name("夏沐")
	var task := ARRANGE.instantiate()
	add_child(task)
	await get_tree().process_frame
	task._start_arrange_task()

	_test_director_nameplate(task)
	await _test_right_utility_column(task)
	_test_close_icon_inside_panel(task)
	await _test_compact_member_buttons(task)
	_test_ai_member_mapping(task)
	_test_member_display_boundaries(task)
	_test_ai_quotes(task)
	_test_reply_gate_and_narrator_name(task)
	_test_long_ai_reply_pagination(task)
	_test_history_window(task)
	await _test_ending_scroll_and_demo(task)
	task.queue_free()
	await get_tree().process_frame

	if failures.is_empty():
		print("Task02 arrange UI: all checks passed.")
		get_tree().quit(0)
		return
	for failure in failures:
		push_error(failure)
	get_tree().quit(1)


func _test_director_nameplate(task: Node) -> void:
	var actor := task.actor_nodes.get("director") as Node2D
	var found := false
	for child in actor.get_children():
		if child is Label and child.text == "舞蹈总监·郑多温":
			found = true
	_expect(found, "郑多温像素小人下方没有显示“舞蹈总监·郑多温”。")
	_expect(
		task._actor_display_name("director") == "舞蹈总监·郑多温",
		"交互选择区没有使用“舞蹈总监·郑多温”。"
	)


func _test_right_utility_column(task: Node) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var bar: VBoxContainer = task.utility_bar
	var clue: Button = task.clue_button
	_expect(is_equal_approx(bar.global_position.x, clue.global_position.x), "任务工具栏没有与线索入口左对齐。")
	_expect(is_equal_approx(bar.global_position.y, clue.global_position.y + clue.size.y + 6), "任务工具栏没有放在线索入口下方。")
	var expected_methods := ["_open_task_replay", "_open_dialogue_history", "_undo_action", "_reroll_action"]
	for index in range(4):
		var button := bar.get_child(index) as Button
		_expect(button.size == clue.size, "任务工具按钮尺寸与 GO / LOG 不一致。")
		_expect(button.has_node("功能章/功能代号"), "任务工具按钮缺少同风格功能章。")
		_expect(button.focus_mode == Control.FOCUS_ALL, "任务工具按钮的键盘焦点行为改变。")
		_expect(button.pressed.is_connected(Callable(task, expected_methods[index])), "任务工具按钮的点击行为改变。")
		if index > 0:
			var previous := bar.get_child(index - 1) as Button
			_expect(is_equal_approx(button.position.y, previous.position.y + previous.size.y + 6), "任务工具按钮没有按原顺序纵向排列。")
	_expect(task.undo_button.disabled and task.reroll_button.disabled, "无行动快照时撤销或重新生成变得可用。")
	_expect(task.undo_button.text == "撤销行动 0/5" and task.MAX_UNDO_ACTIONS == 5, "撤销次数或显示改变。")
	for overlay in [task.solution_overlay, task.clue_overlay, task.history_overlay]:
		var card := overlay.get_child(1) as Control
		_expect(card.position.x >= 0 and card.position.x + card.size.x <= bar.position.x - 14, "大面板与右侧工具栏重叠或超出屏幕。")


func _test_close_icon_inside_panel(task: Node) -> void:
	task._open_room_interaction(task.members[0])
	var close := task.close_interaction_button as TextureButton
	_expect(close != null and close.texture_normal.resource_path == "res://Asset/UI/聊天框/chacha.png", "关闭按钮没有使用 chacha.png。")
	var input_panel: Control = task.interaction_composer.get_node("输入面板")
	_expect(input_panel.get_global_rect().encloses(close.get_global_rect()), "关闭按钮超出输入框。")
	task._show_pending_player_message("核对一下安排。")
	var dialogue_panel: Control = task.interaction_dialogue.get_node("对话面板")
	_expect(dialogue_panel.get_global_rect().encloses(close.get_global_rect()), "关闭按钮没有放进对话框内部。")
	close.pressed.emit()
	_expect(not task.interaction_overlay.visible, "更换图片后结束谈话失效。")


func _test_compact_member_buttons(task: Node) -> void:
	task._open_room_interaction(task.members[0])
	await get_tree().process_frame
	await get_tree().process_frame
	_expect(task.interaction_target_button_map.size() == 3, "三人对话对象按钮数量改变。")
	for actor_id in task.members:
		var button: Button = task.interaction_target_button_map[actor_id]
		_expect(is_equal_approx(button.size.x, 140.0), "成员名字条没有缩短到 140。")
		_expect(button.text == task._actor_display_name(actor_id) and button.toggle_mode, "名字或多选交互改变。")
	var second_button: Button = task.interaction_target_button_map[task.members[1]]
	second_button.button_pressed = true
	second_button.pressed.emit()
	_expect(task.selected_room_targets.has(task.members[1]), "缩短名字条后无法选择成员。")
	task._close_interaction()


func _test_ai_member_mapping(task: Node) -> void:
	var service: Node = task.ai_service
	var p2_prompt: String = service.prompt_catalog.prompt("p2_user")
	_expect(
		not p2_prompt.contains("<草稿>")
		and not p2_prompt.contains("<自检>")
		and p2_prompt.contains("直接输出最终 JSON"),
		"P2 现场对话仍要求模型生成草稿或自检。"
	)
	var state := {
		"debut_members": ["A", "D", "E"],
		"focus_member_id": "E",
	}
	var resolved: String = service._resolve_member_slot_references(
		"A&R 已通知：C 21点录音，成员B留在练习室，C位测试不变。", state
	)
	_expect(
		resolved == "A&R 已通知：宋银雨 21点录音，达米留在练习室，C位测试不变。",
		"AI 正文中的成员功能位没有按本局名单映射，或误改了 A&R/C位。"
	)
	var director_result: Dictionary = service._sanitize_room_result(
		{
			"replies": [
				{
					"speaker": "郑多温",
					"text": "C 21点还有录音，但你到底要动哪一块？",
				}
			]
		},
		["director"],
		"协调安排",
		state
	)
	_expect(
		String(director_result.replies[0].dialogue).contains("宋银雨 21点还有录音")
		and not String(director_result.replies[0].dialogue).contains("C 21点"),
		"郑多温的 AI 台词仍会把录音成员显示成 C。"
	)
	var member_result: Dictionary = service._sanitize_room_result(
		{"replies": [{"speaker": "C", "text": "我会按原定时间准备录音。"}]},
		["E"],
		"确认安排",
		state
	)
	_expect(
		String(member_result.replies[0].speaker) == "宋银雨",
		"AI 把功能位 C 写进 speaker 时没有纠正为本局成员姓名。"
	)


func _test_member_display_boundaries(task: Node) -> void:
	var old_members: Array = task.members.duplicate()
	var old_focus: String = task.focus_member_id
	task.members.assign(["C", "D", "E"])
	task.focus_member_id = "E"
	var replies: Array = task._room_reply_items([{"speaker": "成员C", "dialogue": "C21点录音。", "narration": "D看向Ｃ。"}])
	_expect(replies[0].dialogue == "达米看向宋银雨。" and replies[1].speaker == "宋银雨", "对话显示边界漏掉了姓名映射。")
	task._append_transcript("room:C", "你", "C21点录音。", true, "")
	task._append_transcript("room:C", "C", "C21点录音。", false, "")
	var last: Dictionary = task.dialogue_history.back()
	_expect(last.speaker == "宋银雨" and last.dialogue == "宋银雨21点录音。", "新历史记录仍保存成员代号。")
	# 绕过写入入口模拟旧存档，显示时也必须修正。
	task.dialogue_history.append({"session": "room:C", "speaker": "郑多温", "dialogue": "Ｃ今晚录音，A/B留下。", "player": false})
	var rendered: String = task._dialogue_history_text()
	_expect(rendered.contains("宋银雨今晚录音，崔昰昀/达米留下。") and rendered.contains("你：C21点录音。"), "旧历史修正失败，或改写了玩家原话。")
	task.members.assign(old_members)
	task.focus_member_id = old_focus


func _test_ai_quotes(task: Node) -> void:
	task._open_room_interaction(task.members[0])
	var expected := "你突然提这个，是今天什么事让你想起他了，还是单纯累了想聊天。"
	task._show_pending_player_message("我说的是“明天”。")
	_expect(task.interaction_dialogue_body.text == "我说的是“明天”。", "去除 AI 引号时改写了玩家输入。")
	task._prepare_room_replies_for_continue([{"speaker": "韩叙言", "dialogue": "“" + expected + "”", "narration": ""}])
	task._continue_room_reply()
	_expect(task.interaction_dialogue_body.text == expected, "截图中的 AI 台词仍带引号，或显示层重新添加了引号。")
	task._append_transcript("call:li", "李智妍", "“请按「原计划」执行。”", false, "")
	var entry: Dictionary = task.dialogue_history.back()
	_expect(entry.dialogue == "请按原计划执行。", "AI 历史保存了引号。")
	var rendered: String = task._dialogue_history_text()
	_expect(rendered.contains("请按原计划执行。") and not rendered.contains("“请按"), "历史窗口重新添加了引号。")
	task._close_interaction()


func _test_reply_gate_and_narrator_name(task: Node) -> void:
	task._open_room_interaction("A")
	task._show_pending_player_message("我们先核对安排。")
	_expect(task.interaction_dialogue.visible, "发送后没有切换到 RPG 对话框。")
	_expect(task.interaction_dialogue_speaker.text == "你", "玩家台词的说话人没有显示为“你”。")
	_expect(task.interaction_dialogue_body.text == "我们先核对安排。", "对话框没有保留玩家原始输入。")
	_expect(not task.interaction_dialogue_body.text.contains("[i]"), "玩家说出口的台词仍被设为斜体。")
	_expect(task.interaction_thinking_hint.visible, "等待 AI 时没有显示左下角思考提示。")
	_expect(not task.interaction_continue_button.visible, "AI 返回前继续键提前出现。")

	task._prepare_room_replies_for_continue([
		{"speaker": "旁白", "dialogue": "玩家核对了手里的安排。", "narration": ""},
		{"speaker": "韩叙言", "dialogue": "好，我们从录音时间开始。", "narration": ""}
	])
	_expect(task.interaction_dialogue_body.text == "我们先核对安排。", "AI 返回后、点击继续前玩家台词被替换。")
	_expect(not task.interaction_thinking_hint.visible, "AI 返回后思考提示没有消失。")
	_expect(task.interaction_continue_button.visible, "AI 返回后没有出现粉色继续键。")
	_expect(task.interaction_continue_button.text == "继续 ▸", "AI 返回后的继续键文案不正确。")
	task._continue_room_reply()
	_expect(task.interaction_dialogue_body.text.contains("夏沐核对了手里的安排"), "旁白没有使用面试阶段自定义名字。")
	_expect(not task.interaction_dialogue_body.text.contains("玩家"), "旁白中仍显示“玩家”。")
	_expect(not task.interaction_dialogue_body.text.contains("[i]"), "普通旁白仍被设为斜体。")
	task._close_interaction()


func _test_long_ai_reply_pagination(task: Node) -> void:
	task._open_room_interaction("A")
	var long_reply := (
		"今晚的录音安排要先确认清楚，不能只改一个时间就算结束。"
		+ "练习、中心位测试、接送和录音棚的衔接都要有人负责，相关人员也必须收到同一份消息。"
		+ "你先把每一项的负责人和完成时间逐条告诉我，我确认没有遗漏之后，再决定是否调整原定计划。"
	)
	var pages: Array = task._room_reply_items(
		[{"speaker": "韩叙言", "dialogue": long_reply, "narration": ""}]
	)
	_expect(pages.size() >= 2, "过长的 AI 台词没有拆成多个对话框页面。")
	var rebuilt := ""
	for page in pages:
		rebuilt += String(page.get("dialogue", ""))
	_expect(rebuilt == long_reply, "AI 台词分页后发生了丢字或重复。")
	task.room_reply_queue = pages
	task.room_reply_index = 0
	task.room_player_prompt_visible = false
	task.room_reply_streaming = false
	task.interaction_composer.hide()
	task.interaction_dialogue.show()
	task._show_current_room_reply()
	_expect(task.interaction_continue_button.text == "下一页 ▸", "长台词第一页没有显示“下一页”。")
	var first_page_text: String = task.interaction_dialogue_body.text
	task._continue_room_reply()
	_expect(
		task.room_reply_index == 1
		and task.interaction_dialogue_body.text != first_page_text
		and task.interaction_dialogue_speaker.text == "【韩叙言】",
		"点击“下一页”后没有显示同一位角色的后续正文。"
	)
	task._close_interaction()


func _test_history_window(task: Node) -> void:
	task._append_transcript("room:A", "你", "先核对录音时间。", true, "")
	task._append_transcript("room:A", "旁白", "玩家翻开了日程。", false, "")
	task._append_transcript("call:li", "李智妍", "五点前给我答复。", false, "")
	var rendered: String = task._dialogue_history_text()
	_expect(rendered.contains("你：先核对录音时间。"), "历史窗口没有收录玩家台词。")
	_expect(rendered.contains("夏沐翻开了日程。"), "历史窗口中的旁白没有替换自定义名字。")
	_expect(rendered.find("先核对录音时间") < rendered.find("五点前给我答复"), "历史对话没有按发生顺序排列。")
	task._open_dialogue_history()
	_expect(task.history_overlay.visible, "对话历史窗口没有打开。")
	_expect(task.history_body.get_parent() is ScrollContainer, "对话历史正文没有放进滚动容器。")
	task._close_dialogue_history()


func _test_ending_scroll_and_demo(task: Node) -> void:
	task.members.assign(["C", "D", "E"])
	task.focus_member_id = "E"
	var consequences: Array[String] = []
	for index in range(12):
		consequences.append("第%d条关系变化：后续安排已经记录。" % (index + 1))
	consequences[0] = "郑多温：“C按时到，D留下。”"
	task._show_ending(
		{
			"title": "同一个人，两个房间",
			"ending": ["“你说，C 今晚七点准时去录音棚。”"],
			"consequences": consequences
		},
		{},
		{}
	)
	await get_tree().process_frame
	await get_tree().process_frame
	var card := task.ending_overlay.get_child(1) as Panel
	var result_body := card.get_node("后果") as RichTextLabel
	_expect((card.get_node("尾声") as RichTextLabel).text == "你说，宋银雨 今晚七点准时去录音棚。", "结局正文仍显示代号 C。")
	_expect(result_body.text.contains("宋银雨按时到，达米留下。"), "结算评语仍显示代号。")
	_expect(GameState.variables.phase_02_task_02_result.ending.ending[0].contains("宋银雨"), "结局存档没有保存映射后的正文。")
	_expect(result_body.scroll_active, "结算左下区域没有启用滚动。")
	_expect(result_body.get_v_scroll_bar().max_value > result_body.get_v_scroll_bar().page, "结算内容较长时没有产生可用滚动条。")
	_expect(task.ending_continue_button != null, "“重新处理”右侧没有继续键。")
	# 回归测试缩短独立片尾的可调参数，验证它播完后才进入 DEMO 结束语。
	var credits: ProductionCredits = task.production_credits
	credits.roll_duration = 0.01
	credits.post_roll_hold_duration = 0.0
	credits.blackout_in_duration = 0.01
	credits.blackout_hold_duration = 0.0
	credits.blackout_out_duration = 0.01
	credits.final_layout_hold_duration = 0.0
	credits.finish_fade_duration = 0.01
	credits.music_fade_out_duration = 0.01
	task._show_demo_ending()
	await get_tree().create_timer(0.75).timeout
	_expect(task.demo_ending_overlay.visible, "点击继续后没有进入 DEMO 结束画面。")
	_expect(not task.ending_overlay.visible, "DEMO 结束画面出现后任务结局仍未隐藏。")
	_expect(not credits.visible, "制作团队片尾播放完后没有隐藏。")
	_expect(task.demo_ending_content.visible, "制作团队片尾播放完后没有显示 DEMO 结束语。")
	var message := task.demo_ending_content.get_node("结束语") as Label
	_expect(message.text == "DEMO 到此结束，感谢游玩。", "DEMO 结束语不正确。")


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

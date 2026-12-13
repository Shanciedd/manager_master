extends "res://scripts/phase_02/phase_02_task_02.gd"

const SCRIPT_PATH := "res://scripts/phase_02/phase_02_task_02.gd"

var failures: Array[String] = []
var phone_page_finished := false


func _ready() -> void:
	_build_minimal_story_ui()
	_test_choice_reply_copy()
	last_phone_counterpart_text = "李智妍的上一句话。"
	_run_mixed_phone_page()
	var main_reply_seen := false
	var li_reply_seen := false
	var frame_budget := 360
	while not phone_page_finished and frame_budget > 0:
		frame_budget -= 1
		if story_is_typing:
			story_skip_typing = true
		elif story_is_waiting:
			if story_body == story_dialogue_body:
				main_reply_seen = true
				_expect(story_dialogue_box.visible, "主控台词没有显示在下方彩色对话框。")
				_expect(story_dialogue_speaker.text == "你", "主控对话框的说话人没有显示为“你”。")
				_expect(story_dialogue_body.text.contains("这是主控选项对应的完整台词"), "主控选项对应台词被跳过。")
				_expect(story_phone_body.visible, "主控说话时手机正文被隐藏。")
				_expect(story_phone_body.text.contains("李智妍的上一句话"), "主控说话时手机没有停留在李智妍上一句。")
				_expect(not story_reading_blur.visible, "主控说话时手机被阅读遮罩盖住。")
			elif story_body == story_phone_body:
				li_reply_seen = true
				_expect(not story_dialogue_box.visible, "切到李智妍下一句后，下方主控对话框没有消失。")
				_expect(story_phone_body.text.contains("这是李智妍的下一句话"), "继续后没有切到李智妍下一句。")
			story_choice_selected.emit(0)
		await get_tree().process_frame
	_expect(frame_budget > 0 and phone_page_finished, "通话回归用例超时。")
	_expect(main_reply_seen, "没有经过主控台词阶段。")
	_expect(li_reply_seen, "没有经过李智妍下一句阶段。")
	if failures.is_empty():
		print("Task02 phone dialogue: all checks passed.")
		get_tree().quit(0)
		return
	for failure in failures:
		push_error(failure)
	get_tree().quit(1)


func _run_mixed_phone_page() -> void:
	await _phone_page(
		"主控／李智妍",
		"[b]主控[/b]\n“这是主控选项对应的完整台词。”\n[b]李智妍[/b]\n“这是李智妍的下一句话。”"
	)
	phone_page_finished = true


func _test_choice_reply_copy() -> void:
	var source := FileAccess.get_file_as_string(SCRIPT_PATH)
	var li_copy := RegEx.new()
	li_copy.compile("\\[b\\]李智妍\\[/b\\]\\\\n(.*?)(?=\\\\n\\[b\\]|$)")
	for source_line in source.split("\n"):
		for match_item in li_copy.search_all(source_line):
			var speech := match_item.get_string(1)
			_expect(not speech.contains("“") and not speech.contains("”"), "李智妍的固定通话文案仍含双引号。")
	var task_scene := FileAccess.get_file_as_string("res://scenes/剧情/phase_02_task_02.tscn")
	var glossary_scene := FileAccess.get_file_as_string("res://scenes/剧情/phase_02_glossary_view.tscn")
	var pairs: Array[Array] = [
		["[\"“喂，是李专员吗？”\"]", "[b]主控[/b]\\n“喂，是李专员吗？”"],
		["可是 %s 原定的录音时间是今晚九点啊？", "“可是 %s 原定的录音时间是今晚九点啊？”"],
		["早点下班我倒是没意见，可我担心舞蹈总监那边对 %s 还有别的安排呢。", "“早点下班我倒是没意见，可我担心舞蹈总监那边对 %s 还有别的安排呢。”"],
		["不能说出去……难道这个调整没有经过上级部门审批同意吗？", "不能说出去……难道说，李专员刚刚提到的这个时间调整，并没有经过上级部门审批同意吗？"],
		["那你为什么还要……", "既然是不符合规定的流程，就不是李专员的责任范围了呀，何必还要去担这个风险呢？"],
		["有这么夸张吗？", "啊…… JAYDEN 老师应该不是那样的人吧……"],
		["那我自己去跟 JAYDEN 老师谈谈吧……", "哎，实在是为难李专员了。要不这样，你把 JAYDEN 老师的联系方式给我，我去直接跟他商量一下。"],
		["在非工作时间打电话给我，为了这种不符合流程的事情？", "哦，不能讲？你也知道这种事情讲出去不光彩啊？"],
		["哦莫，好害怕～", "哦莫哦莫，吓死我了——怎么有人敢这么吹牛的？"],
		["你这人怎么这么双标？", "我现在也处于休息时间啊！"],
		["呃……投诉理由是？", "得了吧，连姜组长你都不敢惹，还敢去闹到总监那一层去？"],
		["终于有点求人的态度了？", "你早这么说不就完了？说吧，有什么不敢拒绝的？"],
		["关我什么事？", "少拿这种说教的语气跟我说话，你说的那些跟我有什么关系？"],
		["我先去找 JAYDEN 谈谈。", "不着急。你把 JAYDEN 的电话给我，我去找他谈谈。"],
	]
	for pair in pairs:
		var choice := String(pair[0])
		var reply := String(pair[1])
		var choice_position := source.find(choice)
		var reply_position := source.find(reply, choice_position + choice.length())
		_expect(choice_position >= 0, "缺少玩家选项：%s" % choice)
		_expect(reply_position > choice_position, "玩家选项后缺少对应主控台词：%s" % choice)
	_expect(not source.contains("[\"听李智妍解释\"]"), "仍保留了打断选项到回复节奏的“听李智妍解释”。")
	_expect(not source.contains("[\"等她开口\"]"), "仍保留了打断旁白到李智妍台词的“等她开口”。")
	_expect(source.contains("[b]主控[/b]\\n“嗯，知道了。”"), "通话收束缺少主控最后一句“嗯，知道了”。")
	_expect(BREAK_TIME_STATUS_NARRATION.length() <= 58, "休息状态旁白过长，会把句尾挤成孤行。")
	for scene_source in [task_scene, glossary_scene]:
		_expect(scene_source.contains("Mimeow 娱乐于四年前推出的十一人男子音乐组合"), "ELEVEN 词条缺少公司名。")
		_expect(scene_source.contains("要求 A&R 和录音导演录制几十次"), "职场文化补充词条没有使用给定的“录音导演”文案。")


func _build_minimal_story_ui() -> void:
	intro_overlay = Control.new()
	add_child(intro_overlay)
	story_phone_art = Control.new()
	intro_overlay.add_child(story_phone_art)
	story_location_panel = Control.new()
	intro_overlay.add_child(story_location_panel)
	story_location_label = Label.new()
	story_location_panel.add_child(story_location_label)
	story_clock_label = Label.new()
	story_location_panel.add_child(story_clock_label)
	story_background = TextureRect.new()
	intro_overlay.add_child(story_background)
	story_scene_tint = ColorRect.new()
	intro_overlay.add_child(story_scene_tint)
	story_phone_blur = ColorRect.new()
	intro_overlay.add_child(story_phone_blur)
	story_reading_blur = ColorRect.new()
	intro_overlay.add_child(story_reading_blur)
	story_schedule_overlay = Control.new()
	intro_overlay.add_child(story_schedule_overlay)
	story_narration_box = TextureRect.new()
	intro_overlay.add_child(story_narration_box)
	story_narration_body = RichTextLabel.new()
	story_narration_body.bbcode_enabled = true
	story_narration_box.add_child(story_narration_body)
	story_dialogue_box = TextureRect.new()
	intro_overlay.add_child(story_dialogue_box)
	story_dialogue_speaker = Label.new()
	story_dialogue_box.add_child(story_dialogue_speaker)
	story_dialogue_body = RichTextLabel.new()
	story_dialogue_body.bbcode_enabled = true
	story_dialogue_box.add_child(story_dialogue_body)
	story_title = Label.new()
	intro_overlay.add_child(story_title)
	story_choice_overlay = Control.new()
	intro_overlay.add_child(story_choice_overlay)
	story_input_overlay = Control.new()
	intro_overlay.add_child(story_input_overlay)
	story_continue_hint = Label.new()
	intro_overlay.add_child(story_continue_hint)
	story_continue_button = Button.new()
	intro_overlay.add_child(story_continue_button)
	story_phone_avatar_panel = Panel.new()
	story_phone_art.add_child(story_phone_avatar_panel)
	story_phone_avatar = TextureRect.new()
	story_phone_avatar_panel.add_child(story_phone_avatar)
	story_phone_name = Label.new()
	story_phone_art.add_child(story_phone_name)
	story_phone_status = Label.new()
	story_phone_art.add_child(story_phone_status)
	story_phone_call_icon = Label.new()
	story_phone_art.add_child(story_phone_call_icon)
	story_phone_privacy = RichTextLabel.new()
	story_phone_art.add_child(story_phone_privacy)
	story_phone_incoming_hint = Label.new()
	story_phone_art.add_child(story_phone_incoming_hint)
	story_phone_reject = TextureRect.new()
	story_phone_art.add_child(story_phone_reject)
	story_phone_reject_thought = Control.new()
	story_phone_art.add_child(story_phone_reject_thought)
	story_phone_reject_button = Button.new()
	story_phone_art.add_child(story_phone_reject_button)
	story_phone_accept = TextureRect.new()
	story_phone_art.add_child(story_phone_accept)
	story_phone_accept_thought = Control.new()
	story_phone_art.add_child(story_phone_accept_thought)
	story_phone_accept_button = Button.new()
	story_phone_art.add_child(story_phone_accept_button)
	story_phone_hangup = TextureRect.new()
	story_phone_art.add_child(story_phone_hangup)
	story_phone_body = RichTextLabel.new()
	story_phone_body.bbcode_enabled = true
	story_phone_art.add_child(story_phone_body)
	story_phone_choices = VBoxContainer.new()
	story_phone_art.add_child(story_phone_choices)
	story_phone_continue_hint = Label.new()
	story_phone_art.add_child(story_phone_continue_hint)
	story_body = story_narration_body


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

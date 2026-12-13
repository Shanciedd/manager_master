extends Node

const ARRANGE := preload("res://scenes/剧情/phase_02_task_02_arrange_rpg.tscn")


func _ready() -> void:
	var task := ARRANGE.instantiate()
	add_child(task)
	await get_tree().process_frame
	task._start_arrange_task()
	await capture("world")
	task._open_room_interaction(task.members[0])
	await capture("member_selector")
	task._close_interaction()
	task._open_task_replay()
	await capture("replay")
	task.replay_overlay.hide()
	task._set_location("rest_room", false)
	task._open_room_interaction("director")
	task._show_pending_player_message("郑总监，我们先核对一下今晚的录音安排。")
	await capture("player_waiting")
	var focus_name := Global.get_character_name(task.focus_member_id)
	var long_reply := (
		"%s 的录音，怎么突然要提前呀？这个点一动，排练表全得跟着调的嘛。" % focus_name
		+ "练习、中心位测试、接送和录音棚的衔接都要有人负责，相关人员也必须收到同一份消息。"
		+ "你先把每一项的负责人和完成时间逐条告诉我，我确认没有遗漏以后，再决定是否调整原定计划。"
	)
	task._prepare_room_replies_for_continue([{"speaker": "郑多温", "narration": "郑多温皱了皱眉，看向你。", "dialogue": "“" + long_reply + "”"}])
	await capture("player_ready")
	task._continue_room_reply()
	await capture("narration")
	task._continue_room_reply()
	await capture("speech")
	task._continue_room_reply()
	await capture("speech_page_2")
	task._close_interaction()
	task._append_transcript("room:director", "你", "郑总监，我们先核对一下今晚的录音安排。", true, "")
	task._append_transcript("room:director", "旁白", "玩家翻开了日程表。", false, "")
	task._append_transcript("room:director", "郑多温", "先把临时变更的依据说清楚。", false, "")
	task._open_dialogue_history()
	await capture("history")
	task._close_dialogue_history()
	task._open_solution_form(false)
	await capture("solution")
	task.solution_overlay.hide()
	var paragraphs: Array[String] = []
	for i in range(6):
		paragraphs.append("第%d段：" % (i + 1) + "你重新核对了今晚的安排，把已经确认的时间告诉李智妍。电话那头安静了一会儿，传来她翻动纸页的声音。郑多温仍在休息室等你的答复，三名成员在练习室按原定内容练习。".repeat(2))
	var consequences := [
		"郑多温 +10：你接住了她的抱怨，也承担了接送工作。",
		"李智妍 -5：你要求她明确答复。",
		"姜恩彩 +0：你保持了礼貌。",
		"韩叙言 +3：录音准备时间得到确认。",
		"林夏雨 +2：排练内容有了清楚交代。",
		"崔昰昀 +2：等待方式已经同步。",
		"团队信任 +4：临时变更留下了书面记录。",
	]
	task._show_ending({"title": "同一个人，两个房间", "ending": paragraphs, "consequences": consequences}, {}, {})
	await capture("ending")
	task._show_demo_ending()
	await get_tree().create_timer(0.75).timeout
	await capture("demo_end")
	print("Task02 visual smoke: rendered twelve screens.")
	get_tree().quit()


func capture(label: String) -> void:
	await get_tree().create_timer(0.7).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/task02_%s.png" % label)

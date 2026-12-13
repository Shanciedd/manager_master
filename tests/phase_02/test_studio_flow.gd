extends Node

const CASE := preload("res://scripts/phase_02/studio_case.gd")
const LINEUP := preload("res://scripts/ui/debut_lineup.gd")
const TASK := preload("res://scenes/剧情/phase_02_task_01.tscn")
const SHIFT := preload("res://scenes/剧情/phase_02_task_02_arrange_rpg.tscn")
const MENU := preload("res://scenes/UI/check_in_v_2.tscn")
var failures: Array[String] = []

func check(ok: bool, msg: String) -> void:
	if not ok:
		failures.append(msg)
		push_error(msg)

func _ready() -> void:
	var names := {}
	var cases := 0
	for a in 3:
		for i in 4:
			for j in range(i+1,4):
				for policy in 3:
					for asked in [false,true]:
						var route := CASE.resolve(a,[i,j],policy,asked)
						cases += 1
						names[route.title] = true
						check(route.minutes > 0 and route.minutes <= 77,"time outside window")
						check(not route.bonus or (a == 1 and policy != 2),"unearned bonus")
	check(names.size() == 5,"branch collapse")
	var menu = MENU.instantiate()
	add_child(menu)
	menu._open_session()
	var demo = menu.audition
	demo._listen(0)
	demo._answer(1)
	demo._select(0)
	demo._prepare()
	check(demo.step == 1,"incomplete evidence")
	demo._select(1)
	demo._prepare()
	demo._decide(0)
	check(demo.report.bonus,"missing rehearsal bonus")
	demo._restart()
	check(demo.answer == -1 and demo.evidence.is_empty() and demo.report.is_empty(),"replay state")
	demo._back()
	check(menu.audition == null and menu.controls.visible,"menu not restored")
	menu.queue_free()
	await get_tree().process_frame
	var roster = LINEUP.new()
	add_child(roster)
	for i in [2,3,4,0]:
		roster._toggle(i)
	check(roster.selected == ["C","D","E"],"lineup overfilled")
	Global.debut_member_ids = roster.selected.duplicate()
	roster.queue_free()
	var task = TASK.instantiate()
	add_child(task)
	task.story_queue.clear()
	task.choices = {"ask_version":"ask","first_move":"team"}
	task._run_studio_case()
	var session = task.get_child(-1)
	session._answer(1)
	session._select(2)
	session._select(3)
	session._prepare()
	session._decide(1)
	session._finish()
	check(not task.in_studio and task.studio_report.bonus and task._aftermath().size() >= 2,"story handoff")
	GameState.variables.phase_02_task_01_result = {"studio":task.studio_report.duplicate(true)}
	task.queue_free()
	await get_tree().process_frame
	var profile := Global.capture_player_profile()
	Global.reset_career()
	Global.restore_player_profile(profile)
	check(Global.get_debut_member_ids() == ["C","D","E"],"profile lost team")
	var shift = SHIFT.instantiate()
	add_child(shift)
	await get_tree().process_frame
	shift._start_arrange_task()
	check(shift.undo_limit == 6,"missing undo")
	if shift.ai_service.local_mode():
		var service = shift.ai_service
		var state: Dictionary = shift._task_state_for_ai()
		var bad: Dictionary = await service.request_interaction("room",["director"],"请问排期？",state)
		check(bad.get("fallback_used",false),"cross-room leak")
		var info: Dictionary = await service.request_free_action("查今晚录音棚排期",state,"",["studio_schedule"])
		check(info.clue_ids == ["studio_schedule"],"missing studio evidence")
		var private_call: Dictionary = await service.request_interaction("call",["jayden"],"你是谁？",state)
		check(private_call.get("fallback_used",false),"private contact leak")
		shift._open_room_interaction("C")
		shift.interaction_input.text = "确认录音时间"
		await shift._send_interaction()
		check(shift.facts.has("focus_ready") and shift.remaining_seconds < 1800,"room action")
		shift._undo_action()
		check(not shift.facts.has("focus_ready") and shift.undo_actions_used == 1,"undo")
		shift._close_interaction()
		shift._discover_clue("studio_schedule",false)
		shift._add_fact("written_trace")
		shift._open_solution_form(false)
		shift.record_at_seven.select(2)
		await shift._submit_solution()
		check(shift.ending_shown and GameState.variables.phase_02_task_02_result.ending.title == "有据可查","offline ending")
	shift.queue_free()
	await get_tree().process_frame
	print("Studio Flow: %d combinations / %d outcomes / %d failures" % [cases,names.size(),failures.size()])
	get_tree().quit(0 if failures.is_empty() else 1)

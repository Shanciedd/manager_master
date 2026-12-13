extends Node
# task_manager.gd (自动加载)

var all_tasks: Dictionary = {}           # 所有可接任务，key=task_id
var active_tasks: Dictionary = {}        # 当前被分配的任务 
var npc_active_taks: Dictionary = {}	#分配给npc的人物	key = npc_id，值是task_id
var completed_tasks: Dictionary = {}          # 已完成任务，key = npc_id_task_id
var all_available_tasks: Dictionary = {}
#任务限时完成 key = task_id,value = 剩余时间
var active_task_timers: Dictionary = {}
#不是由npc分配的任务
var player_tasks: Dictionary = {}
#完成任务计分,key为角色ID,value为任务分数
var scores: Dictionary = {}

func _ready():
	load_all_tasks()
	#assign_tasks_to_npcs()

# 从资源文件加载所有任务
func load_all_tasks():
	var task1 = load("res://data_resource/tasks/task_get_coffee.tres")
	all_tasks[task1.task_id] = task1
	var task2 = load("res://data_resource/tasks/task_print.tres")
	all_tasks[task2.task_id] = task2
	var task3 = load("res://data_resource/tasks/gift.tres")
	all_tasks[task3.task_id] = task3
	
	for task in all_tasks.values():
		if task.is_assign:
			all_available_tasks[task.task_id] = task
		else:
			player_tasks[task.task_id] = task

func _process(delta: float) -> void:
	for key in active_task_timers.keys():
		active_task_timers[key] -= delta
		if active_task_timers[key] <= 0:
			_time_out_task(key)
			
func _time_out_task(key: String):
	active_tasks.erase(key)
	active_task_timers.erase(key)
	SignalBus.quest_timeout.emit(key)
# 玩家和 NPC 交互时
#func _on_npc_interacted(npc: Fellow, task_id: String):
	#if task_id in completed_tasks:
		## 已完成了，说感谢话
		#SignalBus.bubble_show.emit("已经帮过我了，谢谢！", npc)
		#return
	#
	#if task_id in active_tasks:
		## 已经接了，检查是否可完成
		##check_task_complete(task_id, npc)
		#return
	#
	## 第一次交互：询问是否接任务
	#var task = all_tasks[task_id]
	#SignalBus.task_offer.emit(task, npc)
	# 玩家选"接"后，调用 accept_task(task_id)
func _get_task_key(npc_id: String, task_id: String) -> String:
	return npc_id + "_" + task_id

func accept_task(task_id: String, npc_id: String) -> bool:
	var task := all_tasks.get(task_id) as TaskData
	if task == null:
		return false
	var key := _get_task_key(npc_id, task_id)
	active_tasks[key] = task
	# A task may be issued to the same colleague again later in the round. The
	# completion flag describes the previous issue and must not block the new one.
	completed_tasks.erase(key)
	if task.time_limit > 0:
		active_task_timers[key] = task.time_limit
	else:
		active_task_timers.erase(key)
	return true


func has_active_task(task_id: String, npc_id: String) -> bool:
	return active_tasks.has(_get_task_key(npc_id, task_id))


func can_complete_task(task_id: String, npc_id: String) -> bool:
	var task := all_tasks.get(task_id) as TaskData
	if task == null:
		return false
	var key := _get_task_key(npc_id, task_id)
	if active_tasks.has(key):
		if task.time_limit <= 0.0:
			return true
		return (
			active_task_timers.has(key)
			and float(active_task_timers[key]) > 0.0
		)
	# Keep untimed, player-initiated tasks compatible with the original office.
	return player_tasks.has(task_id) and not is_completed_task(npc_id, task_id)

#func close_task(task_id:String):
	#active_tasks.erase(task_id)

#func check_task_complete(task_id: String, npc: Fellow):
	## 这里根据任务类型判断
	## 简单例子：玩家背包里有"水桶"道具
	#if PlayerInventory.has_item("water_bucket"):
		#complete_task(task_id, npc)
#
func completed_task(task_id: String, npc: Fellow) -> bool:
	if npc == null:
		return false
	var npc_id := String(npc._npc_id)
	if not can_complete_task(task_id, npc_id):
		return false
	var task := all_tasks.get(task_id) as TaskData
	if scores.has(npc_id):
		scores[npc_id] += task.reward_gold
	else:
		scores[npc_id] = task.reward_gold

	var key := _get_task_key(npc_id, task_id)
	active_tasks.erase(key)
	active_task_timers.erase(key)
	completed_tasks[key] = true
	
	if all_available_tasks.has(task_id):
		npc.current_task_ids.erase(task_id)  # 任务完成，NPC 不再有任务
	SignalBus.task_completed.emit(task,npc)
	SignalBus.update_office_main_ui.emit(task)
	return true
	#SignalBus.bubble_show.emit(task.dialogue_complete, npc)

func is_completed_task(npc_id, task_id):
	return bool(completed_tasks.get(_get_task_key(String(npc_id), String(task_id)), false))

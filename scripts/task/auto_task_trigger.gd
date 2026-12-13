extends Node

# 存储所有任务的冷却计时器
var task_cooldowns: Dictionary = {}

func _ready():
	# 1. 初始化所有自动任务的冷却
	for task in TaskManager.all_available_tasks.values():
		if task.is_assign:
			task_cooldowns[task.task_id] = task.initial_cooldown
			print("任务 [%s] 初始化冷却: %.1f 秒" % [task.task_id, task.initial_cooldown])

func _process(delta):
	# 2. 每帧检查，递减冷却时间和限制时间
	for task_id in task_cooldowns.keys():
		task_cooldowns[task_id] -= delta
		# 冷却完毕，尝试触发
		if task_cooldowns[task_id] <= 0:
			_trigger_auto_task(task_id)
	

func _trigger_auto_task(task_id: String):
	var task = TaskManager.all_available_tasks[task_id]
	
	# 找到目标 NPC
	var npc = _find_npc_by_trigger_id()
	if npc == null:
		return
	for element in npc.current_task_ids:
		if element == task_id:
			return# NPC 已经有相同的任务了，跳过
	#if task_id in npc.completed_task_ids:
		#return  # 任务已经完成过了，跳过
	
	# 3. 把任务挂到 NPC 身上
	npc.current_task_ids.append(task_id)
	TaskManager.accept_task(task_id,npc._npc_id)
	SignalBus.task_icon_show.emit(task_id ,npc)

	#SignalBus.bubble_show.emit(task.dialogue_accept, npc)
	# 4. 重置任务冷却
	task_cooldowns[task_id] = task.cooldown
	

func _find_npc_by_trigger_id() -> Fellow:
	var npcs = get_tree().get_nodes_in_group("npc")
	var npc = npcs.pick_random()
	if npc != null:
		return npc
	else:
		return null
	#for npc in npcs:
		#print(npc.npc_data.npc_id)
		#print(trigger_npc_id)
		#if npc.npc_data and npc.npc_data.npc_id == trigger_npc_id:	
			#return npc
	#return null

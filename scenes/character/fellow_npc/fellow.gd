class_name Fellow
extends StaticBody2D

@export var bubble_scene: PackedScene
@export var npc_data: NpcData  #加载的数据
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var bubble_heart
var current_task_ids: Array[String] = []
var _npc_id
var player_in_range:bool = false	#判断玩家是否在范围内

#这里设计的只有三个任务，所以把图片直接拖进节点更方便
#但是为了可扩展性所以这里还是保留用字典来预加载资源
#可扩展可能方向：当任务大于三个，但是为了显示美观和合理性就限制一个npc最多只能同时存在发三个任务
var textures: Dictionary = {}
var sprite2Ds: Dictionary = {}
var progress_bars: Dictionary = {}
var requested_gift_id := ""
var gift_request_icon: Sprite2D

func _ready():
	textures = {
		"get_coffee": preload("res://Asset/officeScene/coffee_two.png"),
		"get_print": preload("res://Asset/officeScene/file.png"),
	}
	sprite2Ds = {
		"get_coffee": $Task1Icon,
		"get_print": $Task2Icon,
	}
	bubble_heart = preload("res://Asset/officeScene/bubble_heat.png")
	for value in sprite2Ds.values():
		value.modulate.a = 0.0
	
	_npc_id = npc_data.npc_id
	
	add_to_group("npc")
	apply_data()
	
	SignalBus.quest_timeout.connect(_on_task_timeout)
	SignalBus.task_icon_show.connect(_on_show_task_icon)
	SignalBus.task_completed.connect(_on_task_completed)

#计时显示
func _process(_delta):
	creat_progress_bar()
	
	if progress_bars.size() <= 0:
		return
	update_task_timers()

func creat_progress_bar():
	if progress_bars.size() >= current_task_ids.size():
		return
	for task_id in current_task_ids:
		if progress_bars.has(task_id):
			continue
		var key = _npc_id + "_" + task_id
		if TaskManager.active_task_timers.has(key):
			var task = TaskManager.all_available_tasks[task_id]
			var total = task.time_limit
			if total <= 0:
				continue
			var progress_bar = TextureProgressBar.new()
			progress_bar.name = "task_progress_bar"
			progress_bar.texture_progress = Global.office_sprite["task_progress"]
			progress_bar.fill_mode = TextureProgressBar.FILL_CLOCKWISE
			progress_bar.position = Vector2(4,5)
			progress_bar.scale = Vector2(0.4,0.4)
			var bar_parent = sprite2Ds[task_id]
			bar_parent.add_child(progress_bar)
			progress_bars[task_id] = progress_bar


func update_task_timers():
	for task_id in current_task_ids:
		if not progress_bars.has(task_id):
			continue
		var key = _npc_id + "_" + task_id
		if TaskManager.active_task_timers.has(key):
			var task = TaskManager.all_available_tasks[task_id]
			var remaining = TaskManager.active_task_timers[key]
			var total = task.time_limit
			if total <= 0:
				continue		
			progress_bars[task_id].max_value = total
			progress_bars[task_id].value = remaining
			progress_bars[task_id].modulate = Color.RED if remaining < 10 else Color.WHITE
			if remaining <= 0:
				progress_bars.erase(task_id)

func _on_task_timeout(key:String):
	var parts = key.split("_")
	if parts.size() < 4:
		return
	var npc_id = parts[0]+ "_" + parts[1]
	var task_id = parts[2] + "_" + parts[3]
	if npc_id != _npc_id:
		return
	if task_id == "get_gift":
		if gift_request_icon != null:
			gift_request_icon.hide()
		requested_gift_id = ""
	elif sprite2Ds.has(task_id):
		sprite2Ds[task_id].hide()
	
func _on_task_completed(task,npc):
	if npc == null or npc.npc_data.npc_id != _npc_id:
		return
	if sprite2Ds.has(task.task_id):
		sprite2Ds[task.task_id].hide()
	if task.task_id == "get_gift" and gift_request_icon != null:
		gift_request_icon.hide()
		requested_gift_id = ""

func _on_show_task_icon(task_id, npc):
	if npc.npc_data.npc_id != _npc_id:
		return
	
	#计算总宽度
	var total_width = 0
	for i in current_task_ids.size():
		var spriteNode = sprite2Ds[current_task_ids[current_task_ids.size()-(i+1)]]
		var sprite = textures[current_task_ids[current_task_ids.size()-(i+1)]]
		total_width += sprite.get_size().x * spriteNode.scale.x + 2
	total_width -= 2  # 最后一个后面没间距

	# 从负半宽开始排，实现居中
	var offset_x = -total_width / 2
	for i in current_task_ids.size():
		var spriteNode = sprite2Ds[current_task_ids[current_task_ids.size()-(i+1)]]
		var sprite = textures[current_task_ids[current_task_ids.size()-(i+1)]]
		spriteNode.position.x = offset_x
		offset_x += sprite.get_size().x * spriteNode.scale.x + 20

	var task_icon := sprite2Ds[task_id] as Sprite2D
	task_icon.texture = textures[task_id]
	# Completed and timed-out requests hide their icon. A later assignment must
	# explicitly show it again; changing alpha alone does not undo hide().
	task_icon.show()
	task_icon.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(task_icon, "modulate:a", 1.0, 0.3)  # 淡入

func apply_data():
	if npc_data == null:
		return
	if npc_data.sprite_frames:
		anim.sprite_frames = npc_data.sprite_frames
		#anim.play("work")

func _input_event(_viewport,event,_shape_index):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if InventoryManager.held_item_id != "":
			if player_in_range:
				_try_deliver()

func _try_deliver() -> bool:
	var held = InventoryManager.held_item_id
	
	if not TaskManager.player_tasks.is_empty():
		#尝试交付主动任务
		for task_id in TaskManager.player_tasks.keys():
			if TaskManager.is_completed_task(_npc_id,task_id) == true:
				continue
			var player_task = TaskManager.player_tasks[task_id]
			for j in player_task.require_item_ids.size():
				if held == player_task.require_item_ids[j]:
					if (
						task_id == "get_gift"
						and not requested_gift_id.is_empty()
						and held != requested_gift_id
					):
						return false
					if not TaskManager.can_complete_task(task_id, String(_npc_id)):
						return false
					InventoryManager.consume_held_item()
					var bubble_heart = bubble_scene.instantiate()
					add_child(bubble_heart)
					bubble_heart.set_sprite(Global.bubble_sprite["heart01"])
					return TaskManager.completed_task(task_id,self)
	
	#尝试交付npc分配的任务	
	if current_task_ids.size() == 0:
		return false
	for i in current_task_ids.size():
		#防止数组越界
		if(i >= current_task_ids.size()):
			return false
		var task_id := current_task_ids[i]
		var task = TaskManager.all_available_tasks[task_id]
		if held == task.require_item_id:
			if not TaskManager.can_complete_task(task_id, String(_npc_id)):
				return false
			InventoryManager.consume_held_item()
			return TaskManager.completed_task(task_id,self)
	return false


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "PlayerControl":
		player_in_range = true


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.name == "PlayerControl":
		player_in_range = false

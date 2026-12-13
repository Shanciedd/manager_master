extends Node2D

@export var fellows:Array[Fellow] = []
#@export var gift_scene:PackedScene
@export var end_scene:PackedScene

var tasks = ["coffee", "print", "gift"]
var score_int: int = 0
var office_end
var time_left = 60.0

@onready var held_item_sprite = $HeldItemSprite
@onready var score = $Score
@onready var exit_button = $ExitButton

func _ready():
	SignalBus.update_office_main_ui.connect(_on_update_score)
	SignalBus.held_item_changed.connect(_on_held_item_changed)
	held_item_sprite.hide()

func _process(delta: float) -> void:
	if held_item_sprite.visible:
		held_item_sprite.global_position = get_global_mouse_position()
		
	if score_int >= 20 :
		score_int = 0
		if time_left > 0:
			game_over(false)	
		elif time_left <= 0:
			game_over(true)
		score.hide()	
		exit_button.show()
			


func _on_update_score(task):
	score_int += task.reward_gold
	score.text = str(score_int)

func _on_held_item_changed(item_id:String):
	if item_id == "":
		held_item_sprite.hide()
	else:
		held_item_sprite.texture = InventoryManager.get_item_icon(item_id)
		held_item_sprite.show()

func _input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if InventoryManager.held_item_id != "":
			if not _is_mouse_on_npc():
				InventoryManager.put_down_item()

func _is_mouse_on_npc() -> bool:
	var space_state = get_world_2d().direct_space_state
	var params = PhysicsPointQueryParameters2D.new()
	params.position = get_global_mouse_position()
	
	var results = space_state.intersect_point(params)
	for result in results:
		if result.collider.is_in_group("npc"):
			return true
	return false


func _on_exit_button_pressed() -> void:
	if office_end != null:
		print(office_end.visible)
		office_end.visible = not office_end.visible

func game_over(time_down:bool):
	office_end = end_scene.instantiate()
	office_end.get_fellow(fellows,time_down)
	add_child(office_end)
	
	get_tree().paused = true  # 暂停整个游戏

func _on_timer_timeout() -> void:
	time_left -= 1
	var minutes = time_left / 60
	var sceonds = int(time_left) % 60
	$Timer/Label.text = "%02d:%02d" % [minutes,sceonds]
	if time_left <= 0:
		game_over(true)
	

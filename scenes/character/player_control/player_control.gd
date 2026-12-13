extends CharacterBody2D

signal move

@export var speed = 100
@export var inventory_hotbar_enabled := false
@onready var taskHotbar: Control = $CanvasLayer/Hotbar


func _ready():
	add_to_group("player")
	taskHotbar.visible = false
	if inventory_hotbar_enabled:
		taskHotbar.creat_slot(3)
	set_process(inventory_hotbar_enabled)

func _process(_delta):
	if taskHotbar.visible:
		var screen_pos = get_viewport().get_canvas_transform() * ($HeadPoint.global_position + Vector2(-50,0))
		# 取整防止抖动
		taskHotbar.position = screen_pos.floor()

func _physics_process(delta: float):
		var direction = Vector2.ZERO
		direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		move.emit(direction)		
		velocity = direction * speed
		move_and_slide()

func _input(event: InputEvent) -> void:
	if not inventory_hotbar_enabled:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_T:
		var focused_control := get_viewport().gui_get_focus_owner()
		if focused_control is TextEdit or focused_control is LineEdit:
			return
		taskHotbar.visible = not taskHotbar.visible
			

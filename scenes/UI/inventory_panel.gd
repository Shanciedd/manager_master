extends Control

@onready var player = %Player
@export var inventory_slot_scene: PackedScene
var player_active = true
var slot_parent

func _ready() -> void:
	slot_parent = $Panel/ScrollContainer/GridContainer
	SignalBus.inventory_changed.connect(refresh_ui)
	create_slot(35)

func  _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_B:
			player_active = not player_active
			%Player.set_process_input(player_active)
			%Player.set_physics_process(player_active)
			visible = not visible

func create_slot(number):
	for i in number:
		var inventory_slot = inventory_slot_scene.instantiate()
		slot_parent.add_child(inventory_slot)

func refresh_ui():
	var item_ids= InventoryManager.items.keys()
	#确保格子数量够
	while slot_parent.get_child_count() < item_ids.size():
		create_slot(item_ids.size() - slot_parent.get_child_count())
	
	var slots = slot_parent.get_children()
	
	for i in slots.size():
		if i < item_ids.size():
			slots[i].set_item(item_ids[i])
		else:
			slots[i].set_item("")

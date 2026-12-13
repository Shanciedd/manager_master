extends Control

@export var slot_scene:PackedScene

func _ready() -> void:
	SignalBus.inventory_changed.connect(refresh)
	
func refresh():
	var item_ids = InventoryManager.items.keys()
	var slots = $SlotParent.get_children()

	for i in slots.size():
		if i < item_ids.size():
			slots[i].set_item(item_ids[i])
		else:
			slots[i].set_item("")

func creat_slot(number):
	var slot;
	for i in number:
		slot = slot_scene.instantiate()
		$SlotParent.add_child(slot)
	

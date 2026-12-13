extends PanelContainer


var item_id:String = ""
@onready var image = $Image
@onready var lable_number = $Number

func _ready():
	$High.modulate.a = 0

func set_item(id:String):
	item_id = id
	refresh()

func refresh():
	var count = InventoryManager.get_item_count(item_id)
	if count <= 0:
		image.texture = null
		lable_number.text = ""
		item_id = ""
		return
	image.texture = InventoryManager.get_item_icon(item_id)
	lable_number.text = str(count)

func _on_mouse_entered() -> void:
	$High.modulate.a = 0.3

func _on_mouse_exited() -> void:
	$High.modulate.a = 0

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if item_id != "":
			InventoryManager.pick_up_item(item_id)

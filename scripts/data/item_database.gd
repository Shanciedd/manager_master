class_name ItemDatabase
extends Resource

@export var items:Array[ItemData] = []

func get_item_by_id(item_id:String) -> ItemData:
	for item in items:
		if item.item_id == item_id:
			return item
	return null

func has_item(item_id:String) -> bool:
	return get_item_by_id(item_id) != null

extends Node

var items: Dictionary = {}		#背包数据
var database: ItemDatabase		#物品数据总表
var held_item_id: String = ""
var item_is_assign_require:bool = false

func _ready() -> void:
	database = load("res://data_resource/stuff/item_database.tres")

#获取物品图标
func get_item_icon(item_id:String) -> Texture2D:
	var item_data= database.get_item_by_id(item_id)
	if item_data:
		return item_data.icon
	return null

#添加物品
func add_item(item_id:String, amount: int = 1) -> bool:
	if not database.has_item(item_id):
		return false
	if items.has(item_id):
		#items[item_id] += amount
		#现在的背包只要求能存储一个，所以先这样
		return false
	else:
		items[item_id] = amount
	SignalBus.inventory_changed.emit()
	return true

#移除物品
func remove_item(item_id:String,amount: int =1) -> bool:
	if not items.has(item_id) or items[item_id] < amount:
		return false
	items[item_id] -= amount
	if items[item_id] <= 0:
		items.erase(item_id)
	SignalBus.inventory_changed.emit()
	return true

#查询物品数量
func get_item_count(item_id:String)->int:
	return items.get(item_id,0)

#拿起物品		
func pick_up_item(item_id:String) -> bool:
	if held_item_id != "":
		return false
	if not items.has(item_id) or items[item_id] <= 0:
		return false
	
	held_item_id = item_id
	SignalBus.held_item_changed.emit(held_item_id)
	return true
	
#放下物品（回到背包）
func put_down_item():
	if held_item_id == "":
		return
	held_item_id = ""
	SignalBus.held_item_changed.emit("")

#拿着物品交付出去
func consume_held_item():
	var item = held_item_id
	held_item_id = ""
	
	items[item] -= 1
	if items[item] <= 0:
		items.erase(item)
	
	SignalBus.inventory_changed.emit()
	SignalBus.held_item_changed.emit("")
	return item

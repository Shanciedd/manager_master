extends Node2D


@onready var hair_sprite=$Sprite2D


#keys
var hair_keys=[]
var current_hair_index=0



func _ready() -> void:
	set_sprite_keys()
	update_sprite()

func set_sprite_keys():
	hair_keys=Global.hair_collection.keys()
	var saved_index := hair_keys.find(Global.selected_hair)
	current_hair_index = saved_index if saved_index >= 0 else 0
	
# update
func update_sprite():
	var current_sprite=hair_keys[current_hair_index]
	hair_sprite.texture=Global.hair_collection[current_sprite]
	
	Global.selected_hair=current_sprite
	
#right
func _on_texture_button_pressed() -> void:
	current_hair_index=(current_hair_index+1)%hair_keys.size()
	update_sprite()

#left
func _on_left_butoon_pressed() -> void:
	current_hair_index=(current_hair_index-1)%hair_keys.size()
	update_sprite()

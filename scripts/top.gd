extends Node2D


@onready var top_sprite=$Sprite2D

#keys
var top_keys=[]
var current_top_index=0

func _ready() -> void:
	set_sprite_keys()
	update_sprite()

func set_sprite_keys():
	top_keys=Global.top_collection.keys()
	var saved_index := top_keys.find(Global.selected_top)
	current_top_index = saved_index if saved_index >= 0 else 0
	
# update
func update_sprite():
	var current_sprite=top_keys[current_top_index]
	top_sprite.texture=Global.top_collection[current_sprite]
	
	Global.selected_top=current_sprite
	
func _on_right_button_pressed() -> void:
	current_top_index=(current_top_index+1)%top_keys.size()
	update_sprite()


func _on_left_button_pressed() -> void:
	current_top_index=(current_top_index-1)%top_keys.size()
	update_sprite()

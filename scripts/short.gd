extends Node2D


@onready var short_sprite=$Sprite2D

#keys
var short_keys=[]
var current_short_index=0

func _ready() -> void:
	set_sprite_keys()
	update_sprite()

func set_sprite_keys():
	short_keys=Global.short_collection.keys()
	var saved_index := short_keys.find(Global.selected_short)
	current_short_index = saved_index if saved_index >= 0 else 0
	
# update
func update_sprite():
	var current_sprite=short_keys[current_short_index]
	short_sprite.texture=Global.short_collection[current_sprite]
	
	Global.selected_short=current_sprite
	
func _on_right_button_pressed() -> void:
	current_short_index=(current_short_index+1)%short_keys.size()
	update_sprite()


func _on_left_button_pressed() -> void:
	current_short_index=(current_short_index-1)%short_keys.size()
	update_sprite()

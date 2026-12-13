extends Node2D


@onready var dec_sprite=$Sprite2D

#keys
var dec_keys=[]
var current_dec_index=0

func _ready() -> void:
	set_sprite_keys()
	update_sprite()

func set_sprite_keys():
	dec_keys=Global.decoration_collection.keys()
	var saved_index := dec_keys.find(Global.selected_decoration)
	current_dec_index = saved_index if saved_index >= 0 else 0
	
# update
func update_sprite():
	var current_sprite=dec_keys[current_dec_index]
	if current_sprite=="none":
		dec_sprite.texture=null
	else:
		dec_sprite.texture=Global.decoration_collection[current_sprite]
	
	Global.selected_decoration=current_sprite
	
func _on_right_button_pressed() -> void:
	current_dec_index=(current_dec_index+1)%dec_keys.size()
	update_sprite()
	
func _on_left_button_pressed() -> void:
	current_dec_index=(current_dec_index-1)%dec_keys.size()
	update_sprite()

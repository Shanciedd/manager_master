extends Node2D


@onready var shoes_sprite=$Sprite2D

#keys
var shoes_keys=[]
var current_shoes_index=0

func _ready() -> void:
	set_sprite_keys()
	update_sprite()

func set_sprite_keys():
	shoes_keys=Global.shoes_collection.keys()
	
# update
func update_sprite():
	var current_sprite=shoes_keys[current_shoes_index]
	shoes_sprite.texture=Global.shoes_collection[current_sprite]
	
	Global.selected_shoes=current_sprite
	
func _on_right_button_pressed() -> void:
	current_shoes_index=(current_shoes_index+1)%shoes_keys.size()
	update_sprite()


func _on_left_button_pressed() -> void:
	current_shoes_index=(current_shoes_index-1)%shoes_keys.size()
	update_sprite()

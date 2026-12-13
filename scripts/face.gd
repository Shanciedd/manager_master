extends Node2D


@onready var face_sprite=$Sprite2D

#keys
var face_keys=[]
var current_face_index=0

func _ready() -> void:
	set_sprite_keys()
	update_sprite()

func set_sprite_keys():
	face_keys=Global.face_collection.keys()
	var saved_index := face_keys.find(Global.selected_face)
	current_face_index = saved_index if saved_index >= 0 else 0
	
# update
func update_sprite():
	var current_sprite=face_keys[current_face_index]
	face_sprite.texture=Global.face_collection[current_sprite]
	
	Global.selected_face=current_sprite
	


func _on_right_button_pressed() -> void:
	current_face_index=(current_face_index+1)%face_keys.size()
	update_sprite()


func _on_left_button_pressed() -> void:
	current_face_index=(current_face_index-1)%face_keys.size()
	update_sprite()

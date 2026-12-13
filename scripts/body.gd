extends Node2D


@onready var body_sprite=$Sprite2D

#keys
var body_keys=[]
var current_body_index=0

func _ready() -> void:
	set_sprite_keys()
	update_sprite()

func set_sprite_keys():
	body_keys=Global.body_collection.keys()
	var saved_index := body_keys.find(Global.selected_body)
	current_body_index = saved_index if saved_index >= 0 else 0
	
# update
func update_sprite():
	var current_sprite=body_keys[current_body_index]
	body_sprite.texture=Global.body_collection[current_sprite]
	
	Global.selected_body=current_sprite
	

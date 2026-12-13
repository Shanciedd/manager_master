extends Area2D

@export var sprite: Texture2D
@export var gift_id:String

func _ready() -> void:
	$Sprite2D.texture = sprite

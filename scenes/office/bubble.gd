extends Node2D

@onready var bubble_sprite = $Sprite2D

func _ready() -> void:
	hide()
	show_bubble()

func set_sprite(sprite):
	bubble_sprite.texture = sprite
	show()

func set_animate(ani_name):
	$AnimatedSprite2D.play(ani_name)

func show_bubble():
	#冒泡
	bubble_sprite.modulate.a = 0
	bubble_sprite.position.y += 30
	
	var tween = create_tween()
	tween.set_parallel(true)	
	tween.tween_property(bubble_sprite,"modulate:a",1.0,0.3)
	tween.tween_property(bubble_sprite,"position:y",bubble_sprite.position.y - 80.0,0.6)
	tween.chain().tween_interval(1.5)
	tween.tween_property(bubble_sprite,"modulate:a",0.0,0.3)
	hide()

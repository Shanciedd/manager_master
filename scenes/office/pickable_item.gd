extends Area2D

@export var item_id: String = "coffee"
@export var sprite:Texture2D
@export var amount: int = 1
@export var is_bubble = false
#@onready var bubble_sprite = $BubbleSprite2D
@export var bubble_scene:PackedScene
var bubble
var player_near = false

func interact():
	if is_bubble:
		shake()
		var bubble = bubble_scene.instantiate()
		add_child(bubble)
		bubble.set_sprite(InventoryManager.get_item_icon(item_id))
	else:
		hide()
		$Timer.start()
	InventoryManager.add_item(item_id,amount)

func _ready() -> void:	
	#bubble = bubble_scene.instantiate()
	#add_child(bubble)
	$Sprite2D.texture = sprite

func shake():
	#播放动画
	var orignal_pos = position
	var tween = create_tween()
	for i in 4:
		tween.tween_property(self, "position:x", orignal_pos.x + 3,0.1)
		tween.tween_property(self, "position:x",orignal_pos.x -3,0.1)
	tween.tween_property(self, "position", orignal_pos,0.1)
	
#func show_bubble():
	##冒泡
	#bubble_sprite.modulate.a = 0
	#bubble_sprite.position.y += 30
	#
	#var tween = create_tween()
	#tween.set_parallel(true)	
	#tween.tween_property(bubble_sprite,"modulate:a",1.0,0.3)
	#tween.tween_property(bubble_sprite,"position:y",bubble_sprite.position.y - 80.0,0.6)
	#tween.chain().tween_interval(1.5)
	#tween.tween_property(bubble_sprite,"modulate:a",0.0,0.3)
	
func _on_body_entered(body: Node2D) -> void:
	if body.name == "PlayerControl":
		player_near = true


func _on_body_exited(body: Node2D) -> void:
	if body.name == "PlayerControl":
		player_near = false

func _input(event: InputEvent) -> void:
	if player_near and event is InputEventKey and event.pressed:
		if event.keycode == KEY_F and not InventoryManager.items.has(item_id):
			interact()
		


func _on_timer_timeout() -> void:
	show()

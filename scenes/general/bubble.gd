extends Node2D

@onready var label = $Label
@onready var background = $NinePatchRect
@export var padding = Vector2(50, 100)  # 文字周围留白

func set_text(text: String):
	label.text = text
	# 等一帧让 Label 更新大小
	await get_tree().process_frame
	# 背景大小 = 文字大小 + 留白
	background.size = label.size + padding
	# 背景位置微调，让文字居中
	background.position = -padding / 2

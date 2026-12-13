extends Node2D
@onready var thinking_label: Label = $CreatorScreen/ColorRect2/UI/text


var dot_count := 0
const THINKING_TEXT := "穿点什么好呢"

func _ready() -> void:
	MusicManager._play("game_initial")

func _on_dot_timer_timeout() -> void:
	dot_count = dot_count % 3 + 1
	thinking_label.text = THINKING_TEXT + ".".repeat(dot_count)

func _on_texture_button_pressed() -> void:
	SceneManager.change_scene(
		"03",
		"res://scenes/剧情/intro_01.tscn",
		{
			"pattern": "fade",
			"speed": 0.5,
			"color": Color.html("#000000")
		}
	)

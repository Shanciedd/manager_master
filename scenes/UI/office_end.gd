extends CanvasLayer

@onready var end = $End
@onready var npc_head = [$End/VBoxContainer/TextureRect,$End/VBoxContainer/TextureRect2,$End/VBoxContainer/TextureRect3]

var _fellows: Array[Fellow] = []
var _scores: Dictionary = {}

var _time_down: bool = false

func _ready() -> void:
	if _time_down:
		$End/ColseTextureButton.hide()
	
	_scores = TaskManager.scores
	var sorted_vals = _scores.values()
	sorted_vals.sort()
	sorted_vals.reverse()
	print(TaskManager.scores.size())
	print(_scores.size())
	print(sorted_vals.size())
	print(_fellows.size())
	
	for i in sorted_vals.size():
		for key in _scores:
			if sorted_vals[i] == _scores[key]:
				for fellow in _fellows:
					if fellow._npc_id == key:
						npc_head[i].show()
						npc_head[i].texture = fellow.npc_data.npc_head
						_scores.erase(key)
						break
				break	
	
func get_fellow(fellows,time_down):
	_fellows = fellows
	_time_down = time_down
	
func _on_colse_texture_button_pressed() -> void:
	get_tree().paused = false
	hide()

func _on_end_texture_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/office/office_test.tscn")

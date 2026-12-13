extends Control



func _ready() -> void:
	$ChooseBack.hide()
	
func resh_ui_item(value):
	$HBoxContainer/TaskName.text = value.task_name
	#lable_task_progress = progress
	#lable_task_state = state
	$Description.text = value.description


func _on_mouse_entered() -> void:
	$ChooseBack.show()

func _on_mouse_exited() -> void:
	$ChooseBack.hide()

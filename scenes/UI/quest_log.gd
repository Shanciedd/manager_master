extends Control

@export var quest_item_scene:PackedScene

var active_tasks = TaskManager.active_tasks

func _ready() -> void:
	hide()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_J:
			visible = not visible
			if visible:
				if active_tasks.size() == 0:
					$Panel/NoTask.show()
				else:
					$Panel/NoTask.hide()
					for value in active_tasks.values():
						var quest_item = quest_item_scene.instantiate()
						quest_item.resh_ui_item(value)
						$Panel/VBoxContainer/ScrollContainer/QuestItemParent.add_child(quest_item)
	
	
	

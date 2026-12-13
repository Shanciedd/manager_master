extends Node

# 当前游戏状态
var current_scene_path: String = ""
var current_chapter: String = ""
var current_checkpoint: String = ""
var flags: Dictionary = {}           # 剧情标记，比如 {"met_king": true, "has_sword": false}
var variables: Dictionary = {}       # 数值变量，比如 {"affection": 50, "gold": 200}
var player_position: Vector2 = Vector2.ZERO
var last_dialogue_id: String = ""


func restore_from_dict(data: Dictionary) -> void:
	Global.restore_player_profile(data.get(Global.PLAYER_PROFILE_KEY, {}))
	current_scene_path = data.get("scene_path","")
	current_chapter = data.get("chapter_id", "")
	current_checkpoint = data.get("checkpoint_id", "")
	flags = data.get("flags", {})
	variables = data.get("variables", {})
	# 旧存档没有这项时保持空记录，后续仅使用已确定的历史剧情兜底。
	variables["day01_interactions"] = data.get("day01_interactions", variables.get("day01_interactions", {})).duplicate(true)
	player_position = data.get("player_position", Vector2.ZERO)
	last_dialogue_id = data.get("last_dialogue_id", "")


func resume_game() -> void:
	SceneManager.change_scene(
		current_chapter,
		current_scene_path,
		{
			"pattern": "fade",
			"speed": 0.5,
			"color": Color.html("#000000")
		}
	)

extends Node

const DAY01_MEMORY = preload("res://scripts/onbroading/day01_interaction_memory.gd")

const SAVE_DIR = "user://saves/"
const SAVE_INDEX_FILE = "user://save_index.cfg"
const QUICK_SAVE_SLOT = "quick_save"
const AUTO_SAVE_SLOT = "chapter_auto_save"

var current_save_data: Dictionary = {}
var save_index: ConfigFile
var pending_load_data: Dictionary = {}:
	set(value):
		pending_load_data = value
		_restore_global_state(value)


func _ready() -> void:
	_ensure_save_dir()
	_load_save_index()


# 确保保存目录存在
func _ensure_save_dir() -> void:
	if not DirAccess.dir_exists_absolute(SAVE_DIR):
		DirAccess.make_dir_recursive_absolute(SAVE_DIR)


# 加载存档索引文件
func _load_save_index() -> void:
	save_index = ConfigFile.new()
	if save_index.load(SAVE_INDEX_FILE) != OK:
		save_index.set_value("index", "last_save_slot", "")
		save_index.set_value("index", "last_save_type", "")
		save_index.save(SAVE_INDEX_FILE)


# 将游戏变量打包
func capture_game_state(data: Dictionary = {}) -> void:
	current_save_data = data.duplicate(true)
	current_save_data["scene_path"] = get_tree().current_scene.scene_file_path
	current_save_data["chapter_id"] = GameState.current_chapter
	current_save_data["checkpoint_id"] = GameState.current_checkpoint
	current_save_data["flags"] = GameState.flags.duplicate(true)
	current_save_data["variables"] = GameState.variables.duplicate(true)
	current_save_data["player_position"] = GameState.player_position
	current_save_data["last_dialogue_id"] = GameState.last_dialogue_id
	current_save_data["timestamp"] = Time.get_datetime_string_from_system()
	current_save_data[DAY01_MEMORY.KEY] = DAY01_MEMORY.snapshot()
	current_save_data[Global.PLAYER_PROFILE_KEY] = Global.capture_player_profile()


# 保存存档到指定槽位
func save_game(slot_name: String, save_type: String = "manual") -> void:
	var save = SaveGame.new()
	save.scene_path = current_save_data.get("scene_path", "")
	save.chapter_id = current_save_data.get("chapter_id", "")
	save.checkpoint_id = current_save_data.get("checkpoint_id", "")
	save.timestamp = current_save_data.get("timestamp", "")
	save.game_data = current_save_data

	var file_path = SAVE_DIR + slot_name + ".tres"
	if ResourceSaver.save(save, file_path) != OK:
		push_warning("章节未能保存")
		return

	# 更新索引，标记最后存档
	save_index.set_value("index", "last_save_slot", slot_name)
	save_index.set_value("index", "last_save_type", save_type)
	save_index.save(SAVE_INDEX_FILE)

	print("游戏已保存到: ", slot_name)


# 读取存档
func load_game(slot_name: String) -> bool:
	var file_path = SAVE_DIR + slot_name + ".tres"
	if not FileAccess.file_exists(file_path):
		return false

	var save: SaveGame = ResourceLoader.load(file_path, "", ResourceLoader.CACHE_MODE_IGNORE)
	if save == null:
		return false

	# 恢复游戏状态
	if save.game_data.has("chapter_id"):
		GameState.current_chapter = save.game_data["chapter_id"]
	if save.game_data.has("checkpoint_id"):
		GameState.current_checkpoint = save.game_data["checkpoint_id"]
	DAY01_MEMORY.restore(save.game_data.get(DAY01_MEMORY.KEY, {}))
	_restore_global_state(save.game_data)

	# 把存档数据交给场景管理器去恢复具体场景
	SignalBus.emit_signal("load_game_state", save.game_data)

	# 更新最后存档指向
	save_index.set_value("index", "last_save_slot", slot_name)
	save_index.save(SAVE_INDEX_FILE)

	return true


func _restore_global_state(data: Dictionary) -> void:
	if data.is_empty():
		return
	Global.restore_player_profile(data.get(Global.PLAYER_PROFILE_KEY, {}))


# 获取最后一次存档的槽位
func get_last_save_slot() -> String:
	return save_index.get_value("index", "last_save_slot", "")


# 章节开始时自动保存
func chapter_auto_save(destination := "") -> void:
	capture_game_state()
	if not destination.is_empty():
		current_save_data["scene_path"] = destination
	save_game(AUTO_SAVE_SLOT, "chapter_auto")


# 玩家选择时快速保存
func choice_quick_save() -> void:
	capture_game_state()
	save_game(QUICK_SAVE_SLOT, "choice_quick")


func latest_playable_save() -> SaveGame:
	var slot := get_last_save_slot()
	if slot.is_empty() or slot.get_file() != slot:
		return null
	var path := SAVE_DIR + slot + ".tres"
	if not FileAccess.file_exists(path):
		return null
	var save := ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) as SaveGame
	if save == null or save.game_data.is_empty():
		return null
	if not save.scene_path.begins_with("res://scenes/") or not save.scene_path.ends_with(".tscn"):
		return null
	if save.scene_path.contains("check_in") or not ResourceLoader.exists(save.scene_path):
		return null
	return save

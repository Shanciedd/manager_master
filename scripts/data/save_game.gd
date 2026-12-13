class_name SaveGame
extends Resource

@export var scene_path: String = ""          # 当前场景路径
@export var chapter_id: String          # 章节标识，如 "chapter_3"
@export var checkpoint_id: String      # 检查点标识，如 "choice_5"
@export var timestamp: String          # 保存时间
@export var thumbnail_path: String     # 缩略图路径
@export var game_data: Dictionary = {} # 所有需要保存的变量

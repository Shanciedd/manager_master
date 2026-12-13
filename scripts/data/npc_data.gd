class_name NpcData
extends Resource

## NPC唯一标识
@export var npc_id: String = ""
## NPC名字
@export var npc_name: String = ""
@export var npc_head:Texture2D
## 默认对话
@export_multiline var default_dialogue: String = ""
## 精灵动画资源（决定长什么样）
@export var sprite_frames: SpriteFrames

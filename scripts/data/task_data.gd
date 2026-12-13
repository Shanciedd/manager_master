
class_name TaskData
extends Resource

## 唯一ID，如 "get_coffee"
@export var task_id: String
##任务需要的物品ID
@export var require_item_id:String
##任务需要的多个物品ID
@export var require_item_ids: Array[String] = []
## 显示名称，如 "打水"        
@export var task_name: String 
## 描述     
@export var description: String  

@export var reward_gold: int = 10
## 接任务时说的话
@export var dialogue_accept: String  
## 完成任务时说的话
@export var dialogue_complete: String 

## 游戏开始后，最少要过多少秒才可能触发 (初始冷却)
@export var initial_cooldown: float = 60.0
##任务限制完成时间
@export var time_limit:float = 30
## 两次触发之间的冷却时间
@export var cooldown: float = 300.0
##决定任务是npc分配还是玩家主动
@export var is_assign:bool = false

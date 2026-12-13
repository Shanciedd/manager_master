extends Node

#办公室任务
signal task_completed(task: TaskData, npc:Fellow)
#更新office场景的UI -- 爱心值.在TaskManager里发射，office_main_1里连接
signal update_office_main_ui(task:TaskData)
#在auto_trigger_task里发射,在fellow里连接
signal task_icon_show(target: Node2D)	
#任务限时信号 当限时计时完成在taskManager里发出,在fello里连接
signal quest_timeout(key:String)
#改变背包，在inventorymanager里发射，在inventory_panel里连接
signal inventory_changed
#在inventorymanager里发射
signal held_item_changed(held_item_id: String)
#在savge_manager里发射
signal load_game_state(data: Dictionary)

#AI对话
#AI对话完成对话，在ai_interact里发射 intro_list里连接
signal ai_interact_finish()

#在PlayerBody里发射 在PlayerControl里接收
signal move_stop_emit

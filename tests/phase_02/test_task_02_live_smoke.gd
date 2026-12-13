extends Node

# 显式手动运行的联网冒烟测试；普通回归测试使用 StubGateway，不访问模型。
const SERVICE := preload("res://scripts/phase_02/phase_02_ai_service.gd")


func _ready() -> void:
	if not OS.get_cmdline_user_args().has("--live-task02"):
		push_error("Live smoke requires --live-task02.")
		get_tree().quit(1)
		return
	var service := SERVICE.new()
	add_child(service)
	var state := {"debut_members": ["A", "D", "E"], "focus_member_id": "E", "current_location": "练习室", "remaining_minutes": 30.0}
	var stream_stats := {"max_replies": 0, "first_ms": -1, "first_replies": 0}
	var stream_started_ms := Time.get_ticks_msec()
	var on_stream_update := func(replies: Array, _metadata: Dictionary) -> void:
		if not replies.is_empty():
			if int(stream_stats["first_ms"]) < 0:
				stream_stats["first_ms"] = Time.get_ticks_msec() - stream_started_ms
				stream_stats["first_replies"] = replies.size()
				print("LIVE FIRST STREAM MS: ", stream_stats["first_ms"])
			stream_stats["max_replies"] = maxi(int(stream_stats["max_replies"]), replies.size())
	var result: Dictionary = await service.request_interaction(
		"room", ["A", "D"], "韩叙言，你和达米彼此认识吗？你们分别说说。", state, on_stream_update
	)
	var total_stream_ms := Time.get_ticks_msec() - stream_started_ms
	print("LIVE TOTAL STREAM MS: ", total_stream_ms)
	print("LIVE FIRST/FINAL REPLIES: ", stream_stats["first_replies"], "/", result.get("replies", []).size())
	print("LIVE P2 MEMBER MEMORY: ", JSON.stringify(result))
	var member_reply := JSON.stringify(result.get("replies", []))
	if (
		result.get("fallback_used", false)
		or int(stream_stats["max_replies"]) <= 0
		# Failover holds previews until the full response has passed validation.
		or int(stream_stats["first_replies"]) != result.get("replies", []).size()
		or member_reply.contains("没听说过")
		or member_reply.contains("完全不认识")
		or not member_reply.contains("达米")
	):
		get_tree().quit(1)
		return
	state["current_location"] = "休息室"
	result = await service.request_interaction("room", ["director"], "郑老师，宋银雨今晚练习什么，中心位测试已经完成了吗？", state)
	print("LIVE P2: ", JSON.stringify(result))
	if result.get("fallback_used", false):
		get_tree().quit(1)
		return
	result = await service.request_interaction("room", ["director"], "郑老师，A&R 通知的录音调整涉及 JAYDEN 老师，我想向他本人核实工作安排。麻烦您提供一下他的工作号码，谢谢老师。", state)
	print("LIVE P2 CONTACT: ", JSON.stringify(result))
	if result.get("fallback_used", false) or not result.get("effects", {}).get("unlock_contact", false):
		get_tree().quit(1)
		return
	print("Task02 live smoke: three model requests passed.")
	get_tree().quit(0)

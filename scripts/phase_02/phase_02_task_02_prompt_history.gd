extends RefCounted

## Task02 的可见性事件账本。
##
## heard_by 存角色 id；空数组代表只有玩家知道。Prompt 组装时先在程序侧过滤，
## 不把“看得见但不该说”的信息交给模型判断。

var events: Array = []


func clear() -> void:
	events.clear()


func export_state() -> Array:
	return events.duplicate(true)


func restore_state(value: Variant) -> void:
	clear()
	if typeof(value) != TYPE_ARRAY:
		return
	for raw_event in value:
		if typeof(raw_event) != TYPE_DICTIONARY:
			continue
		var event: Dictionary = raw_event
		add_event(
			String(event.get("speaker", "系统")),
			String(event.get("text", "")),
			_array_of_strings(event.get("heard_by", [])),
			String(event.get("channel", "external")),
			String(event.get("game_time", ""))
		)


func restore_legacy(compact_events: Variant) -> void:
	clear()
	if typeof(compact_events) != TYPE_ARRAY:
		return
	for raw_event in compact_events:
		if typeof(raw_event) != TYPE_DICTIONARY:
			continue
		var event: Dictionary = raw_event
		var text := "%s｜%s" % [String(event.get("action", "")), String(event.get("outcome", ""))]
		add_event(String(event.get("actor", "系统")), text, [], "legacy", "")


func add_event(
	speaker: String, text: String, heard_by: Array, channel: String, game_time := ""
) -> void:
	var clean_text := text.strip_edges()
	if clean_text.is_empty():
		return
	var recipients: Array[String] = []
	for raw_id in heard_by:
		var actor_id := String(raw_id).strip_edges()
		if actor_id in ["舞蹈总监", "郑多温"]:
			actor_id = "director"
		if actor_id in ["编舞师", "choreographer"]:
			continue
		if not actor_id.is_empty() and not recipients.has(actor_id):
			recipients.append(actor_id)
	(
		events
		. append(
			{
				"speaker": "郑多温" if speaker == "舞蹈总监" else _clean(speaker, 32),
				"text": clean_text,
				"heard_by": recipients,
				"channel": _clean(channel, 20),
				"game_time": _clean(game_time, 12),
			}
		)
	)


func render_for(recipients: Array, display_names: Dictionary, include_private: bool, channel_filter := "", display_resolver: Callable = Callable()) -> String:
	var recipient_ids: Array[String] = []
	for raw_id in recipients:
		var actor_id := String(raw_id)
		if not recipient_ids.has(actor_id):
			recipient_ids.append(actor_id)
	var visible: Array[Dictionary] = []
	for raw_event in events:
		var event: Dictionary = raw_event
		var heard_by := _array_of_strings(event.get("heard_by", []))
		if not channel_filter.is_empty() and String(event.get("channel", "")) != channel_filter:
			continue
		if include_private or _intersects(heard_by, recipient_ids):
			visible.append(event)
	var lines: Array[String] = []
	for index in range(visible.size() - 1, -1, -1):
		var event := visible[index]
		var speaker := String(event.get("speaker", "系统"))
		var speech := String(event.get("text", ""))
		# 旧 NPC 记录在可见性过滤后修正；不改写原始账本和玩家发言。
		if display_resolver.is_valid() and speaker not in ["你", "玩家", "主控", "系统"]:
			speaker = display_resolver.call(speaker)
			speech = display_resolver.call(speech)
		var heard_by := _array_of_strings(event.get("heard_by", []))
		var annotation := (
			"（仅玩家知道）"
			if heard_by.is_empty()
			else "（%s 在场亲历）" % _display_list(heard_by, display_names)
		)
		var time_prefix := (
			"%s " % String(event.get("game_time", ""))
			if not String(event.get("game_time", "")).is_empty()
			else ""
		)
		var line := (
			"%s%s%s：%s"
			% [
				annotation,
				time_prefix,
				speaker,
				speech
			]
		)
		lines.push_front(line)
	return "（暂无相关记录）" if lines.is_empty() else "\n".join(lines)


func recent_speech(speaker: String, limit := 3) -> Array[String]:
	var result: Array[String] = []
	for index in range(events.size() - 1, -1, -1):
		var event: Dictionary = events[index]
		if String(event.get("speaker", "")) != speaker:
			continue
		result.push_front(String(event.get("text", "")))
		if result.size() >= limit:
			break
	return result


func _display_list(ids: Array[String], display_names: Dictionary) -> String:
	var names: Array[String] = []
	for actor_id in ids:
		var name := String(display_names.get(actor_id, actor_id))
		if not names.has(name):
			names.append(name)
	return "、".join(names)


func _intersects(left: Array[String], right: Array[String]) -> bool:
	for value in left:
		if right.has(value):
			return true
	return false


func _array_of_strings(value: Variant) -> Array[String]:
	var result: Array[String] = []
	if typeof(value) != TYPE_ARRAY:
		return result
	for item in value:
		var text := String(item)
		if not result.has(text):
			result.append(text)
	return result


func _clean(value: String, limit: int) -> String:
	var result := value.replace("\r", " ").strip_edges()
	while result.contains("\n\n\n"):
		result = result.replace("\n\n\n", "\n\n")
	return result.left(limit)

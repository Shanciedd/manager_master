extends RefCounted

## 只记实际说出口的自由互动，不把角色后台档案或旁白心理当成共同记忆。
## day_01_interact 系列每人最多五轮，保留核心原话比另一次AI概括更可靠。
const KEY := "day01_interactions"
const MEMBER_CODES := {"A": "韩叙言", "B": "林夏雨", "C": "崔昰昀", "D": "达米", "E": "宋银雨"}
const FIXED_HISTORY := {
	"韩叙言": "入职初期，你在服装间搬快递，韩叙言接过一部分并与你拆箱。他看中一件黑色皮夹克，你劝他试试，他说不是给自己的，没试。他后来问过你是否觉得他的风格无聊，正在考虑新的表现方式。",
	"达米": "入职初期，你在公司外侧看见达米抓流浪猫。他解释是便利店姐姐联系了医院，要送去绝育、养好再放回。他邀请你帮忙堵住还藏在灌木里的橘猫。具体如何回应，以真实互动记录为准。",
	"林夏雨": "熟悉公司期间，你在十九层茶水间遇见刚从姜恩彩办公室出来的林夏雨。他眼尾泛红，转身在冰箱里找饮料，与你打了招呼。你有没有追问、他有没有解释原因，不能在没有记录时编造。",
	"崔昰昀": "熟悉公司期间，你在十五层贩卖机前连续三次被退回纸币。崔昰昀帮你敲了机器左下角，顺利买到了饮料，拿你忍住没踹机器开了个玩笑。他问起你入职后的适应情况。",
	"宋银雨": "熟悉公司期间，你替没接外卖电话的宋银雨把“乌鲁鲁的眼泪”奶茶送到十七层器材室。他看书时睡着，被你叫醒后道歉并喝了奶茶。你们之后具体聊了什么，以实际互动为准。",
}


static func member_for_code(code: String) -> String:
	return String(MEMBER_CODES.get(code, ""))


static func snapshot() -> Dictionary:
	var value: Variant = GameState.variables.get(KEY, {})
	return value.duplicate(true) if value is Dictionary else {}


static func restore(value: Variant) -> void:
	GameState.variables[KEY] = value.duplicate(true) if value is Dictionary else {}


static func record(member: String, history: Array, completed: bool = false) -> void:
	member = member.replace("达米亚诺", "达米")
	if not FIXED_HISTORY.has(member):
		return # 不把姜恩彩的汇报/评价、崔艺珍的保密八卦交给成员。
	var exchanges: Array[Dictionary] = []
	var player_statements: Array[String] = []
	for message in history:
		if not message is Dictionary:
			continue
		var role := String(message.get("role", ""))
		var content := String(message.get("content", "")).strip_edges()
		if role == "assistant":
			var parsed: Variant = JSON.parse_string(content)
			if not parsed is Dictionary:
				continue
			content = String(parsed.get("dialogue", "")).strip_edges()
		elif role != "user":
			continue
		if content.is_empty():
			continue
		content = content.left(500)
		if role == "user":
			player_statements.append(content)
		exchanges.append({"speaker": "你" if role == "user" else member, "text": content})
	var records := snapshot()
	records[member] = {
		"source": "day_01_interact", "completed": completed,
		"player_statements": player_statements, "exchanges": exchanges,
	}
	restore(records)


static func context_for_members(members: Array) -> Dictionary:
	var records := snapshot()
	var context: Dictionary = {}
	for member in members:
		if not FIXED_HISTORY.has(member):
			continue
		var record_value: Variant = records.get(member, {})
		var record_data: Dictionary = record_value if record_value is Dictionary else {}
		context[member] = {
			"fixed_history": FIXED_HISTORY[member],
			"has_record": not record_data.is_empty(),
			"actual_interaction": record_data.duplicate(true),
		}
	return context

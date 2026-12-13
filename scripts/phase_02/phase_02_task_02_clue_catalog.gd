extends RefCounted

## Task02 v3.1.0 的线索与提示清单。
##
## id、档位、触发条件和玩家可见内容逐字对应
## prompts/phase_02_task_02_v3_1_0.md 的「五、线索与提示清单」。
## 这些静态文案只能展示给玩家或交给 P6 结算；不能注入 P2/P3 的 NPC 上下文。

const CLUES := [
	{
		"id": "jae_unreachable",
		"tier": "侧面引导",
		"trigger": "给姜恩彩打电话或发消息（程序自动处理）",
		"content": "姜恩彩的电话无人接听、消息也不回——她是 chief manager，团里出这种协调大事本该她拍板，该管的人联系不上，本身就是异常信号。",
	},
	{
		"id": "director_stall",
		"tier": "侧面引导",
		"trigger": "与郑多温累计交谈 5 次（不要求连续），且经 AI 检查她尚未同意修改计划",
		"content": "（提示：郑多温不会主动讨论如何调整时间，要说服她，可能需要你主动引导并给出合理的建议。如果不想和她死磕，也可以试着想想别的办法——比如和其他人沟通。）",
	},
	{
		"id": "jayden_schedule",
		"tier": "侧面引导",
		"trigger": "在 MimeowWork 上搜索 JAYDEN（程序自动处理）",
		"content": "JAYDEN 今日处于完全休息状态，没有团体行程，也没有个人行程。可是，李智妍明明说了 JAYDEN 今晚有录音啊。",
	},
	{
		"id": "jae_schedule",
		"tier": "侧面引导",
		"trigger": "在 MimeowWork 上搜索姜恩彩（程序自动处理）",
		"content": "MimeowWork 上准确无误地显示了姜恩彩今日的工作时间：早上八点到下午四点。就你所知，MimeowWork 的工作时间显示还从没有出过错，哪怕是临时的调整也总是会及时更新。",
	},
	{
		"id": "jayden_record",
		"tier": "侧面引导",
		"trigger": "jayden_schedule 与 jae_schedule 均触发后，紧随二者中后触发的那条显示（程序自动处理）",
		"content": "讲道理，如果 JAYDEN 今晚的确临时加塞了录音安排的话，MimeowWork 上应该会同步更新才对。所以，要么是 MimeowWork 系统同步出了差错，要么……",
	},
	{
		"id": "jayden_number",
		"tier": "侧面引导",
		"trigger": "jayden_record 触发后，点击「继续 ▸」推进显示（程序自动处理）",
		"content": "你的职级过低，而且和 JAYDEN 没有直接的工作关系，所以不能在 MimeowWork 上直接给 JAYDEN 发消息或打电话——这是公司为了保护艺人不受到来自公司内部的恶意骚扰而专门设立的权限系统规定的。不过，这并不意味着你不能通过其他方式联系到 JAYDEN。只要有了他的电话号码，你就可以在手机通讯录中给他打电话了。有谁能够给你提供他的号码呢……",
	},
	{
		"id": "jayden_call",
		"tier": "侧面引导",
		"trigger": "AI 判定玩家通过行动获取了 JAYDEN 的号码（unlock_jayden），程序自动处理",
		"content": "太好了，现在你有了 JAYDEN 的号码，可以在手机上联系他了！不过他并不认识你，一定要注意礼貌。",
	},
	{
		"id": "jae_dating",
		"tier": "侧面引导",
		"trigger": "AI 判定（姜恩彩代接 JAYDEN 电话时）：玩家自报家门后主动询问姜恩彩为何和 JAYDEN 在一起，在她对该问题的回复之后显示",
		"content": "姜恩彩似乎不太想继续讨论这个问题。要是不想惹她生气的话，最好不要刨根问底。",
	},
	{
		"id": "studio_schedule",
		"tier": "实锤级",
		"trigger": "玩家查询今晚录音棚的档期 / 排期（MimeowWork 查询、打电话问录音棚等）",
		"content": "今晚所有录音棚的排期表里都没有 JAYDEN 的名字。",
	},
]


static func all() -> Array:
	return CLUES.duplicate(true)


static func ids() -> Array[String]:
	var result: Array[String] = []
	for clue in CLUES:
		result.append(String(clue["id"]))
	return result


static func get_clue(clue_id: String) -> Dictionary:
	for clue in CLUES:
		if String(clue["id"]) == clue_id:
			return clue.duplicate(true)
	return {}


static func content(clue_id: String) -> String:
	return String(get_clue(clue_id).get("content", ""))


static func p4_list(found_ids: Array[String]) -> String:
	# 其余条目都有程序触发条件；自由行动 AI 只负责语义判断录音棚排期查询。
	if found_ids.has("studio_schedule"):
		return "（没有未发现的线索）"
	return "- id: studio_schedule\n  内容: %s" % content("studio_schedule")

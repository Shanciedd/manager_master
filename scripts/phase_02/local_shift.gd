extends RefCounted

## 离线分支。只能使用在场角色、已获线索和玩家当前说出口的话。
const VOICES := {
	"A": "我能多练一轮。不过先把出发时间定下来，别让他们陪我等。",
	"B": "我想把中心位那段跳完。能先录一遍走位吗？",
	"C": "我卡的是第二遍副歌。给我十分钟，我把和声分轨发给老师。",
	"D": "我来站替补位吧。等人回来再合一遍，总比干等好。",
	"E": "把改动发群里吧。我怕有人只看了早上那张表。",
}

static func contains(text: String, words: Array) -> bool:
	for word in words:
		if text.contains(word):
			return true
	return false

static func free_action(text: String, allowed: Array) -> Dictionary:
	var lookup := contains(text, ["查", "问", "核对", "确认", "打开", "看", "联系", "搜索"])
	var studio := contains(text, ["录音棚", "录音室", "棚期"])
	var schedule := contains(text, ["预约","时间","今晚","排期","档期","日程","预订","安排","排班"])
	var result := {"clue_ids":[],"time_cost":30,"narration":"日程没有变动。你记下了还需要找人确认的部分。"}
	if lookup and studio and schedule and not contains(text,["不查","别查","没查","不问","放弃"]):
		if allowed.has("studio_schedule"):
			result.clue_ids = ["studio_schedule"]
		else:
			result.narration = "你再看了一遍录音棚的排期，跟线索板上的记录一致。"
	elif contains(text,["去练习室","去休息室","坐电梯","前往"]):
		result.move_intent = true
		result.time_cost = 0
	elif contains(text, ["休息","喝水","坐下"]):
		result.narration = "你把手机扣在桌上。半分钟里，练习室只剩下鞋底擦过地板的声音。"
	return result

static func talk(mode: String, targets: Array, text: String, state: Dictionary, call: Dictionary, identified: bool) -> Dictionary:
	var effects := {"new_facts":[]}
	var lines := []
	var artist := text.to_lower().contains("jayden")
	var verify := contains(text,["录音","核对","核实","工作","确认","档期","排期"])
	var request_number := artist and verify and contains(text, ["号码","电话","联系","联络"]) and contains(text,["请","可以","能否","麻烦","谢谢"])
	for target in targets:
		var speaker := Global.get_character_name(target)
		var line := ""
		match target:
			"director":
				speaker = "郑多温"
				if request_number:
					line = "工作号码发你了。先把来意说清楚，别打听私事。"
					effects.unlock_contact = true
				elif contains(text,["测试","走位","排练","中心位"]) and contains(text,["提前","先做","先排","先测","调到"]) and contains(text,["我来","我负责","我送","我接"]):
					line = "行，先测中心位。车你负责，另外两个人留下跟我练。"
					effects.new_facts.append("director_agreed")
				elif state.facts.has("director_agreed"):
					line = "中心位先测，说好了。你确认好车再来叫人。"
				else:
					line = "少一个人，我怎么测中心位？几点测，谁去送，你得给我个准话。"
			"li":
				speaker = "李智妍"
				if mode == "sms" or contains(text,["书面","邮件","留痕","审批"]):
					effects.new_facts.append("written_trace")
					line = "消息收到了。七点只是我这边提的时间，还没走审批。"
				elif artist:
					line = "九点的变动是我接的电话。你先看看七点能不能腾出来，好吗？"
				else:
					line = "五点前给我答复就行。棚里还等着排今晚的顺序呢。"
			"jayden":
				call.identified = call.identified or identified
				speaker = "姜恩彩" if call.identified else "？"
				effects.identified = call.identified
				if not call.identified:
					line = "哪位？先说说你是哪个组的。"
				elif contains(text, ["一起","约会","恋爱","什么关系","为什么接"]):
					call.press_count += 1
					effects.asked_dating = true
					effects.hang_up = call.press_count >= 3
					line = "只谈工作。" if call.press_count == 1 else "还有别的事吗？我挂了。"
				else:
					line = "是我，姜恩彩。临时改棚先看预约单，别只听口头通知。"
			_:
				line = VOICES.get(target, "我等你消息。")
				if target == state.focus_member_id and verify:
					line = "我把耳返带上。出发前给我十分钟开嗓，时间定了先告诉我。"
					effects.new_facts.append("focus_ready")
				elif contains(text, ["休息","辛苦","喝水"]):
					line = "那我歇五分钟。再跳一遍之前，你也坐会儿吧。"
		lines.append({"speaker":speaker,"dialogue":line,"narration":""})
	return {"replies":lines,"effects":effects,"time_cost":3}

static func ending(solution: Dictionary, state: Dictionary) -> Dictionary:
	var early: bool = solution.get("record_at_seven",false)
	var proof: bool = state.found_clues.has("studio_schedule")
	var agreed: bool = state.facts.has("director_agreed")
	var written: bool = state.facts.has("written_trace")
	var confirmed: bool = state.facts.has("focus_ready")
	var detail := 0
	for field in ["focus_plan","director_plan","members_plan","other_plan"]:
		var value := str(solution.get(field,"")).strip_edges()
		if value != "未填写" and value.length() >= 4:
			detail += 1
	var title := "空出来的两小时"
	var first := ""
	var second := ""
	if early:
		if agreed and confirmed and detail >= 3:
			title = "七点，准时亮灯"
			first = "郑多温把中心位测试挪到了第一项。%s在车上做完最后一次开嗓，七点准时进棚。" % state.focus_member
			second = "另外两人留下来对走位。录音结束时，练习室发来一段标着空位的视频。"
		else:
			first = "%s按新时间离开。七点，练习室镜子上还贴着三个人的站位，最中间空了一块。" % state.focus_member
			second = "郑多温把没能合完的部分圈了出来。你在明早的日程里，给三个人又排了一次合练。"
		if proof:
			second += "九点那格一直空着，排期表上没有出现新的预约。"
	elif proof and written:
		title = "有据可查"
		first = "你把预约表和书面回复发到同一个对话框。李智妍那边安静了一会儿，回了四个字：照原定走。"
		second = "九点，%s推开棚门。中心位测试的视频，已经躺在群里。" % state.focus_member
	elif proof:
		title = "按原计划"
		first = "你照着排期表念出九点的名字。李智妍终于松了口，同意保留原来的档期。"
		second = "半夜，值班同事又来问了一遍谁改过时间。你翻遍了聊天记录，只找到一串通话时长。"
	else:
		title = "悬着的电话"
		first = "你没有答应提前。九点的预约还在，可你没能拿出录音棚的排期，两个部门又各打来一通电话。"
		second = "你在走廊一遍遍解释。隔着玻璃，%s举起耳机，等你点头。" % state.focus_member
	var consequences := ["协调方案  %d / 4" % detail, "已留书面记录" if written else "改期未留书面记录"]
	if not state.get("submitted_in_time",true):
		consequences.append("超时答复，下一班接手了交接。")
	elif detail < 2:
		consequences.append("未交代的行程需要重新确认。")
	return {"title":title,"ending":[first,second],"consequences":consequences,"local":true}

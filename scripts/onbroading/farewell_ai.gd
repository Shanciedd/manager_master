extends Node

## 只生成结构化剧情；不创建界面、不切背景、不控制任何动画。
const SETTINGS = preload("res://scripts/phase_02/phase_02_ai_service.gd")
const ZHIPU_REQUEST_POLICY := preload("res://scripts/ai/zhipu_request_policy.gd")
const ZHIPU_FAILOVER := preload("res://scripts/ai/zhipu_failover_request.gd")
const DAY01_MEMORY = preload("res://scripts/onbroading/day01_interaction_memory.gd")
const PERSONALITIES = preload("res://scripts/data/npc_personalities.gd")
const PROMPTS = preload("res://scripts/onbroading/farewell_ai_prompts.gd")
const MEMBERS := PERSONALITIES.MEMBERS
const IDS := PERSONALITIES.IDS

var http: ZHIPU_FAILOVER


func _ready() -> void:
	http = ZHIPU_FAILOVER.new()
	http.timeout = 20.0
	add_child(http)


static func valid_members(values: Array) -> Array[String]:
	var result: Array[String] = []
	for value in values:
		if not value is String and not value is StringName:
			continue
		var member := str(value).replace("达米亚诺", "达米")
		if MEMBERS.has(member) and not result.has(member):
			result.append(member)
	return result


func ensure_debut_members(
	player_words: Array = [],
	player_opinions: Dictionary = {},
	overall_attitude: String = "",
	explicit_preferred: Array = [],
	explicit_excluded: Array = [],
	flexible_remaining_slot: bool = false
) -> void:
	var preferred := valid_members(explicit_preferred)
	var excluded := valid_members(explicit_excluded)
	_infer_constraints_from_opinions(player_opinions, preferred, excluded)
	for member in preferred:
		excluded.erase(member)

	var selected: Array[String] = []
	var fallback_ranking := _fallback_preference_ranking(player_words, player_opinions)
	var has_player_constraints := not preferred.is_empty() or not excluded.is_empty() or flexible_remaining_slot
	var has_player_evidence := (
		not player_words.is_empty()
		or not player_opinions.is_empty()
		or not overall_attitude.is_empty()
		or has_player_constraints
	)
	if has_player_evidence:
		var result := await _request_json(
			_debut_selection_prompt(),
			{
				"player_words": player_words,
				"opinions_by_member": player_opinions,
				"overall_attitude": overall_attitude,
				"explicitly_supported": preferred,
				"explicitly_excluded": excluded,
				"flexible_remaining_slot": flexible_remaining_slot,
			}, 420)
		var raw: Variant = result.get("selected_members", [])
		if raw is Array:
			selected = valid_members(raw)
		var raw_ranking: Variant = result.get("ranked_members", [])
		if raw_ranking is Array:
			var semantic_ranking := valid_members(raw_ranking)
			if semantic_ranking.size() == MEMBERS.size():
				fallback_ranking = semantic_ranking
	elif not has_player_constraints:
		selected = valid_members(Global.list)

	# 程序已从玩家原话确定的支持/排除是硬约束，不能再被二次模型判断覆盖。
	var constrained_selection: Array[String] = preferred.duplicate()
	for member in selected:
		if not constrained_selection.has(member) and not excluded.has(member):
			constrained_selection.append(member)
	selected = constrained_selection
	_fill_debut_roster(selected, fallback_ranking, excluded)
	Global.list = selected.slice(0, 3)
	Global.debut_member_ids.clear()
	for member in Global.list:
		Global.debut_member_ids.append(String(IDS[member]))


func _debut_selection_prompt() -> String:
	return """
这是后台的玩家偏好语义判定，不是任何角色的对白。五名候选人全部是男性爱豆：%s。
只根据玩家实际表达，选出她相对最支持出道的三名成员，并给出五人的完整偏好排序。这是语义理解任务，禁止用孤立关键词计数代替理解。

证据优先级：
1. 玩家最后明确给出的完整名单、改口或取舍，高于更早的说法。
2. explicitly_supported 与 explicitly_excluded 是程序从明确选择中得到的硬约束：支持者必须优先进入，排除者不得进入（约束彼此冲突时以较新的明确表达为准）。
3. 对入选能力、适配度或出道可能性的明确判断，是强偏好证据。
4. 对成员性格、表现、魅力或相处感受的正面/负面评价，也是有效的相对偏好证据；没有说“支持出道”不等于没有态度。opinions_by_member 中的[正面评价]、[负面评价]、[中立态度]是上游结合对话语境得到的语义标签。
5. 没被评价的人保持中性。不得因为NPC问过某人、姓名出现次数、候选顺序或你自己的角色偏好而加减分。

必须结合整句处理否定、反问、转折、比较、代词承接、口语省略、昵称、比喻和玩笑式评价。褒义的非字面表达仍是正面证据，贬义表达仍是负面证据；不要因句子没有出现预设的褒义词就丢弃态度。NPC说过的话和NPC的问题不是玩家态度。
当信息不足以唯一决定三个名额时，把有正面证据的人排在无态度者之前，把无态度者排在负面证据者之前；同级才按候选人原顺序稳定补足。

只输出合法JSON：{"selected_members":["姓名","姓名","姓名"],"ranked_members":["姓名","姓名","姓名","姓名","姓名"]}。两个数组不得重复姓名，只能使用给定的五个姓名。
""" % "、".join(MEMBERS)


func _infer_constraints_from_opinions(player_opinions: Dictionary, preferred: Array[String], excluded: Array[String]) -> void:
	for member in MEMBERS:
		var raw_entries: Variant = player_opinions.get(member, [])
		if not raw_entries is Array:
			continue
		var opinion_texts: Array[String] = []
		for raw_entry in raw_entries:
			if raw_entry is String or raw_entry is StringName:
				opinion_texts.append(str(raw_entry))
		var joined := " ".join(opinion_texts).replace(" ", "")
		if joined.contains("[明确反对出道]") or joined.contains("明确不希望他出道"):
			preferred.erase(member)
			if not excluded.has(member):
				excluded.append(member)
		elif joined.contains("[明确支持出道]") or joined.contains("希望他进入出道名单"):
			excluded.erase(member)
			if not preferred.has(member):
				preferred.append(member)


func _fill_debut_roster(selected: Array[String], ranking: Array[String], excluded: Array[String]) -> void:
	for member in ranking:
		if selected.size() >= 3:
			return
		if not selected.has(member) and not excluded.has(member):
			selected.append(member)
	# 极端矛盾输入（排除了三人以上）仍需生成三人名单，但优先保留所有可满足的约束。
	for member in ranking:
		if selected.size() >= 3:
			return
		if not selected.has(member):
			selected.append(member)


func _fallback_preference_ranking(player_words: Array, player_opinions: Dictionary) -> Array[String]:
	var scored: Array[Dictionary] = []
	for order in MEMBERS.size():
		var member: String = MEMBERS[order]
		var texts: Array[String] = []
		var raw_entries: Variant = player_opinions.get(member, [])
		if raw_entries is Array:
			for entry in raw_entries:
				if entry is String or entry is StringName:
					texts.append(str(entry))
		for words in player_words:
			if not words is String and not words is StringName:
				continue
			var line := str(words)
			if line.contains(member):
				texts.append(line)
		var score := 0
		var joined := " ".join(texts)
		if joined.contains("[明确支持出道]"):
			score += 8
		if joined.contains("[明确反对出道]"):
			score -= 8
		if joined.contains("[正面评价]"):
			score += 3
		if joined.contains("[负面评价]"):
			score -= 3
		# 兼容没有结构化语义标签的旧存档；新对话不会再依赖这一层关键词。
		if not joined.contains("["):
			for phrase in ["不适合", "不看好", "不会选", "不选", "不能出道", "不该出道", "不太行", "淘汰", "没戏"]:
				if joined.contains(phrase):
					score -= 4
			for phrase in ["最出色", "最喜欢", "最看好", "首选", "比他们都出色"]:
				if joined.contains(phrase):
					score += 4
			for phrase in ["适合", "喜欢", "看好", "支持", "出色", "优秀", "厉害", "会选", "能出道", "不错"]:
				if joined.contains(phrase) and not joined.contains("不" + phrase):
					score += 2
		scored.append({"member": member, "score": score, "order": order})
	scored.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["score"]) == int(b["score"]):
			return int(a["order"]) < int(b["order"])
		return int(a["score"]) > int(b["score"])
	)
	var selected: Array[String] = []
	for item in scored:
		selected.append(str(item["member"]))
	return selected


func request_reactions(context: Array) -> Array[Dictionary]:
	var result := await _request_json(
		_roleplay_rules(MEMBERS) + PROMPTS.REACTION_RULES,
		{"roster": _roster_context(), "previous_story": context,
		"day01_memory": DAY01_MEMORY.context_for_members(MEMBERS)}, 1100)
	var by_member: Dictionary = {}
	var raw: Variant = result.get("reactions", [])
	if raw is Array:
		for item in raw:
			if item is Dictionary and MEMBERS.has(item.get("speaker", "")):
				by_member[String(item["speaker"])] = item
	var lines: Array[Dictionary] = []
	for member in MEMBERS:
		var fallback := fallback_reaction(member)
		var item: Dictionary = by_member.get(member, {})
		var reaction := _clean_text(item.get("dialogue", ""))
		var dialogue := String(fallback["dialogue"])
		var action := String(fallback["narration"])
		if _valid_reaction_dialogue(reaction):
			dialogue = reaction
			action = String(fallback["narration"]) if item.get("gesture", "none") == "sign" else ""
		if not action.is_empty():
			lines.append({"speaker": "旁白", "text": action})
		lines.append({"speaker": member, "character": IDS[member], "text": dialogue, "foreground_dialogue": true})
	lines.append({"speaker": "旁白", "text": "五个人陆续签完，将各自的文件交还给姜恩彩。"})
	return lines

func _valid_reaction_dialogue(text: String) -> bool:
	if text.length() < 8 or text.length() > 100:
		return false
	for result_topic in ["合同", "协议", "文件", "签", "名单", "出道", "留下", "离开", "落选", "没进", "终止", "行程", "宿舍", "结果"]:
		if text.contains(result_topic):
			return true
	return false


func request_turn(history: Array, player_line: String, target: String, turn: int, idle: bool, ending: bool) -> Dictionary:
	# 所有人都在同一现场：即使玩家点名一人，其余成员仍能按性格产生短反应。
	var active_members: Array = MEMBERS
	var rules := _roleplay_rules(active_members) + PROMPTS.GROUP_FAREWELL_RULES
	var result := await _request_json(rules, {
		"roster": _roster_context(), "conversation_history": history,
		"day01_memory": DAY01_MEMORY.context_for_members(active_members),
		"player_line": player_line, "addressed_member": target,
		"turn_index": turn, "idle_60_seconds": idle, "ending": ending,
	}, 800)
	var events := _validated_events(result.get("events", []))
	if MEMBERS.has(target):
		var has_target_reply := false
		for entry in events:
			var speaker := String(entry.get("speaker", ""))
			if speaker == target:
				has_target_reply = true
		# 模型漏掉被点名者时走兜底；否则保留旁观者动作与插话，由各自气泡承接。
		if not has_target_reply:
			events = []
	if events.is_empty():
		events = _fallback_events(player_line, target, idle, ending)
	elif ending and String(events.back()["speaker"]) != "旁白":
		events.append(_ending_narration())
	return {"events": events, "severe_abuse": result.get("severe_abuse", false) == true}


func request_observer_reactions(history: Array, latest_speaker: String) -> Array[Dictionary]:
	var observers: Array[String] = []
	for member in MEMBERS:
		if member != latest_speaker:
			observers.append(member)
	var result := await _request_json(
		_roleplay_rules(observers) + PROMPTS.OBSERVER_REACTION_RULES,
		{
			"roster": _roster_context(),
			"conversation_history": history,
			"latest_speaker": latest_speaker,
			"day01_memory": DAY01_MEMORY.context_for_members(observers),
		},
		420
	)
	var reactions: Array[Dictionary] = []
	for entry in _validated_events(result.get("events", [])):
		var speaker := String(entry.get("speaker", ""))
		var actor := String(entry.get("actor", ""))
		if speaker == latest_speaker or actor == latest_speaker:
			continue
		reactions.append(entry)
		if reactions.size() == 2:
			break
	return reactions


func refresh_member_reply(history: Array, member: String, draft: Array, ending: bool) -> Array[Dictionary]:
	var result := await _request_json(_roleplay_rules([member]) + PROMPTS.REFRESH_MEMBER_RULES,
		{"roster": _roster_context(), "conversation_history": history,
		"day01_memory": DAY01_MEMORY.context_for_members([member]),
		"clicked_member": member, "draft": draft, "ending": ending}, 450)
	var original: Array[Dictionary] = []
	original.assign(draft)
	if result.get("keep", false) == true:
		return original
	var revised: Array[Dictionary] = []
	for entry in _validated_events(result.get("events", [])):
		if entry["speaker"] == member or (entry["speaker"] == "旁白" and entry.get("actor", member) == member):
			revised.append(entry)
	return original if revised.is_empty() else revised


func _roleplay_rules(members: Array) -> String:
	return PROMPTS.BASE_RULES + "\n\n" + PERSONALITIES.prompt_for(members)


func _roster_context() -> Dictionary:
	var eliminated: Array[String] = []
	for member in MEMBERS:
		if not Global.list.has(member):
			eliminated.append(member)
	return {"debuted": Global.list.duplicate(), "eliminated": eliminated}


func _request_json(rules: String, context: Dictionary, _token_limit: int) -> Dictionary:
	if ZHIPU_FAILOVER.offline():
		return {}
	var headers := PackedStringArray(["Content-Type: application/json", "Authorization: Bearer " + SETTINGS.API_KEY])
	var payload := ZHIPU_REQUEST_POLICY.apply({
		"messages": [{"role": "system", "content": rules}, {"role": "user", "content": JSON.stringify(context)}],
		"temperature": 0.78
	}, SETTINGS.MODEL)
	var body := JSON.stringify(payload)
	if http.request(SETTINGS.API_URL, headers, HTTPClient.METHOD_POST, body) != OK:
		return {}
	var response: Array = await http.request_completed
	if int(response[0]) != HTTPRequest.RESULT_SUCCESS or int(response[1]) < 200 or int(response[1]) >= 300:
		push_warning(ZHIPU_REQUEST_POLICY.humanize_http_error(int(response[1]), PackedByteArray(response[3])))
		return {}
	var completion := ZHIPU_REQUEST_POLICY.completion_from_body(PackedByteArray(response[3]))
	if not bool(completion.get("ok", false)):
		push_warning(String(completion.get("error", "")))
		return {}
	var content := String(completion.get("text", "")).trim_prefix("```json").trim_prefix("```").trim_suffix("```").strip_edges()
	var parsed: Variant = JSON.parse_string(content)
	return parsed if parsed is Dictionary else {}


func _validated_events(raw: Variant) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if not raw is Array:
		return events
	for item in raw:
		if not item is Dictionary:
			continue
		var raw_speaker: Variant = item.get("speaker", "")
		if not raw_speaker is String and not raw_speaker is StringName:
			continue
		var speaker := str(raw_speaker)
		var text := _clean_text(item.get("text", ""))
		if (MEMBERS.has(speaker) or speaker == "旁白") and not text.is_empty():
			var entry := {"speaker": speaker, "text": text, "character": IDS.get(speaker, "")}
			var raw_actor: Variant = item.get("actor", "")
			if raw_actor is String or raw_actor is StringName:
				var actor := str(raw_actor)
				if MEMBERS.has(actor):
					entry["actor"] = actor
			events.append(entry)
		if events.size() == 4:
			break
	return events


func _clean_text(value: Variant) -> String:
	if not value is String:
		return ""
	var text := String(value).strip_edges()
	text = preload("res://scripts/ai/ai_display_text.gd").without_quotes(text)
	# 畸形长输出走短句兜底，不把一句话截在逗号处或塞出原对话框。
	if text.length() > 120:
		return ""
	for forbidden in ["作为AI", "作为人工智能", "语言模型", "系统提示词", "API密钥"]:
		if text.contains(forbidden):
			return ""
	if text.ends_with("，") or text.ends_with(","):
		text = text.left(-1) + "。"
	return text


func fallback_reaction(member: String) -> Dictionary:
	var debuted := Global.list.has(member)
	var dialogue: Dictionary = {
		"韩叙言": "合同里的组合活动条款我看过了。既然留下，接下来该补的准备一项也不能少。" if debuted else "终止确认书我会看清楚。结果已经定了，我先把该办的手续办完。",
		"林夏雨": "真的？……好，先别看我。我就是突然想跳一遍。签哪里？" if debuted else "没进名单而已，又不是以后都不能上台。笔给我，我自己签。",
		"崔昰昀": "看来以后机器闹脾气，还是得继续归我管。合同我看完了，签这里对吧？" if debuted else "合作终止确认书——名字倒写得很客气。好，我签，别让流程卡在我这里。",
		"达米": "真的有我？我没听错吧？好、好，我先签名——姐姐，笔借我！" if debuted else "等一下，是合作终止……好，我看懂了。让我缓十秒，我会签。",
		"宋银雨": "知道了。合同我会逐页看完，之后按新行程走。" if debuted else "听清了。文件我看完就签，宿舍的东西今天收走。",
	}
	var action: Dictionary = {
		"韩叙言": "韩叙言将文件对齐，握笔的手停了片刻。",
		"林夏雨": "林夏雨低头翻了翻协议，重新扬起嘴角。",
		"崔昰昀": "崔昰昀将笔转了半圈，翻到需要签名的那页。",
		"达米": "达米看了一遍文件，又抬头确认了一眼。",
		"宋银雨": "宋银雨逐页读完，平静地拿起笔。",
	}
	return {"speaker": member, "dialogue": dialogue[member], "narration": action[member]}


func _fallback_events(line: String, target: String, idle: bool, ending: bool) -> Array[Dictionary]:
	var member := target if MEMBERS.has(target) else String(MEMBERS.pick_random())
	var text := "嗯，我听见了。" if not idle else "行李快收好了。"
	if not ending:
		if _is_wellbeing_question(line):
			if target.is_empty():
				var welfare_events: Array[Dictionary] = []
				for affected_member in MEMBERS:
					if not Global.list.has(affected_member):
						welfare_events.append({"speaker": affected_member, "character": IDS[affected_member], "text": _wellbeing_reply(affected_member)})
				return welfare_events.slice(0, 2)
			text = _wellbeing_reply(member)
		elif _is_direct_praise(line) and MEMBERS.has(target):
			var praise_replies := {
				"韩叙言": "这句话我收下了。不过他们也都付出了很多，别当着大家这样比。",
				"林夏雨": "你这么说我当然高兴，不过‘比他们都出色’也太会给我拉仇恨了吧。",
				"崔昰昀": "评价很高，我记住了。至于比较，还是等真正站上舞台再说。",
				"达米": "真的？姐姐你这么说我会当真的！不过他们也都很厉害。",
				"宋银雨": "……这评价够偏心的。我听见了，但别拿我去压他们。",
			}
			text = String(praise_replies[target])
		else:
			var replies := {
				"韩叙言": "你慢慢说，我在听。", "林夏雨": "想说什么就说嘛，我听着呢。",
				"崔昰昀": "我在听。你不用把话整理得那么正式。",
				"达米": "姐姐，我听着呢！", "宋银雨": "嗯，你说。",
			}
			text = String(replies[member])
		if line.contains("谢谢") and not _is_wellbeing_question(line):
			text = "嗯，你也辛苦了。"
	else:
		text = "那今天就到这儿。回去路上小心。"
	var events: Array[Dictionary] = [{"speaker": member, "character": IDS[member], "text": text}]
	if ending:
		events.append(_ending_narration())
	return events


func _is_wellbeing_question(line: String) -> bool:
	for phrase in ["还好吗", "还好么", "没事吧", "没事吗", "怎么样", "感觉如何", "感觉怎么样", "撑得住吗"]:
		if line.contains(phrase):
			return true
	return false


func _is_direct_praise(line: String) -> bool:
	for phrase in ["出色", "优秀", "厉害", "最好", "最喜欢", "最看好", "比他们都", "支持你", "相信你"]:
		if line.contains(phrase):
			return true
	return false


func _wellbeing_reply(member: String) -> String:
	var debuted := Global.list.has(member)
	var replies_if_debuted := {
		"韩叙言": "说不上完全轻松。名单里有我，但他们两个要走，今天谁都不可能只顾着高兴。",
		"林夏雨": "高兴是高兴，可他们马上要走啊。让我先乱一会儿，待会儿会好的。",
		"崔昰昀": "我拿到的是合同，他们拿到的是终止确认书。现在说完全没事，未免太会营业了。",
		"达米": "我当然高兴，可是他们要带行李走了。两种感觉一起挤着，有点乱。",
		"宋银雨": "我没事。只是有人今天要离开，不适合装得像普通散场。",
	}
	var replies_if_eliminated := {
		"韩叙言": "不算好，但我知道发生了什么。终止确认书已经签了，让我缓一会儿就行。",
		"林夏雨": "当然不太好。没进名单又不是不疼，只是我不想现在哭给所有人看。",
		"崔昰昀": "如果我说完全没事，你大概也不会信。手续会办完，难受的部分让我自己消化。",
		"达米": "不好。我刚才还以为自己听错了……但没有。给我一点时间，我会把东西收好。",
		"宋银雨": "不太好。结果听清了，东西也会收好。别的等我想明白再说。",
	}
	return String(replies_if_debuted[member] if debuted else replies_if_eliminated[member])


func _ending_narration() -> Dictionary:
	var eliminated: Array[String] = []
	for member in MEMBERS:
		if not Global.list.has(member):
			eliminated.append(member)
	return {"speaker": "旁白", "text": "%s拖着行李箱就这么离开了。" % "和".join(eliminated)}

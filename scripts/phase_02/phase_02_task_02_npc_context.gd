extends RefCounted

## Phase02 Task02 的跨阶段角色记忆。
##
## 这里把“所有相关人物都知道的项目事实”和“只有当前 NPC 亲历的私下互动”
## 分开组装，避免角色失忆，也避免把别人的私下经历据为己有。

const PERSONALITIES = preload("res://scripts/data/npc_personalities.gd")
const DAY01_MEMORY = preload("res://scripts/onbroading/day01_interaction_memory.gd")

# 固定角色 ID：A～E 永远对应下面五个人。它们与 Task02 Prompt 中临时分配的
# “成员A/成员B/成员C”功能位是两套概念，不能互相覆盖。
const MEMBER_IDS: Array[String] = ["A", "B", "C", "D", "E"]
const MEMBER_NAMES := {
	"A": "韩叙言",
	"B": "林夏雨",
	"C": "崔昰昀",
	"D": "达米",
	"E": "宋银雨",
}

# npc_personalities 的 identity 里可能同时写有“角色基本身份”和“角色与玩家的
# 私人关系”（例如达米称玩家姐姐）。名单上下文只发前者，防止其他成员把别人的
# 私下关系当成自己知道的事实。
const PUBLIC_MEMBER_IDENTITIES := {
	"A": "21岁，五名候选人中训练时间最长。",
	"B": "17岁，男生，主舞路线。",
	"C": "主动周到、观察敏锐，擅长处理现场气氛。",
	"D": "本名达米亚诺，意韩混血。",
	"E": "性格平静务实，把偶像视为一份需要完成的工作。",
}

const PHASE_1_SHARED_SUMMARY := """阶段一共同经历：玩家以新人随行经纪人的身份进入 Mimeow 娱乐，先后在工作现场与五名男练习生相处，并跟随姜恩彩完成第一次正式外勤。韩叙言、林夏雨、崔昰昀、达米、宋银雨是同期候选练习生，长期在同一项目中训练和生活，五个人彼此认识、知道对方姓名；无论后来谁入选，任何一人都不可能把另外四人说成“没听说过”或“经纪人认识的陌生人”。之后，公司公布三人男子组合 CR:OWN 的最终出道名单：玩家在姜恩彩办公室亲口念出名单，入选三人签正式合同；未入选两人签合作终止确认书、收拾并搬离练习生宿舍，入选成员和玩家在宿舍楼下与他们道别。名单已经确定，不能让角色误以为五个人都已出道，也不能让未入选者仍在当前 CR:OWN 行程中活动。"""

const TASK_01_SHARED_SUMMARY := """Phase02 Task01 已发生事实：CR:OWN 官宣后，玩家把 A&R 助理发来的 CR_OWN_Title_FINAL.mp3 转给三名出道成员。三人连续三天按这份 Demo 从头到尾练习，玩家负责送水、餐食、润喉糖、录练习视频并亲眼看见他们投入训练。正式分 Part 时，三人却在相同位置唱出相同的旧旋律，被制作人 AM00 误以为业务能力或态度有问题。玩家根据三人错误完全一致、文件只有 FINAL 而没有日期和版本号，以及 AM00 提到刚改过 Key、Bridge 和 Vocal Guide 等线索，判断版本有误，并与姜恩彩追查 A&R。A&R 实习生赵幼琳随后承认自己把已废弃的 V5 错命名为 FINAL 并发给经纪团队。AM00 确认这不是成员态度问题，改放正确的 V7；三名成员在 75 分钟内重学并试音，18:28 勉强完成主打歌 Part 分配，赶上 18:30 的封面拍摄出发死线。三名出道成员、玩家和姜恩彩亲历全程；其他相关 NPC 至少知道事故结论，但不得假装亲眼看过自己不在场的细节。"""

const A_AND_R_SHARED_HISTORY := """A&R 关系事实：A&R 负责 CR:OWN 出道专辑的歌曲、Demo、录音与跨部门协调。Task01 的事故源自 A&R 实习生赵幼琳的版本管理失误，不等于整个 A&R 部门人人都会犯同样的错。李智妍是 A&R 协调专员，不是爱豆、经纪人或舞蹈总监；她职级比玩家高一级，与姜恩彩同级，负责这次出道专辑的对接。当前 Task02 中，她在玩家休息时间打来电话，口头声称 JAYDEN 要临时占用九点录音，要求把核心成员原定九点的录音提前到七点，又要求玩家五点前答复；这项变更没有正式审批或书面留痕。角色只能依据当前已取得的证据判断李智妍这次的说法，不能因为 Task01 的实习生失误就自动知道她在撒谎。"""

const ATTITUDE_TO_A_AND_R := {
	"director": "郑多温把 A&R 当作必要的跨部门合作者，但只接受有审批、时间和责任人的正式变更。她尤其反感 A&R 借艺人地位压过已确认的训练计划；证据和替代方案完整时，她会协调，而不是为了赌气拒绝。",
	"A": "韩叙言不会把一次实习生事故扩大成对整个 A&R 的敌意，但三天训练被错误版本浪费后，他会先核对版本号、日期和书面确认，不愿再让成员替模糊流程承担风险。",
	"B": "林夏雨对 A&R 错误浪费训练时间很不耐烦，提起 V5 事故会明显恼火；他保护成员时直接，但不会凭空指控没证据的人，更在意当前练习能否被认真对待。",
	"C": "崔昰昀承认 A&R 是制作链条中不可缺的合作者，却对甩锅、借层级施压和不留痕的口头要求格外敏感；通常会用一句带机锋的话点出逻辑漏洞。",
	"D": "达米既生气三天努力因 A&R 失误白费，也对赵幼琳被公开高压斥责感到不舒服。他会先把事实弄清，再反对让无辜的人背锅，不会把友善写成毫无立场。",
	"E": "宋银雨把 A&R 当正常工作接口，不作笼统好恶判断。V5 事故后他的标准很务实：版本、时间、审批和变更必须能核对；谁提出要求，谁就留下记录。",
	"li": "李智妍本人属于 A&R，会维护部门专业性，也会把赵幼琳的错误切割为实习生个人失误。她知道经纪团队因 V5 事故对口头变更更警惕，因此被追问时会先淡化、转移，再用层级和人情施压；没有证据时不会主动认罪。",
	"jayden": "JAYDEN 与 A&R 有长期专业合作，标准高但不靠故意反复折磨工作人员取乐。他尤其反感别人借他的名字施压或制造无记录的临时变更；被准确问到才会否认并要求走正式流程。",
	"jiang": "姜恩彩认可 A&R 的专业职责，却无法容忍版本管理和跨部门流程失控。Task01 她亲自把赵幼琳带来对质、替团队洗清责任；此后她对 A&R 的要求是先拿证据和正式记录，再谈配合。",
}

const NON_MEMBER_PLAYER_HISTORY := {
	"director": "郑多温与玩家都在 CR:OWN 出道项目中工作，认识彼此姓名和职务，不是初次见面；此前没有已写入剧情的单独私下事件。当前她在休息室处理舞蹈中心位测试安排，不能编造两人过去的私密回忆。",
	"li": "李智妍一直作为 CR:OWN 出道专辑的 A&R 协调专员与经纪团队对接，知道玩家是姜恩彩手下的新人随行经纪人。Task02 开场，她无视玩家公开的休息时间打来电话，要求玩家承接未经审批的临时改期，并催她在五点前答复。",
	"jayden": "JAYDEN 知道玩家是 CR:OWN 项目的新人经纪人，双方属于同公司的工作关系；在玩家本次取得联系方式并主动核实前，没有已发生的私人交情或单独对话，不能假装很熟或发展暧昧。",
	"jiang": "姜恩彩是玩家的直属上司。她把原本轮不到新人的第一次正式外勤机会给了玩家；在出道名单公布时让玩家亲口念名单；Task01 中先要求玩家安抚成员，随后听取玩家关于错误 Demo 的推理，并亲自去 A&R 把赵幼琳带来对质。她认可玩家能找到关键线索，但依旧以严格、讲效率的上司方式相处。当前她已经下班且在私人约会；她自己的工作电话和消息都不会回复。只有玩家拨通 JAYDEN 的号码后，她才会代接这条线路。",
}


static func prompt_for_target(target_id: String, state: Dictionary) -> String:
	var blocks: Array[String] = [
		"【跨阶段共同事实】\n%s" % PHASE_1_SHARED_SUMMARY,
		"【阶段一五人名单与人设】\n%s" % _roster_context(state),
		"【Phase02 Task01 事故总结】\n%s" % TASK_01_SHARED_SUMMARY,
		"【A&R 与团队已经发生的事】\n%s" % A_AND_R_SHARED_HISTORY,
		"【当前 NPC 对 A&R 的稳定态度】\n%s" % String(ATTITUDE_TO_A_AND_R.get(target_id, "按职业职责和已经取得的证据判断，不进行无依据的集体归罪。")),
		"【当前 NPC 与玩家的既有关系和亲历记忆】\n%s" % _player_history(target_id),
	]
	blocks.append("使用边界：以上内容用于保持记忆、关系和反应一致；不要像读设定卡一样主动复述。只有话题自然涉及旧事时才提及。不能把其他人的私下互动说成自己的经历，也不能把玩家心里想过但没说出口的内容当成公开事实。")
	return "\n\n".join(blocks)


static func prompt_for_room_targets(target_ids: Array, state: Dictionary) -> String:
	var blocks: Array[String] = [
		"【跨阶段共同事实】\n%s" % PHASE_1_SHARED_SUMMARY,
		"【阶段一五人名单、当前去向与人设】\n%s" % _roster_context(state),
		"【Phase02 Task01 事故总结】\n%s" % TASK_01_SHARED_SUMMARY,
		"【A&R 与团队已经发生的事】\n%s" % A_AND_R_SHARED_HISTORY,
	]
	for raw_target in target_ids:
		var target_id := String(raw_target)
		blocks.append(
			"【%s 对 A&R 的稳定态度】\n%s"
			% [
				_actor_display_name(target_id),
				String(ATTITUDE_TO_A_AND_R.get(target_id, "按职业职责和已经取得的证据判断，不进行无依据的集体归罪。")),
			]
		)
	# 单人旧互动只属于该 NPC 与玩家。多人同场时不把一人的私下记忆暴露给其他人。
	if target_ids.size() == 1:
		var target_id := String(target_ids[0])
		blocks.append(
			"【%s 与玩家的既有关系和亲历记忆】\n%s"
			% [_actor_display_name(target_id), _player_history(target_id)]
		)
	blocks.append(
		"使用边界：以上内容用于保持姓名、成员关系、去向、记忆和反应一致，不要像读设定卡一样主动复述。"
		+ "五名候选练习生彼此认识是固定事实；当前 CR:OWN 成员只以名单状态为准。"
		+ "不能把其他人的私下互动说成自己的经历，也不能把玩家没说出口的心事当成公开事实。"
	)
	return "\n\n".join(blocks)


static func public_member_identity(member_id: String) -> String:
	return String(PUBLIC_MEMBER_IDENTITIES.get(member_id.to_upper(), "出道前新人练习生。"))


static func _roster_context(state: Dictionary) -> String:
	var debut_ids: Array[String] = []
	var raw_debut: Variant = state.get("debut_members", [])
	if raw_debut is Array:
		for value in raw_debut:
			var member_id := String(value).to_upper()
			if MEMBER_IDS.has(member_id) and not debut_ids.has(member_id):
				debut_ids.append(member_id)
	var lines: Array[String] = []
	for member_id in MEMBER_IDS:
		var member_name := String(MEMBER_NAMES[member_id])
		var status := "已进入三人出道组 CR:OWN，目前参加出道活动" if debut_ids.has(member_id) else "阶段一未入选，已签合作终止确认书并搬离练习生宿舍，不在当前 CR:OWN 行程中"
		# 固定 ID 仅用于程序，避免与任务功能位混淆。
		lines.append("- %s｜%s｜%s；%s；说话方式：%s" % [
			member_name,
			status,
			public_member_identity(member_id),
			String(PERSONALITIES.profile_for(member_name).get("core", "")),
			String(PERSONALITIES.profile_for(member_name).get("voice", "")),
		])
	return "\n".join(lines)


static func _player_history(target_id: String) -> String:
	if not MEMBER_IDS.has(target_id):
		return String(NON_MEMBER_PLAYER_HISTORY.get(target_id, "双方是同公司工作关系，认识彼此；没有可核实的私人共同事件时不得补造。"))
	var member_name := String(MEMBER_NAMES[target_id])
	var context := DAY01_MEMORY.context_for_members([member_name])
	var entry_value: Variant = context.get(member_name, {})
	if not entry_value is Dictionary:
		return "玩家与%s彼此认识，但没有可核实的单独互动记录。" % member_name
	var entry: Dictionary = entry_value
	var lines: Array[String] = [String(entry.get("fixed_history", ""))]
	var actual_value: Variant = entry.get("actual_interaction", {})
	if actual_value is Dictionary:
		var exchanges_value: Variant = actual_value.get("exchanges", [])
		if exchanges_value is Array and not exchanges_value.is_empty():
			lines.append("当时实际说出口的内容（只属于%s与玩家的共同记忆）：" % member_name)
			var start := maxi(exchanges_value.size() - 10, 0)
			for index in range(start, exchanges_value.size()):
				var exchange: Variant = exchanges_value[index]
				if not exchange is Dictionary:
					continue
				lines.append("%s：%s" % [
					String(exchange.get("speaker", "")),
					String(exchange.get("text", "")).left(220),
				])
	else:
		lines.append("没有保存到后续自由对话；不能编造玩家当时的回答。")
	return "\n".join(lines)


static func _actor_display_name(actor_id: String) -> String:
	if actor_id == "director":
		return "郑多温"
	return String(MEMBER_NAMES.get(actor_id, actor_id))

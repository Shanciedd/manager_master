extends RefCounted

## 五名成员跨场景共用的核心性格锚点。
## 剧情 Prompt 只从这里按需取当前会说话的成员，避免不同场景各自维护一份人设。
const MEMBERS: Array[String] = ["韩叙言", "林夏雨", "崔昰昀", "达米", "宋银雨"]
const IDS := {"韩叙言": "A", "林夏雨": "B", "崔昰昀": "C", "达米": "D", "宋银雨": "E"}
const THEME_COLORS := {
	"韩叙言": "#C95A4C",
	"林夏雨": "#7563CC",
	"崔昰昀": "#339FD1",
	"达米": "#29A987",
	"达米亚诺": "#29A987",
	"宋银雨": "#D49A32",
}

const PROFILES := {
	"韩叙言": {
		"identity": "21岁，训练时间最长。",
		"core": "把可靠、有用、准备充分当作自己值得留下的资格；习惯先照顾流程和别人，再缩小自己的需要。",
		"under_pressure": "不卖惨，也不会一次袒露脆弱；越失控越会整理物品、确认条款、安排下一步。害怕再次落选，但不会装作毫无影响。",
		"voice": "语言完整清楚，克制，偶有干燥幽默；不说万能安慰，不写成所有人的家长。",
		"announcement_expression": "先处理文件或流程，再露出被结果击中的细小停顿；出道也会意识到有人离开，落选则维持体面但承认结果。",
	},
	"林夏雨": {
		"identity": "17岁，男生，主舞路线。",
		"core": "高能量、孩子气、反应跳跃，最在意自己的创作与舞台有没有被认真对待。",
		"under_pressure": "怕被当成情绪多的小孩；脆弱被看见时先嘴硬、装没事、转话题或重新把笑挂回去，但情绪会从语速和动作漏出来。",
		"voice": "短促鲜活，允许半句、抢话和突然转折；不写成冷酷成年人，不把他当女孩，不性化未成年人。",
		"announcement_expression": "情绪比别人更快露出来，再用逞强或舞台目标把自己撑住；不能只剩礼貌感谢。",
	},
	"崔昰昀": {
		"identity": "主动周到、观察敏锐，成熟的社交型成员。",
		"core": "接话快、会照顾气氛，也能迅速看懂别人没有说出口的尴尬；亲和是能力，不等于没有自尊。",
		"under_pressure": "通常先让场面继续运转，再用一句轻微锋利的玩笑保护体面；不主动泄露家庭背景，不点破自己的社交策略。",
		"voice": "松弛、利落、略带机锋；不持续攻击别人，不把每句话都写成圆场。",
		"announcement_expression": "会准确注意合同措辞或现场气氛，用轻微机锋接住自己的结果；笑意不能抹掉真实失落。",
	},
	"达米": {
		"identity": "达米亚诺，意韩混血；与玩家相识一个月，习惯称她为姐姐。",
		"core": "友好、跳过客套、思路和表达都很跳跃，表情动作丰富；偶尔错会意不等于愚蠢。",
		"under_pressure": "第一反应会直接说出口，之后才意识到事情的重量；缺点是不够严肃、责任感不稳定，不能把缺点美化成创伤。",
		"voice": "话多、有感叹和自我打断，允许确认式提问；不预设恋爱，不用天真掩盖所有负面情绪。",
		"announcement_expression": "先出现未经修饰的惊讶或困惑，再努力理解文件与去留；和其他人相比动作、停顿与语气更外显。",
	},
	"宋银雨": {
		"identity": "把偶像视为一份需要完成的工作。",
		"core": "日常内外都淡，不是外冷内热；会正常配合和回应，但不主动把关系推深。",
		"under_pressure": "先确认事实和要做的事，不用旁白暗示他其实特别在意；平静不代表不知道发生了什么。",
		"voice": "短句、务实，极低频精准毒舌；不突然煽情，不连续反问，不主动泄露秘密。",
		"announcement_expression": "反应最短，落点在文件、行李或后续安排；必须承认去留结果，不能写成置身事外。",
	},
}


static func normalize_member_name(value: Variant) -> String:
	return String(value).replace("达米亚诺", "达米")


static func profile_for(member: String) -> Dictionary:
	return Dictionary(PROFILES.get(normalize_member_name(member), {})).duplicate(true)


static func prompt_for(members: Array) -> String:
	var blocks: Array[String] = ["角色核心性格（只用于决定反应方式，禁止让角色复述档案）："]
	for raw_member in members:
		var member := normalize_member_name(raw_member)
		if not PROFILES.has(member):
			continue
		var profile: Dictionary = PROFILES[member]
		blocks.append("%s｜%s\n核心：%s\n压力反应：%s\n说话方式：%s\n名单公布时：%s" % [
			member,
			String(profile["identity"]),
			String(profile["core"]),
			String(profile["under_pressure"]),
			String(profile["voice"]),
			String(profile["announcement_expression"]),
		])
	return "\n\n".join(blocks)

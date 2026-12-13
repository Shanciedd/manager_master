class_name SpeakerNamePalette
extends RefCounted

## 所有剧情对话框和聊天作者名共用的唯一 speaker name 调色板。
## 颜色选得比角色美术中的原色稍深，保证在浅色对话框上仍有足够辨识度。

const FALLBACK_HEX := "#4F4A55"

const COLOR_HEX := {
	"韩叙言": "#C95A4C",
	"林夏雨": "#7563CC",
	"崔昰昀": "#339FD1",
	"达米": "#29A987",
	"宋银雨": "#D49A32",
	"姜恩彩": "#C45B91",
	"崔艺珍": "#A87800",
	"你": "#000000",
	"李智妍": "#A63D45",
	"郑多温": "#C65F23",
	"AM00": "#8B3F78",
}

const ID_TO_NAME := {
	"A": "韩叙言",
	"B": "林夏雨",
	"C": "崔昰昀",
	"D": "达米",
	"E": "宋银雨",
}

const ALIASES := {
	"达米亚诺": "达米",
	"姜组长": "姜恩彩",
	"崔艺珍前辈": "崔艺珍",
	"主控": "你",
	"玩家": "你",
	"李专员": "李智妍",
	"郑多温总监": "郑多温",
	"郑总监": "郑多温",
	"AM00老师": "AM00",
}


static func normalize(speaker: Variant) -> String:
	var normalized := String(speaker).strip_edges()
	if ID_TO_NAME.has(normalized):
		return String(ID_TO_NAME[normalized])
	return String(ALIASES.get(normalized, normalized))


static func color_for(speaker: Variant, fallback := Color(FALLBACK_HEX)) -> Color:
	var normalized := normalize(speaker)
	if not COLOR_HEX.has(normalized):
		return fallback
	return Color(String(COLOR_HEX[normalized]))


static func hex_for(speaker: Variant, fallback := FALLBACK_HEX) -> String:
	return String(COLOR_HEX.get(normalize(speaker), fallback))

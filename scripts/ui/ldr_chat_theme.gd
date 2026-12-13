class_name LdrChatTheme
extends RefCounted

const SPEAKER_NAME_PALETTE := preload("res://scripts/ui/speaker_name_palette.gd")

## “对话框-ldr”第二阶段聊天 UI 的唯一映射表。
## A-E 使用各自的 -2 底图；其他角色统一回退到 common。

const WINDOW_PATHS := {
	"A": "res://Asset/对话框-ldr/A-2/新聊天框- A2(1).png",
	"B": "res://Asset/对话框-ldr/B-2/新聊天框- B2.png",
	"C": "res://Asset/对话框-ldr/C-2/新聊天框-C2.png",
	"D": "res://Asset/对话框-ldr/D-2/新聊天框-D2.png",
	"E": "res://Asset/对话框-ldr/E-2/新聊天框-E2.png",
}

const COMMON_WINDOW_PATH := "res://Asset/对话框-ldr/common/新聊天框.png"

const INTRO_PATHS := {
	"A": "res://Asset/对话框-ldr/介绍栏- A.png",
	"B": "res://Asset/对话框-ldr/B-1/介绍栏- B.png",
	"C": "res://Asset/对话框-ldr/C-1/介绍栏- C.png",
	"D": "res://Asset/对话框-ldr/D-1/介绍栏- D.png",
	"E": "res://Asset/对话框-ldr/E-1/介绍栏- E.png",
}

const COMMON_INTRO_PATH := "res://Asset/对话框-ldr/common/介绍栏-通用.png"

const SEND_PATHS := {
	"A": "res://Asset/对话框-ldr/聊天-发送键A.png",
	"B": "res://Asset/对话框-ldr/B-1/聊天-发送键B.png",
	"C": "res://Asset/对话框-ldr/C-1/聊天-发送键C.png",
	"D": "res://Asset/对话框-ldr/D-1/聊天-发送键D.png",
	"E": "res://Asset/对话框-ldr/E-1/聊天-发送键E.png",
}

const EXIT_PATHS := {
	"A": "res://Asset/对话框-ldr/聊天-退出A.png",
	"B": "res://Asset/对话框-ldr/B-1/聊天-退出B.png",
	"C": "res://Asset/对话框-ldr/C-1/聊天-退出C.png",
	"D": "res://Asset/对话框-ldr/D-1/聊天-退出D.png",
	"E": "res://Asset/对话框-ldr/E-1/聊天-退出E.png",
}

const COMMON_SEND_PATH := "res://Asset/对话框-ldr/common/对话框-发送按钮.png"
const COMMON_EXIT_PATH := "res://Asset/对话框-ldr/common/聊天-结束.png"
const MEMBER_SEND_REGION := Rect2(11060, 5419, 698, 1100)
const COMMON_SEND_REGION := Rect2(8778, 4812, 1064, 1767)
const EXIT_REGION := Rect2(11218, 328, 540, 593)

const MEMBER_ALIASES := {
	"A": ["A", "韩叙言"],
	"B": ["B", "林夏雨"],
	"C": ["C", "崔昰昀"],
	"D": ["D", "达米", "达米亚诺"],
	"E": ["E", "宋银雨"],
}

# 数值逐项取自 day_01_interact_a～e，确保后续气泡与 Day 01 完全同色。
const MEMBER_BUBBLE_COLORS := {
	"A": {
		"background": Color("#C95A4C26"),
		"border": Color("#C95A4C"),
		"text": Color("#C95A4C"),
	},
	"B": {
		"background": Color("#7563CC26"),
		"border": Color("#7563CC"),
		"text": Color("#7563CC"),
	},
	"C": {
		"background": Color("#EAF4FBEB"),
		"border": Color("#339FD1"),
		"text": Color("#253746"),
	},
	"D": {
		"background": Color("#E8F7F1EB"),
		"border": Color("#29A987"),
		"text": Color("#203B39"),
	},
	"E": {
		"background": Color("#F7F0E3EB"),
		"border": Color("#D49A32"),
		"text": Color("#27384C"),
	},
}

const PLAYER_BACKGROUND := Color("#FFF0F5A7")
const PLAYER_BORDER := Color("#172752")
const PLAYER_AUTHOR := Color("#082336")
const PLAYER_TEXT := Color("#080405")

const COMMON_BACKGROUND := Color("#EAF4FBEB")
const COMMON_BORDER := Color("#6EA7DE")
const COMMON_TEXT := Color("#315B83")


static func member_code(character_or_id: String) -> String:
	var normalized := character_or_id.strip_edges()
	for code in MEMBER_ALIASES:
		if normalized in MEMBER_ALIASES[code]:
			return code
	return ""


static func window_texture(character_or_id: String) -> Texture2D:
	var code := member_code(character_or_id)
	var path := String(WINDOW_PATHS.get(code, COMMON_WINDOW_PATH))
	return load(path) as Texture2D


static func intro_texture(character_or_id: String) -> Texture2D:
	var code := member_code(character_or_id)
	var path := String(INTRO_PATHS.get(code, COMMON_INTRO_PATH))
	return load(path) as Texture2D


static func send_texture(character_or_id: String) -> Texture2D:
	var code := member_code(character_or_id)
	var path := String(SEND_PATHS.get(code, COMMON_SEND_PATH))
	var region := MEMBER_SEND_REGION if not code.is_empty() else COMMON_SEND_REGION
	return _atlas_texture(path, region)


static func exit_texture(character_or_id: String) -> Texture2D:
	var code := member_code(character_or_id)
	var path := String(EXIT_PATHS.get(code, COMMON_EXIT_PATH))
	return _atlas_texture(path, EXIT_REGION)


static func _atlas_texture(path: String, region: Rect2) -> AtlasTexture:
	var texture := AtlasTexture.new()
	texture.atlas = load(path) as Texture2D
	texture.region = region
	texture.filter_clip = true
	return texture


static func accent_color(character_or_id: String) -> Color:
	var code := member_code(character_or_id)
	if MEMBER_BUBBLE_COLORS.has(code):
		return MEMBER_BUBBLE_COLORS[code]["border"] as Color
	return COMMON_BORDER


static func message_color(character_or_id: String, is_player: bool) -> Color:
	if is_player:
		return PLAYER_TEXT
	var code := member_code(character_or_id)
	if MEMBER_BUBBLE_COLORS.has(code):
		return MEMBER_BUBBLE_COLORS[code]["text"] as Color
	return COMMON_TEXT


static func author_color(character_or_id: String, is_player: bool) -> Color:
	if is_player:
		return SPEAKER_NAME_PALETTE.color_for("你")
	return SPEAKER_NAME_PALETTE.color_for(character_or_id, message_color(character_or_id, false))


static func make_bubble_style(character_or_id: String, is_player: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	var code := member_code(character_or_id)
	if is_player:
		style.bg_color = PLAYER_BACKGROUND
		style.border_color = PLAYER_BORDER
	elif MEMBER_BUBBLE_COLORS.has(code):
		style.bg_color = MEMBER_BUBBLE_COLORS[code]["background"] as Color
		style.border_color = MEMBER_BUBBLE_COLORS[code]["border"] as Color
	else:
		style.bg_color = COMMON_BACKGROUND
		style.border_color = COMMON_BORDER
	style.set_border_width_all(2)
	style.corner_radius_top_right = 20 if is_player else 0
	style.corner_radius_top_left = 0 if is_player else 20
	style.corner_radius_bottom_left = 5 if is_player else 16
	style.corner_radius_bottom_right = 16 if is_player else 5
	style.shadow_color = Color(0.31, 0.17, 0.22, 0.13)
	style.shadow_size = 5
	style.shadow_offset = Vector2(0, 2)
	style.content_margin_left = 16.0
	style.content_margin_right = 16.0
	style.content_margin_top = 10.0
	style.content_margin_bottom = 12.0
	return style

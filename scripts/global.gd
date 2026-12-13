extends Node

const DEFAULT_PLAYER_NAME := "momo"

const CHARACTER_NAMES := {
	"A": "韩叙言",
	"B": "林夏雨",
	"C": "崔昰昀",
	"D": "达米",
	"E": "宋银雨"
}

const PHASE_2_TASK_1_SCENE := "res://scenes/剧情/phase_02_task_01.tscn"
const PHASE_2_TASK_2_SCENE := "res://scenes/剧情/phase_02_task_02.tscn"

# 第二阶段由前一阶段写入的出道成员数据。现在提供 ABC 作为可玩的占位值；
# 之后的选团程序只需要覆写 debut_member_ids（例如 ["A", "D", "E"]），
# 本任务会自动换名字、像素小人和核心录音成员。
var debut_member_ids: Array[String] = ["A", "B", "C"]
var debut_member_profiles: Dictionary = {}
var phase_2_focus_member_id: String = ""

var record_music

func get_debut_member_ids() -> Array[String]:
	var result: Array[String] = []
	for raw_id in debut_member_ids:
		var character_id := String(raw_id).to_upper()
		if CHARACTER_NAMES.has(character_id) and not result.has(character_id):
			result.append(character_id)
	for fallback_id in ["A", "B", "C", "D", "E"]:
		if result.size() >= 3:
			break
		if not result.has(fallback_id):
			result.append(fallback_id)
	return result.slice(0, 3)


func get_phase_2_focus_member_id() -> String:
	var members := get_debut_member_ids()
	var requested := phase_2_focus_member_id.to_upper()
	if members.has(requested):
		return requested
	if members.has("C"):
		return "C"
	return members[0]


func start_phase_2_task_2(force_direct: bool = false) -> void:
	## 兼容旧接入点：旧代码若直接调用任务二，也会先补跑尚未完成的任务一。
	if not force_direct and not bool(GameState.flags.get("phase_02_task_01_completed", false)):
		start_phase_2()
		return
	SceneManager.change_scene(
		"PHASE02-TASK02",
		PHASE_2_TASK_2_SCENE,
		{"pattern": "fade", "speed": 0.55, "wait_time": 0.45, "color": Color("#21182B")}
	)


func start_phase_2(
	transition_speed: float = 0.55,
	transition_wait_time: float = 0.45,
	transition_color: Color = Color("#21182B")
) -> void:
	## 第二阶段标准入口：先执行任务一，完成后由任务一自动衔接任务二。
	SceneManager.change_scene(
		"PHASE02-TASK01",
		PHASE_2_TASK_1_SCENE,
		{
			"pattern": "fade",
			"speed": transition_speed,
			"wait_time": transition_wait_time,
			"color": transition_color
		}
	)


func start_phase_2_task_1(
	transition_speed: float = 0.55,
	transition_wait_time: float = 0.45,
	transition_color: Color = Color("#21182B")
) -> void:
	start_phase_2(transition_speed, transition_wait_time, transition_color)


func get_character_name(character_id: String) -> String:
	return String(CHARACTER_NAMES.get(character_id, character_id))


func resolve_character_names(text: String) -> String:
	var resolved_text := text

	for character_id in CHARACTER_NAMES:
		resolved_text = resolved_text.replace(
			"{%s}" % String(character_id),
			String(CHARACTER_NAMES[character_id])
		)

	return resolved_text


func get_player_name() -> String:
	var value := player_name.strip_edges()
	return DEFAULT_PLAYER_NAME if value.is_empty() else value


func set_player_name(value: String) -> String:
	# 姓名一经确认就写入常驻 Global；不要依赖等待信号的调用方在下一帧
	# 再赋值，否则快速切场景时后续 intro 可能先读到默认名。
	var cleaned := value.replace("\r", " ").replace("\n", " ").strip_edges()
	player_name = DEFAULT_PLAYER_NAME if cleaned.is_empty() else cleaned
	return player_name


var body_collection={
	"01":preload("res://Asset/主控/素体.png")
}

var hair_collection={
	"01":preload("res://Asset/主控/hair1.png"),
	"02":preload("res://Asset/主控/hair2.png"),
	"03":preload("res://Asset/主控/hair3.png"),
	"04":preload("res://Asset/主控/hair4.png"),
}

var face_collection={
	"01":preload("res://Asset/主控/face1.png"),
}

var decoration_collection={
	"01":null,
	"02":preload("res://Asset/主控/dec1.png"),
	"03":preload("res://Asset/主控/dec2.png"),
}

var top_collection={
	"01":preload("res://Asset/主控/top1.png"),
	"02":preload("res://Asset/主控/top2.png"),
	"03":preload("res://Asset/主控/top3.png"),
	"04":preload("res://Asset/主控/top4.png"),
}

var short_collection={
	"01":preload("res://Asset/主控/short1.png"),
	"02":preload("res://Asset/主控/short2.png"),
	"03":preload("res://Asset/主控/short3.png"),
	"04":preload("res://Asset/主控/short4.png"),
}

var bubble_sprite={
	"heart01":preload("res://Asset/officeScene/heart01.png"),
}

var office_sprite={
	"task_progress": preload("res://Asset/officeScene/circle.png")
}

# Selected values
var selected_body=""
var selected_hair=""
var selected_face=""
var selected_decoration=""
var selected_top=""
var selected_short=""

const PLAYER_PROFILE_KEY := "player_profile"


func capture_player_profile() -> Dictionary:
	return {
		"body": selected_body,
		"hair": selected_hair,
		"face": selected_face,
		"decoration": selected_decoration,
		"top": selected_top,
		"short": selected_short,
		"name": get_player_name(),
		"age": player_age,
		"team": get_debut_member_ids(),
		"profiles": debut_member_profiles.duplicate(true),
		"focus": phase_2_focus_member_id,
		"lineup": list.duplicate(),
		"reason": player_reason,
		"hired": interview_hired,
		"boss_reply": boss_ai_reply,
	}


func restore_player_profile(profile: Dictionary) -> void:
	if profile.is_empty():
		return
	selected_body = _valid_collection_key(profile.get("body", selected_body), body_collection, selected_body)
	selected_hair = _valid_collection_key(profile.get("hair", selected_hair), hair_collection, selected_hair)
	selected_face = _valid_collection_key(profile.get("face", selected_face), face_collection, selected_face)
	selected_decoration = _valid_collection_key(
		profile.get("decoration", selected_decoration),
		decoration_collection,
		selected_decoration
	)
	selected_top = _valid_collection_key(profile.get("top", selected_top), top_collection, selected_top)
	selected_short = _valid_collection_key(profile.get("short", selected_short), short_collection, selected_short)
	set_player_name(String(profile.get("name", player_name)))
	player_age = int(profile.get("age", player_age))
	if profile.get("team") is Array:
		debut_member_ids.assign(profile.team)
		debut_member_ids = get_debut_member_ids()
	if profile.get("lineup") is Array:
		list.assign(profile.lineup)
	debut_member_profiles = profile.get("profiles", {}).duplicate(true)
	phase_2_focus_member_id = str(profile.get("focus", ""))
	player_reason = str(profile.get("reason", ""))
	interview_hired = bool(profile.get("hired", true))
	boss_ai_reply = str(profile.get("boss_reply", ""))


func _valid_collection_key(value: Variant, collection: Dictionary, fallback: String) -> String:
	var key := String(value)
	return key if collection.has(key) else fallback


var player_name := DEFAULT_PLAYER_NAME
var player_age:int=0

#player log
## interview
var player_reason: String = ""
var boss_ai_reply: String = ""
# 仅供本次运行中的 interview -> offer 场景传递，不接入 SaveManager。
var interview_hired: bool = true

#可能出道的三人
var list: Array[String] = ["成员1", "成员2", "成员3"]


func reset_career() -> void:
	for part in ["body", "hair", "face", "top", "short", "decoration"]:
		set("selected_" + part, "")
	restore_player_profile({"name": DEFAULT_PLAYER_NAME, "age": 0, "team": ["A","B","C"], "lineup": ["成员1","成员2","成员3"]})

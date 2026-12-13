extends Control

const SPEAKER_NAME_PALETTE := preload("res://scripts/ui/speaker_name_palette.gd")
const CINEMATIC_WIPE := preload("res://scripts/ui/cinematic_wipe.gd")

## 正式剧情·上班第一天。
## 设计分辨率：1152 × 648。办公室小游戏切出时保存续播标记，结算后回到本场景。

signal continue_requested
signal office_launch_requested
#signal advance_requested

@export_range(0.005, 0.12, 0.005) var type_speed := 0.026
@export_range(36, 120, 1) var narration_page_length := 76
@export_range(30, 100, 1) var dialogue_page_length := 62

const OFFICE_SCENE := "res://scenes/office/office_main_v2.tscn"
const NEXT_INTERACTION_SCENE := "res://scenes/剧情/day_01_interact.tscn"
const RESUME_META := &"day_01_resume_after_office"
const TASK_PANEL_TEXTURE := preload("res://Asset/phase_02/ui/大任务栏.png")
const TASK_PANEL_SIZE := Vector2(1152.0, 648.0)
const TASK_LARGE_POSITION := Vector2(-15.5, 25.0)
const TASK_SMALL_POSITION := Vector2(-151.0, 36.0)
const TASK_SMALL_SCALE := 0.45
const BACKGROUNDS := {
	"commute": preload("res://Asset/background/day_01/地铁早高峰.jpeg"),
	"office": preload("res://Asset/background/day_01/办公室.jpeg"),
	"desk": preload("res://Asset/background/day_01/工位第一视角.jpeg"),
	"corridor15": preload("res://Asset/background/day_01/15层走廊.png"),
	"practice": preload("res://Asset/background/day_01/大练习室.png"),
	"practice_1": preload("res://Asset/background/day_01/练习室1.png"),
	"practice_2": preload("res://Asset/background/day_01/练习室2.png"),
	"practice_3": preload("res://Asset/background/day_01/练习室3.png"),
	"office_jiang":preload("res://Asset/background/intro_list/office.jpeg"),
}

const PRE_OFFICE_STORY := [
	{"kind": "background", "target": "commute", "location": "地铁", "time": "08:18"},
	{"kind": "narration", "text": "次日，迎着朝阳，涌入地铁的人潮，你来到了公司。"},
	{"kind": "background", "target": "office", "location": "19层  ·  艺人经纪部", "time": "08:50"},
	{"kind": "narration", "text": "你提前十分钟来到十九层艺人经纪部。"},
	{"kind": "narration", "text": "工区已经亮起了灯。电脑陆续开机，打印机吐出一页页文件，电话铃声和键盘敲击声此起彼伏。"},
	{"kind": "background", "target": "desk", "location": "工位", "time": "08:53"},
	{"kind": "narration", "text": "你按照人事短信的指引找到自己的工位，把包放下。办公室里的人已经各自投入了工作。"},
	{"kind": "narration", "text": "你原以为，像姜恩彩这样的资深经纪人，总会姗姗来迟。"},
	{"kind": "clock", "time": "09:00"},
	{"kind": "event", "name": "heels"},
	{"kind": "narration", "text": "[color=#ED5FA8]九点整[/color]，高跟鞋落在地面的声音准时停在工区门口。"},
	{"kind": "narration", "text": "姜恩彩一身利落的职业装，手里拿着平板，一边翻看当天的行程，一边径直朝你招手。"},	
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "来。"},
	
	{"kind": "background", "target": "office_jiang", "location": "姜恩彩办公室", "time": "09:02"},
	{"kind": "narration", "text": "你跟着姜恩彩进入她的办公室。"},
	{"kind": "narration", "text": "百叶窗开了一半，晨光落在桌角，桌面上累着高高的文件。她示意你关门和落座。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "昨天发你的成员资料，看了吗？"},
	{"kind": "dialogue", "speaker": "你", "text": "看了"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "嗯。不过从现在开始，我希望你把这些印象都放一放。官方的资料只是能力的基本评估，所谓的初印象也都是表象。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "练习生们，尤其是能走到出道组的，至少都学会了怎么在工作人员面前做个好孩子。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "他们这批刚被提上来做出道预备役，我之前和他们没有什么私下接触。"},
	{"kind": "dialogue", "speaker": "你", "text": "好的...所以，您是希望我对他们重新进行一份评估？"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "对。我要知道他们私下是什么样的人。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "谁脾气大，谁心思重，谁嘴上没把门，谁容易被人一哄就跟着走。谁太想红，谁其实没那么想红。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "总之，提前做好性格的风险评估，毕竟等出了事再认识自己的艺人，就太晚了。"},
	{"kind": "dialogue", "speaker": "你", "text": "明白..."},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "你刚进公司，跟他们年纪也近。有事没事多观察，多聊聊。尤其可以聊聊对出道的想法。到底为什么想出道？"},
	{"kind": "dialogue", "speaker": "你", "text": "好的..."},
	{"kind": "narration", "text": "姜恩彩像是看出了你眼神中的疑惑。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "唱跳梦想，渴望舞台——谁都会这么说。这些话没有错，也当然很好听。 但人真正想要的东西，通常没那么漂亮。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "有人就是想红，想赚钱，想万众瞩目。有人熬了太多年，不出道的话，甚至不知道自己还能去做什么。世界就是这么现实。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "所以你要知道，他们真正想要的是什么。知道欲望，才知道怎么管理。"},
	{"kind": "narration", "text": "你愣了一下。这话说得太直白，你一时间不知道怎么回应。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "放聪明点，别把“我要套话”这四个字明晃晃映脑门上。好了，就这件事。你跟我出去吧，我介绍你给大家认识。"},
	{"kind": "now_task"},
	
	{"kind": "background", "target": "office", "location": "19层·艺人经纪部", "time": "09:15"},
	{"kind": "narration", "text": "你跟着她走到办公区中央。四周的交谈声渐渐停了下来，大家的目光汇集在你们身上。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "这是{player_name}，新来的经纪助理。以后有事直接找她，她也得尽快把流程摸熟。"},
	{"kind": "event", "name": "applause"},
	{"kind": "narration", "text": "话音落下，办公室里响起一阵掌声。有人笑着朝你点头，也有人举起手里的咖啡示意欢迎。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "帮我带杯咖啡。双份浓缩，燕麦奶，不要糖，不要冰。"},
	{"kind": "narration", "text": "你在心里默念了一遍，正准备掏出手机记下，一阵办公椅滚轮滑过地板的声音停在身旁。"},
	{"kind": "narration", "text": "一个穿着黄衬衫的女生探出半个身子，笑着举了举手。你认出她正是昨天在电梯里匆忙有过一面之缘的女生。"},
	{"kind": "dialogue", "speaker": "崔艺珍", "text": "恩彩姐，新人先借我一下。"},
	{"kind": "dialogue", "speaker": "崔艺珍", "text": "楼下刚到一批快递，是品牌方寄来的活动服装，数量不少，跟我去签收一下。"},
	{"kind": "dialogue", "speaker": "崔艺珍", "text": "之后这个活动的快递会陆续送到，都交给你对接。回来我再带你过一遍办公录入系统、打印流程和共享盘。"},
	{"kind": "narration", "text": "姜恩彩没有异议，只摆了摆手。你的经纪助理生涯，就这样毫无预兆地开始了。"},
	{"kind": "narration", "text": "不出十分钟，你就意识到在艺人经纪部，新人的岗位职责只有一句话——哪里缺人，哪里搬的砖！"},
	{"kind": "office_game"}
]

const POST_OFFICE_STORY := [
	{"kind": "background", "target": "desk", "location": "你的工位", "time": "10:12"},
	{"kind": "narration", "text": "等手边最后一份文件提交完成，你长长呼出一口气，下意识瞥了一眼电脑右下角的时间。"},
	{"kind": "event", "name": "time_alarm"},
	{"kind": "narration", "text": "10:12。"},
	{"kind": "narration", "text": "你怔了一下，还没等这口气喘匀，想起了成员们10:30开始的集训。"},
	{"kind": "event", "name": "rush_out"},
	{"kind": "narration", "text": "你抓起桌上的工作平板，快步冲向电梯。"},
	{"kind": "background", "target": "corridor15", "location": "15层  ·  练习区", "time": "10:24"},
	{"kind": "narration", "text": "……十五层。"},
	{"kind": "narration", "text": "你穿过简洁的走廊，循着「练习室」指示牌加快脚步。"},
	{"kind": "background", "target": "practice", "location": "15层  ·  舞蹈练习室", "time": "10:28"},
	{"kind": "narration", "text": "你推开练习室的门。"},
	{"kind": "narration", "text": "镜墙映出整间训练室，音响里流淌着节奏鲜明的伴奏，成员们正三三两两活动着肩颈和手腕。"},
	{"kind": "background", "target": "practice_1"},
	{"kind": "narration", "text": "听见开门声，几个人先后回过头，跟你打招呼。"},
	{"kind": "narration", "text": "今天早上是舞蹈集训。"},
	{"kind": "clock", "time": "10:30"},
	{"kind": "background", "target": "practice_2"},
	{"kind": "narration", "text": "10:30，音乐准时响起，训练开始。"},
	{"kind": "narration", "text": "没有妆造，没有灯光，没有剪辑。站在舞台之外观看练习，和隔着屏幕看爱豆演出，是完全不同的感受。"},
	{"kind": "narration", "text": "身体随着节奏舒展、发力、收束，汗水很快沿着额角滑落，浸深了训练服的布料。镜子里，同一个动作被重复了一遍又一遍。"},
	{"kind": "clock", "time": "12:00"},
	{"kind": "background", "target": "practice_3"},
	{"kind": "narration", "text": "午间12点，上午的训练结束了。"},
	{"kind": "narration", "text": "练习室里只剩下急促的呼吸声。成员们三三两两散开，有人撑着膝盖缓缓调整呼吸，有人拧开水瓶一口气喝掉大半瓶。"},
	{"kind": "narration", "text": "还有人直接坐在地板上，仰头靠着镜墙，把额前被汗水浸湿的碎发拨到脑后。空调不停送着冷风，空气里却依旧带着运动后的热意。"},
	{"kind": "narration", "text": "老师低头翻着记录本，不时点出刚才训练里的几个细节。成员们一边听，一边默默把动作重新过上一遍。"},
	{"kind": "narration", "text": "你低头看了一眼手里的平板。短短一个上午，记录下来的内容已经填满了好几页。"},
	{"kind": "narration", "text": "训练表现、动作偏差、老师反馈，还有中途穿插处理的消息和电话笔记……"},
	{"kind": "narration", "text": "总之，午休时间到了。你先去食堂饱餐一顿。"},
	{"kind": "background", "target": "office", "location": "19层·艺人经纪部", "time": "12:47"},
	{"kind": "narration", "text": "回到19楼准备小憩，人还没坐下，你突然想起上午还没处理完的快递，便又匆匆下楼。"},
	{"kind": "ending"}
]

@onready var world: Control = $World
@onready var background_current: TextureRect = $World/BackgroundCurrent
@onready var background_next: TextureRect = $World/BackgroundNext
@onready var mood_overlay: ColorRect = $World/MoodOverlay
@onready var portraits: Control = $World/Portraits
@onready var narration_box: TextureRect = $World/NarrationBox
@onready var narration_body: RichTextLabel = $World/NarrationBox/Body
@onready var dialogue_box: TextureRect = $World/DialogueBox
@onready var dialogue_speaker: Label = $World/DialogueBox/Speaker
@onready var dialogue_body: RichTextLabel = $World/DialogueBox/Body
@onready var location_hud: Panel = $World/LocationHUD
@onready var location_label: Label = $World/LocationHUD/Location
@onready var clock_label: Label = $World/LocationHUD/Clock
@onready var continue_hint: Label = $World/ContinueHint
@onready var center_beat: Label = $World/CenterBeat
@onready var office_launch: Control = $OfficeLaunch
@onready var task_launch = $World/NowTask/TaskLaunch
@onready var task_launch_card = $World/NowTask/TaskLaunch/Card
@onready var task_launch_back = $World/NowTask/TaskLaunch/Backdrop
@onready var office_launch_card: Panel = $OfficeLaunch/Card
@onready var ending_stage: Control = $EndingStage
@onready var transition_veil: ColorRect = $TransitionVeil
@onready var ui_sfx: AudioStreamPlayer = $UISfx

var is_typing := false
var skip_typing := false
var waiting_for_continue := false
var input_locked := true
var current_text := ""
var current_background := "commute"
var current_portrait := ""
var portrait_rest_positions: Dictionary = {}
var portrait_rest_scales: Dictionary = {}


func _ready() -> void:
	_configure_task_ui()
	_configure_initial_state()
	call_deferred("_start_story")
	#advance_requested.connect(_on_advance)


func _configure_initial_state() -> void:
	_cache_portrait_transforms()
	var returning_from_office := get_tree().has_meta(RESUME_META)
	current_background = "desk" if returning_from_office else "commute"
	background_current.texture = BACKGROUNDS[current_background]
	background_current.modulate = Color.WHITE
	background_next.modulate = Color(1, 1, 1, 0)
	if returning_from_office:
		location_label.text = "19层  ·  你的工位"
		clock_label.text = "10:12"
	
	narration_box.hide()
	dialogue_box.hide()
	continue_hint.hide()
	center_beat.hide()
	office_launch.hide()
	task_launch.hide()
	ending_stage.hide()
	transition_veil.color = Color(0.965, 0.955, 0.98, 1)
	_hide_all_portraits()


func _configure_task_ui() -> void:
	# 场景中旧 Card 只保留为容器；任务栏视觉统一使用阶段二的大任务栏贴图。
	task_launch_card.position = TASK_LARGE_POSITION
	task_launch_card.size = TASK_PANEL_SIZE
	task_launch_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if task_launch_card is Panel:
		(task_launch_card as Panel).add_theme_stylebox_override(
			"panel",
			StyleBoxEmpty.new()
		)

	var artwork := task_launch_card.get_node_or_null("大任务栏美术") as TextureRect
	if artwork == null:
		artwork = TextureRect.new()
		artwork.name = "大任务栏美术"
		artwork.mouse_filter = Control.MOUSE_FILTER_IGNORE
		artwork.texture = TASK_PANEL_TEXTURE
		artwork.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		artwork.position = Vector2.ZERO
		artwork.size = TASK_PANEL_SIZE
		task_launch_card.add_child(artwork)
		task_launch_card.move_child(artwork, 0)

	var eyebrow := task_launch_card.get_node_or_null("Eyebrow") as Label
	var title := task_launch_card.get_node_or_null("Title") as Label
	var description := task_launch_card.get_node_or_null("Description") as Label
	if eyebrow != null:
		eyebrow.position = Vector2(390.0, 172.0)
		eyebrow.size = Vector2(402.0, 26.0)
		eyebrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		eyebrow.add_theme_color_override("font_color", Color("af5284"))
		eyebrow.add_theme_font_size_override("font_size", 14)
	if title != null:
		title.position = Vector2(390.0, 205.0)
		title.size = Vector2(402.0, 41.0)
		title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title.add_theme_font_size_override("font_size", 24)
	if description != null:
		description.position = Vector2(410.0, 261.0)
		description.size = Vector2(362.0, 149.0)
		description.mouse_filter = Control.MOUSE_FILTER_IGNORE
		description.add_theme_font_size_override("font_size", 17)
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		description.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		description.text = "任务目标：\n1. 收集能够反映成员性格的事件，留意潜在性格风险\n2. 了解每位成员对「出道」的真实想法\n3. 需向姜恩彩最终汇报"

	var old_close := task_launch_card.get_node_or_null("ColseButton") as Control
	if old_close != null:
		old_close.hide()
		old_close.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _start_story() -> void:
	await _opening_fade()
	input_locked = false
	if get_tree().has_meta(RESUME_META):
		get_tree().remove_meta(RESUME_META)
		await _run_story(POST_OFFICE_STORY)
	else:
		await _run_story(PRE_OFFICE_STORY)


func _opening_fade() -> void:
	# 避免和 intro_03 的晨光横向揭幕叠成两次连续淡入。
	if SceneManager.is_transitioning:
		transition_veil.color.a = 0.0
		await SceneManager.transition_finished
		transition_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(transition_veil, "color:a", 0.0, 0.75)
	await tween.finished
	transition_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _run_story(story: Array) -> void:
	for beat_index in range(story.size()):
		var beat = story[beat_index]
		match String(beat.get("kind", "")):
			"background":
				await _switch_background(
					String(beat.get("target", "office")),
					String(beat.get("location", "")),
					String(beat.get("time", ""))
				)
			"narration":
				await _show_narration(_resolve_text(String(beat.get("text", ""))))
			"dialogue":
				var speaker := String(beat.get("speaker", ""))
				var keep_portrait_for_next := false
				if beat_index + 1 < story.size():
					var next_beat = story[beat_index + 1]
					keep_portrait_for_next = (
						String(next_beat.get("kind", "")) == "dialogue"
						and String(next_beat.get("speaker", "")) == speaker
					)
				await _show_dialogue(
					speaker,
					_resolve_text(String(beat.get("text", ""))),
					keep_portrait_for_next
				)
			"clock":
				await _set_clock(String(beat.get("time", "")), true)
			"event":
				await _play_event(String(beat.get("name", "")))
			"now_task":
				await _open_now_task()
			"office_game":
				await _open_office_system()
				return
			"ending":
				await _show_ending()
				return


func _switch_background(target: String, location: String, time_text: String) -> void:
	if not BACKGROUNDS.has(target):
		push_warning("day_01 未知背景：%s" % target)
		return
	var previous_input_lock := input_locked
	input_locked = true
	_hide_text_ui()
	_hide_all_portraits()
	if target != current_background:
		var source := current_background
		if source == "commute" and target == "office":
			_commit_background_swap(target)
		elif _is_practice_background(source) and _is_practice_background(target):
			await _crossfade_background(target)
		elif _uses_wipe_location_cut(source, target):
			await CINEMATIC_WIPE.wipe_swap(
				self,
				Callable(self, "_commit_background_swap").bind(target),
				_location_wipe_options(source, target)
			)
		else:
			await _push_background(source, target)
	if not location.is_empty():
		await _set_location(location)
	if not time_text.is_empty():
		await _set_clock(time_text, false)
	input_locked = previous_input_lock


func _uses_wipe_location_cut(source: String, target: String) -> bool:
	return (
		(source == "desk" and target == "corridor15")
		or (_is_practice_background(source) and target == "office")
	)


func _is_practice_background(target: String) -> bool:
	return target == "practice" or target.begins_with("practice_")


func _location_wipe_options(source: String, target: String) -> Dictionary:
	var options := {
		"color": Color("#17131F"),
		"direction": 1.0,
		"slant": 0.10,
		"softness": 0.026,
		"cover_time": 0.44,
		"reveal_time": 0.40,
	}
	if source == "desk" and target == "corridor15":
		options["color"] = Color("#101824")
		options["direction"] = -1.0
		options["slant"] = -0.08
	elif _is_practice_background(source) and target == "office":
		options["color"] = Color("#241724")
		options["direction"] = -1.0
	return options


func _commit_background_swap(target: String) -> void:
	background_current.texture = BACKGROUNDS[target]
	background_current.position = Vector2.ZERO
	background_current.scale = Vector2.ONE
	background_current.rotation = 0.0
	background_current.modulate = Color.WHITE
	background_next.position = Vector2.ZERO
	background_next.scale = Vector2.ONE
	background_next.rotation = 0.0
	background_next.modulate = Color(1, 1, 1, 0)
	current_background = target


func _crossfade_background(target: String) -> void:
	background_next.texture = BACKGROUNDS[target]
	background_next.show()
	background_next.position = Vector2.ZERO
	background_next.pivot_offset = background_next.size * 0.5
	background_next.scale = Vector2.ONE * 1.008
	background_next.rotation = 0.0
	background_next.modulate = Color(1, 1, 1, 0)

	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(background_next, "modulate:a", 1.0, 0.34)
	tween.tween_property(background_next, "scale", Vector2.ONE, 0.46)
	tween.tween_property(background_current, "modulate:a", 0.0, 0.34)
	await tween.finished
	_commit_background_swap(target)


func _push_background(source: String, target: String) -> void:
	var direction := Vector2(42.0, 0.0)
	if source == "office" and target == "desk":
		direction = Vector2(30.0, 12.0)
	elif target == "office_jiang":
		direction = Vector2(-36.0, 0.0)
	elif source == "office_jiang" and target == "office":
		direction = Vector2(36.0, 0.0)
	elif source == "corridor15" and target == "practice":
		direction = Vector2(54.0, 0.0)

	background_current.position = Vector2.ZERO
	background_current.pivot_offset = background_current.size * 0.5
	background_current.scale = Vector2.ONE * 1.02
	background_next.texture = BACKGROUNDS[target]
	background_next.show()
	background_next.position = direction
	background_next.pivot_offset = background_next.size * 0.5
	background_next.scale = Vector2.ONE * 1.055
	background_next.rotation = signf(direction.x) * 0.0025
	background_next.modulate = Color(1, 1, 1, 0.08)

	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tween.tween_property(background_next, "position", Vector2.ZERO, 0.72)
	tween.tween_property(background_next, "scale", Vector2.ONE, 0.90)
	tween.tween_property(background_next, "rotation", 0.0, 0.72)
	tween.tween_property(background_next, "modulate:a", 1.0, 0.38)
	tween.tween_property(background_current, "position", -direction * 0.48, 0.72)
	tween.tween_property(background_current, "scale", Vector2.ONE * 1.045, 0.72)
	tween.tween_property(background_current, "modulate:a", 0.0, 0.46)

	var light_pass := create_tween()
	light_pass.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	light_pass.tween_property(mood_overlay, "color:a", 0.12, 0.22)
	light_pass.tween_property(mood_overlay, "color:a", 0.0, 0.34)
	await tween.finished

	background_current.texture = background_next.texture
	background_current.position = Vector2.ZERO
	background_current.scale = Vector2.ONE
	background_current.rotation = 0.0
	background_current.modulate = Color.WHITE
	background_next.position = Vector2.ZERO
	background_next.scale = Vector2.ONE
	background_next.rotation = 0.0
	background_next.modulate = Color(1, 1, 1, 0)
	current_background = target


func _set_location(value: String) -> void:
	location_label.text = value
	location_hud.show()
	location_hud.modulate.a = 0.0
	location_hud.position.y = 22.0
	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(location_hud, "modulate:a", 1.0, 0.34)
	tween.tween_property(location_hud, "position:y", 30.0, 0.42)
	await tween.finished


func _set_clock(value: String, pulse: bool) -> void:
	clock_label.text = value
	if not pulse:
		return
	clock_label.pivot_offset = clock_label.size * 0.5
	clock_label.modulate = Color("#FB6EC6")
	clock_label.scale = Vector2.ONE * 1.18
	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(clock_label, "scale", Vector2.ONE, 0.34)
	tween.tween_property(clock_label, "modulate", Color.WHITE, 0.46)
	await tween.finished


func _show_narration(text: String) -> void:
	_hide_all_portraits()
	dialogue_box.hide()
	dialogue_body.text = ""
	narration_body.text = ""
	for page in _paginate(text, narration_page_length):
		narration_box.show()
		narration_box.modulate.a = 1.0
		await _type_into(narration_body, page)
		await _wait_for_continue()
	narration_box.hide()
	narration_body.text = ""


func _show_dialogue(
	speaker: String,
	text: String,
	keep_portrait_for_next: bool = false
) -> void:
	narration_box.hide()
	narration_body.text = ""
	dialogue_body.text = ""
	dialogue_box.show()
	dialogue_speaker.text = speaker
	dialogue_speaker.add_theme_color_override(
			"font_color",
			_speaker_color(speaker)
		)
	dialogue_speaker.show()
	# 同一个人连续说话时，上一句已经保留了立绘；这里只换文字，
	# 不重复执行入场位移，也不重置用户在场景中手调的位置和缩放。
	if current_portrait != speaker:
		await _show_portrait(speaker)
	for page in _paginate(text, dialogue_page_length):
		await _type_into(dialogue_body, page)
		await _wait_for_continue()
	dialogue_body.text = ""
	if keep_portrait_for_next:
		return
	dialogue_box.hide()
	_hide_all_portraits()

func _speaker_color(speaker: String) -> Color:
	return SPEAKER_NAME_PALETTE.color_for(speaker)

func _type_into(label: RichTextLabel, text: String) -> void:
	current_text = text
	label.text = text
	label.visible_characters = 0
	label.modulate.a = 0.72
	is_typing = true
	skip_typing = false
	var fade := create_tween()
	fade.tween_property(label, "modulate:a", 1.0, 0.16)
	# 使用可见字符数做打字机，BBCode 颜色标签不会被逐字截断或显示出来。
	var character_count := label.get_total_character_count()
	for index in range(character_count):
		if skip_typing:
			break
		label.visible_characters = index + 1
		await get_tree().create_timer(type_speed).timeout
	label.visible_characters = -1
	is_typing = false
	skip_typing = false
	current_text = ""


func _wait_for_continue() -> void:
	waiting_for_continue = true
	continue_hint.show()
	continue_hint.modulate.a = 0.52
	var pulse := create_tween().set_loops()
	pulse.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pulse.tween_property(continue_hint, "modulate:a", 1.0, 0.58)
	pulse.tween_property(continue_hint, "modulate:a", 0.52, 0.58)
	await continue_requested
	pulse.kill()
	waiting_for_continue = false
	continue_hint.hide()


func _show_portrait(speaker: String) -> void:
	_hide_all_portraits()
	var portrait := portraits.get_node_or_null(speaker) as TextureRect
	if portrait == null:
		return
	current_portrait = speaker
	var rest_position := _portrait_rest_position(portrait)
	portrait.show()
	portrait.position = rest_position
	portrait.scale = _portrait_rest_scale(portrait)
	# 姜恩彩沿用 intro_03 的稳定立绘表现：直接落在固定位置，
	# 不因每次重新发言而重复播放横向滑入。
	if speaker == "姜恩彩":
		portrait.modulate = Color.WHITE
		return
	portrait.modulate.a = 0.0
	portrait.position = rest_position + Vector2(18.0, 0.0)
	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(portrait, "modulate:a", 1.0, 0.28)
	tween.tween_property(portrait, "position", rest_position, 0.38)
	await tween.finished


func _cache_portrait_transforms() -> void:
	portrait_rest_positions.clear()
	portrait_rest_scales.clear()
	for child in portraits.get_children():
		if child is Control:
			var portrait := child as Control
			portrait_rest_positions[String(portrait.name)] = portrait.position
			portrait_rest_scales[String(portrait.name)] = portrait.scale


func _portrait_rest_position(portrait: Control) -> Vector2:
	return portrait_rest_positions.get(String(portrait.name), portrait.position) as Vector2


func _portrait_rest_scale(portrait: Control) -> Vector2:
	return portrait_rest_scales.get(String(portrait.name), portrait.scale) as Vector2


func _hide_all_portraits() -> void:
	for child in portraits.get_children():
		if child is Control:
			var portrait := child as Control
			portrait.hide()
			portrait.modulate = Color.WHITE
			portrait.position = _portrait_rest_position(portrait)
			portrait.scale = _portrait_rest_scale(portrait)
	current_portrait = ""


func _play_event(name: String) -> void:
	match name:
		"heels":
			await _heels_entrance()
		"applause":
			await _applause_burst()
		"time_alarm":
			await _time_alarm()
		"rush_out":
			await _rush_out()


func _heels_entrance() -> void:
	# 姜恩彩在真正开口时才显示立绘。
	_hide_all_portraits()


func _applause_burst() -> void:
	for index in range(10):
		var label := Label.new()
		label.text = "◇"
		label.position = Vector2(160 + index * 88, 340 + (index % 3) * 12)
		label.add_theme_font_size_override("font_size", 22)
		label.add_theme_color_override(
			"font_color",
			Color("#FB6EC6") if index % 2 == 0 else Color("#8EDDEB")
		)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		world.add_child(label)
		var tween := create_tween().set_parallel(true)
		tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(label, "position:y", label.position.y - 72.0, 0.62).set_delay(index * 0.025)
		tween.tween_property(label, "modulate:a", 0.0, 0.62).set_delay(index * 0.025)
		tween.finished.connect(label.queue_free)
	await get_tree().create_timer(0.72).timeout


func _time_alarm() -> void:
	await _set_clock("10:12", true)
	center_beat.text = "10:12"
	center_beat.show()
	center_beat.modulate.a = 0.0
	center_beat.scale = Vector2.ONE * 0.72
	center_beat.pivot_offset = center_beat.size * 0.5
	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(center_beat, "modulate:a", 1.0, 0.18)
	tween.tween_property(center_beat, "scale", Vector2.ONE, 0.34)
	tween.chain().tween_interval(0.32)
	tween.chain().tween_property(center_beat, "modulate:a", 0.0, 0.22)
	await tween.finished
	center_beat.hide()


func _rush_out() -> void:
	var origin := world.position
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(world, "position", origin + Vector2(-7, 0), 0.045)
	tween.tween_property(world, "position", origin + Vector2(5, 0), 0.055)
	tween.tween_property(world, "position", origin, 0.08)
	await tween.finished

func _open_office_system() -> void:
	_hide_text_ui()
	_hide_all_portraits()
	input_locked = true
	office_launch.show()
	office_launch.modulate.a = 0.0
	office_launch_card.position.y = 184.0
	office_launch_card.scale = Vector2.ONE * 0.93
	office_launch_card.pivot_offset = office_launch_card.size * 0.5
	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(office_launch, "modulate:a", 1.0, 0.28)
	tween.tween_property(office_launch_card, "position:y", 198.0, 0.38)
	tween.tween_property(office_launch_card, "scale", Vector2.ONE, 0.38)
	await tween.finished
	await office_launch_requested
	get_tree().set_meta(RESUME_META, true)
	SceneManager.change_scene(
		"DAY01-OFFICE",
		OFFICE_SCENE,
		{
			"pattern": "diagonal",
			"speed": 0.86,
			"wait_time": 0.08,
			"color": Color("#101521")
		}
	)

func _open_now_task() -> void:
	_hide_text_ui()
	_hide_all_portraits()
	input_locked = true
	task_launch.z_index = 800
	task_launch.mouse_filter = Control.MOUSE_FILTER_STOP
	task_launch.position = Vector2.ZERO
	task_launch.scale = Vector2.ONE
	task_launch_back.show()
	task_launch_back.color.a = 0.58
	task_launch.show()
	task_launch.modulate = Color(1, 1, 1, 0)
	task_launch_card.position = TASK_LARGE_POSITION + Vector2(0.0, 14.0)
	task_launch_card.scale = Vector2.ONE * 0.94
	task_launch_card.pivot_offset = task_launch_card.size * 0.5
	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(task_launch, "modulate:a", 1.0, 0.28)
	tween.tween_property(task_launch_card, "position", TASK_LARGE_POSITION, 0.38)
	tween.tween_property(task_launch_card, "scale", Vector2.ONE, 0.38)
	await tween.finished
	input_locked = false
	await _wait_for_continue()
	input_locked = true
	await _collapse_now_task()
	input_locked = false


func _collapse_now_task() -> void:
	# 缩放阶段改用左上角作为原点，确保任务栏准确落在系统提示框下方。
	task_launch_card.pivot_offset = Vector2.ZERO
	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(task_launch_back, "color:a", 0.0, 0.20)
	tween.tween_property(task_launch_card, "position", TASK_SMALL_POSITION, 0.58)
	tween.tween_property(
		task_launch_card,
		"scale",
		Vector2.ONE * TASK_SMALL_SCALE,
		0.58
	)
	await tween.finished
	task_launch_back.hide()
	task_launch.z_index = 115
	task_launch.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _show_ending() -> void:
	_hide_text_ui()
	_hide_all_portraits()
	input_locked = true
	# 本段剧情直接衔接下一场，不显示额外结束卡。
	ending_stage.hide()
	SceneManager.change_scene(
		"DAY01-A",
		NEXT_INTERACTION_SCENE,
		{
			"pattern": "radial",
			"speed": 0.90,
			"wait_time": 0.06,
			"color": Color("#F3EAF4")
		}
	)
	MusicManager.change_music("interaction",4)


func _hide_text_ui() -> void:
	narration_box.hide()
	dialogue_box.hide()
	narration_body.text = ""
	dialogue_body.text = ""
	continue_hint.hide()


func _resolve_text(text: String) -> String:
	return Global.resolve_character_names(text.replace("{player_name}", Global.get_player_name()))


func _paginate(text: String, preferred_length: int) -> Array[String]:
	var pages: Array[String] = []
	var current := ""
	var soft_breaks := "，、；："
	var hard_breaks := "。！？!?…"
	var soft_limit := maxi(preferred_length - 16, 20)
	var hard_limit := preferred_length + 20
	for character in text:
		current += character
		var soft := current.length() >= soft_limit and soft_breaks.contains(character)
		var hard := current.length() >= preferred_length and hard_breaks.contains(character)
		if soft or hard or current.length() >= hard_limit:
			pages.append(current.strip_edges())
			current = ""
	if not current.strip_edges().is_empty():
		pages.append(current.strip_edges())
	return pages


func _input(event: InputEvent) -> void:
	if input_locked or office_launch.visible or ending_stage.visible:
		return
	var pressed_continue := false
	if event is InputEventMouseButton:
		pressed_continue = event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventKey:
		pressed_continue = event.pressed and not event.echo and event.keycode == KEY_SPACE
	if not pressed_continue:
		return
	get_viewport().set_input_as_handled()
	if is_typing:
		skip_typing = true
		return
	if waiting_for_continue:
		continue_requested.emit()


func _on_office_launch_pressed() -> void:
	ui_sfx.play()
	office_launch_requested.emit()

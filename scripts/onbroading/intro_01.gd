extends Control

const SPEAKER_NAME_PALETTE := preload("res://scripts/ui/speaker_name_palette.gd")
const CONTINUE_HINT_STYLE := preload("res://scripts/ui/continue_hint_style.gd")


# =========================
# 基础参数
# =========================

const TYPE_SPEED: float = 0.028
const NARRATION_PAGE_LENGTH: int = 82
const DIALOGUE_PAGE_LENGTH: int = 68

# 对话框原图和场景中的文字坐标都以 1152×648 为基准。
# 保持这套 UI 作为一个整体等比缩放，避免宽屏/高屏下边框和文字各自漂移。
const REFERENCE_SIZE := Vector2(1152.0, 648.0)
const HINT_POSITION := Vector2(666.0, 576.0)
const HINT_SIZE := Vector2(244.0, 27.0)

const AMBIENCE_VOLUME_DB: float = -15.0
const AMBIENCE_SILENT_DB: float = -30.0

# 两遍环境音重叠的时间。
const AMBIENCE_CROSSFADE_TIME: float = 2.0

# ac_hum 从17.2秒开始播放下一遍。
# 旧声音会在大约18秒时完全停止。
const CORRIDOR_LOOP_RESTART_AT: float = 21


# =========================
# 声音资源
# =========================

const CORRIDOR_AMBIENCE: AudioStream = preload(
	"res://Temp_Asset/Sound_intro01/ac_hum.mp3"
)

const ELEVATOR_AMBIENCE: AudioStream = preload(
	"res://Temp_Asset/Sound_intro01/elevator_ambience.mp3"
)

const HEELS_SOUND: AudioStream = preload(
	"res://Temp_Asset/Sound_intro01/high_heels_tiles2.mp3"
)

const ELEVATOR_DING: AudioStream = preload(
	"res://Temp_Asset/Sound_intro01/elevator_ding1.mp3"
)

const CART_SOUND: AudioStream = preload(
	"res://Temp_Asset/Sound_intro01/rolling_suitcase.mp3"
)


# =========================
# 节点
# =========================

@onready var world: Control = $World

@onready var corridor_background: TextureRect = (
	$World/BackgroundRoot/CorridorBackground
)

@onready var elevator_background: TextureRect = (
	$World/BackgroundRoot/ElevatorBackground
)

@onready var old_manager: TextureRect = (
	$"World/SpeakerPortraitRoot/姜恩彩"
)

@onready var dialogue_box: TextureRect = $World/DialogueBox

@onready var speaker_label: Label = (
	$World/DialogueBox/Speaker
)

@onready var body_label: RichTextLabel = (
	$World/DialogueBox/Body
)

@onready var narration_box: TextureRect = $World/NarrationBox

@onready var narration_body: RichTextLabel = (
	$World/NarrationBox/Body
)

@onready var speaker_portrait_root: Control = (
	$World/SpeakerPortraitRoot
)

@onready var hint_label: Label = $UI/Hint

@onready var choice_overlay: Control = $UI/ChoiceOverlay
@onready var choice_prompt: Label = $UI/ChoiceOverlay/选项卡/提示文案
@onready var choice_single_layout: Control = $UI/ChoiceOverlay/选项卡/单选项布局
@onready var choice_double_layout: Control = $UI/ChoiceOverlay/选项卡/双选项布局
@onready var choice_triple_layout: Control = $UI/ChoiceOverlay/选项卡/三选项布局

@onready var ambience_player: AudioStreamPlayer = $Ambience
@onready var loop_sfx_player: AudioStreamPlayer = $LoopSFX
@onready var one_shot_player: AudioStreamPlayer = $OneShotSFX

@onready var fade: ColorRect = $Fade
@onready var first_show = $World/first_show

# =========================
# 剧情
# =========================

const STORY = [
	{"place": "corridor", "heels": true, "stop_heels_after": true, "text": "高跟鞋“笃、笃、笃”地敲在光洁的走廊上。你一路小跑，拼命让自己的步幅卡上她的节奏。"},
	{"first_show": "姜恩彩", "text": "那是姜恩彩，你的直属上司，主管级经纪人，比你的随行经纪人这个岗位刚好高一级。"},
	{"text": "面试时她不在场，你是今天早上第一次见到她本人——四十岁上下，妆面干净，身上的衬衫连个多余的褶皱都没有。看似毫不费力、实则连头发丝都透着妥帖。"},
	{"first_show": "end", "text": "听说她入职时和现在的你一般年纪，却在短短一年内就晋升成了主管经纪人。"},
	{"thought": true, "text": "别人要三年才能走完的路，她一年就走完了……"},
	{"thought": true, "text": "听说大势团 ELEVEN 就是她一手带起来的……如今她已经在公司干了三年，按照这个势头发展下去，或许过不了多久，她就要升到室长级了。"},
	{
		"choice_prompt": "一想到要和姜恩彩这样的人共事，你就……",
		"options": [
			{
				"text": "有点紧张",
				"impression": "nervous",
				"branch": [
					{"thought": true, "text": "要是她突然回头，问我五个练习生的名字……"}
				]
			},
			{
				"text": "感到好奇",
				"impression": "curious",
				"branch": [
					{"thought": true, "text": "晋升那么快……她到底是怎么看人的？"},
					{"thought": true, "text": "一定要好好从她身上学习一下！"}
				]
			}
		]
	},
	{"text": "高跟鞋声忽然远了。你回过神，姜恩彩已经走过第二扇门。"},
	{"thought": true, "text": "她穿着高跟鞋，怎么还走得这么快？"},
	{"text": "走廊很长。早晨八点的阳光斜切进落地窗，把打过蜡的地面晃成一条刺眼的白带。中央空调正往下吐着冷气，空气里残留着合成柠檬香精的味道，混着左手边某间练习室门缝里漏出来的、一下又一下的低频鼓点。"},
	{"text": "等等，这台打印机……刚才是不是见过？"},
	{"text": "你又默背了一遍。海报墙，录音室，左转。"},
	{"text": "又是那台被拆了一地零件的打印机。"},
	{"place": "elevator", "text": "从大堂走到现在，姜恩彩的视线几乎没怎么落在你身上。"},
	{"speaker": "姜恩彩", "text": "公司最近有个新男团的企划。五个候选，最后留三个出道。"},
	{"text": "她冷不丁地开口。你愣了一瞬，才反应过来她是在跟你说话。"},
	{"speaker": "你", "text": "啊，好的。"},
	{"text": "你赶紧挺直后背。"},
	{"speaker": "姜恩彩", "text": "你接下来的工作，就是贴身跟着这五个人。"},
	{"text": "她锁了手机屏幕，终于偏过头，目光在你身上极快地停了半秒。"},
	{"speaker": "姜恩彩", "text": "吃穿住行，顺毛摸。处好关系，懂吧？最后成团的三个，就在他们几个中出。"},
	{"text": "你花了半秒时间，快速消化她短短三句话里的大量信息。"},
	{"text": "一名刚刚入职的小白，通常情况下是要先进行为期几个月的新人培训的——"},
	{"text": "身为全韩国媒体类专业顶尖大学的毕业生，你对这些行业内的常识可谓是了如指掌。"},
	{"text": "可刚才姜恩彩话里的意思，分明就是要你跳过这个新人培训的环节，直接开始正式上班。"},
	{"text": "而且工作的内容，还是从零开始接触几个在出道组里的练习生——"},
	{"thought": true, "text": "练习生毕竟和正式出道的艺人不同，他们常年在公司里闷头练习，缺少在娱乐圈的真实生态中的历练。"},
	{"thought": true, "text": "如果说造星工业是个流水线，那他们就是……"},
	{"thought": true, "text": "半成品啊！"},
	{"text": "你在大学期间有过一些实习经历，和各种各样的艺人打过交道。他们虽然性格各异，但总得来说，遵循的还是同样一套规则体系。"},
	{"text": "对于那套规则，你已经算是很熟悉了。"},
	{"text": "而介于艺人和素人之间的练习生，你从没有接触过。"},
	{"thought": true, "text": "不给我培训就让我直接去和练习生打交道，这和开盲盒有什么区别……这么大个公司，心眼儿这么大的吗？"},
	{"text": "见你迟迟——也就是半秒内——没有给出反应，姜恩彩似乎感到有些奇怪，回头瞥了你一眼。"},
	{"text": "她的嘴角突然添了一丝笑意。"},
	{"speaker": "姜恩彩", "text": "怎么，害怕了？"},
	{"text": "姜恩彩的眼神扫过来，却没有想象中的锋利感，反倒有一丝友好的打趣意味。"},
	{"text": "像一股夏日里的凉风，吹散了刚才萦绕在你心头的焦虑。"},
	{
		"choice_prompt": "面对姜恩彩的打趣，你选择——",
		"options": [
			{
				"text": "询问关于新人培训的疑惑",
				"branch": [
					{"thought": true, "text": "姜恩彩好像比想象中的要好相处呢。职场里最怕的就是有问题憋着不说，我还是问问吧。"},
					{"speaker": "你", "text": "姜组长，公司不需要给我进行入职培训了吗？"},
					{"text": "疑似是你的话印证了她的推测，姜恩彩脸上的笑意更深了。她冲你眨了眨眼。"},
					{"speaker": "姜恩彩", "text": "谁说不需要了？这就是你的入职培训。"},
					{"speaker": "你", "text": "啊？"},
					{"speaker": "姜恩彩", "text": "{player_name}，毕业于庆熙大学，视觉传播与信息研究专业——对吧？"},
					{"speaker": "你", "text": "……嗯，是的没错……？"},
					{"speaker": "姜恩彩", "text": "庆熙的毕业生，再加上每年三段的实习经历——你的履历已经说明了很多事。"}
				]
			},
			{
				"text": "保证完成任务！",
				"branch": [
					{"thought": true, "text": "害怕？我怎么可能害怕！我可是科班出身的啊，不准小看我！"},
					{"speaker": "你", "text": "放心吧组长，我保证完成任务！"},
					{"text": "姜恩彩被你逗笑了。"},
					{"speaker": "姜恩彩", "text": "保证？你拿什么跟我保证？"},
					{"speaker": "你", "text": "我……我不怕困难，遇到什么都一定能想到办法解决的！"},
					{"speaker": "姜恩彩", "text": "你这孩子，倒是很有冲劲儿嘛。不过刚才那副样子，难道不是在担心不知道该怎么和练习生相处吗？"},
					{"text": "突然被她说中了心事，你底气有些不足。"},
					{"speaker": "你", "text": "虽然是这样没错……不过我相信咱们公司的练习生一定不会为难我的。"},
					{"speaker": "姜恩彩", "text": "漂亮话在我这儿就省省吧，我又不是面试官。"},
					{"speaker": "你", "text": "哦，好的。"},
					{"speaker": "姜恩彩", "text": "你还真答应得挺快啊。"},
					{"speaker": "姜恩彩", "text": "不逗你了，说正事。"}
				]
			}
		]
	},
	{"speaker": "姜恩彩", "text": "培训里的很多东西，对于大多数人来说是必要的，对你来说就是浪费时间。"},
	{"speaker": "姜恩彩", "text": "实话跟你说吧，现在新团筹备期，公司很缺人手，招的都是像你这样不需要花太多时间教的人。拿来就能直接用。"},
	{"thought": true, "text": "拿来就能直接用……听起来怎么不像好话呢……"},
	{"text": "虽然心里一直在吐槽，但你还是一脸乖巧地点点头。"},
	{"speaker": "姜恩彩", "text": "至于你真正缺少的部分——比如大到公司部门间的协调，规章制度，标准化流程，小到与练习生打交道的技巧——我会教你。"},
	{"thought": true, "text": "“我会教你”。这掷地有声的四个字。"},
	{"thought": true, "text": "好帅。"},
	{"speaker": "姜恩彩", "text": "所以，别担心了。在实践中积累经验，才是我们这行最高效的学习方法。明白了吗？"},
	{"speaker": "你", "text": "明白。那具体每天需要……"},
	{"text": "姜恩彩短促地笑了一下。"},
	{"speaker": "姜恩彩", "text": "具体？跑两天你就门儿清了。这行哪有说明书啊。"},
	{"sfx": "ding", "text": "电梯“叮”地一声开了。"},
	{"speaker": "姜恩彩", "text": "日程表之后发你邮箱，明天上班前扫一眼就行。"},
	{"place": "corridor", "heels": true, "text": "她长腿一迈，率先跨了出去。你赶忙跟上——"},
	{"speaker": "？", "sfx": "cart", "shake": true, "text": "哎，让让！"},
	{"stop_heels_after": true, "text": "你肩膀猛地往回一缩，一个黄衬衫的员工推着半人高的航空器材箱，擦着你的衣服轰隆隆地碾了过去。"},
	{"stop_rolling_after": true, "text": "“不好意思啊！”那人头也没回，推着箱子匆匆走远。"},
	{"text": "你惊魂未定地吐出一口气，再抬眼时，姜恩彩已经拐进了前面的岔道。"},
	{"text": "你认命地揉了揉衣角，踩着一地被窗棂切碎的光影，小跑着追上了那个雷厉风行的背影。"}
]


# =========================
# 剧情状态
# =========================

var story_index: int = 0
var current_story: Array = []

var is_typing: bool = false
var input_locked: bool = true
var choice_pending: bool = false

var full_text: String = ""
var current_place: String = ""
var current_text_label: RichTextLabel
var current_text_is_thought: bool = false
var typing_tween: Tween
var first_show_tween: Tween
var current_pages: Array[String] = []
var current_page_index: int = 0

var heels_looping: bool = false


# =========================
# 环境音状态
# =========================

# 第二个播放器由脚本自动创建。
var ambience_helper: AudioStreamPlayer

# 当前主要播放声音的播放器。
var active_ambience: AudioStreamPlayer

# 下一次循环或切换时使用的播放器。
var standby_ambience: AudioStreamPlayer

var ambience_crossfading: bool = false
var ambience_fade_tween: Tween


# =========================
# 初始化
# =========================

func _ready() -> void:
	preload("res://scripts/ui/story_frame.gd").pair(
		narration_box, narration_body, dialogue_box, body_label, speaker_label, hint_label,
		self, _advance_page
	)
	var daylight := ShaderMaterial.new()
	daylight.shader = preload("res://scripts/ui/morning_light.gdshader")
	corridor_background.material = daylight
	MusicManager._play("daytime")
	current_story = STORY.duplicate(true)
	get_viewport().size_changed.connect(_layout_reference_ui)
	_layout_reference_ui()

	old_manager.visible = false
	dialogue_box.visible = false
	narration_box.visible = false
	corridor_background.visible = false
	elevator_background.visible = false
	first_show.visible = false
	first_show.modulate.a = 0.0

	dialogue_box.z_index = 100
	narration_box.z_index = 100
	speaker_portrait_root.z_index = 110

	corridor_background.modulate.a = 1.0
	elevator_background.modulate.a = 1.0

	fade.modulate.a = 1.0

	hint_label.text = CONTINUE_HINT_STYLE.TEXT
	hint_label.hide()
	choice_overlay.hide()
	choice_single_layout.hide()
	choice_double_layout.hide()
	choice_triple_layout.hide()
	_connect_choice_buttons()

	loop_sfx_player.volume_db = -8.0
	one_shot_player.volume_db = -5.0

	# 高跟鞋播放慢一点。
	loop_sfx_player.pitch_scale = 0.75

	# 关闭MP3自己的循环。
	# 只使用下面的双播放器交叉循环。
	if CORRIDOR_AMBIENCE is AudioStream:
		var corridor_mp3: AudioStreamMP3 = (
			CORRIDOR_AMBIENCE as AudioStreamMP3
		)
		corridor_mp3.loop = false

	if ELEVATOR_AMBIENCE is AudioStream:
		var elevator_mp3: AudioStreamMP3 = (
			ELEVATOR_AMBIENCE as AudioStreamMP3
		)
		elevator_mp3.loop = false

	# 使用节点树中原有的Ambience作为第一个播放器。
	active_ambience = ambience_player
	active_ambience.volume_db = AMBIENCE_VOLUME_DB

	# 自动创建第二个播放器，不需要增加节点。
	ambience_helper = AudioStreamPlayer.new()
	ambience_helper.name = "AmbienceHelper"
	ambience_helper.bus = ambience_player.bus
	ambience_helper.volume_db = AMBIENCE_SILENT_DB
	add_child(ambience_helper)

	standby_ambience = ambience_helper

	loop_sfx_player.finished.connect(
		_on_heels_finished
	)

	await _show_current_line()


# =========================
# 分辨率适配
# =========================

func _layout_reference_ui() -> void:
	var viewport_size := get_viewport_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return

	var reference_scale := minf(
		viewport_size.x / REFERENCE_SIZE.x,
		viewport_size.y / REFERENCE_SIZE.y
	)
	var scaled_reference_size := REFERENCE_SIZE * reference_scale
	var reference_origin := (viewport_size - scaled_reference_size) * 0.5

	# 立绘与叙事控件共用 1152×648 坐标系。
	_layout_reference_root(dialogue_box, reference_origin, reference_scale)
	_layout_reference_root(narration_box, reference_origin, reference_scale)
	_layout_reference_root(speaker_portrait_root, reference_origin, reference_scale)
	_layout_reference_root(choice_overlay, reference_origin, reference_scale)

	_layout_reference_item(
		hint_label,
		HINT_POSITION,
		HINT_SIZE,
		reference_origin,
		reference_scale
	)


func _layout_reference_root(
	control: Control,
	reference_origin: Vector2,
	reference_scale: float
) -> void:
	control.set_anchors_preset(Control.PRESET_TOP_LEFT)
	control.position = reference_origin
	control.size = REFERENCE_SIZE
	control.scale = Vector2.ONE * reference_scale


func _layout_reference_item(
	control: Control,
	base_position: Vector2,
	base_size: Vector2,
	reference_origin: Vector2,
	reference_scale: float
) -> void:
	control.set_anchors_preset(Control.PRESET_TOP_LEFT)
	control.position = reference_origin + base_position * reference_scale
	control.size = base_size
	control.scale = Vector2.ONE * reference_scale


# =========================
# 每帧检查环境音
# 这个函数由Godot自动调用
# =========================

func _process(_delta: float) -> void:
	if active_ambience == null:
		return

	if ambience_crossfading:
		return

	if not active_ambience.playing:
		return

	var playing_stream: AudioStream = (
		active_ambience.stream
	)

	if playing_stream == null:
		return

	var restart_at: float = 0.0

	# 走廊声音使用已经确定的17.2秒循环点。
	if playing_stream == CORRIDOR_AMBIENCE:
		restart_at = CORRIDOR_LOOP_RESTART_AT

	# 电梯环境音在结束前0.8秒开始下一遍。
	elif playing_stream == ELEVATOR_AMBIENCE:
		restart_at = maxf(
			playing_stream.get_length()
			- AMBIENCE_CROSSFADE_TIME,
			1.0
		)

	else:
		return

	if (
		active_ambience.get_playback_position()
		>= restart_at
	):
		# 这里真正调用无缝循环函数。
		_restart_current_ambience()


# =========================
# 点击推进
# =========================

func _input(event: InputEvent) -> void:
	if choice_pending:
		return

	var pressed: bool = false

	if event is InputEventMouseButton:
		if (
			event.button_index == MOUSE_BUTTON_LEFT
			and event.pressed
		):
			pressed = true

	elif event.is_action_pressed("ui_accept"):
		pressed = true

	if not pressed:
		return

	if input_locked:
		return

	get_viewport().set_input_as_handled()

	if is_typing:
		is_typing = false
		if typing_tween != null and typing_tween.is_valid():
			typing_tween.kill()
		if current_text_label != null:
			current_text_label.text = _format_display_text(full_text)
			current_text_label.visible_characters = -1
		return

	_advance_page()


func _advance_page() -> void:
	if input_locked or choice_pending or is_typing:
		return
	if current_page_index + 1 < current_pages.size():
		current_page_index += 1
		_show_current_page()
	else:
		story_index += 1
		_show_current_line()


# =========================
# 显示当前剧情
# =========================

func _show_current_line() -> void:
	hint_label.hide()
	body_label.text = ""
	narration_body.text = ""
	speaker_label.text = ""
	speaker_label.visible = false
	dialogue_box.hide()
	narration_box.hide()
	old_manager.visible = false
	if story_index >= current_story.size():
		_finish_story()
		return
	input_locked = true

	# 转场前清除上一句话和黄色人名。
	body_label.text = ""
	narration_body.text = ""
	speaker_label.text = ""
	speaker_label.visible = false

	var item: Dictionary = current_story[story_index]

	if item.has("options"):
		current_pages.clear()
		current_page_index = 0
		_show_choice(item)
		return

	if item.has("place"):
		await _change_place(
			str(item["place"])
		)

	if item.has("heels"):
		_set_heels(
			bool(item["heels"])
		)
	

	if item.has("sfx"):
		_play_sound_effect(
			str(item["sfx"])
		)
	
	if item.has("first_show"):
		_first_show(
			str(item["first_show"])
		)

	if bool(item.get("shake", false)):
		_shake_screen()

	var speaker: String = str(
	item.get("speaker", "")
)
	current_text_is_thought = bool(item.get("thought", false))

	# 只有姜恩彩说话时显示立绘
	old_manager.visible = (
		speaker == "姜恩彩"
	)

	current_text_label = narration_body

	if speaker.is_empty():
		narration_box.show()
	else:
		dialogue_box.show()
		speaker_label.text = speaker
		speaker_label.visible = true
		speaker_label.add_theme_color_override(
			"font_color",
			_speaker_color(speaker)
		)
		current_text_label = body_label

	var resolved_text := _resolve_story_text(str(item.get("text", "")))
	var page_length := (
		NARRATION_PAGE_LENGTH if speaker.is_empty()
		else DIALOGUE_PAGE_LENGTH
	)
	current_pages = _paginate(resolved_text, page_length)
	current_page_index = 0
	await _show_current_page()

	if bool(item.get("stop_heels_after", false)):
		_set_heels(false)

	if bool(item.get("stop_rolling_after", false)):
		one_shot_player.stop()


func _resolve_story_text(text: String) -> String:
	return text.replace("{player_name}", Global.get_player_name())


func _format_display_text(text: String) -> String:
	return "[i]%s[/i]" % text if current_text_is_thought else text


func _show_current_page() -> void:
	if current_pages.is_empty():
		return
	hint_label.hide()
	full_text = current_pages[current_page_index]
	input_locked = false
	await _type_text(current_text_label, full_text)
	hint_label.show()


func _paginate(text: String, preferred_length: int) -> Array[String]:
	var pages: Array[String] = []
	var current := ""
	var hard_breaks := "。！？!?…"
	var hard_limit := preferred_length + 40

	for character in text:
		current += character
		var can_break := (
			current.length() >= preferred_length
			and hard_breaks.contains(character)
		)
		var must_break := current.length() >= hard_limit
		if can_break or must_break:
			pages.append(current.strip_edges())
			current = ""

	if not current.strip_edges().is_empty():
		pages.append(current.strip_edges())
	return pages


func _connect_choice_buttons() -> void:
	var layouts := [
		choice_single_layout,
		choice_double_layout,
		choice_triple_layout
	]
	for layout in layouts:
		var choice_index := 0
		for child in layout.get_children():
			if child is Button:
				var button := child as Button
				button.pressed.connect(_on_choice_pressed.bind(choice_index))
				choice_index += 1


func _show_choice(item: Dictionary) -> void:
	choice_pending = true
	input_locked = true
	hint_label.hide()
	choice_prompt.text = _resolve_story_text(str(item.get("choice_prompt", "请选择")))

	choice_single_layout.hide()
	choice_double_layout.hide()
	choice_triple_layout.hide()

	var options: Array = item.get("options", [])
	var active_layout: Control
	match options.size():
		1:
			active_layout = choice_single_layout
		2:
			active_layout = choice_double_layout
		_:
			active_layout = choice_triple_layout

	var buttons: Array[Button] = []
	for child in active_layout.get_children():
		if child is Button:
			buttons.append(child as Button)

	for index in buttons.size():
		var button := buttons[index]
		button.visible = index < options.size()
		button.mouse_filter = Control.MOUSE_FILTER_STOP
		button.disabled = index >= options.size()
		button.set_pressed_no_signal(false)
		if index < options.size():
			button.text = _resolve_story_text(str(options[index].get("text", "")))

	active_layout.show()
	choice_overlay.modulate.a = 0.0
	choice_overlay.show()
	var enter := create_tween()
	enter.tween_property(choice_overlay, "modulate:a", 1.0, 0.2)


func _on_choice_pressed(choice_index: int) -> void:
	if not choice_pending:
		return

	var item: Dictionary = current_story[story_index]
	var options: Array = item.get("options", [])
	if choice_index < 0 or choice_index >= options.size():
		return

	choice_pending = false
	var active_layout := (
		choice_single_layout if options.size() == 1
		else choice_double_layout if options.size() == 2
		else choice_triple_layout
	)
	var button_index := 0
	for child in active_layout.get_children():
		if child is Button:
			var button := child as Button
			button.set_pressed_no_signal(button_index == choice_index)
			button.mouse_filter = Control.MOUSE_FILTER_IGNORE
			button_index += 1

	await get_tree().create_timer(0.1).timeout
	var leave := create_tween()
	leave.tween_property(choice_overlay, "modulate:a", 0.0, 0.18)
	await leave.finished
	choice_overlay.hide()

	var selected_option: Dictionary = options[choice_index]
	if selected_option.has("impression"):
		GameState.variables["first_impression_jiang"] = selected_option.impression
	var branch: Array = selected_option.get("branch", [])
	var insert_index := story_index + 1
	for branch_item in branch:
		current_story.insert(insert_index, branch_item)
		insert_index += 1

	story_index += 1
	_show_current_line()


# =========================
# 打字机
# =========================

func _type_text(
	target_label: RichTextLabel,
	content: String
) -> void:
	is_typing = true
	target_label.text = _format_display_text(content)
	target_label.visible_characters = 0
	var total_characters := target_label.get_total_character_count()
	var duration := maxf(TYPE_SPEED * float(total_characters), 0.01)
	typing_tween = create_tween()
	typing_tween.tween_property(
		target_label,
		"visible_characters",
		total_characters,
		duration
	)

	while typing_tween.is_running():
		await get_tree().process_frame
		if not is_typing:
			if typing_tween.is_valid():
				typing_tween.kill()
			return

	target_label.visible_characters = -1
	is_typing = false


func _speaker_color(speaker: String) -> Color:
	return SPEAKER_NAME_PALETTE.color_for(speaker)


# =========================
# 切换走廊与电梯
# =========================

func _change_place(place: String) -> void:
	if place == current_place:
		return

	var new_background: TextureRect = corridor_background
	var old_background: TextureRect = null

	if place == "elevator":
		new_background = elevator_background

	if current_place == "corridor":
		old_background = corridor_background

	elif current_place == "elevator":
		old_background = elevator_background

	if place == "elevator":
		_set_heels(false)

	# 第一次进入走廊。
	if old_background == null:
		new_background.visible = true
		new_background.modulate.a = 1.0

		if place == "corridor":
			_switch_ambience(CORRIDOR_AMBIENCE)
		else:
			_switch_ambience(ELEVATOR_AMBIENCE)

		current_place = place

		var first_fade: Tween = create_tween()

		first_fade.tween_property(
			fade,
			"modulate:a",
			0.0,
			0.6
		)

		await first_fade.finished
		return

	# 空间连续切换：用短促的镜头推移表现进出电梯，避免整屏淡黑。
	new_background.visible = true
	var direction := Vector2(-46.0, 0.0) if place == "elevator" else Vector2(46.0, 0.0)
	var old_origin := old_background.position
	var new_origin := new_background.position
	old_background.pivot_offset = old_background.size * 0.5
	new_background.pivot_offset = new_background.size * 0.5
	old_background.scale = Vector2.ONE * 1.015
	new_background.position = new_origin + direction
	new_background.scale = Vector2.ONE * 1.055
	new_background.modulate.a = 0.12

	# 这里明确调用环境音切换。
	if place == "corridor":
		_switch_ambience(CORRIDOR_AMBIENCE)
	else:
		_switch_ambience(ELEVATOR_AMBIENCE)

	var background_move: Tween = create_tween()
	background_move.set_parallel(true)
	background_move.set_trans(Tween.TRANS_QUINT)
	background_move.set_ease(Tween.EASE_OUT)

	background_move.tween_property(
		old_background,
		"modulate:a",
		0.0,
		0.42
	)
	background_move.tween_property(
		old_background,
		"position",
		old_origin - direction * 0.46,
		0.72
	)
	background_move.tween_property(
		old_background,
		"scale",
		Vector2.ONE * 1.045,
		0.72
	)
	background_move.tween_property(
		new_background,
		"modulate:a",
		1.0,
		0.34
	)
	background_move.tween_property(
		new_background,
		"position",
		new_origin,
		0.72
	)
	background_move.tween_property(
		new_background,
		"scale",
		Vector2.ONE,
		0.88
	)

	await background_move.finished

	old_background.visible = false
	old_background.position = old_origin
	old_background.scale = Vector2.ONE
	old_background.modulate.a = 1.0
	new_background.position = new_origin
	new_background.scale = Vector2.ONE

	current_place = place


# =========================
# 环境音：首次播放或场景切换
# =========================

func _switch_ambience(stream: AudioStream) -> void:
	# 已经是目标声音，不重新播放。
	if (
		active_ambience.playing
		and active_ambience.stream == stream
	):
		return

	_begin_ambience_crossfade(
		stream,
		false
	)


# =========================
# 环境音：开始下一遍
# =========================

func _restart_current_ambience() -> void:
	if active_ambience == null:
		return

	if active_ambience.stream == null:
		return

	_begin_ambience_crossfade(
		active_ambience.stream,
		true
	)


# =========================
# 环境音：双播放器交叉淡化
# =========================

func _begin_ambience_crossfade(
	stream: AudioStream,
	force_restart: bool
) -> void:
	if stream == null:
		return

	if (
		not force_restart
		and active_ambience.playing
		and active_ambience.stream == stream
	):
		return

	_cancel_current_ambience_fade()

	# 第一次播放，不需要交叉淡化。
	if not active_ambience.playing:
		active_ambience.stream = stream
		active_ambience.volume_db = (
			AMBIENCE_VOLUME_DB
		)
		active_ambience.play()
		return

	var old_player: AudioStreamPlayer = (
		active_ambience
	)

	var new_player: AudioStreamPlayer = (
		standby_ambience
	)

	new_player.stop()
	new_player.stream = stream
	new_player.volume_db = AMBIENCE_SILENT_DB

	# 先播放新声音，确保没有空白。
	new_player.play()

	# 交换主播放器和备用播放器。
	active_ambience = new_player
	standby_ambience = old_player

	ambience_crossfading = true

	ambience_fade_tween = create_tween()
	ambience_fade_tween.set_parallel(true)

	ambience_fade_tween.tween_property(
		old_player,
		"volume_db",
		AMBIENCE_SILENT_DB,
		AMBIENCE_CROSSFADE_TIME
	)

	ambience_fade_tween.tween_property(
		new_player,
		"volume_db",
		AMBIENCE_VOLUME_DB,
		AMBIENCE_CROSSFADE_TIME
	)

	ambience_fade_tween.finished.connect(
		_finish_ambience_crossfade.bind(
			old_player
		)
	)


func _finish_ambience_crossfade(
	old_player: AudioStreamPlayer
) -> void:
	old_player.stop()
	old_player.stream = null
	old_player.volume_db = AMBIENCE_SILENT_DB

	ambience_crossfading = false


func _cancel_current_ambience_fade() -> void:
	if (
		ambience_fade_tween != null
		and ambience_fade_tween.is_valid()
	):
		ambience_fade_tween.kill()

	ambience_crossfading = false

	if standby_ambience != null:
		standby_ambience.stop()
		standby_ambience.stream = null
		standby_ambience.volume_db = (
			AMBIENCE_SILENT_DB
		)

	if active_ambience != null:
		active_ambience.volume_db = (
			AMBIENCE_VOLUME_DB
		)


# =========================
# 高跟鞋
# =========================

func _set_heels(should_play: bool) -> void:
	heels_looping = false
	loop_sfx_player.stop()

	if not should_play:
		return

	loop_sfx_player.stream = HEELS_SOUND
	heels_looping = true
	loop_sfx_player.play()


func _on_heels_finished() -> void:
	if heels_looping:
		loop_sfx_player.play()

#第一次亮相
func _first_show(name: String) -> void:
	if first_show_tween != null and first_show_tween.is_valid():
		first_show_tween.kill()

	first_show_tween = create_tween()
	first_show_tween.set_trans(Tween.TRANS_QUAD)
	first_show_tween.set_ease(Tween.EASE_IN_OUT)

	if name == "姜恩彩":
		first_show.modulate.a = 0.0
		first_show.show()
		first_show_tween.tween_property(first_show, "modulate:a", 1.0, 0.6)
	else:
		first_show_tween.tween_property(first_show, "modulate:a", 0.0, 0.6)
		first_show_tween.finished.connect(first_show.hide)

# =========================
# 一次性音效
# =========================

func _play_sound_effect(
	sound_name: String
) -> void:
	if sound_name == "ding":
		one_shot_player.stream = ELEVATOR_DING

	elif sound_name == "cart":
		one_shot_player.stream = CART_SOUND

	else:
		return

	one_shot_player.play()


# =========================
# 箱子经过时震动
# =========================

func _shake_screen() -> void:
	world.position = Vector2.ZERO

	var shake_tween: Tween = create_tween()

	shake_tween.tween_property(
		world,
		"position",
		Vector2(-14.0, 4.0),
		0.04
	)

	shake_tween.tween_property(
		world,
		"position",
		Vector2(9.0, -3.0),
		0.05
	)

	shake_tween.tween_property(
		world,
		"position",
		Vector2(-4.0, 1.0),
		0.05
	)

	shake_tween.tween_property(
		world,
		"position",
		Vector2.ZERO,
		0.07
	)


# =========================
# 剧情结束
# =========================

func _finish_story() -> void:
	input_locked = true
	is_typing = false
	heels_looping = false

	if (
		ambience_fade_tween != null
		and ambience_fade_tween.is_valid()
	):
		ambience_fade_tween.kill()

	ambience_crossfading = false

	ambience_player.stop()

	if ambience_helper != null:
		ambience_helper.stop()

	loop_sfx_player.stop()
	one_shot_player.stop()

	# 不显示“本节结束”
	hint_label.hide()

	# 电梯门式整面幕布：空间动作延续到下一场的档案视觉。
	SceneManager.change_scene(
		"04",
		"res://scenes/剧情/intro_02_v2.tscn",
		{
			"pattern": "curtains",
			"speed": 0.82,
			"wait_time": 0.08,
			"color": Color.html("#17111F")
		}
	)

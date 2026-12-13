extends Control

const SPEAKER_NAME_PALETTE := preload("res://scripts/ui/speaker_name_palette.gd")
const CONTINUE_HINT_STYLE := preload("res://scripts/ui/continue_hint_style.gd")

## 挂在 intro_02 根节点。
## Godot 4.x。
##
## 需要的节点：
## World/DialogueBox/Speaker
## World/DialogueBox/Body
## World/NarrationBox/Body
## World/BackgroundRoot/CorridorBackground
## World/BackgroundRoot/LoungeBackground
## World/DarkOverlay
## World/SpeakerPortraitRoot/姜恩彩、A、B、C、D、E
## World/RevealStage/StageBackground
## World/RevealStage/FrameRow/D、A、B、C、E
## 每个角色框下：Portrait、Dim、Flash、Border
## UI/Fade
## UI/Hint

signal next_requested

@export_range(0.005, 0.2, 0.005) var type_speed := 0.035
@export_range(40, 140, 1) var narration_page_length := 86
@export_range(30, 120, 1) var dialogue_page_length := 72

@export_group("Five-frame Reveal")
@export_range(1, 5, 1) var flash_count := 2
@export_range(0.03, 0.8, 0.01) var flash_in_duration := 0.32
@export_range(0.0, 0.5, 0.01) var flash_hold_duration := 0.08
@export_range(0.03, 0.8, 0.01) var flash_out_duration := 0.38
@export_range(0.0, 0.5, 0.01) var flash_gap_duration := 0.12
@export_range(0.0, 1.0, 0.01) var flash_peak_alpha := 0.30
@export_range(0.05, 1.0, 0.01) var reveal_duration := 0.32
@export_range(0.0, 1.0, 0.01) var unrevealed_dim_alpha := 0.88
@export_range(0.0, 1.0, 0.01) var revealed_dim_alpha := 0.08
@export_range(0.8, 1.0, 0.01) var reveal_start_scale := 0.96
@export_range(1.0, 3.0, 0.05) var portrait_zoom := 1.00
@export_range(1, 12, 1) var border_width := 4
@export_range(0, 32, 1) var corner_radius := 8
@export_range(4, 48, 1) var inner_glow_width := 24
@export_range(0.0, 0.5, 0.01) var inner_glow_alpha := 0.18
@export_range(0.05, 1.5, 0.01) var inner_glow_fade_duration := 0.48

@export_group("Background Transition")
@export_range(0.05, 1.5, 0.05) var background_fade_duration := 0.99
@export_range(0.0, 0.5, 0.01) var background_fade_hold := 0.08

@onready var dialogue_box = $World/DialogueBox
@onready var dialogue_speaker = $World/DialogueBox/Speaker
@onready var dialogue_body = $World/DialogueBox/Body

@onready var narration_box = $World/NarrationBox
@onready var narration_body = $World/NarrationBox/Body

@onready var corridor_background: TextureRect = (
	$World/BackgroundRoot/CorridorBackground
)
@onready var lounge_background: TextureRect = (
	$World/BackgroundRoot/LoungeBackground
)
@onready var dark_overlay: ColorRect = $World/DarkOverlay
@onready var reveal_stage: Control = $World/RevealStage
@onready var stage_background: ColorRect = (
	$World/RevealStage/StageBackground
)
@onready var frame_row: HBoxContainer = (
	$World/RevealStage/FrameRow
)
@onready var speaker_portrait_root: Control = $World/SpeakerPortraitRoot
@onready var fade_layer: ColorRect = $UI/Fade
@onready var hint = $UI/Hint

const CHARACTER_COLOR_CODES := {
	"A": "#9D4A38",
	"B": "#929AFF",
	"C": "#5490CC",
	"D": "#7AD3A4",
	"E": "#F7D08E",
	"姜恩彩": "#E984B4"
}

const REVEAL_ORDER := ["D", "A", "B", "C", "E"]
const ALL_CHARACTERS := ["姜恩彩", "A", "B", "C", "D", "E"]

## kind:
## background = 背景淡出、切换、淡入
## intro      = 人物描述（不显示名字）-> 五框累计揭晓
## narration = 普通旁白框
## dialogue  = 人物对话框
const STORY := [
	{
		"kind": "narration",
		"text": "姜恩彩在走廊尽头停下，指尖抵住半掩的门板，一推。"
	},
	{
		"kind": "narration",
		"text": "门轴轻转，里头的说笑声混着空调冷气，跟光线一起扑了满脸。"
	},
	{
		"kind": "background",
		"target": "lounge"
	},
	{
		"kind": "narration",
		"text": "休息间比想象中的宽敞。百叶窗把早上的阳光切成整齐的亮条，斜斜地搭在深灰色的L形沙发和原木色的矮桌上。"
	},
	{
		"kind": "narration",
		"text": "桌上横七竖八地躺着几个捏瘪的纸杯，一袋撕开口子的吐司正散发着淡淡的甜香。你跟在姜恩彩身后迈进门，眼前的画面像被按了快门，瞬间定格——"
	},
	{
		"kind": "intro",
		"character": "D",
		"text": "挨着沙发边坐的男生正飞快地挥动着双手，手还在半空比划着某个夸张的形状。门一开，他的声音和动作“啪”地一下在半空卡住了。他半张着嘴望过来。早晨的阳光刚好漫过他的侧脸，勾勒出比寻常人更深邃挺拔的眉眼轮廓，偏生面部线条又带着东方人特有的干净与柔和。一头巧克力色的短卷发在光里泛着一圈毛茸茸的金边，蓬松得像只刚洗过澡、正探着脑袋打量陌生人的马尔济斯。视线碰上的瞬间，他微圆的眼睛很轻地眨了一下。晨光刚好越过他的鼻梁落进眼底，把瞳孔里那点天然的琥珀色照得透亮。悬在空中的手顺势落下来，抓了抓自己后脑勺的卷发，露出一丝毫无攻击性的傻笑。"
	},
	{
		"kind": "intro",
		"character": "A",
		"text": "他旁边，沙发中间坐着个穿黑色卫衣的男生。黑色连帽卫衣没有任何醒目的图案，袖口拉到腕骨，洗得很干净，肩线随着坐姿自然垂落，把本就修长的身形收束得格外利落。卫衣帽子安静地堆在后颈，额前的黑发修剪得整齐，发尾服帖地落在眉骨上方，露出一双轮廓清晰的眼睛。那张脸五官锋利却没有逼人的锐气，让人先想到一块被耐心打磨许久的玉石，而不是舞台上惯见的张扬少年。他坐得板正，一只耳朵挂着耳机，手指搭在膝盖一下一下轻敲着拍点。门开时，他摘下耳机抬眼望了过来。你和他的视线在空气里短暂相遇。那双眼睛很沉静，随后唇角缓缓扬起一个极浅的弧度，朝你轻轻点了一下头，算作问候。"
	},
	{
		"kind": "intro",
		"character": "B",
		"text": "沙发另一头是截然不同的画风。一团浅亚麻色的脑袋陷在靠垫堆里，身上那件宽大的紫色长袖被睡姿揉得皱皱巴巴，领口松松垮垮地歪向一侧，露出一截白净的锁骨。听见开门声，他像刚被从梦里拽出来一样，费劲地抬起脸，动作里透着一股没完全聚焦的温吞。他眯着眼睛循着声音望过来，发尾因为睡乱了方向，几缕浅色碎发翘在头顶，随着动作轻轻晃了晃。左耳的银色耳饰在晨光里折出一点细碎的亮光，把那张漂亮得有些张扬的脸衬得愈发鲜活。他望着你发了一会儿呆，眼神一点一点聚起焦。"
	},
	{
		"kind": "intro",
		"character": "C",
		"text": "茶几边上靠着个男生，离你最近。他懒懒地倚在饮水机旁，指骨修长的手松松环着一杯外带冰美式，杯壁沁出的冷凝水已经润湿了他的指腹。门推开时，他正低头划着手机，左耳骨上一枚细小的银耳环恰好捕捉到了百叶窗漏进来的那线光。听到动静，他拇指一扣，屏幕瞬间暗下，手机顺势滑进宽松的裤兜里。冰块撞击杯壁，“咔哒”一声轻响。他抬起头，迎上你视线的一秒内，脸上已经切换出了一个极具亲和力的笑。那种热情不带半点逾矩，像是经过了极好的教养过滤，连带着把空气里那点属于陌生人的尴尬都轻描淡写地化开了。"
	},
	{
		"kind": "intro",
		"character": "E",
		"text": "最后是坐在单人椅上的男生。他穿着件略显宽松的燕麦色薄针织衫，鼻梁上架着副细黑框眼镜，整个人陷在椅子里，透着股极其安静的书卷气。你推门进来的时候，他拇指刚在手机屏幕上敲完最后一下。听见动静，他的视线越过镜片上沿看过来。目光先在姜恩彩身上落了半秒，接着平移，不偏不倚地和你撞了个正着。那是一双很静的眼睛。没有任何多余的审视，他就这么平平地看了你一眼，手腕微转，“啪嗒”一声，把手机反扣在了膝盖上，像顺手合上了一本已经读完目录的书。"
	},
	{
		"kind": "narration",
		"text": "姜恩彩的高跟鞋踩进屋里，刚才还七扭八歪的五个人不约而同地站了起来，空气里那股子散漫劲儿瞬间被挤了出去。"
	},
	{
		"kind": "dialogue",
		"speaker": "姜恩彩",
		"text": "哟，都在啊。"
	},
	{
		"kind": "narration",
		"text": "姜恩彩扫了一圈，语气跟刚才在电梯里念备忘录时没两样，听不出什么隆重感。"
	},
	{
	"kind": "dialogue",
	"speaker": "姜恩彩",
	"text": "给你们介绍一下。这是 {player_name}，从今天起是你们助理。以后吃喝拉撒有什么事，直接找她。"
	},
	{
		"kind": "narration",
		"text": "屋子里五道目光重新砸在你身上，分量和温度各不相同。姜恩彩没打算给你留喘息或者自我介绍的空档，手已经像发牌一样在半空挨个点了一遍。"
	},
	{
		"kind": "dialogue",
		"speaker": "姜恩彩",
		"text": "沙发里侧的那个黑衣服的，叫 {A}。练习时长最久的，人也很细心。你有什么不懂的可以问他。"
	},
	{
		"kind": "narration",
		"text": "{A} 闻言，起身站稳。他比坐着时显得更高一些，黑色卫衣随着动作落下平整的褶皱。他先朝姜恩彩点了一下头，又将目光落到你身上，微微鞠躬示意。"
	},
	{
		"kind": "dialogue",
		"speaker": "A",
		"text": "你好，我是 {A}。很高兴认识你。"
	},
	{
		"kind": "narration",
		"text": "姜恩彩的手势随随便便地往下一落，指尖点向那个卷毛脑袋。"
	},
	{
		"kind": "dialogue",
		"speaker": "姜恩彩",
		"text": "{A} 旁边那个，{D}。意韩混血，舞跳得还行，以前是个翻跳博主。"
	},
	{
		"kind": "dialogue",
		"speaker": "D",
		"text": "哎，恩彩姐，只是“还行”吗？"
	},
	{
		"kind": "narration",
		"text": "被点到名的男生“腾”地一下在沙发上坐直了。他说话时语速极快，双手也跟着在空中乱舞，眼睛弯成了两道好看的月牙。"
	},
	{
		"kind": "dialogue",
		"speaker": "D",
		"text": "xx 姐姐，其实我很厉害的来着。我来这儿之前，有好几家公司抢着挖呢！"
	},
	{
		"kind": "narration",
		"text": "他歪着头，声音带着少年人特有的清亮，那张纯良无害的脸让人根本生不出防备心。旁边靠着矮桌的 {C} 忍不住低头笑出了声，用指节轻轻扣了扣杯壁。"
	},
	{
		"kind": "dialogue",
		"speaker": "C",
		"text": "行了，别一上来就跟人套近乎，人家不吃你这一套。"
	},
	{
		"kind": "dialogue",
		"speaker": "D",
		"text": "我说的是大实话啊！而且你怎么知道人家不吃我这一套。"
	},
	{
		"kind": "narration",
		"text": "{D} 冲你眨眨眼，像一只正摇着尾巴指望你带它去公园扔飞盘的小狗。"
	},
	{
		"kind": "dialogue",
		"speaker": "姜恩彩",
		"text": "角落里那个紫色衣服的，也是个主舞路线的，叫 {B}。{B}，醒醒。"
	},
	{
		"kind": "dialogue",
		"speaker": "B",
		"text": "……我醒着呢。"
	},
	{
		"kind": "dialogue",
		"speaker": "姜恩彩",
		"text": "醒着就坐好，别让新同事觉得我们团招人标准这么低。"
	},
	{
		"kind": "narration",
		"text": "{B} 鼻尖轻轻皱了一下，人慢吞吞地坐直身体，怀里的靠枕顺势滑到腿边。他抬手揉了一把翘起的浅发，又低头扯了扯皱巴巴的紫色长袖，把衣摆理平，动作里带着一点刚睡醒的迟缓。终于，他把视线对准你，笑容张扬。"
	},
	{
		"kind": "dialogue",
		"speaker": "B",
		"text": "你好呀，我是 {B}。刚刚那个属于起床缓冲，不属于工作状态。"
	},
	{
		"kind": "narration",
		"text": "介绍到矮桌边时，姜恩彩那像发牌一样随意的动作停顿了一下。"
	},
	{
		"kind": "dialogue",
		"speaker": "姜恩彩",
		"text": "还有这位，{C}。"
	},
	{
		"kind": "narration",
		"text": "不知为何，她的话头突兀地悬在了半空。她看着 {C}，嘴唇微动，似乎正费力地把某个差点脱口而出的词硬生生咽回肚子里，最后干巴巴地接上。"
	},
	{
		"kind": "dialogue",
		"speaker": "姜恩彩",
		"text": "……综合素质比较全面。"
	},
	{
		"kind": "narration",
		"text": "男生一直挂在脸上的笑出现了不到半秒的裂痕。杯壁上的水珠顺着他的指节砸向地面，他端着咖啡的手微不可察地一僵。但这僵硬消失得太快了，快到像是个错觉。他微微低头，就着那个斜靠的姿势咬住塑料吸管，漫不经心地吸了一口，冰块在杯底晃出散漫的动静。"
	},
	{
		"kind": "dialogue",
		"speaker": "C",
		"text": "恩彩姐，你这套词背得也太勉强了吧？"
	},
	{
		"kind": "narration",
		"text": "他咬着吸管含混不清地笑了一声，眼角的弧度又恢复了那种恰到好处的亲近，甚至还带着点游刃有余的调侃。"
	},
	{
		"kind": "dialogue",
		"speaker": "C",
		"text": "可别让 xx 姐以为我是个没有亮点的废物啊。"
	},
	{
		"kind": "narration",
		"text": "姜恩彩没接他的话茬。她移开视线，硬邦邦地又补了一句。"
	},
	{
		"kind": "dialogue",
		"speaker": "姜恩彩",
		"text": "主要……作曲能力很突出。"
	},
	{
		"kind": "narration",
		"text": "语气里带着她今天早上绝无仅有的谨慎。空气里有种说不上来的微妙。"
	},
	{
		"kind": "dialogue",
		"speaker": "姜恩彩",
		"text": "最后那个，{E}。"
	},
	{
		"kind": "narration",
		"text": "姜恩彩朝单人椅的方向扬了扬下巴，语气简短。男生没有起身。他的一只手臂闲闲地搭在座椅扶手上，只是隔着几步远的距离，冲你极轻地点了下头。"
	},
	{
		"kind": "dialogue",
		"speaker": "E",
		"text": "你好。"
	},
	{
		"kind": "narration",
		"text": "嗓音微沉，语调平平。礼貌给得挑不出错，但也一点没多给。许是空气里的沉默就连姜恩彩也觉得有些难熬，她补上一句。"
	},
	{
		"kind": "dialogue",
		"speaker": "姜恩彩",
		"text": "词写得不错，rap 挺稳的。"
	},
	{
		"kind": "dialogue",
		"speaker": "D",
		"text": "何止是稳啊。"
	},
	{
		"kind": "narration",
		"text": "{D} 刚消停没半分钟，又从沙发那边探出个毛茸茸的脑袋。"
	},
	{
		"kind": "dialogue",
		"speaker": "D",
		"text": "xx 姐，你别看他平时不怎么说话，戴着副眼镜像个三好学生似的——但凡他要是看谁不顺眼，骂人的词儿能连着押三个韵都不带喘气的！"
	},
	{
		"kind": "narration",
		"text": "{E} 连眼皮都没掀。他终于把视线从虚空里收了回来，偏过头，好整以暇地看着 {D} 那头乱蓬蓬的卷发。修长的手指搭在膝盖的手机壳上，指腹漫不经心地摩挲了一下边缘。"
	},
	{
		"kind": "dialogue",
		"speaker": "E",
		"text": "小 {D} 啊，你要是现在闭嘴呢，接下来的半分钟里，我可以不用向她展示这个技能。"
	},
	{
		"kind": "dialogue",
		"speaker": "D",
		"text": "……行吧，当我没说。"
	},
	{
		"kind": "narration",
		"text": "{D} 缩了缩脖子，非常识相地把剩下的半个音节咽了回去，一骨碌倒回沙发里。"
	}
]

var _reveal_slots: Dictionary = {}
var _revealed_characters: Dictionary = {}
var _speaker_portraits: Dictionary = {}
var _typing := false
var _skip_typing := false
var _waiting_for_advance := false
var _advance_buffered := false
var _input_locked := false
var _last_input_time := -1000
var _intro_stage_active := false


func _ready() -> void:
	preload("res://scripts/ui/story_frame.gd").pair(
		narration_box, narration_body, dialogue_box, dialogue_body, dialogue_speaker, hint,
		self, func(): next_requested.emit()
	)
	_collect_nodes()
	_prepare_scene()
	call_deferred("_run_story")


func _input(event: InputEvent) -> void:
	if _input_locked or not _is_advance_event(event):
		return

	var now := Time.get_ticks_msec()
	if now - _last_input_time < 120:
		return
	_last_input_time = now
	get_viewport().set_input_as_handled()

	if _typing:
		_skip_typing = true
	elif _waiting_for_advance:
		next_requested.emit()
	else:
		_advance_buffered = true


func _is_advance_event(event: InputEvent) -> bool:
	if event is InputEventMouseButton:
		return event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if event is InputEventScreenTouch:
		return event.pressed
	return event.is_action_pressed("ui_accept")


func _collect_nodes() -> void:
	# 五框出场节点，不需要 Tag。
	for character_id in REVEAL_ORDER:
		var slot := frame_row.get_node(character_id) as Panel
		_reveal_slots[character_id] = {
			"slot": slot,
			"portrait": slot.get_node("Portrait") as TextureRect,
			"dim": slot.get_node("Dim") as ColorRect,
			"flash": slot.get_node("Flash") as ColorRect,
			"border": slot.get_node("Border") as Panel
		}

	# 正常人物对话使用左下角 speaker 立绘。
	for character_id in ALL_CHARACTERS:
		_speaker_portraits[character_id] = (
			speaker_portrait_root.get_node(character_id)
		)

func _resolve_story_text(text: String) -> String:
	var current_player_name := Global.get_player_name()

	var resolved_text := text.replace(
		"{player_name}",
		current_player_name
	)
	return Global.resolve_character_names(resolved_text)
	
func _prepare_scene() -> void:
	dialogue_box.hide()
	narration_box.hide()
	reveal_stage.hide()
	dark_overlay.hide()
	hint.hide()

	# 开场固定为走廊；第二句旁白结束后再淡入休息室。
	corridor_background.modulate = Color.WHITE
	lounge_background.modulate = Color.WHITE
	corridor_background.show()
	lounge_background.hide()

	dark_overlay.material = null
	fade_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	reveal_stage.z_index = 20
	dialogue_box.z_index = 100
	narration_box.z_index = 100
	speaker_portrait_root.z_index = 110

	dialogue_box.modulate = Color.WHITE
	narration_box.modulate = Color.WHITE

	reveal_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_background.color = Color("#07080C")
	frame_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame_row.add_theme_constant_override("separation", 10)

	fade_layer.color = Color.BLACK
	fade_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_layer.modulate = Color(1.0, 1.0, 1.0, 0.0)
	dark_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dark_overlay.modulate = Color(1.0, 1.0, 1.0, 0.0)

	_configure_reveal_slots()
	_reset_reveal_stage()

	for character_id in ALL_CHARACTERS:
		var portrait = _speaker_portraits[character_id]
		portrait.hide()
		portrait.modulate = Color(1.0, 1.0, 1.0, 0.0)


func _run_story() -> void:
	for beat in STORY:
		var beat_kind := String(beat["kind"])
		var beat_text := ""

		if beat.has("text"):
			beat_text = _resolve_story_text(
				String(beat["text"])
			)

		if _intro_stage_active and beat_kind != "intro":
			await _leave_intro_stage()

		match beat_kind:
			"intro":
				await _show_character_intro(
					String(beat["character"]),
					beat_text
				)

			"narration":
				await _show_narration_pages(beat_text)

			"background":
				await _change_background(
					String(beat["target"])
				)

			"dialogue":
				await _show_dialogue_pages(
					String(beat["speaker"]),
					beat_text
				)

	dialogue_box.hide()
	narration_box.hide()
	_hide_all_speaker_portraits()
	hint.hide()


func _show_character_intro(character_id: String, description: String) -> void:
	if not _intro_stage_active:
		await _enter_intro_stage()

	# 先显示该角色的完整描写；旁白框不显示名字。
	_clear_and_hide_text_boxes()
	hint.hide()
	_hide_all_speaker_portraits()
	await _show_narration_pages(description)

	# 描写完成后保留旁白框及当前文字，直接播放角色卡片出场。
	_input_locked = true
	hint.hide()
	_hide_all_speaker_portraits()

	# 不改变框闪烁、彩光、人物渐显或内晕染效果。
	await _reveal_character_card(character_id)
	_input_locked = false


func _change_background(target: String) -> void:
	_input_locked = true
	_clear_and_hide_text_boxes()
	hint.hide()
	_hide_all_speaker_portraits()

	# Fade 先遮黑，画面全黑时交换背景，再从黑色淡入。
	await _tween_alpha(
		fade_layer,
		1.0,
		background_fade_duration
	)

	match target:
		"corridor":
			corridor_background.show()
			lounge_background.hide()
		"lounge":
			corridor_background.hide()
			lounge_background.show()
		_:
			push_warning("未知背景：%s" % target)

	if background_fade_hold > 0.0:
		await get_tree().create_timer(
			background_fade_hold
		).timeout

	await _tween_alpha(
		fade_layer,
		0.0,
		background_fade_duration
	)
	_input_locked = false


func _enter_intro_stage() -> void:
	_input_locked = true
	_clear_and_hide_text_boxes()
	hint.hide()
	_hide_all_speaker_portraits()

	await _tween_alpha(fade_layer, 1.0, 0.25)

	_reset_reveal_stage()
	reveal_stage.show()
	_intro_stage_active = true

	await _tween_alpha(fade_layer, 0.0, 0.30)
	await get_tree().create_timer(0.16).timeout

	_input_locked = false


func _leave_intro_stage() -> void:
	_input_locked = true
	_clear_and_hide_text_boxes()
	hint.hide()

	await _tween_alpha(fade_layer, 1.0, 0.25)
	reveal_stage.hide()
	_hide_all_speaker_portraits()
	_intro_stage_active = false

	await _tween_alpha(fade_layer, 0.0, 0.30)
	_input_locked = false


func _show_narration_pages(text: String) -> void:
	# 所有旁白都不显示左下角 speaker 立绘，也不显示名字。
	_hide_all_speaker_portraits()
	dialogue_box.hide()
	narration_box.modulate = Color.WHITE
	narration_body.text = ""
	narration_body.visible_characters = 0
	narration_box.show()

	for page in _paginate(text, narration_page_length):
		await _type_and_wait(narration_body, page)


func _show_dialogue_pages(speaker: String, text: String) -> void:
	# 正常人物对话只显示 SpeakerPortraitRoot 中的当前说话者。
	_show_only_speaker_portrait(speaker)

	narration_box.hide()
	dialogue_box.modulate = Color.WHITE
	dialogue_body.text = ""
	dialogue_body.visible_characters = 0
	dialogue_box.show()
	dialogue_speaker.text = Global.get_character_name(speaker)
	dialogue_speaker.add_theme_color_override(
		"font_color",
		SPEAKER_NAME_PALETTE.color_for(Global.get_character_name(speaker))
	)

	for page in _paginate(text, dialogue_page_length):
		await _type_and_wait(dialogue_body, page)


func _reset_reveal_stage() -> void:
	_revealed_characters.clear()

	for character_id in REVEAL_ORDER:
		var data: Dictionary = _reveal_slots[character_id]
		var portrait: TextureRect = data["portrait"]
		var dim: ColorRect = data["dim"]
		var flash: ColorRect = data["flash"]
		var border: Panel = data["border"]
		var inner_glow: Panel = data["inner_glow"]

		portrait.hide()
		portrait.pivot_offset = portrait.size * 0.5
		portrait.scale = Vector2.ONE * portrait_zoom
		_set_alpha(portrait, 0.0)

		dim.show()
		dim.color = Color.BLACK
		_set_alpha(dim, unrevealed_dim_alpha)

		# Flash 是独立的彩色光层，初始完全透明。
		flash.material = null
		flash.color = _neon_color(character_id)
		flash.show()
		_set_alpha(flash, 0.0)

		# Border 始终显示，不参与 Flash 的透明度动画。
		_set_border_style(border, Color("#4B5060"))
		_set_alpha(border, 1.0)
		border.show()

		# 内侧光晕会在该角色闪烁完成后才渐入。
		_set_inner_glow_style(
			inner_glow,
			_neon_color(character_id)
		)
		_set_alpha(inner_glow, 0.0)
		inner_glow.hide()


func _reveal_character_card(character_id: String) -> void:
	if not _reveal_slots.has(character_id):
		push_error("RevealStage 找不到角色框：%s" % character_id)
		return

	if bool(_revealed_characters.get(character_id, false)):
		return

	var data: Dictionary = _reveal_slots[character_id]
	var portrait: TextureRect = data["portrait"]
	var dim: ColorRect = data["dim"]
	var flash: ColorRect = data["flash"]
	var border: Panel = data["border"]
	var inner_glow: Panel = data["inner_glow"]
	var accent := _neon_color(character_id)

	# 边框切换成角色颜色后始终保持显示。
	_set_border_style(border, accent)
	_set_alpha(border, 1.0)
	border.show()

	# 只有独立的彩色光层渐入渐出。
	flash.material = null
	flash.color = accent
	flash.show()
	_set_alpha(flash, 0.0)

	for _flash_index in range(flash_count):
		var blink := create_tween()
		blink.set_trans(Tween.TRANS_SINE)
		blink.set_ease(Tween.EASE_IN_OUT)

		blink.tween_property(
			flash,
			"modulate:a",
			flash_peak_alpha,
			flash_in_duration
		)

		if flash_hold_duration > 0.0:
			blink.tween_interval(flash_hold_duration)

		blink.tween_property(
			flash,
			"modulate:a",
			0.0,
			flash_out_duration
		)
		await blink.finished

		if (
			_flash_index < flash_count - 1
			and flash_gap_duration > 0.0
		):
			await get_tree().create_timer(
				flash_gap_duration
			).timeout

	# 闪烁结束后，彩色光彻底消失，边框继续显示。
	_set_alpha(flash, 0.0)

	# 实线边框不变，内侧晕染从透明柔和出现。
	_set_inner_glow_style(inner_glow, accent)
	_set_alpha(inner_glow, 0.0)
	inner_glow.show()

	portrait.show()
	portrait.pivot_offset = portrait.size * 0.5
	portrait.scale = (
		Vector2.ONE
		* portrait_zoom
		* reveal_start_scale
	)
	_set_alpha(portrait, 0.0)

	var reveal := create_tween()
	reveal.set_parallel(true)
	reveal.set_trans(Tween.TRANS_QUAD)
	reveal.set_ease(Tween.EASE_OUT)
	reveal.tween_property(
		portrait,
		"modulate:a",
		1.0,
		reveal_duration
	)
	reveal.tween_property(
		portrait,
		"scale",
		Vector2.ONE * portrait_zoom,
		reveal_duration
	)
	reveal.tween_property(
		dim,
		"modulate:a",
		revealed_dim_alpha,
		reveal_duration
	)
	reveal.tween_property(
		border,
		"modulate:a",
		1.0,
		reveal_duration
	)
	reveal.tween_property(
		inner_glow,
		"modulate:a",
		1.0,
		inner_glow_fade_duration
	)
	await reveal.finished

	_revealed_characters[character_id] = true


func _configure_reveal_slots() -> void:
	for character_id in REVEAL_ORDER:
		var data: Dictionary = _reveal_slots[character_id]
		var slot: Panel = data["slot"]
		var portrait: TextureRect = data["portrait"]
		var dim: ColorRect = data["dim"]
		var flash: ColorRect = data["flash"]
		var border: Panel = data["border"]

		slot.clip_contents = true
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		flash.material = null
		border.mouse_filter = Control.MOUSE_FILTER_IGNORE
		flash.z_index = 8
		border.z_index = 10

		# 自动创建内侧光晕层，场景树里不需要手动添加节点。
		var inner_glow := Panel.new()
		inner_glow.name = "InnerGlowRuntime"
		inner_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner_glow.z_index = 9
		slot.add_child(inner_glow)
		inner_glow.set_anchors_and_offsets_preset(
			Control.PRESET_FULL_RECT
		)

		data["inner_glow"] = inner_glow
		_reveal_slots[character_id] = data

		var background_style := StyleBoxFlat.new()
		background_style.bg_color = Color("#11131A")
		_set_corner_radius(background_style, corner_radius)
		slot.add_theme_stylebox_override(
			"panel",
			background_style
		)


func _set_border_style(border: Panel, color: Color) -> void:
	var border_style := StyleBoxFlat.new()
	border_style.bg_color = Color.TRANSPARENT
	border_style.border_color = color
	border_style.border_width_left = border_width
	border_style.border_width_top = border_width
	border_style.border_width_right = border_width
	border_style.border_width_bottom = border_width
	_set_corner_radius(border_style, corner_radius)
	border.add_theme_stylebox_override("panel", border_style)


func _set_inner_glow_style(
	inner_glow: Panel,
	color: Color
) -> void:
	var glow_style := StyleBoxFlat.new()

	# 透明中心 + border_blend 会让颜色从边缘向内部逐渐消失。
	glow_style.bg_color = Color(color, 0.0)
	glow_style.border_color = Color(color, inner_glow_alpha)
	glow_style.border_blend = true
	glow_style.draw_center = true
	glow_style.anti_aliasing = true
	glow_style.anti_aliasing_size = 1.0

	glow_style.border_width_left = inner_glow_width
	glow_style.border_width_top = inner_glow_width
	glow_style.border_width_right = inner_glow_width
	glow_style.border_width_bottom = inner_glow_width

	_set_corner_radius(
		glow_style,
		corner_radius + inner_glow_width
	)
	inner_glow.add_theme_stylebox_override(
		"panel",
		glow_style
	)


func _set_corner_radius(style: StyleBoxFlat, radius: int) -> void:
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius


func _set_alpha(node: CanvasItem, alpha: float) -> void:
	node.modulate = Color(1.0, 1.0, 1.0, alpha)


func _type_and_wait(label, text: String) -> void:
	hint.hide()
	label.text = text
	label.visible_characters = 0
	_skip_typing = false
	_typing = true

	var total_characters := text.length()
	var duration := maxf(type_speed * float(total_characters), 0.01)
	var typing_tween := create_tween()
	typing_tween.tween_property(
		label,
		"visible_characters",
		total_characters,
		duration
	)

	while typing_tween.is_running():
		await get_tree().process_frame
		if _skip_typing:
			typing_tween.kill()
			label.visible_characters = -1
			break

	label.visible_characters = -1
	_typing = false
	await _wait_for_next()


func _wait_for_next() -> void:
	hint.text = CONTINUE_HINT_STYLE.TEXT
	hint.show()
	_waiting_for_advance = true

	if _advance_buffered:
		_advance_buffered = false
	else:
		await next_requested

	_waiting_for_advance = false
	hint.hide()


func _clear_and_hide_text_boxes() -> void:
	dialogue_body.text = ""
	dialogue_body.visible_characters = 0
	dialogue_speaker.text = ""
	narration_body.text = ""
	narration_body.visible_characters = 0
	dialogue_box.hide()
	narration_box.hide()


func _hide_all_speaker_portraits() -> void:
	for character_id in ALL_CHARACTERS:
		var portrait = _speaker_portraits[character_id]
		portrait.hide()
		portrait.modulate = Color(1.0, 1.0, 1.0, 0.0)


func _show_only_speaker_portrait(character_id: String) -> void:
	_hide_all_speaker_portraits()

	if not _speaker_portraits.has(character_id):
		return

	var portrait = _speaker_portraits[character_id]
	portrait.modulate = Color.WHITE
	portrait.show()


func _tween_alpha(node: CanvasItem, target_alpha: float, duration: float) -> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(node, "modulate:a", target_alpha, duration)
	await tween.finished


func _character_color(character_id: String) -> Color:
	var color_code := String(
		CHARACTER_COLOR_CODES.get(character_id, "#F4F1EA")
	)
	return Color(color_code)


func _neon_color(character_id: String) -> Color:
	var base_color := _character_color(character_id)

	return Color.from_hsv(
		base_color.h,
		clampf(maxf(base_color.s * 1.4, 0.65), 0.0, 1.0),
		1.0,
		1.0
	)


func _paginate(text: String, preferred_length: int) -> Array[String]:
	var pages: Array[String] = []
	var current := ""
	var soft_breaks := "，、；："
	var hard_breaks := "。！？!?…"
	var soft_limit := maxi(preferred_length - 18, 20)
	var hard_limit := preferred_length + 22

	for character in text:
		current += character
		var can_break_soft := (
			current.length() >= soft_limit
			and soft_breaks.contains(character)
		)
		var can_break_hard := (
			current.length() >= preferred_length
			and hard_breaks.contains(character)
		)
		var must_break := current.length() >= hard_limit

		if can_break_soft or can_break_hard or must_break:
			pages.append(current.strip_edges())
			current = ""

	if not current.strip_edges().is_empty():
		pages.append(current.strip_edges())

	return pages

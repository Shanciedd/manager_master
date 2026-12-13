extends Control

const SPEAKER_NAME_PALETTE := preload("res://scripts/ui/speaker_name_palette.gd")
const CONTINUE_HINT_STYLE := preload("res://scripts/ui/continue_hint_style.gd")

## 人物初登场 V2：五份加密档案依次解锁，随后进入常规对话。
## 设计分辨率：1152 × 648。

signal next_requested
signal sequence_finished

@export_range(0.005, 0.2, 0.005) var type_speed := 0.028
@export_range(40, 140, 1) var narration_page_length := 82
@export_range(30, 120, 1) var dialogue_page_length := 68

@export_group("Archive Opening")
@export_range(0.2, 1.5, 0.05) var archive_flash_out_duration := 0.60
@export_range(0.2, 1.5, 0.05) var archive_header_fade_duration := 0.65
@export_range(0.2, 1.5, 0.05) var archive_card_entrance_duration := 0.80
@export_range(0.1, 1.0, 0.05) var archive_card_fade_duration := 0.50
@export_range(0.02, 0.5, 0.01) var archive_card_interval := 0.18
@export_range(0.1, 1.2, 0.05) var archive_settle_delay := 0.55

const CARD_SIZE := Vector2(216.0, 426.0)
const CARD_GAP := 8.0
const SLOT_ORDER := ["A", "B", "C", "D", "E"]
const ALL_SPEAKERS := ["姜恩彩", "A", "B", "C", "D", "E"]
const NEXT_SCENE := "res://scenes/剧情/intro_03.tscn"

const CHARACTER_COLORS := {
	"姜恩彩": "#E984B4",
	"A": "#FF6863",
	"B": "#C892FF",
	"C": "#74D3FF",
	"D": "#70F0BE",
	"E": "#FFB86A"
}

const SILHOUETTE_BACKGROUND: Texture2D = preload(
	"res://Asset/UI/intro_02_v2/silhouette_bg.png"
)
const SILHOUETTE_FRAME: Texture2D = preload(
	"res://Asset/UI/intro_02_v2/silhouette_frame.png"
)
const QUESTION_TEXTURE: Texture2D = preload(
	"res://Asset/character/intro_02_v2/question.png"
)
const HUD_FONT: Font = preload("res://Asset/front/1.ttf")

const CARD_ASSETS := {
	"A": {
		"background": preload("res://Asset/UI/intro_02_v2/A_bg.png"),
		"frame": preload("res://Asset/UI/intro_02_v2/A_frame.png"),
		"portrait": preload("res://Asset/character/intro_02_v2/A.png"),
		"silhouette": preload("res://Asset/character/intro_02_v2/A_silhouette.png")
	},
	"B": {
		"background": preload("res://Asset/UI/intro_02_v2/B_bg.png"),
		"frame": preload("res://Asset/UI/intro_02_v2/B_frame.png"),
		"portrait": preload("res://Asset/character/intro_02_v2/B.png"),
		"silhouette": preload("res://Asset/character/intro_02_v2/B_silhouette.png")
	},
	"C": {
		"background": preload("res://Asset/UI/intro_02_v2/C_bg.png"),
		"frame": preload("res://Asset/UI/intro_02_v2/C_frame.png"),
		"portrait": preload("res://Asset/character/intro_02_v2/C.png"),
		"silhouette": preload("res://Asset/character/intro_02_v2/C_silhouette.png")
	},
	"D": {
		"background": preload("res://Asset/UI/intro_02_v2/D_bg.png"),
		"frame": preload("res://Asset/UI/intro_02_v2/D_frame.png"),
		"portrait": preload("res://Asset/character/intro_02_v2/D.png"),
		"silhouette": preload("res://Asset/character/intro_02_v2/D_silhouette.png")
	},
	"E": {
		"background": preload("res://Asset/UI/intro_02_v2/E_bg.png"),
		"frame": preload("res://Asset/UI/intro_02_v2/E_frame.png"),
		"portrait": preload("res://Asset/character/intro_02_v2/E.png"),
		"silhouette": preload("res://Asset/character/intro_02_v2/E_silhouette.png")
	}
}

const STORY := [
	{"kind": "narration", "text": "姜恩彩在走廊尽头停下，指尖抵住半掩的门板，一推。"},
	{"kind": "narration", "text": "门轴轻转，里头的说笑声混着空调冷气，跟明亮的光线一起涌向你。"},
	{"kind": "background", "target": "lounge"},
	{"kind": "narration", "text": "休息间比想象中的宽敞。百叶窗把早上的阳光切成整齐的亮条，斜斜地搭在深灰色的L形沙发和原木色的矮桌上。"},
	{"kind": "narration", "text": "桌上横七竖八地躺着几个捏瘪的纸杯，一袋撕开口子的吐司正散发着淡淡的甜香。你跟在姜恩彩身后迈进门，眼前的画面像被按了快门，瞬间定格。"},
	{"music": "short_music", "kind": "archive"},
	{"kind": "reveal", "character": "D", "text": "坐在沙发边的绿发男生最先回过头。"},
	{"kind": "narration", "keep_reveal_stage": true, "text": "视线碰上的瞬间，那双浅蓝的眼睛弯了弯，亮晶晶的。他笑起来，露出两颗尖尖的小虎牙，毛茸茸的头发显得格外松软。"},
	{"kind": "reveal", "character": "A", "text": "沙发中间的男生坐得板正。"},
	{"kind": "narration", "keep_reveal_stage": true, "text": "身穿涂鸦上衣、腰系红色格纹衬衫，本是活泼的搭配，但衣领、袖口都整理得服服帖帖，没有一丝松散。一双异色瞳片替他添了几分锋利，整个人的气质却依旧沉静。"},
	{"kind": "narration", "keep_reveal_stage": true, "text": "他朝你轻轻点了一下头，算作问候。"},
	{"kind": "reveal", "character": "B", "text": "远侧的沙发，一团浅灰的脑袋陷在靠垫堆里。"},
	{"kind": "narration", "keep_reveal_stage": true, "text": "身上那件紫色背心被睡姿揉得皱皱巴巴，领口松松垮垮地歪向一侧，坐姿毫无章法。听见开门声，他像刚被从梦里拽出来一样，费劲地抬起脸，身上亮晶晶的小配饰随动作晃出细碎的光。"},
	{"kind": "reveal", "character": "C", "text": "茶几边上靠着的男生离你最近。门推开时，他正低头给吉他调弦。"},
	{"kind": "narration", "keep_reveal_stage": true, "text": "蓝色短发修剪得很有层次，发尾自然翘起，几枚彩色发夹别在发侧，呼之欲出是一种随性又精致的时尚。他抬起头，迎上你视线的一秒内，脸上已经切换出了一个极具亲和力的笑。"},
	{"kind": "reveal", "character": "E", "text": "坐在单人椅上的男生，一头金色长发张扬得耀眼。"},
	{"kind": "narration", "keep_reveal_stage": true, "text": "宽松的针织背心、做旧的牛仔裤，再加上腰间零碎的古玩挂件，活脱脱一副浓烈打扮。可偏偏他的眼睛淡得像覆着一层薄雾，平平地看了你一眼，又收回了目光。"},
	{"kind": "narration", "music": "background_music", "text": "姜恩彩的高跟鞋踩进屋里，刚才还七扭八歪的几个人不约而同地坐直了起来，空气里那股子散漫劲儿瞬间没了踪迹。 "},
	{"kind": "thought", "text": "哇，这就“新人美”吗……果然是练习生啊，和我实习遇到的那些知名艺人完全不一样啊！"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "哟，都在啊。"},
	{"kind": "narration", "text": "姜恩彩扫了一圈，语气跟刚才在电梯里念备忘录时没两样，听不出什么隆重感。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "给你们介绍一下。这是{player_name}，从今天起开始负责你们的日常工作安排。以后工作和生活上有什么事，直接找她。"},
	{"kind": "narration", "text": "屋子里五道目光重新砸在你身上，分量和温度各不相同。"},
	{"kind": "dialogue", "speaker": "你", "text": "大家好，我是{player_name}。"},
	{"kind": "narration", "text": "你熟练地弯下腰，一个标准的九十度鞠躬。"},
	{"kind": "dialogue", "speaker": "你", "text": "今天也是我第一天入职，希望能和大家好好相处。"},
	{"kind": "narration", "text": "姜恩彩点点头，似乎完全没有让练习生们自我介绍的打算，在你说完之后就自顾自地介绍了起来。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "那个红头发的，叫韩叙言，练习时长最久的，人也很[color=#C95A4C]细心[/color]。你有什么不懂的可以问他。"},
	{"kind": "narration", "text": "原本坐在沙发中间的那个练习生闻言，起身站稳，他比坐着时显得更高一些，外套随着动作平整落下。"},
	{"kind": "narration", "text": "他先朝姜恩彩点了一下头，又将目光落到你身上，微微鞠躬示意。"},
	{"kind": "dialogue", "speaker": "A", "text": "你好，我是{A}。很高兴认识你。"},
	{"kind": "narration", "text": "你对上{A}的视线，朝他点了点头。为了不打断姜恩彩的介绍节奏，只是小声地回了句“很高兴认识你”。"},
	{"kind": "narration", "text": "接着，姜恩彩的指尖点向{A}身旁的那个卷毛脑袋。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "那个绿色头发的，叫达米亚诺·德·普罗齐达。"},
	{"kind": "dialogue", "speaker": "你", "text": "达米尼亚诺·啥·啥啥啥啥？"},
	{"kind": "narration", "text": "姜恩彩噗嗤一笑。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "很拗口吧，叫他达米就行。我们都这么叫。"},
	{"kind": "narration", "text": "被点到名的那个练习生转过头来，早晨的阳光刚好漫过他的侧脸，勾勒出比寻常人更深邃挺拔的眉眼轮廓，偏生面部线条又带着东方人特有的干净与柔和。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "意韩混血，舞跳得还行，以前是个翻跳博主。"},
	{"kind": "narration", "text": "达米抓了抓自己后脑勺的卷发，露出一丝毫无攻击性的傻笑。"},
	{"kind": "dialogue", "speaker": "D", "text": "哎，恩彩姐，只是「还行」吗？"},
	{"kind": "narration", "text": "视线碰上的瞬间，他微圆的眼睛很轻地眨了一下。晨光刚好越过他的鼻梁落进眼底，把瞳孔里那点天然的碧蓝色照得透亮。"},
	{"kind": "dialogue", "speaker": "D", "text": "{player_name}姐姐，其实我很厉害的来着。我来这儿之前，有好几家公司抢着挖呢！"},
	{"kind": "narration", "text": "他说话时语速极快，声音带着少年人特有的清亮，双手在空中夸张地比划着。"},
	{"kind": "thought", "text": "第一次见到有意大利血统的人，这手势丰富度完全符合刻板印象啊……"},
	{"kind": "narration", "text": "你冲达米笑了笑，正要回答时，茶几边上的男生低头笑出了声。"},
	{"kind": "narration", "text": "他慵懒地倚在饮水机旁，指骨修长的手叩了叩冰美式的杯壁，沁出的冷凝水已经润湿了他的指腹。"},
	{"kind": "dialogue", "speaker": "？", "text": "行了，别一上来就跟人套近乎，人家不吃你这一套。"},
	{"kind": "dialogue", "speaker": "D", "text": "我说的是大实话啊！而且你怎么知道人家不吃我这一套。"},
	{"kind": "narration", "text": "达米冲你眨眨眼，像一只正摇着尾巴指望你带它去公园扔飞盘的小狗。"},
	{"kind": "narration", "text": "姜恩彩就像是没听到他们的对话似的，丝毫不受打扰。她的目光落在了沙发角落的一个靠垫堆里。你顺着她的目光看过去，这才发现，原来刚刚从靠垫堆里坐起来的那个人，不知何时又藏到了底下去。"},
	{"kind": "thought", "text": "哦莫，这孩子睡眠质量挺好。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "角落里那个紫色衣服的，也是个主舞路线的，叫{B}。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "{B}，醒醒。"},
	{"kind": "narration", "text": "靠垫堆里的人懒洋洋地动了动肩膀，声音闷闷地飘出来。"},
	{"kind": "dialogue", "speaker": "B", "text": "……我醒着呢。"},
	{"kind": "narration", "text": "姜恩彩瞥了他一眼。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "醒着就坐好，别让新同事觉得我们团招人标准这么低。"},
	{"kind": "narration", "text": "{B}鼻尖轻轻皱了一下，人慢吞吞地坐直身体，怀里的靠枕顺势滑到腿边。他抬手揉了一把翘起的浅发，又低头扯了扯皱巴巴的紫色长袖，把衣摆理平，动作里带着一点刚睡醒的迟缓。终于，他把视线对准你，笑容张扬。"},
	{"kind": "dialogue", "speaker": "B", "text": "你好呀，我是{B}。刚刚那个属于起床缓冲，不属于工作状态。"},
	{"kind": "narration", "text": "你也朝他笑着点了点头。"},
	{"kind": "dialogue", "speaker": "你", "text": "嗯嗯，起床缓冲，我懂的。"},
	{"kind": "narration", "text": "{B}会心一笑，又缩回了垫子里。"},
	{"kind": "narration", "text": "介绍到刚才和达米搭话的那个靠在饮水机旁的男生时，姜恩彩原本随意的动作停顿了一下。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "还有这位，{C}。"},
	{"kind": "narration", "text": "不知为何，她的话头突兀地悬在了半空。她看着这个蓝色头发的男生，嘴唇微动，似乎正费力地把某个差点脱口而出的词硬生生咽回肚子里，最后干巴巴地接上。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "……综合素质比较全面。"},
	{"kind": "narration", "text": "一直挂在脸上的笑出现了不到半秒的裂痕。杯壁上的水珠顺着他的指节砸向地面，{C}端着咖啡的手微不可察地一僵。但这僵硬消失得太快了，快到像是个错觉。他微微低头，就着那个斜靠的姿势咬住塑料吸管，漫不经心地吸了一口，冰块在杯底晃出散漫的动静。"},
	{"kind": "thought", "text": "嗯……？这是什么氛围？不对劲，非常不对劲！"},
	{"kind": "dialogue", "speaker": "C", "text": "恩彩姐，你这套词背得也太勉强了吧？"},
	{"kind": "narration", "text": "他咬着吸管含混不清地笑了一声，眼角的弧度又恢复了那种恰到好处的亲近，甚至还带着点游刃有余的调侃。"},
	{"kind": "dialogue", "speaker": "C", "text": "可别让{player_name}姐以为我是个没有亮点的废物啊。"},
	{"kind": "dialogue", "speaker": "你", "text": "不会不会，咱们Mimeow可不养闲人，更何况还是出道组呢……"},
	{"kind": "narration", "text": "你小心翼翼地打圆场并没有得到姜恩彩的回应，{C}倒是笑着，隔空对你举了举手中的咖啡，动作很随意，和姜恩彩的僵硬形成了鲜明的对比。"},
	{"kind": "narration", "text": "姜恩彩移开视线，又干巴巴地补了一句。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "主要……作曲能力很突出。"},
	{"kind": "narration", "text": "语气里带着她今天早上绝无仅有的谨慎。你赶忙点头回应。"},
	{"kind": "dialogue", "speaker": "你", "text": "嗯嗯，我知道了。"},
	{"kind": "narration", "text": "气氛依旧非常微妙。{C}带着安抚意味的眼神看向你，似乎还想说点什么，却被姜恩彩硬生生打断了。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "最后那个，{E}。"},
	{"kind": "narration", "text": "姜恩彩朝单人椅的方向扬了扬下巴，语气简短。"},
	{"kind": "narration", "text": "你看过去。那是一个染着金发的男生，小麦色的皮肤比发色还深一些，与他安静冷冽的气场显得有些不搭调。"},
	{"kind": "narration", "text": "{E}没有起身。他的一只手臂闲闲地搭在座椅扶手上，只是隔着几步远的距离，冲你极轻地点了下头。"},
	{"kind": "dialogue", "speaker": "E", "text": "你好。"},
	{"kind": "narration", "text": "嗓音微沉，语调平平，视线虽然朝向你，却好像透过你聚焦在虚空上似的。"},
	{"kind": "dialogue", "speaker": "你", "text": "啊，你好。"},
	{"kind": "narration", "text": "你点头回应，不知是不是受到他的感染，也没有多说什么。"},
	{"kind": "thought", "text": "这么I的人真的能当爱豆吗……"},
	{"kind": "narration", "text": "许是空气里的沉默就连姜恩彩也觉得有些难熬，她补上一句。"},
	{"kind": "dialogue", "speaker": "姜恩彩", "text": "词写得不错，[color=#D49A32]rap挺稳的[/color]。"},
	{"kind": "dialogue", "speaker": "D", "text": "何止是稳啊。"},
	{"kind": "narration", "text": "达米刚消停没半分钟，又从沙发那边探出个毛茸茸的脑袋。"},
	{"kind": "dialogue", "speaker": "D", "text": "{player_name}姐，你别看他平时不怎么说话，安安静静像个三好学生似的——但凡他要是看谁不顺眼，骂人的词儿能连着押三个韵都不带喘气的！"},
	{"kind": "narration", "text": "{E}连眼皮都没掀。。"},
	{"kind": "narration", "text": "他终于把视线从虚空里收了回来，偏过头，好整以暇地看着达米那头乱蓬蓬的卷发。修长的手指搭在膝盖的手机壳上，指腹漫不经心地摩挲了一下边缘。"},
	{"kind": "dialogue", "speaker": "E", "text": "小达米啊，你要是现在闭嘴呢，"},
	{"kind": "narration", "text": "他微眯了一下眼睛，清冷的嗓音里散出一丝慢条斯理的戏谑。"},
	{"kind": "dialogue", "speaker": "E", "text": "接下来的半分钟里，我可以不用向她展示这个技能。"},
	{"kind": "dialogue", "speaker": "D", "text": "……行吧，当我没说。"},
	{"kind": "narration", "text": "达米缩了缩脖子，非常识相地把剩下的半个音节咽了回去，一骨碌倒回沙发里。"}
]

@onready var corridor_background: TextureRect = $World/CorridorBackground
@onready var lounge_background: TextureRect = $World/LoungeBackground
@onready var dialogue_shade: ColorRect = $World/DialogueShade
@onready var reveal_stage: Control = $World/RevealStage
@onready var card_row: Control = $World/RevealStage/CardRow
@onready var stage_title: Label = $World/RevealStage/Title
@onready var stage_counter: Label = $World/RevealStage/Counter
@onready var stage_status: Label = $World/RevealStage/Status
@onready var stage_flash: ColorRect = $World/RevealStage/StageFlash

@onready var narration_box: TextureRect = $World/NarrationBox
@onready var narration_body: RichTextLabel = $World/NarrationBox/Body
@onready var dialogue_box: TextureRect = $World/DialogueBox
@onready var dialogue_speaker: Label = $World/DialogueBox/Speaker
@onready var dialogue_body: RichTextLabel = $World/DialogueBox/Body
@onready var speaker_portrait_root: Control = $World/SpeakerPortraitRoot

@onready var fade_layer: ColorRect = $UI/Fade
@onready var photo_flash: ColorRect = $UI/PhotoFlash
@onready var hint: Label = $UI/Hint

var _cards: Dictionary = {}
var _speaker_portraits: Dictionary = {}
var _revealed: Dictionary = {}
var _typing := false
var _skip_typing := false
var _waiting_for_advance := false
var _advance_buffered := false
var _input_locked := true
var _last_input_time := -1000
var _archive_active := false
var _transition_started := false


func _ready() -> void:
	preload("res://scripts/ui/location_light.gd").dress(corridor_background)
	preload("res://scripts/ui/location_light.gd").dress(lounge_background)
	preload("res://scripts/ui/story_frame.gd").pair(
		narration_box, narration_body, dialogue_box, dialogue_body, dialogue_speaker, hint,
		self, func(): next_requested.emit()
	)
	_build_cards()
	_collect_speaker_portraits()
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


func _build_cards() -> void:
	for index in SLOT_ORDER.size():
		var character_id: String = SLOT_ORDER[index]
		var assets: Dictionary = CARD_ASSETS[character_id]
		var card := Control.new()
		card.name = StringName("Card%s" % character_id)
		card.position = Vector2(
			float(index) * (CARD_SIZE.x + CARD_GAP),
			0.0
		)
		card.size = CARD_SIZE
		card.pivot_offset = CARD_SIZE * 0.5
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_row.add_child(card)

		var silhouette_background := _make_texture_rect(
			card,
			"SilhouetteBackground",
			SILHOUETTE_BACKGROUND,
			Vector2.ZERO,
			CARD_SIZE,
			TextureRect.STRETCH_SCALE
		)
		var reveal_background := _make_texture_rect(
			card,
			"RevealBackground",
			assets["background"],
			Vector2.ZERO,
			CARD_SIZE,
			TextureRect.STRETCH_SCALE
		)
		reveal_background.modulate.a = 0.0

		var portrait_clip := Control.new()
		portrait_clip.name = &"PortraitClip"
		portrait_clip.position = Vector2(11.0, 12.0)
		portrait_clip.size = Vector2(194.0, 340.0)
		portrait_clip.clip_contents = true
		portrait_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(portrait_clip)

		var silhouette := _make_texture_rect(
			portrait_clip,
			"Silhouette",
			assets["silhouette"],
			Vector2.ZERO,
			portrait_clip.size,
			TextureRect.STRETCH_KEEP_ASPECT_COVERED
		)
		var portrait := _make_texture_rect(
			portrait_clip,
			"Portrait",
			assets["portrait"],
			Vector2.ZERO,
			portrait_clip.size,
			TextureRect.STRETCH_KEEP_ASPECT_COVERED
		)
		portrait.pivot_offset = portrait_clip.size * 0.5
		portrait.modulate.a = 0.0

		var question := _make_texture_rect(
			portrait_clip,
			"Question",
			QUESTION_TEXTURE,
			Vector2.ZERO,
			portrait_clip.size,
			TextureRect.STRETCH_KEEP_ASPECT_COVERED
		)
		question.pivot_offset = portrait_clip.size * 0.5

		var silhouette_frame := _make_texture_rect(
			card,
			"SilhouetteFrame",
			SILHOUETTE_FRAME,
			Vector2.ZERO,
			CARD_SIZE,
			TextureRect.STRETCH_SCALE
		)
		var reveal_frame := _make_texture_rect(
			card,
			"RevealFrame",
			assets["frame"],
			Vector2.ZERO,
			CARD_SIZE,
			TextureRect.STRETCH_SCALE
		)
		reveal_frame.modulate.a = 0.0

		var scan_line := ColorRect.new()
		scan_line.name = &"ScanLine"
		scan_line.position = Vector2(10.0, 14.0)
		scan_line.size = Vector2(196.0, 4.0)
		scan_line.color = Color(_character_color(character_id), 0.92)
		scan_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		scan_line.hide()
		card.add_child(scan_line)

		var glow := Panel.new()
		glow.name = &"Glow"
		glow.position = Vector2(-3.0, -3.0)
		glow.size = CARD_SIZE + Vector2(6.0, 6.0)
		glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		glow.add_theme_stylebox_override(
			"panel",
			_make_glow_style(_character_color(character_id))
		)
		glow.modulate.a = 0.0
		card.add_child(glow)

		var name_label := Label.new()
		name_label.name = &"Name"
		name_label.position = Vector2(12.0, 359.0)
		name_label.size = Vector2(192.0, 55.0)
		name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		name_label.text = "???"
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		name_label.add_theme_font_override("font", HUD_FONT)
		name_label.add_theme_font_size_override("font_size", 27)
		name_label.add_theme_color_override(
			"font_color",
			Color(0.84, 0.9, 0.94, 0.72)
		)
		name_label.add_theme_color_override(
			"font_outline_color",
			Color(0.02, 0.04, 0.08, 0.88)
		)
		name_label.add_theme_constant_override("outline_size", 5)
		card.add_child(name_label)

		var dimmer := ColorRect.new()
		dimmer.name = &"Dimmer"
		dimmer.position = Vector2.ZERO
		dimmer.size = CARD_SIZE
		dimmer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dimmer.color = Color(0.005, 0.01, 0.025, 0.0)
		card.add_child(dimmer)

		_cards[character_id] = {
			"card": card,
			"silhouette_background": silhouette_background,
			"reveal_background": reveal_background,
			"silhouette": silhouette,
			"portrait": portrait,
			"question": question,
			"silhouette_frame": silhouette_frame,
			"reveal_frame": reveal_frame,
			"scan_line": scan_line,
			"glow": glow,
			"name": name_label,
			"dimmer": dimmer,
			"base_position": card.position
		}


func _make_texture_rect(
	parent: Node,
	node_name: String,
	texture: Texture2D,
	rect_position: Vector2,
	rect_size: Vector2,
	stretch_mode: TextureRect.StretchMode
) -> TextureRect:
	var rect := TextureRect.new()
	rect.name = StringName(node_name)
	rect.position = rect_position
	rect.size = rect_size
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rect.texture = texture
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = stretch_mode
	parent.add_child(rect)
	return rect


func _make_glow_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	style.border_color = Color(color, 0.95)
	style.set_border_width_all(3)
	style.set_corner_radius_all(8)
	style.shadow_color = Color(color, 0.55)
	style.shadow_size = 12
	return style


func _collect_speaker_portraits() -> void:
	for character_id in ALL_SPEAKERS:
		_speaker_portraits[character_id] = (
			speaker_portrait_root.get_node(character_id)
		)


func _prepare_scene() -> void:
	corridor_background.show()
	corridor_background.modulate = Color.WHITE
	corridor_background.pivot_offset = Vector2(576.0, 324.0)
	corridor_background.scale = Vector2.ONE

	lounge_background.hide()
	lounge_background.modulate = Color.WHITE
	lounge_background.pivot_offset = Vector2(576.0, 324.0)
	lounge_background.scale = Vector2.ONE

	dialogue_shade.show()
	dialogue_shade.color.a = 0.0
	reveal_stage.hide()
	dialogue_box.hide()
	narration_box.hide()
	hint.hide()
	stage_flash.modulate.a = 0.0
	photo_flash.modulate.a = 0.0

	reveal_stage.z_index = 20
	narration_box.z_index = 100
	dialogue_box.z_index = 100
	speaker_portrait_root.z_index = 110

	for character_id in ALL_SPEAKERS:
		var portrait: TextureRect = _speaker_portraits[character_id]
		portrait.hide()
		portrait.modulate = Color(1.0, 1.0, 1.0, 0.0)

	for index in SLOT_ORDER.size():
		var character_id: String = SLOT_ORDER[index]
		var data: Dictionary = _cards[character_id]
		var card: Control = data["card"]
		var base_position: Vector2 = data["base_position"]
		card.position = base_position + Vector2(
			0.0,
			-46.0 if index % 2 == 0 else 46.0
		)
		card.scale = Vector2.ONE * 0.86
		card.rotation = -0.035 if index % 2 == 0 else 0.035
		card.modulate.a = 0.0

	fade_layer.modulate.a = 1.0
	_archive_active = false
	_input_locked = true


func _run_story() -> void:
	await _play_prologue_opening()

	for beat in STORY:
		var beat_kind := String(beat["kind"])
		var beat_text := ""

		if beat.has("text"):
			beat_text = _resolve_story_text(String(beat["text"]))
			
		if beat.has("music"):
			_change_music(String(beat["music"]))

		var keep_reveal_stage := bool(
			beat.get("keep_reveal_stage", false)
		)
		if (
			_archive_active
			and beat_kind != "reveal"
			and not keep_reveal_stage
		):
			await _complete_archive_and_transition()

		match beat_kind:
			"reveal":
				await _show_reveal_beat(
					String(beat["character"]),
					beat_text
				)
			"narration":
				await _show_narration_pages(beat_text)
			"thought":
				await _show_narration_pages(beat_text, true)
			"dialogue":
				await _show_dialogue_pages(
					String(beat["speaker"]),
					beat_text
				)
			"background":
				await _change_background(String(beat["target"]))	
			"archive":
				await _enter_archive_stage()

	_clear_and_hide_text_boxes()
	_hide_all_speaker_portraits()
	hint.hide()
	sequence_finished.emit()
	_transition_to_next_scene()


func _transition_to_next_scene() -> void:
	if _transition_started:
		return
	_transition_started = true
	_input_locked = true
	SceneManager.change_scene(
		"05",
		NEXT_SCENE,
		{
			"pattern": "diagonal",
			"speed": 0.88,
			"wait_time": 0.06,
			"color": Color.html("#101522")
		}
	)


func _play_prologue_opening() -> void:
	# SceneManager 已经在做跨场景方向揭幕时，不再叠一层本地淡入。
	if SceneManager.is_transitioning:
		fade_layer.modulate.a = 0.0
		await SceneManager.transition_finished
		_input_locked = false
		return
	var fade_tween := create_tween()
	fade_tween.set_trans(Tween.TRANS_QUAD)
	fade_tween.set_ease(Tween.EASE_OUT)
	fade_tween.tween_property(fade_layer, "modulate:a", 0.0, 0.60)
	await fade_tween.finished
	_input_locked = false


func _change_background(target: String) -> void:
	_input_locked = true
	_clear_and_hide_text_boxes()
	_hide_all_speaker_portraits()
	hint.hide()

	if target != "lounge":
		push_warning("未知背景切换目标：%s" % target)
		_input_locked = false
		return

	lounge_background.show()
	lounge_background.modulate.a = 0.08
	lounge_background.position = Vector2(48.0, 0.0)
	lounge_background.rotation = 0.003
	lounge_background.scale = Vector2.ONE * 1.055
	corridor_background.position = Vector2.ZERO
	corridor_background.scale = Vector2.ONE * 1.015

	var crossfade := create_tween()
	crossfade.set_parallel(true)
	crossfade.set_trans(Tween.TRANS_QUINT)
	crossfade.set_ease(Tween.EASE_OUT)
	crossfade.tween_property(corridor_background, "modulate:a", 0.0, 0.44)
	crossfade.tween_property(corridor_background, "position:x", -28.0, 0.76)
	crossfade.tween_property(corridor_background, "scale", Vector2.ONE * 1.045, 0.76)
	crossfade.tween_property(lounge_background, "modulate:a", 1.0, 0.36)
	crossfade.tween_property(lounge_background, "position", Vector2.ZERO, 0.76)
	crossfade.tween_property(lounge_background, "rotation", 0.0, 0.76)
	crossfade.tween_property(lounge_background, "scale", Vector2.ONE, 0.92)
	await crossfade.finished

	corridor_background.hide()
	corridor_background.modulate.a = 1.0
	corridor_background.position = Vector2.ZERO
	corridor_background.scale = Vector2.ONE
	lounge_background.position = Vector2.ZERO
	lounge_background.rotation = 0.0
	_input_locked = false

func _change_music(music_type: String):
	if music_type == "short_music":
		MusicManager.fade_to_db(2,-9)
		var music = preload("res://Asset/audio/alexzavesa-glitch-transition-1-463623.mp3")
		MusicManager.change_short_music(music)
	elif music_type == "background_music":
		MusicManager.fade_to_db(2,-3)

func _enter_archive_stage() -> void:
	_input_locked = true
	_clear_and_hide_text_boxes()
	_hide_all_speaker_portraits()
	hint.hide()

	var shutter_in := create_tween()
	shutter_in.set_trans(Tween.TRANS_EXPO)
	shutter_in.set_ease(Tween.EASE_OUT)
	shutter_in.tween_property(photo_flash, "modulate:a", 1.0, 0.09)
	await shutter_in.finished

	reveal_stage.show()
	_archive_active = true
	dialogue_shade.color.a = 0.16

	var shutter_out := create_tween()
	shutter_out.set_trans(Tween.TRANS_QUAD)
	shutter_out.set_ease(Tween.EASE_OUT)
	shutter_out.tween_property(
		photo_flash,
		"modulate:a",
		0.0,
		archive_flash_out_duration
	)

	await _play_archive_opening()


func _play_archive_opening() -> void:
	stage_status.text = "SECURE LINK ESTABLISHED  •  DECRYPTING CANDIDATE FILES"
	stage_counter.text = "IDENTITY SCAN  00 / 05"
	stage_title.modulate.a = 0.0
	stage_counter.modulate.a = 0.0

	var header_tween := create_tween()
	header_tween.set_parallel(true)
	header_tween.tween_property(
		stage_title,
		"modulate:a",
		1.0,
		archive_header_fade_duration
	)
	header_tween.tween_property(
		stage_counter,
		"modulate:a",
		1.0,
		archive_header_fade_duration
	)

	for index in SLOT_ORDER.size():
		var character_id: String = SLOT_ORDER[index]
		var data: Dictionary = _cards[character_id]
		var card: Control = data["card"]
		var base_position: Vector2 = data["base_position"]
		var entrance := create_tween()
		entrance.set_parallel(true)
		entrance.set_trans(Tween.TRANS_BACK)
		entrance.set_ease(Tween.EASE_OUT)
		entrance.tween_property(
			card,
			"position",
			base_position,
			archive_card_entrance_duration
		)
		entrance.tween_property(
			card,
			"scale",
			Vector2.ONE,
			archive_card_entrance_duration
		)
		entrance.tween_property(
			card,
			"rotation",
			0.0,
			archive_card_entrance_duration
		)
		entrance.tween_property(
			card,
			"modulate:a",
			1.0,
			archive_card_fade_duration
		)
		await get_tree().create_timer(archive_card_interval).timeout

	var final_card_wait := maxf(
		archive_settle_delay,
		archive_card_entrance_duration - archive_card_interval
	)
	await get_tree().create_timer(final_card_wait).timeout
	stage_status.text = "SELECT A FILE  •  IDENTITY DATA REMAINS LOCKED"
	_input_locked = false


func _show_reveal_beat(character_id: String, description: String) -> void:
	await _focus_card(character_id)
	await _show_narration_pages(description)
	_input_locked = true
	hint.hide()
	await _reveal_card(character_id)
	_input_locked = false


func _focus_card(character_id: String) -> void:
	_input_locked = true
	stage_status.text = "TARGET LOCK  //  FILE %s  //  ANALYZING" % character_id

	var focus_tween := create_tween()
	focus_tween.set_parallel(true)
	focus_tween.set_trans(Tween.TRANS_QUAD)
	focus_tween.set_ease(Tween.EASE_OUT)

	for other_id in SLOT_ORDER:
		var data: Dictionary = _cards[other_id]
		var card: Control = data["card"]
		var dimmer: ColorRect = data["dimmer"]
		var target_scale := Vector2.ONE
		var dim_alpha := 0.58

		if other_id == character_id:
			card.z_index = 10
			target_scale = Vector2.ONE * 1.045
			dim_alpha = 0.0
		else:
			card.z_index = 0

		focus_tween.tween_property(card, "scale", target_scale, 0.22)
		focus_tween.tween_property(dimmer, "color:a", dim_alpha, 0.22)

	await focus_tween.finished
	_input_locked = false


func _reveal_card(character_id: String) -> void:
	MusicManager.cue("mark")
	var music = preload("res://Asset/audio/rescopicsound.mp3")
	MusicManager.change_short_music(music)
	
	var data: Dictionary = _cards[character_id]
	var card: Control = data["card"]
	var base_position: Vector2 = data["base_position"]
	var silhouette_background: TextureRect = data["silhouette_background"]
	var reveal_background: TextureRect = data["reveal_background"]
	var silhouette: TextureRect = data["silhouette"]
	var portrait: TextureRect = data["portrait"]
	var question: TextureRect = data["question"]
	var silhouette_frame: TextureRect = data["silhouette_frame"]
	var reveal_frame: TextureRect = data["reveal_frame"]
	var scan_line: ColorRect = data["scan_line"]
	var glow: Panel = data["glow"]
	var name_label: Label = data["name"]
	var color := _character_color(character_id)

	stage_status.text = "SIGNAL ACQUIRED  //  BREAKING ENCRYPTION"
	scan_line.position.y = 14.0
	scan_line.show()

	var scan := create_tween()
	scan.set_trans(Tween.TRANS_QUAD)
	scan.set_ease(Tween.EASE_IN_OUT)
	scan.tween_property(scan_line, "position:y", 346.0, 0.32)

	var shake := create_tween()
	shake.tween_property(card, "position:x", base_position.x - 8.0, 0.035)
	shake.tween_property(card, "position:x", base_position.x + 7.0, 0.035)
	shake.tween_property(card, "position:x", base_position.x - 4.0, 0.035)
	shake.tween_property(card, "position:x", base_position.x + 2.0, 0.035)
	shake.tween_property(card, "position:x", base_position.x, 0.045)

	await get_tree().create_timer(0.13).timeout

	stage_flash.color = Color(color, 1.0)
	stage_flash.modulate.a = 0.34
	var flash := create_tween()
	flash.tween_property(stage_flash, "modulate:a", 0.0, 0.2)

	reveal_background.modulate.a = 0.0
	reveal_frame.modulate.a = 0.0
	portrait.modulate = Color(1.0, 1.0, 1.0, 0.0)
	portrait.scale = Vector2.ONE * 1.18
	portrait.show()

	var swap := create_tween()
	swap.set_parallel(true)
	swap.set_trans(Tween.TRANS_QUAD)
	swap.set_ease(Tween.EASE_OUT)
	swap.tween_property(silhouette_background, "modulate:a", 0.0, 0.20)
	swap.tween_property(silhouette_frame, "modulate:a", 0.0, 0.20)
	swap.tween_property(silhouette, "modulate:a", 0.0, 0.18)
	swap.tween_property(question, "modulate:a", 0.0, 0.16)
	swap.tween_property(question, "scale", Vector2.ONE * 1.5, 0.22)
	swap.tween_property(reveal_background, "modulate:a", 1.0, 0.24)
	swap.tween_property(reveal_frame, "modulate:a", 1.0, 0.24)
	swap.tween_property(portrait, "modulate:a", 1.0, 0.26)
	swap.tween_property(portrait, "scale", Vector2.ONE, 0.34)
	swap.tween_property(glow, "modulate:a", 1.0, 0.16)

	name_label.text = Global.get_character_name(character_id)
	name_label.add_theme_color_override("font_color", Color.WHITE)
	name_label.add_theme_color_override("font_outline_color", Color(color, 0.9))
	name_label.scale = Vector2.ONE * 1.35
	name_label.pivot_offset = name_label.size * 0.5
	var name_pop := create_tween()
	name_pop.set_trans(Tween.TRANS_BACK)
	name_pop.set_ease(Tween.EASE_OUT)
	name_pop.tween_property(name_label, "scale", Vector2.ONE, 0.32)

	_spawn_spark_burst(card, color)
	await swap.finished

	scan_line.hide()
	_revealed[character_id] = true
	stage_counter.text = "IDENTITY SCAN  %02d / 05" % _revealed.size()
	stage_status.text = (
		"FILE %s  //  IDENTITY CONFIRMED"
		% Global.get_character_name(character_id)
	)

	var settle := create_tween()
	settle.set_parallel(true)
	settle.set_trans(Tween.TRANS_QUAD)
	settle.set_ease(Tween.EASE_IN_OUT)
	settle.tween_property(card, "scale", Vector2.ONE, 0.20)
	settle.tween_property(glow, "modulate:a", 0.22, 0.42)
	settle.tween_property(data["dimmer"], "color:a", 0.08, 0.24)
	await settle.finished
	card.z_index = 0


func _spawn_spark_burst(card: Control, color: Color) -> void:
	var center := Vector2(CARD_SIZE.x * 0.5, CARD_SIZE.y * 0.42)

	for index in 12:
		var spark := Label.new()
		spark.text = "✦" if index % 2 == 0 else "◆"
		spark.position = center - Vector2(8.0, 8.0)
		spark.size = Vector2(16.0, 16.0)
		spark.pivot_offset = spark.size * 0.5
		spark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		spark.add_theme_font_override("font", HUD_FONT)
		spark.add_theme_font_size_override("font_size", 14 + index % 3 * 3)
		spark.add_theme_color_override("font_color", color.lightened(0.22))
		card.add_child(spark)

		var angle := TAU * float(index) / 12.0
		var distance := 74.0 + float((index * 17) % 42)
		var destination := center + Vector2(cos(angle), sin(angle)) * distance
		var burst := create_tween()
		burst.set_parallel(true)
		burst.set_trans(Tween.TRANS_QUAD)
		burst.set_ease(Tween.EASE_OUT)
		burst.tween_property(spark, "position", destination, 0.42)
		burst.tween_property(spark, "rotation", angle * 1.8, 0.42)
		burst.tween_property(spark, "modulate:a", 0.0, 0.42).set_delay(0.10)
		burst.finished.connect(spark.queue_free)


func _complete_archive_and_transition() -> void:
	_input_locked = true
	_clear_and_hide_text_boxes()
	hint.hide()
	stage_status.text = "ALL IDENTITIES CONFIRMED  //  ARCHIVE UNLOCKED"

	var pulse := create_tween()
	pulse.set_parallel(true)
	for character_id in SLOT_ORDER:
		var glow: Panel = _cards[character_id]["glow"]
		pulse.tween_property(glow, "modulate:a", 0.9, 0.18)
	await pulse.finished

	var pulse_out := create_tween()
	pulse_out.set_parallel(true)
	for character_id in SLOT_ORDER:
		var glow: Panel = _cards[character_id]["glow"]
		pulse_out.tween_property(glow, "modulate:a", 0.18, 0.36)
	await get_tree().create_timer(0.28).timeout

	var fade_in := create_tween()
	fade_in.set_trans(Tween.TRANS_QUAD)
	fade_in.set_ease(Tween.EASE_IN_OUT)
	fade_in.tween_property(fade_layer, "modulate:a", 1.0, 0.38)
	await fade_in.finished

	reveal_stage.hide()
	_archive_active = false
	dialogue_shade.color.a = 0.10

	var fade_out := create_tween()
	fade_out.set_trans(Tween.TRANS_QUAD)
	fade_out.set_ease(Tween.EASE_IN_OUT)
	fade_out.tween_property(fade_layer, "modulate:a", 0.0, 0.45)
	await fade_out.finished
	_input_locked = false


func _show_narration_pages(text: String, italic: bool = false) -> void:
	_hide_all_speaker_portraits()
	dialogue_box.hide()
	narration_box.modulate = Color.WHITE
	narration_box.show()
	narration_body.text = ""
	narration_body.visible_characters = 0

	for page in _paginate(text, narration_page_length):
		var display_page := "[i]%s[/i]" % page if italic else page
		await _type_and_wait(narration_body, display_page)


func _show_dialogue_pages(speaker: String, text: String) -> void:
	_show_only_speaker_portrait(speaker)
	narration_box.hide()
	dialogue_box.modulate = Color.WHITE
	dialogue_box.show()
	dialogue_speaker.text = Global.get_character_name(speaker)
	dialogue_speaker.add_theme_color_override(
		"font_color",
		SPEAKER_NAME_PALETTE.color_for(Global.get_character_name(speaker))
	)
	dialogue_body.text = ""
	dialogue_body.visible_characters = 0

	for page in _paginate(text, dialogue_page_length):
		await _type_and_wait(dialogue_body, page)


func _type_and_wait(label: RichTextLabel, text: String) -> void:
	hint.hide()
	label.text = text
	label.visible_characters = 0
	_skip_typing = false
	_typing = true

	var total_characters := label.get_total_character_count()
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
	for character_id in ALL_SPEAKERS:
		var portrait: TextureRect = _speaker_portraits[character_id]
		portrait.hide()
		portrait.modulate = Color(1.0, 1.0, 1.0, 0.0)


func _show_only_speaker_portrait(character_id: String) -> void:
	_hide_all_speaker_portraits()

	if not _speaker_portraits.has(character_id):
		return

	var portrait: TextureRect = _speaker_portraits[character_id]
	portrait.modulate = Color.WHITE
	portrait.show()


func _resolve_story_text(text: String) -> String:
	var current_player_name := Global.get_player_name()

	var resolved_text := text.replace(
		"{player_name}",
		current_player_name
	)
	return Global.resolve_character_names(resolved_text)


func _character_color(character_id: String) -> Color:
	var color_code := String(
		CHARACTER_COLORS.get(character_id, "#120F0A")
	)
	return Color(color_code)


func _paginate(text: String, preferred_length: int) -> Array[String]:
	var pages: Array[String] = []
	var current := ""
	#var soft_breaks := "，、；："
	var hard_breaks := "。！？!?…"
	var soft_limit := maxi(preferred_length - 18, 20)
	var hard_limit := preferred_length + 40

	for character in text:
		current += character
		#var can_break_soft := (
			#current.length() >= soft_limit
			#and soft_breaks.contains(character)
		#)
		var can_break_hard := (
			current.length() >= preferred_length
			and hard_breaks.contains(character)
		)
		var must_break := current.length() >= hard_limit

		if can_break_hard or must_break:
			pages.append(current.strip_edges())
			current = ""

	if not current.strip_edges().is_empty():
		pages.append(current.strip_edges())

	return pages

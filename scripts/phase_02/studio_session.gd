extends Control

signal finished(report: Dictionary)

const UI := preload("res://scripts/ui/mimeow_theme.gd")
const CASE := preload("res://scripts/phase_02/studio_case.gd")
const ROOM := preload("res://Asset/phase_02/background/录音室.jpeg")
const TITLES := ["重听副歌", "带哪两份材料进棚？", "你先说什么？", "录音室工作记录"]
var standalone := false
var asked := false
var step := 0
var answer := -1
var evidence: Array[int] = []
var report: Dictionary
var page: Control
var audio := AudioStreamPlayer.new()
var samples: Array[AudioStreamWAV] = []
var playing := -1
var cursor: ColorRect
var member_code := ""
var locked := false
var old_volume: float
var ready_to_submit: Button

func _ready() -> void:
	size = Vector2(1152,648)
	mouse_filter = Control.MOUSE_FILTER_STOP
	member_code = Global.get_debut_member_ids()[0]
	old_volume = MusicManager.background_music.volume_db
	MusicManager.background_music.volume_db = -24
	add_child(audio)
	audio.finished.connect(_stop)
	samples = [CASE.guide(0), CASE.guide(1)]
	_render()

func _exit_tree() -> void:
	if is_instance_valid(MusicManager.background_music):
		MusicManager.background_music.volume_db = old_volume

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_back()

func _draw() -> void:
	draw_texture_rect(ROOM, Rect2(0,0,1152,648), false)
	draw_rect(Rect2(0,0,1152,648), Color("#171729b5"))
	draw_rect(Rect2(0,0,1152,58), Color("#14142688"))
	for i in 4:
		draw_rect(Rect2(823+i*65, 26, 55, 3), UI.MINT if i <= step else Color("#ffffff40"))
	if step != 0:
		return
	for t in 2:
		var y := 209 + t*94
		var accent := UI.MINT if t == 0 else UI.PINK
		draw_style_box(UI.box(Color("#19192dd9"),Color("#ffffff33"),1),Rect2(99,y,954,82))
		for i in 13:
			draw_rect(Rect2(427+i*47,y+12,1,57), Color("#ffffff24"))
		for j in 6:
			var height: int = 59 - (CASE.NOTES[t][j]-60)*3
			draw_rect(Rect2(428+47*CASE.ONSETS[t][j],y+height,40,8), accent)

func _process(_delta: float) -> void:
	if playing >= 0 and is_instance_valid(cursor):
		cursor.position.x = 427 + minf(564., audio.get_playback_position() / 2.58 * 564.)

func _stop() -> void:
	audio.stop()
	playing = -1
	if is_instance_valid(cursor):
		cursor.hide()

func _listen(track: int) -> void:
	if playing == track:
		_stop()
		return
	playing = track
	audio.stream = samples[track]
	audio.play()
	cursor.position = Vector2(427,219+94*track)
	cursor.show()

func _render() -> void:
	_stop()
	if is_instance_valid(page):
		remove_child(page)
		page.queue_free()
	page = Control.new()
	page.size = size
	add_child(page)
	queue_redraw()
	UI.label(page,Rect2(41,9,470,38), "CR:OWN      /      STUDIO  A", 16,UI.MINT)
	UI.label(page,Rect2(700,9,109,38),"0%d   /   04" % (step+1),17,UI.PAPER)
	var title := String(TITLES[step]) if step < 3 else str(report.title)
	UI.label(page,Rect2(98,76,930,54),title,32,UI.PAPER)
	match step:
		0: _tracks()
		1: _documents()
		2: _decision()
		3: _result()
	if step < 3 and (standalone or step > 0):
		UI.button(page,Rect2(92,570,148,40),"返回标题" if step == 0 else "上一步",_back,UI.LILAC,17)
	if step < 3:
		var actor := TextureRect.new()
		actor.texture = load("res://Asset/character/" + member_code + "像素小人.png") if step == 0 else preload("res://Asset/character/speaker state/赵幼琳.png")
		actor.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		actor.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		actor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		actor.size = Vector2(236,117)
		actor.position = Vector2(856,78)
		actor.mouse_filter = Control.MOUSE_FILTER_IGNORE
		page.add_child(actor)
	page.modulate.a = 0.
	page.create_tween().tween_property(page,"modulate:a",1.,.14)

func _tracks() -> void:
	var name_text := Global.get_character_name(member_code)
	UI.label(page,Rect2(100,132,952,57), "%s攥紧歌词纸。“我们练了三天。怎么一进棚，连拍子都变了？”" % name_text,19,UI.PAPER,false,true)
	for t in 2:
		var y := 209 + t * 94
		UI.button(page,Rect2(119,y+16,105,47),"试听 " + ("A" if t == 0 else "B"),_listen.bind(t), UI.MINT if t == 0 else UI.PINK,18)
		UI.label(page,Rect2(245,y+12,180,56), "练习版" if t == 0 else "棚内版",18,UI.PAPER)
	cursor = ColorRect.new()
	cursor.color = UI.LEMON
	cursor.size = Vector2(3,62)
	cursor.hide()
	page.add_child(cursor)
	UI.label(page,Rect2(101,403,920,40),"棚内版的最后两音，和练习版相比……",22,UI.PAPER)
	var options := ["更低，落在原拍", "更高，提前半拍", "音高不变，晚半拍"]
	for i in 3:
		UI.button(page,Rect2(99+i*323,464,306,63),options[i],_answer.bind(i),UI.MINT if i == answer else UI.PAPER,20)

func _answer(index: int) -> void:
	answer = index
	step = 1
	_render()

func _documents() -> void:
	UI.label(page,Rect2(99,135,960,51),"姜恩彩：“你问过的那份 FINAL，确实没标日期。”" if asked else "姜恩彩：“我去留住制作人。你拿证据过来。”",19,UI.PAPER)
	for i in 4:
		var x := 99 + (i%2)*488
		var y := 207 + floori(i/2.0)*161
		var selected := evidence.has(i)
		var button := UI.button(page,Rect2(x,y,465,139),"",_select.bind(i),UI.MINT if selected else UI.PAPER)
		UI.label(button,Rect2(23,15,420,43), ("✓    " if selected else "0%d    " % (i+1)) + CASE.FILES[i][0],23)
		UI.label(button,Rect2(23,66,416,54),CASE.FILES[i][1],18,UI.PLUM,false,true)
	ready_to_submit = UI.button(page,Rect2(830,558,222,53),"进棚      %d / 2" % evidence.size(), _prepare,UI.MINT,19)
	ready_to_submit.disabled = evidence.size() != 2

func _select(index: int) -> void:
	if evidence.has(index):
		evidence.erase(index)
	elif evidence.size() < 2:
		evidence.append(index)
	else:
		evidence.pop_front()
		evidence.append(index)
	_render()
	# 重新布局后，键盘焦点跟着刚选的材料走。
	var buttons := page.find_children("*","Button",false,false)
	(buttons[index] as Button).grab_focus()

func _prepare() -> void:
	if evidence.size() != 2:
		return
	step = 2
	_render()

func _decision() -> void:
	UI.label(page,Rect2(100,136,953,42),"%s    +    %s" % [CASE.FILES[evidence[0]][0],CASE.FILES[evidence[1]][0]],16,UI.MINT)
	var card := UI.panel(page,Rect2(99,197,951,112))
	UI.label(card,Rect2(22,15,905,80),"赵幼琳把工牌翻到背面。“文件……是我发的。能给我一分钟吗？”\n玻璃另一边，三名成员已经摘下了耳机。制作人正伸手去拿外套。",21,UI.INK,false,true)
	for i in 3:
		UI.button(page,Rect2(100,337+70*i,950,54),CASE.POLICIES[i],_decide.bind(i),UI.PAPER,20)

func _decide(index: int) -> void:
	if step != 2:
		return
	report = CASE.resolve(answer,evidence,index,asked)
	step = 3
	_render()

func _result() -> void:
	var card := UI.panel(page,Rect2(99,151,952,374))
	UI.label(card,Rect2(30,21,891,37),"排练    %d 分钟       /       幼琳的信任    %+d" % [report.minutes,report.rapport],21,UI.PLUM)
	UI.label(card,Rect2(30,70,889,98),report.scene,21,UI.INK,false,true)
	UI.label(card,Rect2(30,178,889,61),report.feedback,17,UI.PLUM,false,true)
	var slip := UI.panel(card,Rect2(26,251,898,94),UI.MINT if report.bonus else UI.LILAC,UI.INK,0)
	var reward := "下次协调   /   撤销次数 +1" if report.bonus and not standalone else "散场后"
	UI.label(slip,Rect2(18,9,863,32),reward,17)
	UI.label(slip,Rect2(18,42,863,41),report.follow,17,UI.INK,false,true)
	if standalone:
		UI.button(page,Rect2(100,555,211,55),"再试一次",_restart,UI.LILAC,20)
	UI.button(page,Rect2(817,555,233,55),"返回标题" if standalone else "回到录音室",_finish,UI.MINT,21)

func _back() -> void:
	if step == 3 or (step == 0 and standalone):
		_finish()
	elif step > 0:
		step -= 1
		_render()

func _restart() -> void:
	step = 0
	answer = -1
	evidence.clear()
	report = {}
	_render()

func _finish() -> void:
	if locked or (not standalone and report.is_empty()):
		return
	locked = true
	finished.emit(report)

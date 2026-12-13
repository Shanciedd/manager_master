extends RefCounted

const UI:=preload("res://scripts/ui/mimeow_theme.gd")
const Style:=preload("res://scripts/ui/green_room.gd")
const Stage:=preload("res://scripts/ui/memory_stage.gd")
const DISPLAY:=Color("#252843")

## 各手机共用外框，保留原机位和剧情脚本的信号连接。
static func frame(parent: Control, at: int) -> Panel:
	var shell:=UI.panel(parent,Rect2(382,47,412,578),Color("#17192d"),UI.PAPER)
	parent.move_child(shell,at)
	var rim:=UI.box(Color("#17192d"),Color("#bfc5de"),3,9)
	rim.set_corner_radius_all(42)
	shell.add_theme_stylebox_override("panel",rim)
	var screen:=UI.panel(shell,Rect2(11,10,390,557),DISPLAY,Color.TRANSPARENT,0)
	var inside:=UI.box(DISPLAY,Color.TRANSPARENT,0)
	inside.set_corner_radius_all(33)
	screen.add_theme_stylebox_override("panel",inside)
	screen.draw.connect(func():
		for i in 3:
			screen.draw_arc(Vector2(195,201),152+i*27,0,TAU,96,Color("#a4b3fc10"),1.,true)
		screen.draw_line(Vector2(153,21),Vector2(237,21),Color("#141429"),9,true)
		screen.draw_circle(Vector2(246,21),4,Color("#141429"),true,-1,true)
		for i in 4:
			screen.draw_line(Vector2(321+i*4,29),Vector2(321+i*4,24-i*2),UI.LILAC,2,true)
		screen.draw_rect(Rect2(343,18,21,11),UI.LILAC,false,1.3,true)
		screen.draw_rect(Rect2(345,20,15,7),UI.LILAC)
		screen.draw_line(Vector2(12,51),Vector2(378,51),Color("#a4b3fc30"),1,true)
		screen.draw_line(Vector2(145,540),Vector2(245,540),UI.LILAC,4,true)
	)
	UI.label(screen,Rect2(24,9,106,30),"M I M E O W",12,UI.MINT)
	return shell

static func icon(owner:Control, work:bool) -> void:
	var plate:=UI.panel(owner,Rect2(7,1,66,66),Color("#f3dcff" if work else "#c9d4ff"),UI.PAPER,2)
	plate.draw.connect(func():
		if work:
			var p:=PackedVector2Array()
			for i in 8:
				p.append(Vector2(33,33)+Vector2.from_angle(i*PI/4.)*(21. if i%2==0 else 6.))
			plate.draw_colored_polygon(p,UI.INK)
		else:
			plate.draw_circle(Vector2(33,25),9,UI.INK,true,-1,true)
			plate.draw_arc(Vector2(33,50),13,PI,TAU,32,UI.INK,6,true)
	)
	UI.label(owner,Rect2(-10,73,100,25),"咪喵" if work else "通讯录",16,UI.PAPER,true)

static func shortcut(b: Button, pos: Vector2, work: bool) -> void:
	Style.place(b,pos.x,pos.y,80,103)
	b.flat=true
	for k in ["normal","hover","focus","pressed"]:
		b.add_theme_stylebox_override(k,StyleBoxEmpty.new())
	icon(b,work)
	b.pivot_offset=b.size*.5
	b.mouse_entered.connect(func(): b.create_tween().tween_property(b,"scale",Vector2.ONE*1.065,.14))
	b.mouse_exited.connect(func(): b.create_tween().tween_property(b,"scale",Vector2.ONE,.12))

static func memory(s: Node) -> void:
	for page in [s.memory_phone_desktop,s.memory_phone_contacts,s.memory_phone_schedule]:
		for child in page.get_children():
			if child is TextureRect: child.hide()
		frame(page,0)
	shortcut(s.memory_phone_mimeow_button,Vector2(446,177),false)
	shortcut(s.memory_phone_mail_button,Vector2(563,177),true)
	dot(s.memory_phone_mimeow_button)
	band(s.memory_phone_desktop,Vector2(422,408))
	var contacts: Control=s.memory_phone_contacts
	UI.label(contacts,Rect2(436,130,301,34),"通讯录",20,UI.PAPER)
	var person:=UI.panel(contacts,Rect2(426,184,324,88),Color("#f3f3ff"),UI.INK)
	var portrait:=Control.new()
	portrait.position=Vector2(10,19)
	portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE
	person.add_child(portrait)
	Stage.icon(portrait,"姜恩彩")
	UI.label(person,Rect2(68,14,116,34),"姜恩彩",17,UI.INK)
	UI.label(person,Rect2(68,47,133,24),"08:00 – 14:00",13,UI.PLUM)
	for i in 2:
		var b:Button=[s.memory_phone_call_button,s.memory_phone_message_button][i]
		contacts.move_child(b,-1)
		Style.chip(b,UI.MINT)
		b.text="通话" if i==0 else "消息"
		Style.place(b,613+i*65,205,58,46)
	dot(s.memory_phone_message_button)
	var calendar:Control=s.memory_phone_schedule
	UI.label(calendar,Rect2(436,146,300,40),"今日日程",24,UI.PAPER)
	var times:=["16:30   —   18:30","18:30   —   19:30","19:30   —   22:00"]
	var jobs:=["与制作人见面   ·   录音室","前往拍摄场地","CR:OWN   出道专辑封面拍摄"]
	for i in times.size():
		var item:=UI.panel(calendar,Rect2(428,210+i*103,320,88),[UI.MINT,UI.PAPER,UI.PINK][i])
		UI.label(item,Rect2(17,10,283,27),times[i],14,UI.PLUM)
		UI.label(item,Rect2(17,38,283,34),jobs[i],17,UI.INK)

static func dot(button: Control) -> void:
	var p:=Vector2(button.size.x-7,5)
	button.draw.connect(func():
		button.draw_circle(p,8,Color("#ff719c"),true,-1,true)
		button.draw_circle(p,8,UI.PAPER,false,1.5,true)
	)
	button.pressed.connect(MusicManager.cue.bind("pickup"))

static func incoming(s: Node, view: Control) -> void:
	view.get_node("手机外框美术").hide()
	view.get_node("通话面板美术").hide()
	frame(view,0)
	Style.type_label(s.story_phone_name,22,UI.PAPER,true)
	Style.type_label(s.story_phone_status,15,UI.MINT)
	Style.type_label(s.story_phone_continue_hint,15,UI.LILAC)
	s.story_phone_avatar_panel.add_theme_stylebox_override("panel",UI.box(Color("#dadffd"),UI.PAPER,1))
	for copy in [s.story_phone_body,s.story_phone_privacy]:
		copy.add_theme_font_override("normal_font",UI.face(400))
		copy.add_theme_font_size_override("normal_font_size",17 if copy==s.story_phone_body else 15)
		copy.add_theme_color_override("default_color",UI.PAPER)
		copy.add_theme_constant_override("line_separation",5)
	for i in 2:
		var thought:Control=[s.story_phone_reject_thought,s.story_phone_accept_thought][i]
		thought.get_node("气泡美术").hide()
		var word: Label=thought.get_node("内心活动")
		var paper:=UI.panel(thought,Rect2(0,16,190,69),UI.PAPER,UI.PAPER,5)
		thought.move_child(paper,0)
		Style.place(word,5,16,180,69)
		word.text=["午休还没结束…","出什么事了？"][i]
		word.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		Style.type_label(word,17,UI.INK)
		var pick: Button=[s.story_phone_reject_button,s.story_phone_accept_button][i]
		Style.chip(pick,UI.MINT)
		pick.flat=false
		pick.text=["拒接","接听"][i]
		Style.place(pick,448+i*153,468,126,55)
		pick.add_theme_stylebox_override("normal",UI.box(Color("#f3c7dc" if i==0 else "#aee5da"),UI.INK,0))
	for old in [s.story_phone_reject,s.story_phone_accept,s.story_phone_hangup]:
		old.self_modulate.a=0.
	s.story_phone_continue_hint.text="⌄"

static func desktop(s:Node, contacts: Button, work: Button) -> void:
	var screen:Control=s.phone_overlay.get_node("手机屏幕")
	frame(s.phone_overlay,screen.get_index())
	for child in s.phone_desktop.get_children():
		if child is TextureRect: child.hide()
	shortcut(contacts,Vector2(40,45),false)
	shortcut(work,Vector2(157,45),true)
	Style.type_label(s.phone_status,16,UI.PAPER)
	band(s.phone_desktop,Vector2(16,265))
	directory(s)
	for b in [s.phone_session_back,s.phone_nav_home]:
		b.text="返回" if b==s.phone_session_back else "桌面"
		b.add_theme_font_override("font",UI.face())
		b.add_theme_font_size_override("font_size",14)
		b.add_theme_color_override("font_color",UI.MINT)
		b.position.y=549

static func band(parent:Control, origin:Vector2) -> void:
	var stage:=Stage.new()
	parent.add_child(stage)
	stage.position=origin
	stage.scale=Vector2(.446,.446)
	var glass:=Control.new()
	glass.position=origin
	glass.size=Vector2(332,100)
	glass.mouse_filter=Control.MOUSE_FILTER_STOP
	glass.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
			stage.tap(glass.get_global_transform_with_canvas()*event.position)
	)
	parent.add_child(glass)

static func directory(s:Node) -> void:
	var home:Control=s.phone_home
	home.get_node("搜索背景").hide()
	UI.label(home,Rect2(31,3,300,38),"通讯录",21,UI.PAPER)
	var find:TextureButton=s.phone_contact_search_button
	find.texture_normal=null
	Style.place(find,30,52,304,52)
	find.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	find.draw.connect(func():
		find.draw_style_box(UI.box(UI.MINT if find.is_hovered() else UI.PAPER,UI.PAPER,0),Rect2(Vector2.ZERO,find.size))
		find.draw_circle(Vector2(26,24),8,UI.PLUM,false,2,true)
		find.draw_line(Vector2(32,30),Vector2(39,37),UI.PLUM,2,true)
	)
	UI.label(find,Rect2(54,0,235,52),"查找联系人",16,UI.PLUM)
	for key in s.phone_contact_cards:
		var card:Control=s.phone_contact_cards[key]
		card.get_node("名片美术").hide()
		var button:Button=card.get_node("打开名片")
		Style.chip(button,UI.MINT)
		button.flat=false
		Style.place(button,0,0,304,73)
		var badge:=Control.new()
		badge.mouse_filter=Control.MOUSE_FILTER_IGNORE
		badge.position=Vector2(16,12)
		button.add_child(badge)
		var who:String=s._actor_display_name(key)
		if key!="jayden":
			Stage.icon(badge,who)
		else:
			UI.label(badge,Rect2(0,0,46,46),"J",25,UI.PLUM,true)
		UI.label(button,Rect2(81,0,175,73),who,18,UI.INK)
		UI.label(button,Rect2(258,0,24,73),"›",26,UI.PLUM,true)
	s.phone_contact_action_panel.add_theme_stylebox_override("panel",UI.box(UI.PAPER,UI.LILAC,1,7))
	Style.type_label(s.phone_contact_action_name,21,UI.INK,true)
	for button in [s.phone_contact_action_call,s.phone_contact_action_sms]:
		Style.chip(button,UI.MINT)
		UI.primary(button)

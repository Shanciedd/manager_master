extends Control

## 只在私聊期间运行。立绘保留各自的裁切，消息与点击区域共用同一套坐标。
const UI := preload("res://scripts/ui/mimeow_theme.gd")
const COLORS := {
	"韩叙言":"#ffc0a9", "达米亚诺":"#92eddb", "达米":"#92eddb",
	"林夏雨":"#dbbeff", "崔昰昀":"#a3dfff", "宋银雨":"#ffda9b",
	"姜恩彩":"#b8cfff", "崔艺珍":"#f9c2de"
}
var accent: Color
var phase := 0.0
var response := 0.0

static func place(c: Control, x: float, y: float, w: float, h: float) -> void:
	c.set_anchors_preset(Control.PRESET_TOP_LEFT)
	c.custom_minimum_size = Vector2.ZERO
	c.position = Vector2(x,y)
	c.size = Vector2(w,h)

static func type_label(c: Label, px: int, color: Color, bold := false) -> void:
	c.label_settings = null
	c.add_theme_font_override("font",UI.face(600 if bold else 400))
	c.add_theme_font_size_override("font_size",px)
	c.add_theme_color_override("font_color",color)
	c.add_theme_constant_override("outline_size",0)
	c.add_theme_color_override("font_shadow_color",Color.TRANSPARENT)
	c.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

static func install(host: Control, who: String) -> void:
	var room := host.get_node("AIInteraction")
	var chat: Control = room.get_node("ChatPanel")
	var head: Control = chat.get_node("Header")
	var caption: Control = room.get_node("PortraitCaption")
	var full_chat := chat.has_node("Header/EnergyMeter") and who != "崔艺珍"
	var trainee := full_chat and who != "姜恩彩"
	var tone := Color(COLORS.get(who,"#c1ceff"))
	var backing := new()
	backing.name = "Spotlight"
	backing.accent = tone
	backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	room.add_child(backing)
	room.move_child(backing,room.get_node("AIPortrait").get_index())
	backing.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim: ColorRect = room.get_node("Dim")
	dim.material = ShaderMaterial.new()
	dim.material.shader = preload("res://scripts/ui/backstage.gdshader")
	dim.material.set_shader_parameter("tint",tone)
	dim.color = Color.WHITE
	for path in ["WindowSkin","Background","Header/AvatarFrame","TranscriptFrame","InputSkin","TopicHint","Choice_Dim"]:
		var child := chat.get_node_or_null(path)
		if child: child.hide()
	if not trainee: chat.get_node("Topics").hide()
	# 旧场景的名牌只提供档案数据。姓名已在聊天栏显示。
	caption.hide()
	for c in [chat,head]:
		c.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	place(chat,448,30,672,588)
	if full_chat: host.ai_panel_scene_position = chat.position
	var paper := UI.panel(chat,Rect2(0,0,672,588),Color("#f5f5fc"),Color.WHITE,8)
	chat.move_child(paper,0)
	var base := UI.box(Color("#f2f2fa"),Color("#ffffffda"),1,8)
	base.set_corner_radius_all(24)
	paper.add_theme_stylebox_override("panel",base)
	place(head,0,0,672,84)
	var header_bg := UI.panel(head,Rect2(1,1,670,82),Color.WHITE,Color.TRANSPARENT,0)
	head.move_child(header_bg,0)
	var bar := UI.box(Color("#ffffff").lerp(tone,.09),Color.TRANSPARENT,0)
	bar.set_corner_radius_all(23)
	bar.corner_radius_bottom_left=0
	bar.corner_radius_bottom_right=0
	header_bg.add_theme_stylebox_override("panel",bar)
	var avatar: TextureRect = head.get_node("AvatarFrame/Avatar" if head.has_node("AvatarFrame/Avatar") else "Avatar")
	if avatar.get_parent()!=head: avatar.reparent(head,false)
	avatar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	avatar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	avatar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	place(avatar,26,16,50,50)
	var nameplate: Label = head.get_node("Name")
	nameplate.text = who
	type_label(nameplate,20,UI.INK,true)
	nameplate.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	place(nameplate,90,13,298,32)
	var status: Label = head.get_node("Status")
	if who == "韩叙言": status.text="练习室的灯还亮着。"
	if who == "姜恩彩": status.text="练习生评估"
	type_label(status,14,UI.PLUM)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	place(status,90,44,350,24)
	if trainee:
		var profile := caption.get_node("Name") as Label
		var personality := caption.get_node_or_null("Tone") as Label
		var age := profile.text.get_slice("（",1).trim_suffix("）").strip_edges()
		if personality and not age.is_empty() and not personality.text.is_empty():
			backing._bind_profile(avatar, status, age+"   ·   "+personality.text)
		var meter: Panel = head.get_node("EnergyMeter")
		meter.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
		place(meter,444,25,144,32)
		meter.get_node("EnergyTip").hide()
		var counter: Label = meter.get_node("EnergyLabel")
		type_label(counter,14,UI.PLUM)
		place(counter,98,0,45,32)
		counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		for i in 5:
			place(meter.get_node("Cell"+str(i+1)),i*19,12,14,8)
	if full_chat:
		var topics: HBoxContainer = chat.get_node("Topics")
		place(topics,24,438,624,46)
		topics.add_theme_constant_override("separation",10)
		for button in topics.get_children():
			if button is Button: chip(button,tone)
	var feed: ScrollContainer = chat.get_node("Transcript")
	place(feed,23,96,626,326 if trainee else 389)
	feed.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	feed.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	feed.get_node("MessageList").add_theme_constant_override("separation",13)
	feed.get_node("MessageList").size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var edit: TextEdit = chat.get_node("Input")
	place(edit,24,501,540,66)
	input_style(edit)
	action(chat.get_node("Send"),Vector2(580,501),false)
	action(chat.get_node("EndConversation"),Vector2(597,19),true)

func _bind_profile(avatar: TextureRect, status: Label, details: String) -> void:
	var original := status.text
	var toggle := Button.new()
	toggle.name = "Profile"
	toggle.toggle_mode = true
	toggle.accessibility_name = "人物资料"
	toggle.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var head := avatar.get_parent()
	head.add_child(toggle)
	head.move_child(toggle,avatar.get_index())
	place(toggle,21,11,60,60)
	avatar.mouse_filter = MOUSE_FILTER_IGNORE
	avatar.pivot_offset = avatar.size*.5
	for state in ["normal","hover","pressed","hover_pressed","focus"]:
		var hot: bool = state in ["hover","hover_pressed","pressed"]
		var fill := Color(accent,.50 if hot else .23)
		var style := UI.box(Color.TRANSPARENT if state=="focus" else fill,UI.PLUM,1 if state=="focus" else 0)
		style.set_corner_radius_all(30)
		toggle.add_theme_stylebox_override(state,style)
	toggle.toggled.connect(func(on: bool):
		status.text = details if on else original
		status.modulate.a = .35
		avatar.scale = Vector2(.90,.90)
		var reveal := toggle.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		reveal.tween_property(status,"modulate:a",1.,.2)
		reveal.tween_property(avatar,"scale",Vector2.ONE,.22)
		response = .75
	)

static func input_style(edit: TextEdit) -> void:
	edit.add_theme_font_override("font",UI.face(400))
	edit.add_theme_font_size_override("font_size",17)
	edit.add_theme_color_override("font_color",UI.INK)
	edit.add_theme_color_override("font_readonly_color",UI.PLUM)
	edit.add_theme_color_override("font_placeholder_color",Color("#737690"))
	edit.add_theme_color_override("caret_color",UI.INK)
	edit.add_theme_constant_override("line_spacing",2)
	for slot in ["normal","read_only","focus"]:
		var style := UI.box(Color.WHITE,Color("#a3a5ce" if slot=="focus" else "#dedfec"),1)
		style.content_margin_left=16
		style.content_margin_right=16
		style.content_margin_top=9
		style.content_margin_bottom=5
		edit.add_theme_stylebox_override(slot,style)

static func chip(b: Button,tone: Color) -> void:
	b.custom_minimum_size=Vector2.ZERO
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	for c in b.get_children():
		if c is TextureRect: c.hide()
	b.add_theme_font_override("font",UI.face(500))
	b.add_theme_font_size_override("font_size",16)
	for k in ["normal","hover","pressed","focus","disabled"]:
		var fill := Color.WHITE
		if k=="hover": fill=Color.WHITE.lerp(tone,.52)
		if k=="pressed": fill=UI.INK
		if k=="disabled": fill=Color("#e9eaf3")
		if k=="focus": fill=Color.TRANSPARENT
		b.add_theme_stylebox_override(k,UI.box(fill,Color("#9696ce" if k=="focus" else "#d8daea"),1))
		b.add_theme_color_override("font_color" if k=="normal" else "font_"+k+"_color",Color.WHITE if k=="pressed" else (UI.PLUM if k=="disabled" else UI.INK))

static func action(button: TextureButton, pos: Vector2, leave: bool) -> void:
	button.texture_normal=null
	button.texture_hover=null
	button.texture_pressed=null
	button.texture_disabled=null
	button.texture_focused=null
	button.texture_click_mask=null
	button.self_modulate=Color.WHITE
	button.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	button.tooltip_text="结束交谈" if leave else "发送"
	place(button,pos.x,pos.y,48 if leave else 68,46 if leave else 66)
	button.draw.connect(func():
		var c := button.size*.5
		var hot := button.is_hovered() or button.has_focus()
		var fg := UI.PLUM if leave else Color.WHITE
		var bg := Color("#e5e6f3") if leave else UI.INK
		if hot: bg=Color("#d6d8f0" if leave else "#52598b")
		if button.disabled: bg=Color("#dfe0ee" if leave else "#9294b2")
		button.draw_style_box(UI.box(bg,Color.TRANSPARENT,0),Rect2(Vector2.ZERO,button.size))
		if leave:
			button.draw_line(c-Vector2(10,0),c+Vector2(10,0),fg,2,true)
			button.draw_polyline(PackedVector2Array([c+Vector2(2,-8),c+Vector2(10,0),c+Vector2(2,8)]),fg,2,true)
		else:
			button.draw_polyline(PackedVector2Array([c+Vector2(-12,-2),c+Vector2(12,-11),c+Vector2(4,12),c+Vector2(-1,3),c+Vector2(-12,-2)]),fg,2,true)
			button.draw_line(c+Vector2(-1,3),c+Vector2(11,-10),fg,2,true)
	)

func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	phase+=delta
	response=maxf(0.,response-delta)
	queue_redraw()

func _draw() -> void:
	# 光轨跟随立绘的视线重心，回话时短暂提亮。
	var center := Vector2(216,278)
	var radii := Vector2(218,174) + Vector2.ONE*(2.*sin(phase)+response*4.)
	var path := PackedVector2Array()
	var light := PackedColorArray()
	var pearl := accent.lerp(Color.WHITE,.55)
	for i in 161:
		var angle := TAU*i/160.
		path.append(center + (Vector2.from_angle(angle)*radii).rotated(-.68))
		var opacity := .05+.36*pow(.5+.5*cos(angle*2.+phase*.28),2.)
		light.append(Color(pearl,opacity+response*.12))
	draw_polyline_colors(path,light,1.,true)
	for i in 8:
		var angle := TAU*i/8.+phase*.032
		var p := center+(Vector2.from_angle(angle)*radii).rotated(-.68)
		var r := (8. if i%3==0 else 3.)*(1.+.24*sin(i+phase*2.)+response*.65)
		var pts := PackedVector2Array()
		for j in 8:
			pts.append(p+Vector2.from_angle(j*PI/4.)*r*(1. if j%2==0 else .30))
		draw_colored_polygon(pts,Color(pearl,.94))

func line(feed: ScrollContainer, text: String, side: String, reveal: bool) -> void:
	var prose := side=="narration"
	var mine := side=="player"
	var row := HBoxContainer.new()
	row.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.alignment = BoxContainer.ALIGNMENT_CENTER if prose else (BoxContainer.ALIGNMENT_END if mine else BoxContainer.ALIGNMENT_BEGIN)
	var tile := PanelContainer.new()
	tile.mouse_filter=MOUSE_FILTER_IGNORE
	var fill := UI.INK if mine else Color.WHITE
	var bg := UI.box(Color.TRANSPARENT if prose else fill,Color.TRANSPARENT,0)
	bg.set_corner_radius_all(16)
	if mine: bg.corner_radius_bottom_right=4
	else: bg.corner_radius_top_left=4
	bg.content_margin_left=19
	bg.content_margin_right=19
	bg.content_margin_top=4 if prose else 13
	bg.content_margin_bottom=4 if prose else 13
	tile.add_theme_stylebox_override("panel",bg)
	var body := UI.label(tile,Rect2(),text,15 if prose else 18,UI.PLUM if prose else (Color.WHITE if mine else UI.INK),prose,true)
	body.custom_minimum_size.x=clampf(ceilf(UI.face(400).get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,15 if prose else 18).x)+4,44,554 if prose else 477)
	body.visible_characters_behavior=TextServer.VC_CHARS_AFTER_SHAPING
	body.visible_ratio=0. if reveal and not prose else 1.
	row.add_child(tile)
	feed.get_node("MessageList").add_child(row)
	row.modulate.a=0.
	row.pivot_offset=Vector2(feed.size.x if mine else 0.,0.)
	row.scale=Vector2(.98,.98)
	if not prose:
		if not mine: response=.95
		MusicManager.cue("send" if mine else "reply")
	await get_tree().process_frame
	await get_tree().process_frame
	feed.scroll_vertical=int(feed.get_v_scroll_bar().max_value)
	var entrance:=create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	entrance.tween_property(row,"modulate:a",1.,.19)
	entrance.tween_property(row,"scale",Vector2.ONE,.21)
	if reveal and not prose:
		entrance.tween_property(body,"visible_ratio",1.,clampf(text.length()*.018,.25,1.65)).set_trans(Tween.TRANS_LINEAR)
	await entrance.finished

static func interlude(stage: Control, location: Texture2D, who: String) -> void:
	var art:=TextureRect.new()
	art.texture=location
	art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter=Control.MOUSE_FILTER_IGNORE
	stage.add_child(art)
	stage.move_child(art,0)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var wash: ColorRect=stage.get_node("Veil")
	var stock:=ShaderMaterial.new()
	stock.shader=preload("res://scripts/ui/film.gdshader")
	stock.set_shader_parameter("tint",Color(COLORS.get(who,"#dbdafa")))
	wash.material=stock
	wash.color=Color.WHITE

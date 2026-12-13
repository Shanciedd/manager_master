extends RefCounted

const UI:=preload("res://scripts/ui/mimeow_theme.gd")
const Style:=preload("res://scripts/ui/green_room.gd")
const GUIDE := [
	["领取物资","走到咖啡机、打印机或礼物架旁，按 F 领取。","同事头顶会显示需要的物品","下一步"],
	["整理工作包","按 T 打开工作包，点选物品。走近同事，点击交付。","工作包有三格，点空格可以放回手中物品","下一步"],
	["赶上行程","移动时按住 Shift 冲刺。松开后，体力会逐渐恢复。","体力条在角色头顶","开始上班"]
]

static func style(s: Node) -> void:
	for i in s.guide_cards.size():
		var card: Panel=s.guide_cards[i]
		card.position=Vector2(257,151)
		card.size=Vector2(638,346)
		card.add_theme_stylebox_override("panel",UI.box(UI.PAPER,Color("#ffffffdc"),1,8))
		card.get_node("Brand").text="0%d   /   03" % (i+1)
		Style.type_label(card.get_node("Brand"),14,UI.PLUM)
		Style.type_label(card.get_node("Title"),26,UI.INK,true)
		var cap: Panel=card.get_node("KeyCap")
		cap.add_theme_stylebox_override("panel",UI.box(UI.INK,UI.INK,0,4))
		Style.type_label(cap.get_node("Key"),23 if i==2 else 32,Color.WHITE,true)
		cap.position=Vector2(112-cap.size.x*.5,143-cap.size.y*.5)
		card.get_node("Divider").color=Color("#dedeee")
		var steps: Label=card.get_node("Steps")
		Style.type_label(steps,19,UI.INK)
		Style.place(card.get_node("Brand"),40,15,558,28)
		Style.place(card.get_node("Title"),40,41,558,39)
		Style.place(card.get_node("Divider"),45,87,548,1)
		Style.place(card.get_node("Capacity"),45,205,548,47)
		Style.place(card.get_node("ContinueButton"),201,270,236,53)
		Style.place(steps,196,92,392,102)
		card.get_node("Capacity").add_theme_stylebox_override("panel",UI.box(Color("#ebecf8"),UI.LILAC,0))
		Style.type_label(card.get_node("Capacity/Label"),16,UI.PLUM)
		card.get_node("Title").text=GUIDE[i][0]
		steps.text=GUIDE[i][1]
		card.get_node("Capacity/Label").text=GUIDE[i][2]
		var next: Button=card.get_node("ContinueButton")
		Style.chip(next,UI.MINT)
		UI.primary(next)
		next.text=GUIDE[i][3]
		var icon:=TextureRect.new()
		icon.texture=s.result_rows[i].get_node("Icon").texture
		icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
		icon.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		card.add_child(icon)
		Style.place(icon,544,16,50,50)
	var hud: Panel=s.top_bar
	hud.add_theme_stylebox_override("panel",UI.box(Color("#202139f5"),Color("#ffffff66"),1,4))
	hud.position=Vector2(99,13)
	hud.get_node("Accent").hide()
	hud.get_node("Title").text="M I M E O W"
	hud.get_node("Objective").text="经纪部"
	for key in ["Objective","Title","ScoreCaption","Status"]:
		Style.type_label(hud.get_node(key),15,Color("#e1e1fb"))
	Style.type_label(s.score_value,26,Color.WHITE,true)
	Style.type_label(s.time_value,25,Color.WHITE,true)
	Style.place(s.score_value,323,13,84,46)
	Style.place(s.status_label,460,8,246,28)
	s.status_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	s.timer_progress.add_theme_stylebox_override("background",UI.box(Color("#424363"),UI.INK,0))
	s.timer_progress.add_theme_stylebox_override("fill",UI.box(Color("#b9c4fe"),UI.INK,0))
	s.task_toast.add_theme_stylebox_override("panel",UI.box(Color("#fcfbfff5"),UI.LILAC,1,4))
	Style.type_label(s.task_toast_title,17,UI.INK,true)
	Style.type_label(s.task_toast_detail,16,UI.PLUM)
	Style.type_label(s.combo_popup,24,Color("#49487e"),true)
	Style.type_label(s.countdown_number,66,Color.WHITE,true)
	Style.type_label(s.countdown_subtitle,18,Color.WHITE)
	var results: Control=s.get_node("ResultUI/Content")
	results.get_node("HeaderEyebrow").text="M I M E O W"
	Style.type_label(results.get_node("HeaderEyebrow"),14,UI.LILAC)
	Style.type_label(results.get_node("Header"),29,Color.WHITE,true)
	results.get_node("Header").text="下班前的留言"
	Style.type_label(s.result_summary,16,UI.LILAC)
	Style.type_label(s.result_loading,15,UI.LILAC)
	var shade:=ColorRect.new()
	shade.color=Color("#171931ac")
	shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	s.get_node("ResultUI/Backdrop").add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for row in s.result_rows:
		row.get_node("Bubble").hide()
		var paper:=UI.panel(row,Rect2(318,1,618,85),UI.PAPER,UI.PAPER,4)
		row.move_child(paper,0)
		var badge: Panel=row.get_node("ScoreBadge")
		badge.add_theme_stylebox_override("panel",UI.box(Color("#e3e5f8"),UI.INK,0))
		Style.type_label(badge.get_node("Label"),14,UI.PLUM,true)
		var author: Label=row.get_node("Name")
		author.show()
		Style.type_label(author,14,UI.PLUM,true)
		Style.place(author,338,5,180,23)
		author.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
		Style.type_label(row.get_node("Review"),16,UI.INK)
		Style.place(row.get_node("Review"),338,26,472,54)
		row.get_node("Review").add_theme_constant_override("line_spacing",2)
	var confirm: TextureButton=s.result_confirm
	Style.place(confirm,483,543,186,48)
	confirm.texture_normal=null
	confirm.texture_hover=null
	confirm.texture_pressed=null
	confirm.texture_disabled=null
	confirm.ignore_texture_size=true
	confirm.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	confirm.draw.connect(func():
		confirm.draw_style_box(UI.box(UI.MINT if confirm.is_hovered() else UI.PAPER,UI.PAPER,0),Rect2(Vector2.ZERO,confirm.size))
	)
	UI.label(confirm,Rect2(0,0,186,48),"继续",18,UI.INK,true)

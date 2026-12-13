extends Node2D

const UI:=preload("res://scripts/ui/mimeow_theme.gd")
const ITEMS:=["hair","decoration","top","short"]
const TITLES:=["发型","配饰","上装","下装"]
@onready var rig:Node2D=$CreatorScreen/skeleton
var indicators:Array[Label]=[]
var leaving:=false
var motion:Tween

func _ready() -> void:
	MusicManager._play("game_initial")
	$CreatorScreen/ColorRect2.hide()
	$CreatorScreen/ColorRect2/UI/DotTimer.stop()
	preload("res://scripts/ui/location_light.gd").dress($background)
	var stage:=Control.new()
	stage.size=Vector2(1152,648)
	$CreatorScreen.add_child(stage)
	$CreatorScreen.move_child(stage,0)
	var paper:=UI.panel(stage,Rect2(190,87,772,474),UI.PAPER,Color.WHITE,10)
	var print_area:=UI.panel(paper,Rect2(19,19,336,436),UI.LILAC,Color.TRANSPARENT,0)
	print_area.draw.connect(_print.bind(print_area))
	UI.label(print_area,Rect2(24,15,274,29),"M I M E O W     E N T.",13,UI.PLUM)
	UI.label(print_area,Rect2(24,376,288,42),Global.get_player_name(),21,UI.INK,true)
	UI.label(paper,Rect2(400,37,310,48),"上班第一天",28)
	rig.scale=Vector2(.54,.54)
	rig.position=Vector2(606,309)
	rig.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	for i in 4:
		var y:=106+63*i
		UI.label(paper,Rect2(402,y,72,44),TITLES[i],18,UI.PLUM)
		indicators.append(UI.label(paper,Rect2(529,y,146,44),"",17,UI.INK,true))
		_number(i)
		for direction in [-1,1]:
			var key:=UI.button(paper,Rect2(479 if direction<0 else 681,y,48,44),"‹" if direction<0 else "›",_change.bind(i,direction),Color.WHITE,25)
			key.tooltip_text=TITLES[i]
	UI.primary(UI.button(paper,Rect2(399,387,330,54),"出发",_on_texture_button_pressed,UI.INK,19))

func _print(area:Control)->void:
	area.draw_circle(Vector2(168,204),138,Color("#fbfaffc0"),true,-1,true)
	area.draw_arc(Vector2(168,204),148,0,TAU,100,Color.WHITE,1.4,true)
	for p in [Vector2(47,104),Vector2(272,85),Vector2(289,299),Vector2(93,347)]:
		var pts:=PackedVector2Array()
		for i in 8: pts.append(p+Vector2.from_angle(i*PI/4.)*(12. if i%2==0 else 3.))
		area.draw_colored_polygon(pts,Color("#8988c0"))
	area.draw_line(Vector2(35,369),Vector2(301,369),Color.WHITE,1.4)

func _number(i:int)->void:
	var keys:Array=Global.get(ITEMS[i]+"_collection").keys()
	indicators[i].text="%02d   /   %02d" % [keys.find(Global.get("selected_"+ITEMS[i]))+1,keys.size()]

func _change(i:int,direction:int)->void:
	if leaving:return
	var event:TextureButton=$CreatorScreen/ColorRect2.get_node(ITEMS[i]+"/"+("rightButton" if direction>0 else ("leftButoon" if i==0 else "leftButton")))
	event.pressed.emit()
	_number(i)
	MusicManager.cue("pickup")
	if motion and motion.is_valid(): motion.kill()
	motion=create_tween().set_trans(Tween.TRANS_QUAD)
	motion.tween_property(rig,"position:y",300.,.09).set_ease(Tween.EASE_OUT)
	motion.tween_property(rig,"position:y",309.,.13).set_ease(Tween.EASE_IN)

func _on_dot_timer_timeout() -> void:
	$CreatorScreen/ColorRect2/UI/DotTimer.stop()

func _on_texture_button_pressed() -> void:
	if leaving:return
	leaving=true
	MusicManager.cue("mark")
	SceneManager.change_scene("03","res://scenes/剧情/intro_01.tscn",
		{"pattern":"fade","speed":.5,"color":Color("#24243b")})

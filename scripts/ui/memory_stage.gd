extends Control

## 回顾页底部的像素舞台。每个角色保留自己的画幅与落脚点。
const ORDER := ["D", "A", "C", "B", "E"]
const AVATAR := {
	"韩叙言": ["A像素小人", Rect2(422,42,333,501)],
	"林夏雨": ["B像素小人", Rect2(391,73,385,468)],
	"崔昰昀": ["C像素小人", Rect2(411,66,363,483)],
	"达米": ["D像素小人", Rect2(425,86,316,456)],
	"宋银雨": ["E像素小人", Rect2(403,82,340,459)],
	"姜恩彩": ["老经纪人半身绘1", Rect2(433,47,319,601)],
	"李智妍": ["李智妍像素小人", Rect2(435,66,363,479)],
	"郑多温": ["../phase_02/character/郑多温像素小人", Rect2(397,48,364,502)],
	"赵幼琳": ["speaker state/赵幼琳", Rect2(497,23,213,616)]
}
const PALETTE := preload("res://scripts/ui/speaker_name_palette.gd")
const GROUND := 189.0
const SKY := Color("#faf9ff")
const HEART := ["0110110","1111111","1111111","0111110","0011100","0001000"]
var time := 0.0
var actors: Array[TextureRect] = []
var hops := [-2.,-2.,-2.,-2.,-2.]
var melody: AudioStreamPlayer
var stars: Array[Vector2] = []
var skyline: Array[Rect2] = []
var windows: Array[Rect2] = []
var near_start := 0

static func icon(parent: Control, author: String) -> void:
	var who := PALETTE.normalize(author)
	var disc := Control.new()
	disc.position = Vector2(0, 1)
	disc.size = Vector2(46,46)
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(disc)
	var tint := PALETTE.color_for(author, Color("#837bc0"))
	if who == "你" or (not author.is_empty() and author == Global.get_player_name()):
		tint = Color("#9882ba")
		for layer in ["body", "top_01", "hair_01"]:
			var sprite: SpriteFrames = load("res://sprite_frames/" + layer + ".tres")
			_tile(disc, sprite.get_frame_texture("idle_down",0), Rect2(22,20,390,390), 44)
	elif AVATAR.has(who):
		var bounds: Rect2 = AVATAR[who][1]
		bounds.size.y = bounds.size.x
		_tile(disc, load("res://Asset/character/" + AVATAR[who][0] + ".png"), bounds, 44)
	disc.draw.connect(func():
		if disc.get_child_count() > 0:
			disc.draw_circle(Vector2(23,23), 22, Color(tint,.13), true,-1,true)
		else:
			disc.draw_circle(Vector2(23,23), 12, Color("#e6e4fa"),true,-1,true)
			_spark(disc, Vector2(23,23), 1.5, Color("#837bc0"))
	)

static func _tile(parent: Control, tex: Texture2D, region: Rect2, height: float) -> TextureRect:
	var cut := AtlasTexture.new()
	cut.atlas = tex
	cut.region = region
	cut.filter_clip = true
	var picture := TextureRect.new()
	picture.texture = cut
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.size = Vector2(roundf(height * region.size.x / region.size.y),height)
	picture.position = Vector2.ONE
	picture.mouse_filter = MOUSE_FILTER_IGNORE
	parent.add_child(picture)
	return picture

func _ready() -> void:
	name = "MemoryStage"
	size = Vector2(744,224)
	position = Vector2(0,424)
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = true
	var rng := RandomNumberGenerator.new()
	rng.seed = 51
	for i in 20:
		stars.append(Vector2(rng.randi_range(15,725), rng.randi_range(18,102)))
	_skyline(0)
	near_start = skyline.size()
	_skyline(1)
	for i in ORDER.size():
		var data: Array = AVATAR[Global.get_character_name(ORDER[i])]
		var actor := _tile(self, load("res://Asset/character/" + data[0] + ".png"), data[1], 99 if i == 2 else 91)
		actor.position = Vector2(_x(i) - actor.size.x*.5, GROUND - actor.size.y).round()
		actor.pivot_offset = Vector2(actor.size.x*.5, actor.size.y)
		actors.append(actor)
	melody = AudioStreamPlayer.new()
	melody.stream = preload("res://Asset/audio/hover.mp3")
	melody.volume_db = -12
	add_child(melody)

func _x(i: int) -> float:
	return 372 + (i-2) * 100.0

func tap(screen_position: Vector2) -> void:
	var cursor := get_global_transform_with_canvas().affine_inverse() * screen_position
	for i in actors.size():
		if actors[i].get_rect().grow(9).has_point(cursor):
			hops[i] = 0.
			melody.pitch_scale = [0.84, .94, 1.06, 1.26, 1.41][i]
			melody.play()
			break

func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	time += delta
	var cursor := get_local_mouse_position()
	for i in actors.size():
		var actor := actors[i]
		hops[i] += delta if hops[i] >= 0 else 0.
		var t := float(hops[i])
		var jump := 19.0 * sin(PI*t/.44) if t >= 0 and t < .44 else 0.
		var over := actor.get_rect().grow(9).has_point(cursor)
		actor.position.y = roundf(GROUND - actor.size.y - jump - (4 if over else 0))
		actor.scale.y = 1.0 + .018*sin(time*3.1 + i*.9)
		actor.rotation = sin(t*TAU/.44)*.11 if jump > 0 else 0.
	queue_redraw()

static func _spark(canvas: Control, p: Vector2, r: float, ink: Color) -> void:
	canvas.draw_rect(Rect2(p.x-r*.5,p.y-r*3,r,r*6),ink)
	canvas.draw_rect(Rect2(p.x-r*3,p.y-r*.5,r*6,r),ink)
	canvas.draw_rect(Rect2(p.x-r*1.3,p.y-r*1.3,r*2.6,r*2.6),ink)

func _draw() -> void:
	# 淡紫晨空，沿江楼影、灯塔和一条有反光的舞台。
	for y in range(0,184,2):
		var c := SKY.lerp(Color("#d4d8fb"), smoothstep(.0,114.,y))
		c = c.lerp(Color("#ffdbdf"), smoothstep(96.,168.,y))
		draw_rect(Rect2(0,y,744,2),c)
	for i in 5:
		var x := floorf(fposmod(87.0 + i * 187 + time*3.5, 970.0)) - 150
		var y := 52. + (i*21)%55
		for r in [Rect2(0,0,107,4),Rect2(21,-5,65,5),Rect2(38,-9,26,4),Rect2(114,0,18,3)]:
			draw_rect(Rect2(r.position + Vector2(x,y), r.size), Color("#ffffffaa"))
	for i in stars.size():
		var tint := Color("#afa4dd") if i % 4 == 0 else Color.WHITE
		_spark(self, stars[i], (1.6 if i % 4 == 0 else .85), Color(tint,.52+.4*sin(time*1.8+i)))
	draw_circle(Vector2(570,123), 42, Color("#fff5dfce"))
	for i in skyline.size():
		draw_rect(skyline[i],Color("#c4bfe6") if i < near_start else Color("#adaddb"))
	for pane in windows:
		draw_rect(pane,Color("#fff6dbcf"))
	var tower := Color("#9898d1")
	for b in [Rect2(84,66,5,89),Rect2(79,68,15,12),Rect2(76,68,21,3),Rect2(85,37,3,32),Rect2(83,54,7,7)]:
		draw_rect(b, tower)
	draw_rect(Rect2(85,36,3,3),Color("#ff829f"))
	for y in [73,76]:
		draw_line(Vector2(80,y),Vector2(93,y),Color("#f7e3ff"),1)
	draw_rect(Rect2(0,173,744,51), Color("#dbdef6"))
	draw_rect(Rect2(0,173,744,3),Color("#ffffff"))
	for i in 8:
		draw_line(Vector2(0,180+i*6),Vector2(744,180+i*6),Color("#f1f0ff"),1)
	for i in 13:
		var x := i * 62.
		draw_line(Vector2(x,173),Vector2(x+(x-372)*.13,224),Color("#c2c5e8"),1)
	for i in actors.size():
		var x := _x(i)
		draw_set_transform(Vector2(x,GROUND+1),0,Vector2(1,.16))
		draw_circle(Vector2.ZERO,31,Color("#8785bc90"),true,-1,true)
		draw_set_transform(Vector2.ZERO)
		var t := float(hops[i])
		if t >= 0 and t < 1.05:
			for y in HEART.size():
				for j in HEART[y].length():
					if HEART[y][j] == "1":
						draw_rect(Rect2(x+(j-3)*3,57-t*32+y*3,3,3),Color(Color("#ef6197"),1.-smoothstep(.65,1.05,t)))

func _skyline(row: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 542 + row
	var x := -5
	while x < 744:
		var w := rng.randi_range(12,30)
		var y := 161 - rng.randi_range(5,34) - int(absf(x-370)*.072) + row*27
		skyline.append(Rect2(x,y,w,180-y))
		skyline.append(Rect2(x+4,y-6,w*.5,7))
		for col in range(x+4,x+w-2,6):
			for floor_y in range(y+4,170,8):
				if rng.randf() > .58:
					windows.append(Rect2(col,floor_y,3,4))
		x += w+2

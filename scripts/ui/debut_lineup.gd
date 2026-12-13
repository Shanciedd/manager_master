extends ColorRect

signal confirmed(ids: Array[String])
const UI := preload("res://scripts/ui/mimeow_theme.gd")
const CODES := ["A","B","C","D","E"]
const COLORS := ["#f5e1e1","#e5def9","#d9e8fd","#d6efe9","#f9ead0"]
const TRAITS := ["低音  /  创作","主舞  /  编舞","作曲  /  综艺","舞蹈  /  镜头","说唱  /  写词"]
var selected: Array[String] = []
var cards: Array[Button] = []
var confirm: Button
var count_label: Label

func _ready() -> void:
	color = Color("#f5f5fb")
	size = Vector2(1152,648)
	UI.label(self,Rect2(69,48,520,33),"M I M E O W      /      CR:OWN",15,UI.PLUM)
	UI.label(self,Rect2(67,86,600,61),"出道名单",37)
	count_label = UI.label(self,Rect2(983,91,100,48),"",22,UI.PLUM,true)
	for i in 5:
		var card := UI.button(self,Rect2(68+206*i,178,190,323),"",_toggle.bind(i))
		cards.append(card)
		card.clip_contents = true
		var art := TextureRect.new()
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.texture = load("res://Asset/character/%s.png" % CODES[i])
		art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		art.size = Vector2(287,215)
		art.position = Vector2(-48,19)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(art)
		UI.label(card,Rect2(0,239,190,34),Global.get_character_name(CODES[i]),21,UI.INK,true)
		UI.label(card,Rect2(0,275,190,28),TRAITS[i],15,UI.PLUM,true)
		UI.label(card,Rect2(140,10,36,31),"",18,UI.INK,true).name = "Order"
	confirm = UI.primary(UI.button(self,Rect2(843,541,239,55),"确认名单",_commit,UI.INK,18))
	confirm.add_theme_color_override("font_disabled_color",UI.PLUM)
	_update()

func _toggle(i: int) -> void:
	if selected.has(CODES[i]):
		selected.erase(CODES[i])
	elif selected.size() < 3:
		selected.append(CODES[i])
	else:
		var shake := cards[i].create_tween()
		shake.tween_property(cards[i],"position:x",68+206*i+4,.055)
		shake.tween_property(cards[i],"position:x",68+206*i,.095)
		return
	_update()

func _update() -> void:
	count_label.text = "%d  /  3" % selected.size()
	confirm.disabled = selected.size() != 3
	for i in 5:
		var card := cards[i]
		var index := selected.find(CODES[i])
		var chosen := index >= 0
		var hue := Color(COLORS[i])
		var border := UI.INK if chosen else Color("#e0dfe9")
		card.add_theme_stylebox_override("normal",UI.box(hue if chosen else Color.WHITE,border,2 if chosen else 1))
		card.add_theme_stylebox_override("hover",UI.box(hue.lightened(.25),border,2))
		card.get_node("Order").text = "0%d" % (index+1) if chosen else ""
		card.get_child(0).modulate = Color.WHITE if chosen or selected.size() < 3 else Color(1,1,1,.52)

func _commit() -> void:
	if selected.size() == 3 and not confirm.disabled:
		confirm.disabled = true
		confirmed.emit(selected.duplicate())

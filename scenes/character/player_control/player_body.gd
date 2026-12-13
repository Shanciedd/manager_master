extends Node2D

var body_parts_state = ["idle", "walk"]
var body_parts_direction = ["down", "side", "up"]
var current_state
var current_direction
var hairs={
	"01":preload("res://sprite_frames/hair_01.tres"),
	"02":preload("res://sprite_frames/hair_02.tres"),
	"03":preload("res://sprite_frames/hair_03.tres"),
	"04":preload("res://sprite_frames/hair_04.tres"),
}
var tops={
	"01":preload("res://sprite_frames/top_01.tres"),
	"02":preload("res://sprite_frames/top_02.tres"),
	"03":preload("res://sprite_frames/top_03.tres"),
	"04":preload("res://sprite_frames/top_04.tres"),
}
var shorts={
	"01":preload("res://sprite_frames/plants_01.tres"),
	"02":preload("res://sprite_frames/plants_02.tres"),
	"03":preload("res://sprite_frames/plants_03.tres"),
	"04":preload("res://sprite_frames/plants_04.tres"),
}

@onready var parts = [
	$Node2D/Body,
	$Node2D/Hair,
	$Node2D/Close,
	$Node2D/Plants
]

var isflip = false

func _ready():
	apply_selected_appearance()


func apply_selected_appearance() -> void:
	parts[1].sprite_frames = hairs[_appearance_key(Global.selected_hair, hairs)]
	parts[2].sprite_frames = tops[_appearance_key(Global.selected_top, tops)]
	parts[3].sprite_frames = shorts[_appearance_key(Global.selected_short, shorts)]

	current_state = body_parts_state[0]
	current_direction = body_parts_direction[0]
	change_animation()


func _appearance_key(selected_value: String, options: Dictionary) -> String:
	return selected_value if options.has(selected_value) else "01"
	

func body_state(direction):		
	if direction.length() > 0:
		current_state = body_parts_state[1]
		if direction.x != 0:
			current_direction = body_parts_direction[1]
			isflip = direction.x > 0
		elif direction.y == 1:
			current_direction = body_parts_direction[0]
		elif direction.y == -1:
			current_direction = body_parts_direction[2]
	else:
		current_state = body_parts_state[0]	
	
	change_animation()	


func change_animation():
	var anim_name = current_state + "_" + current_direction
	var master: AnimatedSprite2D = parts[0]
	master.flip_h = isflip
	if master.animation != anim_name or not master.is_playing():
		master.play(anim_name)
	for index in range(1, parts.size()):
		var part: AnimatedSprite2D = parts[index]
		if not part.sprite_frames or not part.sprite_frames.has_animation(anim_name):
			continue
		part.flip_h = isflip
		part.animation = anim_name
		part.pause()
		part.frame = master.frame
		part.frame_progress = master.frame_progress

extends CharacterBody2D

@onready var body = $skeleton/body
@onready var hair = $skeleton/hair
@onready var top = $skeleton/top
@onready var short = $skeleton/short
@onready var face = $skeleton/face
@onready var decoration = $skeleton/decoration
@onready var shoes = $skeleton/shoes
@onready var name_label = $skeleton/name


func _ready() -> void:
	initialize_player()


func initialize_player():
	body.texture=Global.body_collection[Global.selected_body]
	hair.texture=Global.hair_collection[Global.selected_hair]
	top.texture=Global.top_collection[Global.selected_top]
	short.texture=Global.short_collection[Global.selected_short]
	face.texture=Global.face_collection[Global.selected_face]
	if Global.selected_decoration != "none":
		decoration.texture=Global.decoration_collection[Global.selected_decoration]
	shoes.texture=Global.shoes_collection[Global.selected_shoes]
	name_label.text = Global.get_player_name()

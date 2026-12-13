class_name ProductionCredits
extends Control

## 制作团队片尾动画。场景会保持最后的黑场，由调用方在 finished 后接下一幕。

signal finished

@export_category("单列滚动")
@export_range(3.0, 30.0, 0.1) var roll_duration := 12.0
@export_range(0.0, 400.0, 1.0) var roll_start_padding := 48.0
@export_range(0.0, 400.0, 1.0) var roll_end_padding := 48.0
@export_range(0.0, 3.0, 0.01) var post_roll_hold_duration := 0.12

@export_category("黑场与最终排版")
@export_range(0.01, 2.0, 0.01) var blackout_in_duration := 0.14
@export_range(0.0, 2.0, 0.01) var blackout_hold_duration := 0.20
@export_range(0.01, 2.0, 0.01) var blackout_out_duration := 0.18
@export_range(0.0, 8.0, 0.05) var final_layout_hold_duration := 1.80
@export_range(0.01, 2.0, 0.01) var finish_fade_duration := 0.22

@export_category("音乐")
@export_range(-40.0, 6.0, 0.5) var music_volume_db := -2.0
@export_range(0.05, 3.0, 0.05) var music_fade_out_duration := 0.55

@onready var background: ColorRect = $Background
@onready var roll: Control = $ScrollClip/Roll
@onready var cards: Array[TextureRect] = [
	$ScrollClip/Roll/"01_菠菠菜",
	$ScrollClip/Roll/"02_赵最聪明",
	$ScrollClip/Roll/"03_匪头",
	$ScrollClip/Roll/"04_南瓜乌冬面",
	$ScrollClip/Roll/"05_C柚~",
	$ScrollClip/Roll/"06_呆呆",
]
@onready var final_layout: TextureRect = $FinalLayout
@onready var blackout: ColorRect = $Blackout
@onready var music: AudioStreamPlayer = $Music

var playing := false


func _ready() -> void:
	_reset_sequence()
	if get_tree().current_scene == self:
		play()


func play() -> void:
	if playing:
		return
	playing = true
	_reset_sequence()
	show()
	var night:=ShaderMaterial.new()
	night.shader=preload("res://scripts/ui/studio_dusk.gdshader")
	background.material=night
	$ScrollClip/Roll/TeamTitle.add_theme_font_override("font",preload("res://scripts/ui/mimeow_theme.gd").face(600))
	music.bus="Music"
	MusicManager.fade_to_db(.3,-80.)
	music.play()

	var roll_end_y := -roll.size.y - roll_end_padding
	var roll_tween := create_tween()
	roll_tween.set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN_OUT)
	roll_tween.tween_property(roll, "position:y", roll_end_y, roll_duration)
	await roll_tween.finished
	await get_tree().create_timer(post_roll_hold_duration).timeout
	blackout.show()
	var blink_in := create_tween()
	blink_in.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	blink_in.tween_property(blackout, "modulate:a", 1.0, blackout_in_duration)
	await blink_in.finished
	await get_tree().create_timer(blackout_hold_duration).timeout

	background.hide()
	for card in cards:
		card.hide()
	final_layout.show()
	var blink_out := create_tween()
	blink_out.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	blink_out.tween_property(blackout, "modulate:a", 0.0, blackout_out_duration)
	await blink_out.finished
	blackout.hide()

	await get_tree().create_timer(final_layout_hold_duration).timeout
	blackout.modulate.a = 0.0
	blackout.show()
	var finish_fade := create_tween().set_parallel(true)
	finish_fade.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	finish_fade.tween_property(blackout, "modulate:a", 1.0, finish_fade_duration)
	finish_fade.tween_property(music, "volume_db", -40.0, music_fade_out_duration)
	await finish_fade.finished
	music.stop()
	playing = false
	finished.emit()


func _reset_sequence() -> void:
	background.show()
	final_layout.hide()
	blackout.hide()
	blackout.modulate.a = 0.0
	music.stop()
	music.volume_db = music_volume_db
	roll.show()
	var viewport_height := size.y
	if viewport_height <= 0.0:
		viewport_height = 648.0
	roll.position = Vector2(0.0, viewport_height + roll_start_padding)
	for card in cards:
		card.show()

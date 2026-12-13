extends Node

const CREDITS_SCENE := preload("res://scenes/剧情/production_credits.tscn")


func _ready() -> void:
	var credits := CREDITS_SCENE.instantiate() as ProductionCredits
	add_child(credits)
	await get_tree().process_frame
	var expected_order := ["菠菠菜", "赵最聪明", "匪头", "南瓜乌冬面", "C柚~", "呆呆"]
	for index in range(expected_order.size()):
		assert(credits.cards[index].name.ends_with(expected_order[index]))
		if index > 0:
			assert(credits.cards[index].position.y > credits.cards[index - 1].position.y)

	credits.play()
	assert(credits.music.playing)
	await get_tree().create_timer(1.20).timeout
	await _capture("scroll_early")
	await get_tree().create_timer(5.20).timeout
	await _capture("scroll_middle")
	await get_tree().create_timer(3.60).timeout
	await _capture("scroll_late")
	await get_tree().create_timer(2.60).timeout
	await _capture("final_layout")
	await credits.finished
	assert(not credits.music.playing)
	print("Production credits visual: single-column order and final layout captured.")
	get_tree().quit()


func _capture(label: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("/tmp/production_credits_%s.png" % label)

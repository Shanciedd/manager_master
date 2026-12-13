extends RefCounted

static func dress(art: CanvasItem, strength:=.53, train:=false) -> void:
	if not art or (art.material and (not art.material is ShaderMaterial or art.material.shader!=preload("res://scripts/ui/morning_light.gdshader"))):
		return
	var light:=ShaderMaterial.new()
	light.shader=preload("res://scripts/ui/morning_light.gdshader")
	light.set_shader_parameter("strength",strength)
	light.set_shader_parameter("train",train)
	art.material=light

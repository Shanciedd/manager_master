class_name CinematicWipe
extends RefCounted

## A clean full-surface wipe for in-scene cuts. The transition front is one
## continuous diagonal plane: no noise, particles, tiles, or isolated pixels.

const WIPE_SHADER := """
shader_type canvas_item;

uniform float amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 wipe_color : source_color = vec4(0.08, 0.06, 0.11, 1.0);
uniform float direction = 1.0;
uniform float slant : hint_range(-0.4, 0.4) = 0.12;
uniform float softness : hint_range(0.001, 0.15) = 0.025;

void fragment() {
	if (amount <= 0.0001) {
		COLOR = vec4(wipe_color.rgb, 0.0);
	} else if (amount >= 0.9999) {
		COLOR = wipe_color;
	} else {
		float slant_offset = UV.y * slant;
		float minimum_phase = min(0.0, slant);
		float phase_range = 1.0 + abs(slant);
		float phase = (UV.x + slant_offset - minimum_phase) / phase_range;
		if (direction < 0.0) {
			phase = 1.0 - phase;
		}
		float mask = smoothstep(phase - softness, phase + softness, amount);
		COLOR = vec4(wipe_color.rgb, mask * wipe_color.a);
	}
}
"""


static func wipe_swap(
	host: Control,
	swap_content: Callable,
	options: Dictionary = {}
) -> void:
	if not is_instance_valid(host) or not swap_content.is_valid():
		return
	var viewport_size := host.get_viewport_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		swap_content.call()
		return

	var shader := Shader.new()
	shader.code = WIPE_SHADER
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("amount", 0.0)
	material.set_shader_parameter(
		"wipe_color",
		options.get("color", Color("#15111F"))
	)
	material.set_shader_parameter("direction", float(options.get("direction", 1.0)))
	material.set_shader_parameter("slant", float(options.get("slant", 0.12)))
	material.set_shader_parameter("softness", float(options.get("softness", 0.025)))

	var canvas := CanvasLayer.new()
	canvas.name = &"CinematicWipeLayer"
	canvas.layer = int(options.get("layer", 90))
	host.add_child(canvas)

	var overlay := ColorRect.new()
	overlay.name = &"Wipe"
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.position = Vector2.ZERO
	overlay.size = viewport_size
	overlay.color = Color.WHITE
	overlay.material = material
	canvas.add_child(overlay)

	var cover := host.create_tween()
	cover.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN_OUT)
	cover.tween_property(
		material,
		"shader_parameter/amount",
		1.0,
		maxf(float(options.get("cover_time", 0.46)), 0.01)
	)
	await cover.finished

	swap_content.call()
	await host.get_tree().process_frame

	var reveal := host.create_tween()
	reveal.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN_OUT)
	reveal.tween_property(
		material,
		"shader_parameter/amount",
		0.0,
		maxf(float(options.get("reveal_time", 0.42)), 0.01)
	)
	await reveal.finished
	canvas.queue_free()

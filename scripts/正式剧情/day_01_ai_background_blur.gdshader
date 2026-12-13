shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float blur_lod : hint_range(0.0, 5.0) = 4.2;

void fragment() {
	vec4 blurred = textureLod(screen_texture, SCREEN_UV, blur_lod);
	vec4 overlay_tint = COLOR;
	blurred.rgb = mix(blurred.rgb, overlay_tint.rgb, overlay_tint.a);
	COLOR = vec4(blurred.rgb, 1.0);
}

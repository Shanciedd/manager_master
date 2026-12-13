shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float blur_lod : hint_range(0.0, 5.0) = 2.6;

void fragment() {
	vec4 blurred = textureLod(screen_texture, SCREEN_UV, blur_lod);
	blurred.rgb = mix(blurred.rgb, vec3(0.78, 0.83, 0.86), 0.24);
	COLOR = vec4(blurred.rgb, 0.86);
}

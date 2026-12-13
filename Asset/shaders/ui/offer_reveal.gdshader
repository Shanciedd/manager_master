shader_type canvas_item;

// -0.08 = 完全隐藏，1.0 = 完全显示。
uniform float reveal : hint_range(-0.08, 1.0) = -0.08;
uniform float feather : hint_range(0.005, 0.15) = 0.055;
uniform float reveal_start_y : hint_range(0.0, 1.0) = 0.108;
uniform float reveal_end_y : hint_range(0.0, 1.0) = 0.892;

void fragment() {
	vec4 tex = texture(TEXTURE, UV) * COLOR;
	float reveal_height = max(reveal_end_y - reveal_start_y, 0.0001);
	float text_y = (SCREEN_UV.y - reveal_start_y) / reveal_height;
	float reveal_mask = 1.0 - smoothstep(reveal, reveal + feather, text_y);
	tex.a *= reveal_mask;
	COLOR = tex;
}

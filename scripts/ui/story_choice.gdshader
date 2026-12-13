shader_type canvas_item;

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;

void fragment() {
	vec3 room = textureLod(screen, SCREEN_UV, 2.05).rgb;
	float falloff = smoothstep(0.0, .77, length((UV - vec2(.50,.47)) * vec2(.91,1.)));
	vec3 ink = mix(vec3(.090,.105,.202),vec3(.180,.184,.305),UV.y);
	COLOR = vec4(mix(room, ink, .695 - .37*falloff), COLOR.a);
}

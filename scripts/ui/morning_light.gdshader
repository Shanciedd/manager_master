shader_type canvas_item;

// 层次限定在背景，不影响文字与人物。窗框投影、玻璃反光各自移动。
uniform bool train = false;
uniform float strength : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec3 source = COLOR.rgb;
	vec2 uv = UV;
	float rim = smoothstep(.36,.75,distance(uv, vec2(.49,.46)));
	float u = uv.x - .18 * (uv.y - .5);
	vec3 light = source;
	if (train) {
		float phase = fract((u + TIME * .48) * .58);
		float shade = smoothstep(.0,.07,phase) * (1. - smoothstep(.08,.19,phase));
		float glint = 1. - smoothstep(.0, .085, abs(phase - .225));
		float windows = smoothstep(.15,.35,abs(uv.x-.5)) * (1.-smoothstep(.48,.92,uv.y));
		light *= 1. - shade * (.045 + .09 * windows);
		light += vec3(.11,.075,.05) * (glint + .24) * windows;
		light += vec3(.023,.013,.042) * (1.-source);
	} else {
		float ray = uv.x + .57 * uv.y + .023 * sin(TIME * .30);
		float sun = smoothstep(.68,1.06,ray) * (1. - smoothstep(1.19,1.43,ray));
		float beams = pow(.5 + .5 * cos(ray*36.), 4.);
		light += vec3(.10,.068,.036) * sun * (.46 + beams*.5);
		light += vec3(.022,.011,.039) * (1. - source);
	}
	light *= 1. - .11 * rim;
	COLOR.rgb = mix(source, light, strength);
}

shader_type canvas_item;
void fragment() {
	vec2 uv = UV;
	vec3 night = mix(vec3(.085,.085,.175),vec3(.24,.258,.425),uv.y);
	float aurora = sin(uv.x*5.1+TIME*.13)*.12+uv.y;
	night += vec3(.108,.082,.144)*exp(-13.*pow(abs(aurora-.44),2.));
	vec2 cell = uv*vec2(27.,15.);
	float rand = fract(sin(dot(floor(cell),vec2(43.3,91.5)))*2312.);
	vec2 d = abs(fract(cell)-vec2(.2+rand*.61,.7-rand*.53));
	float star = (1.-smoothstep(.0,.044,length(d)))*step(.75,rand);
	night+=star*(.48+.29*sin(TIME*1.4+rand*31.));
	COLOR=vec4(night,COLOR.a);
}

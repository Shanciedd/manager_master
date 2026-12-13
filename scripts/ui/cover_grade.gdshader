shader_type canvas_item;

void fragment() {
	vec4 ink = texture(TEXTURE,UV);
	float luma = dot(ink.rgb,vec3(.21,.72,.07));
	vec3 film = mix(vec3(luma),ink.rgb,.90);
	film = mix(film,vec3(.13,.13,.25),.14*(1.-luma));
	film = mix(film,vec3(.86,.87,1.),.065);
	COLOR = vec4(film,ink.a);
}

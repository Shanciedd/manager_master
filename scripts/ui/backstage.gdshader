shader_type canvas_item;
uniform sampler2D back : hint_screen_texture, filter_linear_mipmap;
uniform vec4 tint : source_color;
void fragment(){
	vec2 p = SCREEN_UV;
	vec3 source = textureLod(back,p,3.35).rgb;
	vec3 base = mix(vec3(.091,.105,.209),vec3(.34,.36,.57),1.-p.y);
	vec2 d = (p-vec2(.19,.38))*vec2(1.778,1.);
	float halo = exp(-8.*dot(d,d));
	float ray = p.x+.42*p.y+.04*sin(.37*TIME);
	float glow = pow(.5+.5*cos(ray*18.),5.);
	vec3 out_color = mix(base,source,.27)+tint.rgb*(.30*halo+.028*glow);
	out_color = mix(out_color, vec3(.10,.09,.19), .42*smoothstep(.52,1.,p.y));
	COLOR = vec4(out_color,COLOR.a);
}

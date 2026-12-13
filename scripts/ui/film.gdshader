shader_type canvas_item;
uniform sampler2D backdrop: hint_screen_texture, filter_linear_mipmap;
uniform vec4 tint: source_color;
void fragment(){
	vec2 p=SCREEN_UV;
	vec3 src=textureLod(backdrop,p,2.9).rgb;
	float edge=smoothstep(.18,.72,length((p-.5)*vec2(.87,1.16)));
	vec3 haze=mix(vec3(.977,.977,.999),tint.rgb,.13+.03*sin(.45*TIME));
	float band=p.x+.42*p.y+.035*sin(TIME*.42);
	vec3 stock=mix(haze,src,.088+.34*edge);
	stock+=.032*pow(.5+.5*cos(21.*band),3.);
	COLOR=vec4(stock,COLOR.a);
}

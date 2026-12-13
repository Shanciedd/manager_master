shader_type canvas_item;

// Slow pearlescent reflections on a matte sleeve.
void fragment() {
	vec2 p = UV * vec2(1152.,648.);
	vec2 q = p - vec2(868.,375.);
	float r = length(q);
	vec3 pearl = mix(vec3(.99,.98,.995),vec3(.815,.838,.997),smoothstep(210.,950.,p.x));
	pearl += vec3(.126,.035,.031)*smoothstep(0.,410.,p.y)*smoothstep(330.,850.,p.x);
	pearl += .037*cos(p.x*.014+p.y*.008+TIME*.28)*smoothstep(300.,690.,p.x);
	pearl += .085*(1.-smoothstep(290.,403.,r));
	pearl += .145*(1.-smoothstep(.4,1.6,abs(r-406.)));
	pearl += .105*(1.-smoothstep(.4,1.5,abs(r-416.)));
	pearl += .07*(1.-smoothstep(.4,1.3,abs(r-459.)));
	COLOR = vec4(pearl,1.);
}

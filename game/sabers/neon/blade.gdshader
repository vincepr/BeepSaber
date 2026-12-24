shader_type spatial;
render_mode unshaded, shadows_disabled;

uniform vec4 color : source_color = vec4(1.0, 0.0, 0.0, 1.0);

void fragment() {
	float facing = clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
	// white hot in the middle, the color wins towards the edge
	vec3 core = mix(color.rgb * 1.3, vec3(1.0) + color.rgb * 0.4, smoothstep(0.25, 0.85, facing));
	ALBEDO = core;
}

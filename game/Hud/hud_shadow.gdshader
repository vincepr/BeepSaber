shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float d = max(1.0 - dot(p, p), 0.0);
	ALBEDO = vec3(0.0, 0.0, 0.01);
	ALPHA = 0.72 * smoothstep(0.0, 0.6, d);
}

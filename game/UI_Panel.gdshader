shader_type spatial;
render_mode unshaded, cull_back;
uniform vec2 size = vec2(1.0);
uniform float highlight = 0.0;

void fragment() {
	float left_border = 1.0 / (128.0 * size.x);
	float top_border = 1.0 / (128.0 * size.y);
	float right_border = 1.0 - left_border;
	float bottom_border = 1.0 - top_border;
	// smooth lines instead of a hard edge, so they do not flicker when the head moves
	vec2 pixel = fwidth(UV) + 0.00001;
	vec2 to_line = max(vec2(left_border, top_border) - UV, UV - vec2(right_border, bottom_border));
	vec2 line = clamp(to_line / pixel + 0.5, 0.0, 1.0);
	ALBEDO = mix(vec3(0.015625 * highlight), vec3(1.0), max(line.x, line.y));
}

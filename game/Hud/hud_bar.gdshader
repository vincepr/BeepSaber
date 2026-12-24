shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;

// The progress of the song, with a bright point where it is now
uniform float value = 0.0;
uniform vec4 color : source_color = vec4(1.0);
uniform float aspect = 20.0;

void fragment() {
	float y = abs(UV.y * 2.0 - 1.0);
	float line = 1.0 - smoothstep(0.10, 0.10 + fwidth(UV.y) * 3.0, y);
	float done = step(UV.x, value);
	vec2 to_point = vec2((UV.x - value) * aspect, UV.y - 0.5) * 2.0;
	float point = max(1.0 - length(to_point), 0.0);
	ALBEDO = color.rgb * (line * mix(0.08, 0.8, done) + point * point * 2.0);
}

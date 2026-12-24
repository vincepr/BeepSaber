shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;

// A ring that fills up clockwise from the top
uniform float value = 0.0;
uniform vec4 color : source_color = vec4(1.0);
uniform float width = 0.055;
uniform int segments = 0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float pixel = fwidth(r) + 0.001;
	float around = fract(atan(p.x, -p.y) / TAU + 1.0);
	float ring = 1.0 - smoothstep(width - pixel, width + pixel, abs(r - 0.82));
	float inside = around <= value ? 1.0 : 0.0;
	if (segments > 0) {
		float gap = abs(fract(around * float(segments) + 0.5) - 0.5) / float(segments) * TAU * r;
		ring *= smoothstep(0.018, 0.018 + pixel * 2.0, gap);
	}
	float glow = max(1.0 - abs(r - 0.82) / 0.18, 0.0);
	ALBEDO = color.rgb * (ring * mix(0.07, 1.1, inside) + glow * glow * 0.22 * inside);
}

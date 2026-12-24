shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled;

// A flat grid that turns into mountains. VERTEX.x is the column away from the
// track, VERTEX.z the row. UV has the corners of a cell, for the lines.
#include "scenery.gdshaderinc"

uniform float side = 1.0;
uniform float cell = 5.0;
uniform float first_x = 13.0;
uniform vec3 fog_color = vec3(0.16, 0.03, 0.09);

varying float height;

float ridge(vec2 p) {
	// the first columns stay low, so the mountains rise out of the plain
	float rise = smoothstep(0.0, 5.0, p.x);
	float shape = 0.35 + 0.65 * hash2(vec2(p.x, mod(p.y, 192.0)));
	return rise * shape * (4.0 + p.x * 1.15);
}

void vertex() {
	float row = floor(track_travel / cell);
	float moved = track_travel - row * cell;
	vec2 id = vec2(VERTEX.x, VERTEX.z - row);
	height = ridge(id) * (1.0 + 0.22 * music.x * smoothstep(1.0, 5.0, VERTEX.x));
	VERTEX = vec3(side * (first_x + VERTEX.x * cell), height - 0.05, VERTEX.z * cell + moved);
}

void fragment() {
	vec2 pixel = fwidth(UV);
	vec2 edge = min(fract(UV), 1.0 - fract(UV));
	vec2 lines = (1.0 - smoothstep(vec2(0.012), vec2(0.012) + pixel * 1.5, edge)) * clamp(0.05 / max(pixel, vec2(0.0001)), 0.0, 1.0);
	float line = max(lines.x, lines.y);
	vec3 light = side < 0.0 ? show_left : show_right;
	vec3 color = mix(vec3(0.010, 0.003, 0.022), vec3(0.045, 0.008, 0.055), clamp(height / 14.0, 0.0, 1.0));
	color += (vec3(0.30, 0.03, 0.34) + light * 0.55 + show_center * 0.2) * line * (0.55 + 0.5 * beat_pulse);
	ALBEDO = mix(color, fog_color, smoothstep(25.0, 105.0, length(VERTEX)));
}

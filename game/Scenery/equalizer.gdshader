shader_type spatial;
render_mode unshaded, shadows_disabled;

// Columns that show the music. INSTANCE_CUSTOM.x is the frequency band.
#include "scenery.gdshaderinc"

const int BANDS = 16;
uniform float bands[BANDS];
uniform float height = 5.0;
uniform vec3 fog_color = vec3(0.0);

varying float column_y;
varying flat float level;
varying flat vec3 light;

void vertex() {
	level = 0.05 + bands[clamp(int(INSTANCE_CUSTOM.x + 0.5), 0, BANDS - 1)] * 0.95;
	column_y = VERTEX.y * level * height;
	VERTEX.y = column_y;
	light = mix(show_rings, INSTANCE_CUSTOM.y < 0.5 ? show_left : show_right, 0.5);
}

void fragment() {
	float top = level * height;
	float pixel = fwidth(column_y);
	// separate segments, like the display of an amplifier
	float segment = fract(column_y * 4.0);
	float gap = smoothstep(0.0, 0.08 + pixel * 4.0, segment) * smoothstep(0.0, 0.08 + pixel * 4.0, 1.0 - segment);
	gap = mix(gap, 0.85, clamp(pixel * 6.0, 0.0, 1.0));
	vec3 lit = light + show_center * 0.25 + vec3(0.012, 0.014, 0.03);
	float up = column_y / max(top, 0.01);
	vec3 color = lit * (0.10 + 0.55 * up * up) * gap;
	color += mix(lit, vec3(max(max(lit.r, lit.g), lit.b)), 0.5) * smoothstep(top - 0.12, top - 0.10, column_y);
	color *= 0.55 + 0.45 * abs(NORMAL.z);
	ALBEDO = mix(color, fog_color, smoothstep(10.0, 75.0, length(VERTEX)));
}

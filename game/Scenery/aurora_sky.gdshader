shader_type spatial;
render_mode unshaded, shadows_disabled;

#include "scenery.gdshaderinc"
#include "sky_common.gdshaderinc"

void vertex() {
	sphere_pos = VERTEX;
}

float hills(float around, float size, float seed) {
	return (sin(around * 5.0 + seed) * 0.5 + sin(around * 11.0 + seed * 2.0) * 0.3
		+ abs(fract(around * 7.0 + seed) - 0.5) * 0.7 + abs(fract(around * 17.0 + seed) - 0.5) * 0.35 + 0.8) * size;
}

void fragment() {
	vec3 d = get_direction();
	float up = d.y;
	float around = atan(d.x, -d.z);
	vec3 color = mix(vec3(0.012, 0.040, 0.075), vec3(0.0025, 0.005, 0.018), smoothstep(0.0, 0.5, up));
	color += show_back * 0.06 * exp(-up * 5.0);

	vec2 cell_pos = vec2(around * 26.0, up * 32.0);
	vec2 cell = floor(cell_pos);
	float chance = hash2(cell);
	vec2 star = fract(cell_pos) - 0.3 - 0.4 * vec2(hash2(cell + 3.1), hash2(cell + 7.7));
	star *= vec2(sqrt(1.0 - up * up), 0.8 / max(sqrt(1.0 - up * up), 0.3));
	color += vec3(0.7, 0.8, 1.0) * step(0.78, chance) * smoothstep(0.005, 0.0, dot(star, star)) * smoothstep(0.05, 0.3, up) * (0.45 + 0.4 * sin(TIME + chance * 80.0));

	// moon
	float to_moon = length(d - normalize(vec3(0.42, 0.40, -0.82)));
	float pixel = fwidth(to_moon) + 0.0005;
	color += vec3(0.75, 0.85, 1.0) * (1.0 - smoothstep(0.050 - pixel, 0.050 + pixel, to_moon));
	color += vec3(0.10, 0.16, 0.24) * exp(-to_moon * 7.0);

	// two rows of mountains with snow on top
	float far_hill = hills(around, 0.062, 1.0);
	float near_hill = hills(around, 0.036, 4.0);
	float edge = fwidth(up) + 0.0005;
	vec3 far_color = mix(vec3(0.010, 0.026, 0.050), vec3(0.055, 0.095, 0.14), smoothstep(far_hill * 0.55, far_hill, up)) + show_back * 0.012;
	color = mix(far_color, color, smoothstep(far_hill - edge, far_hill + edge, up));
	color = mix(vec3(0.003, 0.009, 0.020) + show_center * 0.008, color, smoothstep(near_hill - edge, near_hill + edge, up));
	ALBEDO = dither(color, FRAGCOORD.xy);
}

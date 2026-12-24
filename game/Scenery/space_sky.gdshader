shader_type spatial;
render_mode unshaded, shadows_disabled;

#include "scenery.gdshaderinc"

uniform sampler2D nebula : filter_linear, repeat_enable;

varying vec3 sphere_pos;

void vertex() {
	sphere_pos = VERTEX;
}

void fragment() {
	vec3 d = normalize(sphere_pos);
	vec2 uv = vec2(atan(d.x, d.z) / TAU + 0.5, 0.5 - asin(clamp(d.y, -1.0, 1.0)) / PI);
	vec3 gas = textureLod(nebula, uv, 0.0).rgb;
	vec3 tint = mix(vec3(0.02, 0.12, 0.30), vec3(0.24, 0.03, 0.26), smoothstep(0.35, 0.65, gas.b));
	vec3 color = vec3(0.0016, 0.0018, 0.0060);
	color += tint * gas.r * 0.65 + mix(tint, vec3(0.5, 0.6, 0.9), 0.5) * gas.g * 0.7;
	// the lights of the show shine through the clouds
	color += show_back * (gas.r * 0.12 + gas.g * 0.30) * (0.7 + 0.6 * beat_pulse);
	// far away star at the end of the track
	float to_end = length(vec2(d.x, d.y - 0.03));
	float ahead = step(d.z, 0.0);
	color += (vec3(0.05, 0.07, 0.14) + show_center * 0.5) * ahead * (0.0022 / (to_end * to_end + 0.004)) * (0.8 + 0.5 * beat_pulse);
	color += (vec3(0.03, 0.04, 0.08) + show_center * 0.3) * ahead * exp(-abs(d.y - 0.03) * 220.0) * exp(-abs(d.x) * 5.0);

	// stars in two sizes
	for (int i = 0; i < 2; i++) {
		float scale = i == 0 ? 26.0 : 52.0;
		vec2 cell_pos = vec2(uv.x * TAU * scale, (uv.y - 0.5) * PI * scale);
		vec2 cell = floor(cell_pos);
		float chance = hash2(cell + float(i) * 19.0);
		vec2 star = fract(cell_pos) - 0.3 - 0.4 * vec2(hash2(cell + 3.1), hash2(cell + 7.7));
		star.x *= sqrt(1.0 - d.y * d.y);
		float width = i == 0 ? 0.0035 : 0.010;
		color += mix(vec3(0.5, 0.65, 1.0), vec3(1.0, 0.8, 0.6), hash2(cell + 5.0)) * step(0.86, chance) * smoothstep(width, 0.0, dot(star, star)) * (chance - 0.74) * 4.0;
	}
	ALBEDO = dither(color, FRAGCOORD.xy);
}

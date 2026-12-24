shader_type spatial;
render_mode unshaded, shadows_disabled;

#include "scenery.gdshaderinc"
#include "sky_common.gdshaderinc"

const vec3 SUN = vec3(0.0, 0.235, -0.972);
const float SUN_SIZE = 0.255;

void vertex() {
	sphere_pos = VERTEX;
}

void fragment() {
	vec3 d = get_direction();
	float up = d.y;
	vec3 color = mix(vec3(0.30, 0.055, 0.12), vec3(0.085, 0.012, 0.11), smoothstep(0.0, 0.22, up));
	color = mix(color, vec3(0.010, 0.005, 0.038), smoothstep(0.15, 0.62, up));
	// the glow of the sunset lies ahead, behind the player it is night
	color *= 0.28 + 0.72 * smoothstep(0.7, -0.9, d.z);
	color += show_back * 0.05 * exp(-up * 4.0);

	// stars
	vec2 cell_pos = vec2(atan(d.x, d.z) * 24.0, up * 30.0);
	vec2 cell = floor(cell_pos);
	float chance = hash2(cell);
	vec2 star = fract(cell_pos) - 0.3 - 0.4 * vec2(hash2(cell + 3.1), hash2(cell + 7.7));
	star *= vec2(sqrt(1.0 - up * up), 0.8 / max(sqrt(1.0 - up * up), 0.3));
	float bright = step(0.80, chance) * smoothstep(0.005, 0.0, dot(star, star));
	color += vec3(0.65, 0.7, 1.0) * bright * smoothstep(0.2, 0.5, up) * (0.5 + 0.5 * sin(TIME * 1.5 + chance * 60.0));

	if (d.z < 0.0) {
		vec2 p = d.xy - SUN.xy;
		float size = SUN_SIZE * (1.0 + 0.025 * beat_pulse);
		float r = length(p);
		float pixel = fwidth(r) + 0.0005;
		float disc = 1.0 - smoothstep(size - pixel, size + pixel, r);
		float height = p.y / size;
		// stripes that get wider towards the bottom and slowly sink
		float stripe = fract(height * 4.5 + TIME * 0.12);
		float cut = clamp(0.42 - height * 0.62, 0.0, 0.85) * step(height, 0.55);
		float soft = fwidth(height) * 5.5;
		float bar = smoothstep(cut - soft, cut + soft, stripe) * (1.0 - smoothstep(1.0 - soft, 1.0, stripe) * step(0.001, cut));
		disc *= mix(1.0, bar, step(0.001, cut));
		vec3 sun = mix(vec3(1.0, 0.055, 0.24), vec3(1.25, 0.62, 0.06), smoothstep(-0.9, 0.9, height));
		color = mix(color, sun * (1.0 + 0.25 * beat_pulse), disc);
		float corona = max(r - size, 0.0);
		color += vec3(0.75, 0.13, 0.20) * exp(-corona * 7.0) * 0.42 * (1.0 + 0.5 * beat_pulse) * (1.0 - disc);
	}
	ALBEDO = dither(color, FRAGCOORD.xy);
}

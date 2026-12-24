shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;

// A curtain of light: UV.x runs along it, UV.y up
#include "scenery.gdshaderinc"

uniform float seed = 0.0;
uniform float brightness = 1.0;
uniform vec3 low_color = vec3(0.03, 0.42, 0.20);
uniform vec3 high_color = vec3(0.16, 0.05, 0.38);
// which light of the show colors it
uniform int show_light = 0;

varying float along;

float smooth_noise(float x) {
	float i = floor(x), f = fract(x);
	return mix(hash1(i), hash1(i + 1.0), f * f * (3.0 - 2.0 * f));
}

void vertex() {
	along = UV.x * 9.0 + seed;
	float t = TIME * 0.10;
	VERTEX.z += sin(along * 1.3 + t * 2.0) * 7.0 + sin(along * 2.9 - t * 3.0) * 3.0;
	VERTEX.y += sin(along * 0.9 + t * 1.6) * 4.0 + UV.y * sin(along * 1.7 + t) * 4.0;
}

void fragment() {
	float t = TIME * 0.22;
	// rays that wander along the curtain
	float rays = smooth_noise(along * 7.0 + t * 1.3) * 0.6 + smooth_noise(along * 16.0 - t * 2.0) * 0.4;
	float cloud = smooth_noise(along * 1.4 - t * 0.7);
	float reach = 0.35 + 0.65 * rays;
	float shape = smoothstep(0.0, 0.06 + 0.05 * rays, UV.y) * pow(max(1.0 - UV.y / reach, 0.0), 1.5);
	shape *= smoothstep(0.0, 0.12, UV.x) * smoothstep(0.0, 0.12, 1.0 - UV.x);
	vec3 light = get_show_light(show_light);
	vec3 color = mix(low_color, high_color, smoothstep(0.05, 0.5, UV.y)) * 1.5 + light * 0.45;
	ALBEDO = color * shape * (0.35 + 0.65 * cloud) * brightness * (0.85 + 0.5 * music.w + 0.25 * beat_pulse);
}

shader_type spatial;
render_mode unshaded, shadows_disabled;

#include "scenery.gdshaderinc"
#include "sky_common.gdshaderinc"

void vertex() {
	sphere_pos = VERTEX;
}

void fragment() {
	vec3 d = get_direction();
	float ahead = max(-d.z, 0.0);
	// haze over the horizon, brightest where the track ends
	float haze = exp(-d.y * 7.0);
	vec3 color = mix(vec3(0.0022, 0.0022, 0.0075), vec3(0.012, 0.010, 0.032), haze);
	color += show_back * haze * (0.03 + 0.10 * pow(ahead, 6.0));
	float to_end = length(vec2(d.x, (d.y - 0.02) * 1.6));
	float glow = ahead > 0.0 ? 1.0 / (1.0 + to_end * to_end * 60.0) : 0.0;
	color += (show_center * 0.5 + show_back * 0.35) * glow * glow * (0.55 + 0.45 * beat_pulse);
	color += show_left * 0.035 * exp(-d.y * 3.0) * smoothstep(0.0, -0.9, d.x);
	color += show_right * 0.035 * exp(-d.y * 3.0) * smoothstep(0.0, 0.9, d.x);
	ALBEDO = dither(color, FRAGCOORD.xy);
}

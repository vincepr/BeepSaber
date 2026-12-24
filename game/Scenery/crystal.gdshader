shader_type spatial;
render_mode unshaded, shadows_disabled;

// UV2.x is the distance to the nearest edge of the facet, UV2.y the height
#include "scenery.gdshaderinc"

varying flat vec3 light;
varying flat float seed;

void vertex() {
	seed = hash1(float(INSTANCE_ID) + 2.0);
	light = INSTANCE_CUSTOM.x < 0.5 ? show_left : show_right;

}

void fragment() {
	vec3 n = normalize(NORMAL);
	float facing = clamp(dot(n, VIEW), 0.0, 1.0);
	vec3 r = reflect(-VIEW, n);
	vec3 tint = mix(vec3(0.03, 0.10, 0.20), vec3(0.12, 0.04, 0.20), seed);
	// deep inside the crystal glows, stronger towards its foot
	vec3 color = tint * (0.16 + 0.5 * smoothstep(0.1, 0.9, r.y));
	color += light * (0.05 + 0.30 * facing * facing * (1.1 - UV2.y)) * (0.7 + 0.8 * music.x);
	// inner cracks
	float crack = abs(sin(dot(n.xy + VIEW.xy * 1.8, vec2(9.0, 7.0)) + UV2.y * 9.0 + seed * 30.0));
	color += (tint * 0.6 + light * 0.20) * smoothstep(0.94, 1.0, crack);
	float pixel = fwidth(UV2.x);
	float line = 1.0 - smoothstep(0.02, 0.02 + pixel * 1.5, UV2.x);
	color += (tint * 1.4 + mix(light, vec3(max(max(light.r, light.g), light.b)), 0.4) * 0.75) * line;
	color += (tint + light * 0.25) * pow(1.0 - facing, 4.0);
	ALBEDO = mix(color, vec3(0.004, 0.005, 0.014), smoothstep(20.0, 95.0, length(VERTEX)));
}

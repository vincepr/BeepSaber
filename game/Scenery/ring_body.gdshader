shader_type spatial;
render_mode unshaded, shadows_disabled;

// UV.x runs from the inner to the outer edge of the frame, UV2.x is 1.0 on the inside
#include "scenery.gdshaderinc"

uniform vec3 body_color = vec3(0.012, 0.012, 0.02);
uniform vec3 fog_color = vec3(0.0);
uniform float fog_end = 52.0;
// the floor hides what is below it: 1.0 for the rings, -1.0 for their mirror image, 0.0 without a floor
uniform float above_floor = 1.0;

varying flat float instance_id;
varying float world_y;

void vertex() {
	instance_id = float(INSTANCE_ID);
	world_y = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}

void fragment() {
	float distance_to_eye = length(VERTEX);
	float pixel = fwidth(UV.x) + 0.001;
	if (world_y * above_floor < 0.0) {
		discard;
	}
	float line = 1.0 - smoothstep(0.05, 0.05 + pixel, abs(UV.x - 0.13));
	// every second ring is a bit darker, so the row does not look like one surface
	vec3 light = show_rings * (mod(instance_id, 2.0) < 0.5 ? 1.0 : 0.55) * (0.8 + 0.4 * beat_pulse);
	float white = max(max(light.r, light.g), light.b);
	vec3 color = body_color * (1.4 - UV.x) + show_center * 0.012 + light * 0.10 * (1.0 - UV.x);
	color += mix(light, vec3(white), 0.35) * line * (1.0 - UV2.x);
	color = mix(color, body_color + light * 0.26 * (1.2 - UV.x), UV2.x);
	ALBEDO = mix(color, fog_color, smoothstep(12.0, fog_end, distance_to_eye) * 0.88);
}

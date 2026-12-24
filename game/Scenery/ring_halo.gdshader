shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;

// UV.x runs across the halo, the light sits in its middle
#include "scenery.gdshaderinc"

uniform float above_floor = 1.0;

varying flat vec3 halo_color;
varying float world_y;

void vertex() {
	halo_color = show_rings * (mod(float(INSTANCE_ID), 2.0) < 0.5 ? 0.30 : 0.16) * (0.7 + 0.9 * beat_pulse);
	world_y = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
	// the far ones would fill the space where the blocks come from
	halo_color *= 1.0 - smoothstep(12.0, 50.0, -MODEL_MATRIX[3].z);
	if (max(max(halo_color.r, halo_color.g), halo_color.b) < 0.002) {
		VERTEX = vec3(0.0);
	}
}

void fragment() {
	if (world_y * above_floor < 0.0) {
		discard;
	}
	float d = 1.0 - abs(UV.x * 2.0 - 1.0);
	ALBEDO = halo_color * d * d * d;
}

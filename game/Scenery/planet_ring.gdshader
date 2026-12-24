shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, blend_add, depth_draw_never;

#include "scenery.gdshaderinc"

void fragment() {
	float r = length(UV * 2.0 - 1.0);
	float edge = smoothstep(0.60, 0.63, r) * (1.0 - smoothstep(0.96, 1.0, r));
	float grooves = 0.55 + 0.25 * sin(r * 95.0) + 0.2 * sin(r * 41.0 + 1.0);
	grooves *= 1.0 - 0.85 * smoothstep(0.015, 0.0, abs(r - 0.83));
	ALBEDO = (vec3(0.16, 0.13, 0.22) + show_rings * 0.10) * edge * grooves;
}

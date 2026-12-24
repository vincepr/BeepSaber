shader_type spatial;
render_mode unshaded, shadows_disabled;

// Whole blocks. No discard in here, so the GPU can skip hidden pixels early.
#include "neon_block.gdshaderinc"

void vertex() {
	block_pos = VERTEX;
	block_normal = NORMAL;
	saber_light = get_saber_light((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz);
}

void fragment() {
	float pixel = get_pixel_size();
	vec3 world_view = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz;
	vec3 world_normal = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	ALBEDO = block_color(pixel, normalize(world_view * mat3(MODEL_MATRIX)), world_normal, world_view);
}

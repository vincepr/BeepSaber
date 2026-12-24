shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled;

// Cut halves and the heads of chains, which miss their lower part.
#include "neon_block.gdshaderinc"

uniform bool cutted = false;
uniform float cut_dist_from_center = 0.0;
uniform float cut_vanish = 0.0;
uniform float cut_angle = 0.0;
uniform bool is_chain_head = false;

// distance to the cut, negative where the block is gone
varying float cut_distance;

void vertex() {
	block_pos = VERTEX;
	block_normal = NORMAL;
	saber_light = get_saber_light((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz);
	cut_distance = is_chain_head ? 0.1 + VERTEX.y : 1.0;
	if (cutted) {
		float line = cut_dist_from_center + VERTEX.x * cos(cut_angle) + VERTEX.y * sin(cut_angle);
		cut_distance = min(cut_distance, line - cut_vanish);
	}
}

void fragment() {
	float pixel = get_pixel_size();
	if (cut_distance < 0.0) {
		discard;
	}
	vec3 molten = mix(color.rgb, vec3(1.0), 0.6);
	if (FRONT_FACING) {
		vec3 world_view = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz;
		vec3 world_normal = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
		ALBEDO = block_color(pixel, normalize(world_view * mat3(MODEL_MATRIX)), world_normal, world_view);
		// white hot edge that cools down into the color of the block
		ALBEDO += molten * (1.0 - smoothstep(0.004, 0.012, cut_distance));
		ALBEDO += color.rgb * exp(-cut_distance * 22.0) * 1.2;
	} else {
		// the inside: hottest in the middle, darker towards the shell
		float depth = clamp(cut_distance * 4.0, 0.0, 1.0);
		ALBEDO = mix(vec3(1.0), color.rgb * 1.25, smoothstep(0.0, 0.30, depth));
		ALBEDO *= 1.0 - 0.45 * smoothstep(0.35, 1.0, depth);
	}
}

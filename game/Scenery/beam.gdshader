shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, world_vertex_coords;

// A light beam that always turns its flat side to the eye. The instance starts at
// its origin and runs along its y axis, the length of the x axis is its radius.
// INSTANCE_CUSTOM: light of the show, brightness, fade at the start, fade at the end
#include "scenery.gdshaderinc"

varying flat vec3 beam_color;
varying flat vec2 fades;

void vertex() {
	vec3 axis = MODEL_MATRIX[1].xyz;
	vec3 center = MODEL_MATRIX[3].xyz + axis * UV.y;
	vec3 to_eye = CAMERA_POSITION_WORLD - center;
	// far beams keep a minimum size, otherwise they would flicker
	float radius = length(MODEL_MATRIX[0].xyz);
	float smallest = length(to_eye) * 0.006;
	beam_color = get_show_light(int(INSTANCE_CUSTOM.x + 0.5)) * INSTANCE_CUSTOM.y * min(radius / smallest, 1.0);
	fades = INSTANCE_CUSTOM.zw;
	VERTEX = center + normalize(cross(axis, to_eye)) * (UV.x * 2.0 - 1.0) * max(radius, smallest);
	// beams that are off cost no pixels
	if (max(max(beam_color.r, beam_color.g), beam_color.b) < 0.002) {
		VERTEX = vec3(0.0);
	}
}

void fragment() {
	float d = abs(UV.x * 2.0 - 1.0);
	float halo = (1.0 - d) * (1.0 - d);
	float core = 1.0 - smoothstep(0.05, 0.16, d);
	float ends = smoothstep(0.0, fades.x + 0.0001, UV.y) * smoothstep(0.0, fades.y + 0.0001, 1.0 - UV.y);
	float white = max(max(beam_color.r, beam_color.g), beam_color.b);
	ALBEDO = (beam_color * halo * halo * 0.55 + mix(beam_color, vec3(white), 0.45) * core * 0.9) * ends;
}

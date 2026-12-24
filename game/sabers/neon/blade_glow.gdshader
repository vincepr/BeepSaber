shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, world_vertex_coords;

// The light around the blade: a flat strip that always faces the eye.
// UV.x runs across, UV.y from the handle to the tip.
uniform vec4 color : source_color = vec4(1.0, 0.0, 0.0, 1.0);
uniform float blade_length = 1.2;
uniform float blade_start = 0.05;
uniform float radius = 0.085;
// rises for a moment when something gets cut
uniform float flash = 0.0;
// 1.0 draws the mirror image in the floor of the sceneries
uniform float mirrored = 0.0;
uniform float strength = 1.0;
// how far the middle of the blade is bent towards -z, see SaberShapes.bow()
uniform float bow = 0.0;
global uniform float floor_mirror;

varying vec2 pos;

void vertex() {
	vec3 axis = normalize(MODEL_MATRIX[1].xyz);
	float reach = radius * (1.0 + flash * 0.7);
	pos = vec2((UV.x * 2.0 - 1.0) * reach, mix(-reach, blade_length + reach, UV.y));
	vec3 center = MODEL_MATRIX[3].xyz + axis * (blade_start + pos.y);
	center -= normalize(MODEL_MATRIX[2].xyz) * bow * sin(PI * clamp(pos.y / max(blade_length, 0.01), 0.0, 1.0));
	if (mirrored > 0.5) {
		center.y = -center.y;
		axis.y = -axis.y;
	}
	VERTEX = center + normalize(cross(axis, CAMERA_POSITION_WORLD - center)) * pos.x;
	if (blade_length < 0.02 || mirrored > floor_mirror + 0.5) {
		VERTEX = vec3(0.0);
	}
}

void fragment() {
	float reach = radius * (1.0 + flash * 0.7);
	float d = length(vec2(pos.x, pos.y - clamp(pos.y, 0.0, blade_length))) / reach;
	float glow = max(1.0 - d, 0.0);
	// energy that runs up the blade
	float energy = 0.85 + 0.15 * sin(pos.y * 38.0 - TIME * 22.0) * sin(pos.y * 13.0 - TIME * 9.0);
	ALBEDO = color.rgb * (glow * glow * 0.75 + glow * glow * glow * glow * 0.8) * energy * (strength + flash * 1.5);
	if (mirrored > 0.5) {
		ALBEDO *= 1.6;
	}
}

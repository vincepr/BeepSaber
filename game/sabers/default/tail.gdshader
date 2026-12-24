shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, world_vertex_coords, shadows_disabled;

// The mesh is a fixed strip: VERTEX.x is the sample number, VERTEX.y is 0 at the
// handle and 1 at the tip. The positions of the last frames come from tail.gd.
const int SAMPLES = 32;
uniform vec3 base_positions[SAMPLES];
uniform vec3 tip_positions[SAMPLES];
uniform float sample_times[SAMPLES];
uniform float now;
uniform float max_age = 0.15;

uniform vec4 color : source_color = vec4(1.0);
uniform float energy = 4.0;
uniform sampler2D gradient : source_color, repeat_disable;

void vertex() {
	int i = int(VERTEX.x + 0.5);
	float age = (now - sample_times[i]) / max_age;
	UV = vec2(clamp(age, 0.02, 0.98), mix(0.98, 0.02, VERTEX.y));
	// samples that are too old collapse into a line and cost no pixels
	VERTEX = mix(base_positions[i], tip_positions[i], age > 1.0 ? 0.0 : VERTEX.y);
}

void fragment() {
	ALBEDO = color.rgb * texture(gradient, UV).rgb * energy;
}

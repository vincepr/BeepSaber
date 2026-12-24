shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, world_vertex_coords, shadows_disabled;

// The mesh is a fixed strip: VERTEX.x is the sample number, VERTEX.y is 0 at the
// handle and 1 at the tip. The positions of the last frames come from tail.gd.
const int SAMPLES = 32;
uniform vec3 base_positions[SAMPLES];
uniform vec3 tip_positions[SAMPLES];
uniform float sample_times[SAMPLES];
// way of the tip up to each sample in meters
uniform float sample_travel[SAMPLES];
uniform float now;
uniform float max_age = 0.15;

uniform vec4 color : source_color = vec4(1.0);
uniform float energy = 4.0;
uniform sampler2D gradient : source_color, repeat_disable;
// see Settings.TRAIL_STYLES: 0 classic, 1 ribbon, 2 streaks, 3 sparks
uniform int style = 0;

// x is the age, y runs from the handle to the tip, z is the way in meters
varying vec3 trail;

void vertex() {
	int i = int(VERTEX.x + 0.5);
	float age = (now - sample_times[i]) / max_age;
	trail = vec3(age, VERTEX.y, sample_travel[i]);
	UV = vec2(clamp(age, 0.02, 0.98), mix(0.98, 0.02, VERTEX.y));
	// samples that are too old collapse into a line and cost no pixels
	VERTEX = mix(base_positions[i], tip_positions[i], age > 1.0 ? 0.0 : VERTEX.y);
}

float random(vec2 cell) {
	return fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
}

// a sheet of light with a bright line that the tip draws
vec3 ribbon(float fade) {
	float along = clamp(trail.y, 0.0, 1.0);
	vec3 light = color.rgb * fade * fade * along * along * 0.75;
	light += mix(color.rgb, vec3(1.0), 0.6 * fade) * fade * fade * smoothstep(0.978, 0.990, along) * 1.2;
	light += color.rgb * fade * exp(-(1.0 - along) * 11.0) * 0.7;
	return light;
}

// thin lines of different length, like the light trails of cars
vec3 streaks(float fade) {
	float lane_pos = trail.y * 17.0;
	float lane = floor(lane_pos);
	float number = random(vec2(lane, 3.0));
	float reach = mix(0.35, 1.0, number);
	float left = max(1.0 - trail.x / reach, 0.0);
	float across = abs(fract(lane_pos) - 0.5) * 2.0;
	float width = mix(0.25, 0.85, random(vec2(lane, 8.0))) * (0.25 + 0.75 * left);
	float core = 1.0 - smoothstep(width * 0.4, width, across);
	float visible_lane = smoothstep(0.10, 0.45, trail.y) * (0.35 + 0.65 * number);
	vec3 light = mix(color.rgb, vec3(1.0), 0.5 * left * number) * core * left * visible_lane * 1.5;
	return light + color.rgb * fade * fade * trail.y * 0.16;
}

// glowing dust that stays where the blade has been
vec3 sparks(float fade) {
	vec3 light = color.rgb * fade * fade * trail.y * trail.y * 0.22;
	for (int layer = 0; layer < 2; layer++) {
		float size = layer == 0 ? 0.075 : 0.045;
		vec2 p = vec2(trail.z, trail.y * 1.2) / size + float(layer) * 7.3;
		vec2 cell = floor(p);
		float number = random(cell);
		vec2 offset = vec2(random(cell + 11.0), random(cell + 23.0)) * 0.5 - 0.25;
		float d = length(fract(p) - 0.5 - offset);
		float life = max(1.0 - trail.x / mix(0.45, 1.0, random(cell + 5.0)), 0.0);
		float spark = max(1.0 - d / 0.24, 0.0);
		float on = step(0.45, number) * smoothstep(0.15, 0.5, trail.y);
		light += mix(color.rgb, vec3(1.0), spark * 0.8) * spark * spark * life * on * 2.4;
	}
	return light + color.rgb * fade * smoothstep(0.96, 0.99, trail.y) * 0.5;
}

void fragment() {
	float fade = clamp(1.0 - trail.x, 0.0, 1.0);
	if (style == 1) {
		ALBEDO = ribbon(fade);
	} else if (style == 2) {
		ALBEDO = streaks(fade);
	} else if (style == 3) {
		ALBEDO = sparks(fade);
	} else {
		ALBEDO = color.rgb * texture(gradient, UV).rgb * energy;
	}
}

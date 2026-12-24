shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, world_vertex_coords;

// Polished ground. What lies mirrored below it shines through, stronger the
// flatter one looks at it. The lines and lights on it are computed here.
#include "scenery.gdshaderinc"

global uniform vec3 left_saber;
global uniform vec3 right_saber;
global uniform vec3 saber_color_left;
global uniform vec3 saber_color_right;

uniform vec3 base_color = vec3(0.004, 0.004, 0.010);
// how much of the mirror image is hidden when looking straight down
uniform float cover = 0.93;
uniform float cover_flat = 0.60;
// lines of the ground beside the track, 0.0 is none
uniform float grid_size = 0.0;
uniform vec3 grid_color = vec3(0.0);
uniform float track_half_width = 3.0;
// 1.0 when there is nothing beside the track
uniform float only_track = 0.0;
uniform float fade_end = 80.0;
uniform vec3 fog_color = vec3(0.0);

varying vec3 world_pos;

void vertex() {
	world_pos = VERTEX;
}

float grid_line(float position, float half_width) {
	float pixel = fwidth(position);
	float d = abs(fract(position - 0.5) - 0.5);
	// lines that get thinner than a pixel fade instead of flickering
	return (1.0 - smoothstep(half_width, half_width + pixel * 1.5, d)) * clamp(half_width * 2.5 / max(pixel, 0.00001), 0.0, 1.0);
}

void fragment() {
	vec3 to_eye = CAMERA_POSITION_WORLD - world_pos;
	float far = length(to_eye);
	float facing = clamp(to_eye.y / far, 0.0, 1.0);
	float alpha = mix(cover_flat, cover, sqrt(facing));
	float side = abs(world_pos.x);
	vec3 light = vec3(0.0);

	// the four lanes and slow marks that come closer
	float on_track = 1.0 - step(track_half_width, side);
	if (side < track_half_width) {
		// a calm background for the blocks
		alpha = mix(alpha, 1.0, 0.35);
		float lanes = grid_line(world_pos.x / 0.6 + 0.0001, 0.012) * step(side, 1.3);
		float marks = grid_line((world_pos.z - track_travel) / 4.0, 0.006) * step(side, 1.2);
		light += (vec3(0.010) + show_center * 0.10) * max(lanes, marks);
		// a wave of light runs along the track on every beat
		light += show_center * beat_pulse * 0.05 * smoothstep(track_half_width, 0.0, side);
	} else if (grid_size > 0.0) {
		float lines = max(grid_line(world_pos.x / grid_size, 0.018), grid_line((world_pos.z - track_travel) / grid_size, 0.018));
		light += (grid_color + show_center * 0.30) * lines * (0.7 + 0.6 * beat_pulse);
		light += (grid_color + show_center * 0.2) * 0.05;
	}

	// light that the edges of the track, the lasers and the sabers throw on the ground
	light += show_center * 0.16 * exp(-abs(side - track_half_width) * 2.6);
	vec3 lasers = world_pos.x < 0.0 ? show_left : show_right;
	light += lasers * 0.05 * exp(-abs(side - 10.0) * 0.35) * (1.0 - only_track);
	vec3 to_left = world_pos - left_saber, to_right = world_pos - right_saber;
	light += saber_color_left * 0.10 / (0.12 + dot(to_left, to_left) * 2.0) * on_track;
	light += saber_color_right * 0.10 / (0.12 + dot(to_right, to_right) * 2.0) * on_track;

	float fog = smoothstep(fade_end * 0.3, fade_end, far);
	vec3 color = mix(base_color * alpha + light, fog_color, fog * (1.0 - only_track));
	alpha = mix(alpha, 1.0, fog * (1.0 - only_track));
	if (only_track > 0.5) {
		float fade = 1.0 - fog;
		color *= fade;
		alpha *= fade;
	}
	// light only adds to the image, so it must not be weakened by the alpha
	ALBEDO = color / max(alpha, 0.001);
	ALPHA = alpha;
}

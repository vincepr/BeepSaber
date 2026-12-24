// Shared look of the neon blocks. Everything is computed from the position on
// the block, so it needs no textures, no lights and no post effects.

uniform vec4 color : source_color = vec4(1.0, 0.0, 0.0, 1.0);
// 0 arrow, 1 dot, 2 chain link
uniform int symbol = 0;

global uniform vec3 left_saber;
global uniform vec3 right_saber;

const vec3 HALF_NOTE = vec3(0.25);
const vec3 HALF_LINK = vec3(0.25, 0.05, 0.25);
const float SYMBOL_DEPTH = 0.035;

varying vec3 block_pos;
varying vec3 block_normal;
varying float saber_light;

float sd_triangle(vec2 p, vec2 a, vec2 b, vec2 c) {
	vec2 e0 = b - a, e1 = c - b, e2 = a - c;
	vec2 v0 = p - a, v1 = p - b, v2 = p - c;
	vec2 q0 = v0 - e0 * clamp(dot(v0, e0) / dot(e0, e0), 0.0, 1.0);
	vec2 q1 = v1 - e1 * clamp(dot(v1, e1) / dot(e1, e1), 0.0, 1.0);
	vec2 q2 = v2 - e2 * clamp(dot(v2, e2) / dot(e2, e2), 0.0, 1.0);
	float s = sign(e0.x * e2.y - e0.y * e2.x);
	vec2 d = min(min(
		vec2(dot(q0, q0), s * (v0.x * e0.y - v0.y * e0.x)),
		vec2(dot(q1, q1), s * (v1.x * e1.y - v1.y * e1.x))),
		vec2(dot(q2, q2), s * (v2.x * e2.y - v2.y * e2.x)));
	return -sqrt(d.x) * sign(d.y);
}

// signed distance to the outline of the symbol, negative inside
float symbol_distance(vec2 p) {
	if (symbol == 0) {
		return sd_triangle(p, vec2(-0.135, 0.165), vec2(0.135, 0.165), vec2(0.0, 0.055)) - 0.014;
	}
	return length(p) - (symbol == 1 ? 0.085 : 0.022);
}

// blocks light up when a saber comes close
float get_saber_light(vec3 world_pos) {
	float d = min(distance(world_pos, left_saber), distance(world_pos, right_saber));
	return 1.0 / (1.0 + 6.0 * d * d);
}

// The size of a pixel on the block, for smooth outlines. Has to be read before
// any branch or discard, otherwise single pixels at the edges get garbage.
float get_pixel_size() {
	vec2 size = fwidth(block_pos.xy);
	return max(size.x, size.y) + 0.0005;
}

// view_dir is the direction to the eye, in the space of the block
vec3 block_color(float pixel, vec3 view_dir, vec3 world_normal, vec3 world_view) {
	vec3 n = normalize(block_normal);
	vec3 half_size = symbol == 2 ? HALF_LINK : HALF_NOTE;
	vec3 base = color.rgb;

	// body: deep color at the bottom, saturated at the top
	float height = block_pos.y / half_size.y * 0.5 + 0.5;
	vec3 body = base * mix(0.20, 0.62, height);
	body *= 0.75 + 0.25 * abs(world_normal.z);

	// two bright strips and a soft light from above that mirror in the surface
	vec3 r = reflect(-world_view, world_normal);
	float fresnel = pow(1.0 - clamp(dot(world_view, world_normal), 0.0, 1.0), 4.0);
	float strips = (1.0 - smoothstep(0.0, 0.10, abs(abs(r.x) - 0.55))) * smoothstep(-0.3, 0.5, r.y);
	float sky = smoothstep(0.25, 0.95, r.y);
	vec3 shine = mix(base, vec3(1.0), 0.55) * (strips * 0.5 + sky * 0.35);
	body += shine * (0.35 + fresnel);
	body += base * fresnel * 0.9;

	// the bevels catch the light and draw the outline of the block
	float bevel = 1.0 - max(max(abs(n.x), abs(n.y)), abs(n.z));
	body += mix(base, vec3(1.0), 0.35) * smoothstep(0.02, 0.28, bevel) * 0.55;
	body += base * saber_light * 0.9;

	// front: the symbol is a recess with a glowing floor
	if (n.z > 0.9) {
		float opening = symbol_distance(block_pos.xy);
		// light that spills from the recess onto the front
		body += mix(base, vec3(1.0), 0.3) * exp(-max(opening, 0.0) * 26.0) * 0.55;
		// thin bright rim around the opening
		body += vec3(0.6) * (1.0 - smoothstep(0.007, 0.007 + pixel, abs(opening - 0.004)));

		vec2 floor_pos = block_pos.xy - view_dir.xy / max(view_dir.z, 0.25) * SYMBOL_DEPTH;
		float floor_dist = symbol_distance(floor_pos);
		vec3 wall = mix(base, vec3(1.0), 0.25) * 0.55;
		vec3 glow = mix(vec3(1.0), mix(base, vec3(1.0), 0.75), smoothstep(-0.02, 0.0, floor_dist));
		vec3 inside = mix(glow, wall, smoothstep(0.0, pixel, floor_dist));
		body = mix(inside, body, smoothstep(-pixel, 0.0, opening));
	}
	return body;
}

shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

// A block of red glass with glowing edges. All walls share this material: the
// corners of the box tell the shader how large each one is.
global uniform vec3 left_saber;
global uniform vec3 right_saber;
global uniform float beat_pulse;

uniform vec3 color = vec3(1.0, 0.035, 0.05);

varying vec3 local_pos;
varying vec3 half_size;
varying vec3 world_pos;

void vertex() {
	local_pos = VERTEX;
	half_size = abs(VERTEX);
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// the face lies in the plane of the smallest distance, the edge is next
	vec3 to_side = half_size - abs(local_pos);
	float smallest = min(to_side.x, min(to_side.y, to_side.z));
	float largest = max(to_side.x, max(to_side.y, to_side.z));
	float edge = to_side.x + to_side.y + to_side.z - smallest - largest;
	float pixel = length(vec2(dFdx(edge), dFdy(edge))) + 0.0005;
	float line = 1.0 - smoothstep(0.018, 0.018 + pixel * 1.5, edge);
	float glow = exp(-edge * 9.0);

	// thin slanted lines wander through the glass
	float stripe = (local_pos.x + local_pos.y + local_pos.z) * 2.2 - TIME * 0.35;
	float stripe_pixel = fwidth(stripe);
	float stripes = (1.0 - smoothstep(0.03, 0.03 + stripe_pixel * 1.5, abs(fract(stripe) - 0.5))) * clamp(0.12 / max(stripe_pixel, 0.0001), 0.0, 1.0);

	// hot where a saber touches it
	float heat = min(distance(world_pos, left_saber), distance(world_pos, right_saber));
	heat = exp(-heat * 7.0);

	float inside = FRONT_FACING ? 1.0 : 0.45;
	vec3 light = color * (0.10 + glow * (0.75 + 0.4 * beat_pulse) + stripes * 0.18) * inside;
	light += mix(color, vec3(1.0), 0.55) * line * 1.3 * inside;
	light += vec3(1.0, 0.65, 0.35) * heat * 1.4;
	float fade = smoothstep(0.15, 0.7, length(VERTEX));
	ALPHA = clamp(0.24 + glow * 0.30 + line, 0.0, 1.0) * inside * fade;
	ALBEDO = light / max(ALPHA, 0.05) * fade;
}

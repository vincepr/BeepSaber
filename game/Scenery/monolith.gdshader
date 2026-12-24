shader_type spatial;
render_mode unshaded, shadows_disabled;

// Standing stones with glowing signs. UV covers the front of a stone.
#include "scenery.gdshaderinc"

varying flat vec3 light;
varying flat float seed;
varying vec3 local;

void vertex() {
	seed = floor(hash1(float(INSTANCE_ID) + 5.0) * 64.0);
	light = INSTANCE_CUSTOM.x < 0.5 ? show_left : show_right;
	local = VERTEX;
	// narrower towards the top
	VERTEX.xz *= 1.0 - 0.28 * (VERTEX.y);
}

void fragment() {
	vec3 n = normalize(NORMAL);
	float facing = clamp(dot(n, VIEW), 0.0, 1.0);
	vec3 color = mix(vec3(0.006, 0.010, 0.018), vec3(0.028, 0.045, 0.065), smoothstep(0.0, 1.0, local.y));
	color *= 0.6 + 0.7 * facing;
	color += vec3(0.05, 0.09, 0.13) * smoothstep(0.93, 1.0, local.y);

	// each sign is a cell of a 3 by 3 pattern, mirrored so that it looks drawn
	vec2 p = vec2(local.x * 2.0, local.y);
	if (abs(p.x) < 0.42 && p.y > 0.12 && p.y < 0.88) {
		float row = (p.y - 0.12) / 0.76 * 5.0;
		vec2 cell = vec2(abs(p.x) / 0.42 * 3.0, fract(row) * 5.0);
		vec2 id = floor(cell);
		float on = step(0.42, hash1(id.x + id.y * 7.0 + floor(row) * 31.0 + seed * 13.0)) * step(0.5, id.y);
		vec2 q = abs(fract(cell) - 0.5);
		float pixel = max(fwidth(cell.x), fwidth(cell.y));
		float dot_shape = 1.0 - smoothstep(0.44, 0.44 + pixel, max(q.x, q.y));
		// the signs light up from the bottom to the top with the music
		float lit = 0.25 + 1.1 * smoothstep(0.0, 0.25, 0.15 + music.w * 1.2 - floor(row) * 0.2);
		color += (vec3(0.02, 0.07, 0.09) + mix(light, vec3(max(max(light.r, light.g), light.b)), 0.06) * 0.75) * on * dot_shape * lit * step(0.35, abs(n.z) + abs(n.x));
	}
	color += light * 0.09 * exp(-local.y * 4.0);
	ALBEDO = mix(color, vec3(0.010, 0.026, 0.046), smoothstep(18.0, 85.0, length(VERTEX)));
}

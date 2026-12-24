shader_type spatial;
render_mode unshaded, shadows_disabled;

// Black polished stone with glowing edges and runes along the ridge.
// UV.x is the distance from the ridge, UV2.x the distance of the edge from it.
uniform vec4 color : source_color = vec4(1.0, 0.0, 0.0, 1.0);
uniform float flash = 0.0;

const float RUNE_SIZE = 0.052;

float line(vec2 p, vec2 a, vec2 b) {
	vec2 along = b - a;
	return length(p - a - along * clamp(dot(p - a, along) / dot(along, along), 0.0, 1.0));
}

// distance to a sign made of a stem and some twigs, in units of the rune size
float rune(vec2 p, float number) {
	vec4 pick = fract(sin(number * vec4(12.99, 78.23, 37.72, 93.98)) * 4375.85);
	p.x *= pick.x < 0.5 ? -1.0 : 1.0;
	p.y *= pick.y < 0.5 ? -1.0 : 1.0;
	int kind = int(mod(number, 5.0));
	if (kind == 0) {
		// two twigs to one side
		float d = line(p, vec2(-0.08, -0.34), vec2(-0.08, 0.34));
		d = min(d, line(p, vec2(-0.08, 0.34), vec2(0.13, 0.16)));
		return min(d, line(p, vec2(-0.08, 0.10), vec2(0.13, -0.08)));
	} else if (kind == 1) {
		// an arrow
		float d = line(p, vec2(0.0, -0.34), vec2(0.0, 0.34));
		return min(d, line(vec2(abs(p.x), p.y), vec2(0.0, 0.34), vec2(0.15, 0.12)));
	} else if (kind == 2) {
		// a diamond on a foot
		float d = line(vec2(abs(p.x), abs(p.y - 0.10)), vec2(0.0, 0.22), vec2(0.14, 0.0));
		return min(d, line(vec2(abs(p.x), p.y), vec2(0.0, -0.12), vec2(0.13, -0.34)));
	} else if (kind == 3) {
		// a flash
		float d = line(p, vec2(0.10, 0.34), vec2(-0.11, 0.06));
		d = min(d, line(p, vec2(-0.11, 0.06), vec2(0.11, -0.04)));
		return min(d, line(p, vec2(0.11, -0.04), vec2(-0.10, -0.34)));
	}
	// two stems with a cross between them
	float d = line(vec2(abs(p.x), p.y), vec2(0.12, -0.34), vec2(0.12, 0.34));
	return min(d, line(vec2(abs(p.x), abs(p.y)), vec2(0.0), vec2(0.12, 0.16)));
}

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, n), 0.0)).xyz;
	float fresnel = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 4.0);
	vec3 body = vec3(0.010, 0.010, 0.014) + color.rgb * 0.04;
	body += (vec3(0.10) + color.rgb * 0.16) * smoothstep(0.3, 0.95, r.y) * 0.45;
	body += vec3(0.10) * (1.0 - smoothstep(0.0, 0.08, abs(r.x * 0.8 + r.y * 0.6 - 0.45)));
	body += color.rgb * fresnel * 0.5;

	float to_edge = max(UV2.x - abs(UV.x), 0.0);
	float pixel = fwidth(UV.x) + fwidth(UV2.x) + 0.0001;
	vec3 hot = mix(color.rgb, vec3(1.0), 0.45);
	body += color.rgb * exp(-to_edge * 240.0) * (0.85 + flash);
	body += hot * (1.0 - smoothstep(0.0012, 0.0012 + pixel, to_edge)) * 1.2;

	// a wave of light wanders from rune to rune
	vec2 p = vec2(UV.x, UV.y - 0.09) / RUNE_SIZE;
	float number = floor(p.y);
	if (number >= 0.0 && number < 16.0) {
		float d = rune(vec2(p.x, fract(p.y) - 0.5), number);
		float soft = pixel / RUNE_SIZE;
		float wave = 0.45 + 0.55 * pow(0.5 + 0.5 * sin(number * 0.55 - TIME * 3.0), 3.0) + flash;
		// runes that are only a few pixels wide would flicker
		float near = 1.0 - smoothstep(0.12, 0.35, soft);
		body += hot * (1.0 - smoothstep(0.035, 0.035 + soft, d)) * wave * near;
		body += color.rgb * exp(-d * 9.0) * wave * 0.35 * smoothstep(0.5, 0.36, abs(fract(p.y) - 0.5));
	}
	ALBEDO = body + color.rgb * flash * 0.3;
}

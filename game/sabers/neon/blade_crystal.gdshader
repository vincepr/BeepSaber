shader_type spatial;
render_mode unshaded, shadows_disabled;

// A long gem that glows from the inside.
// UV.x runs across the face, UV2.x is its width there, UV2.y the number of the face.
uniform vec4 color : source_color = vec4(1.0, 0.0, 0.0, 1.0);
uniform float flash = 0.0;

float facets(vec2 p, float turn, vec3 look) {
	p = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * p;
	vec2 cell = floor(p);
	vec2 f = fract(p);
	float lean = fract(sin(dot(cell + step(f.x, f.y) * 0.37, vec2(12.9, 78.2))) * 437.5);
	return 0.5 + 0.5 * sin(lean * 6.28 + dot(look.xy, vec2(5.0, 4.0)));
}

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, n), 0.0)).xyz;
	float facing = clamp(dot(n, VIEW), 0.0, 1.0);
	float number = floor(UV2.y + 0.5);
	float own = fract(sin(number * 78.23) * 437.5);

	// two layers of cracks inside, they shift against the surface with the view
	vec2 p = vec2(UV.x + own, UV.y) + VIEW.xy * 0.02;
	float light = facets(p * vec2(60.0, 16.0), 0.5, VIEW) * 0.6 + facets(p * vec2(95.0, 34.0) + 5.0, 1.2, VIEW.yxz) * 0.4;
	vec3 body = color.rgb * mix(0.16, 1.05, light * light) * (0.6 + 0.6 * own);
	vec3 hot = mix(color.rgb, vec3(1.0), 0.7);
	body += hot * smoothstep(0.84, 1.0, light) * 0.8;
	// the light inside is strongest where the gem is thick
	float pulse = 0.85 + 0.15 * sin(UV.y * 9.0 - TIME * 5.0);
	body += mix(color.rgb, vec3(1.0), 0.15) * facing * facing * 0.42 * pulse;
	body += hot * smoothstep(0.6, 1.0, r.y) * 0.22;
	body += color.rgb * pow(1.0 - facing, 3.0) * 0.6;

	float to_edge = min(UV.x, UV2.x - UV.x);
	float pixel = fwidth(UV.x) + 0.0001;
	body += mix(color.rgb, vec3(1.0), 0.8) * (1.0 - smoothstep(0.0006, 0.0006 + pixel * 1.5, to_edge)) * 0.75;
	ALBEDO = body * (1.0 + flash * 0.8);
}

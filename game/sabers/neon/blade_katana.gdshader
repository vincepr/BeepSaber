shader_type spatial;
render_mode unshaded, shadows_disabled;

// Dark steel with a glowing cutting edge.
// UV.x is the distance from the cutting edge, UV2.x the distance of the ridge
// from it, UV2.y is 1.0 between the ridge and the back.
uniform vec4 color : source_color = vec4(1.0, 0.0, 0.0, 1.0);
uniform float flash = 0.0;

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, n), 0.0)).xyz;
	float facing = clamp(dot(n, VIEW), 0.0, 1.0);
	float back = step(0.5, UV2.y);
	vec3 steel = vec3(0.022, 0.024, 0.032);
	// bands of light and dark that slide along the steel when it turns
	float shine = smoothstep(-0.2, 1.0, sin(r.y * 5.0 + r.x * 2.0 + UV.y * 2.5));
	steel += vec3(0.11, 0.125, 0.17) * shine * mix(1.0, 0.45, back);
	steel += color.rgb * (0.05 + 0.18 * back + 0.40 * pow(1.0 - facing, 3.0));

	// the wavy line where the hardened edge begins, everything below it glows
	float wave = 0.0075 + 0.0014 * sin(UV.y * 95.0) + 0.0009 * sin(UV.y * 41.0 + 1.0) + 0.0006 * sin(UV.y * 230.0);
	float pixel = fwidth(UV.x) + 0.0001;
	float inside = (1.0 - smoothstep(wave, wave + 0.0012 + pixel, UV.x)) * (1.0 - back);
	float energy = 0.85 + 0.15 * sin(UV.y * 30.0 - TIME * 14.0);
	vec3 heat = mix(vec3(1.0) + color.rgb * 0.3, color.rgb * 1.15, smoothstep(0.0, 0.0055, UV.x));
	steel += color.rgb * exp(-UV.x * 110.0) * 0.5 * (1.0 - back);
	steel = mix(steel, heat * energy, inside * 0.95);
	// the ridge catches the light
	steel += mix(color.rgb, vec3(1.0), 0.6) * (1.0 - smoothstep(0.0004, 0.0004 + pixel, abs(UV.x - UV2.x))) * 0.4;
	// from above only the back is visible, it has to show whose sword this is
	steel += color.rgb * step(0.5, UV.x) * (0.55 + 0.35 * energy);
	ALBEDO = steel + color.rgb * flash * 0.6;
}

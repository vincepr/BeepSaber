shader_type spatial;
render_mode unshaded, shadows_disabled;

// UV.x is 1.0 on the parts that glow, UV.y runs along the handle
uniform vec4 color : source_color = vec4(1.0, 0.0, 0.0, 1.0);

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 r = reflect(-VIEW, n);
	float facing = clamp(dot(n, VIEW), 0.0, 1.0);
	// brushed metal
	vec3 metal = vec3(0.022, 0.024, 0.030) + vec3(0.32, 0.34, 0.40) * smoothstep(0.35, 0.95, r.y) * 0.6;
	metal += vec3(0.12) * (1.0 - smoothstep(0.0, 0.18, abs(r.x - 0.5)));
	metal += color.rgb * 0.35 * smoothstep(0.55, 1.0, UV.y);
	metal *= 0.5 + 0.5 * facing;
	ALBEDO = mix(metal, mix(color.rgb, vec3(1.0), 0.35 * facing) * 1.3, step(0.5, UV.x));
}

shader_type spatial;
render_mode unshaded, shadows_disabled;

// UV.x is 1.0 on the parts that glow, UV.y runs along the handle.
// UV2 is the angle around the handle and the height in meters.
uniform vec4 color : source_color = vec4(1.0, 0.0, 0.0, 1.0);
// 1.0 wraps the grip in ribbons, like the handle of a katana
uniform float wrapped = 0.0;

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 r = reflect(-VIEW, n);
	float facing = clamp(dot(n, VIEW), 0.0, 1.0);
	// brushed metal
	vec3 metal = vec3(0.022, 0.024, 0.030) + vec3(0.32, 0.34, 0.40) * smoothstep(0.35, 0.95, r.y) * 0.6;
	metal += vec3(0.12) * (1.0 - smoothstep(0.0, 0.18, abs(r.x - 0.5)));
	metal += color.rgb * 0.35 * smoothstep(0.55, 1.0, UV.y);
	metal *= 0.5 + 0.5 * facing;
	if (wrapped > 0.5 && UV2.y > -0.182 && UV2.y < 0.024) {
		// crossing ribbons leave rows of diamonds open, which glow faintly
		vec2 p = vec2(UV2.x * 4.0, UV2.y * 34.0);
		vec2 cross_pos = abs(fract(vec2(p.x + p.y, p.x - p.y)) - 0.5);
		float open = min(cross_pos.x, cross_pos.y);
		float soft = fwidth(p.y) + 0.02;
		vec3 ribbon = vec3(0.030, 0.030, 0.038) * (0.6 + 0.9 * facing) * (0.75 + 0.25 * sin(p.y * 60.0));
		vec3 below = color.rgb * (0.25 + 0.45 * smoothstep(0.30, 0.50, open));
		metal = mix(ribbon, below, smoothstep(0.25 - soft, 0.25 + soft, open));
	}
	ALBEDO = mix(metal, mix(color.rgb, vec3(1.0), 0.35 * facing) * 1.3, UV.x);
}

shader_type spatial;
render_mode unshaded, shadows_disabled;

// UV.x is 0.0 on the core and grows to 1.0 at the tips of the spikes
global uniform float beat_pulse;

uniform vec3 glow_color = vec3(1.0, 0.04, 0.03);

void fragment() {
	vec3 n = normalize(NORMAL);
	float facing = clamp(dot(n, VIEW), 0.0, 1.0);
	vec3 r = reflect(-VIEW, n);
	// dark metal with one light above
	vec3 color = vec3(0.012, 0.012, 0.016) + vec3(0.14, 0.15, 0.18) * smoothstep(0.2, 0.95, r.y);
	color += vec3(0.05, 0.05, 0.07) * pow(1.0 - facing, 3.0);
	// the cracks between the spikes glow like embers
	float ember = 1.0 - smoothstep(0.0, 0.34, UV.x);
	color += glow_color * ember * ember * (0.9 + 0.7 * beat_pulse);
	color += mix(glow_color, vec3(1.0, 0.7, 0.4), 0.5) * (1.0 - smoothstep(0.0, 0.10, UV.x)) * 0.8;
	color += glow_color * smoothstep(0.90, 1.0, UV.x) * 1.2;
	ALBEDO = color;
}

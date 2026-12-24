shader_type spatial;
render_mode unshaded, shadows_disabled;

#include "scenery.gdshaderinc"

uniform vec3 sun_direction = vec3(0.62, 0.35, 0.70);
varying vec3 local_normal;

void vertex() {
	local_normal = NORMAL;
}

void fragment() {
	vec3 n = normalize(local_normal);
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float wobble = sin(n.x * 6.0 + n.y * 9.0) * 0.03 + sin(n.z * 11.0 + n.y * 17.0) * 0.015;
	float y = n.y + wobble;
	float bands = 0.5 + 0.5 * sin(y * 26.0 + sin(y * 9.0) * 2.0);
	vec3 surface = mix(vec3(0.09, 0.035, 0.16), vec3(0.42, 0.17, 0.30), bands);
	surface = mix(surface, vec3(0.65, 0.42, 0.42), smoothstep(0.85, 1.0, sin(y * 11.0 + 1.0)));
	float day = smoothstep(-0.15, 0.75, dot(n, normalize(sun_direction)));
	vec3 color = surface * day * 0.75;
	float rim = pow(1.0 - facing, 3.0);
	color += (vec3(0.16, 0.22, 0.55) + show_back * 0.35) * rim * (0.25 + day);
	ALBEDO = color;
}

shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, world_vertex_coords;

// Small lights that float past the player, or snow when "fall_speed" is set
#include "scenery.gdshaderinc"

uniform vec3 area = vec3(40.0, 14.0, 60.0);
uniform vec3 color = vec3(0.35, 0.4, 0.5);
uniform float size = 0.02;
uniform float streak = 0.0;
uniform float fall_speed = 0.0;
uniform float show_amount = 0.5;

varying flat vec3 dust_color;

void vertex() {
	float id = float(INSTANCE_ID);
	vec3 start = vec3(hash1(id + 0.3), hash1(id + 17.7), hash1(id + 41.1));
	vec3 p = start * area;
	p.z = mod(p.z + track_travel * (0.6 + 0.8 * start.x), area.z) - area.z + 3.0;
	p.y = mod(p.y - TIME * fall_speed * (0.7 + 0.6 * start.z), area.y);
	p.x += sin(TIME * (0.2 + 0.3 * start.y) + id) * 0.4 - area.x * 0.5;
	// keep the space where the blocks fly free
	p.x += sign(p.x) * 2.0;

	vec3 to_eye = CAMERA_POSITION_WORLD - p;
	float far = length(to_eye);
	vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), to_eye));
	vec3 up = normalize(cross(to_eye, right));
	float radius = max(size * (0.6 + 0.8 * start.y), far * 0.0011);
	vec2 corner = UV * 2.0 - 1.0;
	VERTEX = p + (right * corner.x + up * corner.y) * radius;
	VERTEX.z += corner.y * streak;
	float fade = smoothstep(area.z, area.z * 0.7, far) * smoothstep(0.8, 2.5, far);
	vec3 light = p.x < 0.0 ? show_left : show_right;
	dust_color = (color + light * show_amount) * fade * (0.4 + 0.6 * start.x) * (1.0 + music.z);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float d = max(1.0 - dot(p, p), 0.0);
	ALBEDO = dust_color * d * d;
}

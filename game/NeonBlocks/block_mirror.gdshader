shader_type spatial;
render_mode unshaded, shadows_disabled, world_vertex_coords, cull_front;

// Second pass of the blocks: their mirror image in the floor of the sceneries.
// The floor hides most of it, so it is only a simple version of the block.
global uniform float floor_mirror;

uniform vec4 color : source_color = vec4(1.0);
uniform int style = 1;

varying float depth;
varying vec3 local_pos;

void vertex() {
	local_pos = (inverse(MODEL_MATRIX) * vec4(VERTEX, 1.0)).xyz;
	depth = VERTEX.y;
	VERTEX.y = -VERTEX.y;
	NORMAL.y = -NORMAL.y;
	if (floor_mirror < 0.5) {
		VERTEX = vec3(0.0);
	}
}

void fragment() {
	float front = step(0.24, local_pos.z) ;
	vec3 body = color.rgb * (style == 2 ? 0.10 : 0.5);
	// a bright spot where the symbol is
	body += mix(color.rgb, vec3(1.0), 0.6) * front * exp(-dot(local_pos.xy, local_pos.xy) * 45.0);
	vec3 a = abs(local_pos);
	float edge = max(min(max(a.x, a.y), max(max(min(a.x, a.y), a.z), 0.0)), 0.0);
	body += mix(color.rgb, vec3(1.0), 0.3) * smoothstep(0.21, 0.25, edge) * 0.5;
	// fades with the distance to the floor
	ALBEDO = body * exp(-max(depth, 0.0) * 0.75) * 1.3;
}

shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, world_vertex_coords;

// One instance is a whole effect: a flash, a shock wave, a streak along the cut
// and sparks. UV has the corner of a quad, UV2.x tells which part it belongs to.
// INSTANCE_CUSTOM: start time, random seed, size, kind (see Kind in CutEffects.gd)
uniform float now;

const float LIFETIME = 0.55;
const float FIRST_SPARK = 3.0;

varying flat float kind;
varying flat vec3 part_color;
varying float age;

float hash(float n) {
	return fract(sin(n * 91.3458) * 47453.5453);
}

void vertex() {
	float id = UV2.x;
	float t = now - INSTANCE_CUSTOM.x;
	float size = INSTANCE_CUSTOM.z;
	float boom = min(INSTANCE_CUSTOM.w, 1.0);
	bool is_clash = INSTANCE_CUSTOM.w > 1.5;
	vec3 center = MODEL_MATRIX[3].xyz;
	vec3 along = MODEL_MATRIX[0].xyz;
	vec3 across = MODEL_MATRIX[1].xyz;
	vec3 to_eye = normalize(CAMERA_POSITION_WORLD - center);
	vec2 corner = UV * 2.0 - 1.0;
	vec3 hot = mix(COLOR.rgb, vec3(1.0), 0.55);
	kind = id;
	part_color = vec3(0.0);

	vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), to_eye));
	vec3 up = cross(to_eye, right);
	if (id < 0.5) {
		// flash
		age = t / 0.16;
		VERTEX = center + (right * corner.x + up * corner.y) * size * mix(0.25, 0.62 + 0.4 * boom, sqrt(clamp(age, 0.0, 1.0)));
		part_color = hot * 1.1;
	} else if (id < 1.5) {
		// shock wave
		age = t / (0.30 + 0.12 * boom);
		float grown = 1.0 - pow(1.0 - clamp(age, 0.0, 1.0), 2.5);
		VERTEX = center + (right * corner.x + up * corner.y) * size * (0.15 + (0.55 + 0.6 * boom) * grown);
		part_color = mix(COLOR.rgb, vec3(1.0), 0.2);
		if (is_clash) {
			age = 2.0;
		}
	} else if (id < 2.5) {
		// streak along the cut
		age = t / 0.20;
		vec3 side = normalize(cross(along, to_eye));
		VERTEX = center + (along * corner.x * (0.45 + 0.75 * clamp(age, 0.0, 1.0)) + side * corner.y * 0.035 * (1.0 - clamp(age, 0.0, 1.0))) * size;
		part_color = mix(COLOR.rgb, vec3(1.0), 0.75) * 1.8 * (1.0 - boom);
	} else {
		// sparks fly to both sides and along the movement of the saber
		float n = id * 7.0 + INSTANCE_CUSTOM.y * 100.0;
		float life = LIFETIME * (0.45 + 0.55 * hash(n + 1.0));
		age = t / life;
		vec3 random = vec3(hash(n + 2.0), hash(n + 3.0), hash(n + 4.0)) * 2.0 - 1.0;
		vec3 direction = across * sign(random.x) * (0.4 + abs(random.y)) + along * (0.2 + 1.1 * hash(n + 5.0)) + random * 0.55;
		direction = normalize(mix(direction, random + 0.001, boom));
		float speed = mix(1.2, 4.2, hash(n + 6.0)) * size;
		// slowed down by the air, pulled down by gravity
		float way = (1.0 - exp(-t * 3.5)) / 3.5;
		vec3 p = center + direction * (0.10 * size + speed * way) - vec3(0.0, 1.6 * t * t, 0.0);
		vec3 velocity = direction * speed * exp(-t * 3.5) - vec3(0.0, 3.2 * t, 0.0);
		vec3 side = normalize(cross(velocity, CAMERA_POSITION_WORLD - p));
		float shrink = 1.0 - clamp(age, 0.0, 1.0);
		VERTEX = p + velocity * corner.y * 0.022 + side * corner.x * 0.0075 * shrink * (0.6 + size * 0.4);
		part_color = mix(COLOR.rgb * 1.6, hot * 2.0, shrink * shrink);
	}
	// parts that have not started or are over cost no pixels
	if (age < 0.0 || age > 1.0) {
		VERTEX = vec3(0.0);
	}
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float left = 1.0 - age;
	float shape;
	if (kind < 0.5) {
		float d = max(1.0 - length(p), 0.0);
		// a star with four rays
		float rays = max(1.0 - abs(p.x * p.y) * 60.0, 0.0) * d;
		shape = (d * d * d + rays * 0.5) * left * left;
	} else if (kind < 1.5) {
		float r = length(p);
		float width = 0.05 + 0.10 * left;
		float ring = max(1.0 - abs(r - 0.88) / width, 0.0);
		shape = (ring * ring + smoothstep(0.3, 0.88, r) * step(r, 0.88) * 0.12) * left * left * 0.9;
	} else if (kind < 2.5) {
		shape = (1.0 - abs(p.y)) * (1.0 - p.x * p.x) * left;
	} else {
		shape = (1.0 - abs(p.x)) * (1.0 - p.y * p.y);
	}
	ALBEDO = part_color * shape;
}

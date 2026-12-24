shader_type canvas_item;

// Drawn once into a texture when the scenery loads. x is the direction around
// the player, y the height.

float hash3(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float noise(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash3(i), hash3(i + vec3(1, 0, 0)), f.x), mix(hash3(i + vec3(0, 1, 0)), hash3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash3(i + vec3(0, 0, 1)), hash3(i + vec3(1, 0, 1)), f.x), mix(hash3(i + vec3(0, 1, 1)), hash3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

float fbm(vec3 p) {
	float sum = 0.0, weight = 0.5;
	for (int i = 0; i < 6; i++) {
		sum += noise(p) * weight;
		p = p * 2.03 + 11.3;
		weight *= 0.5;
	}
	return sum;
}

void fragment() {
	float around = (UV.x - 0.5) * TAU;
	float up = (0.5 - UV.y) * PI;
	vec3 d = vec3(sin(around) * cos(up), sin(up), cos(around) * cos(up));
	vec3 warp = vec3(fbm(d * 2.0 + 3.0), fbm(d * 2.0 + 9.0), fbm(d * 2.0 + 21.0)) - 0.5;
	float clouds = fbm(d * 2.4 + warp * 2.6);
	float veins = 1.0 - abs(fbm(d * 3.1 + warp * 3.5 + 40.0) * 2.0 - 1.0);
	// a band of clouds across the sky, like the milky way
	float band = exp(-pow(dot(d, normalize(vec3(0.42, 0.86, 0.28))) * 2.0 - 0.45, 2.0) * 3.2);
	float density = smoothstep(0.34, 0.75, clouds) * band;
	// red: soft clouds, green: bright veins, blue: tint
	COLOR = vec4(density, pow(veins, 7.0) * density, fbm(d * 1.6 + 70.0), 1.0);
}

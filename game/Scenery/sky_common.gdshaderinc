// The sky is a sphere around the player. "direction" is where the pixel lies.
// Directions below the horizon see the mirror image of the sky.
varying vec3 sphere_pos;

vec3 get_direction() {
	vec3 direction = normalize(sphere_pos);
	return vec3(direction.x, abs(direction.y), direction.z);
}

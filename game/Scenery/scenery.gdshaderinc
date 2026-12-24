// The light show of the map, set by SceneryDriver.gd. The colors are linear and
// go above 1.0 while a light flashes.
global uniform vec3 show_back;
global uniform vec3 show_rings;
global uniform vec3 show_left;
global uniform vec3 show_right;
global uniform vec3 show_center;
// 1.0 on every beat, then falls to 0.0
global uniform float beat_pulse;
// loudness from 0.0 to 1.0: bass, middle, treble, everything
global uniform vec4 music;
// how far the scenery has moved towards the player, in meters
global uniform float track_travel;

vec3 get_show_light(int index) {
	if (index == 0) { return show_back; }
	if (index == 1) { return show_rings; }
	if (index == 2) { return show_left; }
	if (index == 3) { return show_right; }
	return show_center;
}

float hash1(float n) {
	return fract(sin(n * 127.1) * 43758.5453);
}

float hash2(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// hides the color steps in dark gradients
vec3 dither(vec3 color, vec2 pixel) {
	return color + (fract(52.9829189 * fract(dot(pixel, vec2(0.06711056, 0.00583715)))) - 0.5) * 0.004;
}

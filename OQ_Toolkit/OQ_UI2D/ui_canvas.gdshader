shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

// The picture of a viewport has no mipmaps. Shrunk on the way to the screen, thin
// lines and text flicker as soon as the head moves. This averages everything that
// falls into one pixel instead.
uniform sampler2D canvas : source_color, filter_linear, repeat_disable;

const int MAX_TAPS = 5;

void fragment() {
	vec2 along_x = dFdx(UV);
	vec2 along_y = dFdy(UV);
	vec2 texels = vec2(textureSize(canvas, 0));
	// one linear sample covers about one and a half texels
	ivec2 taps = clamp(ivec2(ceil(vec2(length(along_x * texels), length(along_y * texels)) / 1.5)), ivec2(1), ivec2(MAX_TAPS));
	vec3 sum = vec3(0.0);
	for (int y = 0; y < taps.y; y++) {
		for (int x = 0; x < taps.x; x++) {
			vec2 offset = (vec2(float(x), float(y)) + 0.5) / vec2(taps) - 0.5;
			sum += textureLod(canvas, UV + along_x * offset.x + along_y * offset.y, 0.0).rgb;
		}
	}
	ALBEDO = sum / float(taps.x * taps.y);
}

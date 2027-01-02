// From a drawn scene to a painting, once for a size of window: flat touches with clear edges (Kuwahara's filter), then paper.
shader_type canvas_item;
render_mode unshaded, blend_disabled;
uniform float touch = 3.0; // pixels of a picture 1080 high

void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE * max(touch / 1080.0 / TEXTURE_PIXEL_SIZE.y / 3.0, 0.5);
	vec4 best = vec4(0.0);
	float least = 1e9;
	for (int k = 0; k < 4; k++) {
		vec2 way = vec2(k % 2 == 0 ? -1.0 : 1.0, k < 2 ? -1.0 : 1.0);
		vec4 sum = vec4(0.0);
		vec3 square = vec3(0.0);
		for (int i = 0; i < 4; i++) {
			for (int j = 0; j < 4; j++) {
				vec4 c = textureLod(TEXTURE, UV + way * vec2(float(i), float(j)) * px, 0.0);
				sum += c;
				square += c.rgb * c.rgb;
			}
		}
		sum /= 16.0;
		vec3 spread = abs(square / 16.0 - sum.rgb * sum.rgb);
		float s = spread.r + spread.g + spread.b;
		if (s < least) {
			least = s;
			best = sum;
		}
	}
	COLOR = best;
}

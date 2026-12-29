// The last step of the painted look: a glow on the brightest edges and a little more contrast near by. By art.
shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
#include "res://look/anime.gdshaderinc"
uniform sampler2D shot : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform sampler2D deep : hint_depth_texture, filter_nearest, repeat_disable;

// What the renderer's film curve and its adjustments will make of a colour: an_screen() the other way round.
vec3 seen(vec3 c) {
	vec3 l = an_square(c);
	float top = 0.942 / 1.54 - 0.01 / 0.3;
	l = ((l * (0.88 * l + 0.06) + 0.002) / (l * (0.88 * l + 0.6) + 0.06) - 0.01 / 0.3) / top;
	c = an_root(clamp(l, 0.0, 1.0));
	c = mix(vec3(0.5), c, 1.02);
	return clamp(mix(vec3((c.r + c.g + c.b) / 3.0), c, 1.05), 0.0, 1.0);
}

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec4 at = INV_PROJECTION_MATRIX * vec4(vec3(uv, texture(deep, uv).r) * 2.0 - 1.0, 1.0);
	float far = -at.z / at.w;
	vec3 c = seen(textureLod(shot, uv, 0.0).rgb);
	vec3 g = vec3(0.0);
	for (int i = 0; i < 16; i++) {
		float a = float(i) * 2.4;
		float d = sqrt((float(i) + 0.5) / 16.0);
		g += max(seen(textureLod(shot, uv + vec2(cos(a), sin(a)) * d * vec2(0.040, 0.071), 4.0).rgb) - 0.88, vec3(0.0));
	}
	c += g / 16.0 * vec3(0.85, 0.75, 0.60);
	float near = 1.0 - smoothstep(15.0, 260.0, far);
	c = mix(c, c * c * (3.0 - 2.0 * c), 0.02 + 0.14 * near);
	ALBEDO = an_screen(clamp(c, 0.0, 1.0), 1.0);
}

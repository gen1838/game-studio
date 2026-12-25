// The fire's light on the furnace's stones: three flat tones, laid over the stone. By props.
shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, shadows_disabled, fog_disabled;

#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"

// 1 burns, 0 out.
uniform float light = 1.0;
uniform float calm = 0.0;

void fragment() {
	// The outermost tone is the darkest and the first to go. Green tells them apart, here in linear light: 0.27, 0.35, 0.48.
	float green = COLOR.g;
	vec3 c = an_color(COLOR.rgb);
	float need = green < 0.313 ? 0.62 : (green < 0.415 ? 0.36 : 0.12);
	// Two breaths in 5 seconds, as the fire and the bellows.
	float breath = 0.10 * (0.5 - 0.5 * sin(kw_time * 2.5133 - 1.2)) * (1.0 - calm) * light;
	ALBEDO = an_screen(c, AN_WHITE);
	ALPHA = clamp(smoothstep(need - 0.12, need + 0.12, light) - breath, 0.0, 1.0);
}

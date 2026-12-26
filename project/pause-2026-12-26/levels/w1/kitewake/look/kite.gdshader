// The colours of any kite and its pilot: two flat tones, bent by kite_bend.gdshaderinc. One draw call for each picture.
// COLOR is a screen colour here, kite_mesh.gd has turned it already. Haze is the engine's fog.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled;
#include "res://look/anime.gdshaderinc"
#include "res://look/kite_bend.gdshaderinc"

uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic, hint_default_white;
uniform vec4 tint : source_color = vec4(1.0);

varying vec3 gap; // what the lit tone has more than the dark one
varying vec3 dark; // the dark tone, on the screen and as given to the renderer
varying vec3 given;
varying vec3 tear;

void vertex() {
	tear = bend(VERTEX, NORMAL, UV2, CUSTOM0, CUSTOM1, false);
}

void fragment() {
	vec4 cloth = texture(paint, UV);
	vec3 flat_col = cloth.rgb * COLOR.rgb * tint.rgb;
	float edge = torn(tear);
	if (edge < 0.0) {
		discard;
	}
	flat_col *= step(0.03, edge) * 0.75 + 0.25;
	vec3 shade = an_shade(flat_col);
	dark = flat_col * shade * day;
	gap = flat_col * (1.0 - shade);
	given = an_screen(dark, white);
	ALBEDO = vec3(0.0);
	EMISSION = given;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ALPHA = cloth.a;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	vec3 lit = dark + gap * an_sun(LIGHT_COLOR);
	// A sun without shadows is summed with EMISSION as light, before the screen's curve. See anime.gdshader.
	SPECULAR_LIGHT += (an_square(an_screen(lit, white)) - an_square(given)) * an_lit(dot(NORMAL, LIGHT), ATTENUATION);
}

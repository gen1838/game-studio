// Houses, props and everything else that stands on land, in two flat tones. Colour: vertex colour x tint x picture.
// Takes the same settings as sky/shaders/piece.gdshader, so one can stand in for the other. Ink: AnimeLook.dress().
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"
#include "res://look/anime_motion.gdshaderinc"

uniform sampler2D picture : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform vec4 tint : source_color = vec4(1.0);
uniform float glow = 0.0;
uniform bool summed = false; // true under a sun without shadows, as in the mirror: see kite.gdshader

varying vec3 wp;
varying vec3 wn;
varying vec3 gap; // what the lit tone has more than the dark one
varying vec3 dark; // the dark tone, on the screen and as given to the renderer
varying vec3 given;
varying float clear;
varying vec3 whole;

void vertex() {
	an_move(VERTEX, NORMAL, false);
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec3 flat_col = texture(picture, UV).rgb * tint.rgb * an_color(COLOR.rgb);
	vec3 shade = an_shade(flat_col);
	dark = flat_col * mix(shade * an_day(), vec3(1.0), glow);
	gap = flat_col * (1.0 - shade);
	given = an_screen(dark, AN_WHITE);
	ALBEDO = vec3(0.0);
	EMISSION = given;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	vec4 h = kw_land(wp, CAMERA_POSITION_WORLD);
	KW_LAND(h)
	whole = EMISSION;
	clear = (1.0 - glow) * (1.0 - h.a) * kw_under(wp, normalize(wn).y);
}

void light() {
	// The sun brings just what the dark tone lacks. SPECULAR_LIGHT, because it is not multiplied by anything.
	vec3 lit = dark + gap * an_sun(LIGHT_COLOR);
	// A sun WITH shadows, like the one over land, is drawn in a pass of its own and added on the screen, hence the
	// square of the difference. Under a sun without shadows this comes out too dark: use kite.gdshader's sum there.
	vec3 more = (an_screen(lit, AN_WHITE) - given) * clear;
	SPECULAR_LIGHT += (summed ? an_square(whole + more) - an_square(whole) : an_square(more)) * an_lit(dot(NORMAL, LIGHT), ATTENUATION);
}

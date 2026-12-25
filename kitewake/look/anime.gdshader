// Houses, props and everything else that stands on land, in two flat tones. Colour: vertex colour x tint x picture.
// Takes the same settings as sky/shaders/piece.gdshader, so one can stand in for the other. Ink: AnimeLook.dress().
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"

uniform sampler2D picture : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform vec4 tint : source_color = vec4(1.0);
uniform float glow = 0.0;

varying vec3 wp;
varying vec3 wn;
varying vec3 flat_col;
varying vec3 dark; // the dark tone, on the screen and as given to the renderer
varying vec3 given;
varying float clear;

void vertex() {
	an_move(VERTEX, NORMAL);
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	flat_col = texture(picture, UV).rgb * tint.rgb * an_color(COLOR.rgb);
	dark = flat_col * mix(AN_SHADE * an_day(), vec3(1.0), glow);
	given = an_screen(dark, AN_WHITE);
	ALBEDO = vec3(0.0);
	EMISSION = given;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	vec4 h = kw_land(wp, CAMERA_POSITION_WORLD);
	KW_LAND(h)
	clear = (1.0 - glow) * (1.0 - h.a) * kw_under(wp, normalize(wn).y);
}

void light() {
	// The sun brings just what the dark tone lacks. SPECULAR_LIGHT, because it is not multiplied by anything.
	vec3 lit = dark + flat_col * (1.0 - AN_SHADE) * an_sun(LIGHT_COLOR);
	// Unlike everything else, light goes through the screen's curve once more, hence the square.
	SPECULAR_LIGHT += an_square((an_screen(lit, AN_WHITE) - given) * clear) * an_lit(dot(NORMAL, LIGHT), ATTENUATION);
}

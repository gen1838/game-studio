// Washing, flags and hanging leaves: paint.gdshader for thin things, which the sun also lights from behind.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, fog_disabled;
#include "world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"

uniform float flutter = 1.0;

varying vec3 wp;
varying vec3 wn;
varying vec3 gap; // what the lit tone has more than the dark one
varying vec3 dark;
varying vec3 given;
varying float clear;

void vertex() {
	VERTEX += NORMAL * sin(kw_time * 5.0 + VERTEX.x * 0.9 + VERTEX.y * 0.7) * 0.06 * flutter;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec3 shade = an_shade(COLOR.rgb);
	dark = COLOR.rgb * shade * an_day();
	gap = COLOR.rgb * (1.0 - shade);
	given = an_screen(dark, AN_WHITE);
	ALBEDO = vec3(0.0);
	EMISSION = given;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	vec4 h = kw_land(wp, CAMERA_POSITION_WORLD);
	KW_LAND(h)
	clear = (1.0 - h.a) * kw_under(wp, normalize(wn).y);
}

void light() { // see look/anime.gdshader
	vec3 lit = dark + gap * an_sun(LIGHT_COLOR);
	SPECULAR_LIGHT += an_square((an_screen(lit, AN_WHITE) - given) * clear) * an_lit(abs(dot(NORMAL, LIGHT)), ATTENUATION);
}

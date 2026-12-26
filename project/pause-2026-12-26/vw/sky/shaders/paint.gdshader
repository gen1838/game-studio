// Plants, walls, paths, stairs and stand-ins from SkyKit, in the two flat tones that all models have (look/anime.gdshader).
// Colour: vertex colours as a painter mixes them. Alpha below 0.5 marks glass or flame,
// 0.75 a plant: as its ink fades with distance (SkyPieces.PLANT_INK), its own colour takes over the ink's darkness.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, fog_disabled;
#include "world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"
#include "res://look/anime_motion.gdshaderinc"

uniform bool summed = false; // see look/land.gdshader
uniform float glow = 0.0; // how brightly lit windows and lamps shine

const float INK_ENDS = 65.0; // SkyPieces.PLANT_INK
const vec3 INKED = vec3(0.70, 0.66, 0.74); // a plant with its ink, against the same without, seen as one patch

varying vec3 wp;
varying vec3 wn;
varying vec3 gap; // what the lit tone has more than the dark one
varying vec3 dark;
varying vec3 given;
varying float clear;
varying vec3 whole;

void vertex() {
	an_move(VERTEX, NORMAL, false);
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	float lamp = step(COLOR.a, 0.5) * clamp(glow, 0.0, 1.0);
	float plant = step(0.6, COLOR.a) * step(COLOR.a, 0.9);
	vec3 own = COLOR.rgb * mix(vec3(1.0), INKED, plant * smoothstep(INK_ENDS * 0.6, INK_ENDS, length(wp - CAMERA_POSITION_WORLD)));
	vec3 shade = an_shade(own);
	dark = own * mix(shade * an_day(), vec3(1.0), lamp);
	gap = own * (1.0 - shade);
	given = an_screen(dark, AN_WHITE);
	ALBEDO = vec3(0.0);
	EMISSION = given;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	vec4 h = kw_land(wp, CAMERA_POSITION_WORLD);
	KW_LAND(h)
	whole = EMISSION;
	clear = (1.0 - lamp) * (1.0 - h.a) * kw_under(wp, normalize(wn).y);
}

void light() { // see look/anime.gdshader
	vec3 lit = dark + gap * an_sun(LIGHT_COLOR);
	vec3 more = (an_screen(lit, AN_WHITE) - given) * clear;
	SPECULAR_LIGHT += (summed ? an_square(whole + more) - an_square(whole) : an_square(more)) * an_lit(dot(NORMAL, LIGHT), ATTENUATION);
}

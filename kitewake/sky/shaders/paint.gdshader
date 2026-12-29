// Vertex-coloured things from SkyKit in the painted look. COLOR as a painter
// mixes it, alpha below 0.5 glass or flame, 0.75 a plant, 0.7 bare metal. By art.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_motion.gdshaderinc"
#include "res://look/soft/soft.gdshaderinc"

uniform float glow = 0.0;
uniform bool summed = false;
uniform int kind = -2; // -1: in UV.x of the mesh. -2: guessed from the colour

varying vec3 wp;
varying vec3 wn;
varying vec3 given;
varying vec3 whole;
varying float clear;

void vertex() {
	an_move(VERTEX, NORMAL, false);
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	float lamp = step(COLOR.a, 0.5) * clamp(glow, 0.0, 1.0);
	bool plant = COLOR.a > 0.72 && COLOR.a < 0.9;
	int what = plant ? S_LEAF : kind == -1 ? int(UV.x + 0.5) : so_guess(COLOR.rgb);
	if (what == S_GLOW) lamp = 1.0;
	vec3 own = what == S_LEAF && COLOR.g > COLOR.r ? mix(COLOR.rgb, vec3(0.62, 0.72, 0.42), 0.40) : COLOR.rgb; // airier than the old green
	if (COLOR.a > 0.91 && COLOR.a < 0.98 && what == S_CLAY && own.r > own.g * 1.35) // tiles of an older roof: 0.96 older, 0.92 oldest
		own *= COLOR.a > 0.94 ? vec3(0.84, 0.86, 0.88) : vec3(0.62, 0.64, 0.68);
	own = so_courses(own, what, UV.y, wp.y); // stones and bricks; UV.y metres along the wall
	Soft m = so_made(own, what, wp, 2.5, so_faced(wn, CAMERA_POSITION_WORLD - wp), 1.0, VIEW_MATRIX);
	SOFT_PUT(m)
	given = an_screen(mix(so_tone(m.amb), COLOR.rgb, lamp), SO_WHITE);
	ALBEDO = vec3(0.0);
	EMISSION = given;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	vec4 h = kw_land(wp, CAMERA_POSITION_WORLD);
	KW_LAND(h)
	whole = EMISSION;
	clear = (1.0 - lamp) * (1.0 - h.a) * kw_under(wp, normalize(wn).y);
}

void light() {
	SPECULAR_LIGHT += so_light(SOFT_GET, LIGHT, VIEW, ATTENUATION, given, whole, clear, summed);
}

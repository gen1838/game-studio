// Washing, flags, quilts and hanging leaves in the painted look. By art.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/soft/soft.gdshaderinc"

uniform float flutter = 1.0;
uniform bool summed = false;

varying vec3 wp;
varying vec3 wn;
varying vec3 given;
varying vec3 whole;
varying float clear;

void vertex() {
	// COLOR.a: 0 tied to its rail, 1 free. UV.y: 0 washing and flags, 1 a heavy quilt, which swings wide and slowly.
	float light_ = sin(kw_time * 5.0 + VERTEX.x * 0.9 + VERTEX.y * 0.7) * 0.06;
	float heavy = sin(kw_time * 1.6 + VERTEX.x * 0.35 + VERTEX.z * 0.35) * 0.10;
	VERTEX += NORMAL * mix(light_, heavy, UV.y) * COLOR.a * flutter;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	Soft m = so_made(COLOR.rgb, S_SAIL, wp, 4.0, so_faced(wn, CAMERA_POSITION_WORLD - wp), 1.0, VIEW_MATRIX);
	SOFT_PUT(m)
	given = an_screen(so_tone(m.amb), SO_WHITE);
	ALBEDO = vec3(0.0);
	EMISSION = given;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	vec4 h = kw_land(wp, CAMERA_POSITION_WORLD);
	KW_LAND(h)
	whole = EMISSION;
	clear = (1.0 - h.a) * kw_under(wp, normalize(wn).y);
}

void light() {
	SPECULAR_LIGHT += so_light(SOFT_GET, LIGHT, VIEW, ATTENUATION, given, whole, clear, summed);
}

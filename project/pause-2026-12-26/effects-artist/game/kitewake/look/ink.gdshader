// The outline of things on land: the shape once more, a little larger and seen from inside. AnimeLook makes the mesh:
// NORMAL smoothed over every hard edge, COLOR.rgb what it surrounds, COLOR.a half of how far a corner must reach.
shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"
#include "res://look/anime_motion.gdshaderinc"

uniform float px = 2.0;
uniform float cap = 0.2;
uniform float until = 150.0;

varying vec3 wp;

void vertex() {
	an_move(VERTEX, NORMAL, false);
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec4 at = VIEW_MATRIX * vec4(wp, 1.0);
	vec3 out_ = normalize(mat3(VIEW_MATRIX) * MODEL_NORMAL_MATRIX * NORMAL);
	at.xyz += out_ * COLOR.a * 4.0 * an_wide(-at.z, PROJECTION_MATRIX[1][1], px, cap, until);
	POSITION = PROJECTION_MATRIX * at;
}

void fragment() {
	vec4 h = kw_land(wp, CAMERA_POSITION_WORLD);
	ALBEDO = mix(an_screen(an_ink(an_color(COLOR.rgb)) * an_day(), AN_WHITE), h.rgb, h.a);
}

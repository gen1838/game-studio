// Inner lines of things on land. AnimeLook makes the mesh: four corners for each edge, NORMAL along the edge,
// UV which corner, COLOR.rgb what it lies on, COLOR.a 1 for an open border and 0.5 for a crease.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, blend_mix, depth_draw_never;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"
#include "res://look/anime_motion.gdshaderinc"

uniform float px = 2.0;
uniform float cap = 0.12;
uniform float until = 150.0;

varying vec3 wp;
varying float strong;

void vertex() {
	an_move(VERTEX, NORMAL, true);
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 at = (VIEW_MATRIX * vec4(wp, 1.0)).xyz;
	vec3 way = normalize(mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX) * NORMAL);
	strong = an_line(at, way, UV, PROJECTION_MATRIX[1][1], px * COLOR.a, cap * COLOR.a, until);
	POSITION = PROJECTION_MATRIX * vec4(at, 1.0);
}

void fragment() {
	vec4 h = kw_land(wp, CAMERA_POSITION_WORLD);
	ALBEDO = mix(an_screen(an_ink(an_color(COLOR.rgb)) * an_day(), AN_WHITE), h.rgb, h.a);
	ALPHA = strong;
}

// The outline of an island: its own rock once more, a little larger and seen from inside. Needs no mesh of its own.
// Put it on a second MeshInstance3D with the near rock, without shadow, up to about `until` metres.
shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"

uniform vec4 rock_b : source_color = vec4(0.5, 0.4, 0.36, 1.0);
uniform float px = 2.5;
uniform float cap = 0.8;
uniform float until = 750.0;

varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec4 at = VIEW_MATRIX * vec4(wp, 1.0);
	at.xyz += normalize(MODELVIEW_NORMAL_MATRIX * NORMAL) * 2.0 * an_wide(-at.z, PROJECTION_MATRIX[1][1], px, cap, until);
	POSITION = PROJECTION_MATRIX * at;
}

void fragment() {
	vec4 h = kw_land(wp, CAMERA_POSITION_WORLD);
	float sink = 1.0 - smoothstep(-30.0, 34.0, wp.y - cloud_y);
	vec3 col = mix(an_screen(an_ink(rock_b.rgb) * an_day(), AN_WHITE), mix(an_keep(cloud_mid.rgb), h.rgb, h.a), sink);
	ALBEDO = mix(col, h.rgb, h.a);
}

// Inner lines of a kite and its pilot. See ink_line.gdshader.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix, depth_draw_never;
#include "res://look/anime.gdshaderinc"
#include "res://look/kite_bend.gdshaderinc"

uniform float px = 3.0;
uniform float cap = 0.03;
uniform float until = 60.0;

varying float strong;
varying vec3 tear;

void vertex() {
	tear = bend(VERTEX, NORMAL, UV2, CUSTOM0, CUSTOM1, true);
	vec3 at = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 way = normalize(mat3(MODELVIEW_MATRIX) * NORMAL);
	strong = an_line(at, way, UV, PROJECTION_MATRIX[1][1], px * COLOR.a, cap * COLOR.a, until);
	POSITION = PROJECTION_MATRIX * vec4(at, 1.0);
}

void fragment() {
	if (torn(tear) < 0.0) {
		discard;
	}
	ALBEDO = an_screen(an_ink(COLOR.rgb) * day, white);
	ALPHA = strong;
}

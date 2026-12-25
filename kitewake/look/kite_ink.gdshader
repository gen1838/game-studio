// The outline of a kite and its pilot: the same shape a little larger, seen from inside. See ink.gdshader.
shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
#include "res://look/anime.gdshaderinc"
#include "res://look/kite_bend.gdshaderinc"

uniform float px = 2.5;
uniform float cap = 0.08;
uniform float cap_wing = 0.08; // wings and frame; more on a rival, whose shape has to stand out far away
uniform float until = 300.0;

varying vec3 tear;

void vertex() {
	tear = bend(VERTEX, NORMAL, UV2, CUSTOM0, CUSTOM1, false);
	vec4 at = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	at.xyz += normalize(MODELVIEW_NORMAL_MATRIX * NORMAL) * COLOR.a * 4.0 * an_wide(-at.z, PROJECTION_MATRIX[1][1], px, UV2.x > 0.5 && UV2.x < 1.5 ? cap_wing : cap, until);
	POSITION = PROJECTION_MATRIX * at;
}

void fragment() {
	if (torn(tear) < 0.0) {
		discard;
	}
	ALBEDO = an_screen(an_ink(COLOR.rgb) * day, white);
}

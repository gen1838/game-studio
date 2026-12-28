// The thin, coloured outline of a pilot in the painted look. Wings have none, except a rival's, whose dark edge has to
// stand out before the sky. Stands in for look/kite_ink.gdshader. By art.
shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
#include "res://look/anime.gdshaderinc"
#include "res://look/kite_bend.gdshaderinc"

const bool LINES = true; // soft_look.gd writes false here to show people without lines

uniform float px = 2.5;
uniform float cap = 0.08;
uniform float cap_wing = 0.08; // more on a rival
uniform float until = 300.0;

varying vec3 tear;
varying float body;

void vertex() {
	tear = bend(VERTEX, NORMAL, UV2, CUSTOM0, CUSTOM1, false);
	bool rival = cap_wing > 0.081;
	bool wing = UV2.x > 0.5 && UV2.x < 1.5;
	body = UV2.x < 0.5 ? 1.0 : 0.0;
	if (!(wing && rival) && !(LINES && body > 0.5)) {
		POSITION = vec4(0.0, 0.0, -9.0, 1.0); // not drawn
	} else {
		vec4 at = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
		at.xyz += normalize(MODELVIEW_NORMAL_MATRIX * NORMAL) * COLOR.a * 4.0 * an_wide(-at.z, PROJECTION_MATRIX[1][1], px * (body > 0.5 ? 0.55 : 1.0), wing ? cap_wing : cap, until);
		POSITION = PROJECTION_MATRIX * at;
	}
}

void fragment() {
	if (torn(tear) < 0.0) {
		discard;
	}
	vec3 soft = COLOR.rgb * COLOR.rgb * vec3(0.72, 0.50, 0.58) + vec3(0.05, 0.02, 0.05);
	ALBEDO = an_screen((body > 0.5 ? soft : an_ink(COLOR.rgb)) * day, white);
}

// Inner lines of a pilot in the painted look, thin and in the colour of what they lie on, and the edge of a rival's
// cloth: solid dark. A pale core in it fell apart into dots from 100 metres on.
// Stands in for look/kite_line.gdshader. By art.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix, depth_draw_never;
#include "res://look/anime.gdshaderinc"
#include "res://look/kite_bend.gdshaderinc"

uniform float px = 2.5;
uniform float cap = 0.03;
uniform float until = 60.0;
uniform float cap_wing = 0.0; // the edge of a cloth on a rival
uniform float until_wing = 60.0;

varying float strong;
varying float pilot;
varying vec3 tear;

void vertex() {
	tear = bend(VERTEX, NORMAL, UV2, CUSTOM0, CUSTOM1, true);
	vec3 at = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 way = normalize(mat3(MODELVIEW_MATRIX) * NORMAL);
	bool wing = cap_wing > 0.0 && COLOR.a > 0.9 && UV2.x > 0.5 && UV2.x < 1.5;
	pilot = UV2.x < 0.5 ? 1.0 : 0.0;
	// Close by a fine line; from 40 metres on the edge is what makes him stand out before cloud and rock.
	float far = wing ? smoothstep(40.0, 90.0, -at.z) : 0.0;
	strong = an_line(at, way, UV, PROJECTION_MATRIX[1][1], px * COLOR.a * (wing ? 1.0 + 0.2 * far : 0.6), wing ? cap_wing * (1.0 + 1.3 * far) : cap * COLOR.a, wing ? until_wing : until);
	POSITION = PROJECTION_MATRIX * vec4(at, 1.0);
	if (!wing && pilot < 0.5) {
		POSITION = vec4(0.0, 0.0, -9.0, 1.0); // not drawn
	}
}

void fragment() {
	if (torn(tear) < 0.0) {
		discard;
	}
	vec3 dark = pilot > 0.5 ? COLOR.rgb * COLOR.rgb * vec3(0.72, 0.50, 0.58) + vec3(0.05, 0.02, 0.05) : an_ink(COLOR.rgb);
	ALBEDO = an_screen(dark * day, white);
	ALPHA = strong;
}

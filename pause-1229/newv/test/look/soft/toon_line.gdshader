// Inner lines of a pilot in the painted look, thin and in the colour of what they lie on, and the edge of a rival's
// cloth: dark with a pale core, so that one of the two stands out before rock as well as before sky.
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
const vec3 PALE = vec3(0.97, 0.97, 0.93);

varying float strong;
varying float across;
varying vec3 what; // 1 a pilot, 1 a rival's edge, how wide its pale core is
varying vec3 tear;

void vertex() {
	tear = bend(VERTEX, NORMAL, UV2, CUSTOM0, CUSTOM1, true);
	vec3 at = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 way = normalize(mat3(MODELVIEW_MATRIX) * NORMAL);
	bool wing = cap_wing > 0.0 && COLOR.a > 0.9 && UV2.x > 0.5 && UV2.x < 1.5;
	// Far away the dark part has to carry it, since most of what lies behind a rival is pale cloud.
	what = vec3(UV2.x < 0.5 ? 1.0 : 0.0, wing ? 1.0 : 0.0, mix(0.66, 0.40, smoothstep(90.0, 160.0, -at.z)));
	across = UV.x;
	// Near by the pale core would look like a second frame: it comes in from 40 metres on.
	what.y *= mix(0.001, 1.0, smoothstep(40.0, 90.0, -at.z));
	strong = an_line(at, way, UV, PROJECTION_MATRIX[1][1], px * COLOR.a * (wing ? 1.0 + 0.9 * what.y : 0.6), wing ? cap_wing * (1.0 + 3.6 * what.y) : cap * COLOR.a, wing ? until_wing : until);
	POSITION = PROJECTION_MATRIX * vec4(at, 1.0);
	if (!wing && what.x < 0.5) {
		POSITION = vec4(0.0, 0.0, -9.0, 1.0); // not drawn
	}
}

void fragment() {
	if (torn(tear) < 0.0) {
		discard;
	}
	float soft = max(fwidth(across), 0.001);
	float core = clamp((what.z * what.y - abs(across)) / soft + 0.5, 0.0, 1.0) * step(0.01, what.y);
	vec3 dark = what.x > 0.5 ? COLOR.rgb * COLOR.rgb * vec3(0.72, 0.50, 0.58) + vec3(0.05, 0.02, 0.05) : an_ink(COLOR.rgb);
	ALBEDO = an_screen(mix(dark * day, PALE * mix(vec3(1.0), day, 0.4), core), white);
	ALPHA = strong;
}

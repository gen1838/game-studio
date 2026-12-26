// Inner lines of a kite and its pilot. See ink_line.gdshader.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix, depth_draw_never;
#include "res://look/anime.gdshaderinc"
#include "res://look/kite_bend.gdshaderinc"

uniform float px = 2.5;
uniform float cap = 0.03;
uniform float until = 60.0;
// The border of a cloth, on a rival thicker and to be seen from farther away. 0: like the other lines.
uniform float cap_wing = 0.0;
uniform float until_wing = 60.0;

// At night a pale cool light grows inside the dark border of a rival's cloth, or nobody finds him. 0 by day. The dark
// stays on both sides of it: before a bright evening sky or cloud that is what shows.
uniform float night = 0.0;
const vec3 NIGHT_EDGE = vec3(0.74, 0.86, 0.96);

varying float strong;
varying float glow;
varying float across;
varying vec3 tear;

void vertex() {
	tear = bend(VERTEX, NORMAL, UV2, CUSTOM0, CUSTOM1, true);
	vec3 at = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 way = normalize(mat3(MODELVIEW_MATRIX) * NORMAL);
	bool wing = cap_wing > 0.0 && COLOR.a > 0.9 && UV2.x > 0.5 && UV2.x < 1.5;
	glow = wing ? night : 0.0;
	across = UV.x;
	strong = an_line(at, way, UV, PROJECTION_MATRIX[1][1], px * COLOR.a * (1.0 + 0.8 * glow), wing ? cap_wing * (1.0 + 3.6 * night) : cap * COLOR.a, wing ? until_wing : until);
	POSITION = PROJECTION_MATRIX * vec4(at, 1.0);
}

void fragment() {
	if (torn(tear) < 0.0) {
		discard;
	}
	float soft = max(fwidth(across), 0.001);
	float core = clamp((0.66 * glow - abs(across)) / soft + 0.5, 0.0, 1.0) * step(0.001, glow);
	ALBEDO = an_screen(mix(an_ink(COLOR.rgb) * day, NIGHT_EDGE, core), white);
	ALPHA = strong;
}

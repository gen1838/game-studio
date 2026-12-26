// The red warning. Not lit, not dimmed by haze, and it grows with distance so that it stays readable at 250 m.
// Near by it stops growing: never more than about a tenth of the picture high. It is gone when its owner is as near to
// the camera as the player's own kite, or it would stand in front of everything as he flies past.
shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, shadows_disabled;

#include "res://look/keep.gdshaderinc"

uniform float white = 0.0;             // tonemap_white of the scene, 0 without a film curve
uniform vec4 red : source_color = vec4(0.89, 0.05, 0.13, 1.0);
uniform vec4 pale : source_color = vec4(1.0, 0.99, 0.96, 1.0);
uniform vec4 ink : source_color = vec4(0.11, 0.14, 0.2, 1.0);
uniform float raised = 1.0;
uniform float clock = 0.0;

varying float v_wave;

void vertex() {
	// COLOR.r: how loose this corner is. The foot of the mast is the origin.
	float away = length(MODELVIEW_MATRIX[3].xyz);
	float grow = clamp(away / 75.0, 1.0, 2.7) * min(away / 32.0, 1.0) * smoothstep(9.0, 16.0, away);
	float loose = COLOR.r;
	float wave = sin(clock * 11.0 - VERTEX.y * 1.6 - VERTEX.z * 1.7 + VERTEX.x * 1.2);
	VERTEX.z += wave * 0.3 * loose;
	VERTEX.x += sin(clock * 8.0 - VERTEX.z * 1.4) * 0.22 * loose;
	v_wave = wave * loose;
	VERTEX *= vec3(mix(0.35, 1.0, raised), raised, mix(0.35, 1.0, raised)) * grow;
}

void fragment() {
	// UV: how far inside the edge this place is, in metres, across and along. UV2.x: width of the white edge.
	// White outside, a dark line, then red. Whatever is behind, rock or cloud, one of the two edges stands out.
	float inside = min(UV.x, UV.y);
	vec3 c = inside < UV2.x ? pale.rgb : (inside < UV2.x * 1.3 ? ink.rgb : red.rgb);
	c *= 1.0 + 0.12 * v_wave * step(UV2.x * 1.3, inside);
	ALBEDO = white > 0.0 ? an_keep(c) : c;
}

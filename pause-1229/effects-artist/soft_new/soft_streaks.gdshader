// The painted look's version of look/effects/streaks.gdshader: same places, sizes, timing and inputs, other paint.
// No ink: soft white strokes with a blue side, like the speed lines.
// Strokes that a kite leaves in the air during a slip, along the way it really went.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix, depth_draw_never;

#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"

uniform vec4 paint : source_color = vec4(1.0, 0.985, 0.94, 1.0);
uniform vec3 path[16];
uniform float used = 1.0;     // how many places of the path are filled
uniform float fade = 1.0;
uniform vec3 across = vec3(1.0, 0.0, 0.0);
uniform vec3 up = vec3(0.0, 1.0, 0.0);

// Air, drawn like the speed lines: a thin blue edge that breaks off on one side, and an end lost in the air.
const vec3 EDGE = vec3(0.32, 0.51, 0.73);

varying float v_long;
varying float v_side;
varying float v_near;
varying float v_own;

void vertex() {
	// VERTEX.x side of the stroke, VERTEX.z place along it. UV2 where on the kite the stroke starts.
	float t = clamp(UV.x, 0.0, 1.0) * max(used - 1.0, 0.001);
	int i = min(int(floor(t)), 14);
	vec3 at = mix(path[i], path[min(i + 1, 15)], t - float(i));
	vec3 way = path[min(i + 1, 15)] - path[max(i - 1, 0)] + vec3(0.0, 0.0, 1e-3);
	at += across * UV2.x + up * UV2.y;
	vec3 side = normalize(cross(way, at - CAMERA_POSITION_WORLD) + vec3(1e-4));
	float away = distance(at, CAMERA_POSITION_WORLD);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(at + side * VERTEX.x * max(0.13, away * 0.0078) * fade, 1.0)).xyz;
	v_long = UV.x;
	v_side = UV.y;
	v_own = UV2.x * 1.7 + UV2.y;
	v_near = smoothstep(3.0, 8.0, away);
}

void fragment() {
	float inside = (1.0 - abs(v_side)) / max(fwidth(v_side), 0.0001) * 1080.0 / VIEWPORT_SIZE.y;
	float edge = smoothstep(-0.05, 0.8, v_side);
	ALBEDO = an_screen(mix(paint.rgb, EDGE, edge), AN_WHITE);
	ALPHA = clamp(inside / 2.2, 0.0, 1.0) * v_near * smoothstep(0.0, 0.25, fade) * smoothstep(1.0, 0.45, v_long);
}

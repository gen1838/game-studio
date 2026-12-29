// The painted look's version of look/effects/bolt.gdshader: same places, sizes, timing and inputs, other paint.
// A thin line of its own deep colour instead of ink: dark red, or amber for yours.
// A bolt in the look's ink, drawn as one card from its head to the end of its tail: a drop with a light heart.
// Theirs is big, with a dark ring in it, and grows with distance: you must see it coming. Yours is a slim dart.
// Flying at you the tail is short and the round head is all you need.
// INSTANCE_CUSTOM: 1 theirs or 0 yours, how strong it still is.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;

#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"

uniform vec4 danger : source_color = vec4(0.89, 0.07, 0.13, 1.0);
uniform vec4 friendly : source_color = vec4(1.0, 0.74, 0.12, 1.0);
uniform vec4 heart : source_color = vec4(1.0, 0.985, 0.92, 1.0);
uniform vec4 ink : source_color = vec4(0.13, 0.11, 0.13, 1.0);

varying flat float theirs;
varying flat vec3 sizes;    // in pixels of a picture 1080 high: radius of the head, of the tail's end, their distance
varying vec2 spot;          // the same pixels, from the middle of the head, x along the tail

void vertex() {
	theirs = INSTANCE_CUSTOM.x;
	float strength = INSTANCE_CUSTOM.y;
	vec3 head = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0)).xyz;
	vec3 way = normalize((VIEW_MATRIX * vec4(MODEL_MATRIX[2].xyz, 0.0)).xyz);
	float far = max(-head.z, 0.3);
	float pixel = far * 2.0 / (1080.0 * abs(PROJECTION_MATRIX[1][1]));
	// Theirs swells on its last 100 m, more than distance alone would make it: a dot becomes a threat.
	float least = mix(5.0, 9.0 + 13.0 * smoothstep(100.0, 20.0, far), theirs);
	float radius = max(mix(0.20, 0.24, theirs), pixel * least) * strength;
	vec3 tail = head + way * max(mix(5.5, 8.0, theirs), pixel * mix(26.0, 30.0, theirs)) * strength;
	// Behind the eye nothing can be drawn, so the tail ends before it.
	tail = tail.z > -0.4 ? mix(head, tail, clamp((-0.4 - head.z) / max(tail.z - head.z, 0.001), 0.0, 1.0)) : tail;
	vec2 a = head.xy / far;
	vec2 b = tail.xy / max(-tail.z, 0.3);
	vec2 flat_way = b - a;
	float seen = length(flat_way);
	flat_way = seen > 0.0001 ? flat_way / seen : vec2(0.0, 1.0);
	vec2 aside = vec2(-flat_way.y, flat_way.x);
	float per_pixel = pixel / far;
	sizes = vec3(radius / pixel, 0.6, min(seen / per_pixel, 700.0));
	// Square corners at both ends, with room for the ink's soft edge.
	float rim = sizes.x + 2.0;
	spot = vec2(UV.x < 0.0 ? -rim : max(sizes.z + 2.0, rim), UV.y * rim);
	vec2 at = a + (flat_way * spot.x + aside * spot.y) * per_pixel;
	POSITION = PROJECTION_MATRIX * vec4(vec3(at, -1.0) * far, 1.0);
}

void fragment() {
	// A drop: two circles and the straight sides that touch both.
	float slope = clamp((sizes.x - sizes.y) / max(sizes.z, 0.001), 0.0, 1.0);
	vec2 q = vec2(spot.x, abs(spot.y));
	float inside;
	if (sizes.z <= sizes.x) {
		inside = sizes.x - length(q);
	} else {
		float rise = sqrt(1.0 - slope * slope);
		float along = dot(q, vec2(rise, -slope));
		inside = along < 0.0 ? sizes.x - length(q) : (along > sizes.z * rise ? sizes.y - length(q - vec2(sizes.z, 0.0)) : sizes.x - dot(q, vec2(slope, rise)));
	}
	if (inside < -0.45) {
		discard;
	}
	float line = clamp(sizes.x * 0.22, 1.0, 1.9);
	float out_there = length(q) / sizes.x;
	vec3 c = mix(friendly.rgb, danger.rgb, theirs);
	float soft = 0.8 / sizes.x;
	c = mix(heart.rgb, c, smoothstep(0.42 - soft, 0.42 + soft, out_there));
	c = mix(mix(vec3(0.62, 0.33, 0.04), vec3(0.42, 0.02, 0.07), theirs), c, smoothstep(line - 0.5, line + 0.5, inside));
	ALBEDO = an_screen(c, AN_WHITE);
	ALPHA = clamp(inside + 0.5, 0.0, 1.0);
}

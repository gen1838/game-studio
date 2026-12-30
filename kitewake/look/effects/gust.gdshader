// A gust that lifts one kite of two, or drops it: strokes that come at it from where the wind will. Up is painted as warm air
// is, gold with seeds, and comes from below. Down is painted as sinking air is, slate with leaves, and comes from above.
// See shared_look.gd. Everything goes with the kite.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"

uniform vec3 at = vec3(0.0);  // the kite
uniform float up = 1.0;       // 1 it lifts, -1 it drops
uniform float edge = -12.0;   // metres past the kite, along the wind, that it has come. Below 0 it is still on its way
uniform float moved = 0.0;    // metres the air has gone
uniform float there = 0.0;
uniform float calm = 0.0;     // 1: "Less motion"

const float BACK = 13.0;  // metres before the kite where it begins, and behind it where it ends
const float LENGTH = 7.0;
const float INNER = 2.6;  // metres from the middle of the kite: his neighbour hangs 14 m away
const float OUTER = 5.6;

const vec3 HEART = vec3(1.0, 0.93, 0.62);
const vec3 GOLD = vec3(1.0, 0.76, 0.20);
const vec3 BROWN = vec3(0.46, 0.22, 0.03);
const vec3 KERNEL = vec3(0.52, 0.28, 0.08);
const vec3 FALL_LIT = vec3(0.76, 0.84, 0.93);
const vec3 FALL_SHADE = vec3(0.33, 0.42, 0.63);
const vec3 LEAF_LIT = vec3(0.66, 0.36, 0.20);
const vec3 LEAF_SHADE = vec3(0.42, 0.23, 0.19);

varying flat float kind; // 0 a stroke, 1 a seed or leaf
varying vec2 spot;
varying float wide;
varying float covers;    // metres one pixel covers
varying float head;
varying vec3 wp;

vec3 path(vec4 own, float s) {
	float off = mix(INNER, OUTER, sqrt(own.y));
	float turn = own.x * 6.2832 + s * 0.05 * mix(1.0, 0.3, calm);
	// It swings a little on its way, or a near one would look like a rod.
	float swing = s * 0.55 + own.x * 40.0;
	return at + vec3(cos(turn) * off + sin(swing) * 0.45, s * up, sin(turn) * off + cos(swing * 0.8) * 0.45);
}

// How much of the wind is at this place on its way.
float blows(float s) {
	return smoothstep(edge + 0.6, edge - 1.2, s) * smoothstep(-BACK, -BACK + 4.0, s) * smoothstep(BACK, BACK - 5.0, s) * there;
}

void vertex() {
	kind = UV2.x;
	vec4 own = CUSTOM0;
	float zoom = abs(PROJECTION_MATRIX[1][1]);
	float all = BACK * 2.0 + LENGTH;
	if (kind < 0.5) {
		float long_ = LENGTH * mix(0.7, 1.1, own.z);
		float s = fract(own.w + moved / all) * all - BACK - (1.0 - UV.x) * long_;
		vec3 p = path(own, s);
		vec3 way = path(own, s + 0.3) - path(own, s - 0.3);
		vec3 to = CAMERA_POSITION_WORLD - p;
		float far = max(length(to), 0.1);
		covers = far * 2.0 / (VIEWPORT_SIZE.y * zoom);
		wide = max(0.13, 3.0 * covers * VIEWPORT_SIZE.y / 1080.0) * blows(s) * smoothstep(3.0, 7.0, far);
		head = clamp(wide * 2.4 / long_, 0.01, 0.2);
		vec3 across = normalize(cross(way, to) + vec3(1e-5));
		wp = p + across * UV.y * (wide + covers);
		spot = vec2(UV.x, UV.y * (wide + covers) / max(wide, 0.001));
	} else {
		float s = fract(own.w + moved * mix(0.8, 1.0, own.z) / (BACK * 2.0)) * BACK * 2.0 - BACK;
		vec3 p = path(own, s);
		vec3 to = CAMERA_POSITION_WORLD - p;
		float far = max(length(to), 0.1);
		covers = far * 2.0 / (VIEWPORT_SIZE.y * zoom);
		wide = max(mix(0.28, 0.42, own.z), 8.0 * covers * VIEWPORT_SIZE.y / 1080.0) * blows(s) * smoothstep(3.0, 7.0, far);
		vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), to) + vec3(1e-5, 0.0, 0.0));
		vec3 above = cross(to / far, right);
		float lean = sin(moved * 0.5 + own.y * 40.0) * mix(0.5, 0.15, calm);
		vec2 c = UV * (1.1 + covers / max(wide, 0.01));
		vec2 q = vec2(c.x * cos(lean) - c.y * sin(lean), c.x * sin(lean) + c.y * cos(lean)) * vec2(1.0, up);
		spot = c;
		wp = p + (right * q.x + above * q.y) * wide;
	}
	// Only whole seeds and leaves are thrown out: a stroke with a missing end would be drawn to the edge of the picture.
	POSITION = kind > 0.5 && wide < 0.02 ? vec4(2.0, 2.0, 2.0, 1.0) : PROJECTION_MATRIX * (VIEW_MATRIX * vec4(wp, 1.0));
}

void fragment() {
	if (wide < 0.02) {
		discard;
	}
	vec3 body;
	float a;
	float pixel = covers / max(wide, 0.001);
	if (kind < 0.5) {
		// Thick and round where it is going, thin where it comes from.
		float thick = pow(clamp(spot.x / (1.0 - head), 0.0, 1.0), 0.75);
		float end = clamp((spot.x - 1.0 + head) / head, 0.0, 1.0);
		float broad = thick * sqrt(max(1.0 - end * end, 0.0));
		float off = spot.y / max(broad, 0.001);
		a = smoothstep(broad + pixel * 0.6, broad - pixel * 0.6, abs(spot.y)) * smoothstep(0.0, 0.25, spot.x);
		if (up > 0.0) {
			body = mix(mix(GOLD, HEART, smoothstep(0.7, 0.0, abs(off + 0.2)) * 0.8), BROWN, smoothstep(-0.1, 0.7, off));
		} else {
			body = mix(FALL_LIT, FALL_SHADE, smoothstep(-0.55, 0.15, off));
		}
	} else if (up > 0.0) {
		// A seed under its sail, as in warm air.
		vec2 q = spot - vec2(0.0, -0.12);
		float sail = max(length(q) - 0.98, abs(q.x) * 0.36 - q.y * 0.93);
		float hang = min(max(abs(spot.x) - max(0.04, pixel * 0.6), max(spot.y + 0.1, -0.7 - spot.y)), length(spot - vec2(0.0, -0.78)) - 0.15);
		float soft = max(pixel * 0.7, 0.03);
		a = 1.0 - smoothstep(-soft, soft, min(sail, hang));
		body = mix(mix(HEART, GOLD, smoothstep(0.1, 0.7, length(q))), BROWN, smoothstep(0.0, 0.7, q.x) * 0.7);
		body = mix(body, KERNEL, (1.0 - smoothstep(-soft, soft, hang)) * smoothstep(-soft, soft, sail));
	} else {
		// A leaf, tip first.
		float x = spot.x - 0.10 * spot.y * spot.y;
		float t = clamp((spot.y + 0.62) / 1.60, 0.0, 1.0);
		float blade = max((abs(x) - 1.62 * pow(t, 0.55) * pow(1.0 - t, 1.10)) * 0.80, max(-0.62 - spot.y, spot.y - 0.98));
		a = 1.0 - smoothstep(-pixel * 0.6, pixel * 0.6, blade);
		body = mix(LEAF_LIT, LEAF_SHADE, smoothstep(-pixel, max(pixel, 0.12), x));
	}
	if (a < 0.03) {
		discard;
	}
	vec4 h = kw_haze(wp, CAMERA_POSITION_WORLD);
	ALBEDO = mix(an_screen(body * mix(vec3(1.0), an_day(), 0.35), AN_WHITE), h.rgb, h.a * 0.5);
	ALPHA = a;
}

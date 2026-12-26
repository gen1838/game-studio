// The whole sign for warm air in one draw: seeds, and the long strokes that climb between them. Gold and climbing belong
// to lift alone.
// A seed hangs under its own little sail, always upright: the sail above, the seed below. It climbs quick, slower, quick.
// Far away it is drawn larger, so that it stays a gold spot.
// A stroke climbs round the column: thick and round where it is going, thin where it comes from. It carries the sign over
// 600 metres, where a seed is only a spot.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_always, shadows_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"

uniform bool around_view = false; // a box that goes with the camera
uniform float big = 0.75;         // half its height in metres
uniform float smallest = 6.0;     // the same in pixels at 1080p
uniform vec3 size = vec3(60.0, 300.0, 60.0); // a column: radius, height. Round the camera: the whole box
uniform float lift = 8.0;  // metres a second. They climb as fast as the air does
uniform float there = 1.0; // less than 1 while its air comes or goes
uniform float calm = 0.0;  // 1: "Less motion"

varying vec3 wp;
varying vec2 scale; // x: metres one pixel covers. y: the ink line in pixels

const vec3 SEED_LIT = vec3(1.0, 0.80, 0.28);
const vec3 SEED_SHADE = vec3(0.90, 0.58, 0.16);
const vec3 SEED_CORE = vec3(0.56, 0.31, 0.13);
const vec3 SEED_INK = vec3(0.33, 0.17, 0.06);
const float STEEP = 4.5; // metres up for one metre round: it must read as up and not as round

// The ink never fades with the distance, unlike that of a house: against white cloud it is what one sees.
vec2 seed_scale(float far, float zoom, float high) {
	return vec2(far * 2.0 / (high * zoom), 1.6 * high / 1080.0);
}

float seed_clock() {
	return kw_time * mix(1.0, 0.5, calm);
}

// `off`: metres from the middle. All turn the same way.
vec3 seed_path(vec3 foot, float turn, float off, float up) {
	float angle = turn * 6.2832 + up / (STEEP * max(off, 12.0)) * mix(1.0, 0.35, calm);
	return foot + vec3(cos(angle) * off, up, sin(angle) * off);
}

// One after the other, not all at once.
float seed_there(float own) {
	return clamp(there * 2.0 - own, 0.0, 1.0);
}

// `inside`: pixels in from the edge.
vec4 seed_paint(vec3 body, vec3 at, float inside, float ink, vec3 cam) {
	body = mix(body, SEED_INK, 1.0 - smoothstep(ink - 0.5, ink + 0.5, inside));
	// A sign: it gets darker with the day, but not as much as the land, and the haze takes only half of it.
	vec4 h = kw_haze(at, cam);
	return vec4(mix(an_screen(body * mix(vec3(1.0), an_day(), 0.35), AN_WHITE), h.rgb, h.a * 0.5), clamp(inside + 0.5, 0.0, 1.0));
}

const float LENGTH = 46.0; // metres
const float WIDE = 3.6;    // half of it, in pixels at 1080p
const float LEAST = 0.22;  // the same in metres, for near ones
const float MOST = 2.6;    // and for far ones

// CUSTOM0: four numbers of its own. UV2.x: 1 for a stroke, 0 for a seed.
varying float stroke;
varying float half_;  // of a seed, metres
varying float lee;
varying float along;  // of a stroke, 0 at the tail, 1 at the head
varying float side;
varying float wide;
varying float head;   // share of the length that is the round end
varying float gap;

// It swings a little on its way, or a near one would look like a rod.
vec3 swung(vec3 foot, float turn, float off, float up) {
	float seed_sway = up * 0.17 + turn * 40.0;
	return seed_path(foot, turn, off, up) + vec3(sin(seed_sway), 0.0, cos(seed_sway * 0.8)) * mix(1.5, 0.5, calm);
}

void vertex() {
	stroke = UV2.x;
	if (stroke > 0.5) {
		vec4 own = CUSTOM0;
		vec3 foot = MODEL_MATRIX[3].xyz;
		float long_ = LENGTH * mix(0.75, 1.2, own.z);
		float up = fract(own.w + seed_clock() * lift / (size.y + long_)) * (size.y + long_);
		along = UV.x;
		side = UV.y;
		gap = mix(0.22, 0.4, own.y);
		float off = size.x * mix(0.3, 0.88, sqrt(own.y));
		float high = up - (1.0 - along) * long_;
		vec3 p = swung(foot, own.x, off, high);
		vec3 way = swung(foot, own.x, off, high + 0.5) - swung(foot, own.x, off, high - 0.5);
		vec3 to = CAMERA_POSITION_WORLD - p;
		float far = max(length(to), 0.1);
		scale = seed_scale(far, abs(PROJECTION_MATRIX[1][1]), VIEWPORT_SIZE.y);
		wide = clamp(WIDE * scale.x * VIEWPORT_SIZE.y / 1080.0, LEAST, MOST);
		wide *= smoothstep(0.0, 18.0, high) * smoothstep(size.y, size.y - 24.0, high) * seed_there(own.y) * smoothstep(8.0, 34.0, far);
		head = clamp(wide * 2.2 / long_, 0.004, 0.2);
		vec3 across = normalize(cross(way, to) + vec3(1e-5));
		wp = p + across * side * (wide + scale.x);
		side *= (wide + scale.x) / max(wide, 0.001);
		POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(wp, 1.0));
	} else {
		vec4 own = CUSTOM0;
		float clock = seed_clock();
		float beat = clock * mix(1.7, 2.6, own.w) + own.y * 40.0;
		float gust = sin(beat) * mix(0.9, 0.25, calm);
		vec3 p;
		float edge;
		if (around_view) {
			p = own.xyz * size + vec3(0.0, lift * clock + gust, 0.0) - CAMERA_POSITION_WORLD;
			p = mod(p, size) - size * 0.5;
			vec3 q = abs(p) / size;
			edge = smoothstep(0.5, 0.36, max(max(q.x, q.y), q.z));
			p += CAMERA_POSITION_WORLD;
		} else {
			float up = fract(own.w + clock * lift * mix(0.85, 1.15, own.z) / size.y);
			p = seed_path(MODEL_MATRIX[3].xyz, own.x, size.x * sqrt(mix(0.04, 0.85, own.y)), up * size.y + gust);
			edge = smoothstep(0.0, 0.06, up) * smoothstep(1.0, 0.9, up);
		}
		vec3 to = CAMERA_POSITION_WORLD - p;
		float far = max(length(to), 0.1);
		to /= far;
		scale = seed_scale(far, abs(PROJECTION_MATRIX[1][1]), VIEWPORT_SIZE.y);
		half_ = max(big * mix(0.8, 1.25, own.z), min(smallest * scale.x * VIEWPORT_SIZE.y / 1080.0, 2.6));
		half_ *= edge * seed_there(own.z) * smoothstep(5.0, 12.0, far);
		vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), to) + vec3(1e-5, 0.0, 0.0));
		vec3 up_ = cross(to, right);
		// It swings under its sail, a little behind the gust.
		float lean = sin(beat - 0.9) * mix(0.34, 0.08, calm);
		vec2 c = UV * (1.0 + 1.5 * scale.x / max(half_, 0.01));
		vec2 q = vec2(c.x * cos(lean) - c.y * sin(lean), c.x * sin(lean) + c.y * cos(lean));
		UV = c;
		lee = dot(sun_dir, right) >= 0.0 ? 1.0 : -1.0;
		wp = p + (right * q.x + up_ * q.y) * half_;
		POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(wp, 1.0));
	}
}

float part(vec2 p, vec2 a, vec2 b, float r) {
	vec2 d = b - a;
	return length(p - a - d * clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0)) - r;
}

void fragment() {
	if (stroke > 0.5) {
		if (wide < 0.02) {
			discard;
		}
		float body = pow(clamp(along / (1.0 - head), 0.0, 1.0), 0.75);
		float end = clamp((along - 1.0 + head) / head, 0.0, 1.0);
		float broad = body * body * (1.0 - end * end) - smoothstep(0.035, 0.0, abs(along - gap)) * 0.7;
		float in_ = broad - side * side;
		float inside = in_ / max(length(vec2(dFdx(in_), dFdy(in_))), 1e-5);
		if (inside < -0.45) {
			discard;
		}
		// Where it is thin the ink gives way, not the gold.
		float ink = min(scale.y, sqrt(max(broad, 0.0)) * wide / scale.x * 0.4);
		vec4 c = seed_paint(mix(SEED_LIT, SEED_SHADE, step(0.3, side)), wp, inside, ink, CAMERA_POSITION_WORLD);
		ALBEDO = c.rgb;
		ALPHA = c.a;
	} else {
		if (half_ < 0.01) {
			discard;
		}
		vec2 p = UV;
		float pixel = scale.x / half_;
		// The sail: a fan of five plumes from one point, open upwards.
		vec2 q = p - vec2(0.0, -0.12);
		float angle = atan(q.x, q.y);
		float plume = clamp(round(angle / 0.5), -2.0, 2.0);
		float a = angle - plume * 0.5;
		float reach = 1.02 - 0.03 * plume * plume;
		vec2 l = length(q) * vec2(sin(a), cos(a));
		float sail = 10.0;
		// A plume is a wedge with a round end.
		float out_ = clamp(l.y / (reach - 0.24), 0.0, 1.0);
		sail = length(l - vec2(0.0, out_ * (reach - 0.24))) - mix(0.03, 0.235, out_);
		// From afar the plumes run together into one gold sail, or their ink would leave only a brown speck.
		float small = smoothstep(0.07, 0.12, pixel);
		sail = mix(sail, max(length(q) - 0.98 - 0.07 * cos(angle * 12.566), abs(q.x) * 0.36 - q.y * 0.93), small);
		// Stalk and seed. From afar they become as thick as the ink.
		float stalk = part(p, vec2(0.0, -0.12), vec2(0.0, -0.7), max(0.035, pixel * 0.7));
		float seed = part(p, vec2(0.0, -0.72), vec2(0.0, -0.84), 0.13);
		float edge = min(sail, min(stalk, seed));
		float inside = -edge / pixel;
		if (inside < -0.45) {
			discard;
		}
		float shade = step(0.24, -q.x * lee * 0.8 - q.y * 0.55 + 0.42);
		vec3 body = sail < min(stalk, seed) ? mix(SEED_LIT, SEED_SHADE, shade) : SEED_CORE;
		vec4 c = seed_paint(body, wp, inside, scale.y * mix(1.0, 0.6, small), CAMERA_POSITION_WORLD);
		ALBEDO = c.rgb;
		ALPHA = c.a;
	}
}

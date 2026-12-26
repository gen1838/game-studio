// The whole sign for sinking air in one draw, and the opposite of rising seeds in everything but the ink: dark leaves that
// rock down from side to side, tip first, and slate strokes that fall between them, heavy below, thin above. Near the ground
// falling air has to go somewhere: there leaves and strokes turn outward.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_always, shadows_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"

uniform bool around_view = false; // a box that goes with the camera
uniform float big = 1.5;          // half a leaf's length in metres
uniform float smallest = 9.5;     // the same in pixels at 1080p
uniform vec3 size = vec3(60.0, 120.0, 60.0); // the whole box
uniform float fall = 6.0;         // metres a second, as fast as the air does
uniform vec2 drift = vec2(1.0, 0.0); // and to the side, along x and z
uniform float long_stroke = 38.0; // metres
uniform float there = 1.0;        // less than 1 while its air comes or goes
uniform float calm = 0.0;         // 1: "Less motion"

const vec3 LEAF_LIT = vec3(0.66, 0.36, 0.20);
const vec3 LEAF_SHADE = vec3(0.42, 0.23, 0.19);
const vec3 FALL_LIT = vec3(0.76, 0.84, 0.93);
const vec3 FALL_SHADE = vec3(0.33, 0.42, 0.63);
const vec3 FALL_INK = vec3(0.15, 0.10, 0.12);
const vec3 AIR_INK = vec3(0.24, 0.33, 0.52); // softer than on solid things, as on the speed lines

varying vec3 wp;
varying float covers; // metres one pixel covers
varying float line;   // the ink in pixels
varying float stroke;
varying float half_;  // of a leaf, metres
varying float turned; // how much of its width a leaf shows, below 0 its back
varying float along;  // of a stroke, 0 at the thin end above, 1 at the heavy end below
varying float side;
varying float wide;
varying float head;
varying float seed_of;

// Air has no hard edge: on one side the line breaks off again and again.
float edge_held(float at_, float side_, float seed_) {
	return side_ > 0.0 ? 1.0 : smoothstep(0.10, -0.05, sin(at_ * 13.0 + seed_ * 40.0) * sin(at_ * 5.7 + seed_ * 17.0));
}

float fall_clock() {
	return kw_time * mix(1.0, 0.5, calm);
}

// `gone`: metres it has fallen from the top of the box.
vec3 fall_path(vec4 own, float gone) {
	float low = smoothstep(0.62, 1.0, gone / size.y);
	vec2 flat_ = (own.xz - 0.5) * size.xz * mix(0.9, 0.8, low);
	vec2 out_ = normalize(flat_ + drift * 6.0 + vec2(0.01));
	flat_ += drift * (gone / fall - size.y / fall * 0.5) + out_ * low * low * min(min(size.x, size.z) * 0.22, size.y * 0.13);
	return vec3(flat_.x, size.y * 0.5 - gone, flat_.y);
}

float fall_there(float own) {
	return clamp(there * 2.0 - own, 0.0, 1.0);
}

vec3 fall_round(vec3 p, vec3 eye) {
	return mod(p - eye, size) - size * 0.5 + eye;
}

void vertex() {
	stroke = UV2.x;
	vec4 own = CUSTOM0;
	vec3 middle = MODEL_MATRIX[3].xyz;
	float clock = fall_clock();
	float zoom = abs(PROJECTION_MATRIX[1][1]);
	line = 1.6 * VIEWPORT_SIZE.y / 1080.0;
	if (stroke > 0.5) {
		float long_ = long_stroke * mix(0.75, 1.2, own.y);
		seed_of = own.z;
		along = UV.x;
		side = UV.y;
		vec3 p;
		vec3 way;
		float shown;
		if (around_view) {
			vec3 foot = fall_round(own.xyz * size - vec3(-drift.x, fall, -drift.y) * clock * 1.6, CAMERA_POSITION_WORLD);
			vec3 off = abs(foot - CAMERA_POSITION_WORLD) / size;
			long_ = min(long_, 0.2 * distance(foot, CAMERA_POSITION_WORLD) / zoom);
			way = normalize(vec3(drift.x, -fall, drift.y));
			p = foot - way * (1.0 - along) * long_;
			shown = smoothstep(0.5, 0.40, max(max(off.x, off.y), off.z)) * smoothstep(9.0, 15.0, distance(foot, CAMERA_POSITION_WORLD));
		} else {
			float gone = fract(own.w + clock * fall / (size.y + long_)) * (size.y + long_);
			// Never longer than a tenth of the picture is high.
			long_ = min(long_, 0.2 * distance(middle + fall_path(own, gone), CAMERA_POSITION_WORLD) / zoom);
			gone -= (1.0 - along) * long_;
			p = middle + fall_path(own, gone);
			way = fall_path(own, gone + 0.5) - fall_path(own, gone - 0.5);
			shown = smoothstep(0.0, 16.0, gone) * smoothstep(size.y, size.y - 12.0, gone);
		}
		vec3 to = CAMERA_POSITION_WORLD - p;
		float far = max(length(to), 0.1);
		covers = far * 2.0 / (VIEWPORT_SIZE.y * zoom);
		wide = clamp(4.4 * covers * VIEWPORT_SIZE.y / 1080.0, around_view ? 0.12 : 0.3, 3.2);
		wide = min(wide, long_ * 0.085);
		wide *= shown * fall_there(own.y) * smoothstep(6.0, around_view ? 12.0 : 30.0, far);
		head = clamp(wide * 2.2 / long_, 0.004, 0.2);
		vec3 across = normalize(cross(way, to) + vec3(1e-5));
		// A soft curve that wanders up the stroke; its head stays where it is.
		p += across * sin((1.0 - along) * 4.2 + own.z * 6.28 + clock * 0.7) * (1.0 - along) * long_ * 0.09;
		wp = p + across * side * (wide + covers);
		side *= (wide + covers) / max(wide, 0.001);
	} else {
		// It rocks: to one side slow, over, and to the other. Its tip leads.
		float beat = clock * mix(1.5, 2.2, own.w) + own.y * 40.0;
		float rock = sin(beat);
		float swing = mix(1.0, 0.3, calm);
		vec3 p;
		float shown;
		if (around_view) {
			p = fall_round(own.xyz * size - vec3(-drift.x, fall, -drift.y) * clock, CAMERA_POSITION_WORLD);
			vec3 off = abs(p - CAMERA_POSITION_WORLD) / size;
			shown = smoothstep(0.5, 0.38, max(max(off.x, off.y), off.z));
		} else {
			float gone = fract(own.w + clock * fall * mix(0.85, 1.15, own.y) / size.y);
			p = middle + fall_path(own, gone * size.y);
			shown = smoothstep(0.0, 0.07, gone) * smoothstep(1.0, 0.93, gone);
		}
		vec3 to = CAMERA_POSITION_WORLD - p;
		float far = max(length(to), 0.1);
		to /= far;
		covers = far * 2.0 / (VIEWPORT_SIZE.y * zoom);
		half_ = max(big * mix(0.75, 1.25, own.z), min(smallest * covers * VIEWPORT_SIZE.y / 1080.0, 3.6));
		half_ *= shown * fall_there(own.x) * smoothstep(6.0, 13.0, far);
		vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), to) + vec3(1e-5, 0.0, 0.0));
		vec3 up = cross(to, right);
		p += (right * rock * 1.7 - up * abs(rock) * -0.5) * half_ * swing;
		// UV: x across the leaf, y along it, 1 at the tip.
		float lean = cos(beat) * 0.95 * swing;
		turned = 0.74 + 0.26 * cos(beat * 0.5 + own.x * 6.0) * swing;
		vec2 c = UV * (1.0 + 1.5 * covers / max(half_, 0.01));
		vec2 q = vec2(c.x * turned, -c.y);
		q = vec2(q.x * cos(lean) - q.y * sin(lean), q.x * sin(lean) + q.y * cos(lean));
		UV = c;
		wp = p + (right * q.x + up * q.y) * half_;
	}
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(wp, 1.0));
}

void fragment() {
	vec3 body;
	float inside;
	float ink = line;
	if (stroke > 0.5) {
		if (wide < covers * 2.2) { // only a hairline would be left of it
			discard;
		}
		float thick = pow(clamp(along / (1.0 - head), 0.0, 1.0), 0.75);
		float end = clamp((along - 1.0 + head) / head, 0.0, 1.0);
		float broad = thick * thick * (1.0 - end * end);
		float in_ = broad - side * side;
		inside = in_ / max(length(vec2(dFdx(in_), dFdy(in_))), 1e-5);
		if (inside < -0.45) {
			discard;
		}
		ink = min(line * 0.75, sqrt(max(broad, 0.0)) * wide / covers * 0.4) * edge_held(along * 1.5, side, seed_of);
		body = mix(FALL_LIT, FALL_SHADE, step(-0.05, side));
	} else {
		if (half_ < 0.01) {
			discard;
		}
		// Broad towards the stalk, drawn out to a point at the tip, a little bent.
		float pixel = covers / half_;
		float y = UV.y;
		float x = UV.x - 0.10 * y * y;
		float t = clamp((y + 0.62) / 1.60, 0.0, 1.0);
		float broad = 1.62 * pow(t, 0.55) * pow(1.0 - t, 1.10);
		float blade = max((abs(x) - broad) * 0.80, max(-0.62 - y, y - 0.98));
		float stalk = max(abs(x - 0.10 * (y + 0.6)) - max(0.045, pixel * 0.8), abs(y + 0.76) - 0.22);
		inside = -min(blade, stalk) / pixel * mix(turned, 1.0, 0.4);
		if (inside < -0.45) {
			discard;
		}
		body = x > 0.0 ? LEAF_SHADE : LEAF_LIT;
		// The rib in the middle and four side ribs, while there is room for them.
		float rib = min(abs(x), abs(fract((y - abs(x) * 0.9) * 2.4) - 0.5) / 2.4 + step(broad * 0.7, abs(x)));
		body = mix(body, FALL_INK, (1.0 - smoothstep(0.4, 1.2, rib / pixel)) * smoothstep(0.055, 0.03, pixel) * step(y, 0.72) * 0.8);
		ink *= mix(1.0, 0.65, smoothstep(0.07, 0.12, pixel));
	}
	body = mix(body, stroke > 0.5 ? AIR_INK : FALL_INK, (1.0 - smoothstep(ink - 0.5, ink + 0.5, inside)) * smoothstep(0.0, 0.4, ink));
	// A sign, like the seeds: it gets darker with the day, but not as much as the land, and haze takes only half of it.
	vec4 h = kw_haze(wp, CAMERA_POSITION_WORLD);
	ALBEDO = mix(an_screen(body * mix(vec3(1.0), an_day(), 0.35), AN_WHITE), h.rgb, h.a * 0.5);
	ALPHA = clamp(inside + 0.5, 0.0, 1.0) * (stroke > 0.5 ? smoothstep(0.02, 0.55, along) * 0.9 : 1.0);
	if (ALPHA < 0.04) {
		discard;
	}
}

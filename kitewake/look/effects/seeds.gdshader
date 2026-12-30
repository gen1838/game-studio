// The whole sign for warm air in one draw: seeds, and the long strokes that climb between them. Gold and climbing belong
// to lift alone.
// A seed hangs under its own little sail, always upright: the sail above, the seed below. It climbs quick, slower, quick.
// Far away it is drawn larger, so that it stays a gold spot.
// A stroke climbs round the column: thick and round where it is going, thin where it comes from. It carries the sign over
// 600 metres, where a seed is only a spot.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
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
// Air that comes in puffs (PuffLook). Between two puffs only a few small seeds hang in it. Before one, the column fills from
// below, and it is full when the air begins to lift.
uniform bool puffs = false;
uniform float blow = 0.0;   // 0 to 1, what the kite feels
uniform float front = -1.0; // how high it has filled, 0 at the foot, 1 at the top; below 0 not at all
uniform float climbed = 0.0; // metres the air has climbed since the start
const float REST = 0.62;    // size of the seeds between two puffs

varying vec3 wp;
varying vec2 scale; // x: metres one pixel covers. y: pixels for one at 1080p

const vec3 HEART = vec3(1.0, 0.93, 0.62);
const vec3 GOLD = vec3(1.0, 0.76, 0.20);
const vec3 AMBER = vec3(0.96, 0.60, 0.10); // away from the sun and in the glow
const vec3 DEEP = vec3(0.80, 0.41, 0.04);  // its shaded side: it keeps the sign readable by lightness alone
const vec3 BROWN = vec3(0.46, 0.22, 0.03); // the same on the strokes: pale cloud on a poor screen leaves only lightness
const vec3 KERNEL = vec3(0.52, 0.28, 0.08);
const float GLOW = 1.9; // how far the glow of a stroke reaches, in halves of its width
const float STEEP = 4.5; // metres up for one metre round: it must read as up and not as round

vec2 seed_scale(float far, float zoom, float high) {
	return vec2(far * 2.0 / (high * zoom), high / 1080.0);
}

float seed_clock() {
	return kw_time * mix(1.0, 0.5, calm);
}

// Metres the air has climbed.
float seed_climb() {
	return puffs ? climbed * mix(1.0, 0.5, calm) : seed_clock() * lift;
}

// How much of a puff is there at this share of the height: 0 rest, 1 all.
float puff_at(float share) {
	if (!puffs) {
		return 1.0;
	}
	float full = front < 0.0 ? 0.0 : smoothstep(front + 0.03, front - 0.02, share) * mix(0.5, 0.85, smoothstep(front - 0.35, front - 0.02, share));
	return max(blow, full);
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

// A sign: it gets darker with the day, but not as much as the land, and the haze takes only half of it.
vec3 seed_paint(vec3 body, vec3 at, vec3 cam) {
	vec4 h = kw_haze(at, cam);
	return mix(an_screen(body * mix(vec3(1.0), an_day(), 0.35), AN_WHITE), h.rgb, h.a * 0.5);
}

const float LENGTH = 46.0; // metres
const float WIDE = 3.6;    // half of it, in pixels at 1080p
const float LEAST = 0.22;  // the same in metres, for near ones
const float MOST = 2.6;    // and for far ones

// CUSTOM0: four numbers of its own. UV2.x: 0 for a seed, 1 for a stroke, 2 for the veil.
// Beyond VEIL_FROM metres the column becomes one shape: the veil comes, more than half of the seeds go, and the strokes get
// broader and softer.
const float VEIL_FROM = 110.0;
const float VEIL_FULL = 230.0;
const float VEIL = 0.20; // how thick it is at most
const vec3 VEIL_DAY = vec3(1.0, 0.90, 0.56);   // light, or it would turn khaki before blue sky
const vec3 VEIL_NIGHT = vec3(1.0, 0.77, 0.30);
varying float distant; // 0 near, 1 far; on the veil of a puff more
varying float thick;   // of that veil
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
	float slow = up * 0.055 + turn * 40.0; // from afar in long, wide bows
	return seed_path(foot, turn, off, up) + mix(vec3(sin(seed_sway), 0.0, cos(seed_sway * 0.8)) * 1.5, vec3(sin(slow), 0.0, cos(slow * 0.8)) * 5.0, distant) * mix(1.0, 0.33, calm);
}

void vertex() {
	stroke = UV2.x;
	vec3 to_foot = CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz;
	distant = around_view ? 0.0 : smoothstep(VEIL_FROM, VEIL_FULL, length(to_foot.xz));
	float veil = puffs ? max(distant, smoothstep(size.x * 1.1, size.x * 1.8, length(to_foot.xz))) : distant;
	if (stroke > 1.5) {
		vec3 right = normalize(vec3(to_foot.z, 0.0, -to_foot.x) + vec3(1e-4, 0.0, 0.0));
		along = UV.y;
		side = UV.x;
		wp = MODEL_MATRIX[3].xyz + right * UV.x * size.x * 1.05 + vec3(0.0, UV.y * size.y, 0.0);
		thick = mix(0.65, 1.0, distant);
		distant = veil;
		POSITION = distant > 0.01 ? PROJECTION_MATRIX * (VIEW_MATRIX * vec4(wp, 1.0)) : vec4(2.0, 2.0, 2.0, 1.0);
	} else if (stroke > 0.5) {
		vec4 own = CUSTOM0;
		vec3 foot = MODEL_MATRIX[3].xyz;
		float long_ = LENGTH * mix(0.75, 1.2, own.z) * mix(1.0, 1.7, distant);
		float up = fract(own.w + seed_climb() / (size.y + long_)) * (size.y + long_);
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
		wide = clamp(WIDE * mix(1.0, 1.15, distant) * scale.x * VIEWPORT_SIZE.y / 1080.0, LEAST, MOST * 1.5);
		wide *= smoothstep(0.0, 18.0, high) * smoothstep(size.y, size.y - 24.0, high) * seed_there(own.y) * smoothstep(8.0, 34.0, far) * puff_at(high / size.y);
		head = clamp(wide * 2.2 / long_, 0.004, 0.2);
		vec3 across = normalize(cross(way, to) + vec3(1e-5));
		wp = p + across * side * (wide * GLOW + scale.x);
		side *= (wide * GLOW + scale.x) / max(wide, 0.001);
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
			float up = fract(own.w + seed_climb() * mix(0.85, 1.15, own.z) / size.y);
			p = seed_path(MODEL_MATRIX[3].xyz, own.x, size.x * sqrt(mix(0.04, 0.85, own.y)), up * size.y + gust);
			edge = smoothstep(0.0, 0.06, up) * smoothstep(1.0, 0.9, up) * mix(REST, 1.0, puff_at(up));
		}
		vec3 to = CAMERA_POSITION_WORLD - p;
		float far = max(length(to), 0.1);
		to /= far;
		scale = seed_scale(far, abs(PROJECTION_MATRIX[1][1]), VIEWPORT_SIZE.y);
		half_ = max(big * mix(0.8, 1.25, own.z), min(smallest * scale.x * VIEWPORT_SIZE.y / 1080.0, 2.6));
		half_ *= edge * seed_there(own.z) * smoothstep(5.0, 12.0, far);
		// Every number of its own goes at its own distance, not all at once.
		half_ *= 1.0 - smoothstep(0.0, 0.25, distant * 1.25 - fract(own.z * 7.0 + own.x) / 0.55) * step(fract(own.z * 7.0 + own.x), 0.55);
		vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), to) + vec3(1e-5, 0.0, 0.0));
		vec3 up_ = cross(to, right);
		// It swings under its sail, a little behind the gust.
		float lean = sin(beat - 0.9) * mix(0.34, 0.08, calm);
		vec2 c = UV * (1.45 + 1.5 * scale.x / max(half_, 0.01));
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
	if (stroke > 1.5) {
		// Warm air itself: thick in the middle, in broad threads that climb with it.
		float climb = along * size.y - seed_climb();
		float threads = texture(nz, vec2(side * 0.55 + sin(climb * 0.016) * 0.05, climb * 0.0016)).r;
		float body = sqrt(max(1.0 - side * side, 0.0)) * smoothstep(1.0, 0.55, abs(side));
		float ends = smoothstep(0.0, 0.10, along) * smoothstep(1.0, 0.72, along);
		float day = clamp(dot(cloud_lit.rgb, AN_WEIGHT) * 1.2, 0.0, 1.0);
		ALBEDO = seed_paint(mix(VEIL_NIGHT, VEIL_DAY, smoothstep(0.5, 0.9, day)), wp, CAMERA_POSITION_WORLD);
		ALPHA = VEIL * body * ends * distant * mix(0.35, 1.45, smoothstep(0.34, 0.66, threads)) * there * mix(0.6, 1.0, day) * (puffs ? (1.4 * puff_at(along) + 0.4) * thick : 1.0);
	} else if (stroke > 0.5) {
		if (wide < 0.02) {
			discard;
		}
		float body = pow(clamp(along / (1.0 - head), 0.0, 1.0), 0.75);
		float end = clamp((along - 1.0 + head) / head, 0.0, 1.0);
		float broad = body * body * (1.0 - end * end) - smoothstep(0.035, 0.0, abs(along - gap)) * 0.7 * (1.0 - distant);
		// From afar it is thin at both ends, a thread of the air: with a blunt head and a notch it looked like a broken horn.
		broad = mix(broad, pow(max(sin(PI * pow(along, 1.35)), 0.0), 1.2), distant);
		// Soft across: heart, gold, glow. Its shaded side is amber, without a step.
		float off = abs(side) / sqrt(max(broad, 0.0001));
		float soft = max(scale.x / wide / sqrt(max(broad, 0.0001)), 0.12);
		float body_ = 1.0 - smoothstep(1.0 - soft, 1.0 + soft, off);
		float glow = exp(-1.6 * off * off / GLOW) * 0.42 * smoothstep(0.0, 0.12, broad);
		glow *= smoothstep(GLOW, GLOW * 0.6, abs(side));
		float a = max(body_, glow);
		if (broad <= 0.0 || a < 0.01) {
			discard;
		}
		float round_ = side / sqrt(max(broad, 0.0001));
		vec3 c = mix(GOLD, BROWN, smoothstep(-0.35, 0.39, round_));
		c = mix(c, HEART, smoothstep(0.62, 0.0, length(vec2(off, 0.0) - vec2(0.0))) * 0.85 * smoothstep(0.25, -0.35, side));
		vec3 rim = mix(AMBER, vec3(0.62, 0.34, 0.06), smoothstep(0.0, 0.6, round_));
		ALBEDO = seed_paint(mix(rim, c, body_), wp, CAMERA_POSITION_WORLD);
		ALPHA = a;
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
		// From afar the plumes run together into one gold sail.
		float small = smoothstep(0.07, 0.12, pixel);
		sail = mix(sail, max(length(q) - 0.98 - 0.07 * cos(angle * 12.566), abs(q.x) * 0.36 - q.y * 0.93), small);
		// Stalk and seed.
		float stalk = part(p, vec2(0.0, -0.12), vec2(0.0, -0.7), max(0.03, pixel * 0.55));
		float seed = part(p, vec2(0.0, -0.72), vec2(0.0, -0.84), 0.13);
		float hang = min(stalk, seed);
		float edge = min(sail, hang);
		float soft = max(pixel * 0.7, 0.03);
		float body_ = 1.0 - smoothstep(-soft, soft, edge);
		float glow = exp(-5.0 * max(edge, 0.0)) * mix(0.14, 0.38, small) * smoothstep(1.45, 1.05, length(p));
		float cover = max(body_, glow);
		if (cover < 0.01) {
			discard;
		}
		// The sail lets the sun through: light where the plumes meet, gold at their tips, amber away from the sun.
		vec3 c = mix(HEART, GOLD, smoothstep(0.15, 0.75, length(q)));
		c = mix(c, AMBER, 0.75 * smoothstep(-0.1, 0.8, -q.x * lee * 0.8 - q.y * 0.35 + 0.1));
		// Folds between the plumes, near by; from afar the whole shaded half of the sail is deep.
		float fold = smoothstep(0.10, 0.25, abs(a)) * smoothstep(0.12, 0.5, length(q)) * step(abs(angle), 1.2);
		c = mix(c, DEEP, max(fold * 0.55 * (1.0 - small), smoothstep(-0.30, 0.35, -q.x * lee) * mix(0.35, 0.9, small)));
		c = mix(c, KERNEL, (1.0 - smoothstep(-soft, soft, hang)) * smoothstep(-soft, soft, sail) * (1.0 - 0.15 * small));
		ALBEDO = seed_paint(mix(AMBER, c, body_), wp, CAMERA_POSITION_WORLD);
		ALPHA = cover;
	}
}

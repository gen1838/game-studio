// What fills the air round the camera: snow, rain, and inside a cloud its scraps. A box that goes with the camera, while
// everything in it stands or drifts in the real air: so it also shows how fast you fly.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"

uniform int kind = 0;               // 0 snow, 1 rain, 2 scraps of cloud
uniform vec3 size = vec3(60.0);     // the box in metres
uniform vec3 flow = vec3(0.0);      // metres a second
uniform float there = 1.0;          // less than 1 while it comes or goes
uniform float calm = 0.0;           // 1: "Less motion"

const vec3 FLAKE_LIT = vec3(0.98, 0.99, 1.0);
const vec3 FLAKE_SHADE = vec3(0.70, 0.79, 0.91);
const vec3 RAIN_LIT = vec3(0.90, 0.95, 1.0);
const vec3 RAIN_SHADE = vec3(0.50, 0.61, 0.76);
const vec3 AIR_EDGE = vec3(0.34, 0.44, 0.62);

varying vec3 wp;
varying vec2 at_;     // on the card, -1 to 1 where the shape is
varying float pixel;  // one pixel, in the same measure
varying float strong;
varying float seed_of;
varying float line;

float ball(vec2 p, vec2 middle, float radius) {
	return length(p - middle) - radius;
}

// How far inside a snowflake, in halves of its size.
float tuft(vec2 p, float turned) {
	float turn = atan(p.y, p.x) + turned;
	float uneven = 0.08 * sin(turn * 2.0 + turned * 3.0);
	return 0.72 + 0.20 * abs(sin(turn * 2.5)) + uneven - length(p);
}

void vertex() {
	vec4 own = INSTANCE_CUSTOM;
	vec3 eye = CAMERA_POSITION_WORLD;
	float zoom = abs(PROJECTION_MATRIX[1][1]);
	line = VIEWPORT_SIZE.y / 1080.0;
	seed_of = own.w;
	float pace = kind == 2 ? 1.0 : mix(1.0, 0.6, calm);
	vec3 p = mod(own.xyz * size + flow * kw_time * pace - eye, size) - size * 0.5 + eye;
	if (kind == 0) {
		p += vec3(sin(kw_time * 1.3 + own.w * 40.0), 0.0, cos(kw_time * 1.1 + own.x * 40.0)) * 0.7 * (1.0 - calm);
	}
	vec3 to = eye - p;
	float far = max(length(to), 0.1);
	to /= far;
	vec3 off = abs(p - eye) / size;
	strong = smoothstep(0.5, 0.40, max(max(off.x, off.y), off.z)) * clamp(there * 2.0 - own.w, 0.0, 1.0);
	// With less motion only a part of them.
	strong *= 1.0 - calm * step(0.45, fract(own.w * 7.31));
	float covers = far * 2.0 / (VIEWPORT_SIZE.y * zoom);
	vec3 along;
	vec3 across;
	vec2 half_;
	if (kind == 1) {
		vec3 way = normalize(flow);
		across = normalize(cross(way, to) + vec3(1e-5));
		along = way;
		half_ = vec2(mix(0.55, 1.0, own.w) * mix(1.0, 0.6, calm), max(0.014, 1.8 * line * covers));
		strong *= smoothstep(5.0, 9.0, far);
	} else {
		along = normalize(cross(vec3(0.0, 1.0, 0.0), to) + vec3(1e-5, 0.0, 0.0));
		across = cross(to, along);
		if (kind == 0) {
			half_ = vec2(max(mix(0.07, 0.15, own.w), mix(2.4, 3.6, own.w) * line * covers));
			strong *= smoothstep(4.0, 7.0, far);
		} else {
			// Never between the camera and the player.
			half_ = vec2(mix(4.0, 9.0, own.w), mix(1.5, 3.0, fract(own.w * 3.7)));
			strong *= smoothstep(14.0, 24.0, far);
		}
	}
	vec2 room = 1.0 + 1.5 * covers / half_;
	at_ = UV * room;
	pixel = covers / half_.y;
	wp = p + along * at_.x * half_.x + across * at_.y * half_.y;
	if (kind == 2) {
		at_.x *= half_.x / half_.y;
		seed_of = own.w + half_.x / half_.y * 10.0; // its length goes along with its number
	}
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(wp, 1.0));
	if (strong < 0.03) {
		POSITION = vec4(2.0, 2.0, 2.0, 1.0);
	}
}

void fragment() {
	vec4 h = kw_haze(wp, CAMERA_POSITION_WORLD);
	if (kind == 2) {
		// Round heads above, drawn out to thin ends: a scrap torn off by the wind. Its colours are those of the cloud it is
		// in, one step lighter and one darker.
		float long_ = floor(seed_of) / 10.0;
		float own = fract(seed_of);
		float x = at_.x / long_;
		float hull = 1.0 - x * x;
		float heads = 0.36 * abs(sin(at_.x * 1.9 + own * 20.0)) + 0.22 * abs(sin(at_.x * 3.7 + own * 50.0));
		float top = hull * (0.35 + heads) - at_.y;
		float below = at_.y + hull * (0.16 + 0.10 * sin(at_.x * 1.3 + own * 30.0));
		float inside = min(top, below);
		float soft = max(length(vec2(dFdx(inside), dFdy(inside))), 1e-5);
		float edge = clamp(inside / soft + 0.5, 0.0, 1.0);
		float lit = clamp((at_.y - hull * (0.05 + 0.55 * heads)) / soft + 0.5, 0.0, 1.0);
		ALBEDO = h.rgb * mix(vec3(0.83, 0.86, 0.91), vec3(1.13, 1.11, 1.09), lit);
		ALPHA = edge * strong * 0.65 * (1.0 - h.a * 0.4); // a rock behind it must stay a dark shape
	} else if (kind == 1) {
		float inside = (sqrt(clamp(1.0 - at_.x * at_.x, 0.0, 1.0)) - abs(at_.y)) / pixel;
		vec3 body = at_.y > 0.0 ? RAIN_LIT : RAIN_SHADE;
		ALBEDO = mix(an_screen(body * mix(vec3(1.0), an_day(), 0.6), AN_WHITE), h.rgb, h.a * 0.6);
		ALPHA = clamp(inside + 0.5, 0.0, 1.0) * strong * 0.85;
	} else {
		// A tuft: five soft lobes of uneven size, each flake turned its own way and slowly tumbling. The lobes of the
		// shadow lie a little higher, so a narrow shade stays along the lower edge.
		float own = seed_of * 97.0 + kw_time * (fract(seed_of * 13.7) - 0.5) * 2.4 * (1.0 - calm);
		float inside = tuft(at_, own) / pixel;
		float lit = tuft(at_ - vec2(0.12, 0.30), own) / pixel;
		vec3 body = mix(FLAKE_SHADE, FLAKE_LIT, clamp(lit + 0.5, 0.0, 1.0));
		float ink = 0.8 * line;
		body = mix(body, AIR_EDGE, 0.55 * (1.0 - smoothstep(ink - 0.5, ink + 0.5, inside)));
		ALBEDO = mix(an_screen(body * mix(vec3(1.0), an_day(), 0.6), AN_WHITE), h.rgb, h.a * 0.6);
		ALPHA = clamp(inside + 0.5, 0.0, 1.0) * strong;
	}
	if (ALPHA < 0.02) {
		discard;
	}
}

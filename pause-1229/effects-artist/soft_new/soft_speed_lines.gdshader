// The painted look's version of look/effects/speed_lines.gdshader: same places, sizes, timing and inputs, other paint.
// No ink: soft white strokes with a blue side.
// Speed: white strokes at the rim of the picture, so the goal stays clear. They stand still in the air and rush past.
// With "Less motion" nothing rushes: a few strokes stay in the corners and only grow longer with the speed.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"

uniform vec3 middle = vec3(0.0);           // where the camera is
uniform vec3 way = vec3(0.0, 0.0, -1.0);   // of the flight
uniform float fast = 0.0;                  // 0 to 1
uniform float calm = 0.0;                  // 1: "Less motion"

const vec3 WHITE = vec3(0.97, 0.98, 1.0);
const vec3 LOW = vec3(0.22, 0.41, 0.66);
const float FEW = 0.22; // the share of the strokes that is there with less motion

varying float along;
varying float side;
varying float wide;  // half, in pixels
varying float ink;
varying float seed_of;

// Air has no hard edge: on one side the line breaks off again and again.
float edge_held(float at_, float side_, float seed_) {
	return side_ > 0.0 ? 1.0 : smoothstep(0.10, -0.05, sin(at_ * 13.0 + seed_ * 40.0) * sin(at_ * 5.7 + seed_ * 17.0));
}

void vertex() {
	vec4 own = INSTANCE_CUSTOM;
	float zoom = abs(PROJECTION_MATRIX[1][1]);
	vec3 eye = CAMERA_POSITION_WORLD;
	float line = VIEWPORT_SIZE.y / 1080.0;
	along = UV.x;
	seed_of = own.z;
	vec3 a;
	vec3 b;
	float strong;
	if (calm > 0.5) {
		// Pointing to the middle, from the corners inwards. Out there no aim, kite or target is ever covered.
		float turn = (floor(own.x * 4.0) + 0.5 + (own.y - 0.5) * 0.62) * 1.5708;
		vec2 out_ = vec2(cos(turn), sin(turn));
		float from = 1.3 - fast * mix(0.12, 0.42, own.z);
		vec3 stretch = vec3(1.0 / abs(PROJECTION_MATRIX[0][0]), 1.0 / zoom, 1.0) * 5.0;
		a = (INV_VIEW_MATRIX * vec4(vec3(out_ * from, -1.0) * stretch, 1.0)).xyz;
		b = (INV_VIEW_MATRIX * vec4(vec3(out_ * 1.6, -1.0) * stretch, 1.0)).xyz;
		strong = step(own.w, FEW) * smoothstep(0.0, 0.35, fast);
	} else {
		vec3 size = vec3(46.0, 34.0, 72.0);
		vec3 at = mod(own.xyz * size - middle, size) - size * 0.5 + middle;
		float far = distance(at, eye);
		vec4 screen = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(at + way * mix(1.5, 4.0, fast), 1.0));
		strong = screen.w > 0.1 ? smoothstep(0.55, 0.9, length(screen.xy / screen.w)) : 0.0; // of its inner tip
		strong *= smoothstep(0.0, 0.12, fast) * smoothstep(5.0, 10.0, far) * smoothstep(38.0, 28.0, far) * step(own.w, 0.12 + 0.48 * fast);
		a = at - way * mix(2.4, 4.2, fast) * mix(0.5, 1.0, strong);
		b = at + way * mix(2.4, 4.2, fast) * mix(0.5, 1.0, strong);
	}
	vec3 p = mix(a, b, UV.x);
	float pixel = max(distance(p, eye), 0.1) * 2.0 / (VIEWPORT_SIZE.y * zoom);
	// Speed adds strokes and length. A stroke is never so thin that only its dark edge would be left.
	wide = mix(3.0, 4.2, strong) * line;
	ink = 1.0 * line;
	vec3 across = normalize(cross(b - a, eye - p) + vec3(1e-5));
	p += across * UV.y * (wide + 1.0) * pixel;
	side = UV.y * (wide + 1.0);
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(p, 1.0));
	if (strong < 0.12) {
		POSITION = vec4(2.0, 2.0, 2.0, 1.0);
	}
}

void fragment() {
	// Pointed at both ends, or only towards the middle where it comes in from outside the picture.
	float inside = wide * min(1.0, 2.2 * mix(1.0 - abs(along * 2.0 - 1.0), along, calm)) - abs(side);
	if (inside < -0.9) {
		discard;
	}
	vec3 body = mix(WHITE, LOW, smoothstep(-0.35, 0.35, side / wide));
	ALBEDO = an_screen(body * mix(vec3(1.0), an_day(), 0.5), AN_WHITE);
	// The end it comes from is lost in the air; with less motion the end towards the middle.
	ALPHA = clamp(inside / 1.6 + 0.45, 0.0, 1.0) * 0.92 * smoothstep(0.0, 0.5, along);
}

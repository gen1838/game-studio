// The painted look's version of look/effects/wake_lines.gdshader: same places, sizes, timing and inputs, other paint.
// No ink: threads of air, light above and blue below, or gold for whoever rides them.
// One stroke of a wake: pointed at both ends, with swells that run slowly back along it. Pale, or gold for whoever rides it.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_always, shadows_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"

uniform float calm = 0.0; // 1: "Less motion"
// What no line may cover: the aim and the other kites. x, y: where on the screen, from its middle, in halves of its height;
// z: how far around it.
uniform vec3 clear[9];
uniform int clears = 0;

const vec3 PALE = vec3(0.97, 0.98, 1.0);
const vec3 GOLD = vec3(1.0, 0.80, 0.28);        // as the rising seeds
const vec3 PALE_LOW = vec3(0.22, 0.41, 0.66); // its lower side: the sky in the air
const vec3 GOLD_LOW = vec3(0.94, 0.58, 0.10);

varying vec3 wp;
varying float behind;     // metres from its front end
varying float side;
varying float long_;
varying float wide;       // metres, half
varying float pixel;      // metres
varying float gold;
varying float low;        // which side is the lower one

void vertex() {
	behind = UV.x;
	long_ = UV2.x;
	gold = COLOR.r;
	vec3 p = VERTEX;
	// It waves a little, more the older the air is.
	p.y += sin(behind * 0.32 - kw_time * 2.2) * 0.35 * smoothstep(4.0, 30.0, behind) * (1.0 - calm);
	vec3 to = CAMERA_POSITION_WORLD - p;
	float far = max(length(to), 0.1);
	pixel = far * 2.0 / (VIEWPORT_SIZE.y * abs(PROJECTION_MATRIX[1][1]));
	// Hardly wider near than far: at most 9 of 1080 pixels in all.
	wide = clamp(mix(0.13, 0.19, gold), mix(2.9, 3.2, gold) * pixel * VIEWPORT_SIZE.y / 1080.0, mix(3.2, 4.5, gold) * pixel * VIEWPORT_SIZE.y / 1080.0);
	// Your own kite is 10 to 13 m from the camera. The line ends behind it, so it never lies over Tam.
	wide *= COLOR.g * smoothstep(14.0, 24.0, far);
	vec3 seen = (VIEW_MATRIX * vec4(p, 1.0)).xyz;
	vec2 place = seen.xy / max(-seen.z, 0.1) * abs(PROJECTION_MATRIX[1][1]);
	for (int i = 0; i < clears; i++) {
		wide *= smoothstep(clear[i].z, clear[i].z * 1.5, distance(place, clear[i].xy));
	}
	vec3 across = normalize(cross(NORMAL, to) + vec3(1e-5));
	low = across.y > 0.0 ? -1.0 : 1.0;
	side = UV.y * (wide + pixel) / max(wide, 0.001);
	wp = p + across * UV.y * (wide + pixel);
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(wp, 1.0));
}

void fragment() {
	if (wide < 0.01) {
		discard;
	}
	float t = behind / max(long_, 0.1);
	float swell = 0.5 + 0.5 * cos((behind - kw_time * 7.0 * (1.0 - calm)) * 0.42);
	float broad = smoothstep(0.0, 0.10, t) * (1.0 - smoothstep(0.45, 1.0, t)) * mix(0.55, 1.0, swell);
	float inside = (broad - abs(side)) * wide / pixel;
	if (inside < -0.8) {
		discard;
	}
	// Round like a thread of air: light above, blue below, soft towards both sides.
	float round_ = side / max(broad, 0.05);
	vec3 body = mix(mix(PALE, GOLD, gold), mix(PALE_LOW, GOLD_LOW, gold), smoothstep(-0.35, 0.45, round_ * low));
	vec4 h = kw_haze(wp, CAMERA_POSITION_WORLD);
	ALBEDO = mix(an_screen(body * mix(vec3(1.0), an_day(), 0.35), AN_WHITE), h.rgb, h.a * 0.5);
	ALPHA = clamp(inside / 1.8 + 0.45, 0.0, 1.0);
}

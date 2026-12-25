// Puffs from a copper pipe: PUFF, puff, pf, and a rest. Each is one drawn cloud of five lobes. Out fast and nearly full
// at once, then slow; after half its life the lobes part, a bite opens from the windward side, and the crumbs shrink away.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_always, shadows_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"
#include "res://look/effects/steam.gdshaderinc"

const float LIFE = 2.4;    // seconds
const float APART = 0.46;  // seconds between the puffs of a beat
const float CARD = 1.7;    // half the card, in radii of the puff: room for lobes that part

varying float t;           // 0 to 1 over its life
varying flat float seed;
varying flat vec3 sun;     // towards the sun, as the card sees it: right, up, to the eye
varying flat float lee;    // which side of the card the wind blows to
varying float radius;

float dice(float n) {
	return fract(sin(n * 91.73 + seed * 47.31) * 4375.85);
}

void vertex() {
	vec3 vent = MODEL_MATRIX[3].xyz;
	float size = length(MODEL_MATRIX[0].xyz);
	float own = INSTANCE_CUSTOM.x;
	float order = floor(INSTANCE_CUSTOM.y * 4.0 + 0.5);
	// The rest is as long as this pipe likes, so that no two pipes beat together.
	float every = mix(2.9, 4.6, INSTANCE_CUSTOM.z) * mix(1.8, 1.0, strength);
	float clock = kw_time * mix(1.0, 0.5, calm) + own * 61.0 - order * APART;
	float turn = floor(clock / every);
	float age = clock - turn * every;
	t = age / LIFE;
	seed = fract(turn * 0.618 + own * 13.7 + order * 0.37);

	float full = size * mix(0.62, 0.36, order * 0.5) * mix(0.7, 1.0, strength) * mix(0.9, 1.12, fract(seed * 5.0));
	radius = full * (0.34 + 0.66 * (1.0 - pow(1.0 - clamp(t * 3.2, 0.0, 1.0), 3.0)) + 0.22 * t);
	// A clear gap first: steam cannot be seen until it cools.
	vec3 p = vent + vec3(0.0, size * (0.35 + mix(2.7, 1.7, calm) * (1.0 - exp(-2.6 * age))), 0.0);
	p += wind * mix(0.8, 0.15, calm) * steam_carried(age, 1.5);

	vec3 to = CAMERA_POSITION_WORLD - p;
	float far = max(length(to), 0.1);
	to /= far;
	vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), to) + vec3(1e-5, 0.0, 0.0));
	vec3 up = cross(to, right);
	// None slaps against the lens.
	radius *= smoothstep(3.0, 10.0, far) * step(t, 1.0);
	wp = p + (right * UV.x + up * UV.y) * radius * CARD;
	sun = vec3(dot(sun_dir, right), dot(sun_dir, up), dot(sun_dir, to));
	lee = dot(wind, right) >= 0.0 ? 1.0 : -1.0;
	scale = steam_scale(far, PROJECTION_MATRIX[1][1], VIEWPORT_SIZE.y);
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(wp, 1.0));
}

void fragment() {
	vec2 p = UV * CARD;
	float part = smoothstep(0.42, 1.0, t);
	float edge = 10.0;
	vec3 round_ = vec3(0.0, 0.0, 1.0);
	for (int i = 0; i < 5; i++) {
		float n = float(i);
		float angle = (n + 0.7 * dice(n)) * 1.2566 + seed * 6.2832;
		vec2 way = vec2(cos(angle), sin(angle) * 0.86);
		vec2 at = i == 0 ? vec2(0.0) : way * (mix(0.46, 0.60, dice(n + 9.0)) + part * mix(0.25, 0.75, dice(n + 5.0)));
		float r = i == 0 ? 0.62 : mix(0.34, 0.50, dice(n + 3.0));
		// One after the other, the middle first.
		float gone = mix(0.62, 0.98, i == 0 ? 0.0 : dice(n + 7.0));
		r *= 1.0 - smoothstep(gone - 0.34, gone + 0.02, t);
		float d = length(p - at) - r;
		if (d < edge) {
			edge = d;
			vec2 off = (p - at) / max(r, 0.01);
			round_ = vec3(off, sqrt(max(1.0 - dot(off, off), 0.0)));
		}
	}
	vec2 bite = vec2(-lee * 1.05, -0.45 + 0.5 * dice(20.0));
	edge = max(edge, smoothstep(0.4, 0.95, t) * 1.25 - 0.05 - length(p - bite));

	float inside = -edge * radius / scale.x;
	if (inside < -0.45) {
		discard;
	}
	vec3 whole = vec3(p, 0.8);
	float lit = smoothstep(0.10, 0.16, dot(normalize(mix(normalize(whole), round_, 0.55)), sun) + 0.12);
	vec4 c = steam_paint(wp, scale.y, inside, lit, CAMERA_POSITION_WORLD);
	ALBEDO = c.rgb;
	ALPHA = c.a;
}

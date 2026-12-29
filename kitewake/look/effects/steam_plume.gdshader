// Smoke and steam in the painted look: look/effects/steam_plume.gdshader without its line, softer at the edge.
// One plume of steam, drawn as one shape on one card that faces the camera: a fat stem in the mouth of its chimney, a chain
// of rounded puffs that grow and lean over with the wind, and at the end of each puff one or two small curls.
// A pipe breathes: three puffs and a rest. A chimney goes on and on.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_always, shadows_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"

uniform vec3 wind = vec3(6.0, 0.0, 1.5); // metres a second
uniform float calm = 0.0;                // 1: "Less motion"

const int PUFFS = 5;        // at most this many at once
const float INK = 1.8;      // pixels at 1080p; houses have 3
const float INK_CAP = 0.1;  // metres
const float INK_UNTIL = 320.0;

varying vec3 wp;
varying vec2 at;                 // metres from the mouth, to the right and up
varying flat vec4 puff[PUFFS];   // where it is, its radius, its age from 0 to 1
varying flat vec4 more;          // size, 0, metres in one pixel, ink in pixels
varying flat vec3 stem;          // radius in the mouth, height, radius at its top
varying flat vec4 sun;           // towards the sun as the card sees it. w: which side the wind blows to
varying flat vec2 number;        // of the newest puff, own

float dice(float n) {
	return fract(sin(n * 91.73 + 4.7) * 4375.85);
}

void vertex() {
	vec3 mouth = MODEL_MATRIX[3].xyz;
	float own = INSTANCE_CUSTOM.x;
	float strength = INSTANCE_CUSTOM.y; // of its spring
	float pipe = INSTANCE_CUSTOM.w;
	vec3 to = CAMERA_POSITION_WORLD - mouth;
	float far = max(length(to), 0.1);
	to /= far;
	vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), to) + vec3(1e-5, 0.0, 0.0));
	vec3 up = cross(to, right);
	// Seen from afar it is drawn larger, or nobody would see that there is any. A machine has twice the steam of a stove.
	float size = length(MODEL_MATRIX[0].xyz) * mix(1.45, 2.1, pipe) * mix(0.72, 1.0, strength) * (1.0 + 0.5 * smoothstep(80.0, 240.0, far));
	size *= smoothstep(3.0, 11.0, far); // none slaps against the lens

	float every = mix(0.95, 1.15, INSTANCE_CUSTOM.z) * mix(1.25, 1.0, strength) * mix(1.0, 0.72, pipe);
	float life = mix(3.7, 3.3, pipe);
	float clock = kw_time * mix(1.0, 0.4, calm) + own * 61.0;
	float newest = floor(clock / every);
	vec3 blown = wind * 0.42 * sqrt(size) * mix(1.0, 0.4, calm);
	vec2 least = vec2(0.0);
	vec2 most = vec2(0.0);
	float fresh = 0.0;
	for (int i = 0; i < PUFFS; i++) {
		float n = newest - float(i);
		float age = clock - n * every;
		// The fourth of a pipe is left out, and that is its rest.
		float is = (pipe > 0.5 && mod(n, 4.0) > 2.5) || age > life ? 0.0 : 1.0;
		vec3 p = vec3(0.0, size * (0.3 + 3.5 * (1.0 - exp(-0.62 * age))), 0.0);
		p += blown * (age - (1.0 - exp(-0.8 * age)) / 0.8);
		p += up * size * 0.22 * (dice(n + own * 17.0) - 0.5) * smoothstep(0.4, 1.5, age);
		float r = size * mix(0.40, 1.12, 1.0 - exp(-1.05 * age)) * mix(0.82, 1.1, dice(n * 1.7 + own * 31.0));
		puff[i] = vec4(dot(p, right), dot(p, up), r * is, age / life);
		vec2 q = puff[i].xy;
		least = min(least, q - r * 1.7);
		most = max(most, q + r * 1.7);
		fresh = max(fresh, is * (1.0 - smoothstep(0.2, 1.3, age)));
	}
	stem = size * vec3(mix(0.35, 0.17, pipe), mix(0.75, mix(0.3, 0.9, fresh), pipe) * up.y, mix(0.38, mix(0.2, 0.42, fresh), pipe));
	more = vec4(size, 0.0, far * 2.0 / (VIEWPORT_SIZE.y * abs(PROJECTION_MATRIX[1][1])), 0.0);
	more.w = 2.0 * an_wide(far, PROJECTION_MATRIX[1][1], INK, INK_CAP, INK_UNTIL) / more.z;
	number = vec2(newest, own);
	sun = vec4(dot(sun_dir, right), dot(sun_dir, up), dot(sun_dir, to), dot(wind, right) >= 0.0 ? 1.0 : -1.0);
	least = min(least, vec2(-size, -size * 0.5));
	most = max(most, vec2(size));
	at = mix(least, most, UV * 0.5 + 0.5);
	wp = mouth + right * at.x + up * at.y;
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(wp, 1.0));
}

// Joins two shapes, with a soft inner corner.
float join(float a, float b, float soft) {
	float h = max(soft - abs(a - b), 0.0) / max(soft, 0.0001);
	return min(a, b) - h * h * soft * 0.25;
}

// A curl: a line that winds in on itself, thick in the middle. `r`: its radius. `long_`: how much of a turn it still has.
float curl(vec2 p, float r, float thick, float long_) {
	float a = atan(p.y, p.x) / 6.2832 + 0.5; // 0 to 1 from the left, against the clock
	float s = clamp(a / long_, 0.0, 1.0);
	float rr = r * mix(1.0, 0.5, s * long_ / 0.8);
	float w = thick * (0.3 + 0.7 * sin(3.1416 * s));
	float b = (s * long_ - 0.5) * 6.2832;
	return a <= long_ ? abs(length(p) - rr) - w : length(p - vec2(cos(b), sin(b)) * rr) - w;
}

// How far `p` is outside the whole plume, in metres. Below 0 it is inside.
float plume(vec2 p) {
	float size = more.x;
	// The stem comes from inside the mouth and gets wider at once.
	float s = clamp((p.y + size * 0.15) / (stem.y + size * 0.15), 0.0, 1.0);
	float edge = length(p - vec2(0.0, mix(-size * 0.15, stem.y, s))) - mix(stem.x, stem.z, smoothstep(0.1, 0.8, s));
	float curls = 1e4;
	for (int i = 0; i < PUFFS; i++) {
		vec4 c = puff[i];
		if (c.z <= 0.0) {
			continue;
		}
		float n = number.x - float(i) + number.y * 57.0;
		// Its neck: it hangs on the stem until it pinches off. No thread is left.
		float neck = stem.z * (1.1 - 1.3 * smoothstep(0.08, 0.36, c.w));
		if (neck > 0.0) {
			vec2 way = c.xy - vec2(0.0, stem.y);
			vec2 q = p - vec2(0.0, stem.y);
			q -= way * clamp(dot(q, way) / max(dot(way, way), 0.0001), 0.0, 1.0);
			edge = join(edge, length(q) - neck, size * 0.12);
		}
		float r = c.z * (1.0 - smoothstep(0.62, 0.80, c.w));
		if (r > 0.01) {
			vec2 q = p - c.xy;
			float own = length(q) - r * 0.74;
			for (int k = 0; k < 5; k++) {
				float f = float(k);
				float angle = (f + 0.55 * dice(n + f * 3.1)) * 1.2566 + dice(n) * 6.2832 - sun.w * c.w * 0.9;
				own = min(own, length(q - vec2(cos(angle), sin(angle) * 0.88) * r * 0.56) - r * mix(0.40, 0.56, dice(n + f * 5.3)));
			}
			edge = join(edge, own, size * 0.10);
		}
		// What is left of it: one or two curls, which were inside it all the time. They unwind from their thick end.
		float line = c.z * 0.18 * smoothstep(0.56, 0.72, c.w) * (1.0 - smoothstep(0.88, 1.0, c.w));
		if (line > 0.0) {
			float open = smoothstep(0.6, 1.0, c.w);
			for (int k = 0; k < 2; k++) {
				float f = float(k);
				if (k == 1 && dice(n + 8.0) < 0.4) {
					break;
				}
				vec2 l = p - c.xy - vec2(sun.w * (0.42 - f * 0.95) * (1.0 + 0.4 * open), 0.22 - f * 0.5) * c.z;
				l.x *= sun.w * (1.0 - 2.0 * f);
				curls = min(curls, curl(l, c.z * mix(0.44, 0.34, f), line, mix(0.8, 0.22, open)));
			}
		}
	}
	return min(edge, curls);
}

void fragment() {
	if (more.x < 0.05) {
		discard;
	}
	float edge = plume(at);
	float inside = -edge / more.z;
	if (inside < -0.45) {
		discard;
	}
	// The underside is always the dark one, also with the sun behind the camera. Shade is what the same shape, moved
	// towards the light, does not cover: one clean step that follows every round.
	vec2 light = normalize(sun.xy + vec2(0.0, 0.6));
	float lit = clamp(0.5 - plume(at - light * more.x * 0.26) / more.z, 0.0, 1.0);
	// Whiter than the clouds of this hour, which take more of the sun's colour.
	vec3 white = mix(cloud_lit.rgb, vec3(max(cloud_lit.r, max(cloud_lit.g, cloud_lit.b))), 0.6);
	vec3 grey = mix(cloud_mid.rgb, cloud_lit.rgb, 0.3);
	vec3 body = mix(grey, white, lit);
	// The line only where it is in shade, running out to nothing towards the light.
	vec2 out_ = vec2(dFdx(edge), -dFdy(edge));
	body = mix(mix(cloud_mid.rgb, cloud_low.rgb, 0.25), white, smoothstep(-0.55, 0.55, -plume(at - light * more.x * 0.34) / more.x));
	float ink = 0.0 * more.w * smoothstep(-0.05, 0.45, -dot(normalize(out_ + vec2(1e-6)), light));
	vec3 line = mix(an_ink(grey), grey, 0.35);
	body = mix(body, line, (1.0 - smoothstep(ink - 0.5, ink + 0.5, inside)) * clamp(ink, 0.0, 1.0));
	vec4 h = kw_haze(wp, CAMERA_POSITION_WORLD);
	ALBEDO = mix(an_screen(body, AN_WHITE), h.rgb, h.a);
	ALPHA = smoothstep(0.0, 0.42, -edge / more.x) * mix(0.92, 0.45, clamp(at.y / (more.x * 4.0), 0.0, 1.0));
}

// Shared by every material: one haze, one light curve, one cloud colour.
#include "res://look/keep.gdshaderinc"
#include "res://look/soft/soft_inside.gdshaderinc"
global uniform sampler2D nz : repeat_enable, filter_linear_mipmap_anisotropic;
global uniform vec3 sun_dir;
global uniform vec4 haze_col : source_color;
global uniform vec4 haze_sun : source_color;
global uniform vec4 haze_k; // start m, density per m, low haze height m, maximum
global uniform vec2 shape_k; // inside cloud: how much thinner the haze is for land, and how far inside (0 to 1)
global uniform float soft_inside; // 1 inside a cloud, 0 outside
global uniform vec4 kite_at; // the player's kite: x, y, z, and the angle of its wing; far below everything when there is none
global uniform vec4 kite_2; // the same for the nearest other kite
global uniform vec2 kite_stands; // 1 where that kite stands on a deck: the player's, the other
global uniform float kite_size; // KiteMesh.SIZE
global uniform float cloud_y;
global uniform float kw_time; // seconds of game time, set by the game, never by the clock
global uniform vec4 cloud_lit : source_color;
global uniform vec4 cloud_mid : source_color;
global uniform vec4 cloud_low : source_color;
global uniform vec4 bounce : source_color;
global uniform sampler2D bl : repeat_enable, filter_linear_mipmap_anisotropic;

vec4 kw_raw_haze(vec3 wp, vec3 cam) {
	vec3 d = wp - cam;
	float L = length(d);
	vec3 v = d / max(L, 0.001);
	float low = exp(-max(wp.y - cloud_y, 0.0) / haze_k.z);
	float a = 1.0 - exp(-max(L - haze_k.x, 0.0) * haze_k.y * (1.0 + 1.5 * low));
	float s = pow(max(dot(v, sun_dir), 0.0), 5.0);
	return vec4(mix(haze_col.rgb, haze_sun.rgb, s) * so_billow(nz, v, soft_inside), min(a, haze_k.w));
}
vec4 kw_haze(vec3 wp, vec3 cam) { // ready for the screen
	vec4 h = kw_raw_haze(wp, cam);
	return vec4(an_keep(h.rgb), h.a);
}
// Haze for land and what stands on it. Inside cloud its colours go as fast as everything else, but it stays a
// dark shape for longer, so that a pilot sees the rock in time to slip away from it.
vec4 kw_land(vec3 wp, vec3 cam) {
	vec4 h = kw_raw_haze(wp, cam);
	if (shape_k.y <= 0.0) return vec4(an_keep(h.rgb), h.a);
	float L = max(length(wp - cam) - haze_k.x, 0.0);
	float gone = min(1.0 - exp(-L * haze_k.y * shape_k.x), haze_k.w);
	float dark = h.a * shape_k.y;
	// From plain haze to that shape without a step: at 0 it is what the line above returns.
	float a = mix(h.a, 1.0 - (1.0 - dark) * (1.0 - gone), shape_k.y);
	vec3 shape = h.rgb * vec3(0.42, 0.46, 0.55);
	vec3 whole = mix(h.rgb * h.a, shape * dark * (1.0 - gone) + h.rgb * gone, shape_k.y);
	return vec4(an_keep(whole / max(a, 0.001)), a);
}
float kw_tri(vec3 p, vec3 n, float s) {
	vec3 w = pow(abs(n), vec3(4.0));
	w /= (w.x + w.y + w.z);
	return texture(nz, p.zy * s).r * w.x + texture(nz, p.xz * s).r * w.y + texture(nz, p.xy * s).r * w.z;
}
// The white of a slim bank close by. It goes by the direction you look in (v: to the eye) and by nothing else, so that
// its body and its heaps are one. clean: that white, and how much of it.
vec3 kw_white(vec3 v, vec4 clean) {
	float drift = kw_tri(v, v, 0.21) * 0.65 + kw_tri(v, v, 0.6) * 0.35;
	float k = clamp(smoothstep(0.25, 0.7, drift) - 0.35 * v.y, 0.0, 1.0);
	return mix(mix(cloud_mid.rgb, cloud_lit.rgb, 0.55 + 0.45 * k), clean.rgb * mix(0.82, 1.0, k), clean.a);
}

// A kite's shadow, thrown straight ahead of it and never to a side, as if the sun stood behind the player. The
// camera would not see a shadow straight below before the last three metres. It meets the kite at touch-down,
// where the pilot's body adds a small dark spot round the feet.
const float KITE_LEAN = 3.0;
const float KITE_DECK = 1.5; // metres from a kite that stands to the deck: KiteMesh.DECK
float kw_beneath(vec4 kite, float stands, vec3 wp, float up) {
	float high = kite.y - wp.y;
	if (high < -1.0 || high > 45.0) return 1.0;
	vec2 d = wp.xz - kite.xz;
	vec2 wing = vec2(d.x * cos(kite.w) + d.y * sin(kite.w), d.y * cos(kite.w) - d.x * sin(kite.w));
	float feet = stands * smoothstep(1.0, 0.35, length((wing - vec2(0.0, 0.25)) / vec2(0.62, 0.75)));
	wing.y += KITE_LEAN * max(high - KITE_DECK, 0.0);
	if (dot(wing, wing) > 100.0) return 1.0;
	float far = clamp(high / 45.0, 0.0, 1.0);
	float off = length(wing / (vec2(3.4, 1.5) * kite_size));
	float dark = 0.66 * (1.0 - sqrt(far)) * smoothstep(1.15 + far * 0.7, 0.75 - far * 0.65, off);
	return 1.0 - max(dark, 0.72 * feet) * smoothstep(0.3, 0.7, max(up, stands)); // on a deck the planks' edges too
}
float kw_under(vec3 wp, float up) {
	return min(kw_beneath(kite_at, kite_stands.x, wp, up), kw_beneath(kite_2, kite_stands.y, wp, up));
}

#define KW_LAND(h) { float kw_s = (1.0 - (h).a) * kw_under(wp, normalize(wn).y); ALBEDO *= kw_s; EMISSION = EMISSION * kw_s + (h).rgb * (h).a; }

// Written out by hand (not FOG) so Compatibility and Forward+ give the same picture.
#define KW_FINISH(h) { ALBEDO *= 1.0 - (h).a; EMISSION = EMISSION * (1.0 - (h).a) + (h).rgb * (h).a; }

// A soft curl from a chimney: one band that sways as it goes with the wind. Its width carries the beat of the fire below.
// Further out the thin places give way, and what is left are drops that get smaller until nothing is there.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_always, shadows_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"
#include "res://look/effects/steam.gdshaderinc"

const float LIFE = 4.6; // seconds from the chimney to nothing

varying float along;    // 0 at the chimney, 1 where it has gone
varying float side;
varying float born;     // the second in which this bit left the chimney
varying float wide;
varying flat vec4 own;
varying vec3 across;
varying vec3 to_eye;

vec3 path(vec3 vent, float size, float age, float clock, float turn) {
	vec3 p = vent + vec3(0.0, size * (0.1 + mix(3.1, 2.0, calm) * (1.0 - exp(-0.95 * age))), 0.0);
	p += wind * mix(0.52, 0.2, calm) * steam_carried(age, 0.8);
	// The wave travels with the steam, because each bit keeps the way it was pushed when it left.
	float wave = (clock - age) * 3.3 + turn * 6.2832;
	vec3 aside = normalize(vec3(-wind.z, 0.0, wind.x) + vec3(1e-4));
	float sway = size * 0.62 * smoothstep(0.1, 2.2, age) * mix(1.0, 0.55, calm);
	return p + (vec3(0.0, 0.8, 0.0) * sin(wave) + aside * cos(wave)) * sway;
}

void vertex() {
	vec3 vent = MODEL_MATRIX[3].xyz;
	float size = length(MODEL_MATRIX[0].xyz);
	own = INSTANCE_CUSTOM;
	along = UV.x;
	side = UV.y;
	float clock = kw_time * mix(1.0, 0.3, calm) + own.x * 61.0;
	float age = along * LIFE;
	born = clock - age;
	vec3 p = path(vent, size, age, clock, own.w);
	vec3 way = path(vent, size, age + 0.06, clock, own.w) - path(vent, size, age - 0.06, clock, own.w);
	vec3 to = CAMERA_POSITION_WORLD - p;
	float far = max(length(to), 0.1);
	to_eye = to / far;
	across = normalize(cross(way, to_eye) + vec3(1e-5));
	wide = size * mix(0.34, 0.66, smoothstep(0.0, 0.4, along)) * mix(0.75, 1.0, strength) * smoothstep(3.0, 10.0, far);
	scale = steam_scale(far, PROJECTION_MATRIX[1][1], VIEWPORT_SIZE.y);
	// A little room for the soft pixel at the edge.
	wp = p + across * side * (wide + scale.x);
	side *= (wide + scale.x) / max(wide, 0.001);
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(wp, 1.0));
}

void fragment() {
	float every = mix(1.25, 1.75, own.z);
	float beat = 0.5 + 0.5 * cos(born / every * 6.2832 + sin(born * 0.9) * 0.8);
	// How much is there: full at the beat, thin between, less and less on the way. Below 0 there is a gap.
	float there = 0.34 + 0.66 * beat - smoothstep(0.28, 1.0, along) * 1.04 - (1.0 - strength) * 0.3;
	there = min(there, along * 14.0 - 0.1);
	float half_ = there > 0.0 ? sqrt(there) : there * 6.0;
	float edge = abs(side) - half_;
	float inside = -edge / max(length(vec2(dFdx(edge), dFdy(edge))), 1e-5);
	if (inside < -0.45 || there < -0.2 || wide < 0.01) {
		discard;
	}
	float off = clamp(side / max(half_, 0.05), -1.0, 1.0);
	vec3 round_ = normalize(across) * off + normalize(to_eye) * sqrt(1.0 - off * off);
	float lit = smoothstep(0.10, 0.16, dot(round_, sun_dir) + 0.12);
	vec4 c = steam_paint(wp, scale.y, inside, lit, CAMERA_POSITION_WORLD);
	ALBEDO = c.rgb;
	ALPHA = c.a;
}

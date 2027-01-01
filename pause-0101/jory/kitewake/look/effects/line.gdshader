// The thrown line: a rope with a hook at its end, light above and shaded below, each with a thin line of its own deep colour. UV2.x: 0 the rope, 1 the hook.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"

uniform vec3 rope[17];     // places in the world, from the hand to the hook
uniform vec4 cord : source_color = vec4(0.93, 0.85, 0.68, 1.0);
uniform vec4 iron : source_color = vec4(0.45, 0.47, 0.52, 1.0);
const vec3 CORD_LINE = vec3(0.42, 0.24, 0.13);
const vec3 IRON_LINE = vec3(0.17, 0.21, 0.32);

uniform bool hooked = true; // false: tied to what hangs there, with no hook to be seen

varying flat float part;
varying vec2 spot;   // the rope: metres along it and pixels aside; the hook: its own card, -1 to 1
varying float half_; // of the rope, in pixels

void vertex() {
	part = UV2.x;
	float zoom = abs(PROJECTION_MATRIX[1][1]);
	vec3 p;
	if (part < 0.5) {
		int i = int(UV.x + 0.5);
		p = rope[i];
		vec3 way = rope[min(i + 1, 16)] - rope[max(i - 1, 0)] + vec3(0.0, 1e-4, 0.0);
		float pixel = max(distance(p, CAMERA_POSITION_WORLD), 0.1) * 2.0 / (1080.0 * zoom);
		half_ = max(0.07 / pixel, 3.6);
		vec3 aside = normalize(cross(way, p - CAMERA_POSITION_WORLD) + vec3(1e-5));
		p += aside * UV.y * (half_ + 1.0) * pixel;
		spot = vec2(UV2.y * distance(rope[0], rope[16]), UV.y * (half_ + 1.0));
	} else {
		vec3 way = normalize(rope[16] - rope[14] + vec3(0.0, 0.0, 1e-4));
		float pixel = max(distance(rope[16], CAMERA_POSITION_WORLD), 0.1) * 2.0 / (1080.0 * zoom);
		float size = hooked ? max(0.55, 17.0 * pixel) : 0.0;
		vec3 aside = normalize(cross(way, rope[16] - CAMERA_POSITION_WORLD) + vec3(1e-5));
		p = rope[16] + (way * (UV.y + 0.75) + aside * UV.x) * size;
		spot = UV;
		half_ = size / pixel;
	}
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(p, 1.0));
}

// Distance to a hook: a shaft, then three quarters of a circle that ends in a point.
float hook_at(vec2 p) {
	float shaft = length(vec2(p.x, p.y - clamp(p.y, -0.75, 0.10))) - 0.13;
	vec2 q = p - vec2(0.33, 0.25);
	float a = atan(q.y, -q.x);              // 0 at the shaft, grows round the bend
	float along = clamp(a / 3.6, 0.0, 1.0);
	float bend = a > -0.2 ? abs(length(q) - 0.33) - mix(0.14, 0.06, along) : 1.0;
	return min(shaft, bend);
}

void fragment() {
	float inside;
	vec3 c;
	float line = 1.3;
	vec3 edge;
	if (part < 0.5) {
		inside = half_ - abs(spot.y);
		// The twist of the rope, seen near by only.
		float twist = step(0.5, fract(spot.x * 5.0 + spot.y / half_ * 0.35));
		float low = smoothstep(-0.2, 0.8, spot.y / half_);
		c = mix(cord.rgb, cord.rgb * an_shade(cord.rgb), max(twist * 0.6 * step(5.0, half_), low * 0.8));
		line = min(1.3, half_ * 0.36);
		edge = CORD_LINE;
	} else {
		inside = -hook_at(spot) * half_;
		c = mix(iron.rgb * 1.25, iron.rgb * 0.85, smoothstep(-0.4, 0.5, spot.x));
		edge = IRON_LINE;
	}
	if (inside < -0.45) {
		discard;
	}
	c = mix(edge, c, smoothstep(line - 0.5, line + 0.5, inside));
	ALBEDO = an_screen(c * mix(vec3(1.0), an_day(), 0.8), AN_WHITE);
	ALPHA = clamp(inside + 0.5, 0.0, 1.0);
}

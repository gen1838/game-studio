// The painted look's version of look/effects/marks.gdshader: same places, sizes, timing and inputs, other paint.
// Coloured lines instead of ink; dust and splashes are soft.
// Short-lived marks in the look's ink, all in one draw: stars, scraps of cloth, puffs, and the strokes round an
// open rival. Each copy is a card that faces the camera; its shape is drawn here. Ink is as wide as on the kites.
// INSTANCE_CUSTOM: kind, a number of its own 0..1, how far its life has gone 0..1, turn in radians.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;

#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"

const float STAR = 0.0;
const float SCRAP = 1.0;
const float PUFF = 2.0;
const float OPEN = 3.0;
const float GLINT = 4.0;

uniform vec4 pale : source_color = vec4(1.0, 0.985, 0.94, 1.0);
uniform vec4 ink : source_color = vec4(0.13, 0.11, 0.13, 1.0); // not used here
uniform float ink_px = 2.4;
const vec3 AIR_LINE = vec3(0.25, 0.40, 0.60);

varying flat vec4 mark;
varying flat vec3 mark_paint;

void vertex() {
	mark = INSTANCE_CUSTOM;
	mark_paint = COLOR.rgb;
	vec3 home = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0)).xyz;
	float size = length(MODEL_MATRIX[0].xyz);
	float far = max(-home.z, 0.05);
	float metres = far * 2.0 / (1080.0 * abs(PROJECTION_MATRIX[1][1]));
	// Never so small that only ink is left.
	float least = mark.x == OPEN ? 62.0 : (mark.x == STAR ? 23.0 : mark.x == GLINT ? 64.0 : (mark.x == SCRAP ? 6.0 : 5.0));
	size = max(size, least * metres);
	if (mark.x == OPEN) {
		// Near, the strokes would fill the view.
		size = min(size, 270.0 * metres);
	} else {
		// Nothing hangs before the camera or covers the player's own kite from close by.
		size *= smoothstep(2.0, 6.0, far);
	}
	// A star lies before the cloth it hits.
	home *= mark.x == STAR ? 1.0 - min(1.5 / far, 0.3) : 1.0;
	POSITION = PROJECTION_MATRIX * vec4(home + vec3(UV * size, 0.0), 1.0);
}

float dice(float seed) {
	return fract(sin(seed * 91.7) * 4375.5);
}

void fragment() {
	// `one`: how many pixels of a picture 1080 high one unit of the card is.
	float one = 1.0 / max(length(vec2(dFdx(UV.x), dFdy(UV.x))), 0.0001) * 1080.0 / VIEWPORT_SIZE.y;
	float kind = mark.x;
	float own = mark.y;
	float life = mark.z;
	vec2 p = UV;
	p = mat2(vec2(cos(mark.w), sin(mark.w)), vec2(-sin(mark.w), cos(mark.w))) * p;
	float inside = -1.0;         // of the card's size, in from the edge
	vec3 paint = mark_paint;
	float line = ink_px;
	vec3 edge_ = vec3(0.0);
	float feather = 0.5; // pixels
	float strong = 1.0;
	float thin = 9.0; // most ink, so that a narrow stroke keeps a light core before dark rock

	if (kind == STAR) {
		float turn = atan(p.y, p.x) / TAU * 7.0 + 7.0;
		float number = mod(floor(turn), 7.0);
		float up = 1.0 - abs(fract(turn) * 2.0 - 1.0);
		float reach = mix(0.40, mix(0.72, 0.97, dice(number + own * 13.0)), pow(up, 1.6));
		inside = (reach - length(p)) * 0.55;
		// It opens from the middle: only a ring of points is left at the end.
		inside = min(inside, (length(p) - smoothstep(0.45, 1.0, life) * 0.8) * (life > 0.45 ? 1.0 : 9.0));
		paint = mix(pale.rgb, mark_paint, smoothstep(reach * 0.30, reach * 0.72, length(p)));
		edge_ = vec3(0.86, 0.42, 0.10);
		thin = 1.5;
	} else if (kind == SCRAP) {
		// A torn piece that turns over: it gets narrow, then shows its other, darker side.
		float over = cos(life * 19.0 + own * TAU);
		vec2 q = vec2(p.x / max(abs(over), 0.3), p.y);
		float torn = 0.09 * sin(q.x * 4.6 + own * 40.0);
		vec2 room = vec2(0.72 - 0.22 * q.y, 0.52 + torn) - abs(q);
		inside = min(room.x * max(abs(over), 0.3), room.y) * smoothstep(1.0, 0.75, life) - (1.0 - smoothstep(1.0, 0.75, life)) * 0.4;
		paint = over > 0.0 ? mark_paint : mark_paint * an_shade(mark_paint);
		edge_ = mark_paint * vec3(0.55, 0.47, 0.47);
		thin = 1.2;
	} else if (kind == GLINT) {
		// Four long points, opening and closing once.
		float open_ = smoothstep(0.0, 0.25, life) * smoothstep(1.0, 0.45, life);
		vec2 q = abs(p) / max(open_, 0.05);
		inside = (0.95 - pow(pow(q.x + 1e-4, 0.55) + pow(q.y + 1e-4, 0.55), 1.818)) * open_ * 0.35;
		paint = pale.rgb;
		thin = 1.0;
		edge_ = AIR_LINE;
	} else if (kind == PUFF) {
		// Round balls that swell; then the air eats them from above until a thin crescent is left. Never see-through.
		float swell = 1.0 - pow(1.0 - min(life * 2.2, 1.0), 2.0);
		float gone = smoothstep(0.35, 1.0, life);
		float shade = -1.0;
		for (int i = 0; i < 5; i++) {
			float a = float(i) / 5.0 * TAU + own * 9.0;
			vec2 at = i == 0 ? vec2(0.0, 0.08) : vec2(cos(a), sin(a) * 0.6) * 0.42 * swell;
			float r = (i == 0 ? 0.44 : mix(0.26, 0.38, dice(own * 7.0 + float(i)))) * mix(0.5, 1.0, swell);
			r -= gone * 0.10;
			inside = max(inside, r - length(p - at));
			shade = max(shade, r - length(p - at - vec2(0.10, 0.15)));
		}
		vec2 bite = p - vec2((own - 0.5) * 0.9, 0.62);
		inside = min(inside, length(bite) + 0.05 * sin(atan(bite.x, bite.y) * 5.0 + own * 30.0) - gone * 1.5 + 0.10);
		// Dust and cloud: round light, no line, an edge that is lost in the air.
		paint = mix(mark_paint * vec3(0.56, 0.69, 0.86), mark_paint, smoothstep(-0.10, 0.12, shade));
		feather = max(0.055 * one, 0.8);
		strong = 0.95;
		thin = 0.0;
	} else {
		// Strokes that point at him from all round, long and short, the thick end outside. `life` 0..1: they close in.
		float turn = atan(p.y, p.x) / TAU * 9.0 + 9.75;
		float number = mod(floor(turn), 9.0);
		float lean = (dice(number + 1.0) - 0.5) * 0.30;
		float aside = (fract(turn) - 0.5 + lean) / 9.0 * TAU * length(p);
		float from = 0.50 + 0.10 * dice(number + 3.0) + (1.0 - life) * 0.36;
		float to = 0.80 + 0.19 * dice(number * 2.0 + 8.0);
		float along = (length(p) - from) / 0.42;
		// Close up they stay slim: he is what counts, not they.
		float half_ = min(0.092, 12.0 / one) * min(along, 1.0);
		inside = min(min(half_ - abs(aside), to - length(p)), along);
		thin = max(half_ * one * 0.42, 0.5);
		paint = pale.rgb;
		line = ink_px;
		edge_ = AIR_LINE;
	}

	// Small and far, the ink gets thinner so that the light inside survives on a dark ground.
	line = min(line, max(one * (kind == OPEN ? 0.034 : (kind == STAR ? 0.055 : 0.12)), 1.0));
	line = min(line, thin);
	inside *= one;
	if (inside < -feather * 0.9) {
		discard;
	}
	vec3 c = kind == PUFF ? paint : mix(edge_, paint, smoothstep(line - 0.7, line + 0.7, inside));
	ALBEDO = an_screen(c * mix(vec3(1.0), an_day(), kind == PUFF || kind == SCRAP ? 1.0 : 0.0), AN_WHITE);
	ALPHA = clamp(inside / (2.0 * feather) + 0.5, 0.0, 1.0) * strong;
}

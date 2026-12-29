// The fire in Ladle's furnace, in one draw: coals that cool, and flames from deep orange outside to straw inside, that run into each other.
// Never red: red means danger. UV2.x: 0 a face of a coal, 1 the card with the flames.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;

#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"

uniform vec4 outer : source_color = vec4(0.93, 0.55, 0.20, 1.0);
uniform vec4 middle : source_color = vec4(0.97, 0.76, 0.36, 1.0);
uniform vec4 heart : source_color = vec4(1.0, 0.93, 0.70, 1.0);
uniform vec4 edge : source_color = vec4(0.80, 0.36, 0.10, 1.0); // the outermost, thinnest part of a flame
uniform vec4 crust : source_color = vec4(0.33, 0.17, 0.12, 1.0); // where two coals meet
uniform vec4 ash : source_color = vec4(0.46, 0.43, 0.41, 1.0);
uniform vec4 coal : source_color = vec4(0.27, 0.21, 0.19, 1.0);
// 1 burns, 0 no flame.
uniform float flames = 1.0;
// 1 the coals glow, 0 they are cold.
uniform float glow = 1.0;
uniform float calm = 0.0;

const float HIGH = 4.9;     // of the card, metres
const float WIDE = 2.35;    // half of it: the mouth

varying flat float part;
varying flat float lump;
varying vec2 spot;

void vertex() {
	part = UV2.x;
	lump = UV2.y;
	spot = UV;
	if (part > 0.5) {
		// It turns a little towards you, so that it never looks like a board from the side.
		vec3 eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz - vec3(0.0, 0.0, VERTEX.z);
		float turn = clamp(atan(eye.x, max(eye.z, 0.01)), -0.28, 0.28);
		VERTEX = vec3(VERTEX.x * cos(turn), VERTEX.y, VERTEX.z - VERTEX.x * sin(turn));
	}
}

// The air comes in puffs, one from each lung of the bellows: two in 5 seconds.
float draught() {
	return 0.5 + 0.5 * sin(kw_time * 2.5133 - 1.2);
}

// How far inside a tongue of fire `p` lies, in metres. Its foot is at `at`, round below, drawn out to a bent point.
float tongue(vec2 p, vec2 at, float high, float wide) {
	float v = (p.y - at.y) / high;
	float body = v < 0.24 ? sqrt(max(1.0 - pow((0.24 - v) / 0.34, 2.0), 0.0)) : pow(max(1.0 - (v - 0.24) / 0.76, 0.0), 0.85);
	float side = body * wide * 0.5 - abs(p.x - at.x);
	return min(side * 0.85, min((v + 0.10) * high, (1.0 - v) * high * 0.6));
}

// `size` 1 is the outer flame; the ones inside it are smaller and stand on the same feet.
float blaze(vec2 p, float when, float size) {
	float up = clamp(p.y / HIGH, 0.0, 1.0);
	// The whole fire leans and snakes, more the higher, and the snake climbs.
	p.x += (sin(p.y * 1.9 - when * 5.2) * 0.30 + sin(p.y * 3.7 - when * 7.7 + 1.0) * 0.11) * up * mix(1.0, 0.35, calm);
	float strength = flames * (0.82 + 0.24 * draught());
	float found = -9.0;
	for (int i = 0; i < 6; i++) {
		float n = float(i);
		float at = -1.62 + n * 0.65 + 0.10 * sin(when * 1.3 + n * 2.4);
		float tall = (i == 2 ? 4.3 : (i == 3 ? 3.5 : (i == 1 ? 2.9 : (i == 4 ? 2.7 : 1.7))));
		tall *= 0.84 + 0.16 * sin(when * (3.1 + n * 0.45) + n * 4.1);
		float wide = i == 2 || i == 3 ? 1.55 : 1.15;
		// A small fire keeps some tongues only.
		float has = clamp(strength * 3.0 - abs(n - 2.4) * 0.62, 0.0, 1.0);
		float now = tall * mix(0.35, 1.0, min(strength, 1.0)) * has * size;
		if (now > 0.12) {
			found = max(found, tongue(p, vec2(at, 0.30), now, wide * mix(0.55, 1.0, has) * mix(0.45, 1.0, size)));
		}
	}
	// Licks that tear off the tips and are gone at the top.
	for (int i = 0; i < 3; i++) {
		float n = float(i);
		float age = fract(when * 0.62 + n * 0.37);
		float r = 0.24 * (1.0 - age) * smoothstep(0.35, 0.8, strength) * (size - 0.25);
		vec2 at = vec2(-0.75 + n * 0.72, mix(2.5, 4.5, age) - abs(n - 1.0) * 0.5);
		if (r > 0.02) {
			vec2 q = p - at;
			found = max(found, r - length(vec2(q.x * 1.5, q.y * (q.y > 0.0 ? 0.62 : 1.1))));
		}
	}
	return found;
}

void fragment() {
	float shown = 1080.0 / VIEWPORT_SIZE.y;
	vec3 c;
	if (part < 0.5) {
		float rim = (1.0 - max(abs(spot.x), abs(spot.y))) / max(fwidth(max(abs(spot.x), abs(spot.y))), 0.0001) * shown;
		// Each coal glows in its own slow time, brighter with each breath of the bellows.
		float own = fract(lump * 0.618);
		float hot = glow * (0.62 + 0.22 * sin(kw_time * 0.9 + lump * 2.1) * (1.0 - calm) + 0.25 * draught() * flames);
		hot *= own > 0.4 ? 1.0 : 0.6;
		vec3 cold = mix(coal.rgb, ash.rgb, (1.0 - glow) * (0.35 + 0.4 * own));
		cold *= NORMAL.y > 0.5 ? 1.15 : 0.86;
		// Dark crust in the middle of each face, the heat shows at the cracks. The edge is bent, not ruled.
		float out_there = max(abs(spot.x), abs(spot.y)) + 0.10 * sin(spot.x * 3.1 + lump) * sin(spot.y * 2.7 + lump * 1.7);
		c = cold;
		c = mix(c, outer.rgb, smoothstep(-0.12, 0.08, out_there - 1.12 + hot * 0.62));
		c = mix(c, middle.rgb, smoothstep(-0.10, 0.08, out_there - 1.16 + hot * 0.36));
		c = mix(mix(crust.rgb, vec3(0.16, 0.13, 0.13), 1.0 - glow), c, smoothstep(0.3, 1.8, rim));
	} else {
		if (flames < 0.02) {
			discard;
		}
		// Drawn like film: twelve pictures a second, with less motion a slow one.
		float when = calm > 0.5 ? kw_time * 0.22 : floor(kw_time * 12.0) / 12.0;
		vec2 p = vec2(spot.x * WIDE, spot.y * HIGH);
		float pixel = max(length(vec2(dFdx(p.y), dFdy(p.y))), 0.0001);
		float inside = blaze(p, when, 1.0) / pixel;
		if (inside < -0.45) {
			discard;
		}
		// Soft by metres and not by pixels, so that a near flame is as soft as a far one.
		float soft = max(0.14, pixel);
		c = mix(edge.rgb, outer.rgb, smoothstep(0.0, soft, inside * pixel));
		c = mix(c, middle.rgb, smoothstep(-soft, soft, blaze(p, when, 0.70)));
		c = mix(c, heart.rgb, smoothstep(-soft, soft, blaze(p, when, 0.42)));
	}
	ALBEDO = an_screen(c, AN_WHITE);
}

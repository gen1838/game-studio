// The painted look's version of look/effects/bell_glow.gdshader: same places, sizes, timing and inputs, other paint.
// No ink: warm light that glows, and rings with a rim of deep orange.
// A bell for the eye: a flat round heart of light, and strokes that spread from it on both sides like the sound.
// Drawn in ink and flat colour, so it shows on white cloud and on grey. It stands still and spreads, it never climbs.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix, depth_draw_never, fog_disabled;

#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"

uniform vec4 heart : source_color = vec4(1.0, 0.95, 0.82, 1.0);
uniform vec4 warm : source_color = vec4(0.93, 0.50, 0.20, 1.0);
uniform vec4 edge : source_color = vec4(0.36, 0.16, 0.09, 1.0); // not used here
const vec3 BELL_EDGE = vec3(0.74, 0.33, 0.10);
uniform float strength = 1.0;
uniform float age = 0.0;
uniform float bare = 0.0;      // 1: no heart, the bell itself is there
uniform float wide = 0.1;      // radius as a share of the distance: tangent of the angle

void vertex() {
	vec3 at = MODEL_MATRIX[3].xyz;
	float r = distance(at, CAMERA_POSITION_WORLD) * wide;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(at + (INV_VIEW_MATRIX[0].xyz * VERTEX.x + INV_VIEW_MATRIX[1].xyz * VERTEX.y) * r, 1.0)).xyz;
}

void fragment() {
	float shown = 1080.0 / VIEWPORT_SIZE.y;
	float pixel = max(fwidth(UV.x), 1e-5) / shown; // one at 1080 lines
	float r = length(UV);
	float a = atan(UV.y, abs(UV.x)); // 0 beside the heart, up and down 1.57
	// The heart opens at once and closes as the bell dies away.
	float round_ = (1.0 - bare) * 0.17 * smoothstep(0.0, 0.12, age) * mix(0.25, 1.0, strength);
	float inside = (round_ - r) / pixel;
	vec3 c = mix(heart.rgb, warm.rgb, smoothstep(0.42, 0.86, r / max(round_, 0.001)));
	float seen = bare > 0.5 ? 0.0 : max(clamp(inside / 2.0 + 0.5, 0.0, 1.0), 0.45 * smoothstep(1.7, 0.9, r / max(round_, 0.001)) * step(0.01, round_)); // and a glow
	// Three strokes on each side, one after another. Each is widest in its middle and thins out as it spreads.
	for (int i = 0; i < 3; i++) {
		float at = age * 0.62 - float(i) * 0.20;
		if (at <= 0.0 || at > 0.95) {
			continue;
		}
		at = mix(0.20 + at * 0.78, 0.44 + at * 0.52, bare); // the great bell's start outside the bell itself
		float reach = mix(0.75, 0.52, at);
		float body = 1.0 - pow(abs(a) / reach, 2.0);
		float thick = mix(8.0, 3.0, at) * mix(1.0, 1.7, bare) * smoothstep(0.96, 0.70, at) * mix(0.4, 1.0, strength) * body;
		float in_ = thick - abs(r - at) / pixel;
		if (body > 0.0 && in_ > -0.5) {
			c = mix(BELL_EDGE, i == 1 ? heart.rgb : warm.rgb, smoothstep(0.6, 2.4, in_));
			seen = max(seen, clamp(in_ + 0.5, 0.0, 1.0));
		}
	}
	if (seen <= 0.0) {
		discard;
	}
	ALBEDO = an_screen(c, AN_WHITE);
	ALPHA = seen * smoothstep(0.0, 0.25, strength);
}

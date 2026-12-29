// A small lamp seen from far: a warm white heart and a soft glow. Never smaller than a clear point, so that it can be
// followed over 300 metres at dusk; near by it has its true size. By day the glow is faint.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"

uniform float radius = 0.11;     // of the heart, metres
uniform float least = 4.6;       // the same in pixels at 1080p
const float REACH = 6.5;         // of the glow, in radii of the heart
const vec3 HEART = vec3(1.0, 0.97, 0.90);
const vec3 WARM = vec3(1.0, 0.84, 0.70);
const vec3 LINE = vec3(0.16, 0.27, 0.46); // the blue of the patrol's light: a thin line, for pale evening cloud

varying vec2 at;
varying float pixel;
varying float dark; // 0 by day, 1 at night

void vertex() {
	vec3 home = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0)).xyz;
	float far = max(-home.z, 0.1);
	float metres = far * 2.0 / (1080.0 * abs(PROJECTION_MATRIX[1][1]));
	float heart = max(radius, least * metres);
	at = UV * 2.0 - 1.0;
	at *= REACH;
	pixel = metres * 1080.0 / VIEWPORT_SIZE.y / heart;
	dark = 1.0 - smoothstep(0.45, 0.95, dot(an_day(), AN_WEIGHT));
	POSITION = PROJECTION_MATRIX * vec4(home + vec3(at * heart, 0.0), 1.0);
}

void fragment() {
	float r = length(at);
	float heart = 1.0 - smoothstep(1.0 - pixel, 1.0 + pixel, r);
	float glow = pow(clamp(1.0 - r / REACH, 0.0, 1.0), 2.4) * mix(0.30, 0.85, dark);
	float line = (1.0 - smoothstep(1.35, 1.35 + pixel, r)) * (1.0 - heart) * mix(0.75, 0.35, dark);
	float a = max(max(heart, glow), line);
	if (a < 0.01) {
		discard;
	}
	vec3 colour = mix(WARM, HEART, max(heart, smoothstep(3.0, 1.0, r) * 0.6));
	ALBEDO = an_screen(mix(colour, LINE, line), AN_WHITE);
	ALPHA = a;
}

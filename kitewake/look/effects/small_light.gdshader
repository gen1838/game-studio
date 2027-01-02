// A small lamp seen from far: a warm white heart and a soft glow. Never smaller than a clear point, so that it can be
// followed over 300 metres at dusk; near by it has its true size. By day the glow is faint.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"

uniform float radius = 0.11;     // of the heart, metres
uniform float least = 4.6;       // the same in pixels at 1080p
uniform float reach = 6.5;       // of the glow, in radii of the heart
uniform vec3 heart_colour = vec3(1.0, 0.97, 0.90);
uniform vec3 warm = vec3(1.0, 0.84, 0.70);
// For a great lamp, see lane_light.gd:
uniform float nearer = 0.0;      // metres towards the eye: in front of its own glass and roof
uniform float painted = 0.0;     // 1: a second, fainter disc with a brushed edge lies round the heart
uniform float burns = 1.0;       // 0 to 1 while it catches
const vec3 LINE = vec3(0.16, 0.27, 0.46); // the blue of the patrol's light: a thin line, for pale evening cloud

varying vec2 at;
varying float pixel;
varying float dark; // 0 by day, 1 at night

void vertex() {
	vec3 home = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0)).xyz;
	home *= 1.0 - min(nearer / max(length(home), 0.1), 0.5);
	float far = max(-home.z, 0.1);
	float metres = far * 2.0 / (1080.0 * abs(PROJECTION_MATRIX[1][1]));
	float heart = max(radius, least * metres) * max(burns, 0.001);
	at = UV * 2.0 - 1.0;
	at *= reach;
	pixel = metres * 1080.0 / VIEWPORT_SIZE.y / heart;
	dark = 1.0 - smoothstep(0.45, 0.95, dot(an_day(), AN_WEIGHT));
	POSITION = PROJECTION_MATRIX * vec4(home + vec3(at * heart, 0.0), 1.0);
}

void fragment() {
	float r = length(at);
	float heart = 1.0 - smoothstep(1.0 - pixel, 1.0 + pixel, r);
	float glow = pow(clamp(1.0 - r / reach, 0.0, 1.0), 2.4) * mix(0.30, 0.85, dark);
	float line = (1.0 - smoothstep(1.35, 1.35 + pixel, r)) * (1.0 - heart) * mix(0.75, 0.35, dark);
	float brushed = r + painted * 0.16 * sin(atan(at.y, at.x) * 5.0 + 0.8) * sin(atan(at.y, at.x) * 3.0);
	float disc = painted * (1.0 - smoothstep(2.5, 2.9 + pixel, brushed)) * mix(0.30, 0.62, dark);
	line *= 1.0 - painted;
	float a = max(max(heart, glow), max(line, disc));
	if (a < 0.01) {
		discard;
	}
	vec3 colour = mix(warm, heart_colour, max(heart, smoothstep(3.0, 1.0, r) * 0.6));
	ALBEDO = an_screen(mix(colour, LINE, line), AN_WHITE);
	ALPHA = a;
}

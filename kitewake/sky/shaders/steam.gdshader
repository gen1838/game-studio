shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, world_vertex_coords, shadows_disabled, fog_disabled;
#include "world.gdshaderinc"
// Steam from chimneys and pipes. It leaves upwards, bends at once and lies flat along the wind, soft and white,
// gone after some 40 m. Puffs come with a beat: somebody is home. It must never look like warm air, which is a tall spiral of bright seeds.
uniform vec3 wind = vec3(6.0, 0.0, 1.5); // metres a second
uniform int puffs = 16; // for each vent
uniform float strength = 1.0; // the higher the cloud, the weaker the springs
const float LIFE = 6.0; // seconds
varying vec3 wp;
varying float thin;
varying float seed;
void vertex() {
	int one = INSTANCE_ID % puffs;
	vec3 vent = MODEL_MATRIX[3].xyz; float size = length(MODEL_MATRIX[0].xyz);
	float own = fract(vent.x * 0.137 + vent.z * 0.291);
	// Four beats in a life, each of a few puffs close together.
	float t = fract(float(one / 4) * 0.25 + float(one % 4) * 0.028 + kw_time / LIFE + own);
	seed = fract(float(one) * 0.618 + own);
	vec3 p = vent + vec3(0.0, 4.5 * size * (1.0 - exp(-5.0 * t)), 0.0) + wind * LIFE * (t - 0.12 * (1.0 - exp(-8.0 * t)));
	p += vec3(-wind.z, 0.0, wind.x) / max(length(wind), 0.1) * sin(t * 9.0 + own * 6.0) * 1.1 * t + vec3(0.0, (seed - 0.5) * 2.2 * t, 0.0);
	float wide = size * mix(1.1, 4.8, sqrt(t));
	vec2 u = UV - 0.5; vec3 to = normalize(CAMERA_POSITION_WORLD - p);
	vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), to)); vec3 up = cross(to, right);
	wp = p + (right * u.x + up * u.y) * wide * 2.0;
	thin = smoothstep(0.0, 0.05, t) * pow(1.0 - t, 0.9) * smoothstep(5.0, 25.0, length(CAMERA_POSITION_WORLD - p));
	VERTEX = wp;
}
void fragment() {
	vec2 u = UV - 0.5;
	float cloud = texture(nz, u * 0.16 + vec2(seed, seed * 1.7)).r;
	float a = smoothstep(1.0, 0.45, length(u) * 2.0 + (cloud - 0.5) * 1.5);
	vec4 h = kw_haze(wp, CAMERA_POSITION_WORLD);
	ALBEDO = mix(mix(cloud_mid.rgb, cloud_lit.rgb, clamp(0.75 - u.y * 0.9 + (cloud - 0.5), 0.0, 1.0)), h.rgb, h.a);
	ALPHA = clamp(a * thin * 1.15, 0.0, 0.95) * strength;
}

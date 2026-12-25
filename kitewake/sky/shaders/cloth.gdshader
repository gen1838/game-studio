shader_type spatial;
render_mode cull_disabled, specular_disabled, fog_disabled;
#include "world.gdshaderinc"
uniform float flutter = 1.0;
uniform float through = 0.75; // light that passes the cloth
varying vec3 wp;
varying vec3 lp;
void vertex() {
	lp = VERTEX;
	VERTEX += NORMAL * sin(kw_time * 5.0 + VERTEX.x * 0.9 + VERTEX.y * 0.7) * 0.06 * flutter;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec3 n = normalize(NORMAL);
	float m = texture(nz, lp.xz * 0.21 + lp.y * 0.13).r;
	float weave = texture(nz, lp.xz * vec2(0.35, 2.5) + lp.y * 0.4).r;
	ALBEDO = COLOR.rgb * mix(0.86, 1.08, smoothstep(0.3, 0.7, m)) * mix(0.92, 1.06, weave);
	EMISSION = ALBEDO * bounce.rgb * 0.55;
	ROUGHNESS = 1.0;
	vec4 h = kw_land(wp, CAMERA_POSITION_WORLD);
	KW_FINISH(h)
}
void light() {
	float d = dot(NORMAL, LIGHT);
	float w = smoothstep(-0.05, 0.6, d);
	float b = smoothstep(0.0, 0.6, -d) * through;
	DIFFUSE_LIGHT += (w * ATTENUATION + b * mix(0.45, 1.0, ATTENUATION)) * LIGHT_COLOR / PI;
}

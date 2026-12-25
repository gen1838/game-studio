shader_type spatial;
render_mode cull_disabled, specular_disabled, fog_disabled;
#include "world.gdshaderinc"
uniform float glow = 0.0; // how brightly lit windows and lamps shine
varying vec3 wp;
varying vec3 wn;
varying vec3 lp;
void vertex() {
	lp = VERTEX;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}
void fragment() {
	// COLOR.a below 0.5 marks glass or flame
	vec3 n = normalize(wn);
	float m = kw_tri(lp, n, 0.09);
	float f = kw_tri(lp * vec3(1.0, 0.35, 1.0), n, 0.5);
	vec3 col = COLOR.rgb * mix(0.94, 1.05, smoothstep(0.3, 0.7, m)) * mix(0.95, 1.04, f);
	float lit = step(COLOR.a, 0.5);
	ALBEDO = col;
	EMISSION = mix(col * bounce.rgb * mix(0.35, 0.9, clamp(0.5 - n.y * 0.6, 0.0, 1.0)), COLOR.rgb * glow, lit);
	ROUGHNESS = 1.0;
	vec4 h = kw_haze(wp, CAMERA_POSITION_WORLD);
	KW_FINISH(h)
}
void light() {
	float w = smoothstep(-0.05, 0.6, dot(NORMAL, LIGHT));
	DIFFUSE_LIGHT += w * ATTENUATION * LIGHT_COLOR / PI;
}

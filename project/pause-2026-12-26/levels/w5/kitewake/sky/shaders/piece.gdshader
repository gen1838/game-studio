shader_type spatial;
render_mode cull_disabled, specular_disabled, fog_disabled;
#include "world.gdshaderinc"
// Imported models use this, so that they share the haze and light of the world.
uniform sampler2D picture : source_color, filter_linear_mipmap_anisotropic, hint_default_white;
uniform vec4 tint : source_color = vec4(1.0);
uniform float glow = 0.0;
uniform float spin = 0.0; // turns a second round the Z axis, for wheels
uniform float breath = 0.0; // how much its height swells, in and out in 5 seconds
uniform float ticks = 0.0; // a clock moves in so many steps a turn
varying vec3 wp;
varying vec3 wn;
void vertex() {
	VERTEX.y *= 1.0 + breath * sin(kw_time * 1.2566);
	float turn = kw_time * spin; if (ticks > 0.0) turn = floor(turn * ticks) / ticks;
	turn *= TAU; mat2 around = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn)));
	VERTEX.xy = around * VERTEX.xy; NORMAL.xy = around * NORMAL.xy;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}
void fragment() {
	vec3 col = texture(picture, UV).rgb * tint.rgb * COLOR.rgb;
	ALBEDO = col;
	EMISSION = col * (bounce.rgb * mix(0.35, 0.9, clamp(0.5 - wn.y * 0.6, 0.0, 1.0)) + glow);
	ROUGHNESS = 1.0;
	vec4 h = kw_land(wp, CAMERA_POSITION_WORLD);
	KW_LAND(h)
}
void light() { DIFFUSE_LIGHT += smoothstep(-0.05, 0.6, dot(NORMAL, LIGHT)) * ATTENUATION * LIGHT_COLOR / PI; }

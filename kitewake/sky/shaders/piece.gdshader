shader_type spatial;
render_mode cull_disabled, specular_disabled, fog_disabled;
#include "world.gdshaderinc"
// Imported models use this, so that they share the haze and light of the world.
uniform sampler2D picture : source_color, filter_linear_mipmap_anisotropic, hint_default_white;
uniform vec4 tint : source_color = vec4(1.0);
uniform float glow = 0.0;
varying vec3 wp;
varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
void fragment() {
	vec3 col = texture(picture, UV).rgb * tint.rgb * COLOR.rgb;
	ALBEDO = col;
	EMISSION = col * (bounce.rgb * mix(0.35, 0.9, clamp(0.5 - wn.y * 0.6, 0.0, 1.0)) + glow);
	ROUGHNESS = 1.0;
	vec4 h = kw_haze(wp, CAMERA_POSITION_WORLD);
	KW_FINISH(h)
}
void light() { DIFFUSE_LIGHT += smoothstep(-0.05, 0.6, dot(NORMAL, LIGHT)) * ATTENUATION * LIGHT_COLOR / PI; }

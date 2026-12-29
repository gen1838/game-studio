// The underside of the high cloud in flight 26: the sea's banks, hanging down and in shade, lighter where the cloud is
// thin. Its place is the underside as the rules count it (SkyHighCloud). Colours after art's word: calm, never bright.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
uniform float height = 28.0; // metres from the lowest bank to the highest hollow
varying vec3 wp;
float puff(vec2 u) { float d = texture(bl, u).r; return sqrt(max(1.0 - d * d * 1.25, 0.0)); }
float hang(vec2 p) { // 0 in the hollows, 1 at the lowest banks
	p += vec2(kw_time * 2.2, 0.0) + (vec2(texture(nz, p * 0.0006).r, texture(nz, p * 0.0006 + 0.5).r) - 0.5) * 60.0;
	float big = smoothstep(0.34, 0.66, texture(nz, p * 0.0002 + 0.21).r);
	return clamp(big * 0.36 + puff(p * 0.0006 + 0.1) * 0.42 * (0.35 + 0.65 * big) + puff(p * 0.0017 + 0.4) * 0.24 * (0.4 + 0.6 * big), 0.0, 1.0);
}
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w.y += (1.0 - hang(w.xz)) * height - 5.0; // no bank hangs lower than the rule's first haze
	wp = w;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
}
void fragment() {
	vec4 h = kw_haze(wp, CAMERA_POSITION_WORLD);
	if (h.a > 0.99) {
		ALBEDO = h.rgb;
	} else {
		float L = length(CAMERA_POSITION_WORLD - wp);
		float e = clamp(L * 0.006, 2.0, 40.0);
		float h0 = hang(wp.xz);
		vec2 slope = vec2(hang(wp.xz + vec2(e, 0.0)) - h0, hang(wp.xz + vec2(0.0, e)) - h0) * height / e;
		vec3 n = normalize(vec3(-slope.x, -0.8, -slope.y));
		float side = dot(n, normalize(sun_dir * vec3(1.0, 0.25, 1.0))) * 0.5 + 0.5;
		vec3 col = mix(cloud_low.rgb, cloud_mid.rgb, 0.35);
		col = mix(col, cloud_low.rgb * 0.80, smoothstep(0.45, 0.95, h0 + (0.5 - side) * 0.35));
		col = mix(col, cloud_mid.rgb, smoothstep(0.42, 0.06, h0 - (side - 0.5) * 0.25));
		ALBEDO = mix(an_keep(col), h.rgb, h.a);
	}
}

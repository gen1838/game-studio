// The sea of cloud in the painted look: banks with a light and a shadow side, blue hollows between them.
// Stands in for sky/shaders/sea.gdshader; the same shape. By art.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
uniform float height = 70.0; // metres from trough to top
varying vec3 wp;
float puff(vec2 u) { float d = texture(bl, u).r; return sqrt(max(1.0 - d * d * 1.25, 0.0)); }
float sea(vec2 p) { // soft heaps of three sizes; big calm troughs between them
	p += vec2(kw_time * 1.5, 0.0) + (vec2(texture(nz, p * 0.0006).r, texture(nz, p * 0.0006 + 0.5).r) - 0.5) * 60.0;
	float big = smoothstep(0.36, 0.66, texture(nz, p * 0.00016).r);
	float h = big * 0.3;
	h += puff(p * 0.00042) * 0.55 * (0.3 + 0.7 * big);
	h += puff(p * 0.0011 + 0.3) * 0.34 * (0.35 + 0.65 * big);
	h += puff(p * 0.0031 + 0.7) * 0.13 * (0.5 + 0.5 * big);
	return h * height;
}
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w.y += sea(w.xz) - height * 1.15;
	wp = w;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
}
void fragment() {
	vec4 h = kw_haze(wp, CAMERA_POSITION_WORLD);
	if (shape_k.y <= 0.0) h.a *= mix(0.62, 1.0, smoothstep(1500.0, 7000.0, length(wp - CAMERA_POSITION_WORLD))); // the banks stay to be seen
	if (h.a > 0.99) { // nothing but haze to see, as inside a cloud: no more work
		ALBEDO = h.rgb;
	} else {
		float L = length(CAMERA_POSITION_WORLD - wp);
		float e = clamp(L * 0.006, 2.0, 40.0);
		float h0 = sea(wp.xz);
		float hx = sea(wp.xz + vec2(e, 0.0));
		float hz = sea(wp.xz + vec2(0.0, e));
		float wisp = texture(nz, wp.xz * 0.0021).r - 0.5 + (texture(nz, wp.xz * 0.0083).r - 0.5) * 0.6;
		float fine = puff(wp.xz * 0.0085) * 0.6 + puff(wp.xz * 0.021) * 0.4;
		float near = 1.0 - smoothstep(300.0, 1600.0, L);
		vec3 n = normalize(vec3(-(hx - h0) / e, 0.7, -(hz - h0) / e));
		float l = dot(n, normalize(sun_dir * vec3(1.0, 0.6, 1.0))) * 0.5 + 0.5;
		float hh = smoothstep(0.15, 1.5, h0 / height);
		// A second, wider look at the slope makes whole banks light or dark, not just their small heaps.
		float w = 90.0;
		vec3 bank = normalize(vec3(-(sea(wp.xz + vec2(w, 0.0)) - sea(wp.xz - vec2(w, 0.0))) / (2.0 * w), 0.30, -(sea(wp.xz + vec2(0.0, w)) - sea(wp.xz - vec2(0.0, w))) / (2.0 * w)));
		float side = dot(bank, normalize(sun_dir * vec3(1.0, 0.35, 1.0))) * 0.5 + 0.5;
		float t = hh * 0.60 + l * 0.46 + (side - 0.5) * 1.5 + (fine - 0.72) * 0.18 * near + wisp * 0.12 - 0.06;
		vec3 col = mix(cloud_low.rgb, cloud_mid.rgb, smoothstep(0.16, 0.56, t));
		col = mix(col, cloud_lit.rgb, smoothstep(0.52, 1.00, t));
		ALBEDO = mix(an_keep(col), min(col, vec3(1.0)), 0.25 * smoothstep(0.72, 1.0, min(col.r, min(col.g, col.b)))); // the brightest clouds almost white
		ALBEDO = mix(ALBEDO, h.rgb, h.a);
	}
}

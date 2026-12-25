// Shared by every material: one haze, one light curve, one cloud colour.
global uniform vec3 sun_dir;
global uniform vec4 haze_col : source_color;
global uniform vec4 haze_sun : source_color;
global uniform vec4 haze_k; // start m, density per m, low haze height m, maximum
global uniform float cloud_y;
global uniform float kw_time; // seconds of game time, set by the game, never by the clock
global uniform vec4 cloud_lit : source_color;
global uniform vec4 cloud_mid : source_color;
global uniform vec4 cloud_low : source_color;
global uniform vec4 bounce : source_color;
global uniform sampler2D nz : repeat_enable, filter_linear_mipmap_anisotropic;
global uniform sampler2D bl : repeat_enable, filter_linear_mipmap_anisotropic;

vec4 kw_haze(vec3 wp, vec3 cam) {
	vec3 d = wp - cam;
	float L = length(d);
	vec3 v = d / max(L, 0.001);
	float low = exp(-max(wp.y - cloud_y, 0.0) / haze_k.z);
	float a = 1.0 - exp(-max(L - haze_k.x, 0.0) * haze_k.y * (1.0 + 1.5 * low));
	float s = pow(max(dot(v, sun_dir), 0.0), 5.0);
	return vec4(mix(haze_col.rgb, haze_sun.rgb, s), min(a, haze_k.w));
}
float kw_tri(vec3 p, vec3 n, float s) {
	vec3 w = pow(abs(n), vec3(4.0));
	w /= (w.x + w.y + w.z);
	return texture(nz, p.zy * s).r * w.x + texture(nz, p.xz * s).r * w.y + texture(nz, p.xy * s).r * w.z;
}

// Written out by hand (not FOG) so Compatibility and Forward+ give the same picture.
#define KW_FINISH(h) { ALBEDO *= 1.0 - (h).a; EMISSION = EMISSION * (1.0 - (h).a) + (h).rgb * (h).a; }

shader_type sky;
#include "res://look/keep.gdshaderinc"
// Own values, not the shared ones: Godot 4.8 gives a sky shader zeros for those in its first picture.
uniform vec3 sun_dir = vec3(0.0, 1.0, 0.0);
uniform vec4 haze_col : source_color = vec4(1.0);
uniform vec4 haze_sun : source_color = vec4(1.0);
uniform vec4 cloud_mid : source_color = vec4(1.0);
uniform vec4 cloud_low : source_color = vec4(1.0);
uniform sampler2D nz : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec4 zenith : source_color = vec4(0.2,0.45,0.8,1.0);
uniform vec4 middle : source_color = vec4(0.5,0.73,0.93,1.0);
uniform vec4 streak : source_color = vec4(1.0,0.97,0.92,1.0);
uniform float streaks = 0.5;
uniform float disc = 1.0;
uniform float cover = 0.0; // grey weather: a low lid of cloud
void sky() {
	vec3 v = EYEDIR;
	float y = max(v.y, 0.0);
	float s = max(dot(v, sun_dir), 0.0);
	vec3 hz = mix(haze_col.rgb, haze_sun.rgb, pow(s, 5.0));
	vec3 col = mix(hz, middle.rgb, smoothstep(0.0, 0.22, y));
	col = mix(col, zenith.rgb, smoothstep(0.12, 0.75, y));
	vec2 u = v.xz / (y + 0.12);
	float a = texture(nz, u * vec2(0.05, 0.16) + 0.2).r * 0.6 + texture(nz, u * vec2(0.17, 0.5)).r * 0.4;
	float st = smoothstep(0.5, 0.72, a) * smoothstep(0.03, 0.25, y) * streaks;
	col = mix(col, mix(streak.rgb, haze_sun.rgb, pow(s, 3.0)), st);
	float lid = smoothstep(0.62 - cover * 0.5, 0.95 - cover * 0.35, texture(nz, u * 0.09).r * 0.6 + texture(nz, u * 0.27).r * 0.4) * cover * smoothstep(0.0, 0.2, y);
	col = mix(col, mix(cloud_mid.rgb, cloud_low.rgb, texture(nz, u * 0.16 + 0.3).r), lid);
	col += (1.0 - cover) * haze_sun.rgb * (pow(s, 60.0) * 0.35 + pow(s, 9.0) * 0.18) * disc;
	col += haze_sun.rgb * smoothstep(0.9992, 0.99955, s) * 3.0 * disc * (1.0 - cover);
	COLOR = an_keep(col);
}

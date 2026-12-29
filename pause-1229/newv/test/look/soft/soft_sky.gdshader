// The sky of the painted look: large soft clouds with a light and a shadow side, banks of them over the horizon.
// Stands in for sky/shaders/sky.gdshader and takes the same settings. By art.
shader_type sky;
#include "res://look/keep.gdshaderinc"
#include "res://look/soft/soft_inside.gdshaderinc"
uniform vec3 sun_dir = vec3(0.0, 1.0, 0.0);
uniform vec4 haze_col : source_color = vec4(1.0);
uniform vec4 haze_sun : source_color = vec4(1.0);
uniform vec4 cloud_lit : source_color = vec4(1.0);
uniform vec4 cloud_mid : source_color = vec4(1.0);
uniform vec4 cloud_low : source_color = vec4(1.0);
uniform sampler2D nz : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D bl : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec4 zenith : source_color = vec4(0.2,0.45,0.8,1.0);
uniform vec4 middle : source_color = vec4(0.5,0.73,0.93,1.0);
uniform vec4 streak : source_color = vec4(1.0,0.97,0.92,1.0);
uniform float streaks = 0.5; // 0 inside a cloud: then no clouds show
uniform float disc = 1.0;
uniform float cover = 0.0;   // grey weather: a low lid of cloud

float puff(vec2 u) { float d = texture(bl, u).r; return sqrt(max(1.0 - d * d * 1.25, 0.0)); }
// Without the sharp seams between two puffs: they would tear thin cloud into shards.
float soft_puff(vec2 u) { float d = textureLod(bl, u, 4.0).r; return sqrt(max(1.0 - d * d * 1.25, 0.0)); }
float heap(vec2 u) {
	u += (vec2(texture(nz, u * 0.21).r, texture(nz, u * 0.21 + 0.5).r) - 0.5) * 0.35;
	return texture(nz, u * 0.075).r * 0.72 + soft_puff(u * 0.10) * 0.13 + soft_puff(u * 0.27 + 0.3) * 0.08 + texture(nz, u * 0.55).r * 0.11;
}
// Banks that stand on the horizon, wider than high: how deep inside one we look, below 0 outside.
float bank(vec2 at) { // turns round the sky, height
	vec2 u = at + (vec2(texture(nz, at * vec2(9.0, 1.4)).r, texture(nz, at * vec2(9.0, 1.4) + 0.5).r) - 0.5) * vec2(0.010, 0.030);
	float d = texture(nz, u * vec2(2.0, 0.55) + vec2(0.0, 0.31)).r * 0.60;
	d += puff(u * vec2(7.0, 1.5)) * 0.20 + puff(u * vec2(17.0, 3.4) + 0.3) * 0.10 + puff(u * vec2(41.0, 8.0) + 0.6) * 0.05;
	return d - 0.485 - smoothstep(0.02, 0.24, at.y) * 0.30;
}
void sky() {
	vec3 v = EYEDIR;
	float y = max(v.y, 0.0);
	float s = max(dot(v, sun_dir), 0.0);
	vec3 hz = mix(haze_col.rgb, haze_sun.rgb, pow(s, 2.6));
	vec3 col = mix(hz, middle.rgb, smoothstep(0.0, 0.26, y));
	col = mix(col, zenith.rgb, smoothstep(0.12, 0.80, y));
	float shown = smoothstep(0.0, 0.2, streaks);
	vec3 bright = mix(cloud_lit.rgb, haze_sun.rgb, pow(s, 3.0) * 0.6);
	vec3 shade = mix(cloud_mid.rgb, col, 0.25);
	if (!AT_CUBEMAP_PASS && shown > 0.0) {
		// Overhead
		vec2 q = v.xz / (y + 0.30) * 1.15 + 0.13;
		vec2 to_sun = normalize(sun_dir.xz + vec2(0.0001)) * 0.30;
		float d = heap(q);
		float lit = clamp(0.60 + (d - heap(q + to_sun)) * 3.4 - (d - 0.52) * 1.3, 0.0, 1.0);
		float there = smoothstep(0.525, 0.665, d) * smoothstep(0.10, 0.26, y);
		col = mix(col, mix(shade, bright, smoothstep(0.1, 0.9, lit)), there * 0.95 * shown);
		// Over the horizon
		if (y < 0.34) {
			float turn = atan(v.x, -v.z) / TAU;
			vec2 here = vec2(turn, y);
			float b = bank(here);
			float side = clamp(cross(vec3(v.x, 0.0, v.z), vec3(sun_dir.x, 0.0, sun_dir.z)).y * 3.0, -1.0, 1.0); // where the sun is from here
			float sunny = clamp(0.42 + (b - bank(here + vec2(-side * 0.005, 0.026))) * 5.5 + y * 1.2, 0.0, 1.0);
			vec3 heap_col = mix(shade, bright, smoothstep(0.05, 0.95, sunny));
			heap_col = mix(heap_col, hz, mix(0.70, 0.08, smoothstep(0.0, 0.12, y)));
			col = mix(col, heap_col, smoothstep(0.0, 0.05, b) * smoothstep(0.004, 0.045, y) * smoothstep(0.0, 0.05, b + 0.04 - y * 0.3) * smoothstep(0.30, 0.20, y) * shown * (1.0 - cover));
		}
	}
	vec2 u = v.xz / (y + 0.12);
	float lid = smoothstep(0.62 - cover * 0.5, 0.95 - cover * 0.35, texture(nz, u * 0.09).r * 0.6 + texture(nz, u * 0.27).r * 0.4) * cover * smoothstep(0.0, 0.2, y);
	col = mix(col, mix(cloud_mid.rgb, cloud_low.rgb, texture(nz, u * 0.16 + 0.3).r), lid);
	col += (1.0 - cover) * haze_sun.rgb * (pow(s, 60.0) * 0.30 + pow(s, 7.0) * 0.14) * disc;
	col += haze_sun.rgb * smoothstep(0.9992, 0.99955, s) * 3.0 * disc * (1.0 - cover);
	col *= so_billow(nz, v, smoothstep(0.3, 1.0, 1.0 - disc));
	COLOR = mix(an_keep(col), min(col, vec3(1.0)), 0.55 * disc * smoothstep(0.72, 1.0, min(col.r, min(col.g, col.b)))); // the brightest clouds almost white
}

// The underside of the high cloud in flight 26: the sea's banks, hanging down and in shade, lighter where the cloud is
// thin. Its place is the underside as the rules count it (SkyHighCloud). Colours after art's word: calm, never bright.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
uniform sampler2D depth_seen : hint_depth_texture, filter_nearest, repeat_disable;
uniform bool veil = false; // the flat sheet under the banks
uniform float gloom = 0.0; // 0 under the first height, 1 under the last
uniform float under = 0.0; // metres of the underside, as the rules count it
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
	if (!veil) w.y += (1.0 - hang(w.xz)) * height - 5.0; // no bank hangs lower than the rule's first haze
	wp = w;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
}
void fragment() {
	vec3 at = wp;
	if (veil) { // it looks like the banks that hang behind it in the same line of sight, haze and all
		vec3 ray = normalize(wp - CAMERA_POSITION_WORLD);
		float high = 9.0;
		for (int i = 0; i < 3; i++) {
			at = CAMERA_POSITION_WORLD + ray * clamp((under + high - CAMERA_POSITION_WORLD.y) / max(ray.y, 0.001), 0.0, 9000.0);
			high = (1.0 - hang(at.xz)) * height - 5.0;
		}
	}
	vec4 h = kw_haze(at, CAMERA_POSITION_WORLD);
	if (h.a > 0.99) {
		ALBEDO = h.rgb;
	} else {
		float L = length(CAMERA_POSITION_WORLD - at);
		float e = clamp(L * 0.006, 2.0, 40.0);
		float h0 = hang(at.xz);
		vec2 slope = vec2(hang(at.xz + vec2(e, 0.0)) - h0, hang(at.xz + vec2(0.0, e)) - h0) * height / e;
		vec3 n = normalize(vec3(-slope.x, -0.8, -slope.y));
		float side = dot(n, normalize(sun_dir * vec3(1.0, 0.25, 1.0))) * 0.5 + 0.5;
		vec3 col = mix(cloud_low.rgb, cloud_mid.rgb, 0.35);
		col = mix(col, cloud_low.rgb * 0.80, smoothstep(0.45, 0.95, h0 + (0.5 - side) * 0.35));
		col = mix(col, cloud_mid.rgb, smoothstep(0.42, 0.06, h0 - (side - 0.5) * 0.25));
		col *= mix(vec3(1.0), vec3(0.60, 0.63, 0.68), gloom);
		ALBEDO = mix(an_keep(col), h.rgb, h.a);
	}
	// Rock that pierces the cloud goes out over some metres of height, at every distance and not along one line. The veil
	// does it: a flat sheet just under the banks, seen only before rock. The banks themselves close over it higher up.
	float seen = texture(depth_seen, SCREEN_UV).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, seen) * 2.0 - 1.0, 1.0);
	vec3 rock = (INV_VIEW_MATRIX * vec4(v.xyz / v.w, 1.0)).xyz;
	float far = smoothstep(4000.0, 7000.0, length(rock - CAMERA_POSITION_WORLD));
	float up = rock.y - under;
	if (veil) {
		float torn = (texture(nz, rock.xz * 0.012 + vec2(kw_time * 0.006, rock.y * 0.010)).r - 0.5) * 20.0;
		ALPHA = CAMERA_POSITION_WORLD.y > wp.y ? 0.0 : smoothstep(-4.0, 13.0, up + torn * smoothstep(-5.0, 2.0, up)) * (1.0 - far);
	} else {
		ALPHA = CAMERA_POSITION_WORLD.y > wp.y ? 1.0 : max(smoothstep(9.0, 18.0, up), far);
	}
}

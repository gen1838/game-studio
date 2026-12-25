shader_type spatial;
render_mode cull_back, specular_disabled, fog_disabled;
#include "world.gdshaderinc"
uniform vec4 rock_a : source_color = vec4(0.72,0.6,0.47,1.0);
uniform vec4 rock_b : source_color = vec4(0.5,0.4,0.36,1.0);
uniform vec4 crack : source_color = vec4(0.25,0.2,0.27,1.0);
uniform vec4 grass_a : source_color = vec4(0.5,0.62,0.25,1.0);
uniform vec4 grass_b : source_color = vec4(0.3,0.46,0.24,1.0);
uniform vec4 lime : source_color = vec4(0.97,0.95,0.88,1.0);
uniform float band = 0.05;
uniform float columns = 0.0;
varying vec3 wp;
varying vec3 wn;
varying vec3 lp;
void vertex() {
	lp = VERTEX;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}
void fragment() {
	vec4 h = kw_land(wp, CAMERA_POSITION_WORLD);
	if (h.a > 0.99) { // nothing but haze or a dark shape to see, as inside a cloud: no more work
		ALBEDO = vec3(0.0); EMISSION = h.rgb;
	} else {
		// COLOR: r = baked shade, g = edge wear, b = limewash, a = grass allowed
		vec3 n = normalize(wn);
		float big = kw_tri(lp, n, 0.011);
		float mid = kw_tri(lp, n, 0.047);
		float fine = kw_tri(lp, n, 0.21);
		// Beds: long, nearly level, uneven in thickness. Two sizes, so it does not look like marble.
		float s = texture(nz, vec2(lp.y * band + big * 0.2, 0.37 + big * 0.05)).r * 0.9 + texture(nz, vec2(lp.y * band * 2.3 + big * 0.2, 0.71)).r * 0.1;
		float c = texture(nz, vec2(atan(lp.x, lp.z) * 2.2 + big * 0.1, lp.y * 0.004)).r;
		s = mix(s, c, columns);
		vec3 col = mix(rock_b.rgb, rock_a.rgb, smoothstep(0.36, 0.62, s * 0.75 + mid * 0.25));
		float side = 1.0 - smoothstep(0.35, 0.8, abs(n.y));
		float joint = smoothstep(0.47, 0.5, texture(nz, vec2(atan(lp.x, lp.z) * 3.1, lp.y * 0.0035)).r) - smoothstep(0.5, 0.53, texture(nz, vec2(atan(lp.x, lp.z) * 3.1, lp.y * 0.0035)).r);
		col = mix(col, crack.rgb, joint * 0.22 * side * smoothstep(10.0, 22.0, length(lp.xz)));
		float stain = smoothstep(0.52, 0.66, texture(nz, vec2(atan(lp.x, lp.z) * 2.3 + 0.4, lp.y * 0.005)).r); // water runs down from the edge
		col = mix(col, col * vec3(0.7, 0.72, 0.74), stain * side * 0.6 * smoothstep(8.0, 20.0, length(lp.xz)));
		col = mix(col, rock_a.rgb * 1.2, smoothstep(0.15, 0.6, COLOR.g + (fine - 0.5) * 0.4) * 0.6);
		col = mix(crack.rgb, col, smoothstep(0.05, 0.75, COLOR.r + (fine - 0.5) * 0.25));
		vec3 gr = mix(grass_b.rgb, grass_a.rgb, smoothstep(0.35, 0.65, mid * 0.6 + big * 0.4));
		gr *= mix(0.8, 1.12, fine) * mix(0.55, 1.05, COLOR.r);
		float g = smoothstep(0.58, 0.72, n.y + (mid - 0.5) * 0.35 + (fine - 0.5) * 0.15) * COLOR.a;
		col = mix(col, gr, g);
		float moss = smoothstep(0.35, 0.75, n.y + (mid - 0.5) * 1.2) * smoothstep(0.5, 0.6, big) * (1.0 - COLOR.a);
		col = mix(col, grass_b.rgb * mix(0.6, 0.95, COLOR.r), moss * 0.55);
		// Limewash: brushed downwards, thin at the lower end.
		float br = texture(nz, vec2(atan(lp.x, lp.z) * 5.0, lp.y * 0.02)).r;
		float l = smoothstep(0.42, 0.62, COLOR.b * 0.86 + (br - 0.5) * 0.9 + (mid - 0.5) * 0.7 - COLOR.g * 0.25);
		col = mix(col, lime.rgb * mix(0.84, 0.98, mid) * mix(0.7, 1.0, COLOR.r), l * 0.9);
		ALBEDO = col;
		EMISSION = col * bounce.rgb * mix(0.35, 1.0, clamp(0.5 - n.y * 0.6, 0.0, 1.0)) * COLOR.r;
		AO = mix(0.35, 1.0, COLOR.r);
		AO_LIGHT_AFFECT = 0.25;
		ROUGHNESS = 1.0;
		float sink = 1.0 - smoothstep(-30.0, 34.0, wp.y - cloud_y + (big - 0.5) * 50.0 + (mid - 0.5) * 22.0);
		vec4 o = vec4(mix(h.rgb, mix(cloud_mid.rgb, h.rgb, h.a), sink), max(h.a, sink));
		KW_LAND(o)
	}
}
void light() {
	float w = smoothstep(-0.05, 0.6, dot(NORMAL, LIGHT));
	DIFFUSE_LIGHT += w * ATTENUATION * LIGHT_COLOR / PI;
}

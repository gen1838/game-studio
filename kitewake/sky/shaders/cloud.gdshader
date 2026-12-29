shader_type spatial;
render_mode unshaded, cull_back, blend_mix, depth_prepass_alpha, shadows_disabled, fog_disabled;
#include "world.gdshaderinc"
uniform float soft = 0.5;
uniform float opacity = 1.0;
uniform float there = 1.0; // less than 1 while its air comes or goes
varying vec3 wp;
varying vec3 wn;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}
void fragment() {
	vec4 h = kw_haze(wp, CAMERA_POSITION_WORLD);
	if (h.a > 0.99) { // nothing but haze to see, as inside a cloud: no more work
		ALBEDO = h.rgb; ALPHA = opacity * there;
	} else {
		vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
		vec3 n = normalize(wn);
		float t = kw_tri(wp, n, 0.0045);
		float f = kw_tri(wp, n, 0.017);
		vec3 m = normalize(n + (vec3(t, f, t) - 0.5) * 0.5);
		float l = dot(m, normalize(sun_dir * vec3(1.0, 0.7, 1.0))) * 0.5 + 0.5;
		float up = clamp(m.y * 0.5 + 0.5, 0.0, 1.0);
		float open = COLOR.r; // baked: creases between lumps are darker
		float k = l * 0.55 + up * 0.25 + open * 0.3 + (t - 0.5) * 0.25;
		vec3 col = mix(cloud_low.rgb, cloud_mid.rgb, smoothstep(0.25, 0.62, k));
		col = mix(col, cloud_lit.rgb, smoothstep(0.62, 0.95, k));
		float face = clamp(dot(n, v), 0.0, 1.0);
		col += haze_sun.rgb * pow(1.0 - face, 2.0) * pow(max(dot(-v, sun_dir), 0.0), 3.0) * 0.5; // glowing edge against the sun
		ALBEDO = an_keep(col);
		// A soft, uneven outline, but a narrow one: what is half clear hides the heap behind it, and the sky shows as a crack.
		ALPHA = smoothstep(0.08, 0.08 + soft * 0.3, face + (t - 0.5) * 0.3 + (f - 0.5) * 0.25) * opacity * there;
		// A heap has no skin: close by it dissolves and the haze takes over, or it would hide the player's kite.
		ALPHA *= smoothstep(28.0, 75.0, length(CAMERA_POSITION_WORLD - wp));
		ALBEDO = mix(ALBEDO, h.rgb, h.a);
	}
}

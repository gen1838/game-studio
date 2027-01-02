shader_type spatial;
render_mode unshaded, cull_back, blend_mix, depth_draw_always, shadows_disabled, fog_disabled;
#include "world.gdshaderinc"
uniform float soft = 0.5;
uniform float opacity = 1.0;
uniform float there = 1.0; // less than 1 while its air comes or goes
uniform vec4 clean : source_color = vec4(1.0, 1.0, 1.0, 0.0); // only for a slim bank, see cloud_body.gdshader: its white, and how much of it
varying vec3 wp;
varying vec3 wn;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	if (clean.a > 0.0 && opacity * there < 0.02) { // inside a slim bank its heaps cost nothing and cut nothing
		POSITION = vec4(2.0, 2.0, 2.0, 1.0);
	} else {
		POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(wp, 1.0));
	}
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
		// Close by all heaps take one colour that goes by the direction you look in and not by their surface: then no heap has
		// an edge before another, and only soft white is left.
		float far = length(CAMERA_POSITION_WORLD - wp) + (f - 0.5) * 6.0;
		float close = smoothstep(85.0, 42.0, far);
		if (close > 0.0) {
			float drift = kw_tri(v, v, 0.21) * 0.65 + kw_tri(v, v, 0.6) * 0.35;
			col = mix(col, mix(cloud_mid.rgb, cloud_lit.rgb, 0.55 + 0.45 * smoothstep(0.25, 0.7, drift)), close); // as bright as the scraps
		}
		if (clean.a > 0.0) {
			col = mix(col, clean.rgb * mix(0.55, 1.0, smoothstep(0.25, 0.95, k)), clean.a * 0.6);
			col = mix(col, kw_white(v, clean), close);
		}
		ALBEDO = an_keep(col);
		// A soft, uneven outline, but a narrow one: what is half clear hides the heap behind it, and the sky shows as a crack.
		// Close by, where all heaps have one colour, it is narrower still.
		float edge = smoothstep(0.08, 0.08 + soft * 0.3 * (1.0 - 0.8 * close), face + (t - 0.5) * 0.3 + (f - 0.5) * 0.25);
		ALPHA = edge * opacity * there;
		// A heap has no skin: close by it dissolves and the haze takes over, or it would hide the player's kite.
		// What is nearly gone writes no depth either: the scraps behind it must show.
		ALPHA *= smoothstep(16.0, 38.0, far);
		if (clean.a > 0.0) { // its soft body is behind it: it goes softly and early, and nothing is cut
			ALPHA = edge * opacity * there * smoothstep(32.0, 75.0, far);
			if (ALPHA < 0.02) {
				discard;
			}
		} else if (ALPHA < 0.2 * close || edge < 0.5 * close) {
			discard;
		}
		ALBEDO = mix(ALBEDO, h.rgb, h.a);
	}
}

// Rock, soil and grass in the painted look.
// r baked shade, g worn edges, b limewash, a grass allowed. By art.
shader_type spatial;
render_mode cull_back, ambient_light_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/land_blocks.gdshaderinc"
#include "res://look/soft/soft.gdshaderinc"

uniform vec4 rock_a : source_color = vec4(0.72, 0.6, 0.47, 1.0);
uniform vec4 rock_b : source_color = vec4(0.5, 0.4, 0.36, 1.0);
uniform vec4 crack : source_color = vec4(0.25, 0.2, 0.27, 1.0);
uniform vec4 grass_a : source_color = vec4(0.5, 0.62, 0.25, 1.0);
uniform vec4 grass_b : source_color = vec4(0.3, 0.46, 0.24, 1.0);
uniform vec4 lime : source_color = vec4(0.97, 0.95, 0.88, 1.0);
uniform float band = 0.05;    // the smaller, the higher the blocks
uniform float columns = 0.0;  // 1: tall narrow pillars
uniform float limewash = 1.0; // 0: none, whatever the mesh says
uniform vec4 moss : source_color = vec4(0.45, 0.50, 0.42, 0.0); // alpha: how much of it grows on damp rock, 0 none
uniform float snow = 0.0;     // 1: snow lies on all that looks up, with bare earth between (Long Breath)
uniform vec4 snow_wind = vec4(0.0, 0.0, 1.0, 0.0); // the island's middle (x, z) in its own space, its radius, and how much the wind from -X has blown off: 0 to 1
uniform bool summed = false;  // true under a sun without shadows, as in the mirror

varying vec3 wp;
varying vec3 wn;
varying vec3 lp;
varying vec3 given;
varying vec3 whole;
varying float clear;

void vertex() {
	lp = VERTEX;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec4 h = kw_land(wp, CAMERA_POSITION_WORLD);
	ALBEDO = vec3(0.0);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	given = vec3(0.0);
	whole = vec3(0.0);
	clear = 0.0;
	Soft m = Soft(vec3(0.0), vec3(0.0), vec3(0.0, 0.0, 1.0), vec3(0.0), vec3(1.0, 0.0, 0.0));
	if (h.a > 0.99) { // nothing but haze or a dark shape to see, as inside a cloud: no more work
		EMISSION = h.rgb;
	} else {
		vec3 n = normalize(wn);
		float far = length(wp - CAMERA_POSITION_WORLD);
		float dot_ = 2.0 * far / (VIEWPORT_SIZE.y * abs(PROJECTION_MATRIX[1][1]));

		// Rock: the blocks lie as soft beds of stone, with their joints as shade and not as lines.
		vec2 size = lb_size(band, columns);
		vec3 edge;
		vec3 middle;
		uint beside;
		uint block = lb_block(lp, size, edge, middle, beside);
		vec3 own = lb_rand(block);
		vec3 next = lb_rand(block ^ beside);
		float wide = 0.28 + dot_ * 0.7;
		float joint = (1.0 - smoothstep(0.0, wide, edge.x)) * (next.x < 0.4 ? 0.35 : 1.0);
		joint = max(joint, (1.0 - smoothstep(0.0, wide, edge.y)) * (own.y < 0.5 ? 0.0 : 0.6) * smoothstep(0.92, 0.75, abs(n.y)));
		float close = 1.0 - smoothstep(14.0, 36.0, far); // what only a pilot beside the rock sees
		float slit = (1.0 - smoothstep(0.0, 0.05 + dot_ * 1.5, min(edge.x, own.y < 0.5 ? 9.0 : edge.y))) * step(0.4, next.x) * close;
		joint *= mix(0.42, 0.16, smoothstep(60.0, 500.0, far));
		vec3 lean = (lb_rand(lb_mix(int(block >> 8u), 1, 2)) - 0.5) * vec3(1.0, 0.7, 1.0);
		vec3 cut = normalize((lb_rand(lb_mix(int(block >> 8u), 5, 9)) - 0.5) * vec3(2.0, 1.4, 2.0) + vec3(0.001));
		float over = dot(middle, cut) - size.y * mix(0.18, 0.42, own.x);
		vec3 face = normalize(n + lean * 0.35 + cut * 0.45 * smoothstep(-0.3, 0.6, over));
		vec3 col = mix(rock_b.rgb, rock_a.rgb, own.z < 0.3 ? 0.55 : own.z < 0.6 ? 0.78 : 1.0);
		col = mix(col, vec3(0.88, 0.84, 0.77), 0.24); // airier than the old stone
		float under = smoothstep(0.0, size.y * 0.5, edge.z);
		// Damp stone where no sun dries it.
		float damp = step(COLOR.b, 0.11 - own.y * 0.08);
		if (moss.a > 0.0) damp = 1.0 - smoothstep(0.02, 0.20, COLOR.b + own.y * 0.08); // moss has no hard edge
		col *= mix(vec3(1.0), vec3(0.80, 0.85, 0.87), damp);
		col = mix(col, moss.rgb * (0.78 + 0.44 * own.z), moss.a * mix(0.2, 1.0, damp));
		col = mix(col, lime.rgb, smoothstep(0.35, 0.6, COLOR.b * limewash + (own.y - 0.5) * 0.2));
		int kind = COLOR.b * limewash > 0.5 ? S_PLASTER : S_STONE;
		float open = clamp(COLOR.r * 1.5, 0.0, 1.0) * mix(0.82, 1.0, under) * (1.0 - joint);
		col *= 1.0 - joint * 0.35;
		if (close > 0.0) { // shorter strokes, and the crack itself in the soft shade of a joint
			float s1 = so_strokes(lp + 1.7, n, 3.2) - 0.5;
			float s2 = so_strokes(lp + own * 3.0, n, 9.0) - 0.5;
			col *= 1.0 + close * (s1 * 0.62 + s2 * 0.42);
			col = mix(col, col * vec3(0.52, 0.47, 0.50), slit * 0.75);
			face = normalize(face + (vec3(s1, s2, -s1) * 0.7) * close);
		}

		if (snow > 0.0) {
			float wavy = texture(nz, lp.xz * 0.013).r * 0.65 + texture(nz, lp.xz * 0.05 + 0.3).r * 0.35;
			// Long patches along the wind lie bare at the windy rim, hardly any in the lee.
			float lee = clamp((lp.x - snow_wind.x) / snow_wind.z, -1.0, 1.0) * snow_wind.w;
			float blown = texture(nz, (lp.xz - snow_wind.xy) * vec2(0.005, 0.021)).r;
			float lies = n.y + (wavy - 0.5) * 0.35 + (kw_tri(lp, n, 0.11) - 0.5) * 0.3 + (1.0 - snow) - max(-lee, 0.0) * smoothstep(0.40, 0.60, blown) * 0.75;
			float grown = smoothstep(0.60, 0.66, lies) * smoothstep(0.16, 0.30, COLOR.r); // none where rock hangs over
			float worn = COLOR.a > 0.5 ? smoothstep(0.40, 0.33, wavy + max(lee, 0.0) * 0.25) * smoothstep(0.9, 0.97, n.y) : 0.0;
			float earth = max(worn * grown, COLOR.a > 0.5 ? smoothstep(0.7, 0.9, n.y) * (1.0 - grown) : 0.0);
			col = mix(col, mix(vec3(0.47, 0.37, 0.29), vec3(0.63, 0.55, 0.45), kw_tri(lp, n, 0.3)), earth);
			grown *= 1.0 - worn;
			col = mix(col, mix(vec3(0.84, 0.89, 0.96), vec3(0.95, 0.96, 0.98), wavy), grown);
			if (grown > 0.5) {
				kind = S_PLASTER;
				face = n;
				open = mix(0.8, 1.0, clamp(COLOR.r * 1.5, 0.0, 1.0));
			} else if (earth > 0.5) {
				kind = S_CLAY; // keeps its brown, no moss
			}
		} else if (COLOR.a > 0.5) { // grass creeps softly over the rim, soil shows under it
			float up = n.y + (texture(nz, lp.xz * 0.02).r - 0.5) * 0.3 + (kw_tri(lp, n, 0.11) - 0.5) * 0.5 + (kw_tri(lp, n, 0.7) - 0.5) * 0.35 * close;
			float grass = up - mix(0.62, 0.34, smoothstep(0.15, 0.5, COLOR.g));
			float grown = smoothstep(-0.03, 0.05, grass);
			vec3 soil = mix(rock_b.rgb, vec3(0.80, 0.68, 0.52), 0.5);
			col = mix(col, soil, smoothstep(-0.22, -0.05, grass) * (1.0 - grown) * 0.8);
			if (grown > 0.5) {
				col = so_meadow(lp.xz);
				// Another island may grow another grass: its own colour, measured against Doorstep's.
				col *= clamp(mix(vec3(1.0), grass_a.rgb / vec3(0.5, 0.62, 0.25), 0.5), vec3(0.7), vec3(1.3));
				kind = S_MEADOW;
				face = n;
				open = mix(0.75, 1.0, clamp(COLOR.r * 1.5, 0.0, 1.0));
			}
		}
		m = so_made(col, kind, lp, 1.0, face, open, VIEW_MATRIX);
		if (kind == S_STONE || kind == S_PLASTER) { // under a ledge the sea of cloud and the sky shine back: cool shade, never near black
			m.amb = mix(m.amb, m.col * (soft_sky * 0.75 + soft_ground * 0.4) * mix(0.6, 1.0, open), 0.6 * smoothstep(0.25, -0.5, n.y));
		}
		if (kind == S_MEADOW) { // the wind turns the pale side of the blades up, wave after wave
			m.col *= mix(vec3(1.0), vec3(1.20, 1.16, 1.10), so_gust(wp.xz) * soft_wind.w * smoothstep(0.6, 0.9, n.y));
		}
		given = an_screen(so_tone(m.amb), SO_WHITE);
		EMISSION = given;
		// The foot of an island goes soft in the sea of cloud.
		float big = texture(nz, lp.xz * 0.011).r;
		float sink = 1.0 - smoothstep(-30.0, 34.0, wp.y - cloud_y + (big - 0.5) * 50.0);
		vec4 o = vec4(mix(h.rgb, mix(an_keep(cloud_mid.rgb), h.rgb, h.a), sink), max(h.a, sink));
		KW_LAND(o)
		whole = EMISSION;
		clear = (1.0 - o.a) * kw_under(wp, n.y);
	}
	SOFT_PUT(m)
}

void light() {
	SPECULAR_LIGHT += so_light(SOFT_GET, LIGHT, VIEW, ATTENUATION, given, whole, clear, summed);
}

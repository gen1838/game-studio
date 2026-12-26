// Rock, soil and grass in clean TV anime: large cut blocks in flat tones, ink at their edges, a grass lip with
// blades over the rim, a few drawn tufts. Takes the settings and vertex colours of sky/shaders/rock.gdshader:
// COLOR r baked shade, g worn edges, b limewash, a grass allowed. Outline: land_ink.gdshader. By art.
shader_type spatial;
render_mode cull_back, ambient_light_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"
#include "res://look/land_blocks.gdshaderinc"

uniform vec4 rock_a : source_color = vec4(0.72, 0.6, 0.47, 1.0);
uniform vec4 rock_b : source_color = vec4(0.5, 0.4, 0.36, 1.0);
uniform vec4 crack : source_color = vec4(0.25, 0.2, 0.27, 1.0);
uniform vec4 grass_a : source_color = vec4(0.5, 0.62, 0.25, 1.0);
uniform vec4 grass_b : source_color = vec4(0.3, 0.46, 0.24, 1.0);
uniform vec4 lime : source_color = vec4(0.97, 0.95, 0.88, 1.0);
uniform float band = 0.05;    // the smaller, the higher the blocks
uniform float columns = 0.0;  // 1: tall narrow pillars
uniform float limewash = 1.0; // 0: none, whatever the mesh says
uniform bool summed = false;  // true under a sun without shadows, as in the mirror: see kite.gdshader
uniform float px = 2.0;       // ink at 1080p

varying vec3 wp;
varying vec3 wn;
varying vec3 lp;
varying vec3 gap;
varying vec3 dark;
varying vec3 given;
varying float clear;
varying vec3 whole;

void vertex() {
	lp = VERTEX;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

// How much ink lies here: `away` metres from the line, `wide` its half width, `dot_` metres in one pixel.
float inked(float away, float wide, float dot_) {
	float shown = max(wide, dot_ * 0.5);
	return (1.0 - smoothstep(shown - dot_ * 0.5, shown + dot_ * 0.5, away)) * clamp(wide / (dot_ * 0.5), 0.0, 1.0);
}

// A few blades drawn on the ground that stand up towards the eye. 0 or 1.
float tufts(vec2 at, vec2 eye, float flat_, float dot_) {
	const float CELL = 5.0;
	ivec2 cell = ivec2(floor(at / CELL));
	vec3 chance = lb_rand(lb_mix(cell.x, 71, cell.y));
	if (chance.z > 0.4) {
		return 0.0;
	}
	vec2 from = at - (vec2(cell) + 0.35 + 0.3 * chance.xy) * CELL;
	vec2 away = normalize(at - eye);
	// Seen flat, a drawing on the ground has to be long to look upright.
	float tall = (0.5 + chance.x * 0.35) * min(1.0 / max(flat_, 0.12), 3.0);
	vec2 q = vec2(dot(from, vec2(-away.y, away.x)), dot(from, away) / tall);
	float ink = 0.0;
	for (int k = -2; k <= 2; k++) {
		float high = 1.0 - 0.14 * abs(float(k)) - 0.1 * chance.y;
		float t = clamp(q.y / high, 0.0, 1.0);
		float off = abs(q.x - float(k) * (0.07 + 0.2 * t * t));
		float room = step(0.0, q.y) * step(q.y, high);
		ink = max(ink, room * inked(off, 0.05 * (1.0 - t * 0.8), dot_));
	}
	return ink;
}

void fragment() {
	vec4 h = kw_land(wp, CAMERA_POSITION_WORLD);
	ALBEDO = vec3(0.0);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	gap = vec3(0.0);
	dark = vec3(0.0);
	given = vec3(0.0);
	clear = 0.0;
	whole = vec3(0.0);
	if (h.a > 0.99) { // nothing but haze or a dark shape to see, as inside a cloud: no more work
		EMISSION = h.rgb;
	} else {
		vec3 n = normalize(wn);
		float far = length(wp - CAMERA_POSITION_WORLD);
		float dot_ = 2.0 * far / (VIEWPORT_SIZE.y * abs(PROJECTION_MATRIX[1][1]));
		float line = an_wide(far, PROJECTION_MATRIX[1][1], px, 0.4, 900.0);

		// Rock
		vec2 size = lb_size(band, columns);
		vec3 edge;
		vec3 middle;
		uint beside;
		uint block = lb_block(lp, size, edge, middle, beside);
		vec3 own = lb_rand(block);
		vec3 next = lb_rand(block ^ beside);
		float steep = smoothstep(0.92, 0.75, abs(n.y)); // a bed seen from above has no edge
		// Some joints are only a thin line, so that blocks of many sizes appear.
		float ink = max(inked(edge.x, line * (next.x < 0.3 ? 0.3 : 1.0), dot_), inked(edge.y, line * (own.y < 0.2 ? 0.3 : 1.0), dot_) * steep);
		vec3 col = mix(rock_b.rgb, rock_a.rgb, own.z < 0.3 ? 0.2 : own.z < 0.6 ? 0.6 : 1.0);
		// Every block lies a little differently, and one of its corners is cut off.
		vec3 lean = (lb_rand(lb_mix(int(block >> 8u), 1, 2)) - 0.5) * vec3(1.0, 0.7, 1.0);
		vec3 cut = normalize((lb_rand(lb_mix(int(block >> 8u), 5, 9)) - 0.5) * vec3(2.0, 1.4, 2.0) + vec3(0.001));
		float over = dot(middle, cut) - size.y * mix(0.18, 0.42, own.x);
		vec3 face = normalize(n + lean * 0.7 + (over > 0.0 ? cut * 0.8 - vec3(0.0, 0.25, 0.0) : vec3(0.0)));
		ink = max(ink, inked(abs(over), line * 0.3, dot_) * step(over, 0.4));
		float open = smoothstep(0.32, 0.36, COLOR.r + (own.x - 0.5) * 0.12);
		// Its underside lies in shade, higher at one end than at the other.
		float under = edge.z - size.y * (0.1 + 0.16 * own.y) - 0.12 * dot(middle.xz, lean.xz * 2.0) - 0.5 * sin(dot(lp.xz, vec2(0.9, 0.7)));
		open *= step(0.0, under);
		// Planes show in shade too, as flat tones of the stone itself.
		col *= (under < 0.0 ? 0.8 : 1.0) * (over > 0.0 ? 1.13 : 1.0) * (COLOR.r < 0.34 + own.x * 0.1 ? 0.86 : 1.0);
		// Damp and where water runs: darker and cooler, ending block by block. Limewash 0.18 means damp.
		// Where no sun dries it: darker and cooler, ending block by block. Plain stone is 0.18, damp is 0: see sky/rock_shape.gd.
		col *= mix(vec3(1.0), vec3(0.66, 0.71, 0.75), step(COLOR.b, 0.11 - own.y * 0.08));
		// Limewash is brushed on whole blocks.
		col = mix(col, lime.rgb, step(0.35 + own.y * 0.4, COLOR.b * limewash));

		// Soil under the lip, then grass with blades hanging over the rim, longest where the edge is sharp.
		float along = abs(n.x) > abs(n.z) ? lp.z : lp.x;
		float blade = abs(fract(along * 0.62) - 0.5) * 2.0;
		blade = mix(blade, abs(fract(along * 0.37 + 0.3) - 0.5) * 2.0, 0.4);
		float up = n.y + (texture(nz, lp.xz * 0.02).r - 0.5) * 0.3;
		float grown = step(0.5, COLOR.a);
		float grass = up - mix(0.66, mix(0.42, 0.08, smoothstep(0.15, 0.5, COLOR.g)), blade * blade * smoothstep(0.6, 0.2, dot_));
		float soil = grass + 0.13;
		// A ledge only a few pixels high has no room for soil and ink: they would run together into a dark scribble.
		float room = 1.0 - smoothstep(0.04, 0.1, fwidth(n.y));
		if (grown > 0.5 && soil > 0.0 && (room > 0.5 || grass > 0.0)) {
			col = rock_b.rgb * 0.72;
			face = n;
			ink = inked(soil / max(fwidth(soil), 0.0001) * dot_, line * 0.5, dot_) * room;
			open *= step(0.07, -grass); // the lip throws a hard shade on what is right under it
		}
		if (grown > 0.5 && grass > 0.0) {
			float patch_ = texture(nz, lp.xz * 0.013).r * 0.7 + texture(nz, lp.xz * 0.05).r * 0.3;
			col = mix(grass_a.rgb, mix(grass_a.rgb, grass_b.rgb, 0.45), smoothstep(0.55, 0.565, patch_));
			face = n;
			open = smoothstep(0.2, 0.24, COLOR.r);
			float rim = grass / max(fwidth(grass), 0.0001) * dot_;
			ink = inked(rim, line, dot_) * smoothstep(420.0, 200.0, far) * step(n.y, 0.9) * room;
			float seen = smoothstep(150.0, 90.0, far) * step(0.8, n.y);
			if (seen > 0.0) {
				ink = max(ink, tufts(lp.xz, lp.xz + CAMERA_POSITION_WORLD.xz - wp.xz, abs(normalize(wp - CAMERA_POSITION_WORLD).y), dot_) * seen * 0.75);
			}
		}

		// Rock shades without a tint of its own in the approved picture, grass by its hue.
		vec3 shade = grown > 0.5 && grass > 0.0 ? an_shade(col) : mix(vec3(0.70, 0.685, 0.70), an_shade(col), step(0.8, col.b));
		dark = col * shade * an_day();
		gap = col * (1.0 - shade) * open;
		vec3 line_col = an_ink(col) * an_day();
		dark = mix(dark, line_col, ink);
		gap *= 1.0 - ink;
		given = an_screen(dark, AN_WHITE);
		EMISSION = given;
		NORMAL = normalize((VIEW_MATRIX * vec4(face, 0.0)).xyz);
		// The foot of an island goes soft in the sea of cloud.
		float big = texture(nz, lp.xz * 0.011).r;
		float sink = 1.0 - smoothstep(-30.0, 34.0, wp.y - cloud_y + (big - 0.5) * 50.0);
		vec4 o = vec4(mix(h.rgb, mix(an_keep(cloud_mid.rgb), h.rgb, h.a), sink), max(h.a, sink));
		KW_LAND(o)
		whole = EMISSION;
		clear = (1.0 - o.a) * kw_under(wp, n.y);
	}
}

void light() {
	// The sun over land has shadows, see anime.gdshader.
	vec3 lit = dark + gap * an_sun(LIGHT_COLOR);
	vec3 more = (an_screen(lit, AN_WHITE) - given) * clear;
	SPECULAR_LIGHT += (summed ? an_square(whole + more) - an_square(whole) : an_square(more)) * an_lit(dot(NORMAL, LIGHT), ATTENUATION);
}

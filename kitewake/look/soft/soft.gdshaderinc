// The painted look (D45): rounded light and painted colour for the world, two clear tones for whatever matters to play.
// Rules: project/art/kitewake/look-guide.md. Needs sky/shaders/world.gdshaderinc and look/anime.gdshaderinc before it.
// Define SOFT_TOON before it for people, kites and animals. By art.
global uniform vec3 soft_sun;    // light of the sun, of the sky from above, and thrown back by the ground. Set by
global uniform vec3 soft_sky;    // sky/light.gd for the hour, from its table HOURS
global uniform vec3 soft_ground;
global uniform vec4 soft_wind;   // direction x and z, metres a second, strength (a third with "Less motion")

global uniform sampler2D soft_strokes : repeat_enable, filter_linear_mipmap_anisotropic; // painted by props: plaster, straw, wood, rock

const float SO_WHITE = 1.0; // tonemap_white in sky/light.gd
const float SO_MORNING = 0.446; // weight of soft_sky on a clear morning

const int S_CLOTH = 0; const int S_SKIN = 1; const int S_HAIR = 2; const int S_LEATHER = 3; const int S_WOOD = 4;
const int S_STONE = 5; const int S_LEAF = 6; const int S_STRAW = 7; const int S_PLASTER = 8; const int S_METAL = 9;
const int S_SAIL = 10; const int S_MEADOW = 11; const int S_CLAY = 12; const int S_GLOW = 13;
const int S_RUBBLE = 14; const int S_BLOCKS = 15; const int S_BRICK = 16;
// Clay: coloured plaster and tiles, keeps its colour, no moss. Glow: embers and lit windows, no shade. The last three: laid walls.

// What light() needs. Godot lets no function touch a varying, so it travels in a struct.
varying vec3 so_col_; varying vec3 so_amb_; varying vec3 so_n_; varying vec3 so_thin_; varying vec3 so_gloss_;
struct Soft { vec3 col; vec3 amb; vec3 n; vec3 thin; vec3 gloss; }; // gloss: roughness, strength, where it is broken
#define SOFT_PUT(k) { so_col_ = (k).col; so_amb_ = (k).amb; so_n_ = (k).n; so_thin_ = (k).thin; so_gloss_ = (k).gloss; }
#define SOFT_GET Soft(so_col_, so_amb_, so_n_, so_thin_, so_gloss_)

// ---- Wind: grass, leaves and the light on a meadow follow the same waves. 0 calm to 1 gust.
float so_gust(vec2 at) {
	vec2 d = soft_wind.xy;
	vec2 q = vec2(dot(at, d) - kw_time * soft_wind.z, dot(at, vec2(-d.y, d.x)));
	return smoothstep(0.36, 0.66, textureLod(nz, q * vec2(0.0095, 0.0036), 1.0).r);
}
// How far a tip `high` metres above its root moves. `chance` 0 to 1 for each plant.
vec3 so_bend(vec2 root, float high, float chance) {
	float gust = so_gust(root);
	float shake = sin(kw_time * (3.1 + chance * 1.7) + chance * 40.0 + root.x * 0.7) * 0.10;
	float lean = (0.10 + 0.55 * gust + shake * (0.4 + gust)) * soft_wind.w;
	return vec3(soft_wind.x * lean, -0.35 * lean * lean, soft_wind.y * lean) * high;
}

// ---- Colour
float so_strokes(vec3 p, vec3 n, float s) { // long brush strokes that turn slowly
	vec3 w = pow(abs(n), vec3(4.0));
	w /= w.x + w.y + w.z;
	vec2 u = w.y > 0.5 ? p.xz : (w.x > w.z ? p.zy : p.xy);
	float t = floor(textureLod(nz, u * s * 0.03, 2.0).r * 7.0) * 0.5 + (w.y > 0.5 ? 0.4 : 1.1);
	u = mat2(vec2(cos(t), sin(t)), vec2(-sin(t), cos(t))) * u * s;
	return texture(nz, u * vec2(0.07, 0.35)).r;
}
// The painted strokes of a material, 0.5 on average. `tile`: metres that one picture covers. They run down a wall or a
// roof. Directions go in steps, so that nothing swims where a wall bends.
vec4 so_brush(vec3 p, vec3 n, float tile) {
	vec2 u = p.xz;
	if (abs(n.y) < 0.92) {
		float turn = floor(atan(n.x, n.z) / 0.7854 + 0.5) * 0.7854;
		float steep = max(ceil(sqrt(1.0 - n.y * n.y) * 4.0) * 0.25, 0.25);
		u = vec2(p.x * cos(turn) - p.z * sin(turn), -p.y / steep);
	}
	return texture(soft_strokes, u / tile);
}
// A meadow at a place: sunny tops, hollows, a little dry grass. No light in it.
vec3 so_meadow(vec2 at) {
	float a = texture(nz, at * 0.0060).r;
	float b = texture(nz, at * 0.019 + 0.3).r;
	float c = texture(nz, at * 0.085).r;
	vec3 col = mix(vec3(0.560, 0.700, 0.320), vec3(0.700, 0.760, 0.390), smoothstep(0.36, 0.64, a * 0.6 + b * 0.4));
	col = mix(col, vec3(0.440, 0.620, 0.340), smoothstep(0.50, 0.72, b * 0.7 + (1.0 - a) * 0.4) * 0.8);
	col = mix(col, vec3(0.855, 0.805, 0.555), smoothstep(0.58, 0.74, a) * 0.30);
	return col * (0.92 + 0.16 * c);
}
// For whatever has no mark of its own.
int so_guess(vec3 c) {
	float most = max(max(c.r, c.g), c.b);
	float sat = (most - min(min(c.r, c.g), c.b)) / max(most, 0.01);
	if (c.g > c.r * 1.04 && c.g > c.b * 1.15) return S_LEAF;
	if (c.b > c.g * 1.2 && c.r > c.g) return S_CLOTH;
	if (most > 0.8 && sat < 0.25) return S_PLASTER;
	if (c.r > 0.6 && sat > 0.48 && c.g > c.r * 0.73 && c.g < c.r * 0.9) return S_METAL; // brass, of bells above all
	if (c.r > 0.6 && sat > 0.35) return S_STRAW;
	return sat < 0.16 ? S_STONE : S_WOOD;
}
// ---- Walls laid in stone. `along`: metres along the wall, from the model (UV.y). `high_`: height in the world.
float so_dice(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
// kind S_RUBBLE: small flat stones, thick and thin. S_BLOCKS: larger squared ones. Another setting: another line here.
vec3 so_courses(vec3 col, int kind, float along, float high_) {
	bool rubble = kind == S_RUBBLE;
	bool brick = kind == S_BRICK; // bricks, all one size
	if (!rubble && !brick && kind != S_BLOCKS) return col;
	vec2 at = vec2(along, high_);
	vec2 s = brick ? vec2(0.42, 0.17) : rubble ? vec2(0.40, 0.17) : vec2(0.58, 0.34); // the usual stone, wide and high
	float loose = brick ? 0.12 : rubble ? 1.0 : 0.35;                      // 0 squared to 1 rough
	vec2 wide = max(fwidth(at), vec2(0.0001)); // metres in a pixel, along and up
	float slant = smoothstep(0.35, 0.8, wide.x / s.x); // a wall seen from the side: the upright joints go first, the courses stay
	float even = 1.0 / (rubble || brick ? 0.905 + 0.019 * slant - 0.145 * wide.y / s.y : 0.959 + 0.027 * slant - 0.18 * wide.y / s.y); // the wall keeps its colour on average
	vec2 rough = vec2(texture(nz, at * 0.21).r, texture(nz, at * 0.21 + 0.4).r) - 0.5;
	vec2 q = at + rough * loose * s.y * 0.7; // no course is quite level
	float two = floor(q.y / (2.0 * s.y)); // courses go in pairs, one higher than the other
	float split = brick ? 0.5 : mix(0.38, 0.62, so_dice(vec2(two, 7.0)));
	float up = fract(q.y / (2.0 * s.y));
	float top = step(split, up);
	float high = 2.0 * s.y * mix(split, 1.0 - split, top);
	float y = (up - top * split) * 2.0 * s.y;
	float row = two * 2.0 + top;
	float length_ = s.x * (brick ? 1.0 : mix(0.8, 1.25, so_dice(vec2(row, 3.0))));
	float odd = brick ? 0.12 : 0.5;
	float x = q.x / length_ + so_dice(vec2(row, 1.0)) * 9.0;
	float n = floor(x);
	float a = n + (so_dice(vec2(n, row)) - 0.5) * odd; // the joints stand at odd distances
	float b = n + 1.0 + (so_dice(vec2(n + 1.0, row)) - 0.5) * odd;
	if (x < a) { b = a; n -= 1.0; a = n + (so_dice(vec2(n, row)) - 0.5) * odd; }
	else if (x > b) { a = b; n += 1.0; b = n + 1.0 + (so_dice(vec2(n + 1.0, row)) - 0.5) * odd; }
	vec2 id = vec2(n, row);
	if (so_dice(id + 17.0) < loose * 0.45) { // two thin ones instead of a thick one
		high *= 0.5;
		float upper = step(high, y);
		y -= upper * high;
		id += upper * 0.5;
	}
	vec2 half_ = vec2((b - a) * length_, high) * 0.5;
	vec2 c = abs(vec2((x - a) * length_, y) - half_) - half_ + 0.045;
	c.x -= slant;
	float soft = c.x > c.y ? wide.x : wide.y;
	float edge = length(max(c, 0.0)) + min(max(c.x, c.y), 0.0) - 0.045; // 0 at the rim of the stone, less inside
	float joint = smoothstep(-0.022 - soft, -0.006 + soft * 0.5, edge);
	float tone = mix(so_dice(id + 41.0), 0.5, slant);
	float left_ = 0.0; // old plaster on the bricks, where the model's colour goes from brick to sand: ragged, bricks show through
	vec3 sand = col;
	if (brick) {
		float much = smoothstep(0.54, 0.65, col.b / max(col.r, 0.001)) * smoothstep(0.50, 0.62, col.r);
		col *= mix(vec3(1.0), vec3(0.78, 0.63, 0.61), much);
		float torn = much + (texture(nz, at * 0.17 + 0.3).r - 0.5) * 1.1 + (texture(nz, at * 0.9).r - 0.5) * 0.5;
		left_ = smoothstep(0.50, 0.50 + 0.03 + wide.y * 0.6, torn) * step(0.02, much);
		sand = col * vec3(1.28, 1.59, 1.64) * (0.97 + 0.12 * (texture(nz, at * 0.4).r - 0.5));
		col *= 1.0 - 0.16 * smoothstep(0.38, 0.50, torn) * step(0.02, much); // its edge throws a little shade
	}
	vec3 stone = col * mix(brick ? 0.85 : 0.91, brick ? 1.13 : 1.09, tone) * mix(vec3(0.98, 1.0, 1.02), vec3(1.02, 1.0, 0.97), mix(so_dice(id + 5.0), 0.5, slant));
	if (brick) stone *= 1.0 - 0.24 * step(0.94, so_dice(id + 77.0)) * (1.0 - slant); // one fired too long
	stone *= 1.0 + 0.05 * smoothstep(0.0, high * 0.5, y - high * 0.5); // the rounded upper side is a little paler
	return mix(mix(col, mix(stone, col * 0.70, joint) * even, smoothstep(0.75, 0.28, wide.y / s.y)), sand, left_);
}
// `p` metres on the thing, `fine` how many times smaller than on land its pattern is.
vec3 so_painted(vec3 col, int kind, vec3 p, float fine, vec3 n) {
	if (kind == S_LEAF || kind == S_MEADOW || kind == S_CLOTH || kind == S_GLOW) return col;
	float dots = 1.0 / max(length(fwidth(p)), 0.0001); // pixels in a metre
	float big = kw_tri(p, n, 0.010 * fine);
	float mid = kw_tri(p + 5.0, n, 0.035 * fine);
	float s1 = so_strokes(p, n, 0.30 * fine);
	float s2 = mix(0.5, so_strokes(p + 3.0, n, 1.0 * fine), smoothstep(8.0, 60.0, dots));
	float k = (mid - 0.5) * 0.7 + (s1 - 0.5) * 0.45 + (s2 - 0.5) * 0.25;
	if (kind == S_STONE) {
		vec3 other = mix(col * vec3(1.05, 1.0, 0.93), col * vec3(0.86, 0.94, 1.02), smoothstep(0.36, 0.64, big + k * 0.3));
		col = mix(other, col, 0.75 * smoothstep(0.50, 0.80, dot(col, AN_WEIGHT))); // pale stone shows it as blotches
		col *= 1.0 + k * 0.40;
		col = mix(col, vec3(0.58, 0.64, 0.42), smoothstep(0.35, 0.8, n.y) * smoothstep(0.48, 0.62, mid) * 0.5);
	} else if (kind == S_RUBBLE || kind == S_BLOCKS || kind == S_BRICK) { // the colour is laid in so_courses, here only the brush goes over it
		col *= 1.0 + k * 0.22;
	} else if (kind == S_PLASTER) {
		float l = dot(col, AN_WEIGHT); // less yellow than the models' lime
		col = mix(col, l * vec3(1.01, 1.0, 0.975), 0.55) * (0.99 + (mid - 0.5) * 0.06);
		col *= mix(1.0, so_brush(p, n, 2.4 * 2.5 / fine).r * 2.0, 1.2);
		col = mix(col, col * vec3(0.93, 0.915, 0.885), smoothstep(0.5, 0.68, big * 0.6 + mid * 0.4));
	} else if (kind == S_CLAY) {
		col *= mix(1.0, so_brush(p, n, 2.4 * 2.5 / fine).r * 2.0, 0.8) * (0.96 + (mid - 0.5) * 0.16);
	} else if (kind == S_STRAW) {
		col *= mix(1.0, so_brush(p, n, 1.6 * 2.5 / fine).g * 2.0, 1.0) * (1.0 + (mid - 0.5) * 0.35);
	} else if (kind == S_WOOD) {
		col *= mix(1.0, so_brush(p, n, 1.2 * 2.5 / fine).b * 2.0, 1.1) * (1.0 + (mid - 0.5) * 0.2);
	}
	return col;
}

// ---- Light
// `col` screen colour, `n` world, `open` 0 in a corner to 1.
Soft so_made(vec3 col, int kind, vec3 p, float fine, vec3 n, float open, mat4 view) {
	Soft m;
	m.thin = vec3(0.0);
	m.gloss = vec3(0.8, 0.0, 1.0);
	float hour_ = dot(soft_sky, AN_WEIGHT) / SO_MORNING;
	m.n = normalize((view * vec4(n, 0.0)).xyz);
#ifdef SOFT_TOON
	hour_ = pow(max(hour_, 0.0001), 0.8);
	m.col = an_square(clamp(col, 0.0, 1.0));
	if (kind == S_HAIR) m.gloss.y = -1.0; // its lights are painted on the strands; below 0 so_lit gives dark hair a weak, cool rim
	if (kind == S_METAL) m.gloss.xy = vec2(0.24, 2.0);
	if (kind == S_LEATHER) m.gloss.xy = vec2(0.36, 0.5);
	if (kind == S_SAIL) m.thin = vec3(0.60, 0.46, 0.28);
	if (kind != S_SKIN) m.gloss.z = fract(kw_tri(p, n, 0.5 * fine) * 6.0);
	m.amb = m.col * (kind == S_SKIN ? soft_sky * 0.30 + vec3(0.54, 0.375, 0.375) * hour_ : soft_sky * 0.54 + vec3(0.32, 0.30, 0.36) * hour_);
#else
	col = so_painted(col, kind, p, fine, n);
	m.col = an_square(clamp(col, 0.0, 1.0));
	if (kind == S_LEAF || kind == S_MEADOW) m.thin = vec3(0.20, 0.26, 0.06);
	if (kind == S_SAIL) m.thin = vec3(0.6, 0.48, 0.32);
	if (kind == S_METAL) { // rounded metal: darker where it turns away and down; the highlight is in so_lit
		m.gloss = vec3(0.0, 1.0, kw_tri(p, n, 0.12 * fine));
		m.col *= mix(0.75, 1.0, smoothstep(0.05, 0.75, m.n.z)) * mix(0.72, 1.06, smoothstep(-0.55, 0.45, n.y));
	}
	m.amb = m.col * mix(soft_ground, soft_sky, smoothstep(0.1, 0.95, n.y * 0.5 + 0.5)) * mix(0.55, 1.0, open);
#endif
	return m;
}
vec3 so_tone(vec3 l) { // light to screen
#ifdef SOFT_TOON
	l = l / (1.0 + max(l - 0.75, vec3(0.0)) * 0.7);
#else
	l = l * (1.0 + l * 0.12) / (1.0 + l * 0.46);
#endif
	return an_root(clamp(l, 0.0, 1.0));
}
float so_shine(vec3 n, vec3 l, vec3 v, float rough) {
	vec3 h = normalize(l + v);
	float a = rough * rough;
	float d = dot(n, h);
	float q = d * d * (a * a - 1.0) + 1.0;
	return a * a / (3.14159 * q * q) * 0.25 * clamp(dot(n, l) * 4.0, 0.0, 1.0);
}
// What the sun adds.
vec3 so_lit(Soft m, vec3 l, vec3 v, float att) {
	float side = dot(m.n, l);
#ifdef SOFT_TOON
	float lit = smoothstep(0.0, 0.09, side) * smoothstep(0.25, 0.65, att);
	vec3 more = m.col * soft_sun * 0.45 * lit;
	more += m.col * m.thin * soft_sun * 0.5 * smoothstep(0.0, 0.15, -side) * smoothstep(0.2, 0.7, att);
	float s = so_shine(m.n, l, v, m.gloss.x) * m.gloss.y;
	more += mix(vec3(1.0, 0.95, 0.85), m.col * 2.2, 0.55) * smoothstep(0.18, 0.24, s) * step(0.42, m.gloss.z) * lit * min(m.gloss.y, 1.0) * 0.22 * soft_sun;
	float edge = 1.0 - clamp(dot(m.n, v), 0.0, 1.0); // a thin rim, on the lit side only
	vec3 thin_ = m.col * 0.6 + (m.gloss.y < 0.0 ? mix(vec3(0.018, 0.026, 0.045), vec3(0.25), smoothstep(0.03, 0.14, dot(m.col, AN_WEIGHT))) : vec3(0.25));
	return more + thin_ * soft_sun * 0.42 * smoothstep(0.70, 0.76, edge) * smoothstep(0.05, 0.25, side) * lit;
#else
	float w = clamp((side + 0.16) / 1.16, 0.0, 1.0);
	w = mix(w, smoothstep(0.0, 0.7, w), 0.5);
	float shine = m.gloss.y * smoothstep(0.80, 1.0, dot(m.n, normalize(l + v)) + (m.gloss.z - 0.5) * 0.02); // one broad soft light, no mirror
	return shine * shine * smoothstep(0.05, 0.85, att) * soft_sun * (m.col * 0.9 + 0.10 * vec3(1.0, 0.94, 0.82))
		+ m.col * soft_sun * (w * smoothstep(0.05, 0.85, att) + m.thin * clamp(-side + 0.2, 0.0, 1.0) * mix(0.3, 1.0, att));
#endif
}
// For SPECULAR_LIGHT. A sun WITH shadows is added on the screen after gamma, one without is summed as light.
// `given` is what EMISSION had before haze, `whole` after it.
vec3 so_light(Soft m, vec3 l, vec3 v, float att, vec3 given, vec3 whole, float clear, bool summed) {
	vec3 more = max((an_screen(so_tone(m.amb + so_lit(m, l, v, att)), SO_WHITE) - given) * clear, vec3(0.0));
	return summed ? an_square(whole + more) - an_square(whole) : an_square(more);
}
vec3 so_faced(vec3 n, vec3 to_eye) {
	n = normalize(n);
	return dot(n, to_eye) < 0.0 ? -n : n;
}

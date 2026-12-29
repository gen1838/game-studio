// ---- Walls laid in stone. `along`: metres along the wall, from the model (UV.y). `high_`: height in the world.
float so_dice(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
// kind S_RUBBLE: small flat stones, thick and thin. S_BLOCKS: larger squared ones. Another setting: another line here.
vec3 so_courses(vec3 col, int kind, float along, float high_) {
	bool rubble = kind == S_RUBBLE;
	if (!rubble && kind != S_BLOCKS) return col;
	vec2 at = vec2(along, high_);
	vec2 s = rubble ? vec2(0.40, 0.17) : vec2(0.58, 0.34); // the usual stone, wide and high
	float loose = rubble ? 1.0 : 0.35;                      // 0 squared to 1 rough
	float wide = max(length(fwidth(at)), 0.0001); // metres in a pixel
	float even = 1.0 / (rubble ? 0.912 - 0.20 * wide / s.y : 0.967 - 0.245 * wide / s.y); // the wall keeps its colour on average
	vec2 rough = vec2(texture(nz, at * 0.21).r, texture(nz, at * 0.21 + 0.4).r) - 0.5;
	vec2 q = at + rough * loose * s.y * 0.7; // no course is quite level
	float two = floor(q.y / (2.0 * s.y)); // courses go in pairs, one higher than the other
	float split = mix(0.38, 0.62, so_dice(vec2(two, 7.0)));
	float up = fract(q.y / (2.0 * s.y));
	float top = step(split, up);
	float high = 2.0 * s.y * mix(split, 1.0 - split, top);
	float y = (up - top * split) * 2.0 * s.y;
	float row = two * 2.0 + top;
	float length_ = s.x * mix(0.8, 1.25, so_dice(vec2(row, 3.0)));
	float x = q.x / length_ + so_dice(vec2(row, 1.0)) * 9.0;
	float n = floor(x);
	float a = n + (so_dice(vec2(n, row)) - 0.5) * 0.5; // the joints stand at odd distances
	float b = n + 1.0 + (so_dice(vec2(n + 1.0, row)) - 0.5) * 0.5;
	if (x < a) { b = a; n -= 1.0; a = n + (so_dice(vec2(n, row)) - 0.5) * 0.5; }
	else if (x > b) { a = b; n += 1.0; b = n + 1.0 + (so_dice(vec2(n + 1.0, row)) - 0.5) * 0.5; }
	vec2 id = vec2(n, row);
	if (so_dice(id + 17.0) < loose * 0.45) { // two thin ones instead of a thick one
		high *= 0.5;
		float upper = step(high, y);
		y -= upper * high;
		id += upper * 0.5;
	}
	vec2 half_ = vec2((b - a) * length_, high) * 0.5;
	vec2 c = abs(vec2((x - a) * length_, y) - half_) - half_ + 0.045;
	float edge = length(max(c, 0.0)) + min(max(c.x, c.y), 0.0) - 0.045; // 0 at the rim of the stone, less inside
	float joint = smoothstep(-0.022 - wide, -0.006 + wide * 0.5, edge);
	float tone = so_dice(id + 41.0);
	vec3 stone = col * mix(0.91, 1.09, tone) * mix(vec3(0.98, 1.0, 1.02), vec3(1.02, 1.0, 0.97), so_dice(id + 5.0));
	stone *= 1.0 + 0.05 * smoothstep(0.0, high * 0.5, y - high * 0.5); // the rounded upper side is a little paler
	return mix(col, mix(stone, col * 0.70, joint) * even, smoothstep(0.75, 0.28, wide / s.y));
}

# Makes the painted versions from the present shaders, so that places, sizes and timing stay the same.
W='/tmp/claude-0/s/599889995537/scratchpad/effects-artist/'
E=W+'game/kitewake/look/effects/'; O=W+'soft_new/'
def make(name,subs,head):
    s=open(E+name+'.gdshader').read()
    for a,b in subs:
        assert s.count(a)==1,(name,s.count(a),a); s=s.replace(a,b)
    open(O+'soft_'+name+'.gdshader','w').write('// The painted look\'s version of look/effects/'+name+'.gdshader: same places, sizes, timing and inputs, other paint.\n// '+head+'\n'+s)
make('marks',[
 ('uniform vec4 ink : source_color = vec4(0.13, 0.11, 0.13, 1.0);\nuniform float ink_px = 2.4;','uniform vec4 ink : source_color = vec4(0.13, 0.11, 0.13, 1.0); // not used here\nuniform float ink_px = 2.4;\nconst vec3 AIR_LINE = vec3(0.25, 0.40, 0.60);'),
 ('	float thin = 9.0;','	vec3 edge_ = vec3(0.0);\n	float feather = 0.5; // pixels\n	float strong = 1.0;\n	float thin = 9.0;'),
 ('		paint = length(p) < reach * 0.55 ? pale.rgb : mark_paint;','		paint = mix(pale.rgb, mark_paint, smoothstep(reach * 0.30, reach * 0.72, length(p)));\n		edge_ = vec3(0.86, 0.42, 0.10);\n		thin = 1.5;'),
 ('		paint = over > 0.0 ? mark_paint : mark_paint * an_shade(mark_paint);\n','		paint = over > 0.0 ? mark_paint : mark_paint * an_shade(mark_paint);\n		edge_ = mark_paint * vec3(0.55, 0.47, 0.47);\n		thin = 1.2;\n'),
 ('		thin = 1.4;','		thin = 1.0;\n		edge_ = AIR_LINE;'),
 ('			shade = max(shade, r - length(p - at - vec2(0.07, 0.10)));','			shade = max(shade, r - length(p - at - vec2(0.10, 0.15)));'),
 ('		paint = shade > 0.0 ? mark_paint : mark_paint * an_shade(mark_paint);','		// Dust and cloud: round light, no line, an edge that is lost in the air.\n		paint = mix(mark_paint * vec3(0.56, 0.69, 0.86), mark_paint, smoothstep(-0.10, 0.12, shade));\n		feather = max(0.055 * one, 0.8);\n		strong = 0.95;\n		thin = 0.0;'),
 ('		line = ink_px + 0.6;','		line = ink_px;\n		edge_ = AIR_LINE;'),
 ('	if (inside < -0.45) {','	if (inside < -feather * 0.9) {'),
 ('	vec3 c = mix(ink.rgb, paint, smoothstep(line - 0.5, line + 0.5, inside));','	vec3 c = kind == PUFF ? paint : mix(edge_, paint, smoothstep(line - 0.7, line + 0.7, inside));'),
 ('	ALPHA = clamp(inside + 0.5, 0.0, 1.0);\n}','	ALPHA = clamp(inside / (2.0 * feather) + 0.5, 0.0, 1.0) * strong;\n}'),
],'Coloured lines instead of ink; dust and splashes are soft.')
make('bolt',[
 ('	c = mix(ink.rgb, c, smoothstep(line - 0.5, line + 0.5, inside));','	c = mix(mix(vec3(0.62, 0.33, 0.04), vec3(0.42, 0.02, 0.07), theirs), c, smoothstep(line - 0.5, line + 0.5, inside));'),
 ('clamp(sizes.x * 0.28, 1.2, 2.4)','clamp(sizes.x * 0.22, 1.0, 1.9)'),
],'A thin line of its own deep colour instead of ink: dark red, or amber for yours.')
make('wake_lines',[
 ('const vec3 PALE_INK = vec3(0.16, 0.26, 0.44);\nconst vec3 GOLD_INK = vec3(0.33, 0.17, 0.06);','const vec3 PALE_LOW = vec3(0.22, 0.41, 0.66); // its lower side: the sky in the air\nconst vec3 GOLD_LOW = vec3(0.94, 0.58, 0.10);'),
 ('	float ink = min(1.5 * VIEWPORT_SIZE.y / 1080.0, broad * wide / pixel * 0.42);\n	vec3 body = mix(mix(PALE, GOLD, gold), mix(PALE_INK, GOLD_INK, gold), 1.0 - smoothstep(ink - 0.5, ink + 0.5, inside));','	// Round like a thread of air: light above, blue below, soft towards both sides.\n	float round_ = side / max(broad, 0.05);\n	vec3 body = mix(mix(PALE, GOLD, gold), mix(PALE_LOW, GOLD_LOW, gold), smoothstep(-0.35, 0.45, round_ * low));'),
 ('	float inside = (broad - abs(side)) * wide / pixel;\n	if (inside < -0.45) {','	float inside = (broad - abs(side)) * wide / pixel;\n	if (inside < -0.8) {'),
 ('	ALPHA = clamp(inside + 0.5, 0.0, 1.0);','	ALPHA = clamp(inside / 1.8 + 0.45, 0.0, 1.0);'),
 ('varying float gold;','varying float gold;\nvarying float low;        // which side is the lower one'),
 ('	side = UV.y * (wide + pixel) / max(wide, 0.001);','	low = across.y > 0.0 ? -1.0 : 1.0;\n	side = UV.y * (wide + pixel) / max(wide, 0.001);'),
],'No ink: threads of air, light above and blue below, or gold for whoever rides them.')
make('speed_lines',[
 ('const vec3 INK = vec3(0.30, 0.42, 0.58);','const vec3 LOW = vec3(0.22, 0.41, 0.66);'),
 ('	if (inside < -0.45) {','	if (inside < -0.9) {'),
 ('	float held = ink * edge_held(along, side, seed_of);\n	vec3 body = mix(WHITE, INK, (1.0 - smoothstep(held - 0.5, held + 0.5, inside)) * smoothstep(0.0, 0.4, held));','	vec3 body = mix(WHITE, LOW, smoothstep(-0.35, 0.35, side / wide));'),
 ('	ALPHA = clamp(inside + 0.5, 0.0, 1.0) * 0.85','	ALPHA = clamp(inside / 1.6 + 0.45, 0.0, 1.0) * 0.92'),
 ('	wide = mix(2.4, 3.2, strong) * line;','	wide = mix(3.0, 4.2, strong) * line;'),
],'No ink: soft white strokes with a blue side.')
make('streaks',[
 ('const vec3 EDGE = vec3(0.26, 0.37, 0.53);','const vec3 EDGE = vec3(0.32, 0.51, 0.73);'),
 ('	float held = v_side > 0.0 ? 1.0 : smoothstep(0.10, -0.05, sin(v_long * 13.0 + v_own * 40.0) * sin(v_long * 5.7 + v_own * 17.0));\n',''),
 ('	float edge = (1.0 - smoothstep(held * 1.4 - 0.1, held * 1.4 + 0.9, inside)) * smoothstep(0.0, 0.4, held);','	float edge = smoothstep(-0.05, 0.8, v_side);'),
 ('	ALPHA = clamp(inside, 0.0, 1.0)','	ALPHA = clamp(inside / 2.2, 0.0, 1.0)'),
],'No ink: soft white strokes with a blue side, like the speed lines.')
make('bell_glow',[
 ('uniform vec4 edge : source_color = vec4(0.36, 0.16, 0.09, 1.0);','uniform vec4 edge : source_color = vec4(0.36, 0.16, 0.09, 1.0); // not used here\nconst vec3 BELL_EDGE = vec3(0.74, 0.33, 0.10);'),
 ('	vec3 c = r < round_ * 0.62 ? heart.rgb : warm.rgb;\n	c = mix(edge.rgb, c, smoothstep(1.6, 2.6, inside));','	vec3 c = mix(heart.rgb, warm.rgb, smoothstep(0.42, 0.86, r / max(round_, 0.001)));'),
 ('	float seen = bare > 0.5 ? 0.0 : clamp(inside + 0.5, 0.0, 1.0);','	float seen = bare > 0.5 ? 0.0 : max(clamp(inside / 2.0 + 0.5, 0.0, 1.0), 0.45 * smoothstep(1.7, 0.9, r / max(round_, 0.001)) * step(0.01, round_)); // and a glow'),
 ('			c = mix(edge.rgb, i == 1 ? heart.rgb : warm.rgb, smoothstep(1.2, 2.2, in_));','			c = mix(BELL_EDGE, i == 1 ? heart.rgb : warm.rgb, smoothstep(0.6, 2.4, in_));'),
],'No ink: warm light that glows, and rings with a rim of deep orange.')

s=open('/tmp/claude-0/s/599889995537/scratchpad/look/soft/f/look/soft/soft_weather.gdshader').read()
for a,b in [
 ('		ALPHA = clamp(inside + 0.5, 0.0, 1.0) * strong * 0.85;','		ALPHA = clamp(inside / 1.6 + 0.5, 0.0, 1.0) * strong * 0.8;'),
 ('		vec3 body = mix(FLAKE_SHADE, FLAKE_LIT, clamp(lit + 0.5, 0.0, 1.0));\n		float ink = 0.8 * line;\n		body = mix(body, AIR_EDGE, 0.55 * (1.0 - smoothstep(ink - 0.5, ink + 0.5, inside)));','		vec3 body = mix(FLAKE_SHADE, FLAKE_LIT, smoothstep(-0.2, 0.25, lit * pixel));'),
 ('		ALPHA = clamp(inside + 0.5, 0.0, 1.0) * strong;','		ALPHA = clamp(inside / max(0.18 / pixel, 1.6) + 0.45, 0.0, 1.0) * strong;'),
 ('const vec3 AIR_EDGE = vec3(0.34, 0.44, 0.62);\n',''),
 ('Snow and rain are the same.','Snow and rain are soft too, without an edge line.'),
]:
    assert s.count(a)==1,(s.count(a),a); s=s.replace(a,b)
open(O+'soft_weather.gdshader','w').write(s)

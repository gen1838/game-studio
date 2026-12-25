shader_type spatial;
render_mode cull_disabled, specular_disabled, fog_disabled;
#include "world.gdshaderinc"
uniform float glow = 0.0; // how brightly lit windows and lamps shine
uniform float spin = 0.0; // turns a second round the Z axis, for wheels
uniform float breath = 0.0; // how much its height swells, in and out in 5 seconds
uniform float ticks = 0.0; // a clock moves in so many steps a turn
varying vec3 wp;
varying vec3 wn;
varying vec3 lp;
void vertex() {
	VERTEX.y *= 1.0 + breath * sin(kw_time * 1.2566);
	float turn = kw_time * spin; if (ticks > 0.0) turn = floor(turn * ticks) / ticks;
	turn *= TAU; mat2 around = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn)));
	VERTEX.xy = around * VERTEX.xy; NORMAL.xy = around * NORMAL.xy;
	lp = VERTEX;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}
void fragment() {
	// COLOR.a below 0.5 marks glass or flame, about 0.7 bare copper and brass
	vec3 n = normalize(wn);
	float m = kw_tri(lp, n, 0.09);
	float f = kw_tri(lp * vec3(1.0, 0.35, 1.0), n, 0.5);
	vec3 col = COLOR.rgb * mix(0.94, 1.05, smoothstep(0.3, 0.7, m)) * mix(0.95, 1.04, f);
	float lit = step(COLOR.a, 0.5);
	ALBEDO = col;
	EMISSION = mix(col * bounce.rgb * mix(0.35, 0.9, clamp(0.5 - n.y * 0.6, 0.0, 1.0)), COLOR.rgb * glow, lit);
	float metal = step(0.5, COLOR.a) * step(COLOR.a, 0.85);
	vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
	vec3 face = dot(n, v) < 0.0 ? -n : n;
	vec3 back = reflect(-v, face);
	float sun = max(dot(back, sun_dir), 0.0);
	EMISSION += metal * (haze_sun.rgb * mix(col, vec3(1.0), 0.35) * (pow(sun, 22.0) * 1.5 + pow(sun, 4.0) * 0.3) + col * haze_col.rgb * smoothstep(-0.2, 0.9, back.y) * 0.3);
	ROUGHNESS = 1.0;
	vec4 h = kw_land(wp, CAMERA_POSITION_WORLD);
	KW_LAND(h)
}
void light() {
	float w = smoothstep(-0.05, 0.6, dot(NORMAL, LIGHT));
	DIFFUSE_LIGHT += w * ATTENUATION * LIGHT_COLOR / PI;
}

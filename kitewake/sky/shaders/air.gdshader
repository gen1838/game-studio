shader_type spatial;
render_mode unshaded, cull_disabled, world_vertex_coords, shadows_disabled, fog_disabled;
#include "world.gdshaderinc"
// One small sheet, drawn many times, moved here and not by the processor. Same second, same picture.
uniform int mode = 0; // 0 seeds rising in a spiral, 1 leaves falling, 2 snow or rain round the camera
uniform vec3 size = vec3(36.0, 250.0, 36.0); // radius and height, or box
uniform vec3 flow = vec3(0.0, 8.0, 0.0); // metres a second
uniform vec2 sheet = vec2(3.0, 0.5); // length and width in metres
uniform vec4 col_a : source_color = vec4(1.0);
uniform vec4 col_b : source_color = vec4(1.0);
uniform float there = 1.0; // less than 1 while its air comes or goes
varying vec3 wp;
varying vec3 tint;
varying float fade;
vec4 rnd(int i) { vec4 p = fract(vec4(float(i)) * vec4(0.7548777, 0.5698403, 0.8191725, 0.6710436) + vec4(0.13, 0.57, 0.31, 0.83)); return fract(p + vec4(p.y * p.z, p.z * p.w, p.w * p.x, p.x * p.y) * 17.3); }
void vertex() {
	vec4 r = rnd(INSTANCE_ID); vec3 o = MODEL_MATRIX[3].xyz; vec3 p; vec3 d; vec3 cam = CAMERA_POSITION_WORLD;
	float z = mix(0.6, 1.3, r.w); fade = 1.0;
	if (mode == 0) {
		float t = fract(r.x + kw_time * flow.y / size.y);
		float a = t * size.y / 22.0 + floor(r.y * 3.0) * 2.0944 + (r.z - 0.5) * 0.9;
		float q = size.x * mix(0.62, 0.95, r.w) * mix(0.8, 1.15, t);
		p = o + vec3(cos(a) * q, t * size.y, sin(a) * q); d = normalize(vec3(-sin(a), 0.45, cos(a)));
		fade = smoothstep(0.0, 0.08, t) * smoothstep(1.0, 0.86, t);
	} else if (mode == 1) {
		float t = fract(r.x + kw_time * flow.y / size.y); float sw = kw_time * mix(1.0, 2.2, r.y) + r.z * 6.28;
		p = o + vec3((r.y - 0.5) * size.x + t * flow.x * size.y / max(flow.y, 0.1) + sin(sw) * 3.0, (0.5 - t) * size.y, (r.z - 0.5) * size.z + cos(sw * 0.8) * 3.0);
		d = normalize(vec3(sin(sw * 1.7), cos(sw * 1.3) * 0.7, cos(sw * 2.1 + r.w * 6.0)));
		fade = smoothstep(0.0, 0.06, t) * smoothstep(1.0, 0.9, t);
	} else {
		p = cam + (fract(r.xyz + (flow * kw_time - cam) / size) - 0.5) * size; d = normalize(flow);
		fade = smoothstep(0.5, 0.36, length((p - cam) / size)) * smoothstep(9.0, 20.0, length(p - cam));
	}
	if (mode != 2) fade *= smoothstep(8.0, 34.0, length(p - cam)); // none slaps against the lens
	fade *= clamp(there * 2.0 - r.y, 0.0, 1.0); // one after the other, not all at once
	vec3 side = normalize(cross(d, cam - p));
	if (mode == 1) side = normalize(cross(d, vec3(r.y - 0.5, r.z, r.w - 0.5)));
	vec2 u = UV - 0.5; float w = mode == 2 ? 1.0 : 1.0 - abs(u.x) * 1.9;
	p += (d * u.x * sheet.x + side * u.y * sheet.y * w) * z * fade;
	wp = p; VERTEX = p; tint = mix(col_a.rgb, col_b.rgb, step(0.5, fract(r.x * 7.0)));
}
void fragment() { vec4 h = kw_haze(wp, CAMERA_POSITION_WORLD); ALBEDO = mix(an_keep(tint), h.rgb, h.a); }

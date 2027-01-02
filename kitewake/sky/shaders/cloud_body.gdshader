// The soft body of a slim bank of cloud: one egg, the same that LaneMap.amount() asks, filled with white by how much of
// it lies before the eye. Only its far side is drawn: whoever is in it or before it stays in sight, whoever is behind it
// does not, and the camera can go in and out without ever cutting a surface. One layer for the whole bank.
shader_type spatial;
render_mode unshaded, cull_front, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
#include "world.gdshaderinc"
uniform vec4 clean : source_color = vec4(1.0, 1.0, 1.0, 0.0); // the white of its inside, and how much of it
uniform float there = 1.0;
uniform float clear = 0.0; // metres before the camera that stay free: as far as the player's kite
const float WIDER = 1.06; // the mesh is larger than the egg, its flat sides must not cut it: SkyCloud.WIDER
const float SIGHT = 9.0;  // metres of cloud that hide two thirds
varying vec3 wp;
varying flat vec3 at;
varying flat vec3 half_;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	at = MODEL_MATRIX[3].xyz;
	half_ = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz)) / WIDER;
}
void fragment() {
	vec3 eye = CAMERA_POSITION_WORLD;
	vec3 way = normalize(wp - eye);
	vec3 o = (eye - at) / half_;
	vec3 d = way / half_;
	float dd = dot(d, d);
	// You are hidden from 0.9 of the way to the shell inwards. The white ends there too, a little uneven.
	float rim = 0.95 + (kw_tri(way, way, 0.35) - 0.5) * 0.14 + (kw_tri(way, way, 1.1) - 0.5) * 0.07;
	float od = dot(o, d);
	float root = od * od - dd * (dot(o, o) - rim * rim);
	if (root <= 0.0) {
		discard;
	}
	root = sqrt(root);
	float in_ = max((-od - root) / dd, 0.0);
	float thick = (-od + root) / dd - max(in_, clear);
	float a = 1.0 - exp(-max(thick, 0.0) / SIGHT);
	a *= smoothstep(140.0, 60.0, in_) * there; // far off the heaps are enough
	if (a < 0.01) {
		discard;
	}
	vec4 h = kw_haze(eye + way * max(in_, clear + min(thick, 40.0)), eye);
	ALBEDO = mix(an_keep(kw_white(-way, clean)), h.rgb, h.a);
	ALPHA = a;
}

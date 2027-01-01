// The sign close below the high cloud of flight 26: swathes of mist that get thicker upwards. See high_mist.gd.
// They stand in the real air, in a box that goes with the camera.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"

uniform vec3 size = vec3(150.0, 40.0, 150.0);
uniform float underside = 300.0; // metres, as the rules count it
uniform float calm = 0.0;        // 1: "Less motion"

const float BELOW = 15.0; // metres below the underside where the mist begins
const float MEETS = 6.0;

varying vec3 wp;
varying vec2 at_;
varying float strong;
varying float own_;
varying float long_; // how much longer than high

void vertex() {
	vec4 own = INSTANCE_CUSTOM;
	vec3 eye = CAMERA_POSITION_WORLD;
	own_ = own.w;
	vec3 flow = vec3(5.0, 0.0, 1.5) * mix(1.0, 0.4, calm);
	vec3 p = mod(own.xyz * size + flow * kw_time - eye, size) - size * 0.5 + eye;
	vec3 to = eye - p;
	float far = max(length(to), 0.1);
	vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), to) + vec3(1e-5, 0.0, 0.0));
	vec2 off = abs(p.xz - eye.xz) / size.xz;
	strong = smoothstep(0.5, 0.38, max(off.x, off.y));
	vec3 up = cross(to / far, right);
	vec2 half_ = vec2(mix(11.0, 23.0, own.w), mix(4.0, 7.0, fract(own.w * 3.7)));
	// Its own height says how thick it is, not the camera's.
	float low = underside - p.y;
	// First few and thin, then all of them.
	float near = clamp((BELOW - low) / (BELOW - MEETS), 0.0, 1.0);
	strong *= smoothstep(0.0, 0.5, near * 1.5 - fract(own.w * 11.3) * 0.75) * mix(0.55, 1.0, near) * smoothstep(-6.0, 0.0, low);
	strong *= smoothstep(0.5, 0.36, abs(p.y - eye.y) / size.y);
	strong *= smoothstep(12.0, 32.0, far) * (1.0 - calm * step(0.6, fract(own.w * 7.31)));
	at_ = UV;
	long_ = half_.x / half_.y;
	wp = p + right * at_.x * half_.x + up * at_.y * half_.y;
	POSITION = strong < 0.03 ? vec4(2.0, 2.0, 2.0, 1.0) : PROJECTION_MATRIX * (VIEW_MATRIX * vec4(wp, 1.0));
}

void fragment() {
	vec4 h = kw_haze(wp, CAMERA_POSITION_WORLD);
	vec3 shade = cloud_low.rgb;
	vec3 light = mix(cloud_mid.rgb, cloud_lit.rgb, 0.35);
	vec2 u = at_ * vec2(long_, 1.0) * 0.055 + vec2(own_ * 7.0, own_ * 3.0);
	float torn = texture(nz, u).r * 0.6 + texture(nz, u * 2.7 + 0.3).r * 0.4;
	float body = 1.0 - dot(at_, at_) + (torn - 0.5) * 1.5;
	float a = smoothstep(0.05, 0.95, body) * smoothstep(1.0, 0.6, length(at_)) * 0.72;
	float lit = 0.35 + at_.y * 0.3 + (torn - 0.5) * 1.4;
	ALBEDO = mix(an_keep(mix(shade, light, smoothstep(0.0, 1.0, lit))), h.rgb, h.a);
	ALPHA = a * strong;
	if (ALPHA < 0.02) {
		discard;
	}
}

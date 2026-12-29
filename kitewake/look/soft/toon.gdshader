// Any kite and its pilot in the painted look: two clear tones, a thin rim of light, small broken highlights.
// Stands in for look/kite.gdshader and takes the same settings. Haze is the engine's fog. By art.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled;
#define SOFT_TOON
#include "res://look/anime.gdshaderinc"
#include "res://look/kite_bend.gdshaderinc"
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/soft/soft.gdshaderinc"

uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic, hint_default_white;
uniform vec4 tint : source_color = vec4(1.0);
uniform bool shadowed = false; // true on the visual layer of the land, whose sun throws shadows

varying vec3 rest;
varying vec3 wp;
varying vec3 wn;
varying vec2 tied;
varying vec3 tear;
varying vec3 given;

void vertex() {
	rest = VERTEX;
	tied = vec2(UV2.x, CUSTOM0.x);
	tear = bend(VERTEX, NORMAL, UV2, CUSTOM0, CUSTOM1, false);
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

int person(vec3 c) {
	float most = max(max(c.r, c.g), c.b);
	float sat = (most - min(min(c.r, c.g), c.b)) / max(most, 0.01);
	if (c.r > 0.8 && c.g > 0.52 && c.g < 0.8 && c.b > 0.38 && sat < 0.56) return S_SKIN;
	if (c.r > 0.55 && c.b < c.g * 0.62 && c.g > c.r * 0.68 && sat > 0.5) return S_METAL;
	if (c.r > c.g * 1.18 && c.g > c.b && most < 0.62) return S_LEATHER;
	return S_CLOTH;
}

void fragment() {
	vec4 cloth = texture(paint, UV);
	vec3 own = cloth.rgb * COLOR.rgb * tint.rgb;
	float edge = torn(tear);
	if (edge < 0.0) {
		discard;
	}
	own *= step(0.03, edge) * 0.75 + 0.25;
	int what = person(own);
	bool head = tied.x < 0.5 && tied.y > 1.5 && tied.y < 2.5;
	if (tied.x > 0.5) what = tied.x < 1.5 ? (tear.x > 0.0 ? S_SAIL : S_WOOD) : S_CLOTH;
	else if (head && textureSize(paint, 0).x > 100) what = S_SKIN; // the drawn face
	else if (head && what != S_SKIN) what = S_HAIR;
	Soft m = so_made(own, what, rest, 14.0, so_faced(wn, CAMERA_POSITION_WORLD - wp), 1.0, VIEW_MATRIX);
	SOFT_PUT(m)
	given = an_screen(so_tone(m.amb), white);
	ALBEDO = vec3(0.0);
	EMISSION = given;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ALPHA = cloth.a;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	SPECULAR_LIGHT += so_light(SOFT_GET, LIGHT, VIEW, ATTENUATION, given, given, 1.0, !shadowed);
}

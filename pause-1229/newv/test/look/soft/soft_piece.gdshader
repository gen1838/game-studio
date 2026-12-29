// Houses, props, steps in the painted look. Stands in for look/anime.gdshader and takes the same settings. By art.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_motion.gdshaderinc"
#include "res://look/soft/soft.gdshaderinc"

uniform sampler2D picture : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform vec4 tint : source_color = vec4(1.0);
uniform float glow = 0.0;
uniform bool summed = false; // true under a sun without shadows, as in the mirror
uniform int kind = -2;       // see look-guide.md. -1: in UV.x of the mesh. -2: guessed from the colour

varying vec3 wp;
varying vec3 wn;
varying vec3 given;
varying vec3 whole;
varying float clear;

void vertex() {
	an_move(VERTEX, NORMAL, false);
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec3 own = texture(picture, UV).rgb * tint.rgb * an_color(COLOR.rgb);
	int what = kind == -2 ? so_guess(own) : kind == -1 ? int(UV.x + 0.5) : kind;
	float glows = what == S_GLOW ? 1.0 : glow;
	own = so_courses(own, what, UV.y, wp.y);
	Soft m = so_made(own, what, wp, 2.5, so_faced(wn, CAMERA_POSITION_WORLD - wp), 1.0, VIEW_MATRIX);
	SOFT_PUT(m)
	given = an_screen(mix(so_tone(m.amb), own, glows), SO_WHITE);
	ALBEDO = vec3(0.0);
	EMISSION = given;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	vec4 h = kw_land(wp, CAMERA_POSITION_WORLD);
	KW_LAND(h)
	whole = EMISSION;
	clear = (1.0 - glows) * (1.0 - h.a) * kw_under(wp, normalize(wn).y);
}

void light() {
	SPECULAR_LIGHT += so_light(SOFT_GET, LIGHT, VIEW, ATTENUATION, given, whole, clear, summed);
}

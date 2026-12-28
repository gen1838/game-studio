// Grass, flowers and leaves that stand in the wind. COLOR white or the plant's own, as a glTF file has it; UV.y 0 at the foot, 1 at the tip;
// UV.x 0: takes the colour of the meadow under its root, 1: keeps its own. For a MultiMesh with custom data:
// x metres from the camera at which it has shrunk to nothing (0: never), y a chance from 0 to 1. By art.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/soft/soft.gdshaderinc"

uniform bool summed = false;

varying vec3 wp;
varying vec3 root;   // where it stands; z: 1 with its own colour
varying vec3 leaf;    // where on the plant, so that its pattern moves with it
varying float high;
varying float chance;
varying vec3 out_;
varying vec3 given;
varying vec3 whole;
varying float clear;

void vertex() {
	vec3 foot = MODEL_MATRIX[3].xyz;
	high = UV.y;
	chance = INSTANCE_CUSTOM.y;
	root = vec3(foot.xz, UV.x);
	leaf = VERTEX + vec3(chance * 7.0);
	float ends = INSTANCE_CUSTOM.x;
	if (ends > 0.0) {
		VERTEX *= clamp((ends - distance(foot, CAMERA_POSITION_WORLD)) / (0.25 * ends), 0.0, 1.0);
	}
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wp += so_bend(foot.xz, max(wp.y - foot.y, 0.0), chance) * UV.y;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz;
	// Grass is lit like the ground it stands on, a bush as one round thing, also on the back of its leaves.
	out_ = UV.x > 0.5 ? normalize(MODEL_NORMAL_MATRIX * NORMAL + vec3(0.0, 0.5, 0.0)) : vec3(0.0, 1.0, 0.0);
}

void fragment() {
	vec3 own = root.z > 0.5 ? an_color(COLOR.rgb) : so_meadow(root.xy) * mix(0.95, 1.05, high) * (0.96 + 0.08 * chance);
	if (root.z > 0.5) { // small dabs, so that a bush is leaves also between its leaves; gone where they would flicker
		float fine = smoothstep(50.0, 160.0, 1.0 / max(length(fwidth(leaf)), 0.0001));
		float dab = smoothstep(0.30, 0.70, kw_tri(leaf, normalize(out_), 3.2));
		own *= mix(1.0, mix(0.86, 1.10, dab), fine);
	}
	Soft m = so_made(own, S_MEADOW, wp, 1.0, normalize(out_), mix(0.80, 1.0, high), VIEW_MATRIX);
	m.col *= 1.0 + 0.16 * so_gust(root.xy) * high * soft_wind.w;
	SOFT_PUT(m)
	given = an_screen(so_tone(m.amb), SO_WHITE);
	ALBEDO = vec3(0.0);
	EMISSION = given;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	vec4 h = kw_land(wp, CAMERA_POSITION_WORLD);
	float under = kw_under(wp, 1.0);
	EMISSION = EMISSION * (1.0 - h.a) * under + h.rgb * h.a;
	whole = EMISSION;
	clear = (1.0 - h.a) * under;
}

void light() {
	SPECULAR_LIGHT += so_light(SOFT_GET, LIGHT, VIEW, ATTENUATION, given, whole, clear, summed);
}

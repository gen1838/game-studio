// Stand-in until look/soft/soft_plant.gdshader is there: tufts in the meadow's colour, bent by one wind.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, fog_disabled;
#include "world.gdshaderinc"
uniform vec4 grass_a : source_color = vec4(0.66, 0.76, 0.40, 1.0);
varying float high;
varying float chance;
varying vec3 foot;
void vertex() {
	foot = MODEL_MATRIX[3].xyz;
	float gone = INSTANCE_CUSTOM.x;
	float left = gone > 0.0 ? clamp((gone - distance(foot, CAMERA_POSITION_WORLD)) / (0.25 * gone), 0.0, 1.0) : 1.0;
	high = UV.y; chance = INSTANCE_CUSTOM.y;
	VERTEX *= left;
	vec3 at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float gust = sin(dot(foot.xz, vec2(0.22, 0.055)) - kw_time * 1.9) * 0.5 + 0.5;
	at += vec3(1.0, 0.0, 0.25) * high * high * left * (0.05 + 0.13 * gust + 0.02 * sin(kw_time * 5.0 + chance * 6.3));
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(at, 1.0);
}
void fragment() {
	ALBEDO = grass_a.rgb * (0.85 + 0.3 * high + 0.1 * chance);
	ROUGHNESS = 1.0; SPECULAR = 0.0;
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}

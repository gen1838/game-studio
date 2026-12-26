shader_type spatial;
render_mode unshaded, shadows_disabled;
// Clouds painted by the direction they face. Lit normally, this renderer burns them out to plain white.

uniform vec3 to_sun = vec3(0.0, 1.0, 0.0);
uniform vec3 lit : source_color = vec3(0.97, 0.98, 1.0);
uniform vec3 shade : source_color = vec3(0.76, 0.83, 0.91);

varying vec3 facing;

void vertex() {
	facing = MODEL_NORMAL_MATRIX * NORMAL;
}

void fragment() {
	float light = dot(normalize(facing), normalize(to_sun)) * 0.5 + 0.5;
	ALBEDO = mix(shade, lit, smoothstep(0.35, 0.95, light));
}

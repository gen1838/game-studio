// A bell seen through cloud: a warm patch of light with two soft rings. Drawn over everything, darker than the cloud
// at its rim and brighter in its heart, so that it shows on white and on grey.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix, depth_test_disabled, depth_draw_never, fog_disabled;

uniform vec4 heart : source_color = vec4(1.0, 0.93, 0.66, 1.0);
uniform vec4 warm : source_color = vec4(0.96, 0.56, 0.12, 1.0);
uniform float strength = 1.0;
uniform float age = 0.0;
uniform float wide = 0.1;      // radius as a share of the distance: tangent of the angle

void vertex() {
	vec3 at = MODEL_MATRIX[3].xyz;
	float r = distance(at, CAMERA_POSITION_WORLD) * wide;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(at + (INV_VIEW_MATRIX[0].xyz * VERTEX.x + INV_VIEW_MATRIX[1].xyz * VERTEX.y) * r, 1.0)).xyz;
}

void fragment() {
	float r = length(UV);
	float glow = exp(-r * r * 5.0) * smoothstep(1.0, 0.7, r);
	float ring = 0.0;
	for (int i = 0; i < 2; i++) {
		float at = clamp(age * 0.75 - float(i) * 0.28, 0.0, 2.0);
		ring += smoothstep(0.05, 0.0, abs(r - at)) * smoothstep(1.0, 0.55, at) * step(0.001, at);
	}
	ALBEDO = mix(warm.rgb, heart.rgb, smoothstep(0.35, 0.95, glow));
	ALPHA = clamp(glow * 0.95 + ring * 0.6, 0.0, 1.0) * strength;
}

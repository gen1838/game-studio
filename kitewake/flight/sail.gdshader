shader_type spatial;
render_mode cull_disabled, specular_disabled;
// Cloth for the stand-in kite. Vertex colour is the paint. UV.x: root 0 to tip 1. UV.y: front 0 to back 1.

uniform float flex = 0.0;    // metres the tips bend up
uniform float flutter = 0.0; // 0 calm to 1 stalled
uniform float ripple = 0.0;  // 0 to 1, the fast shiver of the back edge at speed
uniform float phase = 0.0;   // seconds, given by the kite so that it stops with the game

void vertex() {
	float side = sign(VERTEX.x);
	float tip = UV.x;
	float back = UV.y;
	VERTEX.y += flex * tip * tip;
	VERTEX.y += flutter * 0.55 * back * sin(phase * 27.0 + tip * 7.0 + side) * (0.3 + tip);
	VERTEX.y += ripple * 0.10 * back * back * sin(phase * 55.0 + tip * 19.0);
}

void fragment() {
	ALBEDO = pow(COLOR.rgb, vec3(2.2));
	ROUGHNESS = 1.0;
	// Thin cloth: the side in shadow still glows a little.
	EMISSION = ALBEDO * 0.16;
}

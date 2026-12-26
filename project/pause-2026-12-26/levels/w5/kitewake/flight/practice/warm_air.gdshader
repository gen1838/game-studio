shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// A faint warm tube, strongest where you look along its wall, fading at both ends.

void fragment() {
	float edge = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 2.5);
	float ends = smoothstep(0.0, 0.12, UV.y * 2.0) * smoothstep(1.0, 0.75, UV.y * 2.0);
	ALBEDO = vec3(1.0, 0.86, 0.55);
	ALPHA = 0.42 * edge * ends + 0.03 * ends;
}

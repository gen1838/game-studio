shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec4 tint : source_color = vec4(1.0,0.7,0.35,1.0);
uniform float power = 1.0;
void vertex() {
	mat4 m = VIEW_MATRIX * MODEL_MATRIX;
	float s = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = mat4(vec4(s,0,0,0), vec4(0,s,0,0), vec4(0,0,s,0), m[3]);
}
void fragment() {
	float r = length(UV - 0.5) * 2.0;
	float a = pow(max(1.0 - r, 0.0), 2.4) + pow(max(1.0 - r * 3.0, 0.0), 2.0) * 0.6;
	ALBEDO = tint.rgb * a * power;
}

shader_type spatial;
render_mode cull_disabled;
void fragment() { ALBEDO = pow(COLOR.rgb, vec3(2.2)); ROUGHNESS = 1.0; SPECULAR = 0.0; EMISSION = ALBEDO * 0.3; }

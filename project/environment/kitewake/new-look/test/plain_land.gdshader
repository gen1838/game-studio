shader_type spatial;
void fragment() { vec3 n = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
 ALBEDO = mix(vec3(0.58,0.47,0.33), vec3(0.40,0.54,0.14), step(0.5, COLOR.a) * smoothstep(0.7,0.85,n.y)); ROUGHNESS = 1.0; SPECULAR = 0.0; EMISSION = ALBEDO * 0.3; }

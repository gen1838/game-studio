// A bolt: a bright round head that always faces you and never gets too small, and a thin tail behind it.
// Flying at you the tail vanishes and the head is all you need.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_always;

uniform vec4 danger : source_color = vec4(0.89, 0.07, 0.13, 1.0);
uniform vec4 friendly : source_color = vec4(0.98, 0.72, 0.16, 1.0);
uniform vec4 core : source_color = vec4(1.0, 0.98, 0.90, 1.0);
uniform vec4 ink : source_color = vec4(0.11, 0.14, 0.2, 1.0);

varying flat float v_hostile;
varying flat float v_head;

void vertex() {
	v_hostile = INSTANCE_CUSTOM.x;
	v_head = UV2.x;
	vec3 at = MODEL_MATRIX[3].xyz;
	float away = distance(at, CAMERA_POSITION_WORLD);
	if (v_head > 0.5) {
		float r = max(0.17, away * mix(0.0045, 0.0100, v_hostile)) * INSTANCE_CUSTOM.y;
		VERTEX = (inverse(MODEL_MATRIX) * vec4(at + (INV_VIEW_MATRIX[0].xyz * VERTEX.x + INV_VIEW_MATRIX[1].xyz * VERTEX.y) * r, 1.0)).xyz;
	} else {
		VERTEX.xy *= max(0.09, away * 0.0011);
		VERTEX.z *= mix(5.0, 9.0, v_hostile) * INSTANCE_CUSTOM.y;
	}
}

void fragment() {
	vec3 paint = mix(friendly.rgb, danger.rgb, v_hostile);
	if (v_head > 0.5) {
		float r = length(UV);
		float line = fwidth(r);
		if (r > 1.0) {
			discard;
		}
		vec3 c = mix(core.rgb, paint, smoothstep(0.42 - line, 0.42 + line, r));
		ALBEDO = mix(c, ink.rgb, smoothstep(0.82 - line, 0.82 + line, r));
	} else {
		ALBEDO = mix(core.rgb, paint, 0.55);
	}
}

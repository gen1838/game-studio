// A hit: one short star, then scraps of cloth that lose their speed and flutter down.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform vec4 cloth_a : source_color = vec4(0.95, 0.88, 0.74, 1.0);
uniform vec4 cloth_b : source_color = vec4(0.76, 0.40, 0.25, 1.0);
uniform vec4 ink : source_color = vec4(0.11, 0.14, 0.2, 1.0);
uniform float age = 0.0;
uniform vec3 carried = vec3(0.0);    // the kite's velocity, m/s

varying flat vec4 v_dice;
varying float v_part;

void vertex() {
	vec4 dice = INSTANCE_CUSTOM;
	v_dice = dice;
	v_part = UV2.x;
	vec3 home = MODEL_MATRIX[3].xyz;
	vec3 at = home;
	vec3 p = VERTEX;
	bool star = INSTANCE_ID == 0;
	float slowed = (1.0 - exp(-age * 2.6)) / 2.6;
	at += carried * (star ? age : slowed);
	float away = distance(at, CAMERA_POSITION_WORLD);
	if (star) {
		// UV2.x: 1 star, 2 its dark back.
		float grow = smoothstep(0.0, 0.05, age) * smoothstep(0.2, 0.09, age);
		float r = max(1.1, away * 0.016) * grow * step(0.5, UV2.x) * (UV2.x > 1.5 ? 1.28 : 1.0);
		at += (INV_VIEW_MATRIX[0].xyz * p.x + INV_VIEW_MATRIX[1].xyz * p.y) * r + INV_VIEW_MATRIX[2].xyz * (UV2.x > 1.5 ? 0.0 : 0.08 + away * 0.002);
	} else {
		vec3 way = normalize(dice.xyz * 2.0 - 1.0 + vec3(0.0, 0.25, 0.0)) * mix(5.0, 13.0, dice.w);
		at += way * slowed + vec3(sin(age * 5.0 + dice.x * 20.0) * 0.5, -2.2 * age * age, cos(age * 4.0 + dice.y * 20.0) * 0.5) * min(age * 2.0, 1.0);
		float a = age * mix(6.0, 13.0, dice.x) + dice.y * 6.0;
		float b = age * mix(5.0, 9.0, dice.z) + dice.x * 6.0;
		p = vec3(p.x * cos(a) + p.z * sin(a), p.y, p.z * cos(a) - p.x * sin(a));
		p = vec3(p.x, p.y * cos(b) - p.z * sin(b), p.z * cos(b) + p.y * sin(b));
		at += p * max(mix(0.13, 0.34, dice.w), away * 0.0045) * smoothstep(1.7, 1.1, age) * (UV2.x < 0.5 ? 1.0 : 0.0);
	}
	VERTEX = (inverse(MODEL_MATRIX) * vec4(at, 1.0)).xyz;
}

void fragment() {
	vec3 scrap = v_dice.y > 0.45 ? cloth_a.rgb : cloth_b.rgb;
	ALBEDO = v_part > 1.5 ? ink.rgb : (v_part > 0.5 ? vec3(1.0, 0.95, 0.8) : (FRONT_FACING ? scrap : scrap * 0.62));
}

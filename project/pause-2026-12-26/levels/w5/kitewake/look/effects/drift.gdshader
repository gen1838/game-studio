// Seeds that rise with warm air, leaves that fall with sinking air. Every copy is moved here, nothing on the CPU.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform vec4 light_part : source_color = vec4(1.0, 0.78, 0.33, 1.0);
uniform vec4 dark_part : source_color = vec4(0.42, 0.24, 0.12, 1.0);
uniform float clock = 0.0;
uniform float rise = 8.0;            // m/s, negative falls
uniform bool around_view = false;    // a box that travels with the camera, or a column that stands still
uniform vec3 middle = vec3(0.0);
uniform vec3 size = vec3(60.0, 300.0, 60.0);   // column: radius, height. box: whole width
uniform float shown = 1.0;
uniform float grain_size = 0.3;      // metres
uniform float smallest = 0.0035;     // never smaller on screen than this share of the distance
uniform float tumble = 1.0;

varying float v_light;

void vertex() {
	vec4 dice = INSTANCE_CUSTOM;
	float beat = clock * mix(0.8, 1.2, dice.w);
	vec3 at;
	float edge = 1.0;
	if (around_view) {
		vec3 p = dice.xyz * size + vec3(sin(beat * 0.9 + dice.w * 40.0) * 1.5, rise * beat * 0.6, cos(beat * 0.7 + dice.x * 40.0) * 1.5);
		at = mod(p - middle, size) - size * 0.5;
		edge = smoothstep(0.5, 0.35, max(max(abs(at.x) / size.x, abs(at.y) / size.y), abs(at.z) / size.z)) * smoothstep(3.0, 7.0, length(at));
		at += middle;
	} else {
		float turn = dice.x * 6.2832 + beat * mix(0.10, 0.28, dice.z) * sign(rise);
		float out_ = sqrt(mix(0.03, 1.0, dice.y)) * size.x * (0.9 + 0.1 * sin(beat * 0.5 + dice.z * 30.0));
		float up = fract(dice.w + rise * clock * mix(0.8, 1.2, dice.z) / size.y);
		at = middle + vec3(cos(turn) * out_, up * size.y, sin(turn) * out_);
		edge = smoothstep(0.0, 0.08, up) * smoothstep(1.0, 0.88, up);
	}
	float away = distance(at, CAMERA_POSITION_WORLD);
	float big = max(grain_size * mix(0.7, 1.3, dice.y), away * smallest) * edge * step(dice.z, shown);
	float a = beat * tumble * mix(0.7, 2.2, dice.x) + dice.y * 6.0;
	float b = sin(beat * 1.3 * tumble + dice.z * 9.0) * mix(0.35, 1.2, tumble * 0.5);
	vec3 p = VERTEX;
	p = vec3(p.x * cos(a) + p.z * sin(a), p.y, p.z * cos(a) - p.x * sin(a));
	p = vec3(p.x, p.y * cos(b) - p.z * sin(b), p.z * cos(b) + p.y * sin(b));
	VERTEX = (inverse(MODEL_MATRIX) * vec4(at + p * big, 1.0)).xyz;
	v_light = UV.x;
}

void fragment() {
	ALBEDO = mix(dark_part.rgb, light_part.rgb, v_light);
}

// Long strokes that climb round a column of warm air, or sink in a column of falling air. Read from far away.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix, depth_draw_never;

uniform vec4 paint : source_color = vec4(1.0, 0.93, 0.72, 1.0);
uniform vec4 rim : source_color = vec4(0.93, 0.60, 0.20, 1.0);
uniform float clock = 0.0;
uniform float rise = 8.0;
uniform vec3 middle = vec3(0.0);
uniform vec3 size = vec3(60.0, 300.0, 60.0);   // radius, height

varying float v_side;
varying float v_strong;

void vertex() {
	vec4 dice = INSTANCE_CUSTOM;
	float way = sign(rise);
	float up = fract(dice.x + rise * 1.6 * clock * mix(0.8, 1.2, dice.y) / size.y);
	float t = UV.x;
	float turn = dice.z * 6.2832 + clock * 0.14 * way + t * mix(0.5, 0.9, dice.y);
	float out_ = size.x * mix(0.45, 0.95, dice.w);
	vec3 at = middle + vec3(cos(turn) * out_, up * size.y + (t - 0.5) * way * mix(26.0, 44.0, dice.w), sin(turn) * out_);
	vec3 along = normalize(vec3(-sin(turn) * out_ * 0.7, way * 35.0, cos(turn) * out_ * 0.7));
	float away = distance(at, CAMERA_POSITION_WORLD);
	vec3 side = normalize(cross(along, at - CAMERA_POSITION_WORLD) + vec3(1e-4));
	VERTEX = (inverse(MODEL_MATRIX) * vec4(at + side * VERTEX.x * max(0.35, away * 0.0075), 1.0)).xyz;
	v_side = UV.y;
	v_strong = smoothstep(0.0, 0.12, up) * smoothstep(1.0, 0.85, up) * smoothstep(12.0, 45.0, away);
}

void fragment() {
	ALBEDO = mix(paint.rgb, rim.rgb, smoothstep(0.35, 0.75, abs(v_side)));
	ALPHA = 0.8 * v_strong;
}

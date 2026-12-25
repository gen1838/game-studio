// Still strokes in the air that rush past. Only at the rim of the picture, so the goal stays clear.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix, depth_draw_never, fog_disabled;

uniform vec4 paint : source_color = vec4(1.0, 0.98, 0.93, 1.0);
uniform vec3 middle = vec3(0.0);
uniform vec3 way = vec3(0.0, 0.0, -1.0);
uniform float fast = 0.0;      // 0 to 1

uniform vec4 rim : source_color = vec4(0.30, 0.45, 0.60, 1.0);

varying float v_strong;
varying float v_side;
varying float v_long;

void vertex() {
	vec3 size = vec3(46.0, 34.0, 72.0);
	vec3 at = mod(INSTANCE_CUSTOM.xyz * size - middle, size) - size * 0.5 + middle;
	float near = smoothstep(4.0, 9.0, distance(at, CAMERA_POSITION_WORLD)) * smoothstep(38.0, 28.0, distance(at, CAMERA_POSITION_WORLD));
	vec4 screen = PROJECTION_MATRIX * VIEW_MATRIX * vec4(at, 1.0);
	float at_rim = screen.w > 0.1 ? smoothstep(0.5, 0.95, length(screen.xy / screen.w)) : 0.0;
	v_strong = fast * near * at_rim * step(INSTANCE_CUSTOM.w, 0.25 + 0.75 * fast);
	v_long = UV.x;
	v_side = UV.y;
	vec3 side = normalize(cross(way, at - CAMERA_POSITION_WORLD) + vec3(1e-4));
	VERTEX = (inverse(MODEL_MATRIX) * vec4(at + way * (VERTEX.z - 0.5) * mix(3.0, 8.0, fast) + side * VERTEX.x * 0.24 * step(0.01, v_strong), 1.0)).xyz;
}

void fragment() {
	ALBEDO = mix(paint.rgb, rim.rgb, smoothstep(0.55, 0.75, abs(v_side)));
	ALPHA = v_strong * 0.75 * smoothstep(0.0, 0.4, v_long);
}

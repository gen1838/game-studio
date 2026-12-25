// Bends any imported kite: one shader for cloth, frame, pilot, scarf and tail, so one draw call for each texture.
// kite_mesh.gd works out what every corner needs:
//   UV2.x kind: 0 follows bones, 1 wing or frame, 2 hangs on a chain (scarf, tail)
//   CUSTOM0 kind 0: bone, second bone, share of the second, share of the legs' swing
//           kind 1: span -1..1, depth 0..1 from front to back, bay, looseness (0 wood, 1 cloth)
//           kind 2: first link, place along the chain, across, up
//   CUSTOM1 kind 1: the wing's own up direction, depth in metres
//   COLOR   the material's plain colour, a: 1 where light shines through
shader_type spatial;
render_mode cull_disabled, specular_disabled;

uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic, hint_default_white;
uniform sampler2D grain : filter_linear_mipmap, repeat_enable, hint_default_white;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 bones[12];                 // frame, body, head, bell: 3 rows each
uniform vec4 chain[48];                 // xyz place, w twist
uniform vec4 legs = vec4(0.0);          // sideways, down, apart, kick (metres at the feet)
uniform float half_span = 4.0;
uniform vec4 give = vec4(1.0);          // flex, fold, warp, billow
uniform vec4 air = vec4(1.0, 0.0, 0.0, 0.0);   // load, bank, fold, spread
uniform vec4 state = vec4(0.0);         // stall, clock, ripple, hurt
uniform vec4 shade_color : source_color = vec4(0.40, 0.46, 0.64, 1.0);

varying float v_tear;
varying vec2 v_place;
varying float v_through;

// How far loose cloth stands off its frame, along the wing's up direction.
float billow(float c, float bay, float loose) {
	float rib = abs(fract(bay) * 2.0 - 1.0);
	float open = 1.0 - rib * rib * rib;
	float full = sin(PI * pow(clamp(c, 0.0, 1.0), 0.6)) * open;
	float lift = full * 0.12 * give.w * mix(clamp(air.x, -0.5, 3.0) * 0.75, -0.5, state.x);
	float slack = 0.35 + 0.65 * open;
	float ripple = state.z * c * c * slack * sin(c * 7.0 - state.y * 19.0 + bay * 2.3);
	float luff = state.x * 0.24 * c * slack * (sin(c * 4.0 - state.y * 27.0 + bay * 3.7) + 0.5 * sin(state.y * 41.0 + bay * 9.0 + c * 6.0));
	return (lift + ripple + luff) * loose;
}

vec3 bone_point(int b, vec3 p) {
	return vec3(dot(bones[b * 3], vec4(p, 1.0)), dot(bones[b * 3 + 1], vec4(p, 1.0)), dot(bones[b * 3 + 2], vec4(p, 1.0)));
}

vec3 bone_turn(int b, vec3 n) {
	return vec3(dot(bones[b * 3].xyz, n), dot(bones[b * 3 + 1].xyz, n), dot(bones[b * 3 + 2].xyz, n));
}

void vertex() {
	int kind = int(UV2.x + 0.5);
	v_tear = 0.0;
	v_place = vec2(0.0);
	v_through = COLOR.a;
	if (kind == 0) {
		int a = int(CUSTOM0.x + 0.5);
		int b = int(CUSTOM0.y + 0.5);
		float leg = CUSTOM0.w;
		float side = UV2.y;
		VERTEX += abs(leg) * abs(leg) * vec3(legs.x + legs.z * side, -legs.y + side * legs.w, 0.0);
		VERTEX = mix(bone_point(a, VERTEX), bone_point(b, VERTEX), CUSTOM0.z);
		NORMAL = normalize(mix(bone_turn(a, NORMAL), bone_turn(b, NORMAL), CUSTOM0.z));
	} else if (kind == 1) {
		float s = CUSTOM0.x;
		float c = CUSTOM0.y;
		float bay = CUSTOM0.z;
		float loose = CUSTOM0.w;
		float a = abs(s);
		vec3 up = CUSTOM1.xyz;
		if (loose > 0.001) {
			v_tear = 1.0;
			v_place = vec2(s * half_span + 11.0, c * CUSTOM1.w);
			float here = billow(c, bay, loose);
			float dc = (billow(c + 0.05, bay, loose) - here) / 0.05;
			float db = (billow(c, bay + 0.06, loose) - here) / 0.06;
			VERTEX += up * here;
			vec3 side = normalize(cross(up, vec3(0.0, 0.0, 1.0)) + vec3(1e-4));
			vec3 back = cross(side, up);
			float face = dot(NORMAL, up) < 0.0 ? -1.0 : 1.0;
			NORMAL = normalize(NORMAL - face * (back * clamp(dc / max(CUSTOM1.w, 0.3), -0.8, 0.8) + side * clamp(db * sign(s) * 0.8, -0.8, 0.8)));
		}
		// The frame: tips rise with load, sweep back in a dive, wings warp in a turn.
		float flex = (air.x - 1.0) * 0.105 - state.x * 0.2;
		VERTEX.y += give.x * half_span * a * a * (flex - air.y * sign(s) * 0.06);
		VERTEX.z += give.y * half_span * (air.z * 0.42 * a * a - air.w * 0.07 * a);
		VERTEX.y += give.y * air.z * half_span * 0.05 * a * a;
		VERTEX.x *= 1.0 - give.y * (air.z * 0.17 * a);
		VERTEX.y += give.z * (c - 0.35) * (air.y * s * 0.55 - air.w * c * 0.4);
	} else {
		int first = int(CUSTOM0.x + 0.5);
		float t = max(CUSTOM0.y, 0.0);
		int i = int(floor(t));
		vec3 p0 = chain[first + i].xyz;
		vec3 p1 = chain[first + i + 1].xyz;
		vec3 before = chain[first + max(i - 1, 0)].xyz;
		vec3 along = normalize(mix(p1 - before, p1 - p0, 0.5));
		float turn = chain[first + i].w;
		vec3 across = normalize(cross(vec3(0.0, 1.0, 0.0), along) + vec3(1e-4, 0.0, 0.0));
		vec3 up = cross(along, across);
		vec3 wide = across * cos(turn) + up * sin(turn);
		vec3 high = cross(along, wide);
		VERTEX = mix(p0, p1, t - float(i)) + wide * CUSTOM0.z + high * CUSTOM0.w;
		// The normal at rest is kept in the chain's own directions.
		NORMAL = normalize(wide * NORMAL.x + high * NORMAL.y + along * NORMAL.z);
	}
}

void fragment() {
	vec4 cloth = texture(paint, UV);
	vec3 color = cloth.rgb * COLOR.rgb * tint.rgb;
	float hurt = state.w;
	if (hurt > 0.001 && v_tear > 0.5) {
		// Holes start at the loose back edge and run forward.
		float n = texture(grain, v_place * vec2(0.33, 0.13)).r * 0.75 + texture(grain, v_place * vec2(0.9, 0.5)).r * 0.25;
		float edge = n + 0.12 - hurt * (0.40 + 0.2 * clamp(v_place.y, 0.0, 1.7));
		if (edge < 0.0) {
			discard;
		}
		color *= mix(0.25, 1.0, smoothstep(0.0, 0.04, edge));
	}
	ALBEDO = color;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ALPHA = cloth.a;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	// Plain colour stays bold in any light, and shade is blue, never black.
	EMISSION = color * shade_color.rgb * 0.3;
}

void light() {
	float facing = dot(NORMAL, LIGHT);
	float lit = smoothstep(-0.15, 0.45, facing);
	// Sun behind cloth shines through it.
	lit += v_through * smoothstep(0.05, 0.7, -facing) * 0.55;
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * lit * ATTENUATION * 0.92;
}

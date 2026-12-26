// Bends any imported kite: cloth, frame, pilot, scarf and tail alike. Shared by its colours, outline and inner lines.
// kite_mesh.gd works out what every corner needs:
//   UV2.x kind: 0 follows bones, 1 wing or frame, 2 hangs on a chain (scarf, tail). UV2.y kind 2: the last link
//   CUSTOM0 kind 0: bone, second bone, share of the second, share of the legs' swing
//           kind 1: span -1..1, depth 0..1 from front to back, bay, looseness (0 wood, 1 cloth, below 0 a rope)
//           kind 2: first link, place along the chain, across, up
//   CUSTOM1 kind 0: share of the knee's turn, share of the ankle's
//           kind 1: the wing's own up direction, depth in metres
uniform sampler2D grain : filter_linear_mipmap, repeat_enable, hint_default_white;
uniform vec4 bones[12];                 // frame, body, head, bell: 3 rows each
uniform vec4 chain[48];                 // xyz place, w twist
uniform vec4 legs = vec4(0.0);          // sideways, down, apart, kick (metres at the feet)
uniform vec4 joints[2];                 // left and right leg: knee y and z, ankle y and z
uniform vec4 turns = vec4(0.0);        // left knee, left ankle, right knee, right ankle, radians: standing on a deck
uniform float half_span = 4.0;
uniform float size = 1.0;              // KiteMesh.SIZE: metres below were chosen for 1
uniform vec4 give = vec4(1.0);          // flex, fold, warp, billow
uniform vec4 air = vec4(1.0, 0.0, 0.0, 0.0);   // load, bank, fold, spread
uniform vec4 state = vec4(0.0);         // stall, clock, ripple, hurt
uniform vec3 day = vec3(1.0);          // how bright the dark tone is now: 1 on a clear morning
uniform float white = 0.0;             // tonemap_white of the scene, 0 without a film curve

// How far loose cloth stands off its frame, along the wing's up direction.
float billow(float c, float bay, float loose) {
	float rib = abs(fract(bay) * 2.0 - 1.0);
	float open = 1.0 - rib * rib * rib;
	float full = sin(PI * pow(clamp(c, 0.0, 1.0), 0.6)) * open;
	float lift = full * 0.12 * give.w * mix(clamp(air.x, -0.5, 3.0) * 0.75, -0.5, state.x);
	float slack = 0.35 + 0.65 * open;
	float ripple = state.z * c * c * slack * sin(c * 7.0 - state.y * 19.0 + bay * 2.3);
	float luff = state.x * 0.24 * c * slack * (sin(c * 4.0 - state.y * 27.0 + bay * 3.7) + 0.5 * sin(state.y * 41.0 + bay * 9.0 + c * 6.0));
	return (lift + ripple + luff) * loose * size;
}

vec3 bone_point(int b, vec3 p) {
	return vec3(dot(bones[b * 3], vec4(p, 1.0)), dot(bones[b * 3 + 1], vec4(p, 1.0)), dot(bones[b * 3 + 2], vec4(p, 1.0)));
}

vec3 bone_turn(int b, vec3 n) {
	return vec3(dot(bones[b * 3].xyz, n), dot(bones[b * 3 + 1].xyz, n), dot(bones[b * 3 + 2].xyz, n));
}

void turn_at(inout vec3 at, inout vec3 normal, vec2 joint, float angle) {
	mat2 r = mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle)));
	at.yz = joint + r * (at.yz - joint);
	normal.yz = r * normal.yz;
}

// Moves one corner. `normal` is turned with it, or a direction along the surface when `is_line`.
// Returns what torn() needs: 1 for cloth, and the place on the cloth in metres.
vec3 bend(inout vec3 at, inout vec3 normal, vec2 tie, vec4 own, vec4 top, bool is_line) {
	int kind = int(tie.x + 0.5);
	vec3 tear = vec3(0.0);
	if (kind == 0) {
		int a = int(own.x + 0.5);
		int b = int(own.y + 0.5);
		float leg = own.w;
		float side = tie.y;
		if (top.x > 0.0) {
			int foot = side < 0.0 ? 0 : 1;
			vec2 turn = foot == 0 ? turns.xy : turns.zw;
			turn_at(at, normal, joints[foot].zw, turn.y * top.y);
			turn_at(at, normal, joints[foot].xy, turn.x * top.x);
		}
		at += abs(leg) * abs(leg) * vec3(legs.x + legs.z * side, -legs.y + side * legs.w, 0.0);
		at = mix(bone_point(a, at), bone_point(b, at), own.z);
		normal = normalize(mix(bone_turn(a, normal), bone_turn(b, normal), own.z));
	} else if (kind == 1) {
		float s = own.x;
		float c = own.y;
		float bay = own.z;
		float loose = own.w;
		float a = abs(s);
		vec3 up = top.xyz;
		if (loose > 0.001) {
			tear = vec3(1.0, s * half_span + 11.0, c * top.w);
			float here = billow(c, bay, loose);
			float dc = (billow(c + 0.05, bay, loose) - here) / 0.05;
			float db = (billow(c, bay + 0.06, loose) - here) / 0.06;
			at += up * here;
			if (!is_line) {
				vec3 side = normalize(cross(up, vec3(0.0, 0.0, 1.0)) + vec3(1e-4));
				vec3 back = cross(side, up);
				float face = dot(normal, up) < 0.0 ? -1.0 : 1.0;
				normal = normalize(normal - face * (back * clamp(dc / max(top.w, 0.3), -0.8, 0.8) + side * clamp(db * sign(s) * 0.8, -0.8, 0.8)));
			}
		}
		if (loose < 0.0) {
			at += vec3(-sign(s) * 0.05, -0.02, 0.09) * -loose * size * (0.25 + 1.3 * max(air.y * sign(s), 0.0) + state.x);
		}
		// The frame: tips rise with load, sweep back in a dive, wings warp in a turn.
		float flex = (air.x - 1.0) * 0.105 - state.x * 0.2;
		at.y += give.x * half_span * a * a * (flex - air.y * sign(s) * 0.06);
		at.z += give.y * half_span * (air.z * 0.42 * a * a - air.w * 0.07 * a);
		at.y += give.y * air.z * half_span * 0.05 * a * a;
		at.x *= 1.0 - give.y * (air.z * 0.17 * a);
		// Not in the middle: keel, tail and streamers sit there, each with a depth of its own.
		at.y += size * give.z * (c - 0.35) * (air.y * s * 0.55 - air.w * c * 0.4) * smoothstep(0.14, 0.4, a);
	} else {
		int first = int(own.x + 0.5);
		float t = max(own.y, 0.0);
		int i = int(floor(t));
		vec3 p0 = chain[first + i].xyz;
		vec3 p1 = chain[first + i + 1].xyz;
		// A smooth curve through the links, so that few links do not show as kinks.
		int last = int(tie.y + 0.5);
		vec3 before = i > 0 ? chain[first + i - 1].xyz : p0 * 2.0 - p1;
		vec3 after = first + i + 2 <= last ? chain[first + i + 2].xyz : p1 * 2.0 - p0;
		float f = t - float(i);
		vec3 way0 = (p1 - before) * 0.5;
		vec3 way1 = (after - p0) * 0.5;
		vec3 bow = 3.0 * (p1 - p0) - 2.0 * way0 - way1;
		vec3 rest = 2.0 * (p0 - p1) + way0 + way1;
		vec3 along = normalize(way0 + f * (2.0 * bow + f * 3.0 * rest));
		float turn = mix(chain[first + i].w, chain[first + i + 1].w, f);
		// Measured from the kite's side, not from above: a tail that hangs straight down would flip over there.
		vec3 across = normalize(vec3(1.0, 0.0, 0.0) - along * along.x + vec3(0.0, 1e-4, 0.0));
		vec3 up = cross(along, across);
		vec3 wide = across * cos(turn) + up * sin(turn);
		vec3 high = cross(along, wide);
		at = p0 + f * (way0 + f * (bow + f * rest)) + wide * own.z + high * own.w;
		// The normal at rest is kept in the chain's own directions.
		normal = normalize(wide * normal.x + high * normal.y + along * normal.z);
	}
	return tear;
}

// How far this spot is from the edge of a hole, below 0 inside it. Holes start at the loose back edge and run forward.
float torn(vec3 tear) {
	float hurt = state.w;
	if (hurt <= 0.001 || tear.x <= 0.5) {
		return 1.0;
	}
	float n = texture(grain, tear.yz * vec2(0.33, 0.13)).r * 0.75 + texture(grain, tear.yz * vec2(0.9, 0.5)).r * 0.25;
	return n + 0.12 - hurt * (0.40 + 0.2 * clamp(tear.z, 0.0, 1.7));
}

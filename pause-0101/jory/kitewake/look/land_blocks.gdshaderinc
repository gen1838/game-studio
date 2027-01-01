// Large cut blocks for rock, as a pure function of the place on the island, in metres. LandBlocks in land_blocks.gd
// gives the same answer in GDScript, so carved relief and drawn ink can lie on the same edges. Change both together.

uint lb_mix(int x, int y, int z) {
	uint h = (uint(x) * 1597334677u) ^ (uint(y) * 3812015801u) ^ (uint(z) * 2798796415u);
	h = (h ^ (h >> 15u)) * 2246822519u;
	h = (h ^ (h >> 13u)) * 3266489917u;
	return h ^ (h >> 16u);
}

// Three chances from 0 to 1.
vec3 lb_rand(uint h) {
	return vec3(uvec3(h, h >> 10u, h >> 20u) & uvec3(1023u)) / 1023.0;
}

const float LB_FAULTS = 64.0;

// Which slice between two faults this is, and how far across it.
float lb_fault(vec3 p) {
	return (p.x * 0.93 + p.z * 0.37 + p.y * 0.24 + 3.0 * sin(p.y * 0.07 + p.z * 0.05) + 21.0) / LB_FAULTS;
}

// Beds dip a few degrees and wave a little. At a fault the whole pile has slipped.
vec3 lb_bend(vec3 p) {
	vec3 bent = p + vec3(0.9 * sin(p.y * 0.13 + p.z * 0.03), 1.7 * sin(p.x * 0.043 + 1.7) + 1.4 * sin(p.z * 0.051 + p.x * 0.021), 0.9 * sin(p.y * 0.11 + p.x * 0.037));
	bent.y += p.x * 0.075 - p.z * 0.04 + (lb_rand(lb_mix(int(floor(lb_fault(p))), 41, 7)).x - 0.5) * 14.0;
	return bent;
}

// Lower edge of bed j. Four beds make a round: a thin one, a thick one, a thin one and the thickest, or the other way.
float lb_bed(int j) {
	int turn = j >> 2;
	int k = j - turn * 4;
	vec4 far = lb_rand(lb_mix(turn, 23, 9)).y < 0.55 ? vec4(0.0, 0.34, 1.68, 2.16) : vec4(0.0, 0.82, 1.14, 2.72);
	return float(turn * 4) + far[k] + (lb_rand(lb_mix(j, 17, 5)).x - 0.5) * 0.2 - 0.05;
}

// Joints run through two or four beds. Beds with the same answer share theirs.
int lb_joints(int j) {
	int turn = j >> 2;
	return lb_rand(lb_mix(turn, 31, 3)).z < 0.5 ? turn * 2 : turn * 2 + (j - turn * 4 > 1 ? 1 : 0);
}

// Width and height of a block for an island's settings.
vec2 lb_size(float band, float columns) {
	return vec2(mix(17.0, 7.0, columns), mix(0.5 / max(band, 0.01), 26.0, columns));
}

// size: width and height of a block. Returns its number; `edge`: metres to the nearest joint, to the nearest bed and
// to the bed under it;
// `middle`: from the block's middle to this place; `beside`: the number of the block across the joint.
uint lb_block(vec3 place, vec2 size, out vec3 edge, out vec3 middle, out uint beside) {
	vec3 p = lb_bend(place);
	float u = p.y / size.y;
	int j = int(floor(u));
	if (u < lb_bed(j)) {
		j -= 1;
	} else if (u >= lb_bed(j + 1)) {
		j += 1;
	}
	float low = lb_bed(j);
	float high = lb_bed(j + 1);
	edge.y = min(u - low, high - u) * size.y;
	edge.z = (u - low) * size.y;
	int set_ = lb_joints(j);
	vec2 lean = lb_rand(lb_mix(set_, 13, 2)).xy - 0.5;
	vec2 q = (p.xz + p.y * 0.6 * lean) / size.x + lb_rand(lb_mix(set_, 3, 11)).xy * 7.0;
	ivec2 home = ivec2(floor(q));
	float d1 = 100.0;
	float d2 = 100.0;
	vec2 a = vec2(0.0);
	vec2 b = vec2(1.0);
	uint one = 0u;
	beside = 0u;
	for (int z = -1; z <= 1; z++) {
		for (int x = -1; x <= 1; x++) {
			ivec2 cell = home + ivec2(x, z);
			uint h = lb_mix(cell.x, set_, cell.y);
			vec2 to = vec2(cell) + 0.12 + 0.76 * lb_rand(h).xy - q;
			float d = dot(to, to);
			if (d < d1) {
				d2 = d1; b = a; beside = one;
				d1 = d; a = to; one = h;
			} else if (d < d2) {
				d2 = d; b = to; beside = h;
			}
		}
	}
	float slip = lb_fault(place);
	slip = min(fract(slip), 1.0 - fract(slip)) * LB_FAULTS;
	edge.x = min(dot(a + b, normalize(b - a)) * 0.5 * size.x, slip);
	middle = vec3(-a.x * size.x, (u - (low + high) * 0.5) * size.y, -a.y * size.x);
	beside = lb_mix(int(beside), j, 1);
	return lb_mix(int(one), j, 1);
}

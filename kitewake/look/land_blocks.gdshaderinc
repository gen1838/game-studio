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

// Beds are not quite level and joints not quite upright.
vec3 lb_bend(vec3 p) {
	return p + vec3(0.9 * sin(p.y * 0.13 + p.z * 0.03), 1.7 * sin(p.x * 0.043 + 1.7) + 1.4 * sin(p.z * 0.051 + p.x * 0.021), 0.9 * sin(p.y * 0.11 + p.x * 0.037));
}

float lb_bed(int j) {
	return float(j) + (lb_rand(lb_mix(j, 17, 5)).x - 0.5) * 0.8;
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
	vec2 q = p.xz / size.x + lb_rand(lb_mix(j, 3, 11)).xy * 7.0;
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
			uint h = lb_mix(cell.x, j, cell.y);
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
	edge.x = dot(a + b, normalize(b - a)) * 0.5 * size.x;
	middle = vec3(-a.x * size.x, (u - (low + high) * 0.5) * size.y, -a.y * size.x);
	return one;
}

// How things on land move by themselves: wheels, bellows, clocks, pendulums, flags. By art.
// Needs sky/shaders/world.gdshaderinc before it. Its names are settings, so only shaders for models include it.
uniform float spin = 0.0;   // turns a second round the Z axis, for wheels
uniform float breath = 0.0; // how much its height swells, in and out in 5 seconds
uniform float ticks = 0.0;  // a clock moves in so many steps a turn
uniform float swing = 0.0;  // a pendulum or a beam: turns it goes to each side round the Z axis, in time with breath
uniform float wave = 0.0;   // cloth along +X from its mast: metres to each side, 10 m out. Needs a cut every metre or so

// `normal` turns with the surface, or along it when `is_line`.
void an_move(inout vec3 at, inout vec3 normal, bool is_line) {
	if (wave > 0.0) {
		float loose = wave * max(at.x, 0.0) * 0.1;
		float run = at.x * 0.8 - kw_time * 3.2;
		float slope = loose * 0.8 * cos(run) + wave * 0.1 * sin(run);
		at.z += loose * sin(run);
		at.y += loose * 0.35 * sin(run * 0.7 + 1.0);
		normal = normalize(normal + (is_line ? vec3(0.0, 0.0, slope * normal.x) : vec3(-slope * normal.z, 0.0, 0.0)));
	}
	at.y *= 1.0 + breath * sin(kw_time * 1.2566);
	float turn = kw_time * spin;
	if (ticks > 0.0) {
		turn = floor(turn * ticks) / ticks;
	}
	turn += swing * sin(kw_time * 1.2566);
	turn *= TAU;
	mat2 around = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn)));
	at.xy = around * at.xy;
	normal.xy = around * normal.xy;
}

// How things on land move by themselves, and how bright the day is. Needs sky/shaders/world.gdshaderinc before it.
uniform float spin = 0.0;   // turns a second round the Z axis, for wheels
uniform float breath = 0.0; // how much its height swells, in and out in 5 seconds
uniform float ticks = 0.0;  // a clock moves in so many steps a turn

// tonemap_white in sky/light.gd.
const float AN_WHITE = 2.2;

void an_move(inout vec3 at, inout vec3 normal) {
	at.y *= 1.0 + breath * sin(kw_time * 1.2566);
	float turn = kw_time * spin;
	if (ticks > 0.0) {
		turn = floor(turn * ticks) / ticks;
	}
	turn *= TAU;
	mat2 around = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn)));
	at.xy = around * at.xy;
	normal.xy = around * normal.xy;
}

// 1 on a clear morning, less at dusk and at night, with a little of the sky's colour.
vec3 an_day() {
	float bright = dot(cloud_lit.rgb, AN_WEIGHT);
	return pow(mix(vec3(bright), cloud_lit.rgb, 0.4) / 0.9, vec3(0.45));
}

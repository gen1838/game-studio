// How bright the day is, for everything drawn in the anime look. Needs sky/shaders/world.gdshaderinc and
// anime.gdshaderinc before it. Movement: anime_motion.gdshaderinc.

// tonemap_white in sky/light.gd.
const float AN_WHITE = 2.2;

// 1 on a clear morning, less at dusk and at night, with a little of the sky's colour.
vec3 an_day() {
	float bright = dot(cloud_lit.rgb, AN_WEIGHT);
	return pow(mix(vec3(bright), cloud_lit.rgb, 0.4) / 0.9, vec3(0.45));
}

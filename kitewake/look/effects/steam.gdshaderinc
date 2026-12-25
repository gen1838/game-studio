// Shared by both kinds of steam: the wind, the tones and the ink. Needs the three includes of the shaders before it.
uniform vec3 wind = vec3(6.0, 0.0, 1.5); // metres a second
uniform float strength = 1.0;            // the higher the cloud, the weaker the springs
uniform float calm = 0.0;                // 1: "Less motion"

varying vec3 wp;
varying vec2 scale; // see steam_scale

const float STEAM_INK = 2.4;       // pixels at 1080p; houses have 3
const float STEAM_INK_CAP = 0.09;  // metres
const float STEAM_INK_UNTIL = 260.0;

// x: metres one pixel covers `far` metres away. y: the ink line in pixels, 0 where it is too far away for one.
vec2 steam_scale(float far, float zoom, float high) {
	float one = far * 2.0 / (high * zoom);
	return vec2(one, 2.0 * an_wide(far, zoom, STEAM_INK, STEAM_INK_CAP, STEAM_INK_UNTIL) / one);
}

// Metres the wind has carried something `age` seconds old. It leaves upwards and is taken along bit by bit.
float steam_carried(float age, float grip) {
	return age - (1.0 - exp(-grip * age)) / grip;
}

// `inside`: pixels in from the edge. `lit`: 0 shade, 1 light. Cuts away what is outside.
vec4 steam_paint(vec3 at, float ink, float inside, float lit, vec3 cam) {
	// White as the clouds of this hour. The dark tone is cool, unlike everything built: it is only water.
	vec3 light = cloud_lit.rgb;
	vec3 shade = mix(cloud_mid.rgb, cloud_lit.rgb, 0.3);
	vec3 body = mix(shade, light, lit);
	// Softer than the ink of a house: it takes a third of what it surrounds.
	vec3 line = mix(an_ink(shade), shade, 0.3);
	body = mix(body, line, (1.0 - smoothstep(ink - 0.5, ink + 0.5, inside)) * clamp(ink, 0.0, 1.0));
	vec4 h = kw_haze(at, cam);
	return vec4(mix(an_screen(body, AN_WHITE), h.rgb, h.a), clamp(inside + 0.5, 0.0, 1.0));
}

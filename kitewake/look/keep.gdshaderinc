#ifndef AN_KEEP
#define AN_KEEP
// For colours that are written straight, without an_screen(): makes them look under tonemap_white 1.0 as they were
// chosen under 2.2. Fitted to the renderer's film curve, right to 1 step of 255. The same line stands in sky/light.gd.
vec3 an_keep(vec3 color) {
	vec3 c = min(color, vec3(1.0));
	return c * (0.84083 + c * (0.32641 + c * (-0.6011 + c * 0.23341)));
}
#endif

// Clean TV anime, shared by everything drawn in it: two flat tones with a clean edge, and ink lines of even width.
// Rules for whoever models: project/kitewake/look-anime.md. By art.
// Colours here are screen colours, as a painter mixes them: the lit tone on a clear morning is the model's own colour.

const vec3 AN_WEIGHT = vec3(0.3, 0.6, 0.1);

vec3 an_root(vec3 light) {
	return mix(light * 12.92, 1.055 * pow(max(light, vec3(0.0)), vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), light));
}

vec3 an_square(vec3 screen) {
	return mix(screen / 12.92, pow((max(screen, vec3(0.0)) + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), screen));
}

// A glTF file keeps vertex colours as light. All else arrives as screen colour, because the Compatibility renderer
// works in screen colours throughout.
vec3 an_color(vec3 color) {
	return an_root(color);
}

// What to give the renderer so that its film curve shows just this colour. `white`: the curve's tonemap_white,
// as set in sky/light.gd, or 0 where there is no curve.
vec3 an_screen(vec3 color, float white) {
	if (white <= 0.0) {
		return color;
	}
	// Undoes adjustment_saturation 1.05 and adjustment_contrast 1.02 of sky/light.gd.
	color = mix(vec3((color.r + color.g + color.b) / 3.0), color, 1.0 / 1.05);
	color = max(mix(vec3(0.5), color, 1.0 / 1.02), vec3(0.0));
	// What the renderer can show at most: 230 of 255 with a white of 2.2, 247 with 1.0, the white of the approved
	// pictures (paper, plaster, sail and skin all end there). A brighter colour gets
	// darker as a whole, or skin would turn yellow, and then a little paler with its hue kept, or skin would look tanned.
	float most = white > 1.5 ? 0.894 : 0.955;
	float over = min(1.0, most / max(max(color.r, color.g), max(color.b, 0.001)));
	vec3 light = an_square(mix(vec3(most), color * over, 1.0 - min(1.3 * (1.0 - over), 0.15)));
	// The film curve of the renderer, solved backwards.
	float top = (white * (0.88 * white + 0.06) + 0.002) / (white * (0.88 * white + 0.6) + 0.06) - 0.01 / 0.3;
	vec3 t = light * top + 0.01 / 0.3;
	vec3 a = 0.88 * (1.0 - t);
	vec3 b = 0.6 * (0.1 - t);
	vec3 c = 0.2 * (0.01 - t * 0.3);
	return an_root((sqrt(max(b * b - 4.0 * a * c, vec3(0.0))) - b) / (2.0 * a));
}

// The dark tone as a share of the lit one, by the colour's own hue, as measured in the two approved pictures:
// white and grey turn cool and only a little darker, green and blue stay themselves, skin, hair and wood turn warm.
vec3 an_shade(vec3 color) {
	float most = max(max(color.r, color.g), max(color.b, 0.001));
	float hue = 1.0 - min(min(color.r, color.g), color.b) / most;
	vec3 shade = mix(vec3(0.81, 0.845, 0.90), vec3(0.74, 0.755, 0.79), smoothstep(0.08, 0.35, hue));
	return mix(shade, vec3(0.76, 0.68, 0.69), smoothstep(0.04, 0.15, (color.r - color.g) / most));
}

// 0 in shade, 1 lit. `side` is dot(NORMAL, LIGHT), `open` is ATTENUATION.
float an_lit(float side, float open) {
	return smoothstep(0.05, 0.065, side) * smoothstep(0.12, 0.35, open);
}

// How much of the lit tone this sun brings: 1 on a clear morning. Some of its own colour shows.
vec3 an_sun(vec3 light_color) {
	vec3 light = light_color / PI;
	float bright = max(dot(light, AN_WEIGHT), 0.0001);
	// In a scene with a stronger sun than sky/light.gd ever has, light colours would burn out.
	return min(pow(bright / 1.145, 0.45), 1.08) * mix(vec3(1.0), pow(light / bright, vec3(0.45)), 0.3);
}

// Ink is never pure black: it keeps a little of what it surrounds.
vec3 an_ink(vec3 surface) {
	return surface * vec3(0.26, 0.17, 0.145) + vec3(0.03, 0.022, 0.02);
}

// Half a line's width in metres at `far` metres. `px` counts for a picture 1080 high, so a line is the same share of
// every screen. It is never thicker than `cap` metres and is gone at `until` metres. `zoom`: PROJECTION_MATRIX[1][1],
// which is negative where the renderer draws upside down.
float an_wide(float far, float zoom, float px, float cap, float until) {
	return 0.5 * min(px * far * 2.0 / (1080.0 * abs(zoom)), cap) * (1.0 - smoothstep(until * 0.6, until, far));
}

// A line along `way`, seen from the camera: moves one of its four corners. All in view space. Lines thinner than a
// pixel stay a pixel wide and fade, so that they never flicker. Returns how strong the line is.
float an_line(inout vec3 at, vec3 way, vec2 corner, float zoom, float px, float cap, float until) {
	float far = max(-at.z, 0.05);
	float wide = an_wide(far, zoom, px, cap, until);
	float pixel = far / (1080.0 * abs(zoom));
	float shown = max(wide, pixel);
	vec3 look = normalize(at);
	vec3 across = cross(way, look);
	across /= max(length(across), 0.001);
	at += (across * corner.x + way * corner.y * 0.5) * shown - look * (shown * 0.4 + far * 0.0003);
	return clamp(wide / pixel, 0.0, 1.0);
}

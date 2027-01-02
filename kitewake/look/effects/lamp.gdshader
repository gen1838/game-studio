// The light of a patrol's lamp: exactly where you are seen. A pale, cold cone with a firm edge that ends at cloud and
// rock, and a ring that closes on you while he notices you. White, never gold: gold is lift alone.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/anime_move.gdshaderinc"

const int LAMP_RIM = 24;
const int LAMP_MID = 12;

uniform vec3 lamp_at = vec3(0.0);
uniform vec3 lamp_to = vec3(0.0, 0.0, -1.0);
uniform vec3 lamp_right = vec3(1.0, 0.0, 0.0);
uniform vec3 lamp_up = vec3(0.0, 1.0, 0.0);
uniform float lamp_half = 0.349;     // radians
uniform float far_light[37];         // metres the light goes: round the edge, round half of it, straight on
uniform vec3 ring_at = vec3(0.0);
uniform vec3 ring_to = vec3(0.0, 0.0, 1.0); // the ring's axis
uniform float ring_wide = 0.0;       // its radius in metres, 0: there is none
uniform float noticed = 0.0;         // 0 to 1
uniform float lamp_on = 1.0;
uniform float lamp_strong = 1.0;     // less for a mirror; the ring stays as it is
uniform float lamp_reach = 250.0;    // metres in clear air
uniform float lamp_calm = 0.0;       // 1: "Less motion"

const vec3 LAMP_LIGHT = vec3(0.90, 0.96, 1.0);
const vec3 LAMP_INK = vec3(0.16, 0.27, 0.46);

varying vec3 wp;
varying flat float part;  // 0 the side, 1 the end, 2 the ring
varying float gone;       // metres from the lamp
varying float left_;      // metres to where the light ends
varying vec3 out_way;     // of the side
varying float turn_of;    // round the axis, 0 to 1
varying float across;     // of the ring
varying float per_pixel;  // metres

float lamp_rim(float turn) {
	float place = turn * float(LAMP_RIM);
	int i = int(floor(place)) % LAMP_RIM;
	return mix(far_light[i], far_light[(i + 1) % LAMP_RIM], fract(place));
}

float lamp_middle(float turn) {
	float place = turn * float(LAMP_MID);
	int i = int(floor(place)) % LAMP_MID;
	return mix(far_light[LAMP_RIM + i], far_light[LAMP_RIM + (i + 1) % LAMP_MID], fract(place));
}

void vertex() {
	part = UV2.x;
	float turn = UV.y;
	turn_of = turn;
	vec3 round_ = lamp_right * cos(turn * TAU) + lamp_up * sin(turn * TAU);
	float zoom = abs(PROJECTION_MATRIX[1][1]);
	out_way = round_ * cos(lamp_half) - lamp_to * sin(lamp_half);
	if (part < 0.5) {
		float far = lamp_rim(turn);
		gone = UV.x * far;
		left_ = far - gone;
		wp = lamp_at + (lamp_to * cos(lamp_half) + round_ * sin(lamp_half)) * gone;
	} else if (part < 1.5) {
		// UV.x: 0 in the middle, 0.5 half way out, 1 at the edge.
		float a = lamp_half * UV.x;
		float far = UV.x < 0.25 ? far_light[LAMP_RIM + LAMP_MID] : (UV.x < 0.75 ? lamp_middle(turn) : lamp_rim(turn));
		gone = far;
		left_ = (1.0 - UV.x) * far * lamp_half;
		wp = lamp_at + (lamp_to * cos(a) + round_ * sin(a)) * far;
	} else {
		vec3 side_ = normalize(cross(ring_to, abs(ring_to.y) < 0.9 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0)));
		vec3 out_ = side_ * cos(turn * TAU) + cross(ring_to, side_) * sin(turn * TAU);
		float pixel = distance(ring_at, CAMERA_POSITION_WORLD) * 2.0 / (1080.0 * zoom);
		across = UV.x * 5.0;
		wp = ring_at + out_ * max(ring_wide + across * pixel, 0.0);
	}
	per_pixel = max(distance(wp, CAMERA_POSITION_WORLD), 0.1) * 2.0 / (VIEWPORT_SIZE.y * zoom);
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(wp, 1.0));
	if (part > 1.5 ? ring_wide <= 0.0 : lamp_on < 0.01) {
		POSITION = vec4(2.0, 2.0, 2.0, 1.0);
	}
}

void fragment() {
	vec3 colour = LAMP_LIGHT;
	float strong;
	float scale = 1080.0 / VIEWPORT_SIZE.y;
	if (part > 1.5) {
		float in_ = abs(across);
		colour = mix(LAMP_LIGHT, LAMP_INK, smoothstep(2.0, 3.0, in_));
		strong = 1.0 - smoothstep(4.0, 5.0, in_);
	} else {
		// A flat veil in two steps, stronger while he notices you.
		// It fades with the way, as light does, but its edge stays: there you are seen as well as near by.
		float open_ = smoothstep(0.96, 0.99, gone / lamp_reach); // nothing has stopped it here
		strong = mix(0.17, 0.30, noticed) * mix(1.0, 0.45, gone / lamp_reach);
		float line;
		if (part < 0.5) {
			// The outline as you see it, and the line where the light ends.
			float turned = dot(out_way, normalize(CAMERA_POSITION_WORLD - wp));
			// Broad flat rays run along it and wander slowly round.
			float slow = kw_time * mix(0.02, 0.0, lamp_calm);
			float ray_ = sin(turn_of * TAU * 7.0 + slow * 9.0) + sin(turn_of * TAU * 4.0 - slow * 5.0);
			strong *= 1.0 + 0.8 * smoothstep(0.25, 0.32, ray_);
			line = min(abs(turned) / max(fwidth(turned), 1e-5) * 0.5, open_ > 0.0 ? 99.0 : left_ / per_pixel) * scale;
			strong *= smoothstep(1.0, 9.0, distance(wp, CAMERA_POSITION_WORLD));
		} else {
			// On rock and cloud a bright patch with a rim; in clear air only dashes say how far it reaches.
			line = left_ / per_pixel * scale;
			line += open_ * 99.0 * step(0.5, fract(turn_of * 24.0));
			strong = mix(mix(0.34, 0.45, noticed), 0.05, open_);
		}
		float held = smoothstep(2.0, 1.0, line);
		float dark = smoothstep(4.4, 3.4, line) * (1.0 - held);
		colour = mix(colour, LAMP_INK, dark);
		strong = max(strong, max(held * 0.95, dark * 0.6));
	}
	if (part < 1.5 && lamp_strong < 0.99) { // a mirror's beam does not reach into cloud: no sheets there
		strong *= 1.0 - smoothstep(0.0, 0.5, soft_inside);
	}
	ALBEDO = an_screen(colour, AN_WHITE);
	ALPHA = clamp(strong * (part > 1.5 ? 1.0 : lamp_on * lamp_strong), 0.0, 1.0);
}

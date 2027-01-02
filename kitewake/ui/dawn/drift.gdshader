// What moves in the finished pictures of dawn.gd: cloud drifts with the wind, and the ends of the scarf wave. At clock 0, which
// is also "Less motion", every point is where it was painted.
shader_type canvas_item;
render_mode unshaded;
uniform bool nearby = false;
uniform float clock = 0.0;
uniform vec4 stage = vec4(0.0, 0.0, 1.0, 1.0); // place and size of the 16:9 composition in the picture
const float ROUND = 26.0;   // seconds until the cloud's two copies have changed places
const float WAY = 0.0065;   // how far one copy goes in that time, as a share of the stage's width
const vec4 ISLAND = vec4(0.430, 0.690, 0.125, 0.150); // stands still: middle and half the size

void fragment() {
	vec2 at = (UV - stage.xy) / stage.zw;
	if (nearby) {
		float loose = smoothstep(0.760, 0.680, at.x) * smoothstep(0.542, 0.575, at.y) * smoothstep(0.723, 0.705, at.y) * smoothstep(0.636, 0.655, at.x);
		float wave = at.x * 64.0 + at.y * 12.0;
		float up = sin(wave + clock * 1.5) - sin(wave) + 0.5 * (sin(wave * 0.45 + clock * 0.9 + 1.0) - sin(wave * 0.45 + 1.0));
		COLOR = texture(TEXTURE, UV + vec2(0.0, up * 0.0038 * loose) * stage.zw);
	} else {
		float still = smoothstep(0.85, 1.25, length((at - ISLAND.xy) / ISLAND.zw));
		float near = at.y > 0.525 ? 0.55 + 2.4 * (at.y - 0.525) : 0.55;
		near *= smoothstep(0.30, 0.38, at.y) * smoothstep(0.90, 0.84, at.y); // the plain copies above and below join on
		vec2 way = vec2(WAY * near * still * stage.z, 0.0);
		float one = fract(clock / ROUND + 0.5);
		float two = fract(clock / ROUND);
		COLOR = mix(texture(TEXTURE, UV + way * (one - 0.5)), texture(TEXTURE, UV + way * (two - 0.5)), abs(one * 2.0 - 1.0));
	}
}

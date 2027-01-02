shader_type canvas_item;
// Paint from our own brush. In the picture: R how light, G when the brush gets there, A how much paint.
render_mode unshaded;
uniform vec4 dark : source_color;
uniform vec4 body : source_color;
uniform vec4 light : source_color;
uniform float shown = 1.0; // painted up to here
uniform float gone = 0.0;  // and wiped away up to here
uniform vec4 paper : source_color = vec4(0.0); // bare paper along the edge, and how strongly it shows
const float EDGE = 4.5;    // how wide, in pixels of the picture
varying float fade;

void vertex() {
	fade = COLOR.a;
}

void fragment() {
	vec4 paint = texture(TEXTURE, UV);
	vec3 tone = paint.r < 0.45 ? mix(dark.rgb, body.rgb, paint.r / 0.45) : mix(body.rgb, light.rgb, (paint.r - 0.45) / 0.55);
	float there = smoothstep(paint.g - 0.03, paint.g, shown * 1.04) * smoothstep(gone * 1.04 - 0.04, gone * 1.04, paint.g + 0.001);
	float thick = min(paint.a * 1.45, 1.0) * there;
	if (paper.a > 0.0) {
		vec4 near = vec4(0.0);
		for (int i = 0; i < 8; i++) {
			float turn = float(i) * 0.7853982;
			vec4 beside = texture(TEXTURE, UV + vec2(cos(turn), sin(turn)) * EDGE * TEXTURE_PIXEL_SIZE);
			near = beside.a > near.a ? beside : near;
		}
		float bare = smoothstep(0.35, 0.7, near.a) * paper.a * (1.0 - thick);
		bare *= smoothstep(near.g - 0.03, near.g, shown * 1.04) * smoothstep(gone * 1.04 - 0.04, gone * 1.04, near.g + 0.001);
		tone = mix(paper.rgb, tone, thick / max(thick + bare, 0.001));
		thick += bare;
	}
	COLOR = vec4(tone, thick * fade);
}

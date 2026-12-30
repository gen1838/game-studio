shader_type canvas_item;
// Paint from our own brush. In the picture: R how light, G when the brush gets there, A how much paint.
render_mode unshaded;
uniform vec4 dark : source_color;
uniform vec4 body : source_color;
uniform vec4 light : source_color;
uniform float shown = 1.0; // painted up to here
uniform float gone = 0.0;  // and wiped away up to here
varying float fade;

void vertex() {
	fade = COLOR.a;
}

void fragment() {
	vec4 paint = texture(TEXTURE, UV);
	vec3 tone = paint.r < 0.45 ? mix(dark.rgb, body.rgb, paint.r / 0.45) : mix(body.rgb, light.rgb, (paint.r - 0.45) / 0.55);
	float there = smoothstep(paint.g - 0.03, paint.g, shown * 1.04) * smoothstep(gone * 1.04 - 0.04, gone * 1.04, paint.g + 0.001);
	COLOR = vec4(tone, min(paint.a * 1.45, 1.0) * there * fade);
}

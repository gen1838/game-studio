// Weathered planks close to the eye: the grain is brushed along them, ink lies in the gaps and at the free ends.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, fog_disabled;
#include "res://sky/shaders/world.gdshaderinc"
#include "res://look/anime.gdshaderinc"
#include "res://look/soft/soft.gdshaderinc"
varying vec3 wn;
varying vec3 given;

void vertex() {
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	float own = UV2.y;
	vec2 at = UV + vec2(own * 37.0, own * 11.0);
	// Bent a little, or the grain would be ruled.
	at.y += (texture(nz, at * vec2(0.10, 0.25)).r - 0.5) * 0.10;
	float wide = texture(nz, at * vec2(0.030, 0.9)).r;
	float fine = texture(nz, at * vec2(0.085, 3.6) + 0.3).r;
	float patch_ = texture(nz, at * vec2(0.22, 0.45) + 0.6).r;
	vec3 col = COLOR.rgb;
	col *= 0.90 + 0.26 * (wide - 0.5) + 0.16 * (patch_ - 0.5);
	col = mix(col, col * vec3(0.66, 0.62, 0.66), smoothstep(0.56, 0.70, fine) * 0.30);
	col = mix(col, col * vec3(1.16, 1.12, 1.04), smoothstep(0.60, 0.72, wide) * 0.5);
	// Ink: how near the edge, in pixels, but never thicker than the gap could be.
	float side = min(UV.y, UV2.x - UV.y);
	float px = max(length(vec2(dFdx(UV.y), dFdy(UV.y))), 0.00001);
	float rough = (texture(nz, at * vec2(0.5, 0.1)).r - 0.5) * 1.6;
	float gap = 1.0 - smoothstep(0.8 + rough, 2.6 + rough, side / max(px, 0.0016));
	gap *= smoothstep(1.5, 9.0, UV2.x / px) * 0.75 + 0.25;
	float ends = UV.x < 0.3 ? 1.0 - smoothstep(0.006, 0.016, UV.x) : 0.0;
	col = mix(col, vec3(0.20, 0.13, 0.13), max(gap * 0.85, ends * 0.8));
	// Two nails at each end.
	float nail = min(length(vec2(UV.x - 0.10, side - 0.05)), 1.0);
	col = mix(col, vec3(0.22, 0.17, 0.18), 1.0 - smoothstep(0.008, 0.012, nail));
	Soft m = so_made(col, S_CLOTH, vec3(0.0), 1.0, so_faced(wn, normalize(-VERTEX)), 1.0, VIEW_MATRIX);
	SOFT_PUT(m)
	given = an_screen(so_tone(m.amb), SO_WHITE);
	ALBEDO = vec3(0.0);
	EMISSION = given;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	SPECULAR_LIGHT += so_light(SOFT_GET, LIGHT, VIEW, ATTENUATION, given, given, 1.0, false);
}

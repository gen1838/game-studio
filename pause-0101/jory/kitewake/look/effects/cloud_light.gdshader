// The great bell in the cloud: warm light on everything white, first and longest on the bell's side.
// The mesh holds directions only. In clear air they end at the cloud sea and at a far wall, and the depth test keeps
// kites and the nearest island in front of it. In cloud they end just behind the player, who keeps his own colours.
// The light is added and dims little, so shapes stay readable.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_premul_alpha, depth_draw_never, fog_disabled;

uniform vec3 near_bell = vec3(0.56, 0.30, 0.16); // light added, as seen on the screen: apricot, not the gold of lift
uniform vec3 far_side = vec3(0.52, 0.27, 0.18);
uniform vec3 to_bell = vec3(0.0);   // direction, zero when the bell is here
uniform float strength = 0.0;
uniform float cloud = 0.0;          // 0 clear air, 1 inside
uniform float above_sea = 100000.0; // metres from the camera down to the cloud sea

varying vec3 way;

void vertex() {
	way = VERTEX;
	float far = 1000.0 * pow(0.013, smoothstep(0.0, 0.5, cloud));
	if (way.y < -0.001) {
		far = min(far, max(above_sea - 12.0, 25.0) / -way.y); // the highest heaps stand 12 m out of the sea
	}
	VERTEX = way * far;
}

void fragment() {
	vec3 v = normalize(way);
	float side = dot(v, to_bell) * 0.5 + 0.5;
	float glow = side * side * side;
	// Spreads from the bell to the far side, and goes back to the bell as it fades.
	float lit = smoothstep(0.0, 1.0, strength * 1.5 - 0.5 * (1.0 - side)) * mix(0.65, 1.0, glow);
	lit *= mix(smoothstep(0.42, 0.02, v.y), 1.0, cloud);
	ALBEDO = mix(far_side, near_bell, glow) * lit * 0.8; // 0.8: as chosen under tonemap_white 2.2, seen under 1.0
	ALPHA = 0.45 * lit;
}

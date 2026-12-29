// The white of a cloud from inside: brighter above and below darker, with large soft billows. By art.
// `v` the way one looks, `inside` 0 to 1. Everything that ends in haze uses it, so that nothing far away shows as a flat
// shape before it. The same on both sides of the horizon.
float so_billow(sampler2D noise, vec3 v, float inside) {
	if (inside <= 0.0) return 1.0;
	vec2 u = v.xz / (1.0 + abs(v.y));
	float big = textureLod(noise, u * 0.17 + 0.1, 3.0).r;
	float mid = textureLod(noise, u * 0.43 + 0.4, 3.0).r;
	return 1.0 + inside * (smoothstep(-0.8, 0.8, v.y) * 0.20 - 0.10 + (big - 0.5) * 0.42 + (mid - 0.5) * 0.18);
}

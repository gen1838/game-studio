class_name KwCloud
# Cumulus made of round lumps pushed together, flat below. Seeded; a handful of meshes serves the whole game.
static func mesh(sd: int, w: float, hh: float, lumps := 13) -> Mesh:
	var p := "user://cloud_%d_%d_%d_%d.res" % [sd, int(w), int(hh), lumps]
	if FileAccess.file_exists(p): return load(p)
	var r := RandomNumberGenerator.new(); r.seed = sd; var b := []
	for i in lumps:
		var t := r.randf_range(-1, 1); var e := 1.0 - t * t
		var big := [Vector3(t * w * 0.42, r.randf_range(0.0, 0.62) * hh * e, r.randf_range(-0.16, 0.16) * w), r.randf_range(0.10, 0.19) * w * (0.45 + 0.6 * e)]
		b.append(big)
		for j in 9: # small lumps riding on the big one
			var d := Vector3(r.randf_range(-1, 1), r.randf_range(-0.1, 1), r.randf_range(-1, 1)).normalized(); var q: Array = big
			b.append([q[0] + d * q[1] * 0.85, q[1] * r.randf_range(0.28, 0.5)])
	var f := func(p3: Vector3) -> float:
		var d := 1e9
		for q: Array in b:
			var e: float = p3.distance_to(q[0]) - q[1]
			d = KwRock.smin(d, e, w * 0.014) if e < d + w * 0.02 else d
		d = KwRock.smax(d, -hh * 0.1 - p3.y, w * 0.05); return d - (1.0 - absf(KwRock.n1.get_noise_3dv(p3 * (90.0 / w))) * 2.6) * w * 0.008
	var m := Mesher.new().build(f, func(_p: Vector3, _n: Vector3) -> Vector2: return Vector2.ZERO, Vector3(-w * 0.78, -hh * 0.35, -w * 0.5), Vector3(w * 0.78, hh * 1.4, w * 0.5), w / 72.0, 1.2, w / 40.0)
	ResourceSaver.save(m, p); return m
static func put(to: Node3D, sd: int, w: float, hh: float, at: Vector3, yaw := 0.0, sc := Vector3.ONE, lumps := 13) -> MeshInstance3D:
	var i := MeshInstance3D.new(); i.mesh = mesh(sd, w, hh, lumps); i.material_override = KwIsland.mat("cloud"); i.transform = Transform3D(Basis(Vector3.UP, yaw).scaled(sc), at)
	i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; to.add_child(i); return i
# A bank a kite can hide in: heaps packed into an egg shape. Ask depth() how far inside a point is, 0 to 1, and
# hand the answer to KwSky.set_murk so that what you see and what the rules say agree.
static func bank(to: Node3D, sd: int, at: Vector3, size: Vector3) -> Node3D:
	var n := Node3D.new(); n.position = at; n.set_meta("half", size * 0.5); to.add_child(n); var r := RandomNumberGenerator.new(); r.seed = sd
	for i in 9:
		var a := i * 2.4 + r.randf() * 0.5; var q := sqrt((i + 0.5) / 9.0) * 0.68; var s := lerpf(1.15, 0.7, q) * size.x / 420.0
		put(n, 1 + i % 3, [240, 300, 260][i % 3], [70, 80, 76][i % 3], Vector3(cos(a) * q * size.x * 0.5, r.randf_range(-0.42, -0.05) * size.y, sin(a) * q * size.z * 0.5), r.randf() * TAU, Vector3(s, s * size.y / size.x * 2.4, s))
	return n
static func depth(bank_node: Node3D, p: Vector3) -> float:
	return smoothstep(1.0, 0.72, ((p - bank_node.global_position) / (bank_node.get_meta("half") as Vector3)).length())

extends Node
## Visible ground against the ground one bumps into, at Doorstep, in both looks. Rays from above every 2 m, and from outside inwards.
var d: Node
const SEEN := 1 << 19
var kept := {}
var made: Array[Node] = []
func seen_ground(root: Node) -> void:
	for n in made: n.queue_free()
	made.clear()
	var faces := PackedVector3Array(); var names := {}
	for m: Node in root.find_children("*", "GeometryInstance3D", true, false):
		var g := m as GeometryInstance3D
		if not g.is_visible_in_tree() or g.layers == 0 or g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY: continue
		if g is MeshInstance3D and g.mesh != null and g.mesh.get_aabb().size.length() > 6.0:
			var at: Transform3D = g.global_transform; var have: PackedVector3Array = g.mesh.get_faces()
			names["%s %d" % [g.get_path().get_concatenated_names().right(60), have.size() / 3]] = 1
			for p in have: faces.append(at * p)
	d.note("SEEN MESHES %s" % str(names.keys()).left(1500))
	var shape := ConcavePolygonShape3D.new(); shape.backface_collision = true; shape.set_faces(faces)
	var b := StaticBody3D.new(); b.collision_layer = SEEN; b.collision_mask = 0
	var c := CollisionShape3D.new(); c.shape = shape; b.add_child(c); get_tree().root.add_child(b); made.append(b)
func ray(a: Vector3, b: Vector3, layer: int) -> float:
	var q := PhysicsRayQueryParameters3D.create(a, b, layer, [d.P.get_rid()]); q.hit_back_faces = true
	var h: Dictionary = d.P.get_world_3d().direct_space_state.intersect_ray(q)
	return a.distance_to(h["position"]) if h else INF
func compare(what: String, rays: Array) -> void:
	var counts := {"both": 0, "only seen": 0, "only solid": 0, "seen >1 m in front": 0, "seen >3 m in front": 0, "solid >1 m in front": 0, "solid >3 m in front": 0}
	var worst: Array = []
	for r: Array in rays:
		var solid := ray(r[0], r[1], 0xffffffff & ~SEEN); var seen := ray(r[0], r[1], SEEN)
		kept[what] = kept.get(what, []); kept[what].append([solid, seen, r])
		if solid == INF and seen == INF: continue
		var way: Vector3 = (r[1] - r[0]).normalized()
		if solid == INF: counts["only seen"] += 1; continue
		if seen == INF: counts["only solid"] += 1; worst.append([999.0, "solid only", r[0] + way * solid]); continue
		counts["both"] += 1; var off := solid - seen
		if off > 1: counts["seen >1 m in front"] += 1
		if off > 3: counts["seen >3 m in front"] += 1
		if off < -1: counts["solid >1 m in front"] += 1
		if off < -3: counts["solid >3 m in front"] += 1
		if absf(off) > 3: worst.append([absf(off), "seen in front" if off > 0 else "solid in front", r[0] + way * minf(solid, seen)])
	worst.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	d.note("GROUND %s: %s" % [what, counts])
	d.note("   " + "; ".join(worst.slice(0, 14).map(func(w: Array) -> String: return "%.0f m %s %s" % [w[0], w[1], d.plain(w[2])])))
func play() -> void:
	await d.wait(0.8); await d.choose("Fly"); await d.until(d.flying, 90)
	d.P.place_at(Transform3D(Basis.IDENTITY, Vector3(20, 190, 120)), 30); await d.wait(1.0)
	var down: Array = []; var side: Array = []
	for x in range(-300, 70, 2):
		for z in range(-150, 240, 2): down.append([Vector3(x, 420, z), Vector3(x, 100, z)])
	for a in range(0, 360, 2):
		var out := Vector3(sin(deg_to_rad(a)), 0, cos(deg_to_rad(a)))
		for y in range(60, 180, 3): side.append([Vector3(-140, y, 40) + out * 320, Vector3(-140, y, 40)])
	for i in 2:
		d.note("LOOK new: %s" % get_node("/root/LookSwitch").on)
		d.P.place_at(Transform3D(Basis.IDENTITY, Vector3(20, 190, 120)), 30); await d.wait(0.2)
		seen_ground(Game.world); await d.wait(0.1)
		compare("from above", down); compare("from outside", side)
		await d.tap(KEY_F2); await d.wait(0.2)
	for what: String in kept:
		var all: Array = kept[what]; var half := all.size() / 2; var n := {"new worse by >2 m": 0, "new better by >2 m": 0}; var spots: Array = []
		for i in half:
			var solid: float = all[i][0]; if solid == INF: solid = 999.0
			var a := minf(all[i][1], 999.0); var b := minf(all[i + half][1], 999.0)
			if absf(a - solid) > absf(b - solid) + 2: n["new worse by >2 m"] += 1; spots.append([absf(a - solid), solid - a, all[i][2][0] + (all[i][2][1] - all[i][2][0]).normalized() * minf(solid, a)])
			elif absf(b - solid) > absf(a - solid) + 2: n["new better by >2 m"] += 1
		spots.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
		d.note("DIFF %s %s: %s" % [what, n, spots.slice(0, 25).map(func(w: Array) -> String: return "%.0f %s" % [w[1], d.plain(w[2])])])

extends RefCounted
## Every door of every baked island: from its sill one can walk out. No drop over 0.2 m, and nothing over the sill.
## Doors, from "door" in pieces.json: [x, z of the front of the stone before the door, half its width, where it looks]. The sill is at y 0.05.
const DROP := 0.2
var _grid := {}

func test_doors(t: Check) -> void:
	var bad := 0
	for path in DirAccess.get_files_at("res://sky/baked"):
		var file := path.trim_suffix(".remap")
		if not file.ends_with(".res") or not file.begins_with("soft_"):
			continue
		var id := file.trim_prefix("soft_").trim_suffix(".res")
		if not ResourceLoader.exists("res://sky/baked/%s.res" % id):
			continue
		var whole := load("res://sky/baked/%s.res" % id) as BakedIsland
		var look := load("res://sky/baked/" + file) as SoftIsland
		if whole == null or look == null:
			continue
		_grid.clear()
		for mesh: ArrayMesh in [look.near_rock, look.things]:
			if mesh != null:
				_fill(mesh.get_faces())
		var gaps := {}
		var all := 0
		var wrong := 0
		for called: String in whole.pieces:
			for door: Array in SkyPieces.about(called).get("door", []):
				for at: Transform3D in whole.pieces[called]:
					all += 1
					var worst := _walk(at, door)
					var step := snappedf(worst, 0.2)
					gaps[step] = gaps.get(step, 0) + 1
					if worst > DROP or worst < -0.1:
						wrong += 1
						if wrong <= 12:
							print("NOTE %s %s at %s: %.2f m" % [id, called, at.origin.snappedf(0.1), worst])
		if all > 0:
			bad += wrong
			var keys := gaps.keys()
			keys.sort()
			print("NOTE %s: %d doors, %d wrong; drop in m: %s" % [id, all, wrong, ", ".join(keys.map(func(k: float) -> String: return "%.1f: %d" % [k, gaps[k]]))])
	t.ok(bad == 0, "%d doors nobody can walk out of" % bad)

## The largest drop on the way out, 2.4 m from the sill. Below zero: how far the ground covers the sill.
func _walk(at: Transform3D, door: Array) -> float:
	var worst := 0.0
	for side: float in [-0.7, 0.0, 0.7]:
		var turn := Basis(Vector3.UP, door[3])
		var last: float = (at * Vector3(door[0], 0.05, door[1])).y
		for i in 13:
			var on := at * (Vector3(door[0], 0.05, door[1]) + turn * Vector3(side * door[2], 0.0, 0.08 + i * 0.2))
			var high := _top(Vector3(on.x, last + 0.45, on.z))
			if is_inf(high):
				return 99.0
			if i == 0 and high - last > 0.1:
				return last - high
			worst = maxf(worst, last - high)
			last = high
	return worst

## The highest surface below a point that one can stand on.
func _top(from: Vector3) -> float:
	var high := -INF
	var faces: PackedVector3Array = _grid.get(Vector2i(floori(from.x / 2.0), floori(from.z / 2.0)), PackedVector3Array())
	for i in range(0, faces.size(), 3):
		var hit: Variant = Geometry3D.ray_intersects_triangle(from, Vector3.DOWN, faces[i], faces[i + 1], faces[i + 2])
		if hit != null:
			high = maxf(high, hit.y)
	return high

func _fill(all: PackedVector3Array) -> void:
	for i in range(0, all.size(), 3):
		var up := (all[i + 2] - all[i]).cross(all[i + 1] - all[i])
		if up.length_squared() < 1e-9 or absf(up.normalized().y) < 0.35:
			continue
		var from := all[i].min(all[i + 1]).min(all[i + 2]) / 2.0
		var to := all[i].max(all[i + 1]).max(all[i + 2]) / 2.0
		for x in range(floori(from.x), floori(to.x) + 1):
			for z in range(floori(from.z), floori(to.z) + 1):
				var key := Vector2i(x, z)
				var list: PackedVector3Array = _grid.get(key, PackedVector3Array())
				list.append_array([all[i], all[i + 1], all[i + 2]])
				_grid[key] = list

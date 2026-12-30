extends RefCounted
## Tops and gallows of Ilka's reef. For environment B only, not handed over.
func test_reef(t: Check) -> void:
	Game.load_progress("")
	Game.start_flight("zz_r", 1)
	await t.ticks(3)
	var space := Game.world.get_world_3d().direct_space_state
	var place: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://flights/map.json"))["islands"]["reef"]
	var y := func(x: float, z: float) -> float:
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, 480, z), Vector3(x, 60, z), 1))
		return snappedf(hit["position"].y, 0.1) if not hit.is_empty() else -1.0
	for one: Dictionary in place["rocks"]:
		var c: Array = one["at"]
		var wide := []
		for side: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]:
			var middle := Vector3(c[0], c[1], c[2])
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(middle + side * 60.0, middle, 1))
			wide.append(snappedf(60.0 - hit["position"].distance_to(middle + side * 60.0), 0.1) if not hit.is_empty() else -1.0)
		var feet := []
		var basis := Basis(Vector3.UP, 0.698)
		for foot: Vector3 in [Vector3(6.7, 0, 4.4), Vector3(-6.7, 0, 4.4), Vector3(6.7, 0, -4.4), Vector3(-6.7, 0, -4.4)]:
			var at := Vector3(c[0], 0, c[2]) + basis * foot
			feet.append(y.call(at.x, at.z))
		print("NOTE rock %s wanted top %s: top %s, half widths %s, feet %s" % [c, c[1] + one["size"][1] * 0.5, y.call(c[0], c[2]), wide, feet])
	t.ok(true, "done")

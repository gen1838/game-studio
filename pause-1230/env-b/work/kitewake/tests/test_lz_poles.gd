extends RefCounted
## Measures three places for poles on Ladle's rim, flight 19. For environment B only, not handed over.
const PLACES := {"A": Vector2(981, 1414), "B": Vector2(1019, 986), "C": Vector2(1124, 1024)}
func test_poles(t: Check) -> void:
	Game.load_progress("")
	Game.start_flight("zz_l", 1)
	await t.ticks(3)
	var space := Game.world.get_world_3d().direct_space_state
	var down := func(x: float, z: float) -> Dictionary:
		return space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, 480.0, z), Vector3(x, 60.0, z), 1))
	var island: Node3D = Game.world.sky.find_children("ladle", "SkyIsland", true, false)[0]
	var tops := {}
	for id: String in PLACES:
		tops[id] = []
	for one: Node in island.find_children("*", "MeshInstance3D", true, false):
		var drawn := one as MeshInstance3D
		if drawn.mesh == null:
			continue
		for i in drawn.mesh.get_surface_count():
			var points: PackedVector3Array = drawn.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]
			for id: String in PLACES:
				var best := Vector3(0, -1000, 0)
				for p in points:
					var at: Vector3 = drawn.global_transform * p
					if Vector2(at.x, at.z).distance_to(PLACES[id]) < 25.0 and at.y > best.y:
						best = at
				if best.y > -1000.0:
					tops[id].append("%s %d: y %.1f at (%d, %d)" % [drawn.name, i, best.y, best.x, best.z])
	# The unevenness of the ground in a circle, or a large number where it is no rock or has no footing.
	var rough := func(x: float, z: float, wide: float) -> float:
		var low := 9999.0
		var top := -9999.0
		for k in 9:
			var away := Vector2.ZERO if k == 8 else Vector2.from_angle(TAU * k / 8.0) * wide
			var hit: Dictionary = down.call(x + away.x, z + away.y)
			if hit.is_empty():
				return 999.0
			low = minf(low, hit["position"].y)
			top = maxf(top, hit["position"].y)
		return top - low
	for id: String in PLACES:
		var at: Vector2 = PLACES[id]
		var hit: Dictionary = down.call(at.x, at.y)
		print("NOTE %s at %s: %s, uneven in 1.5 m %.1f, in 4 m %.1f" % [id, at, "no ground" if hit.is_empty() else "y %.1f on %s, normal up %.2f" % [hit["position"].y, hit["collider"].name, hit["normal"].y], rough.call(at.x, at.y, 1.5), rough.call(at.x, at.y, 4.0)])
		print("NOTE %s drawn tops within 25 m: %s" % [id, tops[id]])
		var solid := {}
		var good := []
		for x in range(-25, 26):
			for z in range(-25, 26):
				var far := Vector2(x, z).length()
				if far > 25.0:
					continue
				var h: Dictionary = down.call(at.x + x, at.y + z)
				if h.is_empty():
					continue
				var who: String = h["collider"].name
				if not solid.has(who) or h["position"].y > solid[who][0]:
					solid[who] = [snappedf(h["position"].y, 0.1), at.x + x, at.y + z]
				if far <= 20.0 and h["normal"].y > 0.9 and rough.call(at.x + x, at.y + z, 1.5) < 0.6:
					good.append([snappedf(far, 0.1), at.x + x, at.y + z, snappedf(h["position"].y, 0.1), who])
		good.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		print("NOTE %s solid tops within 25 m [y, x, z]: %s" % [id, solid])
		print("NOTE %s good places %d, nearest [far, x, z, y, on]: %s" % [id, good.size(), good.slice(0, 6)])
	t.ok(true, "")
	Game.to_harbour()

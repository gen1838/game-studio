extends RefCounted
## Measures the rock of Ladle at Inga's deck, flight 19. For environment B only, not handed over.
const MIDDLE := Vector3(841.0, 236.0, 1425.0)
func test_inga(t: Check) -> void:
	Game.load_progress("")
	Game.start_flight("zz_l", 1)
	await t.ticks(3)
	var space := Game.world.get_world_3d().direct_space_state
	var ahead := Vector3(sin(deg_to_rad(125.0)), 0.0, -cos(deg_to_rad(125.0)))
	var left := -ahead.cross(Vector3.UP)
	var ray := func(from: Vector3, to: Vector3) -> Dictionary:
		return space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1))
	print("NOTE ahead %s left %s" % [ahead, left])
	for along in [-24, -16, -8, 0, 8, 16, 24]:
		var line := []
		for off in range(-24, 41, 4):
			var at := MIDDLE + ahead * float(along) + left * float(off)
			var hit: Dictionary = ray.call(at + Vector3.UP * 90.0, at + Vector3.DOWN * 130.0)
			line.append(roundi(hit["position"].y) if not hit.is_empty() else 0)
		print("NOTE ground, along %d, right 24 to left 40 by 4: %s" % [along, line])
	for up: float in [-6.0, 1.0, 6.0, 14.0]:
		var line := []
		for along in range(-200, 201, 20):
			var from := MIDDLE + ahead * float(along) + Vector3.UP * up
			var hit: Dictionary = ray.call(from, from + left * 90.0)
			line.append(roundi(from.distance_to(hit["position"])) if not hit.is_empty() else -1)
		print("NOTE wall to the left at y %d, along -200 to 200 by 20: %s" % [roundi(MIDDLE.y + up), line])
	var met := {}
	for along in range(-350, 351, 10):
		for off in range(-120, 31, 6):
			if absf(along) < 22.0 and off > 14:
				continue
			var at := MIDDLE + ahead * float(along) + left * float(off)
			var hit: Dictionary = ray.call(at + Vector3.UP * 120.0, at + Vector3.DOWN * 25.0)
			if not hit.is_empty():
				var who := "%s/%s" % [hit["collider"].get_parent().name, hit["collider"].name]
				if not met.has(who):
					met[who] = []
				met[who].append([along, off, roundi(hit["position"].y)])
	for who: String in met:
		print("NOTE in the free space: %s, %d rays, first %s" % [who, met[who].size(), met[who].slice(0, 14)])
	var high := {}
	var island: Node3D = Game.world.sky.find_children("ladle", "SkyIsland", true, false)[0]
	for x in range(-420, 421, 6):
		for z in range(-420, 421, 6):
			var at := island.position + Vector3(x, 0.0, z)
			var hit: Dictionary = ray.call(Vector3(at.x, 420.0, at.z), Vector3(at.x, 296.0, at.z))
			if not hit.is_empty():
				var who := "%s/%s" % [hit["collider"].get_parent().name, hit["collider"].name]
				if not high.has(who):
					high[who] = []
				high[who].append([roundi(at.x), roundi(at.z), roundi(hit["position"].y)])
	for who: String in high:
		print("NOTE above 296 m: %s, %d rays, first %s" % [who, high[who].size(), high[who].slice(0, 8)])
	print("NOTE measured")
	t.ok(true, "")
	Game.to_harbour()

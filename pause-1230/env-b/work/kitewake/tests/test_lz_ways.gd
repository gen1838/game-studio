extends RefCounted
## Free ways on Ladle. For environment B only, not handed over.
func test_ways(t: Check) -> void:
	Game.load_progress("")
	Game.start_flight("zz_l", 1)
	await t.ticks(3)
	var space := Game.world.get_world_3d().direct_space_state
	var ball := SphereShape3D.new()
	var ask := PhysicsShapeQueryParameters3D.new()
	ask.shape = ball
	ask.collision_mask = 1
	var met := func(at: Vector3, r: float) -> Array:
		ball.radius = r
		ask.transform = Transform3D(Basis.IDENTITY, at)
		return space.intersect_shape(ask, 4).map(func(h: Dictionary) -> String: return "%s/%s" % [h["collider"].get_parent().name, h["collider"].name])
	var ahead := Vector3(sin(deg_to_rad(320.0)), 0.0, -cos(deg_to_rad(320.0)))
	var arne := Vector3(1162, 262, 1395)
	var bad := []
	for along in range(-150, 101, 5):
		var out_by := maxf(absf(along) - 20.0, 0.0)
		var what: Array = met.call(arne + ahead * float(along) + Vector3.UP * (13.5 + out_by * 0.05), 12.0)
		if not what.is_empty():
			bad.append([along, what])
	print("NOTE arne before and behind, ball 12: %s" % [bad])
	bad = []
	var way := [Vector3(1162, 277.5, 1395) + ahead * 20.0, Vector3(1118, 262, 1345), Vector3(1020, 175, 1225)]
	for i in 2:
		for k in 31:
			var at: Vector3 = way[i].lerp(way[i + 1], k / 30.0)
			for r: float in [12.0, 8.0]:
				var what: Array = met.call(at, r)
				if not what.is_empty():
					bad.append([r, at.round(), what[0]])
	print("NOTE arne way out touched: %s" % [bad])
	bad = []
	for away in range(-150, 101, 6):
		for off in range(-12, 13, 4):
			if absf(away) < 22.0:
				continue
			var side := ahead.cross(Vector3.UP)
			var at := arne + ahead * float(away) + side * float(off)
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(at.x, 330.0, at.z), Vector3(at.x, 255.0, at.z), 1))
			if not hit.is_empty():
				bad.append([away, off, snappedf(hit["position"].y, 0.1), hit["collider"].name])
	print("NOTE arne over y 255: %s" % [bad])
	bad = []
	var a := LaneMap.new(Game.world.flight).deck("ladle.harbour")
	for away in range(-150, 151, 6):
		for off in range(-20, 21, 5):
			var side: Vector3 = (a["way"] as Vector3).cross(Vector3.UP)
			if absf(away) < 33.0 and absf(off) < 18.0:
				continue
			var at: Vector3 = a["at"] - a["way"] * float(away) + side * float(off)
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 60.0, at + Vector3.UP * (6.0 + maxf(absf(away) - 30.0, 0.0) * 0.12), 1))
			if not hit.is_empty():
				bad.append([away, off, snappedf(hit["position"].y - a["at"].y, 0.1), hit["collider"].name])
	print("NOTE ladle harbour, over its way: %s" % [bad])
	t.ok(true, "")
	Game.to_harbour()

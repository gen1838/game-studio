extends RefCounted
## Free ways round Long Breath and Halfloaf as levels asked. Not handed over.
func test_ways(t: Check) -> void:
	Game.load_progress(""); Game.start_flight("zz_c", 1)
	await t.ticks(3)
	var space := Game.world.get_world_3d().direct_space_state
	var ball := SphereShape3D.new()
	var ask := PhysicsShapeQueryParameters3D.new(); ask.shape = ball; ask.collision_mask = 1
	var map := LaneMap.new(Game.world.flight)
	var met := func(at: Vector3, r: float) -> Array:
		ball.radius = r; ask.transform = Transform3D(Basis.IDENTITY, at)
		return space.intersect_shape(ask, 6).map(func(h: Dictionary) -> String: return "%s/%s %d" % [h["collider"].get_parent().name, h["collider"].name, h["shape"]])
	for id: String in map.decks():
		var deck := map.deck(id); var bad := []
		for i in 34:
			var away := (i - 12) * 10.0; var out := maxf(absf(away) - deck["length"] * 0.5, 0.0)
			if not met.call(deck["at"] - deck["way"] * away + Vector3.UP * (12.0 + out * 0.12), 10.0).is_empty(): bad.append(away)
		print("NOTE deck %s blocked at %s" % [id, bad])
		var side: Vector3 = (deck["way"] as Vector3).cross(Vector3.UP); var broad := 20.0 if deck["width"] > 25 or id.begins_with("long") else 12.0; bad = []
		for away in range(-100, 151, 6):
			for off in range(-int(broad), int(broad) + 1, 4):
				if absf(away) < deck["length"] * 0.5 + 2.0 and absf(off) < deck["width"] * 0.5 + 2.0: continue
				var at: Vector3 = deck["at"] - deck["way"] * away + side * off
				var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 60.0, at + Vector3.UP * 5.0, 1))
				if not hit.is_empty(): bad.append([away, off, snappedf(hit["position"].y - deck["at"].y, 0.1)])
		print("NOTE deck %s over 5 m: %s" % [id, bad])
	var tube := [[1240, 200, 2600], [1150, 195, 2450], [1040, 178, 2572], [960, 178, 2545], [850, 185, 2560], [770, 200, 2680], [860, 200, 2800], [1000, 195, 2790], [1130, 200, 2740], [1240, 200, 2600]]
	for i in tube.size() - 1:
		var a := LaneMap.point(tube[i]); var b := LaneMap.point(tube[i + 1]); var n := int(a.distance_to(b) / 6.0); var bad := {}
		for k in n + 1:
			for r: float in [20.0, 16.0, 12.0]:
				var what: Array = met.call(a.lerp(b, float(k) / n), r)
				if not what.is_empty(): bad[r] = bad.get(r, []) + [[k * 6, what[0]]]
		print("NOTE tube %d-%d touched %s" % [i, i + 1, bad])
	var high := []
	for x in range(980, 1051, 2):
		for z in range(2425, 2491, 2):
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, 230, z), Vector3(x, 172, z), 1))
			if not hit.is_empty(): high.append([x, z, snappedf(hit["position"].y, 0.1)])
	print("NOTE crown of the north hill over 172 m: %d of %d rays, highest %s" % [high.size(), 36 * 33, high.slice(0, 8)])
	t.ok(true, "")
	Game.to_harbour()

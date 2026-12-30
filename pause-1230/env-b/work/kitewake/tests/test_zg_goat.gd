extends RefCounted
## Goat, the five rocks and the gates: outlines and free ways as levels asked. For environment B only, not handed over.
var space: PhysicsDirectSpaceState3D
var ball := SphereShape3D.new()
var ask := PhysicsShapeQueryParameters3D.new()

func _met(at: Vector3, r: float) -> Array:
	ball.radius = r
	ask.transform = Transform3D(Basis.IDENTITY, at)
	return space.intersect_shape(ask, 5).map(func(h: Dictionary) -> String: return "%s/%s %d" % [h["collider"].get_parent().name, h["collider"].name, h["shape"]])

func _pillar(called: String, at: Vector3) -> void:
	var worst := [9.0, null, -9.0, null]
	var sum := 0.0
	var rays := 0
	var holes := 0
	var thin := 0
	for y in range(181, 280, 3):
		for a in 72:
			var way := Vector3(cos(a * TAU / 72.0), 0.0, sin(a * TAU / 72.0))
			var from := Vector3(at.x, y, at.z)
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from + way * 90.0, from, 1))
			rays += 1
			if hit.is_empty():
				holes += 1
				continue
			var off := from.distance_to(hit["position"]) - (42.0 - 12.0 * clampf((y - 195.0) / 85.0, 0.0, 1.0))
			sum += off
			if off < -4.0:
				thin += 1
			if off < worst[0]:
				worst[0] = snappedf(off, 0.1); worst[1] = [y, a * 5]
			if off > worst[2]:
				worst[2] = snappedf(off, 0.1); worst[3] = [y, a * 5]
	print("NOTE %s against its outline: mean %.1f m, thinnest %s at %s, thickest %s at %s, %d of %d rays over 4 m short, %d holes" % [called, sum / rays, worst[0], worst[1], worst[2], worst[3], thin, rays, holes])

func _way(called: String, a: Vector3, b: Vector3, r: float) -> void:
	var bad := {}
	var n := maxi(int(a.distance_to(b) / (r * 0.5)), 1)
	for k in n + 1:
		for what: String in _met(a.lerp(b, float(k) / n), r):
			if not bad.has(what):
				bad[what] = a.lerp(b, float(k) / n).round()
	print("NOTE %s, ball %d: %s" % [called, r, "free" if bad.is_empty() else str(bad)])

## A slope over a deck's middle line, `wide` to each side: what stands above it.
func _over(called: String, deck: Vector3, way: Vector3, from: float, to: float, rise: float, under: float, wide: int) -> void:
	var bad := []
	var side := way.cross(Vector3.UP)
	for i in range(int(from), int(to) + 1, 5):
		for off in range(-wide, wide + 1, 4):
			var y := deck.y + maxf(i - 30.0, 0.0) * rise - under
			var at := deck - way * float(i) + side * float(off)
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(at.x, 420.0, at.z), Vector3(at.x, maxf(y, deck.y + 3.0), at.z), 1))
			if not hit.is_empty():
				bad.append([i, off, snappedf(hit["position"].y - deck.y, 0.1)])
	print("NOTE %s: %d places too high %s" % [called, bad.size(), str(bad).left(400)])

func test_goat(t: Check) -> void:
	Game.load_progress("")
	Game.start_flight("zz_g", 1)
	await t.ticks(3)
	space = Game.world.get_world_3d().direct_space_state
	ask.shape = ball; ask.collision_mask = 1
	for one: Array in [[1, -1090, 2870], [2, -1260, 2960], [3, -1440, 2870], [4, -1620, 2965], [5, -1820, 2890]]:
		_pillar("five_rocks_%d" % one[0], Vector3(one[1], 0, one[2]))
	var harbour := Vector3(-480, 167, 2900)
	var runa := Vector3(-600, 200, 3031)
	_over("harbour from the south, 40 m", harbour, Vector3(0, 0, -1), 32, 330, 0.19, 15.0, 40)
	_over("harbour, 25 m", harbour, Vector3(0, 0, -1), -30, 330, 0.19, 15.0, 25)
	_over("harbour, north end, 40 m", harbour, Vector3(0, 0, 1), 32, 250, 0.0, -6.0, 40)
	_over("runa from the east, 35 m", runa, Vector3(-1, 0, 0), 22, 330, 0.19, 5.0, 35)
	_over("runa from the east, 12 m", runa, Vector3(-1, 0, 0), -20, 330, 0.19, 5.0, 12)
	_over("runa, west of it, 35 m", runa, Vector3(1, 0, 0), 22, 250, 0.14, 5.0, 35)
	_over("runa, west of it, 12 m", runa, Vector3(1, 0, 0), 22, 250, 0.14, 5.0, 12)
	for one: Array in [["15 checkpoint", -300, 225, 3010], ["15 checkpoint", -400, 215, 3080], ["16 start", -440, 215, 2880], ["16 vesna", -395, 226, 2898]]:
		_way(one[0], Vector3(one[1], one[2], one[3]), Vector3(one[1] + 1, one[2], one[3]), 40.0)
	_way("18 start west", Vector3(-770, 232, 2905), Vector3(-970, 232, 2905), 60.0)
	_way("18 checkpoint west", Vector3(-1400, 232, 2800), Vector3(-1600, 232, 2800), 30.0)
	_way("18 vesna", Vector3(-1325, 240, 2800), Vector3(-1324, 240, 2800), 60.0)
	_way("18 vesna", Vector3(-1860, 240, 3030), Vector3(-1859, 240, 3030), 60.0)
	_way("warm air", Vector3(-330, 200, 3120), Vector3(-330, 300, 3120), 80.0)
	_way("17 in", Vector3(-300, 235, 3125), Vector3(-420, 235, 3160), 20.0)
	Game.to_harbour()
	t.ok(true, "")

func test_toll(t: Check) -> void:
	Game.load_progress("")
	Game.start_flight("zz_t", 1)
	await t.ticks(3)
	space = Game.world.get_world_3d().direct_space_state
	ask.shape = ball; ask.collision_mask = 1
	for one: Array in [[400, 2700], [400, 3000], [-150, 2700], [-150, 3000]]:
		var out := 0.0
		var short := 0.0
		var rays := 0
		for y in range(140, 316, 8):
			for off in range(-36, 37, 6):
				for face: Array in [[Vector3.RIGHT, 40.0, Vector3.BACK], [Vector3.LEFT, 40.0, Vector3.BACK], [Vector3.BACK, 45.0, Vector3.RIGHT], [Vector3.FORWARD, 45.0, Vector3.RIGHT]]:
					var from: Vector3 = Vector3(one[0], y, one[1]) + face[2] * float(off)
					var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from + face[0] * 70.0, from, 1))
					if hit.is_empty():
						continue
					var d: float = (hit["position"] - from).dot(face[0]) - face[1]
					out = maxf(out, d); short += d; rays += 1
		print("NOTE gate rock %s: at most %.1f m outside its box, %.1f m inside on average (%d rays)" % [one, out, -short / maxi(rays, 1), rays])
	_way("between toll_1", Vector3(400, 225, 2850), Vector3(401, 225, 2850), 95.0)
	_way("between toll_2", Vector3(-150, 225, 2850), Vector3(-149, 225, 2850), 95.0)
	Game.to_harbour()
	t.ok(true, "")

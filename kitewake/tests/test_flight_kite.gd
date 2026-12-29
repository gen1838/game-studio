extends RefCounted
## The kite and its camera against real islands: rock never holds it, nothing passes through, up stays up.

const Pilots := preload("res://tests/flight_pilots.gd")
const LAND := 1


## Always turns towards one point, as hard as it can: the worst thing one can do near rock.
class Homing:
	extends RefCounted
	var to := Vector3.ZERO

	func _init(at: Vector3) -> void:
		to = at

	func think(kite: Node3D, _delta: float) -> KiteInput:
		var model: FlightModel = kite.get(&"model")
		var way := to - model.position
		var heading := model.heading()
		var asked := KiteInput.new()
		var turn := Vector2(heading.x, heading.z).angle_to(Vector2(way.x, way.z))
		var climb := atan2(way.y, Vector2(way.x, way.z).length()) - model.pitch
		asked.steer = Vector2(clampf(turn * 4.0, -1.0, 1.0), clampf(climb * 4.0, -1.0, 1.0)).limit_length(1.0)
		return asked


## New random stick four times a second, slips too.
class Wild:
	extends RefCounted
	var chance := RandomNumberGenerator.new()
	var asked := KiteInput.new()
	var tick := 0

	func _init(seed_value: int) -> void:
		chance.seed = seed_value

	func think(_kite: Node3D, _delta: float) -> KiteInput:
		tick += 1
		asked.slip = Vector2.ZERO
		if tick % 15 == 0:
			asked.steer = Vector2(chance.randf_range(-1.0, 1.0), chance.randf_range(-1.0, 1.0)).limit_length(1.0)
			asked.spread = 1.0 if chance.randf() < 0.1 else 0.0
			if chance.randf() < 0.25:
				asked.slip = Vector2(chance.randf_range(-1.0, 1.0), chance.randf_range(-1.0, 1.0))
		return asked


class Still:
	extends RefCounted
	var asked := KiteInput.new()

	func think(_kite: Node3D, _delta: float) -> KiteInput:
		return asked


func test_rock_never_holds_a_kite(t: Check) -> void:
	Pilots.start(null, {"position": [0, 3000, 0]})
	var world := Game.world
	var chance := RandomNumberGenerator.new()
	chance.seed = 9
	var grounds: Array[Vector3] = world.sky.get(&"grounds")
	var kites: Array[Kite] = []
	var views: Array[ChaseCamera] = []
	for i in 36:
		var ground := grounds[i % 3]
		var middle := ground + Vector3(chance.randf_range(-20.0, 20.0), chance.randf_range(-60.0, 12.0), chance.randf_range(-20.0, 20.0))
		var yaw := chance.randf() * 360.0
		var from := middle + Vector3(-sin(deg_to_rad(yaw)), chance.randf_range(-0.3, 0.6), cos(deg_to_rad(yaw))) * 110.0
		var pilot: Object = Homing.new(middle) if i % 2 == 0 else Wild.new(i)
		var kite: Kite = world.add_kite("k%d" % i, pilot, {"position": [from.x, from.y, from.z], "yaw": yaw, "speed": chance.randf_range(20.0, 75.0)})
		kites.append(kite)
		var view := ChaseCamera.new()
		view.target = kite
		view.process_physics_priority = 100
		world.add_child(view)
		views.append(view)
	var hits := {}
	var counter := func(kite: Node3D, _hull: float) -> void: hits[kite] = int(hits.get(kite, 0)) + 1
	Events.hull_changed.connect(counter)
	var small := SphereShape3D.new()
	small.radius = 0.5
	var ask := PhysicsShapeQueryParameters3D.new()
	ask.shape = small
	ask.collision_mask = LAND
	var trail: Array[PackedVector3Array] = []
	for kite: Kite in kites:
		trail.append(PackedVector3Array())
	var inside := 0
	var stuck := 0
	var view_in_rock := 0
	var tilted := 0
	var lost := 0
	var first := ""
	for tick in 60 * 20:
		await t.ticks(1)
		var space := world.get_world_3d().direct_space_state
		for i in kites.size():
			var kite := kites[i]
			trail[i].append(kite.position)
			if not kite.is_physics_processing():
				# Lost below the cloud sea and put away, far from any rock.
				if first.is_empty() and kite.position.y > world.sea_level - 50.0:
					first = "%s was put away at %s" % [kite.name, kite.position]
					stuck += 1
				continue
			ask.transform = Transform3D(Basis.IDENTITY, kite.position)
			if not space.intersect_shape(ask, 1).is_empty():
				inside += 1
				if first.is_empty():
					first = "%s in rock at tick %d %s" % [kite.name, tick, kite.position]
			if tick >= 90 and not kite.model.landed and trail[i][tick].distance_to(trail[i][tick - 90]) < 6.0:
				var far := 0.0
				for back in 90:
					far = maxf(far, trail[i][tick].distance_to(trail[i][tick - back]))
				if far < 6.0:
					stuck += 1
					if first.is_empty():
						first = "%s stuck at tick %d %s" % [kite.name, tick, kite.position]
			if tick < 3:
				continue
			ask.transform = Transform3D(Basis.IDENTITY, views[i].global_position)
			if not space.intersect_shape(ask, 1).is_empty():
				view_in_rock += 1
			# Up stays up: never on its side, and never further down than 60 degrees, in the steepest dive.
			if views[i].global_basis.y.y < 0.5 or absf(views[i].global_basis.x.y) > 0.25:
				tilted += 1
			if not views[i].is_position_in_frustum(kite.global_position) and views[i].global_position.distance_to(kite.global_position) > 3.0:
				lost += 1
	Events.hull_changed.disconnect(counter)
	t.ok(hits.size() >= 24, "only %d of 36 kites touched rock, so this proves little" % hits.size())
	t.equal(inside, 0, "ticks inside rock (%s)" % first)
	t.equal(stuck, 0, "ticks in which a kite moved less than 6 m in 1.5 s (%s)" % first)
	t.equal(view_in_rock, 0, "ticks with the camera in rock")
	t.equal(tilted, 0, "ticks with a view rolled over 14 degrees")
	t.equal(lost, 0, "ticks with the kite out of the picture")


func test_one_hit_one_price(t: Check) -> void:
	var kite := Pilots.start(Still.new())
	var ground: Vector3 = Game.world.sky.get(&"grounds")[0]
	Game.world.put(kite, {"position": [ground.x, ground.y - 12.0, ground.z + 90.0], "speed": 40.0})
	var closest := INF
	for i in 150:
		await t.ticks(1)
		closest = minf(closest, Vector2(kite.position.x, kite.position.z - ground.z).length())
	t.ok(kite.hull < 100.0 and kite.hull >= 75.0, "hull after one hit: %s" % kite.hull)
	t.ok(kite.speed > 20.0 and not kite.model.stalled, "flies on at %.0f m/s" % kite.speed)
	var away := Vector2(kite.position.x, kite.position.z - ground.z).length()
	t.ok(away > closest + 8.0, "moves away from the rock: %.0f m from its middle, at the hit %.0f m" % [away, closest])


func test_nothing_is_too_fast_for_the_pole(t: Check) -> void:
	var kite := Pilots.start(Still.new())
	var ground: Vector3 = Game.world.sky.get(&"grounds")[0]
	for speed: float in [30.0, 60.0, 90.0]:
		Game.world.put(kite, {"position": [ground.x, ground.y + 20.0, ground.z + 40.0], "speed": speed})
		await t.ticks(90)
		t.ok(kite.hull < 100.0, "at %d m/s the pole was hit" % speed)


func test_deck(t: Check) -> void:
	var pilot := Still.new()
	var kite := Pilots.start(pilot)
	var told := {"landed": 0, "speed": 0.0}
	var listen := func(_kite: Node3D, speed: float) -> void:
		told["landed"] += 1
		told["speed"] = speed
	Events.landed.connect(listen)
	var deck: Vector3 = Game.world.sky.get(&"deck")
	var way: Vector3 = Game.world.sky.get(&"deck_way")
	var yaw := rad_to_deg(atan2(-way.x, way.z))
	var from := deck + way * 26.0 + Vector3.UP * 3.0
	pilot.asked.spread = 1.0
	Game.world.put(kite, {"position": [from.x, from.y, from.z], "yaw": yaw, "pitch": -10.0, "speed": 21.0})
	await t.ticks(60 * 4)
	t.equal(told["landed"], 1, "one landing")
	t.ok(told["speed"] <= 22.0 and kite.model.landed and kite.speed == 0.0, "stands still on the deck")
	t.equal(kite.hull, 100.0, "hull after a good landing")
	t.ok((kite.position - deck).length() < 30.0, "still on the deck")
	pilot.asked.spread = 0.0
	pilot.asked.steer = Vector2(0.0, 1.0)
	await t.ticks(30)
	t.ok(not kite.model.landed and kite.position.y > deck.y + 2.0, "nose up flies again")
	# Too fast: thrown up again, alive, at no price in hull.
	pilot.asked = KiteInput.new()
	Game.world.put(kite, {"position": [from.x, from.y, from.z], "yaw": yaw, "pitch": -15.0, "speed": 34.0})
	await t.ticks(50)
	t.ok(told["landed"] == 1 and not kite.model.landed and kite.position.y > deck.y + 1.5, "34 m/s bounces")
	t.equal(kite.hull, 100.0, "hull after a bounce on the deck")
	# Over the end of the deck.
	pilot.asked.spread = 1.0
	var close := deck - way * 24.0 + Vector3.UP * 2.0
	Game.world.put(kite, {"position": [close.x, close.y, close.z], "yaw": yaw + 180.0, "pitch": -12.0, "speed": 21.0})
	kite.model.speed = 21.0
	Events.landed.disconnect(listen)


## land.forgive_height: slow, and a little too low or too high, is a landing. Far too low is not, and nobody
## is pulled down who is only flying past.
func test_near_enough_is_down(t: Check) -> void:
	var pilot := Still.new()
	var kite := Pilots.start(pilot)
	var told := {"landed": 0}
	var listen := func(_kite: Node3D, _speed: float) -> void: told["landed"] += 1
	Events.landed.connect(listen)
	var deck: Vector3 = Game.world.sky.get(&"deck")
	var way: Vector3 = Game.world.sky.get(&"deck_way")
	var yaw := rad_to_deg(atan2(-way.x, way.z))
	# Still air, so that the height is what the case says.
	var before := Air.source
	Air.source = null
	var edge := Rules.num("flight.deck_length") * 0.5
	# Height of the kite's lowest point over the deck 25 m before its edge, wings, landing wanted, speed.
	for case: Array in [[-1.8, 1.0, true, 19.0], [-0.5, 1.0, true, 19.0], [1.5, 1.0, true, 19.0], [-1.5, 0.0, true, 17.0], [-4.5, 1.0, false, 19.0], [1.0, 0.0, false, 28.0]]:
		told["landed"] = 0
		pilot.asked.spread = case[1]
		var over: float = case[0]
		var from := deck + way * (edge + 25.0) + Vector3.UP * (over + Kite.RADIUS)
		Game.world.put(kite, {"position": [from.x, from.y, from.z], "yaw": yaw, "speed": case[3]})
		var steepest := 0.0
		var last := kite.position.y
		for i in 60 * 4:
			await t.ticks(1)
			steepest = maxf(steepest, absf(kite.position.y - last))
			last = kite.position.y
			if told["landed"] > 0:
				break
		t.equal(told["landed"] > 0, case[2], "%.1f m over the deck, wings %.0f, lands (hull %.0f, height %.1f)" % [case[0], case[1], kite.hull, kite.position.y - deck.y - Kite.RADIUS])
		if case[2]:
			t.equal(kite.hull, 100.0, "at no price")
			t.ok(steepest < 0.4, "without a jump: %.2f m in one tick at most" % steepest)
	Air.source = before
	Events.landed.disconnect(listen)


## The flight says what hangs on the line. A kite put somewhere else has nothing on it until it is said again.
func test_a_load_on_the_line(t: Check) -> void:
	var kite := Pilots.start(Still.new(), {"position": [0, 1500, 0]})
	t.equal(kite.weight, &"", "nothing at the start")
	kite.weight = &"heavy"
	await t.ticks(60 * 5)
	t.ok(kite.speed < 32.0 and kite.weight == &"heavy", "slower with a bell: %.1f m/s" % kite.speed)
	Game.world.put(kite, {"position": [0, 1500, 0]})
	t.equal(kite.weight, &"", "put back, it is free")
	await t.ticks(60 * 5)
	t.near(kite.speed, 34.0, 0.1, "and flies as always")


func test_the_line_is_thrown(t: Check) -> void:
	var pilot := Still.new()
	var kite := Pilots.start(pilot, {"position": [0, 1500, 0]})
	var told := [0]
	var listen := func(thrower: Node3D) -> void: told[0] += int(thrower == kite)
	Events.line_thrown.connect(listen)
	pilot.asked.line = true
	await t.ticks(30)
	t.equal(told[0], 1, "once, and not again at once")
	await t.ticks(roundi(Feel.num("line.wait") * 60.0))
	t.equal(told[0], 2, "again after a pause")
	kite.model.landed = true
	kite._line_wait = 0.0
	kite._tell(Air.new())
	t.equal(told[0], 2, "not from a deck")
	Events.line_thrown.disconnect(listen)


func test_falling_restarts(t: Check) -> void:
	var kite := Pilots.start(Still.new())
	Game.world.put(kite, {"position": [900, -40, 900], "pitch": -60.0, "speed": 40.0})
	var waited := 0
	while Game.phase == Game.FLYING and waited < 300:
		await t.ticks(1)
		waited += 1
	t.equal(Game.phase, Game.DOWN, "lost in the cloud sea")
	var down := 0
	while Game.phase == Game.DOWN and down < 400:
		await t.ticks(1)
		down += 1
	t.ok(down <= 181, "back in the air after %.2f s" % (down / 60.0))
	var fresh: Kite = Game.world.player
	t.ok(fresh != kite and fresh.hull == 100.0 and not fresh.fallen and fresh.speed > 33.0, "a fresh kite")


func test_camera_in_a_dive_and_a_turn(t: Check) -> void:
	var pilot := Still.new()
	var kite := Pilots.start(pilot, {"position": [0, 900, 0], "pitch": -45.0})
	var view := Game.world.camera
	await t.ticks(60)
	# The horizon is straight ahead of the camera, level: is it in the picture?
	var level := view.global_position + Vector3(-view.global_basis.z.x, 0.0, -view.global_basis.z.z).normalized() * 4000.0
	t.ok(view.is_position_in_frustum(level), "horizon in the picture in a 45 degree dive")
	Game.world.put(kite, {"position": [0, 900, 0]})
	pilot.asked.steer = Vector2.RIGHT
	await t.ticks(60)
	var ahead := kite.model.heading().signed_angle_to(-view.global_basis.z, Vector3.UP)
	t.ok(ahead < deg_to_rad(-4.0), "in a right turn it looks %.0f degrees further right than the nose" % -rad_to_deg(ahead))
	var wide := view.fov
	Game.progress["settings"] = {"reduce_motion": true}
	await t.ticks(120)
	t.ok(absf(view.global_basis.x.y) < 0.01, "reduced motion: no roll")
	var before := view.fov
	pilot.asked.steer = Vector2(0.0, -1.0)
	await t.ticks(120)
	t.near(view.fov, before, 0.001, "reduced motion: width of view stays")
	t.ok(wide > 0.0, "")
	Game.progress["settings"] = {}


## The player's kite, as it is drawn, leaves the place it flies at free: level, in every dive, in a climb.
func test_the_kite_does_not_hide_the_aim(t: Check) -> void:
	var kite := Pilots.start(Still.new(), {"position": [0, 1500, 0]})
	await t.ticks(2)
	var points := PackedVector3Array()
	for part: Node in kite.get_node(^"Look").find_children("*", "MeshInstance3D", true, false):
		var shown := part as MeshInstance3D
		if points.is_empty() and shown.visible and shown.mesh != null:
			points = (kite.global_transform.affine_inverse() * shown.global_transform) * shown.mesh.get_faces()
	t.ok(points.size() > 300, "a kite of %d corners" % points.size())
	var view := ChaseCamera.new()
	view.target = kite
	Game.world.add_child(view)
	for speed: float in [30.0, 50.0]:
		for pitch: float in [20.0, 0.0, -10.0, -20.0, -30.0, -40.0, -50.0, -60.0, -70.0]:
			Game.world.put(kite, {"position": [0, 1500, 0], "pitch": pitch, "speed": speed})
			view._follow(0.0)
			var seen := view.global_transform.affine_inverse() * kite.global_transform
			var tall := tan(deg_to_rad(view.fov) * 0.5) * 2.0
			var aim := _on_screen(seen * Vector3(0.0, 0.0, -150.0), tall)
			var free := INF
			for i in range(0, points.size(), 3):
				var a := _on_screen(seen * points[i], tall)
				var b := _on_screen(seen * points[i + 1], tall)
				var c := _on_screen(seen * points[i + 2], tall)
				if absf((b - a).cross(c - a)) > 0.0000001 and Geometry2D.point_is_inside_triangle(aim, a, b, c):
					free = 0.0
					break
				free = minf(free, minf(aim.distance_to(a), minf(aim.distance_to(b), aim.distance_to(c))))
			t.ok(free > 0.03, "nose %.0f, %.0f m/s: free by %.1f %% of the picture's height" % [pitch, speed, free * 100.0])


## In shares of the picture's height.
func _on_screen(at: Vector3, tall: float) -> Vector2:
	return Vector2(at.x, at.y) / maxf(-at.z, 0.1) / tall


## Everything of the kite and of Tam but scarf and tails is in the picture: slow and fast, up, level and in every dive.
func test_tam_is_whole_in_the_picture(t: Check) -> void:
	var kite := Pilots.start(Still.new(), {"position": [0, 1500, 0]})
	await t.ticks(2)
	var look := kite.get_node(^"Look") as KiteModel
	var to := kite.global_transform.affine_inverse() * look.global_transform
	var points := PackedVector3Array()
	for i in look.kite.mesh.get_surface_count():
		var drawn := look.kite.mesh.surface_get_arrays(i)
		for k in drawn[Mesh.ARRAY_VERTEX].size():
			# 2 marks a scarf or a tail.
			if drawn[Mesh.ARRAY_TEX_UV2][k].x < 1.5:
				points.append(to * drawn[Mesh.ARRAY_VERTEX][k])
	t.ok(points.size() > 300, "a kite of %d corners" % points.size())
	var view := ChaseCamera.new()
	view.target = kite
	Game.world.add_child(view)
	for speed: float in [16.0, 30.0, 55.0]:
		for pitch: float in [40.0, 20.0, 0.0, -10.0, -20.0, -35.0, -50.0, -70.0]:
			Game.world.put(kite, {"position": [0, 1500, 0], "pitch": pitch, "speed": speed})
			view._follow(0.0)
			var seen := view.global_transform.affine_inverse() * kite.global_transform
			var tall := tan(deg_to_rad(view.fov) * 0.5) * 2.0
			var low := 0.0
			for point: Vector3 in points:
				low = minf(low, _on_screen(seen * point, tall).y)
			t.ok(low > -0.48, "nose %.0f, %.0f m/s: lowest place %.0f %% of the way down" % [pitch, speed, 50.0 - low * 100.0])


## The kite glides to its lower place on the screen and back when a dive begins and ends.
func test_a_dive_begins_and_ends_without_a_jerk(t: Check) -> void:
	for speed: float in [20.0, 45.0]:
		var pilot := Nose.new()
		var kite := Pilots.start(pilot, {"position": [0, 1500, 0], "speed": speed})
		await t.ticks(40)
		for nose: float in [-50.0, 10.0]:
			pilot.nose = nose
			var place := 0.0
			var step := 0.0
			var worst := 0.0
			for i in 120:
				await t.ticks(1)
				var view: Camera3D = Game.world.camera
				var now := _on_screen(view.global_transform.affine_inverse() * kite.global_position, tan(deg_to_rad(view.fov) * 0.5) * 2.0).y
				if i > 1:
					worst = maxf(worst, absf(now - place - step))
				step = now - place
				place = now
			t.ok(worst < 0.006, "from %.0f m/s to nose %.0f: the kite's way on the screen changes by %.2f %% of its height in a tick at most" % [speed, nose, worst * 100.0])


class Nose:
	extends RefCounted
	var nose := 0.0

	func think(kite: Node3D, _delta: float) -> KiteInput:
		var asked := KiteInput.new()
		asked.steer.y = clampf((deg_to_rad(nose) - (kite.get(&"model") as FlightModel).pitch) * 5.0, -1.0, 1.0)
		return asked

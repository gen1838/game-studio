extends RefCounted
## One bell under two kites: pure models, with the simulated hands of tests/flight_pilots.gd.

const Pilots := preload("res://tests/flight_pilots.gd")
const TICK := 1.0 / 60.0

## The way: at a second, turn by so many degrees; at a second, be so high.
const TURNS := [[15.0, 35.0], [40.0, -50.0], [70.0, 60.0], [100.0, -45.0]]
const HEIGHTS := [[25.0, 12.0], [58.0, 0.0], [88.0, 12.0]]
## Gusts: second, who, m/s, seconds. The first is weak.
const GUSTS := [[8.0, 1, 1.2, 5.0], [30.0, 0, -4.0, 2.0], [48.0, 1, -2.7, 5.0], [78.0, 1, 2.7, 5.0], [93.0, 0, 4.0, 2.0], [108.0, 1, -2.7, 5.0]]
const LONG := 125.0


class Body:
	extends Node3D
	var model: FlightModel


## `watch` "": flies the way and never looks at the partner. "watches": goes with him from 1 m of height on.
## "clumsy": sees it half a second later, and only from 2.5 m on.
class Hands:
	extends "res://tests/flight_pilots.gd".Beginner
	var other: FlightModel
	var watch := ""
	var clock := 0.0
	## The height that the way calls 0.
	var ground := 0.0
	var _heights: Array[float] = []

	func plan(m: FlightModel) -> Vector3:
		var turn := 0.0
		for one: Array in TURNS:
			turn += deg_to_rad(one[1]) if clock >= one[0] else 0.0
		var high := 0.0
		for one: Array in HEIGHTS:
			high = one[1] if clock >= one[0] else high
		var wish := ground + high - m.position.y
		_heights.append(other.position.y - m.position.y)
		var seen: float = _heights.pop_front() if _heights.size() > (30 if watch == "clumsy" else 1) else 0.0
		if watch != "" and absf(seen) > (2.5 if watch == "clumsy" else 1.0):
			wish = seen * 2.0
		return Vector3(clampf(-angle_difference(m.yaw, turn) / deg_to_rad(40.0), -0.6, 0.6), clampf(wish * 1.5, -22.0, 22.0), 0.0)


## One flight. {"slipped": second or -1, "near": least metres, "high": share of time too high or low, "worst": strain}
static func fly(hands: StringName, watch: String, seed_value: int, wild := false) -> Dictionary:
	var you := FlightModel.new(Vector3.ZERO, 0.0, 0.0, 27.0)
	var partner := FlightModel.new(Vector3(Rules.num("carry.share_side"), 0.0, 0.0), 0.0, 0.0, 27.0)
	you.weight = FlightModel.HEAVY
	partner.weight = FlightModel.HEAVY
	var pilot := Hands.new(hands, seed_value)
	pilot.other = partner
	pilot.watch = watch
	var body := Body.new()
	body.model = you
	var line := SharedLine.new()
	var found := {"slipped": -1.0, "near": INF, "high": 0.0, "worst": 0.0}
	var air := Air.new()
	var chance := RandomNumberGenerator.new()
	chance.seed = seed_value
	var any := KiteInput.new()
	for i in int(LONG / TICK):
		var time := i * TICK
		pilot.clock = time
		for one: Array in GUSTS:
			if absf(time - one[0]) < TICK * 0.5:
				line.gust(one[1], one[2], one[3])
		var ask := pilot.think(body, TICK)
		if wild:
			# Somebody who tries to hit him: now straight at him, now anywhere.
			if i % 20 == 0:
				any.steer = Vector2(chance.randf_range(-1.0, 1.0), chance.randf_range(-1.0, 1.0))
			ask = any
			if int(time) % 10 < 5:
				var to := partner.position - you.position
				var yaw := atan2(-to.x, -to.z)
				ask = KiteInput.new()
				ask.steer = Vector2(clampf(-angle_difference(you.yaw, yaw) * 4.0, -1.0, 1.0), clampf(to.y * 0.3, -1.0, 1.0))
		line.step(you, partner, TICK)
		var his := Partner.steer(partner, you, 1.0, line.gust_on(SharedLine.PARTNER) != 0.0)
		you.step(ask, air, TICK)
		partner.step(his, air, TICK)
		found.near = minf(found.near, you.position.distance_to(partner.position))
		found.high += TICK / LONG if absf(line.higher) > Rules.num("carry.share_slack") else 0.0
		found.worst = maxf(found.worst, line.strain)
		if line.slipped() and found.slipped < 0.0:
			found.slipped = time
			if not wild:
				break
	pilot.done()
	body.free()
	return found


## The condition of the designer: two kites never fly through each other, whatever the hands do.
func test_never_through_each_other(t: Check) -> void:
	for wild: bool in [false, true]:
		for hands: StringName in [&"keys", &"mouse", &"stick"]:
			var nearest := INF
			for seed_value in 8:
				nearest = minf(nearest, fly(hands, "watches", seed_value, wild).near)
			print("FLOWN shared load, %s, wild %s: nearest %.2f m" % [hands, wild, nearest])
			t.ok(nearest >= 6.0, "%s%s: never nearer than %.1f m" % [hands, ", trying to hit him" if wild else "", nearest])


## Watching him must carry the bell home, not watching him must lose it: 20 flights each.
func test_the_bell_asks_for_your_eyes(t: Check) -> void:
	for hands: StringName in [&"keys", &"mouse", &"stick"]:
		for watch: String in ["watches", "clumsy", ""]:
			var lost := 0
			var first := 0
			for seed_value in 20:
				var one := fly(hands, watch, 100 + seed_value)
				lost += int(one.slipped >= 0.0)
				first += int(one.slipped >= 0.0 and one.slipped < 25.0)
			var said := "%s, %s: lost in %d of 20" % [hands, watch if watch != "" else "does not watch", lost]
			print("FLOWN shared load, %s, first gust %d" % [said, first])
			t.ok(lost >= 12 if watch == "" else lost <= (6 if watch == "clumsy" else 3), said)
			t.equal(first, 0, said + ", to the first, weak gust")


## The real thing: two kites in the world, the camera, the load taken and set down. Half of the time in turns.
static func in_the_air(hands: StringName, seed_value: int, seconds := LONG) -> Dictionary:
	var pilot := Hands.new(hands, seed_value)
	pilot.watch = "watches"
	var you := Pilots.start(pilot, {"position": [0, 3000, 0], "speed": 27})
	var tree := you.get_tree()
	var other: Kite = Game.world.add_kite(&"barnaby", null, {"position": [Rules.num("carry.share_side"), 3000, 0], "speed": 27})
	pilot.other = other.model
	pilot.ground = you.position.y
	var shared := SharedLoad.take(you, other)
	var view: ChaseCamera = Game.world.camera
	var found := {"near": INF, "worst": 0.0, "seen": 0.0, "him": 0.0, "bell": 0.0, "you": 0.0, "slipped": false, "back": 0.0, "turned": 0.0}
	shared.slipped.connect(func() -> void: found.slipped = true)
	var ticks := int(seconds / TICK)
	var yaw_before := 0.0
	for i in ticks:
		var time := i * TICK
		pilot.clock = time
		for one: Array in GUSTS:
			if absf(time - (one[0] - Feel.num("shared.gust_warning"))) < TICK * 0.5:
				shared.gust(one[1], one[2], one[3])
		await tree.physics_frame
		found.near = minf(found.near, you.position.distance_to(other.position))
		found.worst = maxf(found.worst, shared.line.strain)
		found.turned = maxf(found.turned, absf(angle_difference(yaw_before, view.global_rotation.y)) / TICK)
		yaw_before = view.global_rotation.y
		if time < 3.0:
			continue
		var both := [_whole(view, you), _whole(view, other), _sees(view, shared.bell)]
		var part := 1.0 / (ticks - 180)
		found.you += part if both[0] else 0.0
		found.him += part if both[1] else 0.0
		found.bell += part if both[2] else 0.0
		found.seen += part if both[0] and both[1] and both[2] else 0.0
	shared.set_down()
	for i in 150:
		await tree.physics_frame
	found.back = view.global_position.distance_to(you.global_position)
	found["weight"] = you.weight
	return found


static func _whole(view: Camera3D, kite: Kite) -> bool:
	var wing := kite.global_basis.x * 2.3
	return _sees(view, kite.global_position + wing) and _sees(view, kite.global_position - wing)


## In a picture of 16 by 9, whatever window the check has.
static func _sees(view: Camera3D, at: Vector3) -> bool:
	var place := view.global_transform.affine_inverse() * at
	var edge := tan(deg_to_rad(view.fov) * 0.5) * -place.z
	return place.z < 0.0 and absf(place.y) < edge and absf(place.x) < edge * 16.0 / 9.0


func test_both_kites_and_the_bell_are_seen(t: Check) -> void:
	for hands: StringName in [&"stick", &"mouse", &"keys"]:
		var one: Dictionary = await in_the_air(hands, 3)
		print("FLOWN shared load in the air, %s: %s" % [hands, one])
		t.ok(one.seen >= 0.9, "%s: both kites and the bell in the picture %.0f%% of the time (you %.0f, he %.0f, bell %.0f)" % [hands, one.seen * 100, one.you * 100, one.him * 100, one.bell * 100])
		t.ok(one.near >= 6.0, "%s: never nearer than %.1f m" % [hands, one.near])
		t.ok(not one.slipped, "%s: the bell comes home, worst strain %.2f" % [hands, one.worst])
		t.ok(one.back < 10.0 and one.weight == &"", "%s: set down, the camera comes back to %.1f m and the kite is light" % [hands, one.back])


## The bell slipped, everybody is put back and it is taken again: a fresh line, and only one.
func test_taken_again(t: Check) -> void:
	var you := Pilots.start(null, {"position": [0, 3000, 0], "speed": 27})
	var tree := you.get_tree()
	var other: Kite = Game.world.add_kite(&"barnaby", null, {"position": [30, 3000, 0], "speed": 27})
	var said := {"red": 0, "slipped": 0, "seen": 0}
	var shared := SharedLoad.take(you, other)
	shared.strained.connect(func(on: bool) -> void: said.red += int(on))
	shared.slipped.connect(func() -> void: said.slipped += 1)
	shared.gust_seen.connect(func(_who: int, _lift: float) -> void: said.seen += 1)
	shared.gust(SharedLine.PARTNER, 9.0, 12.0)
	for i in 60 * 12:
		await tree.physics_frame
	t.ok(said.red == 1 and said.slipped == 1 and said.seen == 1, "too far too long: red, slipped and the gust are each said once: %s" % said)
	Game.world.put(you, {"position": [0, 3000, 0], "speed": 27})
	Game.world.put(other, {"position": [14, 3000, 0], "speed": 27})
	var again := SharedLoad.take(you, other)
	for i in 60:
		await tree.physics_frame
	t.ok(again.line.strain == 0.0 and you.weight == FlightModel.HEAVY and other.weight == FlightModel.HEAVY, "taken again: no strain, both heavy")
	t.equal(Game.world.get_children().filter(func(node: Node) -> bool: return node is SharedLoad).size(), 1, "lines between them")
	again.set_down()
	await tree.physics_frame
	await tree.physics_frame
	t.ok(you.model.drawn == Vector3.ZERO and you.model.tugged == 0.0 and you.weight == &"", "set down: nothing pulls any more")

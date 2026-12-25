extends RefCounted
## The wake: lift beside the path another kite flew, against rules/numbers.json, later.wake_*.

const Pilots := preload("res://tests/flight_pilots.gd")
const TICK := 1.0 / 60.0
const HIGH := 1500.0


## Keeps the nose level and turns as told.
class Level:
	extends RefCounted
	var turn := 0.0
	var fire := false

	func think(kite: Node3D, _delta: float) -> KiteInput:
		var model: FlightModel = kite.get(&"model")
		var asked := KiteInput.new()
		asked.steer = Vector2(turn, clampf(-model.pitch * 5.0, -1.0, 1.0))
		asked.fire = fire
		return asked


## Somebody to shoot at.
class Mark:
	extends Level
	var open := false

	func bolt_damage() -> float:
		return 8.0


## A kite with a lamp from the post: lead.answered_reach.
class Lamp:
	extends Level
	var wake_reach := 50.0


## The player's own pilot with nothing in his hands.
class HandsOff:
	extends RefCounted
	var pilot := PlayerPilot.new()

	func _init(device: StringName) -> void:
		pilot.device = device

	func think(kite: Node3D, delta: float) -> KiteInput:
		var asked := KiteInput.new()
		asked.steer = pilot.steer(Vector2.ZERO, Vector2.ZERO, kite.get(&"model"), delta)
		return asked


func test_where_it_lifts(t: Check) -> void:
	var wake := Wake.new(Vector3(0.0, 100.0, 0.0))
	for i in 180:
		wake.keep(Vector3(0.0, 100.0, -34.0 * TICK * (i + 1)))
	var full := Rules.num("later.wake_lift")
	var reach := Rules.num("later.wake_length")
	var band := Rules.list("later.wake_side")
	var middle := (band[0] + band[1]) * 0.5
	# Metres to the right, up, and behind the kite; the share of the lift; what it is.
	for case: Array in [
			[middle, 0.0, 20.0, 1.0, "beside the right wing"], [-middle, 0.0, 20.0, 1.0, "beside the left wing"],
			[band[0], 0.0, 20.0, 1.0, "the near edge"], [band[1], 0.0, 20.0, 1.0, "the far edge"],
			[0.0, 0.0, 20.0, 0.0, "right behind"], [band[1] + 3.0, 0.0, 20.0, 0.0, "too far out"],
			[middle, 0.0, reach - 0.5, 1.0, "at the end"], [middle, 0.0, reach + 3.0, 0.0, "past the end"],
			[middle, 0.0, 0.0, 0.0, "side by side"], [middle, 0.0, -10.0, 0.0, "in front"],
			[middle, 5.0, 20.0, 1.0, "a little above"], [middle, 12.0, 20.0, 0.0, "high above"], [middle, -12.0, 20.0, 0.0, "far below"]]:
		var at := wake.now + Vector3(case[0], case[1], case[2])
		t.near(wake.lift_at(at, reach), full * float(case[3]), 0.01, case[4])
	t.near(wake.beside(wake.now + Vector3(7.0, 2.0, 30.0), reach).distance_to(Vector3(7.0, 2.0, 30.0)), 0.0, 0.01, "right, above and behind")
	# What is drawn is where the lift is.
	for side: float in [-1.0, 1.0]:
		var line := wake.line(side, reach)
		t.ok(line.size() > 5, "a line of %d places" % line.size())
		for place: Vector3 in line:
			t.near(wake.lift_at(place, reach), full, 0.01, "the line lies in the lift")
		t.near(line[line.size() - 1].distance_to(line[0]), reach - Feel.num("wake.start"), 0.1, "from start to end")


func test_path(t: Check) -> void:
	var kite := Pilots.start(Level.new(), {"position": [0, HIGH, 0], "speed": 34})
	await t.ticks(121)
	var path := kite.path(1.0)
	t.equal(path.size(), 11, "now, and ten places in the last second")
	t.ok(path[0].distance_to(kite.position) < 0.01, "the first is where it is now")
	for i in range(1, path.size() - 1):
		t.near(path[i].distance_to(path[i + 1]), kite.speed * 0.1, 0.15, "0.1 s apart")
	t.ok(path[10].z > path[1].z, "the newest first")
	t.ok(kite.path(60.0).size() <= Feel.num("wake.path_seconds") * 10.0 + 1.0, "it ends somewhere")
	Game.world.put(kite, {"position": [500, HIGH, 0]})
	await t.ticks(30)
	t.ok(Array(kite.path(12.0)).all(func(at: Vector3) -> bool: return at.x > 490.0), "nothing from before a jump")


## The point of it: hands off, close behind somebody and beside his path, you catch up. Elsewhere you do not.
func test_following_makes_you_quicker(t: Check) -> void:
	for device: StringName in [PlayerPilot.STICK, PlayerPilot.KEYS, PlayerPilot.MOUSE]:
		var pilot := HandsOff.new(device)
		# Beside his path, then straight behind him, then beside it in a flight without wakes.
		var gained: Array[float] = []
		for case: Array in [[10.0, true], [0.0, true], [10.0, false]]:
			var you := await _pair(t, pilot, Level.new(), case[0], 36.0, case[1])
			var him: Node3D = Game.world.kites()[1]
			var before := him.position.distance_to(you.position)
			await t.ticks(60 * 10)
			gained.append(before - him.position.distance_to(you.position))
			t.near(you.position.y, HIGH, 3.0, "%s, %.0f m beside: well inside the lift, up and down" % [device, case[0]])
		# With the nose lowered at once the rules give 18.8 m. Letting go lowers it gently.
		t.ok(gained[0] > 12.5, "%s: %.1f m nearer in 10 s" % [device, gained[0]])
		t.ok(absf(gained[1]) < 1.0 and absf(gained[2]) < 1.0, "%s: nothing without it, %.1f and %.1f m" % [device, gained[1], gained[2]])
		pilot.pilot.free()


## "Held level with the nose slightly down, it gives you 38 m/s instead of 34."
func test_speed_in_the_wake(t: Check) -> void:
	var pilot := PlayerPilot.new()
	pilot.device = PlayerPilot.STICK
	var m := FlightModel.new()
	var air := Air.new()
	air.lift = Rules.num("later.wake_lift")
	m.wake = air.lift
	var asked := KiteInput.new()
	for i in 60 * 40:
		asked.steer = pilot.steer(Vector2.ZERO, Vector2.ZERO, m, TICK)
		m.step(asked, air, TICK)
	t.near(m.speed, 38.0, 1.0, "speed in the end")
	t.near(m.velocity.y, 0.0, 0.2, "and level")
	pilot.free()


func test_who_feels_it(t: Check) -> void:
	var reach := Rules.num("later.wake_length")
	# Rivals and followers feel it like you: here the player leads.
	var him := Level.new()
	var you := await _pair(t, him, Level.new(), 10.0, -20.0, true)
	var other: Kite = Game.world.kites()[1]
	await t.ticks(30)
	t.near(other.model.wake, Rules.num("later.wake_lift"), 0.1, "behind the player he is lifted")
	t.equal(you.model.wake, 0.0, "and the player in front is not")

	# A lamp from the post holds it further.
	for case: Array in [[Level.new(), 0.0], [Lamp.new(), Rules.num("later.wake_lift")]]:
		await _pair(t, him, case[0], 10.0, -(reach + 5.0), true)
		await t.ticks(20)
		t.near((Game.world.kites()[1] as Kite).model.wake, case[1], 0.1, "%.0f m behind" % (reach + 5.0))

	# Two in front do not lift twice.
	you = await _pair(t, him, Level.new(), 10.0, 20.0, true)
	Game.world.add_kite(&"third", Level.new(), {"position": [-10, HIGH, -20], "speed": 34})
	await t.ticks(30)
	t.near(you.model.wake, Rules.num("later.wake_lift"), 0.1, "between two wakes")

	# Never your own: round in circles through the place where you were.
	him.turn = 0.6
	Pilots.start(him, {"position": [0, HIGH, 0]})
	Game.world.flight["wake"] = true
	var felt := 0.0
	for i in 60 * 20:
		await t.ticks(1)
		felt = maxf(felt, (Game.world.player as Kite).model.wake)
	t.equal(felt, 0.0, "your own wake")
	t.equal((Game.world.player as Kite).wake_of, null, "nobody's")


## Right behind him the player's aim swings. Bolts go where the ring is told to be, and nowhere else it swings.
func test_aim_shakes_right_behind(t: Check) -> void:
	var most := Rules.num("later.wake_shake")
	var him := Mark.new()
	var you := Level.new()
	var fired: Array[float] = []
	var listen := func(kite: Node3D, _at: Vector3, velocity: Vector3) -> void:
		if kite == Game.world.player:
			fired.append(rad_to_deg(velocity.angle_to(kite.global_basis * (kite as Kite).aim_way())))
	Events.bolt_fired.connect(listen)
	# Metres beside his path, wakes in this flight, he is open, and whether the aim swings.
	for case: Array in [[0.0, true, false, true], [4.5, true, false, false], [10.0, true, false, false], [0.0, false, false, false], [0.0, true, true, false]]:
		him.open = case[2]
		you.fire = false
		var kite := await _pair(t, you, him, case[0], 25.0, case[1])
		you.fire = true
		var off: Array[float] = []
		for i in 60 * 3:
			await t.ticks(1)
			off.append(rad_to_deg(kite.aim_way().angle_to(Vector3.FORWARD)))
		var what := "%.1f m beside, wakes %s, open %s: %.2f degrees" % [case[0], case[1], case[2], off.max()]
		if case[3]:
			t.ok(off.max() > most * 0.8 and off.max() <= most + 0.01, what)
			t.ok(off.min() < most * 0.1, "and it passes the middle")
		else:
			t.near(off.max(), 0.0, 0.001, what)
	t.ok(fired.size() > 10 and fired.max() < 0.05, "%d bolts, each along aim_way" % fired.size())
	Events.bolt_fired.disconnect(listen)

	# A rival behind the player aims as before.
	await _pair(t, Level.new(), Mark.new(), 0.0, -25.0, true)
	await t.ticks(30)
	t.equal((Game.world.kites()[1] as Kite).aim_way(), Vector3.FORWARD, "only the player's aim")


func test_who_leaves_one(t: Check) -> void:
	for case: Array in [["landed", func(kite: Kite) -> void: kite.model.landed = true], ["fallen", func(kite: Kite) -> void: kite.fallen = true],
			["taken away", func(kite: Kite) -> void: Game.world.remove_kite(kite)]]:
		var you := await _pair(t, Level.new(), Level.new(), 10.0, 20.0, true)
		await t.ticks(30)
		t.ok(you.model.wake > 1.0, "lifted before")
		t.equal(you.wake_of, Game.world.kites()[1], "and it is known whose it is")
		(case[1] as Callable).call(Game.world.kites()[1])
		# Asked at once: a kite that has "landed" in the air takes off again.
		t.equal(you._wake_lift(), 0.0, "no wake from a kite that is %s" % case[0])
		t.equal(you.wake_of, null, "and nobody's")
		await t.ticks(2)
		await t.tree.process_frame
		t.ok(case[0] != "taken away" or you.wake_of == null, "also once he is gone")
	var from := int(Feel.num("wake.from_flight"))
	for case: Array in [[{}, false], [{"order": from - 1}, false], [{"order": from}, true], [{"order": from, "wake": false}, false], [{"order": 1, "wake": true}, true]]:
		t.equal(Wake.blows(case[0]), case[1], "wakes in a flight with %s" % case[0])


func test_it_can_be_seen(t: Check) -> void:
	await _pair(t, Level.new(), Level.new(), 10.0, 20.0, true)
	await t.ticks(30)
	await t.tree.process_frame
	var marks: MeshInstance3D = null
	for child: Node in Game.world.player.get_children():
		if child is MeshInstance3D and child.mesh is ImmediateMesh:
			marks = child
	t.ok(marks != null and marks.mesh.get_surface_count() == 1, "two lines behind him")
	Game.world.flight["wake"] = false
	await t.tree.process_frame
	await t.tree.process_frame
	t.ok(marks != null and marks.mesh.get_surface_count() == 0, "none in a flight without wakes")


## You, and one other kite `ahead` metres in front, his path `beside` metres to your left. Both at 34 m/s,
## and he has already flown long enough to leave a wake.
func _pair(t: Check, yours: Object, his: Object, beside: float, ahead: float, wakes: bool) -> Kite:
	var you := Pilots.start(yours, {"position": [0, HIGH, 0], "speed": 34})
	Game.world.flight["wake"] = false
	var him := Game.world.add_kite(&"other", his, {"position": [-beside, HIGH, -ahead], "speed": 34})
	await t.ticks(120)
	t.near(you.position.z - him.position.z, ahead, 1.5, "the gap at the start")
	Game.world.flight["wake"] = wakes
	return you

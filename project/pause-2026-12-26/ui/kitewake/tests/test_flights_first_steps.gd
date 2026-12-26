extends RefCounted
## The first minute of flight 1, for somebody who has never flown: only holding "up", or following each sign
## late and roughly, with mouse, keys and stick. KITEWAKE_LONG=1 flies twenty late ones for each device.

const Pilots := preload("res://tests/flights_pilots.gd")
const DEVICES: Array[StringName] = [PlayerPilot.MOUSE, PlayerPilot.KEYS, PlayerPilot.STICK]


## The owner's first flight: he steered up and was pushed down. Now up is up, and it leads into the seeds.
func test_only_holding_up(t: Check) -> void:
	for device: StringName in DEVICES + [&"mouse, with rests"] as Array[StringName]:
		var seen := {"sank": 0.0, "top": 0.0, "in": -1.0, "at": 0.0, "lesson": true, "told": -1.0, "moved": -1.0, "before": -INF}
		var watch := func() -> void:
			var facts: FlightFacts = Game.world.runner.get(&"facts")
			var kite := facts.player
			seen["top"] = maxf(seen["top"], kite.position.y)
			if facts.inside("warm_up_air") and seen["in"] < 0.0:
				seen["in"] = Game.seconds()
				seen["at"] = kite.position.y
			if kite.position.y < seen["before"] and facts.seconds - facts.back_at > 1.0:
				seen["sank"] += seen["before"] - kite.position.y
			seen["before"] = kite.position.y
			var lesson: Dictionary = Game.world.runner.get(&"lesson")
			if Game.seconds() > 0.2 and (lesson.get("move", "") != "dive" or not facts.done.is_empty()):
				seen["lesson"] = false
			if seen["told"] < 0.0 and lesson.get("goal", "") == "a1_f1_goal_high":
				seen["told"] = Game.seconds()
			if seen["moved"] < 0.0 and facts.back_at > -INF:
				seen["moved"] = Game.seconds()
		await Pilots.fly(t, "the_letter", func(_map: LaneMap, _step: int) -> Object: return HoldsUp.new(device) if device in DEVICES else Pushes.new(PlayerPilot.MOUSE), 100.0, 1000, watch)
		print("NOTE only up, by %s: in the seeds after %.1f s at %.0f m, highest %.0f m, sank %.1f m in all, told to dive at %.1f s, put back at %.1f s" % [device, seen["in"], seen["at"], seen["top"], seen["sank"], seen["told"], seen["moved"]])
		t.ok(seen["moved"] < 0.0 or (seen["told"] > 0.0 and seen["moved"] - seen["told"] >= 10.0), "%s: nobody is moved without ten seconds of warning" % device)
		t.ok(seen["in"] > 0.0, "%s: up leads into the golden seeds" % device)
		t.ok(seen["sank"] < 1.0, "%s: never sinks: %.1f m" % [device, seen["sank"]])
		t.ok(seen["top"] < Rules.num("sky.ceiling"), "%s: never meets the ceiling: %.0f m" % [device, seen["top"]])
		t.ok(seen["lesson"], "%s: the first sign stays until it is done" % device)


func test_every_sign_late_by_mouse(t: Check) -> void:
	await _late(t, PlayerPilot.MOUSE)


func test_every_sign_late_by_keys(t: Check) -> void:
	await _late(t, PlayerPilot.KEYS)


func test_every_sign_late_by_stick(t: Check) -> void:
	await _late(t, PlayerPilot.STICK)


func _late(t: Check, device: StringName) -> void:
	var all := 20 if OS.get_environment("KITEWAKE_LONG") == "1" else 2
	var times: Array[float] = []
	var falls := 0
	for i in all:
		var worst := {"back": 0.0, "share": 0.0, "move": ""}
		var watch := func() -> void:
			var lesson: Dictionary = Game.world.runner.get(&"lesson")
			var under_way: String = Game.world.runner.get(&"facts").step
			if under_way == worst["move"]:
				worst["back"] = maxf(worst["back"], worst["share"] - float(lesson.get("share", 0.0)))
			worst["share"] = lesson.get("share", 0.0)
			worst["move"] = under_way
		var how := await Pilots.fly(t, "the_letter", func(_map: LaneMap, _step: int) -> Object: return Late.new(device, i + 1), 120.0, 3, watch)
		falls += how["falls"]
		times.append(how["seconds"])
		t.ok(how["steps"].size() == 3 and how["seconds"] <= 90.0, "%s, %d: all three within 90 s: %s" % [device, i + 1, how["steps"]])
		t.ok(how["falls"] > 0 or worst["back"] < 0.001, "%s, %d: no bar falls back" % [device, i + 1])
	times.sort()
	print("NOTE late by 3 s, %s: %d flown, all three after %.0f to %.0f s, median %.0f, falls %d" % [device, all, times[0], times[-1], times[all / 2], falls])


## Barnaby does it first, and waits. The race begins for both together.
func test_barnaby_shows_and_waits(t: Check) -> void:
	var seen := {"steps": {}, "far": 0.0, "away": 0.0}
	var watch := func() -> void:
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		if facts.done.size() < 3:
			var his: Node3D = facts.kites["barnaby"]
			seen["away"] = Vector2(his.position.x, his.position.z - 2950.0).length()
			seen["far"] = maxf(seen["far"], seen["away"] if facts.seconds > 45.0 else 0.0)
	var how := await Pilots.fly(t, "the_letter", func(_map: LaneMap, _step: int) -> Object: return HoldsUp.new(PlayerPilot.KEYS), 80.0, 1000, watch)
	print("NOTE Barnaby waits: %.0f m from the column at most, spoken %s" % [seen["far"], how["spoken"]])
	t.ok(seen["far"] < 160.0, "he circles in the seeds for as long as it takes")


## Perhaps what the owner did: pushes the mouse up, rests, and pushes again whenever the kite levels a little.
class Pushes:
	extends HoldsUp
	var _push := 0.0

	func think(kite: Node3D, delta: float) -> KiteInput:
		_push = maxf(_push - delta, -0.6)
		if _push <= -0.6 and Steering.heading(kite).y < 0.2:
			_push = 0.35
		return hold(kite, Vector2(0.0, 1.0 if _push > 0.0 else 0.0), delta)


class HoldsUp:
	extends RefCounted
	var _hands := PlayerPilot.new()

	func _init(device: StringName) -> void:
		_hands.device = device

	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE and is_instance_valid(_hands):
			_hands.free()

	func think(kite: Node3D, delta: float) -> KiteInput:
		return hold(kite, Vector2(0.0, 1.0), delta)

	## The same wish for every device: stick and keys as they stand, the mouse as a hand that moves.
	func hold(kite: Node3D, way: Vector2, delta: float) -> KiteInput:
		var asked := KiteInput.new()
		var moved := Vector2.ZERO
		if _hands.device == PlayerPilot.MOUSE:
			moved = Vector2((way.x - _hands.lean) * 25.0, -way.y * 8.0)
			way = Vector2.ZERO
		elif _hands.device == PlayerPilot.KEYS:
			way = Vector2(signf(way.x) if absf(way.x) > 0.3 else 0.0, signf(way.y) if absf(way.y) > 0.3 else 0.0)
		asked.steer = _hands.steer(way, moved, kite.get(&"model"), delta)
		return asked


## Does what the sign said three seconds ago, roughly, and sees the cloud below.
class Late:
	extends HoldsUp
	var _signs: Array[String] = []
	var _chance := RandomNumberGenerator.new()
	var _wrong := Vector2.ZERO
	var _tick := 0

	func _init(device: StringName, seed_value: int) -> void:
		super(device)
		_chance.seed = seed_value

	func think(kite: Node3D, delta: float) -> KiteInput:
		_signs.append(Game.world.runner.get(&"lesson").get("move", ""))
		var now: String = _signs.pop_front() if _signs.size() > 180 else ""
		_tick += 1
		if _tick % 20 == 1:
			_wrong = Vector2(_chance.randf_range(-0.35, 0.35), _chance.randf_range(-0.35, 0.35))
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var to := facts.map.place("warm_up_air") - kite.position
		var ahead := Steering.heading(kite)
		var turn := clampf(Vector2(ahead.x, ahead.z).angle_to(Vector2(to.x, to.z)) / 0.6, -1.0, 1.0)
		var way := Vector2.ZERO
		match now:
			"dive":
				way = Vector2(0.0, -0.9 if ahead.y > -0.6 else 0.0)
			"climb":
				way = Vector2(0.0, 0.9)
			"circle":
				way = Vector2(0.7, 0.5) if facts.inside("warm_up_air") else Vector2(turn, 0.3)
		if kite.position.y < 60.0 and ahead.y < 0.1:
			way.y = 1.0
		return hold(kite, way + (_wrong if now != "" else Vector2.ZERO), delta)

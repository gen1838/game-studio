extends RefCounted
## Scripted players for the checks of whole flights. They fly a path like a racer does, through KiteInput,
## and get no help. `fly` plays a flight to its end and says how it went.

const NEVER := 20.0 * 60.0


## Plays a flight. Gives {"ended", "seconds" in the air, "falls", "facts", "spoken" keys, "why"}.
static func fly(t: Check, flight: String, pilot: Callable, most := 600.0) -> Dictionary:
	var how := {"ended": false, "seconds": 0.0, "falls": 0, "spoken": [], "steps": [], "facts": null, "waited": 0.0}
	var on_end := func(_flight: String, won: bool) -> void: how["ended"] = won
	var on_line := func(_who: String, key: String) -> void: how["spoken"].append(key)
	var on_gate := func(_kite: Node3D, _index: int) -> void: how["steps"].append(snappedf(how["seconds"], 0.1))
	var on_fall := func(kite: Node3D, _reason: String) -> void: how["falls"] += int(kite == Game.world.player)
	Events.flight_ended.connect(on_end)
	Events.line_spoken.connect(on_line)
	Events.gate_passed.connect(on_gate)
	Events.kite_fell.connect(on_fall)
	start(flight)
	var flown: Node3D = null
	while how["seconds"] < most and Game.phase != Game.HARBOUR:
		if Game.world.player != flown:
			# At the start and again after every fall.
			flown = Game.world.player
			flown.set(&"pilot", pilot.call(LaneMap.new(Game.world.flight), how["steps"].size()))
			how["facts"] = Game.world.runner.get(&"facts")
		await t.ticks(1)
		how["seconds"] += 1.0 / 60.0
	for pilot_there: Variant in how["facts"].pilots.values():
		how["waited"] = pilot_there.get(&"waited") if pilot_there is Racer else 0.0
	for pair: Array in [[Events.flight_ended, on_end], [Events.line_spoken, on_line], [Events.gate_passed, on_gate], [Events.kite_fell, on_fall]]:
		(pair[0] as Signal).disconnect(pair[1])
	if Game.phase != Game.HARBOUR:
		Game.to_harbour()
	return how


## Starts a flight in the sky the player gets: sky/sky.tscn, or the plain one where that is missing.
static func start(flight: String) -> void:
	Game.load_progress("")
	Game.start_flight(flight, 1)
	# Drifting seeds have nothing to do here, and cost time.
	Game.world.sky.set_process(false)


## The best line, flown well: never loafs.
static func good(path: Array) -> Callable:
	return func(map: LaneMap, _step: int) -> Object: return Racer.new({"path": path, "patience": 0.0}, map)


## Careful: brakes to 26 m/s whenever it goes faster.
static func slow(path: Array) -> Callable:
	return func(map: LaneMap, _step: int) -> Object: return Slow.new({"path": path, "patience": 0.0}, map)


## Late, rough hands on a stick, wrong by up to a third, sometimes frozen. Goes through PlayerPilot.
static func clumsy(path: Array, seed_value: int) -> Callable:
	return func(map: LaneMap, _step: int) -> Object: return Clumsy.new({"path": path, "patience": 0.0}, map, seed_value)


## Fights a rival as npc's simulated people do: "expert", "beginner" or "clumsy", with their eyes, hands and
## mistakes. `climbs`: he seeks warm air whenever the rival gains height or waits.
static func fighter(who: String, climbs: bool, seed_value: int) -> Callable:
	return func(map: LaneMap, _step: int) -> Object: return Fighter.new(map, who, climbs, seed_value)


class Fighter:
	extends RefCounted
	const Duel := preload("res://tests/pilots_duel.gd")
	var _map: LaneMap
	var _climbs := false
	var _person := Duel.Person.new()
	var _home := Vector3.INF

	func _init(map: LaneMap, who: String, climbs: bool, seed_value: int) -> void:
		_map = map
		_climbs = climbs
		_person.skill = Duel.PEOPLE[who]
		_person.plan = Duel.WAIT
		# Another fight after every fall, but the same ones every time the check runs.
		_person.chance.seed = hash("person %d %d" % [seed_value, Game.world.runner.get(&"facts").seconds * 10.0])

	func think(kite: Node3D, delta: float) -> KiteInput:
		if not _home.is_finite():
			_home = kite.position + Vector3(0.0, 0.0, -300.0)
		var rival: Rival = null
		for other: Node3D in Game.world.kites():
			if other.get(&"pilot") is Rival:
				rival = other.get(&"pilot")
		if rival == null or rival._kite == null:
			return KiteInput.new()
		_person.rival = rival
		var asked := _person.think(kite, delta)
		var calm := rival.state in [Rival.FLY_BY, Rival.GAIN, Rival.WAIT, Rival.GET_BEHIND]
		if _climbs and rival.state in [Rival.GAIN, Rival.WAIT]:
			asked = Steering.ask(kite, Steering.circle(kite, _column(kite.position), 45.0))
		elif calm and Vector2(kite.position.x - _home.x, kite.position.z - _home.z).length() > 450.0:
			asked = Steering.ask(kite, Steering.toward(kite, Vector3(_home.x, maxf(kite.position.y, 220.0), _home.z)))
		# People see rock.
		var ahead := Steering.heading(kite) * float(kite.get(&"speed")) * 2.0
		var ray := PhysicsRayQueryParameters3D.create(kite.position, kite.position + ahead, 1)
		if not kite.get_world_3d().direct_space_state.intersect_ray(ray).is_empty() or kite.position.y < 60.0:
			asked.steer = Vector2(0.5, 0.8)
		return asked

	func _column(from: Vector3) -> Vector3:
		var best := Vector3.INF
		for air: Dictionary in _map.air():
			var middle := Vector3(air["at"][0], from.y, air["at"][1]) if air["kind"] == "warm" else Vector3.INF
			if middle.is_finite() and (not best.is_finite() or middle.distance_to(from) < best.distance_to(from)):
				best = middle
		return best


## Never touches the stick.
class Idle:
	extends RefCounted
	func think(_kite: Node3D, _delta: float) -> KiteInput:
		return KiteInput.new()


class Slow:
	extends Racer
	func plan(kite: Node3D, delta: float) -> Vector3:
		var wish := super(kite, delta)
		wish.y = clampf(wish.y, -12.0, 8.0)
		if float(kite.get(&"speed")) > 26.0:
			wish.z = maxf(wish.z, 0.4)
		return wish


class Clumsy:
	extends Racer
	const LATE := 18
	const EVERY := 15
	var _hands := PlayerPilot.new()
	var _chance := RandomNumberGenerator.new()
	var _seen: Array[Vector3] = []
	var _wish := Vector3.ZERO
	var _tick := 0
	var _frozen := 0

	func _init(data: Dictionary, map: LaneMap, seed_value: int) -> void:
		super(data, map)
		skill = 0.55
		_chance.seed = seed_value

	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE and is_instance_valid(_hands):
			_hands.free()

	func think(kite: Node3D, delta: float) -> KiteInput:
		var now := plan(kite, delta)
		var nose := rad_to_deg(asin(clampf(Steering.heading(kite).y, -1.0, 1.0)))
		_seen.append(Vector3(now.x, now.y - nose, now.z))
		var seen: Vector3 = _seen.pop_front() if _seen.size() > LATE else Vector3.ZERO
		_tick += 1
		_frozen = maxi(_frozen - 1, 0)
		if _tick % EVERY == 0 and _frozen == 0:
			_wish = seen
			_wish.x = clampf(clampf(_wish.x, -1.0, 1.0) * _chance.randf_range(0.65, 1.35) + _chance.randf_range(-0.12, 0.12), -1.0, 1.0)
			_wish.y += _chance.randf_range(-5.0, 5.0)
			_wish.z = 1.0 if _wish.z > 0.5 else 0.0
			if _chance.randf() < 0.04:
				_frozen = 45
		var asked := KiteInput.new()
		asked.spread = _wish.z
		asked.steer = _hands.steer(Vector2(_wish.x, clampf(_wish.y / 22.0, -1.0, 1.0)), Vector2.ZERO, kite.get(&"model"), delta)
		return asked

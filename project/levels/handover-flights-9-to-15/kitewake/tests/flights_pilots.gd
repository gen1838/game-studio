extends RefCounted
## Scripted players for the checks of whole flights. They fly a path like a racer does, through KiteInput,
## and get no help. `fly` plays a flight to its end and says how it went.

const NEVER := 20.0 * 60.0

## Fighters made in this flight. After a fall the flight's own clock starts at the checkpoint again, so it cannot tell one try from the next.
static var tries := 0


## Plays a flight. Gives {"ended", "seconds" in the air, "falls", "facts", "spoken" keys, "why"}.
## `stop_at`: so many steps are enough. `watch` is called once a tick.
## `from_step`: begins at that step's checkpoint.
static func fly(t: Check, flight: String, pilot: Callable, most := 600.0, stop_at := 1000, watch := Callable(), from_step := "") -> Dictionary:
	var how := {"ended": false, "seconds": 0.0, "falls": 0, "spoken": [], "steps": [], "facts": null, "waited": 0.0, "where": []}
	var on_end := func(_flight: String, won: bool) -> void: how["ended"] = won
	var on_line := func(_who: String, key: String) -> void: how["spoken"].append(key)
	var on_gate := func(_kite: Node3D, _index: int) -> void: how["steps"].append(snappedf(how["seconds"], 0.1))
	var on_fall := func(kite: Node3D, reason: String) -> void:
		if kite == Game.world.player:
			how["falls"] += 1
			how["where"].append([reason, Vector3i(kite.position), snappedf(how["seconds"], 0.1)])
	var on_hull := func(kite: Node3D, _hull: float) -> void:
		if kite == Game.world.player and how["where"].size() < 12:
			how["where"].append(["hull", Vector3i(kite.position), snappedf(how["seconds"], 0.1)])
	Events.flight_ended.connect(on_end)
	Events.line_spoken.connect(on_line)
	Events.gate_passed.connect(on_gate)
	Events.kite_fell.connect(on_fall)
	Events.hull_changed.connect(on_hull)
	tries = 0
	start(flight)
	if not from_step.is_empty():
		Game.world.runner.call(&"skip_to", from_step)
	var flown: Node3D = null
	while how["seconds"] < most and how["steps"].size() < stop_at and Game.phase != Game.HARBOUR:
		if Game.world.player != flown:
			# At the start and again after every fall.
			flown = Game.world.player
			flown.set(&"pilot", pilot.call(LaneMap.new(Game.world.flight), how["steps"].size()))
			how["facts"] = Game.world.runner.get(&"facts")
		await t.ticks(1)
		how["seconds"] += 1.0 / 60.0
		if watch.is_valid():
			watch.call()
	for pilot_there: Variant in how["facts"].pilots.values():
		how["waited"] = pilot_there.get(&"waited") if pilot_there is Racer else 0.0
	for pair: Array in [[Events.flight_ended, on_end], [Events.line_spoken, on_line], [Events.gate_passed, on_gate], [Events.kite_fell, on_fall], [Events.hull_changed, on_hull]]:
		(pair[0] as Signal).disconnect(pair[1])
	if Game.phase != Game.HARBOUR:
		Game.to_harbour()
	return how


## Prints how a flight went. The tool shows only failures: with KITEWAKE_FLOWN=<file> every line is also added there.
static func tell(text: String) -> void:
	print(text)
	var path := OS.get_environment("KITEWAKE_FLOWN")
	if path.is_empty():
		return
	var file := FileAccess.open(path, FileAccess.READ_WRITE if FileAccess.file_exists(path) else FileAccess.WRITE)
	if file != null:
		file.seek_end()
		file.store_line(text)


## Letters delivered in earlier flights, for a flight that asks.
static var sent: Array = []


## Starts a flight in the sky the player gets: sky/sky.tscn, or the plain one where that is missing.
static func start(flight: String) -> void:
	Game.load_progress("")
	if not sent.is_empty():
		Game.progress["flags"]["post_sent"] = sent.duplicate()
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


## A path for every step by its name, also after a fall. A step without one is a fight, for a `fighter`.
static func by_step(paths: Dictionary, fighting: Callable) -> Callable:
	return func(map: LaneMap, step: int) -> Object: return ByStep.new(paths, map, fighting.call(map, step) if fighting.is_valid() else null)


class ByStep:
	extends Racer
	var _paths: Dictionary
	var _fighter: Object
	var _step := ""

	func _init(paths: Dictionary, map: LaneMap, fighting: Object) -> void:
		super({"patience": 0.0}, map)
		_paths = paths
		_fighter = fighting

	func think(kite: Node3D, delta: float) -> KiteInput:
		var now: String = Game.world.runner.get(&"facts").step
		if now != _step and (_paths.has(now) or _fighter != null):
			_step = now
			path = _paths.get(now, [])
			index = 0
		if path.is_empty() and _fighter != null:
			return _fighter.call(&"think", kite, delta)
		return super(kite, delta)


## Fights a rival as npc's simulated people do: "expert", "beginner" or "clumsy", with their eyes, hands and
## mistakes. `climbs`: he seeks warm air whenever the rival gains height or waits.
static func fighter(who: String, climbs: bool, seed_value: int) -> Callable:
	return func(map: LaneMap, _step: int) -> Object:
		tries += 1
		return Fighter.new(map, who, climbs, seed_value * 1000 + tries)


class Fighter:
	extends RefCounted
	const Duel := preload("res://tests/pilots_duel.gd")
	var _map: LaneMap
	var _climbs := false
	var _person := Duel.Person.new()
	var _home := Vector3.INF
	var _who := ""
	var _seed := 0
	## With several rivals: a pair of eyes for each.
	var _persons := {}

	func _init(map: LaneMap, who: String, climbs: bool, seed_value: int) -> void:
		_map = map
		_climbs = climbs
		_who = who
		_seed = seed_value
		_person.skill = Duel.PEOPLE[who]
		_person.plan = Duel.WAIT
		# Height is worth something only to somebody who turns it into speed.
		_person.dives = climbs
		# Another fight after every fall, but the same ones every time the check runs.
		_person.chance.seed = hash("person %d" % seed_value)

	func think(kite: Node3D, delta: float) -> KiteInput:
		var rival: Rival = null
		for other: Node3D in Game.world.kites():
			if other.get(&"pilot") is Rival:
				rival = other.get(&"pilot")
		if rival == null or rival._kite == null:
			return KiteInput.new()
		if not _home.is_finite():
			_home = rival.place if rival.place.is_finite() else kite.position + Steering.heading(kite) * 300.0
		_person.rival = rival
		var asked := _person.think(kite, delta)
		# Several of them: he answers the one who attacks him.
		for other: Node3D in Game.world.kites():
			var he: Rival = other.get(&"pilot") as Rival
			if he == null or he == rival or he._kite == null:
				continue
			if not _persons.has(other.name):
				var person := Duel.Person.new()
				person.skill = Duel.PEOPLE[_who]
				person.plan = Duel.WAIT
				person.dives = _climbs
				person.chance.seed = hash("person %d %s" % [_seed, other.name])
				_persons[other.name] = person
			_persons[other.name].rival = he
			var answer: KiteInput = _persons[other.name].think(kite, delta)
			if he.state in [Rival.WARN, Rival.VOLLEY] and (he.target == null or he.target == kite):
				asked = answer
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


## Finds a harbour in cloud as a person would: rings, waits slowly for the answer, flies to where it seemed to
## come from, sees rock at 60 m and the deck only outside the cloud. Knows the way in to the deck, no more.
static func by_ear(deck: String, seed_value: int) -> Callable:
	return func(map: LaneMap, _step: int) -> Object: return ByEar.new(map, deck, seed_value)


class ByEar:
	extends RefCounted
	var _deck: Dictionary
	var _chance := RandomNumberGenerator.new()
	var _seems := Vector3.INF
	var _heard := -INF
	var _wait := 0.0
	var _turn := 0.0
	var _side := 1.0
	## 0 looking for the bell, 1 past the deck, 2 back and down.
	var _way := 0

	func _init(map: LaneMap, deck: String, seed_value: int) -> void:
		_deck = map.decks()[deck]
		_chance.seed = seed_value

	func think(kite: Node3D, delta: float) -> KiteInput:
		if "landed" in kite.call(&"flags"):
			return KiteInput.new()
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var bells := facts.bells
		if bells.heard_at != _heard:
			_heard = bells.heard_at
			var at: Vector3 = bells.place("ladle")
			_seems = at + Vector3(_chance.randfn(), 0.0, _chance.randfn()) * kite.position.distance_to(at) * 0.12
		_wait -= delta
		var in_cloud := Air.sample(kite.position).cloud > 0.5
		var wish := Vector3.ZERO
		if _way == 0 and facts.step == "land":
			_way = 1
		if _way > 0:
			wish = _down(kite)
		elif _seems.is_finite():
			var over := _seems + Vector3.UP * 25.0
			wish = Steering.toward(kite, over)
			if _flat(kite, over) < 70.0:
				wish = Steering.circle(kite, over, 45.0)
				wish.y = clampf((over.y - kite.position.y) * 0.6, -14.0, 4.0)
		if in_cloud and float(kite.get(&"speed")) > 23.0:
			wish.z = maxf(wish.z, 0.7)
			wish.y = clampf(wish.y, -16.0, 6.0)
		_turn = maxf(_turn - delta, 0.0)
		var ahead := Steering.heading(kite)
		if _turn <= 0.0 and _way != 2 and _rock(kite, ahead):
			_turn = 1.2
			_side = -1.0 if _rock(kite, ahead.rotated(Vector3.UP, -0.9)) else 1.0
		if _turn > 0.0:
			wish = Vector3(_side, 12.0, 0.0)
		var asked := Steering.ask(kite, wish)
		if in_cloud and _wait <= 0.0 and not bells.waiting() and _way == 0:
			_wait = 3.0
			asked.bell = true
		return asked

	## He has seen the deck: past it, round, and back.
	func _down(kite: Node3D) -> Vector3:
		var past: Vector3 = _deck["at"] - _deck["way"] * 135.0 + Vector3.UP * 45.0
		if _way == 1 and _flat(kite, past) < 35.0:
			_way = 2
		elif _way == 2 and (_deck["at"] - kite.position).dot(_deck["way"]) < -25.0:
			_way = 1
		return Steering.toward(kite, past) if _way == 1 else Steering.land(kite, _deck)

	func _flat(kite: Node3D, at: Vector3) -> float:
		return Vector2(kite.position.x - at.x, kite.position.z - at.z).length()

	func _rock(kite: Node3D, way: Vector3) -> bool:
		var ray := PhysicsRayQueryParameters3D.create(kite.position, kite.position + way * 60.0, 1)
		return not kite.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


## Never touches the stick.
class Idle:
	extends RefCounted
	func think(_kite: Node3D, _delta: float) -> KiteInput:
		return KiteInput.new()


class Slow:
	extends Racer
	func plan(kite: Node3D, delta: float) -> Vector3:
		var wish := super(kite, delta)
		if not Game.world.runner.get(&"lesson").is_empty():
			return wish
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

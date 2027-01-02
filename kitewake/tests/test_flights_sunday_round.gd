extends RefCounted
## Going round again at Sunday's deck, in every flight that shows it finished: 86 m behind the deck's middle stands the cliff, with a cleft in it straight ahead, and the bay is open to the right.
## Whoever leaves the deck straight on, and turns when its far end is under him at the latest, must get away from the rock.
## To the right and straight on that must go without touching rock, from all three places where the turn begins.
## To the LEFT it need not. The town stands there, 17 m from the middle line, a turn needs about 55 m, and the town is not moved: one
## side is open, not both. Left is still flown, 36 times a flight, and its figures are printed.
## In a flight with a step that lands on this deck, missing it and coming again is part of the flight. There whoever touches rock on
## the left must not fall, and must be down on the deck within LANDS_IN. The steps say whether a flight is one: see _lands_here.
## In the others nobody has to come down here, so that is NOT required of them, and it does not hold there. Counted on 2 January:
##   flight 12, lands here:  17 clean, 19 touched rock: all 19 landed
##   flight 13, does not:    22 clean, 14 touched rock: 13 landed, 1 fell
##   flight 14, does not:    20 clean, 16 touched rock: 1 landed, 4 fell, 11 did neither within 90 s
## Nobody is stuck for it in 13 or 14: a fall goes back to the last checkpoint, or to the start before the first one. (The lead, 2 January.)
## (The lead, 30 December: if somebody crashes, the cliff moves back. The exemption in test_sky_world.gd is not widened.)

const Pilots := preload("res://tests/flights_pilots.gd")
const Flight12 := preload("res://tests/test_flights_fergus.gd")
const DECK := "sunday.harbour"
## Seconds in which whoever touched rock must be down on the deck, in a flight that lands here.
const LANDS_IN := 90.0


func test_both_of_us(t: Check) -> void:
	await _round(t, "both_of_us")


func test_nobody_saw(t: Check) -> void:
	await _round(t, "nobody_saw")


func test_lamp_at_sunday(t: Check) -> void:
	await _round(t, "lamp_at_sunday")


## Whatever else lands here one day is flown as well, without a line in this file.
func test_others_that_land_here(t: Check) -> void:
	var here: Array[String] = []
	for file in DirAccess.get_files_at("res://flights"):
		if file.ends_with(".json"):
			var flight: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://flights/" + file))
			if flight is Dictionary and _lands_here(flight):
				here.append(file.get_basename())
	t.ok("both_of_us" in here, "flight 12 lands here")
	for flight in here:
		if flight not in ["both_of_us", "nobody_saw", "lamp_at_sunday"]:
			await _round(t, flight)


## Every piece that wants somebody down on a deck names it under "on".
func _lands_here(flight: Dictionary) -> bool:
	return flight.get("steps", []).any(func(step: Dictionary) -> bool: return step.get("on", "") == DECK)


## Metres past the middle at which he begins to turn: 0, 15, and 30, the far end.
func _round(t: Check, flight: String) -> void:
	Pilots.start(flight)
	await t.ticks(3)
	var weight: StringName = Game.world.player.get(&"weight")
	var deck: Dictionary = Game.world.runner.get(&"facts").decks[DECK] if DECK in Game.world.runner.get(&"facts").decks else {}
	t.ok(not deck.is_empty(), "%s: there is the deck" % flight)
	var must_land := _lands_here(Game.world.runner.get(&"flight"))
	var me := _alone()
	var knocks: Array[Vector3i] = []
	var left := [0, 0, 0, 0]
	var count := func(kite: Node3D, _hull: float) -> void:
		if kite == Game.world.player:
			knocks.append(Vector3i(kite.position))
	var fallen := [false]
	var on_fall := func(kite: Node3D, _reason: String) -> void:
		fallen[0] = fallen[0] or kite == Game.world.player
	Events.kite_fell.connect(on_fall)
	Events.hull_changed.connect(count)
	for way: String in ["level left", "level right", "climbing left", "climbing right", "climbing straight on"]:
		for speed: float in [22.0, 27.0, 34.0]:
			for height: float in [6.0, 14.0]:
				for late: float in [0.0, 15.0, 30.0]:
					var from: Vector3 = deck["at"] - deck["way"] * 50.0 + Vector3.UP * height
					var turner := Turner.new(deck, late, way)
					me.set(&"pilot", turner)
					Game.world.put(me, {"position": [from.x, from.y, from.z], "yaw": 0, "pitch": 0, "speed": speed})
					me.set(&"weight", weight)
					knocks.clear()
					fallen[0] = false
					await t.ticks(360)
					var said := "%s, %d m/s, %d m above the deck, turns %d m past its middle, %s: farthest %.0f m past the middle, knocks %d, first at %s" % [
							flight, speed, height, late, way, turner.farthest, knocks.size(), knocks.front() if not knocks.is_empty() else "-"]
					Pilots.tell("ROUND " + said)
					if not way.ends_with("left"):
						t.equal(knocks.size(), 0, said)
						continue
					left[0] += 1
					if knocks.is_empty():
						left[1] += 1
						continue
					var took: float = LANDS_IN if fallen[0] else await _lands(t, me, fallen)
					var fell: bool = fallen[0]
					left[2] += int(fell)
					left[3] += int(took < LANDS_IN)
					Pilots.tell("LEFT %s: fell %s, lands after %.0f s, knocks %d" % [said, fell, took, knocks.size()])
					if must_land:
						t.ok(not fell, "he touches rock but does not fall: " + said)
						t.ok(took < LANDS_IN, "and lands afterwards: " + said)
					if fell:
						Pilots.start(flight)
						await t.ticks(3)
						me = _alone()
	Pilots.tell("LEFT TOTAL %s: %d flown, %d clean, %d fell, %d touched rock and landed, %d not landed within %d s; %s" % ([flight] + left
			+ [left[0] - left[1] - left[2] - left[3], int(LANDS_IN), "required" if must_land else "not required: no step lands here"]))
	Events.hull_changed.disconnect(count)
	Events.kite_fell.disconnect(on_fall)
	Game.to_harbour()


## The player with nobody else in the air, and no step that changes anything.
func _alone() -> Node3D:
	Game.world.runner.set_physics_process(false)
	for other: Node3D in Game.world.kites():
		if other != Game.world.player:
			(other as Kite).lose_hull(1000.0, "bolt")
	return Game.world.player


## Round and in once more by eye, as a beginner does. Seconds until he stands on the deck, LANDS_IN if he never does.
func _lands(t: Check, me: Node3D, fallen: Array) -> float:
	me.set(&"pilot", Lander.new())
	for tick in int(LANDS_IN * 60.0):
		if fallen[0]:
			return LANDS_IN
		if "landed" in me.call(&"flags"):
			return tick / 60.0
		await t.ticks(1)
	return LANDS_IN


class Lander:
	extends Flight12.Home

	func _init() -> void:
		super("beginner", 1, false)
		_round = true

	func think(kite: Node3D, delta: float) -> KiteInput:
		return _come_in(kite, Game.world.runner.get(&"facts"), delta)


## Level over the deck, then the stick hard over until he flies back, and on.
class Turner:
	extends RefCounted
	var farthest := -INF
	var _deck := {}
	var _late := 0.0
	var _way := ""
	var _away := false

	func _init(deck: Dictionary, late: float, way: String) -> void:
		_deck = deck
		_late = late
		_way = way

	func think(kite: Node3D, _delta: float) -> KiteInput:
		var past: float = (kite.position - _deck["at"]).dot(_deck["way"])
		farthest = maxf(farthest, past)
		if past < _late and not _away:
			return Steering.ask(kite, Vector3(0.0, 0.0, 0.0))
		_away = true
		var back := Steering.heading(kite).dot(_deck["way"]) < -0.9
		var side := 0.0 if back or _way.ends_with("on") else -1.0 if _way.ends_with("left") else 1.0
		if _way.begins_with("level") or back:
			return Steering.ask(kite, Vector3(side, 3.0, 0.0))
		var asked := KiteInput.new()
		asked.steer = Vector2(side, 1.0)
		return asked

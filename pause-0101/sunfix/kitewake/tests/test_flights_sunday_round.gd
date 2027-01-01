extends RefCounted
## Going round again at Sunday's deck, in every flight that shows it finished: 86 m behind the deck's middle stands the cliff, with a cleft in it straight ahead, and the bay is open to the right.
## Whoever leaves the deck straight on, and turns when its far end is under him at the latest, must get away from the rock.
## (The lead, 30 December: if somebody crashes, the cliff moves back. The exemption in test_sky_world.gd is not widened.)

const Pilots := preload("res://tests/flights_pilots.gd")
const DECK := "sunday.harbour"


func test_both_of_us(t: Check) -> void:
	await _round(t, "both_of_us")


func test_nobody_saw(t: Check) -> void:
	await _round(t, "nobody_saw")


func test_lamp_at_sunday(t: Check) -> void:
	await _round(t, "lamp_at_sunday")


## Metres past the middle at which he begins to turn: 0, 15, and 30, the far end.
func _round(t: Check, flight: String) -> void:
	Pilots.start(flight)
	await t.ticks(3)
	var weight: StringName = Game.world.player.get(&"weight")
	var deck: Dictionary = Game.world.runner.get(&"facts").decks[DECK] if DECK in Game.world.runner.get(&"facts").decks else {}
	t.ok(not deck.is_empty(), "%s: there is the deck" % flight)
	Game.world.runner.set_physics_process(false)
	var me: Node3D = Game.world.player
	for other: Node3D in Game.world.kites():
		if other != me:
			(other as Kite).lose_hull(1000.0, "bolt")
	var knocks: Array[Vector3i] = []
	var count := func(kite: Node3D, _hull: float) -> void:
		if kite == me:
			knocks.append(Vector3i(kite.position))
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
					await t.ticks(360)
					var said := "%s, %d m/s, %d m above the deck, turns %d m past its middle, %s: farthest %.0f m past the middle, knocks %d, first at %s" % [
							flight, speed, height, late, way, turner.farthest, knocks.size(), knocks.front() if not knocks.is_empty() else "-"]
					Pilots.tell("ROUND " + said)
					t.equal(knocks.size(), 0, said)
	Events.hull_changed.disconnect(count)
	Game.to_harbour()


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

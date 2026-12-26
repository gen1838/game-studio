extends RefCounted
## Flight 1's race must stay a race: whoever is ahead, the player sees or hears the other nearly all the time.
## Five runs each. KITEWAKE_RACE=old gives {barnaby} the way he flew until 25 December, to compare.

const Pilots := preload("res://tests/flights_pilots.gd")
const Play := preload("res://tests/test_flights_play.gd")
const Steps := preload("res://tests/test_flights_first_steps.gd")
## Further away he is a speck and his voice is all there is.
const NEAR := 250.0
const OLD := [{"name": "dark_island", "fly": [12, 282, 1880]}, {"name": "arch", "fly": [0, 95, 1540], "within": 18}, {"name": "bowl", "fly": [40, 215, 1140], "within": 60},
		{"name": "warm_air", "circle": "shrug_air", "to": 222}, {"name": "pass", "fly": [40, 234, 950], "within": 50}, {"name": "wide", "fly": [270, 232, 610], "within": 60},
		{"name": "round", "fly": [200, 228, 420], "within": 50}, {"name": "deck", "land": "doorstep.harbour", "side": 8}]


func test_good_players(t: Check) -> void:
	await _races(t, "good, through the arch", func(i: int) -> Callable: return Pilots.good(_about(Play.LETTER_GOOD.slice(3), i)))


func test_good_players_who_stay_high(t: Check) -> void:
	await _races(t, "good, stays high", func(i: int) -> Callable: return Pilots.good(_about(Play.LETTER_HIGH.slice(3), i)))


func test_slow_newcomers(t: Check) -> void:
	await _races(t, "newcomer", func(i: int) -> Callable: return Pilots.clumsy(_about(Play.LETTER_LOW.slice(3) if i % 2 == 0 else Play.LETTER_WARM.slice(3), i), i))


func test_only_up(t: Check) -> void:
	await _races(t, "only holds up", func(i: int) -> Callable: return func(_map: LaneMap, _step: int) -> Object: return UpAndOn.new([&"stick", &"keys", &"mouse"][i % 3]))


## The same way, each time a little beside it.
func _about(path: Array, seed_value: int) -> Array:
	var chance := RandomNumberGenerator.new()
	chance.seed = seed_value
	var out := path.duplicate(true)
	for one: Dictionary in out:
		if one.has("fly") and one["fly"] != [0, 95, 1540]:
			one["fly"] = [one["fly"][0] + chance.randf_range(-20, 20), one["fly"][1] + chance.randf_range(-12, 12), one["fly"][2] + chance.randf_range(-30, 30)]
	return out


func _races(t: Check, called: String, hands: Callable) -> void:
	var won := 0
	for i in range(1, 6):
		var all: Array[float] = []
		var seen := {"set": false, "ahead": -INF, "behind": INF, "winner": "nobody", "at": {}}
		var watch := func() -> void:
			if Game.world == null or Game.world.runner == null or Game.phase != Game.FLYING:
				return
			var facts: FlightFacts = Game.world.runner.get(&"facts")
			if not facts.is_here("barnaby"):
				return
			if not seen["set"] and OS.get_environment("KITEWAKE_RACE") == "old":
				facts.pilots["barnaby"].path = OLD.duplicate(true)
			seen["set"] = true
			for id: String in facts.landed:
				if not seen["at"].has(id):
					seen["at"][id] = snappedf(facts.seconds, 0.1)
			if facts.landed.is_empty():
				var his: Node3D = facts.kites["barnaby"]
				all.append(his.position.distance_to(facts.player.position))
				var lead: float = facts.pilots["barnaby"].lead
				seen["ahead"] = maxf(seen["ahead"], lead)
				seen["behind"] = minf(seen["behind"], lead)
			elif seen["winner"] == "nobody":
				seen["winner"] = facts.landed[0]
		await Pilots.fly(t, "the_letter", hands.call(i), 170.0, 1000, watch, "dive")
		var sorted := all.duplicate()
		sorted.sort()
		var far := all.filter(func(away: float) -> bool: return away > NEAR).size() / float(maxi(all.size(), 1))
		won += int(seen["winner"] == "player")
		print("NOTE race, %s %d: apart %.0f m at most, %.0f in the middle, further than %.0f m for %.0f%% of the time; his lead %.0f to %.0f m; first %s, landed %s" % [
				called, i, sorted[-1], sorted[sorted.size() / 2], NEAR, far * 100.0, seen["behind"], seen["ahead"], seen["winner"], seen["at"]])
		t.ok(sorted[sorted.size() / 2] <= NEAR, "%s %d: he is usually near" % [called, i])
	print("NOTE race, %s: player first in %d of 5" % [called, won])


## Holds "up" all the way and turns towards the deck.
class UpAndOn:
	extends Steps.HoldsUp

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var to := facts.map.place("doorstep.harbour") - kite.position
		var ahead := Steering.heading(kite)
		return hold(kite, Vector2(clampf(Vector2(ahead.x, ahead.z).angle_to(Vector2(to.x, to.z)) / 0.5, -1.0, 1.0), 1.0), delta)

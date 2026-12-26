extends RefCounted
## "Round the cloud, always": Barnaby never enters cloud, also as a racer in flight 1, wherever the player is.
## His way there is levels' (flights/the_letter.json, flights/racer.gd). This check is npc's, because the habit is.

const Pilots := preload("res://tests/flights_pilots.gd")
const Play := preload("res://tests/test_flights_play.gd")
## Flight 1 begins with three lessons, and he waits. These races begin after them, at step "dive".
const LESSONS := 3


## In Barnaby's mirror all the way.
class Follows:
	extends RefCounted
	const BACK := 30.0

	func think(kite: Node3D, _delta: float) -> KiteInput:
		var his: Node3D = Game.world.runner.get(&"facts").kites["barnaby"]
		var wish := Steering.toward(kite, his.position + his.basis.z * BACK)
		wish.z = 0.7 if kite.position.distance_to(his.position) < BACK * 1.3 and kite.get(&"speed") > 20.0 else 0.0
		return Steering.ask(kite, wish)


func test_followed_closely(t: Check) -> void:
	await _race(t, "follows close", func(_map: LaneMap, _step: int) -> Object: return Follows.new(), 160.0)


func test_far_behind(t: Check) -> void:
	await _race(t, "far behind", Pilots.slow(Play.LETTER_WARM.slice(LESSONS)), 220.0)


func test_overtaken(t: Check) -> void:
	await _race(t, "overtakes", Pilots.good(Play.LETTER_GOOD.slice(LESSONS)), 200.0)


func _race(t: Check, called: String, pilot: Callable, most: float) -> void:
	var seen := {"cloud": 0.0, "where": Vector3.INF, "nearest": INF, "ahead": -INF, "behind": INF, "past": false, "landed": 0.0}
	var watch := func() -> void:
		if Game.world == null or Game.world.runner == null:
			return
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var his: Node3D = facts.kites.get("barnaby")
		if his == null:
			return
		var cloud: Dictionary = {}
		for air: Dictionary in facts.map.air():
			if air["kind"] == "cloud":
				cloud = air
		var off := (his.position - LaneMap.point(cloud["at"])) / (LaneMap.point(cloud["size"]) * 0.5)
		seen["nearest"] = minf(seen["nearest"], off.length())
		if off.z < -1.0:
			seen["past"] = true
		if Air.sample(his.position).cloud > 0.0:
			seen["cloud"] += 1.0 / 60.0
			if not (seen["where"] as Vector3).is_finite():
				seen["where"] = his.position
		if seen["landed"] == 0.0 and "barnaby" in facts.landed:
			seen["landed"] = facts.seconds
		seen["ahead"] = maxf(seen["ahead"], facts.pilots["barnaby"].lead)
		seen["behind"] = minf(seen["behind"], facts.pilots["barnaby"].lead)
	var how := await Pilots.fly(t, "the_letter", pilot, most, 1000, watch, "dive")
	print("FLOWN Barnaby, player %s: %.2f s in cloud from %s, nearest %.2f of its size, %.0f m ahead at most, %.0f at least, landed %s, he at %.1f s" % [
			called, seen["cloud"], seen["where"], seen["nearest"], seen["ahead"], seen["behind"], how["facts"].landed, seen["landed"]])
	t.ok(seen["past"], "%s: Barnaby came past the cloud" % called)
	t.equal(seen["cloud"], 0.0, "%s: seconds Barnaby was in the cloud" % called)
	t.ok(seen["nearest"] > 1.1, "%s: and he keeps clear of its edge: %.2f" % [called, seen["nearest"]])

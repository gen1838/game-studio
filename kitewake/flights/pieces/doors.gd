extends FlightPiece
## Land at several small decks, in any order, without a clock.
## {"piece": "doors", "doors": ["nell", "bea"], "island": "doorstep", "last": "pasco", "talk": {"nell": 14}}
## `last`: this one counts only when all others are done. `talk`: seconds to stand there before the flight goes on
## or the door counts as heard out, else TALK. Whoever flies off earlier has been there too.
## "sent": true offers only doors whose letter went out (flags.post_sent) and those under "always".
## "answered": true writes the doors into flags.post_answered when the flight is won.
## Lines ask {"door": "nell"}: he stands there now, or {"visited": "nell"}: he has been there,
## or {"door_left": "nell"}: that one is still to come.
## "ways": {"sten": {"after": "hob", "by": [[x, y, z], ...]}}: whoever comes from Hob is led to Sten round the rock, point by
## point. The arrow drops a point once he is there or past it, and all of them once he is lined up with the deck.
## A fall costs nobody a door: each one is a checkpoint, in the air behind its deck.

const TALK := 6.0
## Metres below a door from which on the arrow leads to warm air, and metres above it at which it leads to the door again.
const TOO_LOW := 25.0
const ABOVE := 30.0
## Metres from a point of a way at which it counts as reached.
const REACHED := 80.0

var _doors: Array[String] = []
var _at := ""
var _stood := 0.0
var _climbs := false
var _passed := 0


func begin() -> void:
	var sent: Array = Game.progress.get("flags", {}).get("post_sent", [])
	for id: String in step["doors"]:
		if not step.get("sent", false) or id in sent or id in step.get("always", []):
			_doors.append(id)


func tick(delta: float) -> StringName:
	facts.door = _standing()
	if facts.door != "":
		if _at != facts.door:
			_at = facts.door
			_stood = 0.0
		_stood += delta
		if _at not in facts.visited:
			_visit(_at)
	elif _at != "":
		_at = ""
	facts.doors_left = _open()
	var heard: bool = _at == "" or _stood >= float(step.get("talk", {}).get(_at, TALK))
	return DONE if _open().is_empty() and heard else &""


## The open door he flies towards, else the nearest: with several to choose from, none is the wrong way.
func target() -> Vector3:
	var best := player().position
	var least := INF
	var chosen := ""
	for id: String in _open():
		var to: Vector3 = _deck(id)["at"] - player().position
		var off := rad_to_deg(Vector2(to.x, to.z).angle_to(Vector2(Steering.heading(player()).x, Steering.heading(player()).z)))
		var cost := absf(off) if absf(off) < 75.0 else 100.0 + to.length()
		if cost < least:
			least = cost
			chosen = id
			best = _deck(id)["at"]
	# Too low for that door: first to the nearest warm air, until he is well above it.
	_climbs = best.y - player().position.y > (-ABOVE if _climbs else TOO_LOW)
	if _climbs:
		var nearest := INF
		var door := best
		for air: Dictionary in Game.world.flight.get("air", []):
			if air["kind"] == "warm":
				var at := Vector3(air["at"][0], player().position.y, air["at"][1])
				if at.distance_to(player().position) < nearest and float(air.get("top", 0.0)) > door.y:
					nearest = at.distance_to(player().position)
					best = at
		return best
	return _by_way(chosen, best)


## The next point on the way to a door, or the door itself.
func _by_way(id: String, door: Vector3) -> Vector3:
	var way: Dictionary = step.get("ways", {}).get(id, {})
	if way.is_empty() or facts.visited.is_empty() or facts.visited.back() != way["after"]:
		return door
	var points: Array = way["by"]
	if Steering.lined_up(player(), _deck(id)):
		_passed = points.size()
	while _passed < points.size():
		var at := _point(points[_passed])
		var before: Vector3 = _deck(way["after"])["at"] if _passed == 0 else _point(points[_passed - 1])
		var off := (player().position - at) * Vector3(1, 0, 1)
		if off.length() > REACHED and off.dot(at - before) < 0.0:
			return at
		_passed += 1
	return door


func _point(at: Array) -> Vector3:
	return Vector3(at[0], at[1], at[2])


## The runner asks this. The arrow still helps, but nobody says "wrong way": any order is right, and the way down to a small
## deck begins with a way out.
func is_high() -> bool:
	return true


func leads() -> bool:
	return not _open().is_empty()


func _open() -> Array[String]:
	var left: Array[String] = _doors.filter(func(id: String) -> bool: return id not in facts.visited)
	if left.size() > 1:
		left.erase(step.get("last", ""))
	return left


func _standing() -> String:
	if not "landed" in player().call(&"flags"):
		return ""
	for id: String in _doors:
		var deck := _deck(id)
		var from: Vector3 = player().position - deck["at"]
		if absf(from.y) < 6.0 and Vector2(from.x, from.z).length() < deck["length"] and (id in facts.visited or id in _open()):
			return id
	return ""


func _visit(id: String) -> void:
	facts.visited.append(id)
	_passed = 0
	if step.get("answered", false):
		facts.posted["post_answered"] = facts.posted.get("post_answered", []) + [id]
	var deck := _deck(id)
	var at: Vector3 = deck["at"] + deck["way"] * 70.0 + Vector3.UP * 45.0
	checkpoint = {"position": [at.x, at.y, at.z], "yaw": rad_to_deg(atan2(deck["way"].x, -deck["way"].z)), "speed": 28}


func _deck(id: String) -> Dictionary:
	return facts.map.deck("%s.%s" % [step["island"], id])

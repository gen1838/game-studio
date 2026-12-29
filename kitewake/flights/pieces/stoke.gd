extends FlightPiece
## Fetch sacks and drop them low over a furnace that breathes. {"piece": "stoke", "place": "furnace", "air": "breath",
## "sacks": [{"id": "sack_a", "at": [x, y, z]}], "beats": [6, 4.8]}. Whoever flies close to a sack has it on the line, and low over the
## furnace everything on the line is delivered: one or several at once. Two weigh heavy (runner.gd).
## `beats`: seconds between two puffs of `air` before the first delivery of this step, after one sack, after two...
## "within" and "below": how near to the middle of the furnace (40 m) and under which height that is.
## A delivery is a checkpoint when "again" gives a place for it. Delivered sacks stand in `facts.visited`.

const REACH := 24.0
## Times as large while it hangs over the hill: from 150 m a sack in its true size is a dot.
const ADRIFT := 1.4
## Beyond this many radii of the air nobody has missed a puff.
const NEAR := 2.5
## Metres below a sack from which on the arrow leads to the puffs.
const TOO_LOW := 20.0

var _blew := false
var _was_in := false
var _rode := false


func begin() -> void:
	facts.ridden = 0
	facts.missed_puffs = 0
	# Anew each time: after a fall none hangs on the line.
	for sack: Dictionary in step["sacks"]:
		if sack["id"] not in facts.visited:
			facts.loads[sack["id"]] = {"at": LaneMap.point(sack["at"]), "hooked": false, "sinking": false, "model": "sack", "adrift": ADRIFT}
	_beat()


func tick(_delta: float) -> StringName:
	_count_puffs()
	for sack: Dictionary in _left():
		var load: Dictionary = facts.loads[sack["id"]]
		if not load["hooked"] and load["at"].distance_to(player().position) <= REACH:
			load["hooked"] = true
			Events.line_caught.emit(player(), "crate")
	if not _carried().is_empty() and _is_over_furnace():
		for sack: Dictionary in _carried():
			facts.visited.append(sack["id"])
			facts.loads.erase(sack["id"])
		_beat()
		if step.has("again") and not _left().is_empty():
			checkpoint = step["again"]
	return DONE if _left().is_empty() else &""


## With a sack on the line to the furnace, too low for the next sack to the puffs over it, else to the nearest sack.
func target() -> Vector3:
	var furnace := facts.map.place(step["place"])
	if not _carried().is_empty() or _left().is_empty():
		return furnace
	var best := Vector3.INF
	for sack: Dictionary in _left():
		var at: Vector3 = facts.loads[sack["id"]]["at"]
		if not best.is_finite() or at.distance_to(player().position) < best.distance_to(player().position):
			best = at
	return furnace if best.y - player().position.y > TOO_LOW else best


func leads() -> bool:
	return true


## The runner asks this. Going up in the puffs leads round and round, and with one sack on the line the second is as right as the
## furnace: nobody says "wrong way".
func is_high() -> bool:
	return true


func _left() -> Array:
	return step["sacks"].filter(func(sack: Dictionary) -> bool: return sack["id"] not in facts.visited)


func _carried() -> Array:
	return _left().filter(func(sack: Dictionary) -> bool: return facts.loads[sack["id"]]["hooked"])


func _is_over_furnace() -> bool:
	var from := player().position - facts.map.place(step["place"])
	return player().position.y <= float(step.get("below", 215.0)) and Vector2(from.x, from.z).length() <= float(step.get("within", 40.0))


## A step's own "beat" (runner.gd) holds for the whole step; here it changes within it, and comes back after a fall.
## One clock serves all maps.
func _beat() -> void:
	var beats: Array = step["beats"]
	var every := float(beats[mini(step["sacks"].size() - _left().size(), beats.size() - 1)])
	var clock := facts.map.puff(step["air"])
	if not is_equal_approx(clock.every, every):
		clock.beat(every, Game.seconds())


## A puff counts when it is over: ridden by whoever was in it, missed by whoever was near.
func _count_puffs() -> void:
	var air := facts.map.air_called(step["air"])
	var clock := facts.map.puff(step["air"])
	var is_in := facts.inside(step["air"])
	var blows := clock.blowing(Game.seconds())
	if blows:
		_rode = is_in if not _blew else _rode or is_in
	elif _blew:
		var from := Vector2(player().position.x - air["at"][0], player().position.z - air["at"][1])
		if _rode:
			facts.ridden += 1
			facts.missed_puffs = 0
		elif from.length() < LaneMap.warm_radius(air) * NEAR and player().position.y < float(air["top"]):
			facts.missed_puffs += 1
			facts.ridden = 0
	elif is_in and not _was_in and clock.until_next(Game.seconds()) > 1.0:
		facts.between_at = facts.seconds
	_blew = blows
	_was_in = is_in

extends FlightPiece
## Fetch a sack and drop it low over a furnace that breathes. {"piece": "stoke", "place": "furnace", "air": "breath",
## "sack": "sack_a", "at": [x, y, z]}. Whoever flies close to it has it on the line, and low over the furnace it is delivered.
## "within" and "below": how near to the middle of the furnace (40 m) and under which height that is (215 m).
## A step's own "beat" (runner.gd) makes the furnace breathe quicker.

const REACH := 24.0
## Times as large while it hangs over the hill: from 150 m a sack in its true size is a dot.
const ADRIFT := 1.4
## Beyond this many radii of the air nobody has missed a puff.
const NEAR := 2.5
## Metres below the sack from which on the arrow leads to the puffs.
const TOO_LOW := 20.0

var _blew := false
var _was_in := false
var _rode := false


func begin() -> void:
	facts.ridden = 0
	facts.missed_puffs = 0
	# Anew each time: after a fall it hangs over its hill again.
	facts.loads[step["sack"]] = {"at": LaneMap.point(step["at"]), "hooked": false, "sinking": false, "model": "sack", "adrift": ADRIFT}


func tick(_delta: float) -> StringName:
	_count_puffs()
	var load: Dictionary = facts.loads[step["sack"]]
	if not load["hooked"] and load["at"].distance_to(player().position) <= REACH:
		load["hooked"] = true
		Events.line_caught.emit(player(), "crate")
	if load["hooked"] and _is_over_furnace():
		facts.loads.erase(step["sack"])
		return DONE
	return &""


## With the sack on the line to the furnace, too low for it to the puffs over the furnace, else to the sack.
func target() -> Vector3:
	var furnace := facts.map.place(step["place"])
	var load: Dictionary = facts.loads.get(step["sack"], {})
	if load.is_empty() or load["hooked"]:
		return furnace
	return furnace if load["at"].y - player().position.y > TOO_LOW else load["at"]


func leads() -> bool:
	return true


## The runner asks this. Going up in the puffs leads round and round: nobody says "wrong way".
func is_high() -> bool:
	return true


func _is_over_furnace() -> bool:
	var from := player().position - facts.map.place(step["place"])
	return player().position.y <= float(step.get("below", 215.0)) and Vector2(from.x, from.z).length() <= float(step.get("within", 40.0))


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

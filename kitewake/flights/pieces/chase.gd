extends "res://flights/pieces/hook.gd"
## Stay close to a thief, and he lets a letter go; then brake and hook it.
## {"piece": "chase", "thief": "fergus", "letters": [{"id": "letter_1", "drift": [x, y, z], "aside": m}]}. Optional:
##   "close": metres within which he lets go (CLOSE)    "enough": so many of these letters will do, else all of them
##   "follows": seconds to stay close (FOLLOWS)       "ready": a condition; before it he keeps his letters
##   "sinks": metres under the place where he let go at which a letter is out of reach
## All letters of a step fall at once, `aside` to the right of his way. When none is left in the air and it was not enough,
## he sends them on, and lets go again as soon as somebody is close. So nobody loses, he only takes longer.
## Far behind, the player still sees him: he circles and waits (Racer.waits).

const CLOSE := 110.0
## Seconds the player has to be close.
const FOLLOWS := 1.5
## Seconds between a lost letter and the next.
const AGAIN := 4.0
const SINKS := 45.0
## Farther behind than this the display points at him.
const POINTS := 150.0

var _close_for := 0.0
var _in_air: Array[Dictionary] = []
var _floor := 0.0
var _caught := 0
var _wait := 0.0


func begin() -> void:
	step = step.duplicate()
	step["crates"] = []
	Events.line_thrown.connect(_on_line_thrown)
	for letter: Dictionary in step["letters"]:
		_caught += int(facts.loads.get(letter["id"], {}).get("hooked", false))


func tick(delta: float) -> StringName:
	var thief: Node3D = facts.kites[step["thief"]]
	var pilot: Object = facts.pilots[step["thief"]]
	var gap := thief.position.distance_to(player().position)
	var ahead := (thief.position - player().position).dot(Steering.heading(thief))
	pilot.set(&"lead", gap if ahead > 0.0 else -gap)
	if step["crates"].is_empty():
		_wait -= delta
		_close_for = _close_for + delta if gap < float(step.get("close", CLOSE)) and _wait <= 0.0 and facts.is_true(step.get("ready", {})) else 0.0
		if _close_for >= float(step.get("follows", FOLLOWS)):
			_let_go(thief)
		return &""
	var before := _hooked()
	super(delta)
	_caught += _hooked() - before
	for crate: Dictionary in step["crates"].duplicate():
		var load: Dictionary = facts.loads[crate["id"]]
		if load["hooked"]:
			step["crates"].erase(crate)
		elif load["at"].y < _floor:
			step["crates"].erase(crate)
			facts.loads.erase(crate["id"])
			facts.sent_on_at = facts.seconds
	if _caught >= int(step.get("enough", step["letters"].size())):
		for crate: Dictionary in step["crates"]:
			facts.loads.erase(crate["id"])
		return DONE
	if step["crates"].is_empty():
		_wait = AGAIN
		_close_for = 0.0
	return &""


## A letter in the air, else the thief.
func target() -> Vector3:
	return (facts.kites[step["thief"]] as Node3D).position if step["crates"].is_empty() else super()


func leads() -> bool:
	return not step["crates"].is_empty() or facts.kites[step["thief"]].position.distance_to(player().position) > POINTS


func _let_go(thief: Node3D) -> void:
	var aside := Steering.heading(thief).cross(Vector3.UP).normalized()
	_floor = thief.position.y - float(step.get("sinks", SINKS))
	for letter: Dictionary in step["letters"]:
		if facts.loads.get(letter["id"], {}).get("hooked", false):
			continue
		var at := thief.position + aside * float(letter.get("aside", 0.0)) - Vector3(0.0, 3.0, 0.0)
		_way[letter["id"]] = at
		facts.loads[letter["id"]] = {"at": at, "hooked": false, "sinking": false, "model": "letter", "stowed": true}
		step["crates"].append({"id": letter["id"], "at": [at.x, at.y, at.z], "drift": letter.get("drift", [0, -1, 0])})
	facts.let_go_at = facts.seconds


func _hooked() -> int:
	return step["crates"].filter(func(crate: Dictionary) -> bool: return facts.loads[crate["id"]]["hooked"]).size()

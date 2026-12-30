extends FlightPiece
## A letter for somebody's small deck. {"piece": "post", "on": "halfloaf.liv", "to": "sten"}. `to`: the door on
## Doorstep that wrote it. Landing there writes the name into `flags.post_sent` when the flight is won.
## Nobody has to: whoever flies past goes on without a word, and that door gets no answer.
## After PATIENCE seconds of circling the flight goes on as well.
## "answered": true writes `flags.post_answered` instead, for the way back.

## Seconds to stand and listen before the flight goes on.
const TALK := 5.0
## Passed: so many metres farther away than at the nearest, or than at the start.
const PASSED := 160.0
const PATIENCE := 120.0
## Metres from the deck in which one lines up for it.
const APPROACH := 450.0

var _nearest := INF
var _stood := 0.0
var _tried := 0.0


func tick(delta: float) -> StringName:
	var deck: Dictionary = facts.decks[step["on"]]
	var from: Vector3 = player().position - deck["at"]
	var is_down: bool = "landed" in player().call(&"flags")
	if is_down and absf(from.y) < 6.0 and Vector2(from.x, from.z).length() < deck["length"]:
		_stood += delta
		var list: String = "post_answered" if step.get("answered", false) else "post_sent"
		if step["to"] not in facts.posted.get(list, []):
			facts.posted[list] = facts.posted.get(list, []) + [step["to"]]
		return DONE if _stood >= TALK else &""
	if _stood > 0.0:
		return DONE
	_tried += delta
	_nearest = minf(_nearest, from.length())
	return DONE if from.length() > _nearest + PASSED or _tried > PATIENCE else &""


func target() -> Vector3:
	return facts.map.place(step["on"])


## The way down begins with a way out, often away from the deck. Near it the arrow still helps, but nobody says "wrong way".
func is_high() -> bool:
	var from: Vector3 = player().position - target()
	return Vector2(from.x, from.z).length() < APPROACH

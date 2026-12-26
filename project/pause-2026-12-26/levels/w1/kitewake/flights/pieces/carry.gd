extends FlightPiece
## Bring something to a place. {"piece": "carry", "what": "honey boxes", "place": name, "within": 60}
## "from": a place to fetch it first ("from_within": 40). "spoils" makes the load awkward, each optional:
##   "faster": m/s it cannot bear      "slip": true, no slipping      "bump": true, no knocks on rock
##   "patience": seconds of too fast before it is spoilt (1.5). From the third try on it gets half
##   as many again each time, so that nobody is stuck here.
## A spoilt load fails the step, and the flight goes back to its last checkpoint.

var loaded := false
## 0 fine, 1 spoilt.
var upset := 0.0
var _bumps := 0


func begin() -> void:
	loaded = not step.has("from")
	_bumps = facts.bumps


func tick(delta: float) -> StringName:
	var answer := _carry(delta)
	facts.spilling = upset
	return answer


func _carry(delta: float) -> StringName:
	if not loaded:
		loaded = away() <= float(step.get("from_within", 40.0))
		_bumps = facts.bumps
		return &""
	var spoils: Dictionary = step.get("spoils", {})
	if spoils.get("slip", false) and "slipping" in player().call(&"flags"):
		return FAILED
	if spoils.get("bump", false) and facts.bumps > _bumps:
		return FAILED
	if spoils.has("faster"):
		var too_fast: bool = player().get(&"speed") > float(spoils["faster"])
		upset = clampf(upset + (delta if too_fast else -delta) / (float(spoils.get("patience", 1.5)) * (1.0 + 0.5 * maxi(facts.spilt - 1, 0))), 0.0, 1.0)
		if upset >= 1.0:
			return FAILED
	return DONE if away() <= float(step.get("within", 60.0)) else &""


func target() -> Vector3:
	return super.target() if loaded else facts.map.place(step["from"])

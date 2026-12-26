extends FlightPiece
## Find a bell by ear. {"piece": "ring", "bell": "ladle", "within": 90}. The bell itself is in the flight's
## "bells". Whoever has come no nearer for a while hears it ring by itself.

var _nearest := INF
var _since := 0.0
var _alone := 0.0


func tick(delta: float) -> StringName:
	if away() <= float(step.get("within", 90.0)):
		return DONE
	_since += delta
	if away() < _nearest - 15.0:
		_nearest = away()
		_since = 0.0
	_alone -= delta
	if _since > Rules.num("ring.help_after") and _alone <= 0.0:
		_alone = Rules.num("ring.help_every")
		facts.bells.ring_alone(step["bell"])
	return &""


func target() -> Vector3:
	return facts.bells.place(step["bell"])

extends FlightPiece
## Bring somebody to a place. {"piece": "lead", "kite": "barnaby", "place": "sunlight", "within": 120}.
## Arriving alone does not count: his pilot (pilots/follower.gd) must say that he is "with" you.


func tick(_delta: float) -> StringName:
	if away() > float(step.get("within", 100.0)):
		return &""
	return DONE if facts.is_true({"kite": step["kite"], "state": "with"}) else &""

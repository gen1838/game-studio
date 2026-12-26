extends FlightPiece
## Find a pilot who is lost in cloud. {"piece": "search", "kite": "barnaby"}. His pilot (pilots/lost.gd)
## says with its `state` when he is "found". What he does next stands in the next step's "others".


func tick(_delta: float) -> StringName:
	return DONE if facts.is_true({"kite": step["kite"], "state": "found"}) else &""


func target() -> Vector3:
	return facts.kites[step["kite"]].position if facts.is_here(step["kite"]) else player().position

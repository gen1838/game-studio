extends FlightPiece
## Reach a place. {"piece": "goto", "place": name, "within": 60}


func tick(_delta: float) -> StringName:
	return DONE if away() <= float(step.get("within", 60.0)) else &""

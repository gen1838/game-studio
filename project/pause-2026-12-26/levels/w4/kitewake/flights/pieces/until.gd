extends FlightPiece
## Wait for anything a condition can say. {"piece": "until", "when": {"attacks": 1}}


func tick(_delta: float) -> StringName:
	return DONE if facts.is_true(step["when"]) else &""


func target() -> Vector3:
	return facts.map.place(step["place"]) if step.has("place") else player().position

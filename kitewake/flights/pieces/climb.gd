extends FlightPiece
## Reach a height. {"piece": "climb", "to": metres above the cloud, "place": the column that helps}
## Any way up counts: warm air is quicker, never a key, so nobody can be stuck below.


func tick(_delta: float) -> StringName:
	return DONE if facts.height(player()) >= float(step["to"]) else &""


func target() -> Vector3:
	return super.target() if step.has("place") else player().position

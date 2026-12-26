extends FlightPiece
## Reach a height in warm air. {"piece": "climb", "to": metres above the cloud, "place": the column}
## Done inside that column at the line or higher, however he got there. Without "place" the height is enough.
## "seeds": so many golden seeds hang in the column from the line up, while this step lasts: that is the goal to see.
## Whoever gets high elsewhere has lost nothing: `way` leads to the column, and nobody calls it the wrong way.


func tick(_delta: float) -> StringName:
	return DONE if is_high() and (not step.has("place") or _over(step["place"])) else &""


func is_high() -> bool:
	return facts.height(player()) >= float(step["to"])


func target() -> Vector3:
	return super.target() if step.has("place") else player().position


func _over(id: String) -> bool:
	var middle := facts.map.place(id)
	return Vector2(player().position.x - middle.x, player().position.z - middle.z).length() <= LaneMap.warm_radius(facts.map.air_called(id))

extends FlightPiece
## Bring somebody to a place. {"piece": "lead", "kite": "barnaby", "place": "sunlight", "within": 120}.
## Arriving alone does not count: his pilot (pilots/follower.gd) must say that he is "with" you, or be in one of "states".
## "points_back": true: when he is lost the arrow leads to him. "after": a line that must be said before it is done.


func tick(_delta: float) -> StringName:
	if away_from_place() > float(step.get("within", 100.0)) or step.has("after") and not facts.is_true({"after": step["after"]}):
		return &""
	return DONE if step.get("states", ["with"]).any(func(state: String) -> bool: return facts.is_true({"kite": step["kite"], "state": state})) else &""


func target() -> Vector3:
	if step.get("points_back", false) and facts.is_true({"kite": step["kite"], "state": "lost"}):
		return facts.kites[step["kite"]].position
	return facts.map.place(step["place"])


func leads() -> bool:
	return step.get("points_back", false) or super()


func away_from_place() -> float:
	return player().position.distance_to(facts.map.place(step["place"]))

extends FlightPiece
## Land on a deck. {"piece": "land", "on": "doorstep.harbour"}


func tick(_delta: float) -> StringName:
	var deck: Dictionary = facts.decks[step["on"]]
	var from: Vector3 = player().position - deck["at"]
	var on_it: bool = absf(from.y) < 6.0 and Vector2(from.x, from.z).length() < deck["length"]
	return DONE if on_it and "landed" in player().call(&"flags") else &""


func target() -> Vector3:
	return facts.map.place(step["on"])

extends FlightPiece
## Land on a deck. {"piece": "land", "on": "doorstep.harbour"}

## Metres from the deck in which one lines up for it.
const APPROACH := 450.0


func tick(_delta: float) -> StringName:
	var deck: Dictionary = facts.decks[step["on"]]
	var from: Vector3 = player().position - deck["at"]
	var on_it: bool = absf(from.y) < 6.0 and Vector2(from.x, from.z).length() < deck["length"]
	return DONE if on_it and "landed" in player().call(&"flags") else &""


func target() -> Vector3:
	return facts.map.place(step["on"])


## The way down begins with a way out, often away from the deck. Near it the arrow still helps, but nobody says "wrong way".
## Whoever has flown past the deck and on is told.
func is_high() -> bool:
	var deck: Dictionary = facts.decks[step["on"]]
	var from: Vector3 = player().position - deck["at"]
	return Vector2(from.x, from.z).length() < APPROACH and from.dot(deck["way"]) < deck["length"]

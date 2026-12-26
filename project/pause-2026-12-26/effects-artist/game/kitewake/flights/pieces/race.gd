extends FlightPiece
## Race a pilot towards a place. {"piece": "race", "against": "barnaby", "place": name, "within": 60}
## The step ends when the player is there; the rival flies on. `lead` is how many metres the player is
## ahead, negative when behind. Who won is asked with "first_down", because a race ends on the deck.

var lead := 0.0


func tick(_delta: float) -> StringName:
	var rival: Node3D = facts.kites.get(step["against"])
	if is_instance_valid(rival):
		lead = rival.position.distance_to(target()) - away()
	return DONE if away() <= float(step.get("within", 60.0)) else &""

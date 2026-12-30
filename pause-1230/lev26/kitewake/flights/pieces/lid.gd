extends FlightPiece
## Maud's fight under a ceiling of cloud that comes down (flight 26). The flight's file needs "high_cloud", see sky/high_cloud.gd.
## {"piece": "lid", "kite": "maud", "part": 1}: the cloud goes to the height of that part, 1 to 3, and she fights until the
## part is over: two thirds of her hull left, one third, and then until she falls.
## {"piece": "lid", "kite": "maud", "part": 4, "seconds": 9}: she has fallen, and the cloud closes. Done after that time.


func begin() -> void:
	var part := int(step["part"])
	Game.world.sky.call(&"lower_cloud", part - 1)
	# After a fall she is new, and begins with this part. In a fight that goes on she knows it already.
	if part <= 3 and facts.pilots.get(step["kite"]) is Maud:
		(facts.pilots[step["kite"]] as Maud).first_part = part


func tick(_delta: float) -> StringName:
	var part := int(step["part"])
	if part > 3:
		return DONE if facts.in_step >= float(step.get("seconds", 9.0)) else &""
	if step["kite"] in facts.bout.fallen:
		return DONE
	var her := facts.pilots.get(step["kite"]) as Maud
	return DONE if part < 3 and her != null and her.part > part else &""


func target() -> Vector3:
	return facts.kites[step["kite"]].position if facts.is_here(step["kite"]) else player().position

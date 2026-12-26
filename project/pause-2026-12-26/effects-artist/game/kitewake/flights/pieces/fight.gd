extends FlightPiece
## Fight one rival or several. {"piece": "fight", "against": "barnaby" or a list of names, "until": 0.5}
## Done when nobody of them has more than that share of his hull left; without "until" they must fall.
## A fight in two halves is two steps, the second with a checkpoint. There "kites" says where he begins:
## {"position": ..., "yaw": ..., "speed": ..., "kites": {"barnaby": {"position": ...}}}. He keeps his hull.
## "habit": from now on he has this habit (pilots/README.md), or none with "".

var _names: Array = []


func begin() -> void:
	_names = step["against"] if step["against"] is Array else [step["against"]]
	if step.has("habit"):
		for id: String in _names:
			facts.pilots[id].set(&"habit", StringName(step["habit"]))


func tick(_delta: float) -> StringName:
	for id: String in _names:
		if facts.bout.hull(id) > float(step.get("until", 0.0)):
			return &""
	return DONE


func target() -> Vector3:
	for id: String in _names:
		if id not in facts.bout.fallen and is_instance_valid(facts.kites.get(id)):
			return facts.kites[id].position
	return player().position

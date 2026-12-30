extends FlightPiece
## Carry a load together with another kite to a place. {"piece": "share", "with": "barnaby", "place": name, "within": 60}
## "below": under this height, however high or low the place itself is: then "within" counts only along the ground.
## "when": what else must be true there. "gusts": [{"when": condition, "who": "you" or his name, "lift": m/s, "seconds": s}],
## each once in this step; the wind is seen two seconds before it blows. "sets_down": [x, y, z], where the load comes to
## hang when this step is done. When the line slips or he is gone, the flight goes back to its last checkpoint.

var _bell: FlightSharedBell = null
var _sent: Array[int] = []


func begin() -> void:
	_bell = Game.world.get_node_or_null(^"SharedBell")
	# Handed on by the step before, or taken anew at the start and after every restart.
	if _bell == null or not _bell.has_meta(&"handed_on") or _bell.lost():
		if _bell == null:
			_bell = FlightSharedBell.new()
			_bell.facts = facts
			Game.world.add_child(_bell)
		_bell.take(step["with"])
	_bell.remove_meta(&"handed_on")


func tick(_delta: float) -> StringName:
	if not facts.is_here(step["with"]) or _bell.lost():
		return FAILED
	for i in step.get("gusts", []).size():
		var gust: Dictionary = step["gusts"][i]
		if i not in _sent and facts.is_true(gust["when"]):
			_sent.append(i)
			_bell.load_.gust(SharedLine.PARTNER if gust["who"] == step["with"] else SharedLine.YOU, float(gust["lift"]), float(gust["seconds"]))
			facts.shared["gusts"] += 1
	if not _is_there() or not facts.is_true(step.get("when", {})):
		return &""
	if step.has("sets_down"):
		_bell.set_down(LaneMap.point(step["sets_down"]))
	else:
		_bell.set_meta(&"handed_on", true)
	return DONE


func _is_there() -> bool:
	if not step.has("below"):
		return away() <= float(step.get("within", 60.0))
	var from := player().position - target()
	return player().position.y <= float(step["below"]) and Vector2(from.x, from.z).length() <= float(step.get("within", 60.0))


func leads() -> bool:
	return true

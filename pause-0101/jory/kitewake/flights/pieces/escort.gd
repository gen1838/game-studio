extends FlightPiece
## Look after somebody who flies on and notices nothing, while thieves drop back to her from ahead (flight 20).
## {"piece": "escort", "kite": "ilka", "heading": 90, "thieves": ["a_1", "a_2", "a_3", "a_4"]}: a wave. She flies straight that way,
## the thieves are put ahead of her on her course, and the step is done when every one of them is on his way home. At the third
## theft of a wave the flight goes back to its last checkpoint. With "checkpoint" that is always the player behind her and above;
## the place in the file only has to be a safe one, begin() writes the real one over it.
## {"piece": "escort", "kite": "ilka", "heading": 345, "pause": 25}: between two waves she turns to her new way and flies on. Done
## after that time, as soon as the player is near her, or in any case after "at_most" (50) seconds.
## "height": metres in the world to which she comes back meanwhile.
## "to": a place instead of a heading.

## Metres ahead of her: the first of a wave, and then from one to the next. Metres aside, by turns.
const FIRST := 120.0
const APART := 90.0
const ASIDE := 14.0
const THIEF_SPEED := 17.0
## Where the player begins: metres behind her, to her left and above her. Straight behind and 20 m above, Tam hid her from him.
const BEHIND := 60.0
const LEFT := 15.0
const ABOVE := 5.0
const NEAR := 150.0
## Metres from her at which the arrow leads back to her.
const FAR := 260.0
const LONG := 9000.0
## Metres of her way in which she comes back to her own height.
const SINKS_FOR := 450.0

var _her: Node3D = null
var _pilot: Guarded = null
var _over: Array[String] = []


func begin() -> void:
	_her = facts.kites[step["kite"]]
	_pilot = facts.pilots[step["kite"]]
	facts.stolen = 0
	var way := _way()
	_pilot.path = [_her.position + way * LONG]
	if not step.has("thieves"):
		# Every thief who comes near lifts her a little. Between two waves she goes back to her own height.
		var height := float(step.get("height", _her.position.y))
		var near := _her.position + way * SINKS_FOR
		var far := _her.position + way * LONG
		_pilot.path = [Vector3(near.x, height, near.z), Vector3(far.x, height, far.z)]
		return
	var side := 1.0
	var yaw := rad_to_deg(atan2(way.x, -way.z))
	var right := way.cross(Vector3.UP)
	for i: int in step["thieves"].size():
		var id: String = step["thieves"][i]
		var at := _her.position + way * (FIRST + APART * i) + right * ASIDE * side
		Game.world.put(facts.kites[id], {"position": [at.x, at.y, at.z], "yaw": yaw, "speed": THIEF_SPEED})
		var raider: Raider = facts.pilots[id]
		if not raider.flew_home.is_connected(_on_flew_home):
			raider.flew_home.connect(_on_flew_home.bind(id))
		side = -side
	if not _pilot.volley_hit.is_connected(_on_stolen):
		_pilot.volley_hit.connect(_on_stolen)
	if step.has("checkpoint"):
		var from := _her.position - way * BEHIND - right * LEFT + Vector3.UP * ABOVE
		step["checkpoint"] = {"position": [from.x, from.y, from.z], "yaw": yaw, "speed": 24}
	_pilot.mend()


func tick(_delta: float) -> StringName:
	if not is_instance_valid(_her) or not facts.is_here(step["kite"]):
		return FAILED
	if not step.has("thieves"):
		return DONE if facts.in_step >= float(step.get("at_most", 50.0)) or facts.in_step >= float(step["pause"]) and away() < NEAR else &""
	if facts.stolen >= int(_pilot.volleys_most):
		return FAILED
	for id: String in step["thieves"]:
		if id not in _over and id not in facts.bout.fallen and facts.is_here(id):
			return &""
	_pilot.mend()
	return DONE


func target() -> Vector3:
	return _her.position if is_instance_valid(_her) else player().position


func leads() -> bool:
	return away() > FAR


func _way() -> Vector3:
	var way := Vector3(sin(deg_to_rad(float(step.get("heading", 0.0)))), 0.0, -cos(deg_to_rad(float(step.get("heading", 0.0)))))
	if step.has("to"):
		way = facts.map.place(step["to"]) - _her.position
		way.y = 0.0
	return way.normalized()


func _on_flew_home(id: String) -> void:
	if facts.step == step["id"] and id not in _over:
		_over.append(id)
		facts.thieves_over += 1


func _on_stolen(_count: int) -> void:
	if facts.step == step["id"]:
		facts.stolen += 1
		facts.stolen_once = true
		facts.stolen_in_all += 1

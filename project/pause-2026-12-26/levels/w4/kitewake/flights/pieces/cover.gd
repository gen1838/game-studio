extends FlightPiece
## Close in on somebody who shoots from far away, from rock to rock.
## {"piece": "cover", "against": "vesna", "rocks": [island, ...], "past": 3, "height": 240, "last": [x, y, z], "runs": true}
## `rocks` in the order of the way. She backs away before him along them; with `last` she keeps to that place instead.
## `runs`: she breaks away to her place when somebody is on her tail.
## Done when he has passed `past` rocks, or when she falls.

## Metres behind a rock's middle.
const BEHIND := 30.0
## She keeps so far ahead of him, and so far beside the way.
const AHEAD := 270.0
const ASIDE := 70.0

var passed := 0
var _middles: Array[Vector3] = []


func begin() -> void:
	for id: String in step["rocks"]:
		_middles.append(LaneMap.point(facts.map.islands()[id]["centre"]))
	_look()


func tick(_delta: float) -> StringName:
	_look()
	return DONE if step["against"] in facts.bout.fallen or step.has("past") and passed >= int(step["past"]) else &""


func target() -> Vector3:
	var her: Variant = facts.kites.get(step["against"])
	return her.position if is_instance_valid(her) else player().position


## Along the way, not near the rocks: whoever flies round them in open sky has passed them too.
func _look() -> void:
	var way := ((_middles[-1] - _middles[0]) * Vector3(1.0, 0.0, 1.0)).normalized()
	while passed < _middles.size() and (player().position - _middles[passed]).dot(way) > BEHIND:
		passed += 1
	var pilot: Object = facts.pilots.get(step["against"])
	if pilot == null:
		return
	# She backs away before him, on the side where the next rock does not stand.
	var on := (player().position - _middles[0]).dot(way)
	var next := _middles[mini(passed + 1, _middles.size() - 1)]
	var end := (_middles[-1] - _middles[0]).dot(way) + AHEAD
	var side := way.cross(Vector3.UP)
	var middle := (_middles[0] + _middles[1]) * 0.5
	var beside := -signf((next - middle).dot(side)) * ASIDE
	var at := middle + way * (minf(on + AHEAD, end) - (middle - _middles[0]).dot(way)) + side * beside
	var height := float(step.get("height", 240.0))
	pilot.set(&"runs", step.get("runs", true))
	pilot.set(&"place", LaneMap.point(step["last"]) if step.has("last") else Vector3(at.x, height, at.z))

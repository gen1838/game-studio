extends FlightPiece
## One of a newcomer's first three movements. It stays on the screen until it is done, and nothing can be lost
## meanwhile. The display draws it from the runner's `lesson`. Always with "goal" and "hint".
## {"piece": "learn", "move": "dive", "place": the column to fly to, "speed": 44, "drop": 35}
## {"piece": "learn", "move": "climb", "place": ..., "gain": 40}: metres above the lowest point since it began
## {"piece": "learn", "move": "circle", "place": ..., "circle": 270, "gain": 50}: both inside the warm air

## The top of warm air carries no further, so whoever has circled up to here has done it too.
const NEAR_TOP := 45.0

var share := 0.0
var gained := 0.0

var _top := -INF
var _low := INF
var _slowest := INF
var _turned := 0.0
var _heading := Vector2.ZERO


func tick(_delta: float) -> StringName:
	var now := 0.0
	match step["move"]:
		"dive":
			now = _dive()
		"climb":
			_low = minf(_low, player().position.y)
			gained = maxf(gained, player().position.y - _low)
			now = gained / float(step["gain"])
		"circle":
			now = _circle()
	# What is done stays done: a bar that falls back looks broken.
	share = clampf(maxf(share, now), 0.0, 1.0)
	return DONE if share >= 1.0 else &""


func _dive() -> float:
	var speed: float = player().get(&"speed")
	_top = maxf(_top, player().position.y)
	_slowest = minf(_slowest, speed)
	var fallen := (_top - player().position.y) / float(step["drop"])
	return minf(fallen, inverse_lerp(minf(_slowest, float(step["speed"]) - 5.0), step["speed"], speed))


func _circle() -> float:
	var ahead := Steering.heading(player())
	var flat := Vector2(ahead.x, ahead.z).normalized()
	if facts.inside(step["place"]):
		if _heading != Vector2.ZERO:
			_turned += rad_to_deg(_heading.angle_to(flat))
		_low = minf(_low, player().position.y)
		gained = maxf(gained, player().position.y - _low)
	_heading = flat
	var up := gained / float(step["gain"])
	if player().position.y > float(facts.map.air_called(step["place"])["top"]) - NEAR_TOP:
		up = 1.0
	return minf(up, absf(_turned) / float(step["circle"]))

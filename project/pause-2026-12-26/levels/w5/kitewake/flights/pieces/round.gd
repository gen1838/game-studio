extends FlightPiece
## Fly round a pole. {"piece": "round", "place": name, "turn": 200, "reach": 110, "low": 0, "high": 40}
## Turning about it must happen near it (reach) and between low and high metres above its foot.
## Straight past gives less than 180 degrees, so 200 cannot happen by accident.

var swept := 0.0
var _bearing := INF


func tick(_delta: float) -> StringName:
	var from := player().position - target()
	var flat := Vector2(from.x, from.z)
	if flat.length() > float(step.get("reach", 110.0)) or from.y < float(step.get("low", 0.0)) or from.y > float(step.get("high", 40.0)):
		swept = 0.0
		_bearing = INF
		return &""
	if is_finite(_bearing):
		swept += angle_difference(_bearing, flat.angle())
	_bearing = flat.angle()
	return DONE if absf(rad_to_deg(swept)) >= float(step.get("turn", 200.0)) else &""

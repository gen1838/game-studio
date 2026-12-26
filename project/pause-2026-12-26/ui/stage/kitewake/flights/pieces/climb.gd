extends FlightPiece
## Reach a height. {"piece": "climb", "to": metres above the cloud, "place": the column that helps}
## "circle": 270: it must be done by turning so many degrees in warm air, in any column. Otherwise a nose held
## up carries speed over the line, and nobody has learnt anything.

var turned := 0.0
var _heading := Vector2.ZERO


func tick(_delta: float) -> StringName:
	var ahead := Steering.heading(player())
	var flat := Vector2(ahead.x, ahead.z).normalized()
	if facts.over_warm_air() and _heading != Vector2.ZERO:
		turned += rad_to_deg(_heading.angle_to(flat))
	_heading = flat
	if facts.height(player()) < float(step["to"]) or absf(turned) < float(step.get("circle", 0.0)):
		return &""
	return DONE


func target() -> Vector3:
	return super.target() if step.has("place") else player().position

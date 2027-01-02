class_name LaneLight
extends MeshInstance3D
## The lane's great lamp on its mast, once somebody has lit it: a warm heart in the glass, a brushed disc and a soft glow round it.
## To be seen from 300 metres at dusk and far beyond. It catches in a second and then burns steadily. One draw call, none before.
## A step of a flight lights it: "lights": a place, the middle of its glass. It burns as long as that step is on or done, so whoever
## falls back to a checkpoint before it finds it dark again. look/effects/effects.gd does the rest.

const SHADER := preload("res://look/effects/small_light.gdshader")
## Seconds until it burns fully.
const CATCHES := 1.0
const LOOK := {
	&"radius": 1.15, &"least": 7.0, &"reach": 9.0, &"nearer": 3.0, &"painted": 1.0,
	&"heart_colour": Vector3(1.0, 0.95, 0.80), &"warm": Vector3(1.0, 0.66, 0.34),
}

var _paint := EffectShapes.paint(SHADER)
var _burns := 0.0


func _init() -> void:
	_paint.render_priority = 3
	for called: StringName in LOOK:
		_paint.set_shader_parameter(called, LOOK[called])
	var card := QuadMesh.new()
	card.size = Vector2(2.0, 2.0)
	mesh = card
	material_override = _paint
	top_level = true
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	custom_aabb = AABB(Vector3.ONE * -60.0, Vector3.ONE * 120.0)
	visible = false


## `place`: the middle of the glass, or Vector3.INF while nobody has lit it.
func burn(place: Vector3, delta: float) -> void:
	visible = place.is_finite()
	_burns = minf(_burns + delta / CATCHES, 1.0) if visible else 0.0
	if visible:
		global_position = place
		_paint.set_shader_parameter(&"burns", ease(_burns, 0.35))


## Where the flight has lit a lamp by now, or Vector3.INF.
static func lit(facts: FlightFacts, steps: Array) -> Vector3:
	for step: Dictionary in steps:
		if step.has("lights") and (step["id"] == facts.step or step["id"] in facts.done):
			return facts.map.place(step["lights"])
	return Vector3.INF

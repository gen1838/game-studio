class_name SpeedLines
extends Node3D
## From 42 m/s on, strokes rush past at the rim of the picture. With "Less motion" a few stay still in the corners and
## only grow with the speed. One draw call.

const FROM := 42.0
const FULL := 60.0

var _paint := EffectShapes.paint(preload("res://look/effects/speed_lines.gdshader"))
var _fast := 0.0


func _ready() -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 3
	var shown := EffectShapes.crowd(EffectShapes.stroke(4), 170, _paint, chance)
	shown.custom_aabb = AABB(Vector3.ONE * -9000.0, Vector3.ONE * 18000.0)
	add_child(shown)
	visible = false


func be_calm(calm: bool) -> void:
	_paint.set_shader_parameter(&"calm", 1.0 if calm else 0.0)


func follow(camera: Vector3, velocity: Vector3, delta: float) -> void:
	_fast = lerpf(_fast, smoothstep(FROM, FULL, velocity.length()), 1.0 - exp(-delta * 5.0))
	visible = _fast > 0.02
	_paint.set_shader_parameter(&"middle", camera)
	_paint.set_shader_parameter(&"fast", _fast)
	if velocity.length() > 1.0:
		_paint.set_shader_parameter(&"way", velocity.normalized())

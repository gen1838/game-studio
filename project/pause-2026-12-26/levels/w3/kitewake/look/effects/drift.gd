class_name AirDrift
extends Node3D
## Shows air that cannot be seen: golden seeds rise in warm air, brown leaves fall in sinking air.
## For a place: `AirDrift.column(radius, height, lift)`, stand it at the foot of the column. Two draw calls,
## readable from 500 m by its long climbing strokes. For the air round the camera, effects.gd keeps one of each and calls `follow`.

const SHADER := preload("res://look/effects/drift.gdshader")
const WISPS := preload("res://look/effects/wisps.gdshader")

var _paint: ShaderMaterial
var _wisps: ShaderMaterial
var _clock := 0.0
var _shown := 1.0
var _column := false


## `lift` in m/s: above 0 seeds, below 0 leaves.
static func column(radius: float, height: float, lift: float, count: int = 150) -> AirDrift:
	var made := AirDrift.new()
	made._build(lift > 0.0, count)
	made._column = true
	made._paint.set_shader_parameter(&"size", Vector3(radius, height, radius))
	made._paint.set_shader_parameter(&"rise", lift)
	made._paint.set_shader_parameter(&"grain_size", 0.42)
	made._paint.set_shader_parameter(&"smallest", 0.0055 if lift > 0.0 else 0.0045)
	made._wisps = EffectShapes.paint(WISPS)
	made._wisps.set_shader_parameter(&"size", Vector3(radius, height, radius))
	made._wisps.set_shader_parameter(&"rise", lift)
	if lift < 0.0:
		made._wisps.set_shader_parameter(&"paint", Color("8fa3b8"))
		made._wisps.set_shader_parameter(&"rim", Color("5b6f8c"))
	var chance := RandomNumberGenerator.new()
	chance.seed = 9
	var shown := EffectShapes.crowd(EffectShapes.stroke(12), 14, made._wisps, chance)
	shown.custom_aabb = AABB(Vector3(-radius, -40.0, -radius) * 1.2, Vector3(radius * 2.0, height + 80.0, radius * 2.0) * 1.2)
	made.add_child(shown)
	return made


static func round_view(rising: bool) -> AirDrift:
	var made := AirDrift.new()
	made._build(rising, 120)
	made._paint.set_shader_parameter(&"around_view", true)
	made._paint.set_shader_parameter(&"size", Vector3(46, 36, 46))
	made._paint.set_shader_parameter(&"grain_size", 0.2)
	made._paint.set_shader_parameter(&"smallest", 0.0)
	made._shown = 0.0
	made.visible = false
	return made


func _build(rising: bool, count: int) -> void:
	_paint = EffectShapes.paint(SHADER)
	if not rising:
		_paint.set_shader_parameter(&"light_part", Color("a2622c"))
		_paint.set_shader_parameter(&"dark_part", Color("5f3a26"))
		_paint.set_shader_parameter(&"tumble", 2.2)
	var chance := RandomNumberGenerator.new()
	chance.seed = 5
	var shown := EffectShapes.crowd(EffectShapes.seed_shape() if rising else EffectShapes.leaf_shape(), count, _paint, chance)
	shown.custom_aabb = AABB(Vector3.ONE * -4000.0, Vector3.ONE * 8000.0)
	add_child(shown)


func _ready() -> void:
	if _column:
		_paint.set_shader_parameter(&"middle", global_position)
		_wisps.set_shader_parameter(&"middle", global_position)


func _process(delta: float) -> void:
	_clock += delta
	_paint.set_shader_parameter(&"clock", _clock)
	if _column:
		_wisps.set_shader_parameter(&"clock", _clock)


## Around the camera. `lift` is the air's own, in m/s; the sign must fit.
func follow(at: Vector3, lift: float, delta: float) -> void:
	_shown = lerpf(_shown, clampf(absf(lift) / 6.0, 0.0, 1.0), 1.0 - exp(-delta * 3.0))
	visible = _shown > 0.02
	_paint.set_shader_parameter(&"middle", at)
	_paint.set_shader_parameter(&"shown", _shown)
	_paint.set_shader_parameter(&"rise", clampf(lift, -8.0, 8.0) * 1.2)

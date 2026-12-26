class_name WeatherLook
extends MultiMeshInstance3D
## What fills the air round the camera: snow, rain, and the scraps of a cloud you fly in. One draw each, moved by game time.
##
##   add_child(WeatherLook.snow())    add_child(WeatherLook.rain())
##
## The scraps belong to effects.gd. They pass at the speed you really fly, never between the camera and the player.

const SHADER := preload("res://look/effects/weather.gdshader")

static var _calm := 0.0
## Every paint in use, so that a changed setting reaches it. Weak: a paint goes with its weather.
static var _paints: Array[WeakRef] = []

var _shown := 0.0


static func snow() -> WeatherLook:
	return _make(0, 1500, Vector3(56, 42, 56), Vector3(6.0, -4.0, 1.5))


static func rain() -> WeatherLook:
	return _make(1, 500, Vector3(56, 42, 56), Vector3(8.0, -30.0, 2.0))


static func scraps() -> WeatherLook:
	var made := _make(2, 70, Vector3(130, 64, 130), Vector3(6.0, 0.0, 1.5))
	made.visible = false
	return made


## `cloud` 0 to 1 at the camera. Only for the scraps.
func follow(cloud: float) -> void:
	_shown = smoothstep(0.35, 0.9, cloud)
	visible = _shown > 0.02
	(material_override as ShaderMaterial).set_shader_parameter(&"there", _shown)


## Fewer of everything, and snow and rain fall slower.
static func be_calm(calm: bool) -> void:
	_calm = 1.0 if calm else 0.0
	_paints = _paints.filter(func(one: WeakRef) -> bool: return one.get_ref() != null)
	for one in _paints:
		(one.get_ref() as ShaderMaterial).set_shader_parameter(&"calm", _calm)


static func _make(kind: int, count: int, box: Vector3, flow: Vector3) -> WeatherLook:
	var paint := EffectShapes.paint(SHADER)
	for called: StringName in [&"kind", &"size", &"flow", &"calm"]:
		paint.set_shader_parameter(called, {&"kind": kind, &"size": box, &"flow": flow, &"calm": _calm}[called])
	_paints.append(weakref(paint))
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.mesh = EffectShapes.card()
	many.instance_count = count
	for i in count:
		# Spread evenly and not by chance, which would leave holes.
		var n := i + 0.5
		many.set_instance_transform(i, Transform3D.IDENTITY)
		many.set_instance_custom_data(i, Color(fposmod(n * 0.8192, 1.0), fposmod(n * 0.6710, 1.0), fposmod(n * 0.5497, 1.0), n / count))
	var made := WeatherLook.new()
	made.multimesh = many
	made.material_override = paint
	made.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	made.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	made.custom_aabb = AABB(Vector3.ONE * -9e4, Vector3.ONE * 18e4)
	return made

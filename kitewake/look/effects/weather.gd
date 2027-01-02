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
	# After the heaps: in the order of their middles it would be drawn first and vanish under them.
	(made.material_override as ShaderMaterial).render_priority = 1
	made.visible = false
	return made


## The soft, torn edge of the heaped cloud before you: its finished shapes are smooth from close by.
static func edge() -> WeatherLook:
	var made := _make(3, 260, Vector3(150, 80, 150), Vector3(2.0, 0.0, 0.5))
	(made.material_override as ShaderMaterial).render_priority = 1
	made.visible = false
	return made


## `airs`: those of the flight. `cloud` 0 to 1 at the camera: inside, the scraps take over. Only for the edge.
func near(airs: Array, eye: Vector3, cloud: float) -> void:
	var least := 110.0
	var paint := material_override as ShaderMaterial
	for air: Dictionary in airs:
		if air["kind"] != "cloud" or air.get("off", false):
			continue
		if SkyCloud.slim(air):
			continue # it has a soft body of its own
		var half := LaneMap.point(air["size"]) * 0.5
		var at := LaneMap.point(air["at"])
		var way := (eye - at) / half
		if air.has("hole") and way.length() < 0.95:
			continue # in the clear room of a cloud
		var far := eye.distance_to(at + way.normalized() * half) if way.length() > 1.0 else 0.0
		if far < least:
			least = far
			paint.set_shader_parameter(&"heap_at", at)
			paint.set_shader_parameter(&"heap_half", half)
	_shown = smoothstep(85.0, 48.0, least) * (1.0 - smoothstep(0.4, 0.95, cloud))
	visible = _shown > 0.02
	paint.set_shader_parameter(&"there", _shown)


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

class_name CloudLight
extends MeshInstance3D
## Maud's great bell for the eye: the whole cloud lights up from her side and fades. One draw call while it lasts,
## none otherwise. Rung by Effects.great_bell(place), beside Sound.ring("bell_great", place).

const SHADER := preload("res://look/effects/cloud_light.gdshader")
const LIFE := 5.5
const RISE := 0.7
## A stroke sooner than this after the last one adds no new light. The game's own limit is two flashes a second.
const APART := 1.0
## With "Less motion", the nearest setting there is to less flashing: a slow, weaker swell.
const GENTLE_RISE := 1.8
const GENTLE_PEAK := 0.6
## Degrees of height of the mesh's rings, close together where the cloud sea meets the sky.
const RINGS: Array[float] = [-90, -60, -40, -26, -17, -11, -7, -4, -2, 0, 4, 10, 20, 35, 60, 90]
const AROUND := 24

## 0 dark, 1 fully lit.
var strength := 0.0

var _place := Vector3.ZERO
var _age := LIFE
var _from := 0.0
var _gentle := false
var _paint := EffectShapes.paint(SHADER)


func _init() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring in RINGS.size() - 1:
		for i in AROUND:
			for corner: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var up := deg_to_rad(RINGS[ring + corner.y])
				var turn := TAU * (i + corner.x) / AROUND
				st.add_vertex(Vector3(cos(turn) * cos(up), sin(up), sin(turn) * cos(up)))
	st.index()
	mesh = st.commit()
	_paint.render_priority = 10
	material_override = _paint
	custom_aabb = AABB(Vector3.ONE * -1100.0, Vector3.ONE * 2200.0)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	visible = false


func ring(place: Vector3) -> void:
	if _age < APART:
		return
	_place = place
	_age = 0.0
	_from = strength
	_gentle = Options.on("reduce_motion")


func clear() -> void:
	_age = LIFE
	strength = 0.0
	visible = false


## `cloud` 0 to 1 at the camera, `sea` the height of the cloud sea.
func follow(camera: Vector3, cloud: float, sea: float, delta: float) -> void:
	if _age >= LIFE:
		return
	_age += delta
	var peak := GENTLE_PEAK if _gentle else 1.0
	var risen := smoothstep(0.0, GENTLE_RISE if _gentle else RISE, _age)
	strength = lerpf(_from, peak, risen) * smoothstep(LIFE, GENTLE_RISE, _age)
	visible = _age < LIFE
	global_position = camera
	var to := _place - camera
	_paint.set_shader_parameter(&"to_bell", to.normalized() if to.length() > 1.0 else Vector3.ZERO)
	_paint.set_shader_parameter(&"strength", strength)
	_paint.set_shader_parameter(&"cloud", cloud)
	_paint.set_shader_parameter(&"above_sea", camera.y - sea)

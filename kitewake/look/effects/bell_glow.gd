class_name BellGlow
extends Node3D
## The bell for the eye. The nearer the bell, the tighter the light: 3 degrees across at 20 m, 26 at 400 m.
## It stays with a kite that can be seen, also while it falls. In cloud a bell tells only where it was struck.
## A true bell swells once and fades. A false one drops out twice, which is under three flashes a second.

const SHADER := preload("res://look/effects/bell_glow.gdshader")
const LIFE := 2.2
const REACH := 400.0
## Maud's great bell: seconds, and metres that its strokes reach from it.
const GREAT_LIFE := 5.0
const GREAT_WIDE := 48.0
## Metres from the camera at which the light is drawn: inside the cloud that hides the bell, but behind the player.
const DRAWN_AT := 14.0

## {"at", "kite": its instance or 0, "age", "false", "shown", "paint"}
var _ringing: Array[Dictionary] = []
var _shape: ArrayMesh


func _init() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		st.set_uv(corner)
		st.add_vertex(Vector3(corner.x, corner.y, 0))
	_shape = st.commit()
	# Never seen. With it the way of drawing is there before the flight begins, see core/preparing.gd.
	_light(EffectShapes.paint(SHADER)).hide()


## `kite`: whose bell it is. The light of a false bell never goes with anybody.
func ring(at: Vector3, false_bell: bool = false, kite: Node3D = null) -> void:
	var paint := EffectShapes.paint(SHADER)
	paint.render_priority = 20
	paint.set_shader_parameter(&"strength", 0.0)
	var whose := kite.get_instance_id() if kite is Kite and not false_bell else 0
	_ringing.append({"at": at, "kite": whose, "age": 0.0, "false": false_bell, "shown": _light(paint), "paint": paint})


func _light(paint: ShaderMaterial) -> MeshInstance3D:
	var shown := MeshInstance3D.new()
	shown.mesh = _shape
	shown.material_override = paint
	shown.custom_aabb = AABB(Vector3.ONE * -300.0, Vector3.ONE * 600.0)
	shown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shown.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(shown)
	return shown


## A stroke of the great bell. The bell itself hangs there, so only the strokes are drawn, large and slow.
func toll(at: Vector3) -> void:
	ring(at)
	_ringing[-1]["great"] = true
	(_ringing[-1]["paint"] as ShaderMaterial).set_shader_parameter(&"bare", 1.0)


func clear() -> void:
	for bell in _ringing:
		bell["shown"].queue_free()
	_ringing.clear()


## The same rule as the rings in ui/display.gd.
func _place(bell: Dictionary) -> Vector3:
	var kite := instance_from_id(bell["kite"]) as Kite if bell["kite"] != 0 else null
	if kite == null or not kite.is_inside_tree() or kite.is_queued_for_deletion() or "cloud" in kite.flags():
		return bell["at"]
	return kite.get_global_transform_interpolated().origin


## `cloud` 0 to 1 at the camera. Outside cloud the light is fainter, because the bell itself can be seen.
func follow(camera: Vector3, cloud: float, delta: float) -> void:
	for i in range(_ringing.size() - 1, -1, -1):
		var bell := _ringing[i]
		bell["age"] += delta
		var age: float = bell["age"]
		var great: bool = bell.has("great")
		if age > (GREAT_LIFE if great else LIFE):
			bell["shown"].queue_free()
			_ringing.remove_at(i)
			continue
		var to := _place(bell) - camera
		var away := maxf(to.length(), 0.1)
		(bell["shown"] as Node3D).global_position = camera + to / away * minf(away, DRAWN_AT)
		var strength := smoothstep(0.0, 0.18, age) * smoothstep(LIFE, LIFE * 0.45, age)
		if bell["false"]:
			for dip: float in [0.55, 1.15]:
				strength *= 1.0 - 0.95 * smoothstep(0.16, 0.08, absf(age - dip))
		var paint: ShaderMaterial = bell["paint"]
		if great:
			# The same picture, played slower. Never smaller than 15 degrees, never wider than 35.
			var part := age / GREAT_LIFE * LIFE
			paint.set_shader_parameter(&"age", part)
			paint.set_shader_parameter(&"strength", smoothstep(0.0, 0.1, part) * smoothstep(LIFE, LIFE * 0.45, part))
			paint.set_shader_parameter(&"wide", clampf(GREAT_WIDE / away, 0.27, 0.7))
			continue
		paint.set_shader_parameter(&"age", age)
		paint.set_shader_parameter(&"strength", strength * lerpf(0.7, 1.0, cloud))
		paint.set_shader_parameter(&"wide", tan(deg_to_rad(lerpf(1.6, 13.0, sqrt(clampf(away / REACH, 0.0, 1.0))))) * 1.6)

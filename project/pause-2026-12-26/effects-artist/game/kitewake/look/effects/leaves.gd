class_name LeavesLook
extends MeshInstance3D
## Falling leaves: the air sinks here and takes a kite down. The opposite of SeedsLook: dark leaves rock down tip first, and
## slate strokes, heavy below, fall between them and are read from far away. Moved by the sky's game time.
##
##   add_child(LeavesLook.sinking(middle, box, fall))
##
## One draw call. While its air comes or goes, set `there` (0 to 1) on its material_override.

const SHADER := preload("res://look/effects/leaves.gdshader")
const CUTS := 24

static var _calm := 0.0
## Every paint in use, so that a changed setting reaches it. Weak: a paint goes with its place.
static var _paints: Array[WeakRef] = []

var _shown := 0.0


## `middle` and `box`: the air that sinks, in metres. `fall`: how fast, in m/s, above 0. `drift`: the wind there, x and z.
static func sinking(middle: Vector3, box: Vector3, fall: float, drift := Vector2(1.0, 0.0)) -> LeavesLook:
	var made := LeavesLook.new()
	made.position = middle
	var room := box.x * box.y * box.z
	made._build(clampi(roundi(room / 34000.0), 36, 115), clampi(roundi(room / 260000.0), 8, 18),
			{&"size": box, &"fall": fall, &"drift": drift, &"long_stroke": minf(38.0, box.y * 0.4)})
	made.custom_aabb = AABB(-box * 0.5, box).grow(maxf(box.x, box.z) * 0.3 + 12.0)
	return made


## The few that pass while the camera itself is in sinking air.
static func round_view() -> LeavesLook:
	var made := LeavesLook.new()
	made._build(26, 9, {&"size": Vector3(52, 40, 52), &"around_view": true, &"big": 0.62, &"smallest": 0.0, &"long_stroke": 4.6, &"there": 0.0})
	made.custom_aabb = AABB(Vector3.ONE * -9e4, Vector3.ONE * 18e4)
	made.visible = false
	return made


## `sinks`: how fast the air falls where the camera is, in m/s, above 0.
func follow(sinks: float, delta: float) -> void:
	_shown = lerpf(_shown, clampf(sinks / 5.0, 0.0, 1.0), 1.0 - exp(-delta * 3.0))
	visible = _shown > 0.02
	(material_override as ShaderMaterial).set_shader_parameter(&"there", _shown)


## With "Less motion" they fall at half the pace and hardly rock.
static func be_calm(calm: bool) -> void:
	_calm = 1.0 if calm else 0.0
	_paints = _paints.filter(func(one: WeakRef) -> bool: return one.get_ref() != null)
	for one in _paints:
		(one.get_ref() as ShaderMaterial).set_shader_parameter(&"calm", _calm)


func _build(leaves: int, strokes: int, values: Dictionary) -> void:
	var paint := EffectShapes.paint(SHADER)
	for called: StringName in values:
		paint.set_shader_parameter(called, values[called])
	paint.set_shader_parameter(&"calm", _calm)
	_paints.append(weakref(paint))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	for i in leaves:
		_place(st, i, leaves, 0.0)
		for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			st.set_uv(corner)
			st.add_vertex(Vector3.ZERO)
	for i in strokes:
		_place(st, i, strokes, 1.0)
		for cut in CUTS:
			var a := float(cut) / CUTS
			var b := float(cut + 1) / CUTS
			for corner: Vector2 in [Vector2(a, -1), Vector2(a, 1), Vector2(b, -1), Vector2(a, 1), Vector2(b, 1), Vector2(b, -1)]:
				st.set_uv(corner)
				st.add_vertex(Vector3.ZERO)
	mesh = st.commit()
	material_override = paint
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


## Spread evenly and not by chance, which would leave holes: across, own kind, across, height.
func _place(st: SurfaceTool, i: int, count: int, stroke: float) -> void:
	var n := i + 0.5
	st.set_custom(0, Color(fposmod(n * 0.7549, 1.0), fposmod(n * 0.5698, 1.0), fposmod(n * 0.8192, 1.0), n / count))
	st.set_uv2(Vector2(stroke, 0.0))

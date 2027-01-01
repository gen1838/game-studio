class_name SeedsLook
extends MeshInstance3D
## Rising seeds: warm air climbs here and takes a kite along. The most important sign in the game, and one look for all of
## it: upright gold seeds, each under its own small sail, long gold strokes that climb between them, and from far away one
## faint golden veil that makes a single shape of them. They climb as fast as the air. Moved by the sky's game time: the same second gives the same picture.
##
##   add_child(SeedsLook.column(foot, radius, height, lift, count))
##
## One draw call. Few seeds (less than FEW) stay a hint, without strokes. While its air comes or goes, set `there` (0 to 1)
## on its material_override.

const SHADER := preload("res://look/effects/seeds.gdshader")
const FEW := 40
## So many seeds for one stroke.
const EACH := 15
const CUTS := 32

static var _calm := 0.0
## Every paint in use, so that a changed setting reaches it. Weak: a paint goes with its column.
static var _paints: Array[WeakRef] = []

var _shown := 0.0


## `foot`: the middle of the column at the cloud.
static func column(foot: Vector3, radius: float, height: float, lift: float, count: int) -> SeedsLook:
	var made := SeedsLook.new()
	made._column(foot, radius, height, lift, count)
	return made


func _column(foot: Vector3, radius: float, height: float, lift: float, count: int) -> void:
	position = foot
	_build(count, roundi(float(count) / EACH) if count >= FEW else 0, {&"size": Vector3(radius, height, radius), &"lift": lift})
	custom_aabb = AABB(Vector3(-radius, -5.0, -radius), Vector3(radius * 2.0, height + 10.0, radius * 2.0)).grow(5.0)


## The few that pass close by while the camera itself is in warm air.
static func round_view() -> SeedsLook:
	var made := SeedsLook.new()
	made._build(44, 0, {&"size": Vector3(46, 36, 46), &"around_view": true, &"big": 0.3, &"smallest": 0.0, &"there": 0.0})
	made.custom_aabb = AABB(Vector3.ONE * -9e4, Vector3.ONE * 18e4)
	made.visible = false
	return made


## `rising`: how fast the air climbs where the camera is, in m/s.
func follow(rising: float, delta: float) -> void:
	_shown = lerpf(_shown, clampf(rising / 6.0, 0.0, 1.0), 1.0 - exp(-delta * 3.0))
	visible = _shown > 0.02
	(material_override as ShaderMaterial).set_shader_parameter(&"there", _shown)


## With "Less motion" they climb at half the pace, almost straight, and do not swing.
static func be_calm(calm: bool) -> void:
	_calm = 1.0 if calm else 0.0
	_paints = _paints.filter(func(one: WeakRef) -> bool: return one.get_ref() != null)
	for one in _paints:
		(one.get_ref() as ShaderMaterial).set_shader_parameter(&"calm", _calm)


func _build(seeds: int, strokes: int, values: Dictionary) -> void:
	var paint := EffectShapes.paint(SHADER)
	for called: StringName in values:
		paint.set_shader_parameter(called, values[called])
	paint.set_shader_parameter(&"calm", _calm)
	_paints.append(weakref(paint))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	if strokes > 0: # the veil, behind the others
		_place(st, 0, 1, 2.0)
		for corner: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(-1, 1), Vector2(1, 0), Vector2(1, 1), Vector2(-1, 1)]:
			st.set_uv(corner)
			st.add_vertex(Vector3.ZERO)
	for i in seeds:
		_place(st, i, seeds, 0.0)
		for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			st.set_uv(corner)
			st.add_vertex(Vector3.ZERO)
	for i in strokes:
		_place(st, i, strokes, 1.0)
		# UV.x: 0 at the tail, 1 at the head. UV.y: -1 and 1, the two sides.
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


## Spread evenly and not by chance, which would leave holes: round, outwards, own kind, height.
func _place(st: SurfaceTool, i: int, count: int, part: float) -> void:
	var n := i + 0.5
	st.set_custom(0, Color(fposmod(n * 0.7549, 1.0), fposmod(n * 0.5698, 1.0), fposmod(n * 0.8192, 1.0), n / count))
	st.set_uv2(Vector2(part, 0.0)) # 0 seed, 1 stroke, 2 veil

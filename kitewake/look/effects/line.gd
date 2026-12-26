class_name LineLook
extends MeshInstance3D
## The line of a kite, thrown and caught, in one draw call and none while it is not out. It flies towards the nearest
## node of the group "crates" in front of the kite, or straight ahead. A caught crate hangs on it for as long as its
## node lives and stays in that group; its origin is the middle of the box. One line for each crate.

const SHADER := preload("res://look/effects/line.gdshader")
const CRATES := &"crates"
## Marks a crate that already hangs on a line.
const TAKEN := &"on_a_line"
## Metres from the middle of a crate up to its lid, where the hook holds.
const LID := 0.65
## On a node of CRATES that hangs there from the start, without a throw: where the rope ends, from its origin.
const TIED := &"tied"
const PLACES := 17
## Metres: `carry.hook_reach`, and how far off a crate still draws the throw.
const OUT := 8.0
const SEES := 30.0
## Seconds: it flies out, hangs for as long as it can catch (LINE_SECONDS in flights/pieces/hook.gd), and comes in.
const FLIES := 0.16
const CATCHES := 0.5
const COMES_IN := 0.35
## Metres that a throw swings out to the right.
const ARC := 2.6
## On the kite, from where it is thrown.
const HAND := Vector3(0.4, -0.45, -0.45)

static var _mesh: ArrayMesh = null

var _paint := EffectShapes.paint(SHADER)
var _kite: Node3D = null
var _held: Node3D = null
var _age := 0.0
var _way := Vector3.FORWARD
var _calm := false


func _init() -> void:
	if _mesh == null:
		_mesh = _build()
	mesh = _mesh
	material_override = _paint
	_paint.render_priority = 1
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	custom_aabb = AABB(Vector3.ONE * -9000.0, Vector3.ONE * 18000.0)
	visible = false


func be_calm(calm: bool) -> void:
	_calm = calm


func clear() -> void:
	_paint.set_shader_parameter(&"hooked", true)
	_kite = null
	_held = null
	visible = false


func holds() -> bool:
	return is_instance_valid(_held)


func throw(kite: Node3D) -> void:
	_kite = kite
	_held = null
	_age = 0.0
	var at := kite.global_transform * HAND
	var ahead := -kite.global_basis.z
	var crate := _nearest(at)
	_way = ahead + kite.global_basis.x * 0.4 + Vector3.DOWN * 0.1
	if crate != null and at.distance_to(crate.global_position) < SEES and (crate.global_position - at).dot(ahead) > 0.0:
		_way = crate.global_position - at
	# Kept as the kite sees it, so that it goes with him.
	_way = kite.global_basis.inverse() * _way.normalized()


func caught(kite: Node3D) -> void:
	_kite = kite
	_held = _nearest(kite.global_position)
	if _held != null:
		_held.set_meta(TAKEN, true)
	_age = 0.0


## `load_` hangs on the kite already: no throw, no trembling.
func tie(kite: Node3D, load_: Node3D) -> void:
	_kite = kite
	_held = load_
	_held.set_meta(TAKEN, true)
	_age = 10.0
	_paint.set_shader_parameter(&"hooked", false)


func follow(delta: float) -> void:
	if not is_instance_valid(_kite) or not _kite.is_inside_tree():
		clear()
		return
	if _held != null and (not is_instance_valid(_held) or not _held.is_inside_tree() or not _held.is_in_group(CRATES)):
		clear()
		return
	_age += delta
	var on := _kite.get_global_transform_interpolated()
	var from := on * HAND
	var to: Vector3
	var slack: float
	var swing: float
	var arc := 0.0
	if _held != null:
		var there := _held.get_global_transform_interpolated()
		to = there * (_held.get_meta(TIED) as Vector3) if _held.has_meta(TIED) else there.origin + Vector3.UP * LID
		# It snaps tight and trembles, then hangs in a slight bow.
		slack = lerpf(0.02, 0.07, minf(_age, 1.0)) * from.distance_to(to)
		swing = 0.0 if _calm else 0.45 * exp(-_age * 4.5) * cos(_age * 34.0)
	else:
		if _age > CATCHES + COMES_IN:
			clear()
			return
		var out_ := ease(minf(_age / FLIES, 1.0), 0.45) * (1.0 - smoothstep(CATCHES, CATCHES + COMES_IN, _age))
		to = from + on.basis * _way * OUT * out_
		slack = 0.9 * smoothstep(FLIES * 0.6, CATCHES, _age) * out_
		# In a wide arc round his right side: straight ahead his own body would hide it.
		arc = ARC * out_
		swing = 0.0 if _calm else 0.5 * out_ * (1.0 - 0.6 * minf(_age / CATCHES, 1.0))
	var way := to - from
	var side := way.cross(Vector3.UP)
	side = side.normalized() if side.length() > 0.01 else on.basis.x
	var rope := PackedVector3Array()
	rope.resize(PLACES)
	for i in PLACES:
		var t := i / float(PLACES - 1)
		var bow := 4.0 * t * (1.0 - t)
		var wave := sin(t * PI) if _held != null else sin(t * TAU * 0.9 - _age * 16.0) * bow
		rope[i] = from + way * t + Vector3.DOWN * bow * slack + on.basis.x * bow * arc + side * wave * swing
	_paint.set_shader_parameter(&"rope", rope)
	visible = way.length() > 0.2


func _nearest(at: Vector3) -> Node3D:
	var found: Node3D = null
	var least := INF
	for node: Node in get_tree().get_nodes_in_group(CRATES):
		var crate := node as Node3D
		if crate != null and not crate.has_meta(TAKEN) and crate.global_position.distance_to(at) < least:
			least = crate.global_position.distance_to(at)
			found = crate
	return found


static func _build() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in PLACES - 1:
		for corner: Vector2 in [Vector2(0, -1), Vector2(0, 1), Vector2(1, -1), Vector2(1, -1), Vector2(0, 1), Vector2(1, 1)]:
			st.set_uv(Vector2(i + corner.x, corner.y))
			st.set_uv2(Vector2(0.0, (i + corner.x) / float(PLACES - 1)))
			st.add_vertex(Vector3.ZERO)
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		st.set_uv(corner)
		st.set_uv2(Vector2(1.0, 1.0))
		st.add_vertex(Vector3.ZERO)
	return st.commit()

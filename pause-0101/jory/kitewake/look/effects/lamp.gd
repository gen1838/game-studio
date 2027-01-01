class_name LampLook
extends MeshInstance3D
## The light of one patrol's lamp, drawn where the rule sees you and nowhere else: how far it goes is asked from
## Patrol.reach_along, so cloud and rock stop the picture as they stop his eyes. While he notices you (`sees`), a ring
## closes on you; closed means caught. One draw call, none while he does not look.
## Whoever looks in a mirror instead throws a fainter beam back while he looks, just as wide as what he sees, and has the
## same ring, also when he hears you.
##
##   var light := LampLook.new()
##   light.follow(kite, patrol, player, delta)   every frame

const SHADER := preload("res://look/effects/lamp.gdshader")
const RIM := 24
const MIDDLE := 12
const RAYS := RIM + MIDDLE + 1
## The rays are asked in turns, sixty a second at most, the others keep their answer. A ray costs 0.15 ms or more: two a turn
## while he looks, all of them in a third of a second; one a turn from FAR metres on, and while he does not look, so that the
## answers are there when a look begins. This is only the picture: whether you are seen the patrol asks for itself.
const EACH := 2
const EVERY := 1.0 / 60.0
const FAR := 350.0
## Radians in one frame. No kite turns so fast.
const JUMP := 0.3
## Metres from you at which the ring begins to close.
const RING := 7.5
## How strong a mirror's beam is beside a lamp's.
const MIRROR := 0.55

static var _mesh: ArrayMesh = null

var _paint := EffectShapes.paint(SHADER)
var _far := PackedFloat32Array()
var _next := 0
## Rays that have an answer for the way he looks now.
var _known := 0
var _way := Vector3.FORWARD
var _wait := 0.0
var _on := 0.0
var _strong := 1.0
var _half := 1.0


func _ready() -> void:
	top_level = true
	if _mesh == null:
		_mesh = _cone()
	mesh = _mesh
	_paint.render_priority = 1
	material_override = _paint
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	custom_aabb = AABB(Vector3.ONE * -9000.0, Vector3.ONE * 18000.0)
	visible = false


func follow(kite: Node3D, patrol: Patrol, player: Node3D, delta: float) -> void:
	# The mirror's beam must not outlast her look: it is there and gone in a tenth of a second.
	_on = move_toward(_on, 1.0 if patrol.looking_now else 0.0, delta * (5.0 if patrol.lamp else 10.0))
	_strong = 1.0 if patrol.lamp else MIRROR
	var ring_only := not patrol.lamp and patrol.sees > 0.02 and is_instance_valid(player)
	visible = _on > 0.0 or ring_only
	var at := kite.get_global_transform_interpolated().origin
	var to := patrol.lamp_way.normalized()
	var right := to.cross(Vector3.UP if absf(to.y) < 0.95 else Vector3.RIGHT).normalized()
	var up := right.cross(to)
	_half = deg_to_rad(patrol.lamp_angle)
	_ask(patrol, at, to, right, up, delta)
	if not visible:
		return
	global_transform = Transform3D.IDENTITY
	_paint.set_shader_parameter(&"lamp_on", _on)
	_paint.set_shader_parameter(&"lamp_strong", _strong)
	if _on <= 0.0:
		_close_ring(_to_you(at, player), patrol.sees, player)
		return
	_paint.set_shader_parameter(&"lamp_at", at)
	_paint.set_shader_parameter(&"lamp_to", to)
	_paint.set_shader_parameter(&"lamp_right", right)
	_paint.set_shader_parameter(&"lamp_up", up)
	_paint.set_shader_parameter(&"lamp_half", _half)
	_paint.set_shader_parameter(&"far_light", _far)
	_paint.set_shader_parameter(&"noticed", patrol.sees)
	_paint.set_shader_parameter(&"lamp_reach", patrol.lamp_reach)
	_paint.set_shader_parameter(&"lamp_calm", 1.0 if Options.on("reduce_motion") else 0.0)
	_close_ring(to if patrol.lamp else _to_you(at, player), patrol.sees, player)


func _ask(patrol: Patrol, at: Vector3, to: Vector3, right: Vector3, up: Vector3, delta: float) -> void:
	if _far.is_empty():
		_far.resize(RAYS)
	# The other way round all at once, from "ahead" to "back": the old answers are for another place.
	if _way.angle_to(to) > JUMP:
		_known = 0
	_way = to
	_wait = minf(_wait + delta, EVERY * 2.0)
	var asked := 0
	while _wait >= EVERY * 0.99:
		_wait -= EVERY
		var camera := get_viewport().get_camera_3d() if is_inside_tree() else null
		var near := camera == null or camera.global_position.distance_to(at) < FAR
		asked += EACH if _on > 0.0 and near else 1
	if _on > 0.0 and _known < RAYS:
		asked = RAYS # he looks from the very start, or his light comes on for the first time
	for i in asked:
		_far[_next] = patrol.reach_along(_ray(_next, to, right, up, _half))
		_next = (_next + 1) % RAYS
	_known = mini(_known + asked, RAYS)


## The axis of a mirror's ring, wherever he looks: seen from behind you it is always round.
func _to_you(at: Vector3, player: Node3D) -> Vector3:
	return (player.get_global_transform_interpolated().origin - at).normalized() if is_instance_valid(player) else Vector3.FORWARD


## Round you, wide at first: you see it from the first moment and can judge how much time is left.
func _close_ring(to: Vector3, sees: float, player: Node3D) -> void:
	var wide := 0.0
	if sees > 0.02 and is_instance_valid(player):
		var you := player.get_global_transform_interpolated().origin
		wide = lerpf(RING, 3.0, sees)
		_paint.set_shader_parameter(&"ring_at", you)
		_paint.set_shader_parameter(&"ring_to", to)
	_paint.set_shader_parameter(&"ring_wide", wide)


static func _ray(number: int, to: Vector3, right: Vector3, up: Vector3, half: float) -> Vector3:
	if number >= RIM + MIDDLE:
		return to
	var outer := number < RIM
	var turn := TAU * (number / float(RIM) if outer else (number - RIM) / float(MIDDLE))
	# A hair inside the edge, where the rule still sees.
	var a := half * (0.995 if outer else 0.5)
	return to * cos(a) + (right * cos(turn) + up * sin(turn)) * sin(a)


static func _cone() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var round_ := RIM * 3
	for i in round_:
		var a := i / float(round_)
		var b := (i + 1) / float(round_)
		for cut: Array in [[0.0, 0.0, 0.25], [0.0, 0.25, 1.0], [1.0, 0.0, 0.5], [1.0, 0.5, 1.0], [2.0, -1.0, 1.0]]:
			for corner: Vector2 in [Vector2(cut[1], a), Vector2(cut[2], a), Vector2(cut[1], b), Vector2(cut[2], a), Vector2(cut[2], b), Vector2(cut[1], b)]:
				st.set_uv(corner)
				st.set_uv2(Vector2(cut[0], 0.0))
				st.add_vertex(Vector3.ZERO)
	return st.commit()


## Metres the drawn light goes at this turn round the axis and this angle from it, both in radians; 0 beside it.
## The same reckoning as in the shader.
func drawn_to(turn: float, angle: float) -> float:
	var out_ := angle / _half if _far.size() == RAYS else 2.0
	if out_ > 1.0:
		return 0.0
	var edge := _between(0, RIM, turn)
	var middle := _between(RIM, MIDDLE, turn)
	return lerpf(_far[RAYS - 1], middle, out_ * 2.0) if out_ < 0.5 else lerpf(middle, edge, out_ * 2.0 - 1.0)


func _between(first: int, count: int, turn: float) -> float:
	var place := fposmod(turn / TAU, 1.0) * count
	var i := int(place) % count
	return lerpf(_far[first + i], _far[first + (i + 1) % count], fposmod(place, 1.0))

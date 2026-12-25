extends Node3D
## Stand-in looks of a kite, made in code. The art role replaces this node: keep the name "Look" in
## kite.tscn and the function `show_flight(model, delta)`, called once a tick after the kite has moved.
## Looks only read the model. The parent already banks and pitches; what is added here is cloth and weight.

const RED := Color(0.80, 0.25, 0.17)
const CREAM := Color(0.97, 0.91, 0.78)
const GOLD := Color(0.93, 0.67, 0.22)
const WOOD := Color(0.33, 0.22, 0.15)
const COAT := Color(0.20, 0.27, 0.38)

const NOSE := Vector3(0.0, 0.0, -1.9)
const TIP := Vector3(3.6, 0.35, 0.75)
const BACK := Vector3(0.0, 0.05, 1.15)
const TAIL_PIECES := 7
const TAIL_STEP := 0.62

var _cloth: Array[ShaderMaterial] = []
var _wings: Array[Node3D] = []
var _tails: Array[Node3D] = []
var _tail_at: Array[Vector3] = []
var _phase := 0.0
var _flutter := 0.0
var _flex := 0.0
var _open := 0.0
# The body swings after the wings like a weight on a spring.
var _swing := 0.0
var _swing_speed := 0.0
var _last_at := Vector3.INF


func _ready() -> void:
	for side: float in [-1.0, 1.0]:
		var wing := Node3D.new()
		add_child(wing)
		_wings.append(wing)
		wing.add_child(_sail(side))
	_rod(NOSE, Vector3(0.0, 0.0, 2.0), 0.045, self)
	_rod(Vector3(-2.1, 0.12, 0.0), Vector3(2.1, 0.12, 0.0), 0.035, self)
	# The pilot hangs below in a frame.
	_rod(Vector3(0.0, 0.0, -0.5), Vector3(-0.5, -1.0, -0.35), 0.03, self)
	_rod(Vector3(0.0, 0.0, -0.5), Vector3(0.5, -1.0, -0.35), 0.03, self)
	_rod(Vector3(-0.5, -1.0, -0.35), Vector3(0.5, -1.0, -0.35), 0.03, self)
	_rod(Vector3(0.0, 0.0, 0.3), Vector3(0.0, -0.62, 0.35), 0.02, self)
	_pilot()
	for side: float in [-1.0, 1.0]:
		for i in TAIL_PIECES:
			_tails.append(_ribbon(i, GOLD if (i + int(side > 0.0)) % 2 == 0 else RED))
			_tail_at.append(Vector3.ZERO)


func show_flight(model: FlightModel, delta: float) -> void:
	_phase += delta
	var slow := clampf(inverse_lerp(20.0, 14.0, model.speed), 0.0, 1.0)
	var fast := clampf(inverse_lerp(38.0, 60.0, model.speed), 0.0, 1.0)
	if model.landed:
		slow = 0.0
	var shaking := 1.0 if model.stalled else slow * 0.45
	_flutter = lerpf(_flutter, shaking, 1.0 - exp(-delta * 14.0))
	var load := model.steer.length() * clampf(model.speed / 30.0, 0.4, 1.4)
	var bend := -0.25 if model.stalled else 0.10 + load * 0.38 + fast * 0.2 + model.spread * 0.3
	_flex = lerpf(_flex, bend, 1.0 - exp(-delta * 11.0))
	for paint: ShaderMaterial in _cloth:
		paint.set_shader_parameter(&"phase", _phase)
		paint.set_shader_parameter(&"flutter", _flutter)
		paint.set_shader_parameter(&"ripple", fast)
		paint.set_shader_parameter(&"flex", _flex)

	# Spread wings turn their fronts up and hold the air.
	_open = lerpf(_open, 1.0 if model.landed else model.spread, 1.0 - exp(-delta * 9.0))
	for wing: Node3D in _wings:
		wing.rotation.x = _open * 0.42
		wing.position.y = _open * 0.25

	var wanted := model.bank
	if model.slipping():
		wanted += model.slip_asked.x * 0.9
	_swing_speed += ((wanted - _swing) * 190.0 - _swing_speed * 16.0) * delta
	_swing += _swing_speed * delta
	rotation.z = -(_swing - model.bank) + _flutter * 0.05 * sin(_phase * 31.0)
	rotation.x = _flutter * 0.04 * sin(_phase * 23.0)
	_pull_tails(model, delta)


## Each piece of ribbon follows the one before it, so the tail draws the path just flown.
func _pull_tails(model: FlightModel, _delta: float) -> void:
	var fresh := _last_at.distance_squared_to(global_position) > 400.0
	_last_at = global_position
	var behind := -model.heading() if model.speed > 0.0 else global_basis.z
	for i in _tails.size():
		var number := i % TAIL_PIECES
		var side := -1.0 if i < TAIL_PIECES else 1.0
		var ahead := global_transform * Vector3(0.12 * side, 0.0, 1.95) if number == 0 else _tail_at[i - 1]
		var at := _tail_at[i]
		if fresh or at.distance_squared_to(ahead) < 0.0001:
			at = ahead + behind * TAIL_STEP
		at += global_basis.x * side * 0.012 + Vector3.DOWN * 0.01
		at += global_basis.y * 0.035 * sin(_phase * 11.0 - number * 1.1 + side)
		at = ahead + (at - ahead).normalized() * TAIL_STEP
		_tail_at[i] = at
		var along := at - ahead
		var up := Vector3.UP if absf(along.normalized().y) < 0.95 else global_basis.z
		_tails[i].global_transform = Transform3D(Basis.looking_at(along, up), (ahead + at) * 0.5)
		if fresh:
			_tails[i].reset_physics_interpolation()


func _sail(side: float) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const ACROSS := 8
	const ALONG := 4
	for a in ACROSS:
		for b in ALONG:
			var corners: Array[Vector2] = [Vector2(a, b), Vector2(a + 1, b), Vector2(a + 1, b + 1), Vector2(a, b), Vector2(a + 1, b + 1), Vector2(a, b + 1)]
			var middle := (a + 0.5) / ACROSS
			var paint := RED
			if middle > 0.62 and middle < 0.8:
				paint = CREAM
			elif b == 0:
				paint = RED.darkened(0.25)
			for corner: Vector2 in corners:
				var uv := Vector2(corner.x / ACROSS, corner.y / ALONG)
				st.set_color(paint)
				st.set_uv(uv)
				st.set_smooth_group(0)
				st.add_vertex(_cloth_point(uv, side))
	st.generate_normals()
	var shown := MeshInstance3D.new()
	shown.mesh = st.commit()
	var cloth := ShaderMaterial.new()
	cloth.shader = preload("res://flight/sail.gdshader")
	shown.material_override = cloth
	shown.custom_aabb = AABB(Vector3(-4.5, -2.5, -3.0), Vector3(9.0, 5.0, 6.0))
	_cloth.append(cloth)
	return shown


## A delta with a hollow back edge and a little belly.
func _cloth_point(uv: Vector2, side: float) -> Vector3:
	var front := NOSE.lerp(TIP, uv.x)
	var end := BACK.lerp(TIP + Vector3(0.0, 0.0, 0.45), uv.x)
	end.z -= 0.32 * sin(uv.x * PI)
	var at := front.lerp(end, uv.y)
	at.y += 0.22 * sin(uv.y * PI) * (1.0 - uv.x)
	at.x *= side
	return at


func _pilot() -> void:
	var body := MeshInstance3D.new()
	var shape := CapsuleMesh.new()
	shape.radius = 0.2
	shape.height = 1.5
	shape.radial_segments = 10
	shape.rings = 3
	body.mesh = shape
	body.material_override = _paint(COAT)
	body.rotation.x = deg_to_rad(82.0)
	body.position = Vector3(0.0, -0.72, 0.35)
	add_child(body)
	var head := MeshInstance3D.new()
	var ball := SphereMesh.new()
	ball.radius = 0.17
	ball.height = 0.34
	ball.radial_segments = 10
	ball.rings = 6
	head.mesh = ball
	head.material_override = _paint(CREAM.darkened(0.12))
	head.position = Vector3(0.0, -0.58, -0.5)
	add_child(head)
	# A scarf in the sail's red ties the pilot to the kite.
	var scarf := MeshInstance3D.new()
	var cloth := BoxMesh.new()
	cloth.size = Vector3(0.3, 0.08, 0.22)
	scarf.mesh = cloth
	scarf.material_override = _paint(RED)
	scarf.position = Vector3(0.0, -0.62, -0.3)
	add_child(scarf)


func _ribbon(number: int, colour: Color) -> Node3D:
	var piece := MeshInstance3D.new()
	var shape := BoxMesh.new()
	var width := 0.2 * (1.0 - 0.07 * number)
	shape.size = Vector3(width, 0.02, TAIL_STEP * 0.96)
	piece.mesh = shape
	piece.material_override = _paint(colour)
	add_child(piece)
	return piece


func _rod(from: Vector3, to: Vector3, thick: float, parent: Node3D) -> void:
	var shown := MeshInstance3D.new()
	var shape := CylinderMesh.new()
	shape.top_radius = thick
	shape.bottom_radius = thick
	shape.height = from.distance_to(to)
	shape.radial_segments = 6
	shape.rings = 0
	shown.mesh = shape
	shown.material_override = _paint(WOOD)
	shown.position = (from + to) * 0.5
	var along := (to - from).normalized()
	shown.basis = Basis(Quaternion(Vector3.UP, along)) if absf(along.y) < 0.999 else Basis.IDENTITY
	parent.add_child(shown)


func _paint(colour: Color) -> StandardMaterial3D:
	var paint := StandardMaterial3D.new()
	paint.albedo_color = colour
	paint.roughness = 1.0
	return paint

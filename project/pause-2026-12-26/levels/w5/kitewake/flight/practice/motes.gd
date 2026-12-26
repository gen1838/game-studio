extends Node3D
## Small things in the practice air that make it visible: seeds rising in the warm column, dust sinking
## in the lee, and streaks that stand still in the world, so that you see how fast you pass them.
## Only looks. Drawn every frame from the camera's drawn place.

const STREAKS := 90
const BOX := Vector3(90.0, 60.0, 130.0)

var column := Vector3.ZERO
var column_top := 330.0
var lee := Vector3.ZERO
var lee_way := Vector3.FORWARD
var lee_size := Vector3.ONE

var _seeds: MultiMesh
var _dust: MultiMesh
var _streaks: MultiMesh
var _streak_paint: StandardMaterial3D
var _seed_from: Array[Vector3] = []
var _dust_from: Array[Vector3] = []
var _streak_from: Array[Vector3] = []
var _time := 0.0


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if DisplayServer.get_name() == "headless":
		set_process(false)
	var chance := Game.random("practice motes")
	var radius := Rules.num("sky.column_radius")
	for i in 240:
		# Angle, distance from the middle, start height.
		_seed_from.append(Vector3(chance.randf() * TAU, radius * sqrt(chance.randf()) * 0.95, chance.randf() * column_top))
	for i in 110:
		_dust_from.append(Vector3(chance.randf_range(-0.5, 0.5), chance.randf(), chance.randf_range(-0.5, 0.5)) * lee_size)
	for i in STREAKS:
		_streak_from.append(Vector3(chance.randf(), chance.randf(), chance.randf()) * BOX)
	_seeds = _many(_star(0.75), _paint(Color(1.0, 0.93, 0.68), 1.0), _seed_from.size())
	_dust = _many(_star(0.5), _paint(Color(0.45, 0.52, 0.66), 0.8), _dust_from.size())
	var line := BoxMesh.new()
	line.size = Vector3(0.035, 0.035, 1.0)
	_streak_paint = _paint(Color(1.0, 1.0, 1.0), 0.0)
	_streaks = _many(line, _streak_paint, STREAKS)


func _process(delta: float) -> void:
	_time += delta
	var eye := get_viewport().get_camera_3d()
	if eye == null:
		return
	var view := eye.get_global_transform_interpolated()
	_draw_seeds(view.basis)
	_draw_streaks(view)


func _draw_seeds(facing: Basis) -> void:
	var lift := Rules.num("sky.column_lift")
	for i in _seed_from.size():
		var from := _seed_from[i]
		var angle := from.x + _time * 0.22 + sin(_time * 0.7 + i) * 0.1
		var high := fposmod(from.z + _time * lift, column_top)
		var size := clampf(minf(high, column_top - high) / 25.0, 0.0, 1.0)
		var at := column + Vector3(cos(angle) * from.y, high, sin(angle) * from.y)
		_seeds.set_instance_transform(i, Transform3D(facing.rotated(facing.z, _time * 0.8 + i).scaled(Vector3.ONE * size), at))
	var sink := Rules.num("sky.lee_sink")
	var side := lee_way.cross(Vector3.UP)
	for i in _dust_from.size():
		var from := _dust_from[i]
		var high := fposmod(from.y - _time * sink, lee_size.y)
		var size := clampf(minf(high, lee_size.y - high) / 15.0, 0.0, 1.0)
		var at := lee + side * from.x + lee_way * from.z + Vector3.UP * (high - lee_size.y * 0.5)
		_dust.set_instance_transform(i, Transform3D(facing.scaled(Vector3.ONE * size), at))


func _draw_streaks(view: Transform3D) -> void:
	var kite := Game.world.player if Game.world != null else null
	if not is_instance_valid(kite):
		return
	var flight: Vector3 = kite.get(&"velocity")
	var speed := flight.length()
	var calm: bool = Options.on("reduce_motion")
	var strength := 0.0 if calm else clampf(inverse_lerp(24.0, 58.0, speed), 0.0, 1.0)
	_streak_paint.albedo_color.a = 0.10 * signf(strength) + 0.45 * strength
	var length := lerpf(0.8, 5.0, strength)
	var along := flight / speed if speed > 1.0 else Vector3.FORWARD
	var turn := Basis.looking_at(along, Vector3.UP if absf(along.y) < 0.95 else Vector3.RIGHT)
	var middle := view.origin + along * BOX.z * 0.35
	var shape := turn * Basis.from_scale(Vector3(1.0, 1.0, length))
	for i in STREAKS:
		var off := (_streak_from[i] - middle).posmodv(BOX) - BOX * 0.5
		# None right at the eye: those would flash over the whole picture.
		var near_eye := (middle + off - view.origin).length() < 7.0
		_streaks.set_instance_transform(i, Transform3D(shape.scaled(Vector3.ZERO) if near_eye or strength <= 0.0 else shape, middle + off))


func _many(mesh: Mesh, paint: Material, count: int) -> MultiMesh:
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = mesh
	many.instance_count = count
	var shown := MultiMeshInstance3D.new()
	shown.multimesh = many
	shown.material_override = paint
	shown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shown.custom_aabb = AABB(Vector3.ONE * -4000.0, Vector3.ONE * 8000.0)
	add_child(shown)
	return many


## A seed with four thin arms, facing the eye.
func _star(size: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 4:
		var way := Vector3(cos(i * PI / 2.0), sin(i * PI / 2.0), 0.0)
		var side := Vector3(-way.y, way.x, 0.0) * size * 0.22
		for at: Vector3 in [way * size, side, -side]:
			st.add_vertex(at)
	return st.commit()


func _paint(colour: Color, alpha: float) -> StandardMaterial3D:
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	paint.albedo_color = Color(colour, alpha)
	if alpha < 1.0:
		paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return paint

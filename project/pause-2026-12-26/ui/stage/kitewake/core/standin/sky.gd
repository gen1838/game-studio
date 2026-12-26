extends Node3D
## Stand-in for sky/sky.tscn: light, three plain islands, one warm column and one cloud bank.
## It also shows what a sky must answer: `setup(flight)` (optional) and `sample_air(position, out)`.

const LAND := 1

var _column := Vector3.ZERO
var _cloud := AABB()


func setup(_flight: Dictionary) -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40.0, 35.0, 0.0)
	# No shadows: Compatibility adds a shadowed light after gamma, which burns bright land out to white.
	add_child(sun)
	var place := WorldEnvironment.new()
	var look := Environment.new()
	look.background_mode = Environment.BG_COLOR
	look.background_color = Color(0.62, 0.78, 0.92)
	look.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	look.ambient_light_color = Color(0.7, 0.78, 0.9)
	look.ambient_light_energy = 0.45
	look.fog_enabled = true
	look.fog_light_color = Color(0.62, 0.78, 0.92)
	look.fog_density = 0.0006
	place.environment = look
	add_child(place)

	var spacing := Rules.num("sky.island_spacing")
	var start := Rules.num("sky.start_height")
	var second := start + Rules.num("sky.second_island_height")
	_island(Vector3(60.0, start - 60.0, -spacing * 0.5))
	_island(Vector3(-40.0, second, -spacing * 1.5))
	_island(Vector3(spacing * 0.8, start, -spacing * 1.8))
	_column = Vector3(0.0, 0.0, -spacing)
	_cloud = AABB(Vector3(spacing * 0.2, start - 20.0, -spacing * 1.7), Vector3(150.0, 80.0, 100.0))
	_block(_cloud.size, _cloud.get_center(), Color(1.0, 1.0, 1.0, 0.6))
	_block(Vector3(spacing * 12.0, 2.0, spacing * 12.0), Vector3(0.0, -1.0, 0.0), Color(0.84, 0.88, 0.93))


func sample_air(at: Vector3, out: Air) -> void:
	if Vector2(at.x - _column.x, at.z - _column.z).length() < Rules.num("sky.column_radius"):
		out.lift = Rules.num("sky.column_lift")
	if _cloud.has_point(at):
		out.cloud = 1.0


func _island(top: Vector3) -> void:
	var size := Vector3(90.0, 40.0, 90.0)
	_block(size, top - Vector3(0.0, size.y * 0.5, 0.0), Color(0.5, 0.43, 0.38), true)
	_block(Vector3(size.x * 1.03, 3.0, size.z * 1.03), top, Color(0.93, 0.92, 0.84), true)
	_block(Vector3(2.0, 40.0, 2.0), top + Vector3(0.0, 20.0, 0.0), Color(0.85, 0.35, 0.2), true)


func _block(size: Vector3, at: Vector3, colour: Color, solid: bool = false) -> void:
	var shown := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	var paint := StandardMaterial3D.new()
	paint.albedo_color = colour
	if colour.a < 1.0:
		paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh.material = paint
	shown.mesh = mesh
	shown.position = at
	add_child(shown)
	if solid:
		var body := StaticBody3D.new()
		body.collision_layer = LAND
		body.collision_mask = 0
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = size
		shape.shape = box
		body.add_child(shape)
		shown.add_child(body)

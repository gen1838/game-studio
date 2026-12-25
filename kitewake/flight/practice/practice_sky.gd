extends Node3D
## Stand-in sky for the first flight only (game-design.md, section 5): three islands 500 m apart, the
## second higher, one warm column with seeds, a sinking lee before the third, a cloud bank, a pole on each
## island and a deck to land on. It offers what every sky offers: `setup(flight)` and `sample_air(at, out)`.
## Plain shapes in code. The environment role's sky takes its place.

const LAND := 1
const RADIUS := 45.0
const DECK_WIDTH := 18.0
const SUN := Vector3(-38.0, 125.0, 0.0)

const GRASS := Color(0.47, 0.62, 0.38)
const RIM := Color(0.95, 0.92, 0.82)
const STONE := Color(0.66, 0.60, 0.56)
const DEEP := Color(0.46, 0.44, 0.50)
const WOOD := Color(0.66, 0.50, 0.35)
const RED := Color(0.80, 0.25, 0.17)
const HAZE := Color(0.80, 0.88, 0.94)
const GOLD := Color(0.98, 0.78, 0.30)

## Ground of each island at its pole.
var grounds: Array[Vector3] = []
var course: PracticeCourse = null
## Middle of the deck's top, and the way from it out over the edge, back towards the second island.
var deck := Vector3.ZERO
var deck_way := Vector3.FORWARD
var column := Vector3.ZERO
var cloud := Vector3.ZERO
var cloud_size := Vector3(105.0, 48.0, 85.0)

var _sea := 0.0
var _lee := Vector3.ZERO
## Across, up and along. Short enough to be crossed twice from the height of the third pole.
var _lee_size := Vector3(110.0, 120.0, 90.0)
var _air := Environment.new()
var _flags: Array[StandardMaterial3D] = []
var _goal := Label.new()
var _chance: RandomNumberGenerator


func setup(flight: Dictionary) -> void:
	_sea = flight.get("sea_level", 0.0)
	_chance = Game.random("practice sky")
	var spacing := Rules.num("sky.island_spacing")
	var first := _sea + Rules.num("sky.start_height") - 30.0
	grounds.append(Vector3(0.0, first, -420.0))
	grounds.append(grounds[0] + _way(40.0) * spacing + Vector3.UP * Rules.num("sky.second_island_height"))
	grounds.append(grounds[1] + _way(-60.0) * spacing)
	grounds[2].y = first + 20.0

	# Beside the straight way, in plain sight: on it, everybody would be lifted without choosing to be.
	column = grounds[0].lerp(grounds[1], 0.45) + _way(-50.0) * (Rules.num("sky.column_radius") + 35.0)
	column.y = _sea
	cloud = grounds[1].lerp(grounds[2], 0.5)
	deck_way = Vector3(grounds[1].x - grounds[2].x, 0.0, grounds[1].z - grounds[2].z).normalized()
	var deck_length := Rules.num("flight.deck_length")
	deck = grounds[2] + deck_way * (RADIUS - 10.0 + deck_length * 0.5) + Vector3.UP * 1.5
	_lee = grounds[2] + deck_way * (RADIUS + deck_length + 15.0 + _lee_size.z * 0.5) + Vector3.UP * 5.0

	_light()
	_cloud_sea()
	for i in grounds.size():
		_island(grounds[i], i)
		_pole(grounds[i])
	_deck(deck_length)
	_bank()
	_column_glow()
	var motes := preload("res://flight/practice/motes.gd").new()
	motes.column = column
	motes.column_top = _column_top() - _sea
	motes.lee = _lee
	motes.lee_way = deck_way
	motes.lee_size = _lee_size
	add_child(motes)
	_words()
	Events.flight_started.connect(func(_flight: String, _seed: int) -> void: _begin())
	_begin()


func sample_air(at: Vector3, out: Air) -> void:
	# Full strength to four fifths of the radius, then fading, so that the edge can be felt.
	var radius := Rules.num("sky.column_radius")
	var off := Vector2(at.x - column.x, at.z - column.z).length() / radius
	var top := _column_top()
	if off < 1.0 and at.y < top:
		out.lift += Rules.num("sky.column_lift") * smoothstep(1.0, 0.8, off) * smoothstep(top, top - 30.0, at.y)
	var from := at - _lee
	var in_lee := smoothstep(0.5, 0.35, absf(from.dot(deck_way)) / _lee_size.z)
	in_lee *= smoothstep(0.5, 0.35, absf(from.dot(deck_way.cross(Vector3.UP))) / _lee_size.x)
	in_lee *= smoothstep(0.5, 0.35, absf(from.y) / _lee_size.y)
	out.lift -= Rules.num("sky.lee_sink") * in_lee
	out.cloud = maxf(smoothstep(1.0, 0.8, ((at - cloud) / cloud_size).length()), smoothstep(_sea + 2.0, _sea - 6.0, at.y))


func _physics_process(_delta: float) -> void:
	var kite := Game.world.player if Game.world != null else null
	if course == null or not is_instance_valid(kite):
		return
	var model: FlightModel = kite.get(&"model")
	if course.update(kite.global_position, model.landed, Game.seconds()) and course.stage <= _flags.size():
		_flags[course.stage - 1].albedo_color = GOLD
	_goal.text = course.text()


func _process(_delta: float) -> void:
	# Inside cloud you see as far as the rules allow, and no further.
	var eye := get_viewport().get_camera_3d()
	if eye == null:
		return
	var here := Air.new()
	sample_air(eye.get_global_transform_interpolated().origin, here)
	_air.fog_density = lerpf(0.0011, 3.0 / Rules.num("sky.cloud_sight"), here.cloud * here.cloud)
	_air.fog_light_color = HAZE.lerp(Color(0.93, 0.95, 0.97), here.cloud)
	_air.fog_sky_affect = lerpf(0.12, 1.0, here.cloud)


func _begin() -> void:
	course = PracticeCourse.new(grounds)
	for paint: StandardMaterial3D in _flags:
		paint.albedo_color = RED


func _column_top() -> float:
	return grounds[1].y + 70.0


## Direction on the compass: 0 is -Z, 90 is +X.
func _way(degrees: float) -> Vector3:
	return Vector3(sin(deg_to_rad(degrees)), 0.0, -cos(deg_to_rad(degrees)))


func _light() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = SUN
	sun.light_color = Color(1.0, 0.95, 0.86)
	sun.light_energy = 0.85
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 320.0
	add_child(sun)
	var paint := ProceduralSkyMaterial.new()
	paint.sky_top_color = Color(0.30, 0.52, 0.78)
	paint.sky_horizon_color = HAZE
	paint.ground_horizon_color = HAZE
	paint.ground_bottom_color = HAZE
	paint.sky_curve = 0.12
	var dome := Sky.new()
	dome.sky_material = paint
	_air.background_mode = Environment.BG_SKY
	_air.sky = dome
	_air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_air.ambient_light_color = Color(0.72, 0.80, 0.92)
	_air.ambient_light_energy = 0.55
	_air.fog_enabled = true
	_air.fog_light_color = HAZE
	_air.fog_density = 0.0011
	var place := WorldEnvironment.new()
	place.environment = _air
	add_child(place)


func _cloud_sea() -> void:
	var noise := FastNoiseLite.new()
	noise.seed = 11
	noise.frequency = 0.004
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const CELLS := 90
	const SIZE := 6000.0
	for x in CELLS + 1:
		for z in CELLS + 1:
			var at := Vector2(x, z) / CELLS * SIZE - Vector2.ONE * SIZE * 0.5
			st.add_vertex(Vector3(at.x, _sea - 12.0 + 16.0 * noise.get_noise_2dv(at), at.y))
	for x in CELLS:
		for z in CELLS:
			var a := x * (CELLS + 1) + z
			for index: int in [a, a + CELLS + 1, a + 1, a + 1, a + CELLS + 1, a + CELLS + 2]:
				st.add_index(index)
	st.generate_normals()
	var top := MeshInstance3D.new()
	top.mesh = st.commit()
	top.material_override = _cloud_paint()
	top.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(top)
	var puffs: Array[Transform3D] = []
	for i in 130:
		var at := Vector3(_chance.randf_range(-1400.0, 1400.0), _sea - 16.0, _chance.randf_range(-2400.0, 700.0))
		var wide := _chance.randf_range(35.0, 110.0)
		puffs.append(Transform3D(Basis.from_scale(Vector3(wide, wide * 0.24, wide * 0.8)), at))
	_puffs(puffs)


func _bank() -> void:
	var puffs: Array[Transform3D] = []
	for i in 26:
		var way := Vector3(_chance.randfn(), _chance.randfn() * 0.8, _chance.randfn()).normalized()
		var size := _chance.randf_range(24.0, 38.0)
		var at := cloud + way * (cloud_size - Vector3(size, size * 0.7, size)) * _chance.randf_range(0.75, 1.0)
		puffs.append(Transform3D(Basis.from_scale(Vector3(size * 1.25, size * 0.75, size * 1.1)), at))
	_puffs(puffs)


func _puffs(where: Array[Transform3D]) -> void:
	var ball := SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	ball.radial_segments = 24
	ball.rings = 12
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = ball
	many.instance_count = where.size()
	for i in where.size():
		many.set_instance_transform(i, where[i])
	var shown := MultiMeshInstance3D.new()
	shown.multimesh = many
	shown.material_override = _cloud_paint()
	shown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shown)


## Grass on top, a pale lip that shows against haze, stone running down to a point.
func _island(ground: Vector3, number: int) -> void:
	const AROUND := 30
	# Share of the radius, height, colour down to the next ring, unevenness.
	var rings: Array[Array] = [
		[0.30, 0.0, GRASS.lightened(0.05), 0.0], [0.62, -0.4, GRASS, 0.3], [0.93, -1.2, RIM, 0.3],
		[1.01, -2.6, RIM, 0.0], [0.97, -7.5, STONE, 0.6], [0.80, -22.0, STONE.darkened(0.12), 3.0],
		[0.55, -46.0, DEEP, 4.0], [0.24, -72.0, DEEP.darkened(0.1), 4.0]]
	var edge: Array[float] = []
	for a in AROUND:
		var angle := TAU * a / AROUND
		edge.append(RADIUS * (1.0 + 0.09 * sin(angle * 3.0 + number * 2.1) + 0.05 * sin(angle * 7.0 + number)))
	var points: Array[PackedVector3Array] = []
	for ring: Array in rings:
		var line := PackedVector3Array()
		for a in AROUND:
			var angle := TAU * a / AROUND
			var rough: float = ring[3]
			var out: float = edge[a] * ring[0] + _chance.randf_range(-rough, rough)
			line.append(Vector3(cos(angle) * out, ring[1] + _chance.randf_range(-rough, rough) * 0.5, sin(angle) * out))
		points.append(line)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for a in AROUND:
		var b := (a + 1) % AROUND
		_triangle(st, Vector3.ZERO, points[0][a], points[0][b], GRASS.lightened(0.05))
		for r in rings.size() - 1:
			_triangle(st, points[r][a], points[r + 1][a], points[r + 1][b], rings[r][2])
			_triangle(st, points[r][a], points[r + 1][b], points[r][b], rings[r][2])
		_triangle(st, points[-1][a], Vector3(0.0, -92.0, 0.0), points[-1][b], DEEP.darkened(0.15))
	st.generate_normals()
	var rock := MeshInstance3D.new()
	rock.mesh = st.commit()
	var paint := _paint(Color.WHITE)
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	rock.material_override = paint
	rock.position = ground
	add_child(rock)
	var shape: ConcavePolygonShape3D = rock.mesh.create_trimesh_shape()
	shape.backface_collision = true
	_solid(rock, shape)
	_trees(ground, number)


func _trees(ground: Vector3, number: int) -> void:
	for i in 11:
		var angle := _chance.randf() * TAU
		var away := _chance.randf_range(18.0, 36.0)
		var at := ground + Vector3(cos(angle) * away, -0.6, sin(angle) * away)
		# Nothing in front of the deck.
		if number == 2 and (at - ground).normalized().dot(deck_way) > 0.6:
			continue
		var tall := _chance.randf_range(4.0, 7.5)
		var crown := CylinderMesh.new()
		crown.top_radius = 0.0
		crown.bottom_radius = tall * 0.3
		crown.height = tall
		crown.radial_segments = 7
		crown.rings = 0
		_shape(crown, at + Vector3.UP * (tall * 0.5 + 1.0), GRASS.darkened(_chance.randf_range(0.18, 0.38)))


func _pole(ground: Vector3) -> void:
	const BANDS := 7
	var tall := PracticeCourse.POLE / BANDS
	for i in BANDS:
		var band := CylinderMesh.new()
		band.top_radius = 0.7
		band.bottom_radius = 0.7
		band.height = tall
		band.radial_segments = 10
		band.rings = 0
		_shape(band, ground + Vector3.UP * tall * (i + 0.5), RED if i % 2 == 0 else RIM)
	var flag := PrismMesh.new()
	flag.size = Vector3(5.0, 11.0, 0.12)
	flag.left_to_right = 0.5
	var cloth := _shape(flag, ground + Vector3.UP * (PracticeCourse.POLE - 2.8) + deck_way * 6.0, RED)
	cloth.basis = Basis(Vector3.UP.cross(deck_way), Vector3.UP, deck_way) * Basis(Vector3.UP, PI / 2.0) * Basis(Vector3.BACK, -PI / 2.0)
	_flags.append(cloth.material_override as StandardMaterial3D)
	var post := CylinderShape3D.new()
	post.radius = 0.8
	post.height = PracticeCourse.POLE
	var stand := Node3D.new()
	stand.position = ground + Vector3.UP * PracticeCourse.POLE * 0.5
	add_child(stand)
	_solid(stand, post)


func _deck(length: float) -> void:
	var turn := Basis.looking_at(deck_way)
	var stand := Node3D.new()
	stand.transform = Transform3D(turn, deck + Vector3.DOWN * 0.6)
	add_child(stand)
	var box := BoxShape3D.new()
	box.size = Vector3(DECK_WIDTH, 1.2, length)
	_solid(stand, box).add_to_group(Kite.DECK)
	# Planks across, alternating a little, so that you see how far it is; a pale edge all round.
	var planks := roundi(length / 5.0)
	for i in planks:
		var plank := BoxMesh.new()
		plank.size = Vector3(DECK_WIDTH - 1.2, 1.2, length / planks)
		_board(plank, turn, Vector3(0.0, -0.6, (i + 0.5) * length / planks - length * 0.5), WOOD if i % 2 == 0 else WOOD.darkened(0.13))
	for side: float in [-1.0, 1.0]:
		var edge := BoxMesh.new()
		edge.size = Vector3(0.6, 1.3, length)
		_board(edge, turn, Vector3(side * (DECK_WIDTH * 0.5 - 0.3), -0.6, 0.0), RIM)
		for i in 4:
			var lamp := BoxMesh.new()
			lamp.size = Vector3(0.45, 1.6, 0.45)
			_board(lamp, turn, Vector3(side * (DECK_WIDTH * 0.5 + 0.35), 0.4, (i / 3.0 - 0.5) * (length - 2.0)), RED)
		var brace := BoxMesh.new()
		brace.size = Vector3(1.0, 1.0, 46.0)
		var under := _board(brace, turn, Vector3(side * 5.0, -13.0, 4.0), WOOD.darkened(0.35))
		under.rotate_object_local(Vector3.RIGHT, 0.55)


func _column_glow() -> void:
	var tube := CylinderMesh.new()
	tube.top_radius = Rules.num("sky.column_radius")
	tube.bottom_radius = tube.top_radius
	tube.height = _column_top() - _sea
	tube.cap_top = false
	tube.cap_bottom = false
	tube.radial_segments = 40
	var glow := MeshInstance3D.new()
	glow.mesh = tube
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://flight/practice/warm_air.gdshader")
	glow.material_override = paint
	glow.position = column + Vector3.UP * tube.height * 0.5
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(glow)


func _words() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_goal.add_theme_color_override(&"font_color", Color(0.10, 0.16, 0.28))
	_goal.add_theme_color_override(&"font_outline_color", Color(1.0, 1.0, 1.0, 0.75))
	_goal.add_theme_constant_override(&"outline_size", 6)
	_goal.add_theme_font_size_override(&"font_size", 24)
	_goal.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_goal.anchor_right = 1.0
	_goal.offset_top = 44.0
	layer.add_child(_goal)


func _triangle(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, colour: Color) -> void:
	for at: Vector3 in [a, b, c]:
		st.set_color(colour)
		st.add_vertex(at)


func _board(mesh: Mesh, turn: Basis, at: Vector3, colour: Color) -> MeshInstance3D:
	var shown := _shape(mesh, deck + turn * at, colour)
	shown.basis = turn
	return shown


func _shape(mesh: Mesh, at: Vector3, colour: Color) -> MeshInstance3D:
	var shown := MeshInstance3D.new()
	shown.mesh = mesh
	shown.material_override = _paint(colour)
	shown.position = at
	add_child(shown)
	return shown


func _solid(parent: Node3D, shape: Shape3D) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = LAND
	body.collision_mask = 0
	var holder := CollisionShape3D.new()
	holder.shape = shape
	body.add_child(holder)
	parent.add_child(body)
	return body


func _cloud_paint() -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://flight/practice/cloud.gdshader")
	paint.set_shader_parameter(&"to_sun", Basis.from_euler(SUN * PI / 180.0).z)
	return paint


func _paint(colour: Color) -> StandardMaterial3D:
	var paint := StandardMaterial3D.new()
	paint.albedo_color = colour
	paint.roughness = 1.0
	paint.metallic_specular = 0.1
	return paint

class_name PlainSky
extends Node3D
## Stand-in sky with every island, deck, column and cloud of a flight at its true place and size, in plain
## shapes. The environment role's sky/sky.tscn takes its place and may read the same file through LaneMap.
## Offers what every sky offers: `setup(flight)` and `sample_air(position, out)`.

const LAND := 1
const HAZE := Color(0.80, 0.88, 0.94)
const RIM := Color(0.95, 0.92, 0.82)
const GRASS := Color(0.47, 0.62, 0.38)
const STONE := Color(0.62, 0.57, 0.54)
const DARK := Color(0.25, 0.24, 0.28)
const WOOD := Color(0.66, 0.50, 0.35)

var map: LaneMap = null

var _sea := 0.0
var _look := Environment.new()
var _seeds: Array[Dictionary] = []
var _shreds: Array[Dictionary] = []


## Until the real sky exists: puts this one in the place of the core's stand-in.
static func put_into(world: World) -> void:
	var old := world.sky
	if old is PlainSky:
		return
	var plain := PlainSky.new()
	plain.name = "PlainSky"
	world.remove_child(old)
	old.queue_free()
	world.sky = plain
	world.add_child(plain)
	plain.setup(world.flight)
	Air.source = plain


func setup(flight: Dictionary) -> void:
	map = LaneMap.new(flight)
	_sea = flight.get("sea_level", 0.0)
	_light(flight.get("time_of_day", 10.0))
	var sea := BoxMesh.new()
	sea.size = Vector3(12000.0, 2.0, 12000.0)
	_show(sea, Vector3(0.0, _sea - 1.0, 1500.0), Color(0.93, 0.95, 0.98))
	var islands := map.islands()
	for id: String in islands:
		_island(islands[id])
	for air: Dictionary in map.air():
		_air_shape(air)


func sample_air(at: Vector3, out: Air) -> void:
	for air: Dictionary in map.air():
		var amount := LaneMap.amount(air, at)
		if amount <= 0.0:
			continue
		if air["kind"] == "cloud":
			out.cloud = maxf(out.cloud, amount)
		else:
			out.lift += LaneMap.lift(air) * amount
	out.cloud = maxf(out.cloud, smoothstep(_sea + 2.0, _sea - 6.0, at.y))


func _process(_delta: float) -> void:
	for seed_cloud: Dictionary in _seeds:
		var many: MultiMesh = seed_cloud["mesh"]
		for i in many.instance_count:
			var high := fmod(i * 37.0 + Game.seconds() * seed_cloud["lift"], seed_cloud["top"] - _sea)
			var angle := i * 2.4 + Game.seconds() * 0.35
			var out: float = seed_cloud["radius"] * (0.25 + 0.65 * fmod(i * 0.618, 1.0))
			many.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(cos(angle) * out, _sea + high, sin(angle) * out)))
	for shreds: Dictionary in _shreds:
		var pieces: MultiMesh = shreds["mesh"]
		var size: Vector3 = shreds["size"]
		for i in pieces.instance_count:
			var down := fposmod(i * 37.0 - Game.seconds() * shreds["speed"], size.y) - size.y * 0.5
			pieces.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3((fmod(i * 0.618, 1.0) - 0.5) * size.x, down, (fmod(i * 0.755, 1.0) - 0.5) * size.z)))
	var eye := get_viewport().get_camera_3d()
	if eye != null:
		var here := Air.new()
		sample_air(eye.get_global_transform_interpolated().origin, here)
		_look.fog_density = lerpf(0.0006, 3.0 / Rules.num("sky.cloud_sight"), here.cloud * here.cloud)
		_look.fog_sky_affect = lerpf(0.1, 1.0, here.cloud)


func _light(hour: float) -> void:
	var sun := DirectionalLight3D.new()
	# Up in the east at 6, over the lane's side at 12, down in the west at 18.
	sun.rotation_degrees = Vector3(-clampf(sin((hour - 6.0) / 12.0 * PI) * 60.0, 6.0, 60.0), 90.0 - (hour - 6.0) * 15.0, 0.0)
	add_child(sun)
	_look.background_mode = Environment.BG_COLOR
	_look.background_color = Color(0.55, 0.74, 0.90)
	_look.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_look.ambient_light_color = Color(0.72, 0.80, 0.92)
	_look.ambient_light_energy = 0.5
	_look.fog_enabled = true
	_look.fog_light_color = HAZE
	_look.fog_density = 0.0006
	var place := WorldEnvironment.new()
	place.environment = _look
	add_child(place)


func _island(island: Dictionary) -> void:
	var colour := DARK if island.get("colour", "") == "dark" else STONE
	if island.has("centre"):
		var top := LaneMap.point(island["centre"])
		var radius: float = island["radius"]
		var depth: float = island["depth"]
		_solid_cone(top, radius, radius * 0.96, 8.0, RIM if colour == STONE else DARK.lightened(0.15))
		_solid_cone(top + Vector3.DOWN * 8.0, radius * 0.96, radius * 0.3, depth - 8.0, colour)
		if colour == STONE:
			_disc(top + Vector3.UP * 0.2, radius * 0.93)
	for hill: Dictionary in island.get("hills", []):
		var foot := LaneMap.point(hill["at"])
		_solid_cone(foot + Vector3.UP * hill["height"], hill["top"], hill["foot"], hill["height"], GRASS.darkened(0.12) if colour == STONE else colour)
	for rock: Dictionary in island.get("rocks", []):
		_solid_box(LaneMap.point(rock["at"]), LaneMap.point(rock["size"]), deg_to_rad(-rock.get("yaw", 0.0)), STONE)
	for called: String in island.get("decks", {}):
		var deck: Dictionary = island["decks"][called]
		var size := Vector3(deck["width"], 2.0, deck["length"])
		var body := _solid_box(LaneMap.point(deck["at"]) + Vector3.DOWN, size, deg_to_rad(-deck.get("yaw", 0.0)), WOOD)
		body.add_to_group(&"deck")


func _air_shape(air: Dictionary) -> void:
	if air["kind"] == "cloud":
		var ball := SphereMesh.new()
		var size := LaneMap.point(air["size"])
		ball.radius = 0.5
		ball.height = 1.0
		_show(ball, LaneMap.point(air["at"]), Color(1.0, 1.0, 1.0, 0.8)).scale = size
	elif air["kind"] == "sink":
		# Falling shreds, so that sinking air can be seen here too.
		var shred := BoxMesh.new()
		shred.size = Vector3(1.2, 9.0, 1.2)
		shred.material = _paint(Color(0.86, 0.90, 0.95))
		var falling := MultiMesh.new()
		falling.transform_format = MultiMesh.TRANSFORM_3D
		falling.mesh = shred
		falling.instance_count = 120
		var there := MultiMeshInstance3D.new()
		there.multimesh = falling
		there.position = LaneMap.point(air["at"])
		add_child(there)
		_shreds.append({"mesh": falling, "size": LaneMap.point(air["size"]) * 0.8, "speed": 10.0})
	elif air["kind"] == "warm":
		var speck := BoxMesh.new()
		speck.size = Vector3.ONE * 0.9
		speck.material = _paint(Color(1.0, 0.86, 0.45))
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		many.mesh = speck
		many.instance_count = int(air.get("seeds", 90))
		var shown := MultiMeshInstance3D.new()
		shown.multimesh = many
		shown.position = Vector3(air["at"][0], 0.0, air["at"][1])
		add_child(shown)
		_seeds.append({"mesh": many, "top": air["top"], "radius": LaneMap.warm_radius(air), "lift": LaneMap.lift(air)})


## A cone or drum hanging down from `top`: `above` and `below` are its radii.
func _solid_cone(top: Vector3, above: float, below: float, high: float, colour: Color) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = above
	mesh.bottom_radius = below
	mesh.height = high
	mesh.radial_segments = 24
	mesh.rings = 0
	var shown := _show(mesh, top + Vector3.DOWN * high * 0.5, colour)
	var points := PackedVector3Array()
	for i in 24:
		var way := Vector3(cos(TAU * i / 24.0), 0.0, sin(TAU * i / 24.0))
		points.append(way * above + Vector3.UP * high * 0.5)
		points.append(way * below + Vector3.DOWN * high * 0.5)
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	_body(shown, shape)


func _solid_box(at: Vector3, size: Vector3, yaw: float, colour: Color) -> StaticBody3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var shown := _show(mesh, at, colour)
	shown.rotation.y = yaw
	var shape := BoxShape3D.new()
	shape.size = size
	return _body(shown, shape)


func _disc(at: Vector3, radius: float) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = 0.3
	_show(mesh, at, GRASS)


func _body(parent: Node3D, shape: Shape3D) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = LAND
	body.collision_mask = 0
	var holder := CollisionShape3D.new()
	holder.shape = shape
	body.add_child(holder)
	parent.add_child(body)
	return body


func _show(mesh: Mesh, at: Vector3, colour: Color) -> MeshInstance3D:
	var shown := MeshInstance3D.new()
	shown.mesh = mesh
	shown.material_override = _paint(colour)
	shown.position = at
	add_child(shown)
	return shown


func _paint(colour: Color) -> StandardMaterial3D:
	var paint := StandardMaterial3D.new()
	paint.albedo_color = colour
	paint.roughness = 1.0
	paint.metallic_specular = 0.1
	if colour.a < 1.0:
		paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	return paint

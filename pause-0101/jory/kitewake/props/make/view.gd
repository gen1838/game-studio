extends Node3D
## Shows props in the game's own light and ink, for pictures on disk. Not part of the game: view.mjs puts it in a private copy.
## `-- --view=/file.json`: {"hour": 8, "things": [{"file": "boiler.glb", "at": [0,0,0], "yaw": 0, "hide": ["needle"], "turn": {"needle": 40}}],
## "ground": true, "shots": [{"file": "/a.png", "from": [..], "to": [..], "fov": 60, "bare": true, "turn": {...}}]}. Metres, Y up.

var light := SkyLight.new()
var camera := Camera3D.new()
var stands: Dictionary[String, Transform3D] = {} # where the first piece of each name stands on the island
var middle := Vector3.ZERO # of the island that is shown
var parts: Dictionary[String, Array] = {}


func _ready() -> void:
	var wish := {}
	for one in OS.get_cmdline_user_args():
		if one.begins_with("--view="):
			wish = JSON.parse_string(FileAccess.get_file_as_string(one.trim_prefix("--view=")))
	add_child(light)
	light.dress()
	light.set_sea(wish.get("sea", -60.0))
	light.set_hour(wish.get("hour", 8.0))
	RenderingServer.global_shader_parameter_set(&"kite_at", Vector4(0, -100000, 0, 0))
	if wish.has("sun_way"): # the way the light goes, as in the approved picture
		for sun: DirectionalLight3D in [light._sun, light._land_sun]:
			sun.look_at_from_position(Vector3.ZERO, _vec(wish["sun_way"]))
	if wish.has("back"):
		var plain := Environment.new()
		plain.background_mode = Environment.BG_COLOR
		plain.background_color = Color(wish["back"])
		camera.environment = plain
	add_child(camera)
	camera.near = 0.25
	camera.far = 5000.0
	camera.make_current()
	if wish.get("ground", false):
		_ground()
	if wish.has("island"):
		_island(wish["island"])
	for thing: Dictionary in wish.get("things", []):
		_thing(thing)
	for at: Array in wish.get("fires", []): # the moving fire of effects, and its light on the stones
		for script: String in ["res://look/effects/fire.gd", "res://props/furnace_glow.gd"]:
			var fire := (load(script) as GDScript).new() as Node3D
			fire.position = _vec(at)
			add_child(fire)
	for count: float in wish.get("tally", []): # what TallyWorks says, to compare with machines.py
		print("at: tally ", count, " ", TallyWorks.turns(count), " ", [0, 1, 2].map(func(i: int) -> int: return TallyWorks.digit(count, i)))
	await get_tree().process_frame
	await get_tree().process_frame
	var empty := _drawn()
	print("empty: %d draw calls, %d triangles" % [empty[0], empty[1]] if wish.get("things", []).is_empty() and not wish.has("island") else "")
	for shot: Dictionary in wish["shots"]:
		_turn(shot.get("turn", {}))
		if shot.has("fire"):
			get_tree().call_group(&"fires", &"be", StringName(shot["fire"]), 0.0)
		SkyLight.tell(&"kw_time", shot.get("time", 0.0))
		camera.fov = shot.get("fov", 60.0)
		var island := middle if shot.get("on_island", false) else Vector3.ZERO
		if shot.has("beside"): # "from" and "to" are seen from this piece of the island, in its own axes
			var on: Transform3D = stands[shot["beside"]].orthonormalized()
			camera.look_at_from_position(on * _vec(shot["from"]), on * _vec(shot["to"]))
		else:
			camera.look_at_from_position(island + _vec(shot["from"]), island + _vec(shot["to"]))
		light.follow(camera.position)
		for i in 4:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(shot["file"])
		print("%s: %d draw calls, %d triangles in the whole picture" % [shot["file"].get_file(), _drawn()[0], _drawn()[1]])
	get_tree().quit()


func _drawn() -> Array[int]:
	return [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)]


func _vec(from: Array) -> Vector3:
	return Vector3(from[0], from[1], from[2])


## turn: degrees round the glTF Z axis of a part, as `spin` in sky/pieces.json does it.
func _turn(turn: Dictionary) -> void:
	for called: String in turn:
		for one: MeshInstance3D in parts.get(called, []):
			one.basis = Basis(Vector3.BACK, deg_to_rad(turn[called]))


func _thing(thing: Dictionary) -> void:
	var root := (load("res://props/" + thing["file"]) as PackedScene).instantiate() as Node3D
	root.position = _vec(thing.get("at", [0, 0, 0]))
	root.rotation_degrees = Vector3(thing.get("pitch", 0.0), thing.get("yaw", 0.0), thing.get("roll", 0.0))
	root.scale = Vector3.ONE * float(thing.get("size", 1.0))
	add_child(root)
	var skin := {}
	for called: String in thing.get("skin", {}):
		skin[called] = Color(thing["skin"][called])
	var nodes := root.find_children("*", "MeshInstance3D", true, false)
	if root is MeshInstance3D:
		nodes.append(root)
	for node: MeshInstance3D in nodes:
		if str(node.name).begins_with("far_") != thing.get("far", false) or str(node.name) in thing.get("hide", []):
			node.queue_free()
			continue
		node.mesh = AnimeLook.painted(node.mesh, skin)
		for move: String in ["spin", "ticks", "breath", "swing", "wave"]:
			for i in node.mesh.get_surface_count() if thing.has(move) else 0:
				(node.mesh.surface_get_material(i) as ShaderMaterial).set_shader_parameter(move, thing[move])
		node.layers = SkyLight.LAND_LAYER
		if not parts.has(str(node.name)):
			parts[str(node.name)] = []
		parts[str(node.name)].append(node)
	_turn(thing.get("turn", {}))


func _ground() -> void:
	var sheet := PlaneMesh.new()
	sheet.size = Vector2(60, 60)
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color("#aeb769")
	sheet.material = paint
	var shown := MeshInstance3D.new()
	shown.mesh = AnimeLook.painted(sheet)
	shown.layers = SkyLight.LAND_LAYER
	add_child(shown)


## A finished island of the map, at its place. "swap": {"wheel": {"as": "wheel_copper", "file": .., "spin": ..,
## "on": "harbour_winch", "at": [[x, y, z], ..]}} shows another model for a thing, at places given from another thing.
## Only in this copy: sky/pieces.json stays as it is. What a kite can hit is not changed.
func _island(wish: Dictionary) -> void:
	var map: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://flights/map.json"))
	map["islands"].merge(JSON.parse_string(FileAccess.get_file_as_string("res://flights/the_crack.json"))["new_islands"])
	var place: Dictionary = map["islands"][wish["id"]]
	var list: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://sky/pieces.json"))
	SkyPieces.use_list(list)
	var baked := SkyIsland.finished(wish["id"], place)
	for part: String in baked.loose:
		for one: String in ["things", "cloth"]:
			for from: Object in [baked, load("res://sky/baked/soft_jory_ledge.res")]:
				var mesh: ArrayMesh = from.loose[part][one]
				print("at: ", part, " ", one, " ", mesh.surface_get_array_len(0) / 3 if mesh else 0, " triangles ", mesh.get_aabb() if mesh else "")
	var swap: Dictionary = wish.get("swap", {})
	for called: String in swap:
		var one: Dictionary = swap[called]
		var about: Dictionary = list.get(called, {}).duplicate(true)
		about.merge({"file": "res://props/" + one["file"], "spin": one.get("spin", 0.0)}, true)
		list[one["as"]] = about
		var places: Array[Transform3D] = []
		for on: Transform3D in baked.pieces[one["on"]]:
			for at: Array in one["at"]:
				places.append(on * Transform3D(Basis.IDENTITY, _vec(at)))
		baked.pieces.erase(called)
		baked.pieces[one["as"]] = places
	# "add": {"wind_flag": {"file": .., "wave": .., "at": [[x, z, yaw, size], ..], "up": m}} puts new things on it, and
	# takes away what the stand-in drew there: "clear": [m round it, m round it for cloth].
	var add: Dictionary = wish.get("add", {})
	for called: String in add:
		var one: Dictionary = add[called]
		var places: Array[Transform3D] = []
		for at: Array in one["at"]:
			var foot := Vector2(at[0], at[1])
			if one.has("clear"):
				baked.things = _without(baked.things, foot, one["clear"][0])
				baked.cloth = _without(baked.cloth, foot, one["clear"][1])
				grounds[foot] = low
			places.append(Transform3D(Basis(Vector3.UP, at[2]) * Basis.from_scale(Vector3.ONE * float(at[3])), Vector3(at[0], grounds[foot] + float(one.get("up", 0.0)) * float(at[3]), at[1])))
		if one.has("on"):
			for on: Transform3D in baked.pieces[one["on"]]:
				for at: Array in one["steps"]:
					places.append(on.orthonormalized() * Transform3D(Basis.IDENTITY, _vec(at)))
		list[called] = {"file": "res://props/" + one["file"], "wave": one.get("wave", 0.0), "size": [1, 1, 1], "solid": false}
		baked.pieces[called] = places
	middle = IslandMaker.middle(place)
	SkyPieces.use_list(list)
	for called: String in baked.pieces:
		stands[called] = Transform3D(Basis.IDENTITY, middle) * baked.pieces[called][0]
	add_child(SkyIsland.make(wish["id"], place, true))


var grounds: Dictionary[Vector2, float] = {}
var low := 0.0

## The mesh without its triangles that lie wholly within `wide` of a place on the ground. `low`: how deep they went.
func _without(mesh: ArrayMesh, foot: Vector2, wide: float) -> ArrayMesh:
	var from := mesh.surface_get_arrays(0)
	var points: PackedVector3Array = from[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = from[Mesh.ARRAY_NORMAL]
	var colours: PackedColorArray = from[Mesh.ARRAY_COLOR]
	var bag := SkyKit.Bag.new()
	var least := INF
	for i in range(0, points.size(), 3):
		if range(i, i + 3).all(func(k: int) -> bool: return Vector2(points[k].x, points[k].z).distance_to(foot) < wide):
			least = minf(least, minf(points[i].y, minf(points[i + 1].y, points[i + 2].y)))
			continue
		for k in range(i, i + 3):
			bag.v.append(points[k])
			bag.n.append(normals[k])
			bag.c.append(colours[k])
	if least < INF and wide < 3.0:
		low = least
	return bag.mesh()

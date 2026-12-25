extends Node3D
## Shows props in the game's own light and ink, for pictures on disk. Not part of the game: view.mjs puts it in a private copy.
## `-- --view=/file.json`: {"hour": 8, "things": [{"file": "boiler.glb", "at": [0,0,0], "yaw": 0, "hide": ["needle"], "turn": {"needle": 40}}],
## "ground": true, "shots": [{"file": "/a.png", "from": [..], "to": [..], "fov": 60, "bare": true, "turn": {...}}]}. Metres, Y up.

var light := SkyLight.new()
var camera := Camera3D.new()
var parts: Dictionary[String, Array] = {}


func _ready() -> void:
	var wish := {}
	for one in OS.get_cmdline_user_args():
		if one.begins_with("--view="):
			wish = JSON.parse_string(FileAccess.get_file_as_string(one.trim_prefix("--view=")))
	add_child(light)
	light.dress()
	light.set_sea(-60.0)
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
	await get_tree().process_frame
	await get_tree().process_frame
	var empty := _drawn()
	print("empty: %d draw calls, %d triangles" % [empty[0], empty[1]] if wish.get("things", []).is_empty() and not wish.has("island") else "")
	for shot: Dictionary in wish["shots"]:
		_turn(shot.get("turn", {}))
		camera.fov = shot.get("fov", 60.0)
		camera.look_at_from_position(_vec(shot["from"]), _vec(shot["to"]))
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
	root.rotation_degrees.y = thing.get("yaw", 0.0)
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
		node.layers = SkyLight.LAND_LAYER
		if not thing.get("far", false):
			AnimeLook.dress(node)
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
	var place: Dictionary = map["islands"][wish["id"]]
	var list: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://sky/pieces.json"))
	SkyPieces.use_list(list)
	var baked := SkyIsland.finished(wish["id"], place)
	print("placed: ", baked.pieces.keys())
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
	SkyPieces.use_list(list)
	for on: Transform3D in baked.pieces["harbour_winch"]:
		print("harbour winch at ", IslandMaker.middle(place) + on.origin, " looks along ", on.basis.z)
	add_child(SkyIsland.make(wish["id"], place, true))

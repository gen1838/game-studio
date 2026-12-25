class_name SkyPieces
extends RefCounted
## Every built thing by name, from sky/pieces.json. If the model's file exists it is used; until then a plain
## stand-in is drawn at the same place and size. Things of one name on one island are one draw call for each
## material of the model.

const LIST := "res://sky/pieces.json"

static var _list: Dictionary = {}
## name -> [{"mesh", "at"}], empty when there is no model.
static var _models: Dictionary[String, Array] = {}


static func about(called: String) -> Dictionary:
	if _list.is_empty():
		_list = IslandMaker.read(LIST)
	return _list.get(called, {})


## For checks: use this list instead of the file's.
static func use_list(list: Dictionary) -> void:
	_list = list
	_models.clear()


static func names() -> Array:
	about("")
	return _list.keys().filter(func(called: String) -> bool: return called != "about")


## What a finished island was made with: size, boxes, steam and parts of a thing, but not its looks.
static func measure(called: String) -> String:
	var one := about(called)
	return JSON.stringify([one.get("size"), one.get("solid"), one.get("boxes"), one.get("vents"), one.get("parts")])


static func has_model(called: String) -> bool:
	return not _model(called).is_empty()


## Nodes that show `places` of one kind. skin: the island's colours for wall, roof and trim. steam: 0 to 1, how
## fast wheels turn. Clockwork asks for no steam.
static func show(called: String, places: Array, skin: Dictionary, alive: bool, steam := 1.0) -> Array[MultiMeshInstance3D]:
	var parts := _model(called)
	var plain := parts.is_empty()
	if plain:
		parts = [{"mesh": stand_in(called, skin, alive), "at": Transform3D.IDENTITY}]
	var shown: Array[MultiMeshInstance3D] = []
	for part: Dictionary in parts:
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		many.use_colors = true
		many.mesh = part["mesh"] if plain else _painted(part["mesh"], skin)
		many.instance_count = places.size()
		for i in places.size():
			many.set_instance_transform(i, places[i] * part["at"])
			# No two houses are washed in quite the same white.
			var tone := 0.93 + 0.1 * fposmod(i * 0.618, 1.0)
			many.set_instance_color(i, Color(tone, tone, tone * (0.97 + 0.06 * fposmod(i * 0.382, 1.0))))
		var node := MultiMeshInstance3D.new()
		node.name = called
		node.multimesh = many
		var spin: float = about(called).get("spin", 0.0)
		if not about(called).get("clockwork", false):
			spin *= steam if alive else 0.0
		if plain:
			node.material_override = SkyLight.paint("paint", "" if spin == 0.0 and not about(called).has("breath") else "%s %.3f %.1f" % [called, steam, float(alive)])
		for i in (1 if plain else many.mesh.get_surface_count()):
			var paint := (node.material_override if plain else many.mesh.surface_get_material(i)) as ShaderMaterial
			paint.set_shader_parameter("spin", spin)
			paint.set_shader_parameter("breath", about(called).get("breath", 0.0) * steam if alive else 0.0)
			paint.set_shader_parameter("ticks", about(called).get("ticks", 0.0))
		var far: float = about(called).get("far", 0.0)
		if far > 0.0:
			node.visibility_range_end = far
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if called == "rim_stone" else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		shown.append(node)
	return shown


## A plain shape of the right size, until the owner has chosen a style and the model is there.
static func stand_in(called: String, skin: Dictionary, alive: bool) -> ArrayMesh:
	var kit := SkyKit.new()
	kit.r.seed = called.hash()
	kit.wall = skin.get("wall", kit.wall)
	kit.roof = skin.get("roof", kit.roof)
	kit.trim = skin.get("trim", kit.trim)
	var wood := SkyKit.WOOD if alive else SkyKit.WOOD.lerp(Color(0.5, 0.48, 0.47), 0.6)
	if not alive:
		kit.go_cold()
	var here := Transform3D.IDENTITY
	match called:
		"house_small":
			kit.house(here, 7.0, 6.6, 5.6, kit.wall, kit.roof, kit.trim, 0.0, 8.0)
		"house_tall":
			kit.house(here, 7.0, 6.6, 8.4, kit.wall, kit.roof, kit.trim, 0.0, 8.0)
			kit.boiler(kit.at(Vector3(-4.3, 0.3, -0.6)), 1.15)
			kit.pipe([Vector3(-4.3, 3.6, -0.6), Vector3(-4.3, 7.2, -0.6), Vector3(-2.6, 7.2, -0.6)], 0.24, kit.copper)
		"house_stilts":
			kit.house(here, 6.6, 6.0, 6.0, kit.wall, kit.roof, kit.trim, 0.0, 0.8)
			kit.box(kit.at(Vector3(0.0, -1.0, 1.2)), Vector3(9.5, 0.5, 8.5), wood)
			for side: float in [-3.6, 3.6]:
				kit.beam(Vector3(side, -0.8, 4.8), Vector3(side * 0.7, -10.0, -4.0), 0.5, wood)
		"hall":
			kit.house(here, 24.0, 38.0, 14.0, kit.wall, kit.roof, kit.trim, 0.0, 8.0)
		"tower":
			kit.rod(Vector3(0.0, -6.0, 0.0), Vector3(0.0, 30.0, 0.0), 9.0, 6.4, kit.wall, 12)
			kit.rod(Vector3(0.0, 30.0, 0.0), Vector3(0.0, 38.0, 0.0), 8.0, 1.6, kit.copper, 12)
			kit.rod(Vector3(0.0, 37.0, 0.0), Vector3(0.0, 40.0, 0.0), 1.7, 1.7, kit.brass, 8)
			for y: float in [8.0, 19.0, 29.0]:
				kit.rod(Vector3(0.0, y, 0.0), Vector3(0.0, y + 0.9, 0.0), lerpf(8.7, 7.0, y / 30.0), lerpf(8.6, 6.9, y / 30.0), kit.brass, 12)
		"deck":
			kit.deck(60.0, 30.0)
		"bell_frame":
			kit.bell_frame(here, 10.0, false, wood)
		"bell":
			kit.bell_at(here, 4.0)
		"stair_step":
			var stone := Color(0.84, 0.77, 0.66)
			kit.box(kit.at(Vector3(0.0, -6.0, -2.2)), Vector3(0.5, 5.72, 5.6), stone)
			kit.box(kit.at(Vector3(0.0, -0.28, -2.2)), Vector3(0.5, 0.3, 5.9), SkyKit.LIME)
			kit.box(kit.at(Vector3(0.0, -0.4, 0.85)), Vector3(0.5, 1.05, 0.42), SkyKit.LIME)
		"rim_stone":
			kit.box(here, Vector3(3.6, 1.9, 1.6), SkyKit.LIME, 0.93)
		"hive":
			kit.hive(here, kit.trim)
		"crane":
			kit.crane(here, 9.0)
		"wheel", "hoist_wheel":
			kit.gear(7.0, 1.1, 14, kit.copper)
		"small_wheel", "small_wheel_still":
			kit.gear(3.4, 0.9, 10, kit.brass, 5)
		"harbour_winch":
			for x: float in [-1.6, 1.6]:
				kit.beam(Vector3(x * 3.2, -8.0, -1.8), Vector3(x * 0.5, 8.6, -1.8), 0.7, wood)
			kit.beam(Vector3(-3.2, 2.0, -1.8), Vector3(3.2, 2.0, -1.8), 0.5, wood)
			kit.rod(Vector3(0.0, 8.0, -2.6), Vector3(0.0, 8.0, 0.8), 0.6, 0.6, kit.brass)
			kit.boiler(kit.at(Vector3(-11.5, 0.0, -1.5)), 2.0)
			kit.pipe([Vector3(-9.6, 2.4, -1.5), Vector3(-6.0, 2.4, -1.5), Vector3(-6.0, 0.6, -1.5), Vector3(-2.0, 0.6, -1.5)], 0.32, kit.copper)
		"hoist_house": # the cable leaves at 13 m, towards -Z
			kit.house(here, 11.0, 9.0, 9.0, kit.wall, kit.roof, kit.trim, 0.0, 9.0)
			kit.boiler(kit.at(Vector3(9.5, 0.0, 0.0)), 3.0)
			kit.pipe([Vector3(7.0, 5.0, 0.0), Vector3(5.0, 5.0, 0.0), Vector3(5.0, 9.0, 0.0)], 0.45, kit.copper)
			for x: float in [-2.6, 2.6]:
				kit.beam(Vector3(x, 0.0, -5.2), Vector3(x * 0.5, 14.2, -5.2), 0.7, wood)
		"hoist_head":
			for x: float in [-3.0, 3.0]:
				kit.beam(Vector3(x, -4.0, 0.0), Vector3(x * 0.5, 8.0, 0.0), 0.7, wood)
			kit.beam(Vector3(-2.6, 7.6, 0.0), Vector3(2.6, 7.6, 0.0), 0.7, wood)
		"belt_house":
			kit.house(kit.at(Vector3(-9.0, 0.0, -9.0)), 12.0, 10.0, 7.0, kit.wall, kit.roof, kit.trim, 0.0, 8.0)
			kit.boiler(kit.at(Vector3(-19.5, 0.0, -8.0)), 3.0)
			kit.pipe([Vector3(-17.0, 5.0, -8.0), Vector3(-13.0, 5.0, -8.0)], 0.45, kit.copper)
			for x: float in [-3.0, 3.0]:
				kit.beam(Vector3(x, -4.0, -1.6), Vector3(x * 0.4, 9.0, -1.6), 0.7, wood)
		"potter_wheel": # a disc of clay on wood; the pale marks show that it turns
			kit.rod(Vector3(0.0, 0.0, -0.45), Vector3(0.0, 0.0, 0.45), 3.5, 3.5, wood.lightened(0.15), 14)
			kit.rod(Vector3(0.0, 0.0, 0.45), Vector3(0.0, 0.0, 2.6), 1.5, 0.9, Color(0.8, 0.42, 0.26), 9)
			for i in 3:
				var way := Vector3(cos(TAU * i / 3.0), sin(TAU * i / 3.0), 0.0)
				kit.beam(way * 1.7 + Vector3(0.0, 0.0, 0.5), way * 3.4 + Vector3(0.0, 0.0, 0.5), 0.5, SkyKit.LIME)
		"furnace": # Ladle's: a stone oven with a copper throat, always lit
			kit.rod(Vector3(0.0, -8.0, 0.0), Vector3(0.0, 9.0, 0.0), 8.5, 6.4, SkyKit.STONE, 14)
			kit.rod(Vector3(0.0, 9.0, 0.0), Vector3(0.0, 14.0, 0.0), 6.6, 2.6, kit.copper, 14)
			kit.rod(Vector3(0.0, 14.0, 0.0), Vector3(0.0, 27.0, 0.0), 2.6, 2.0, kit.copper, 12)
			for y: float in [8.6, 14.0, 20.0, 26.4]:
				kit.rod(Vector3(0.0, y, 0.0), Vector3(0.0, y + 0.8, 0.0), 6.9 if y < 9.0 else 2.9, 6.9 if y < 9.0 else 2.9, kit.brass, 14)
			kit.box(kit.at(Vector3(0.0, 0.0, 7.2)), Vector3(5.0, 5.4, 1.6), SkyKit.LAMP if alive else SkyKit.GLASS)
			kit.box(kit.at(Vector3(0.0, 5.4, 7.3)), Vector3(7.0, 1.2, 2.4), kit.brass)
			kit.pipe([Vector3(-6.5, 3.4, 0.0), Vector3(-13.0, 3.4, 0.0)], 1.3, kit.copper)
		"bellows": # leather lungs as big as a house, which breathe
			var leather := Color(0.45, 0.25, 0.16)
			for i in 6:
				kit.box(kit.at(Vector3(0.0, 1.5 + i * 1.5, 0.0)), Vector3(9.0, 0.75, 14.0), leather if i % 2 else leather.lightened(0.12), 1.18)
				kit.box(kit.at(Vector3(0.0, 2.25 + i * 1.5, 0.0)), Vector3(10.6, 0.75, 16.5), leather.darkened(0.12), 0.85)
			kit.box(kit.at(Vector3(0.0, 10.5, 0.0)), Vector3(11.5, 1.0, 17.0), wood)
			kit.box(kit.at(Vector3(0.0, 11.5, 0.0)), Vector3(1.2, 0.8, 17.6), kit.brass)
			kit.box(kit.at(Vector3(0.0, -4.0, 0.0)), Vector3(11.5, 5.5, 17.0), wood)
		"handle_bell": # Ladle's own, at the end of its handle. The great bell of the story is cast in flights 19 and 20
			kit.bell_at(here, 7.0)
		"clock": # wound and polished by one man: the only bright metal on a left island
			for x: float in [-1.0, 1.0]:
				for z: float in [-1.0, 1.0]:
					kit.beam(Vector3(x * 5.0, -7.0, z * 4.0), Vector3(x * 3.2, 15.0, z * 1.6), 0.8, wood)
			kit.beam(Vector3(-4.4, 5.0, 2.6), Vector3(4.4, 5.0, 2.6), 0.6, wood)
			kit.rod(Vector3(0.0, 18.0, -1.6), Vector3(0.0, 18.0, 1.9), 7.6, 7.6, SkyKit.BRASS, 24)
			kit.rod(Vector3(0.0, 18.0, 1.9), Vector3(0.0, 18.0, 2.1), 6.6, 6.6, SkyKit.LIME, 24)
			for i in 12:
				var way := Vector3(sin(TAU * i / 12.0), cos(TAU * i / 12.0), 0.0)
				kit.beam(Vector3(0.0, 18.0, 2.2) + way * (4.7 if i % 3 == 0 else 5.4), Vector3(0.0, 18.0, 2.2) + way * 6.2, 0.7 if i % 3 == 0 else 0.4, Color(0.16, 0.13, 0.2))
			kit.beam(Vector3(0.0, 18.0, 2.4), Vector3(-2.4, 20.2, 2.4), 0.7, Color(0.16, 0.13, 0.2))
			kit.box(kit.at(Vector3(0.0, 25.4, 0.0)), Vector3(10.0, 1.2, 6.0), kit.roof, 0.4)
		"clock_hand":
			kit.beam(Vector3(0.0, 1.2, 0.0), Vector3(0.0, -5.6, 0.0), 0.5, Color(0.16, 0.13, 0.2))
			kit.rod(Vector3(0.0, 0.0, -0.4), Vector3(0.0, 0.0, 0.5), 0.8, 0.8, SkyKit.BRASS, 8)
		_:
			push_error("SkyPieces: nothing is called \"%s\" in %s" % [called, LIST])
	return kit.s.mesh()


static func _model(called: String) -> Array:
	if not _models.has(called):
		_models[called] = _read_model(about(called).get("file", ""))
	return _models[called]


static func _read_model(path: String) -> Array:
	var root: Node = null
	if ResourceLoader.exists(path):
		var scene := load(path) as PackedScene
		root = scene.instantiate() if scene != null else null
	elif path.begins_with("user://") and FileAccess.file_exists(path): # a file no editor has imported, for checks
		var reader := GLTFDocument.new()
		var state := GLTFState.new()
		if reader.append_from_file(path, state) == OK:
			root = reader.generate_scene(state)
	var parts := []
	if root == null:
		return parts
	var nodes := root.find_children("*", "MeshInstance3D", true, false)
	if root is MeshInstance3D:
		nodes.append(root)
	for node: MeshInstance3D in nodes:
		var at := node.transform
		var above := node.get_parent()
		while above is Node3D:
			at = (above as Node3D).transform * at
			above = above.get_parent()
		parts.append({"mesh": node.mesh, "at": at})
	root.free()
	return parts


## The model with the world's light and haze, and the island's colours where a material asks for them.
static func _painted(mesh: Mesh, skin: Dictionary) -> Mesh:
	var painted := mesh.duplicate() as Mesh
	for i in painted.get_surface_count():
		var old := painted.surface_get_material(i) as BaseMaterial3D
		var paint := SkyLight.paint("piece").duplicate() as ShaderMaterial
		if old != null:
			paint.set_shader_parameter("tint", skin.get(old.resource_name, old.albedo_color))
			if old.albedo_texture != null:
				paint.set_shader_parameter("picture", old.albedo_texture)
			if old.emission_enabled:
				paint.set_shader_parameter("glow", 1.2)
		painted.surface_set_material(i, paint)
	return painted

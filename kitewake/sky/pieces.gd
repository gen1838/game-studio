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


static func has_model(called: String) -> bool:
	return not _model(called).is_empty()


## Nodes that show `places` of one kind. skin: the island's colours for wall, roof and trim.
static func show(called: String, places: Array, skin: Dictionary, alive: bool) -> Array[MultiMeshInstance3D]:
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
		if plain:
			node.material_override = SkyLight.paint("paint")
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
	var here := Transform3D.IDENTITY
	match called:
		"house_small":
			kit.house(here, 7.0, 6.6, 5.6, kit.wall, kit.roof, kit.trim, 0.0, 8.0)
		"house_tall":
			kit.house(here, 7.0, 6.6, 8.4, kit.wall, kit.roof, kit.trim, 0.0, 8.0)
		"house_stilts":
			kit.house(here, 6.6, 6.0, 6.0, kit.wall, kit.roof, kit.trim, 0.0, 0.8)
			kit.box(kit.at(Vector3(0.0, -1.0, 1.2)), Vector3(9.5, 0.5, 8.5), wood)
			for side: float in [-3.6, 3.6]:
				kit.beam(Vector3(side, -0.8, 4.8), Vector3(side * 0.7, -10.0, -4.0), 0.5, wood)
		"hall":
			kit.house(here, 24.0, 38.0, 14.0, kit.wall, kit.roof, kit.trim, 0.0, 8.0)
		"tower":
			kit.rod(Vector3(0.0, -6.0, 0.0), Vector3(0.0, 30.0, 0.0), 9.0, 6.4, kit.wall, 12)
			kit.rod(Vector3(0.0, 30.0, 0.0), Vector3(0.0, 40.0, 0.0), 8.0, 0.4, kit.roof, 12)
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

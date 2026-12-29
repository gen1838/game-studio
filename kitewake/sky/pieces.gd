class_name SkyPieces
extends RefCounted
## Every built thing by name, from sky/pieces.json. If the model's file exists it is used; until then a plain
## stand-in is drawn at the same place and size. Things of one name on one island are one draw call for each
## material of the model.

const LIST := "res://sky/pieces.json"

## So many of a kind are still single things, which join() may put together.
const SINGLE := 6
## Metres between the middles of the groups that are joined for near and far.
const CELL := 40.0
## The ink of plants ends here, as they are many. Then sky/shaders/paint.gdshader darkens their own colour instead.
const PLANT_INK := 65.0
## What is smaller than a man shows its near model and its ink up to here, and a rim stone its ink.
const SMALL := 2.2
const SMALL_REACH := 100.0
const THINGS_FAR := 1300.0
const MOVING := ["spin", "breath", "swing", "wave"]

## True while an island's things for the new look are made: the files called "new" in the list where there are some, no
## ink, near models up to look/soft's shorter distance.
static var fresh := false
const FRESH_FAR := 55.0

static var _list: Dictionary = {}
## name -> [{"mesh", "at", "far"}], empty when there is no model.
static var _models: Dictionary[String, Array] = {}
## What is in a picture -> the first one read with it. See _share_pictures().
static var _shared: Dictionary[String, Texture2D] = {}
## Models made ready for one island's colours: [mesh, ink].
static var _looks: Dictionary[String, Dictionary] = {}
## The paints of join_far(), for a sun without shadows.
static var _summed: Dictionary[String, ShaderMaterial] = {}


static func about(called: String) -> Dictionary:
	if _list.is_empty():
		_list = IslandMaker.read(LIST)
	return _list.get(called, {})


## For checks: use this list instead of the file's.
static func use_list(list: Dictionary) -> void:
	_list = list
	_models.clear()
	_looks.clear()


static func names() -> Array:
	about("")
	return _list.keys().filter(func(called: String) -> bool: return called != "about")


## What a finished island was made with: size, boxes, steam and parts of a thing, but not its looks.
static func measure(called: String) -> String:
	var one := about(called)
	return JSON.stringify([one.get("size"), one.get("solid"), one.get("boxes"), one.get("vents"), one.get("parts"), grown(called)])


static func has_model(called: String) -> bool:
	return not _model(called).is_empty()


## Plants, rim stones and everything else that keeps still and names no model file in pieces.json look the same from near and far. The bake pours them
## into the island's own mesh, so that they cost no draw of their own, and only their ink, if any, is shown here.
static func grown(called: String) -> bool:
	return not about(called).is_empty() and not about(called).has("file") and not _moves(called)


static func _moves(called: String) -> bool:
	return MOVING.any(func(move: String) -> bool: return float(about(called).get(move, 0.0)) != 0.0)


## Metres up to which a thing shows its near model and its ink.
static func _reach(called: String) -> float:
	var size: Array = about(called).get("size", [SMALL])
	if about(called).has("reach"):
		return about(called)["reach"]
	if grown(called) and called != "rim_stone":
		return PLANT_INK
	return SMALL_REACH if called == "rim_stone" or size.max() < SMALL or about(called).get("inside", false) else SkyNearFar.FAR


## Nodes that show `places` of one kind. skin: the island's colours for wall, roof and trim. steam: 0 to 1, how
## fast wheels turn. Clockwork asks for no steam.
static func show(called: String, places: Array, skin: Dictionary, alive: bool, steam := 1.0) -> Array[MultiMeshInstance3D]:
	var model := _model(called)
	var one := about(called)
	var spin: float = one.get("spin", 0.0)
	if not one.get("clockwork", false):
		spin *= steam if alive else 0.0
	var moves := {"spin": spin, "breath": AnimeLook.calm(one.get("breath", 0.0)) * steam if alive else 0.0, "ticks": one.get("ticks", 0.0),
			"wave": AnimeLook.calm(one.get("wave", 0.0)) if alive else 0.0, "swing": AnimeLook.calm(one.get("swing", 0.0)) * (1.0 if one.get("clockwork", false) else steam if alive else 0.0)}
	var tones: PackedColorArray = []
	for i in places.size():
		tones.append(_tone(i))
	var shown: Array[MultiMeshInstance3D] = []
	if model.is_empty() and grown(called):
		return shown
	if model.is_empty():
		var node := _crowd(called, stand_in(called, skin, alive), places, Transform3D.IDENTITY, tones)
		var still: bool = spin == 0.0 and not one.has("breath")
		var paint := SkyLight.paint("paint", "" if still else "%s %.3f %.1f" % [called, steam, float(alive)]) as ShaderMaterial
		for move: String in moves:
			paint.set_shader_parameter(move, moves[move])
		node.material_override = paint
		shown.append(node)
	else:
		var swap := SkyNearFar.new()
		swap.until = _reach(called)
		swap.places.assign(places)
		swap.tones = tones
		for i in model.size():
			var part: Dictionary = model[i]
			var look := _look("%s %d %s %s" % [called, i, skin, moves], part, skin, moves, swap.until)
			var node: MultiMeshInstance3D = null # a grown thing's body is baked with the island: here is only its ink
			if not grown(called):
				node = _crowd(called, look["mesh"], places, part["at"], tones)
				swap.parts.append([node, node.multimesh, part["at"], part["far"]])
				shown.append(node)
			for ink: Array in look["ink"]:
				var line := _crowd(ink[0], ink[1], places, part["at"], tones)
				line.material_override = ink[2]
				line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				line.visibility_range_end = swap.until + _spread(places)
				if node != null:
					node.add_child(line)
				else:
					shown.append(line)
				swap.parts.append([line, line.multimesh, part["at"], part["far"]])
		if model.any(func(part: Dictionary) -> bool: return part["far"]):
			for part: Array in swap.parts: # until the first look round, everything is far
				(part[0] as Node3D).visible = part[3]
			shown[0].add_child(swap)
		else:
			swap.free()
	var end: float = one.get("far", 0.0)
	if end > 0.0 and not grown(called):
		for node in shown:
			node.visibility_range_end = end
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return shown


## An island's single things that stand still, joined: one draw for all of them and two for their ink, in place of
## three or more for each. Things that have a far model are joined with their neighbours, once near and once far.
## Returns the names it took; the caller shows the rest with show().
static func join(pieces: Dictionary, skin: Dictionary, alive: bool, into: Node3D) -> Array[String]:
	var taken: Array[String] = []
	var groups: Dictionary[String, Dictionary] = {} # place and nearness, and then a picture, a glow or an ink
	for called: String in pieces:
		var one := about(called)
		if not _few(called, pieces[called]) or _moves(called):
			continue
		taken.append(called)
		var model := _model(called)
		var two := model.any(func(part: Dictionary) -> bool: return part["far"])
		for place: Transform3D in pieces[called]:
			var here := "%s" % (place.origin / CELL).round() if two else ""
			if model.is_empty() and not grown(called):
				_pour(_group(groups, here, "plain", SkyLight.paint("paint", "models")), stand_in(called, skin, alive).surface_get_arrays(0), place, Color.WHITE)
			for i in model.size():
				if grown(called) and model[i]["far"]:
					continue
				var at: Transform3D = place * model[i]["at"]
				var look := _look("%s %d %s joined" % [called, i, skin], model[i], skin, {})
				var mesh: Mesh = look["mesh"]
				var where := here + (" far" if model[i]["far"] else " near" if two else "")
				for surface in 0 if grown(called) else mesh.get_surface_count():
					_pour_surface(groups, where, mesh, surface, at)
				for line: Array in look["ink"]:
					_pour(_group(groups, where, line[0], line[2]), (line[1] as Mesh).surface_get_arrays(0), at, Color.WHITE)
	var rooms: Dictionary[String, AABB] = {} # distance is measured from a box's middle: near and far need the same one
	for which in groups:
		var where := which.get_slice("|", 0)
		var ink := which.get_slice("|", 1) in ["Outline", "Lines"]
		var node := _set_down(groups[which], into)
		var here := where.trim_suffix(" near").trim_suffix(" far")
		if here != "":
			node.set_meta(&"room", here)
			rooms[here] = rooms[here].merge(node.get_aabb()) if rooms.has(here) else node.get_aabb()
		var near := (FRESH_FAR if fresh else SkyNearFar.FAR) + (CELL if where != "" else node.get_aabb().size.length() * 0.5)
		if ink:
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if where.ends_with(" far"):
			node.visibility_range_begin = near
		node.visibility_range_end = near if ink or where.ends_with(" near") else THINGS_FAR
	for node in into.get_children():
		if node.has_meta(&"room"):
			(node as MeshInstance3D).custom_aabb = rooms[node.get_meta(&"room")]
	return taken


## The far models of an island's things, joined: one or two draws for all of them. For the island seen from afar, where
## what moves is left to show(), and for the mirror's small picture, where everything bigger than a man stands still.
static func join_far(pieces: Dictionary, skin: Dictionary, into: Node3D, mirror: bool) -> void:
	var groups: Dictionary[String, Dictionary] = {}
	for called: String in pieces:
		if grown(called) or (_moves(called) if not mirror else _reach(called) < SkyNearFar.FAR):
			continue
		var model := _model(called)
		var two := mirror or model.any(func(part: Dictionary) -> bool: return part["far"])
		for i in model.size():
			if model[i]["far"] or not two:
				var mesh: Mesh = _look("%s %d %s joined" % [called, i, skin], model[i], skin, {})["mesh"]
				for k: int in pieces[called].size():
					for surface in mesh.get_surface_count():
						_pour_surface(groups, "", mesh, surface, pieces[called][k] * model[i]["at"], _tone(k) if not _few(called, pieces[called]) else Color.WHITE)
	for which in groups:
		if mirror:
			if not _summed.has(which):
				_summed[which] = groups[which]["paint"].duplicate()
				_summed[which].set_shader_parameter("summed", true)
			groups[which]["paint"] = _summed[which]
		var node := _set_down(groups[which], into)
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF # SkyLight.SHADOW_FAR is nearer
		if mirror:
			node.layers = SkyLight.MIRROR_ONLY
		else:
			node.visibility_range_end = THINGS_FAR


## Whether join_far() shows this from afar.
static func keeps_still(called: String) -> bool:
	return not grown(called) and not _moves(called)


## No two houses are washed in quite the same white.
static func _tone(i: int) -> Color:
	var tone := 0.93 + 0.1 * fposmod(i * 0.618, 1.0)
	return Color(tone, tone, tone * (0.97 + 0.06 * fposmod(i * 0.382, 1.0)))


## Single things, or a stack in one spot like the drums of a winch. Not an island's own houses once they stand apart:
## each spot would want draws of its own.
static func _few(called: String, places: Array) -> bool:
	if fresh and about(called).has("new") and about(called).get("solid", false):
		return false # a new house has ten times its far one's triangles: each is near or far by its own distance
	var cells := {}
	for place: Transform3D in places:
		cells[(place.origin / CELL).round()] = true
	if places.size() <= SINGLE:
		return cells.size() <= 2 or not about(called).has("beside")
	return places.size() <= 4 * SINGLE and cells.size() <= 2


static func _group(groups: Dictionary[String, Dictionary], where: String, kind: String, paint: Material) -> Dictionary:
	var which := where + "|" + kind
	if not groups.has(which):
		groups[which] = {"paint": paint}
	return groups[which]


static func _pour(all: Dictionary, arrays: Array, at: Transform3D, tint: Color) -> void:
	if not all.has("at"):
		all.merge({"at": PackedVector3Array(), "normal": PackedVector3Array(), "color": PackedColorArray(), "uv": PackedVector2Array(), "index": PackedInt32Array()})
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var start: int = all["at"].size()
	all["at"].append_array(at * points)
	var room := AABB(points[0], Vector3.ZERO)
	for on in points:
		room = room.expand(on)
	all.get_or_add("corners", []).append_array(SkyBrow.corners(at, room))
	var turn := at.basis.orthonormalized()
	for way: Vector3 in arrays[Mesh.ARRAY_NORMAL]:
		all["normal"].append(turn * way)
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR] if arrays[Mesh.ARRAY_COLOR] != null else PackedColorArray()
	for i in points.size():
		all["color"].append(colours[i] * tint if not colours.is_empty() else tint)
	var spread: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] if arrays[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
	if spread.is_empty():
		spread.resize(points.size())
	all["uv"].append_array(spread)
	if arrays[Mesh.ARRAY_INDEX] != null:
		for i: int in arrays[Mesh.ARRAY_INDEX]:
			all["index"].append(start + i)
	else:
		for i in points.size():
			all["index"].append(start + i)


static func _arrays(all: Dictionary) -> Array:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = all["at"]
	arrays[Mesh.ARRAY_NORMAL] = all["normal"]
	arrays[Mesh.ARRAY_COLOR] = all["color"]
	arrays[Mesh.ARRAY_TEX_UV] = all["uv"]
	arrays[Mesh.ARRAY_INDEX] = all["index"]
	return arrays


static func _set_down(all: Dictionary, into: Node3D) -> MeshInstance3D:
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _arrays(all))
	var node := MeshInstance3D.new()
	node.name = "Joined"
	node.mesh = mesh
	node.set_meta(&"corners", PackedVector3Array(all.get("corners", [])))
	node.material_override = all["paint"]
	node.layers = SkyLight.LAND_LAYER
	into.add_child(node, true)
	return node


static func _crowd(called: String, mesh: Mesh, places: Array, at: Transform3D, tones: PackedColorArray) -> MultiMeshInstance3D:
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_colors = true
	many.mesh = mesh
	many.instance_count = places.size()
	var room := AABB()
	for i in places.size():
		var place: Transform3D = places[i] * at
		many.set_instance_transform(i, place)
		many.set_instance_color(i, tones[i])
		room = place * mesh.get_aabb() if i == 0 else room.merge(place * mesh.get_aabb())
	var node := MultiMeshInstance3D.new()
	node.name = called
	node.multimesh = many
	node.custom_aabb = room
	node.layers = SkyLight.LAND_LAYER
	return node


static func _spread(places: Array) -> float:
	var group := AABB(places[0].origin, Vector3.ZERO)
	for place: Transform3D in places:
		group = group.expand(place.origin)
	return group.size.length() * 0.5


## A part of a model in the anime look: its mesh and, for a near one, its ink as [name, mesh, material]. Made once.
static func _look(key: String, part: Dictionary, skin: Dictionary, moves: Dictionary, until := SkyNearFar.FAR) -> Dictionary:
	if fresh:
		key += " fresh"
	if not _looks.has(key):
		if part["far"] and skin.has("roof_far"): # near roofs have dark ink between their tiles, far ones its colour instead
			skin = skin.merged({"roof": skin["roof_far"]}, true)
		var painted := AnimeLook.painted(part["mesh"], skin)
		if part.has("kinds"):
			for i in painted.get_surface_count():
				painted.surface_get_material(i).set_meta(&"kinds", true)
		var mesh := _fewer(painted)
		for i in mesh.get_surface_count():
			if not moves.values().all(func(move: float) -> bool: return move == 0.0): # what stands still shares its paint
				mesh.surface_set_material(i, mesh.surface_get_material(i).duplicate())
				for move: String in moves:
					(mesh.surface_get_material(i) as ShaderMaterial).set_shader_parameter(move, moves[move])
		for i in painted.get_surface_count():
			for move: String in moves:
				(painted.surface_get_material(i) as ShaderMaterial).set_shader_parameter(move, moves[move])
		var ink := []
		if not part["far"] and not fresh:
			var bench := MeshInstance3D.new()
			bench.mesh = painted
			AnimeLook.dress(bench, until)
			for line in bench.get_children():
				ink.append([line.name, (line as MeshInstance3D).mesh, (line as MeshInstance3D).material_override])
			bench.free()
		_looks[key] = {"mesh": mesh, "ink": ink}
	return _looks[key]


## The same mesh with one surface for all its materials that differ in colour only: the colour goes into the corners.
## A surface in the sun is drawn twice, once for the light and once for the shadow, so each one saved counts double.
static func _fewer(mesh: Mesh) -> Mesh:
	var groups: Dictionary[String, Dictionary] = {}
	for surface in mesh.get_surface_count():
		_pour_surface(groups, "", mesh, surface, Transform3D.IDENTITY)
	var less := ArrayMesh.new()
	for which in groups:
		less.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _arrays(groups[which]))
		less.surface_set_material(less.get_surface_count() - 1, groups[which]["paint"])
	return less


## Corner colours as a model's file has them, as the screen shows them.
static func _on_screen(arrays: Array, tint: Color, alpha: float) -> PackedColorArray:
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR] if arrays[Mesh.ARRAY_COLOR] != null else PackedColorArray()
	if colours.is_empty():
		colours.resize(arrays[Mesh.ARRAY_VERTEX].size())
		colours.fill(Color.WHITE)
	for i in colours.size():
		var here := colours[i].linear_to_srgb()
		colours[i] = Color(here.r * tint.r, here.g * tint.g, here.b * tint.b, alpha)
	return colours


## The paint of what says itself, in UV.x, what it is made of. look/soft/soft_look.gd uses the same one.
static func _kinds() -> ShaderMaterial:
	var paint := SkyLight.paint("paint", "says its kind")
	paint.set_shader_parameter(&"kind", -1)
	return paint


static func _pour_surface(groups: Dictionary[String, Dictionary], where: String, mesh: Mesh, surface: int, at: Transform3D, tone := Color.WHITE) -> void:
	var paint := mesh.surface_get_material(surface) as ShaderMaterial
	if paint == _kinds():
		_pour(_group(groups, where, "kinds", paint), mesh.surface_get_arrays(surface), at, tone)
		return
	if paint.shader == SkyLight.paint("paint", "models").shader: # _fewer has been here: its colours are the screen's
		_pour(_group(groups, where, "plain", paint), mesh.surface_get_arrays(surface), at, tone)
		return
	var tint: Variant = paint.get_shader_parameter("tint")
	if paint.has_meta(&"kinds") and paint.get_shader_parameter("picture") == null: # one draw for whatever they are made of
		var arrays := mesh.surface_get_arrays(surface)
		arrays[Mesh.ARRAY_COLOR] = _on_screen(arrays, Color.WHITE, 1.0) # their corners hold the whole colour
		var kind: Variant = paint.get_shader_parameter("kind")
		if kind != null and int(kind) >= 0:
			var says: PackedVector2Array = []
			says.resize(arrays[Mesh.ARRAY_VERTEX].size())
			says.fill(Vector2(int(kind), 0.0))
			arrays[Mesh.ARRAY_TEX_UV] = says
		_pour(_group(groups, where, "kinds", _kinds()), arrays, at, tone)
		return
	var glows: bool = paint.get_shader_parameter("glow") != null
	if paint.get_shader_parameter("picture") == null: # sky/shaders/paint.gdshader draws the same tones, and lamps too
		var arrays := mesh.surface_get_arrays(surface)
		arrays[Mesh.ARRAY_COLOR] = _on_screen(arrays, tint if tint is Color else Color.WHITE, 0.3 if glows else 1.0)
		var plain := SkyLight.paint("paint", "models")
		plain.set_shader_parameter("glow", 0.95)
		_pour(_group(groups, where, "plain", plain), arrays, at, tone)
		return
	var kind := "%s %s" % [paint.get_shader_parameter("picture"), glows]
	if not groups.has(where + "|" + kind):
		paint = paint.duplicate()
		paint.set_shader_parameter("tint", Color.WHITE)
	_pour(_group(groups, where, kind, paint), mesh.surface_get_arrays(surface), at, ((tint as Color).srgb_to_linear() if tint is Color else Color.WHITE) * tone)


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
			kit.rod(Vector3(0.0, 30.0, 0.0), Vector3(0.0, 38.0, 0.0), 8.0, 1.6, kit.roof, 12)
			kit.rod(Vector3(0.0, 37.0, 0.0), Vector3(0.0, 40.0, 0.0), 1.7, 1.7, kit.wall, 8)
			for y: float in [8.0, 19.0, 29.0]:
				kit.rod(Vector3(0.0, y, 0.0), Vector3(0.0, y + 0.9, 0.0), lerpf(8.7, 7.0, y / 30.0), lerpf(8.6, 6.9, y / 30.0), kit.roof, 12)
		"deck":
			kit.deck(60.0, 30.0)
		"bell_frame":
			kit.bell_frame(here, 10.0, false, wood)
		"bell":
			kit.bell_at(here, 4.0)
		"stair_step": # weathered stone, with the shade of the next step as a dark line
			var stone := Color(0.56, 0.49, 0.41)
			kit.box(kit.at(Vector3(0.0, -2.0, 0.0)), Vector3(0.5, 1.72, 2.2), stone)
			kit.box(kit.at(Vector3(0.0, -0.28, 0.0)), Vector3(0.5, 0.3, 2.4), stone.lightened(0.18))
			kit.box(kit.at(Vector3(0.0, -0.2, 0.0)), Vector3(0.13, 0.26, 2.3), Color(0.36, 0.3, 0.3))
		"rim_stone":
			kit.box(here, Vector3(3.5, 1.45, 1.3), Color(0.45, 0.42, 0.4)) # the joints
			for stone: Array in [[-0.92, 0.0, 1.7, 0.72], [0.88, 0.0, 1.76, 0.72], [-1.25, 0.76, 1.02, 0.7], [0.55, 0.76, 2.44, 0.7]]:
				kit.box(kit.at(Vector3(stone[0], stone[1], 0.0)), Vector3(stone[2], stone[3], 1.56), kit.vary(Color(0.9, 0.89, 0.87), 0.06), 0.96)
			kit.box(kit.at(Vector3(0.0, 1.5, 0.0)), Vector3(3.62, 0.36, 1.8), Color(0.98, 0.98, 0.98), 0.95)
		"heather":
			kit.clump(Color.html("#7d8a48"), Color.html("#b98ace"), true)
		"bush":
			kit.clump(Color.html("#7f9a48"), Color.html("#a3b85e"), false)
		"tree":
			kit.crooked_tree(Color.html("#6d8c42"))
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
			kit.box(kit.at(Vector3(-11.5, -4.0, -1.5)), Vector3(4.4, 4.0, 4.4), SkyKit.STONE)
			kit.box(kit.at(Vector3(-11.5, 2.7, -1.5)), Vector3(4.4, 0.4, 4.4), wood)
			kit.pipe([Vector3(-10.4, 2.4, -1.5), Vector3(-10.4, 8.2, -1.5)], 0.3, kit.copper)
			kit.pipe([Vector3(-9.6, 2.4, -1.5), Vector3(-6.0, 2.4, -1.5), Vector3(-6.0, 0.6, -1.5), Vector3(-2.0, 0.6, -1.5)], 0.32, kit.copper)
		"hoist_house": # the cable leaves at 13 m, towards -Z
			kit.house(here, 11.0, 9.0, 9.0, kit.wall, kit.roof, kit.trim, 0.0, 9.0)
			for x: float in [-2.6, 2.6]:
				kit.beam(Vector3(x, 0.0, -5.2), Vector3(x * 0.5, 14.2, -5.2), 0.7, wood)
		"hoist_head":
			for x: float in [-3.0, 3.0]:
				kit.beam(Vector3(x, -4.0, 0.0), Vector3(x * 0.5, 8.0, 0.0), 0.7, wood)
			kit.beam(Vector3(-2.6, 7.6, 0.0), Vector3(2.6, 7.6, 0.0), 0.7, wood)
		"belt_house":
			kit.house(kit.at(Vector3(-9.0, 0.0, -9.0)), 12.0, 10.0, 7.0, kit.wall, kit.roof, kit.trim, 0.0, 8.0)
			kit.box(kit.at(Vector3(-19.5, -4.0, -8.0)), Vector3(6.4, 4.0, 6.4), SkyKit.STONE)
			for y: float in [2.7, 5.9]:
				kit.box(kit.at(Vector3(-19.5, y, -8.0)), Vector3(6.4, 0.4, 6.4), wood)
			kit.pipe([Vector3(-17.9, 2.4, -8.0), Vector3(-17.9, 12.4, -8.0)], 0.4, kit.copper)
			kit.pipe([Vector3(-17.0, 5.0, -8.0), Vector3(-13.0, 5.0, -8.0)], 0.45, kit.copper)
			for x: float in [-3.0, 3.0]:
				kit.beam(Vector3(x, -4.0, -1.6), Vector3(x * 0.4, 9.0, -1.6), 0.7, wood)
		"potter_wheel": # a disc of clay on wood; the pale marks show that it turns
			kit.rod(Vector3(0.0, 0.0, -0.45), Vector3(0.0, 0.0, 0.45), 1.5, 1.5, wood.lightened(0.15), 14)
			kit.rod(Vector3(0.0, 0.0, 0.45), Vector3(0.0, 0.0, 1.9), 0.75, 0.45, Color(0.8, 0.42, 0.26), 9)
			for i in 3:
				var way := Vector3(cos(TAU * i / 3.0), sin(TAU * i / 3.0), 0.0)
				kit.beam(way * 0.85 + Vector3(0.0, 0.0, 0.45), way * 1.45 + Vector3(0.0, 0.0, 0.45), 0.25, SkyKit.LIME)
		"drum": # man-high, with the gauge in front. There is no fire: here steam and water part
			kit.rod(Vector3.ZERO, Vector3(0.0, 1.8, 0.0), 0.75, 0.75, kit.copper, 10)
			kit.ball(Vector3(0.0, 1.8, 0.0), Vector3(0.75, 0.42, 0.75), kit.copper, 8)
			for y: float in [0.3, 1.5]:
				kit.rod(Vector3(0.0, y, 0.0), Vector3(0.0, y + 0.12, 0.0), 0.8, 0.8, kit.brass, 10)
		"pots":
			kit.box(kit.at(Vector3(0.0, -3.0, 0.0)), Vector3(4.6, 3.9, 1.2), wood)
			for i in 4:
				kit.rod(Vector3(i * 1.1 - 1.65, 0.9, 0.0), Vector3(i * 1.1 - 1.65, 1.9, 0.0), 0.5, 0.3, Color(0.8, 0.42, 0.26), 7)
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
		"handle_bell": # one of the six of Ilka's mother, on Ladle's handle. The great bell is cast in flights 19 and 20
			kit.bell_at(here, 2.4)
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


## The meshes of a model's file as it is, for what brings its own paint: [{"mesh", "at", "far"}].
static func meshes(file: String) -> Array:
	return _read_model(file)


static func _model(called: String) -> Array:
	if fresh and about(called).has("new"):
		var path: String = about(called)["new"]
		if not _models.has(path):
			_models[path] = _read_model(path)
			for part: Dictionary in _models[path]:
				part["kinds"] = true
		if not _models[path].is_empty():
			return _models[path]
	if not _models.has(called):
		_models[called] = _read_model(about(called).get("file", ""))
		if _models[called].is_empty() and about(called).get("ink", false):
			var mesh := _for_ink(stand_in(called, {}, true), called)
			_models[called] = [{"mesh": mesh, "at": Transform3D.IDENTITY, "far": false}, {"mesh": mesh, "at": Transform3D.IDENTITY, "far": true}]
	return _models[called]


## A stand-in that is good enough to stay: with colours as a model's file has them, art's look can draw it in ink.
static func _for_ink(plain: ArrayMesh, called: String) -> ArrayMesh:
	var arrays := plain.surface_get_arrays(0)
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	for i in colours.size():
		colours[i] = Color(colours[i].srgb_to_linear(), 1.0)
	arrays[Mesh.ARRAY_COLOR] = colours
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var paint := StandardMaterial3D.new()
	paint.resource_name = called # an island's own colour for it, if it has one
	if called == "rim_stone":
		paint.resource_name = "rim"
		paint.albedo_color = SkyKit.LIME
	mesh.surface_set_material(0, paint)
	return mesh


## Every file brings its own copy of its pictures. Houses with the same plaster must use the same one, or nothing of
## theirs can be joined.
static func _share_pictures(mesh: Mesh) -> void:
	for i in mesh.get_surface_count():
		var paint := mesh.surface_get_material(i) as BaseMaterial3D
		if paint == null or paint.albedo_texture == null:
			continue
		var picture := paint.albedo_texture.get_image()
		if picture == null: # without a window
			continue
		var content := "%s %d %d" % [picture.get_size(), picture.get_format(), hash(picture.get_data())]
		if not _shared.has(content):
			_shared[content] = paint.albedo_texture
		paint.albedo_texture = _shared[content]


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
		_share_pictures(node.mesh)
		parts.append({"mesh": node.mesh, "at": at, "far": node.name.begins_with("far_")})
	root.free()
	return parts

class_name SkyIsland
extends Node3D
## One island in the game: puts a finished island (BakedIsland) at its place on the map, with its rock, its
## plants, its built things by name and the shapes a kite can hit.

const LAND := 1
## Beyond this many metres the rock with a fifth of the triangles is drawn, and small things are left out.
const FAR := 750.0
const THINGS_FAR := SkyPieces.THINGS_FAR
const PLANTS_FAR := 900.0
## Where the embers lie in ladle_house, its mark "fire".
const HEARTH := Vector3(-1.38, 1.31, 3.01)
const MIRROR_THINGS_FAR := 300.0
## Vents of machines are at least this big, those of houses are smaller.
const MACHINE := 1.4
## How far the wind may take steam, and metres it keeps away from warm air.
const STEAM_DRIFT := Vector2(34.0, 8.5)
const STEAM_CLEAR := 12.0

## Finished islands stay in memory once loaded, so a restart or the next flight costs nothing.
static var _kept: Dictionary[String, BakedIsland] = {}

var baked: BakedIsland


## `visible_too`: false leaves out everything that is only seen, for runs without a window. `steam`: 0 to 1.
## `warm`: the flight's warm columns, where no chimney may puff, because only seeds mean lift.
static func make(id: String, place: Dictionary, visible_too: bool, steam := 1.0, warm: Array = []) -> SkyIsland:
	var island := SkyIsland.new()
	island.name = id
	island.position = IslandMaker.middle(place)
	island.baked = finished(id, place)
	island._land()
	if visible_too:
		island._show(id, place, steam)
		island._steam(steam, warm)
	return island


## From sky/baked/, or shaped now, roughly and slowly, when the map or the style has changed since.
static func finished(id: String, place: Dictionary) -> BakedIsland:
	var key := IslandMaker.key(id, place)
	if not _kept.has(key):
		var path := IslandMaker.file(id, place)
		var found := load(path) as BakedIsland if ResourceLoader.exists(path) else null
		if not IslandMaker.is_fresh(found, id, place):
			print("Sky: %s is not up to date in sky/baked/, so it is shaped now. Run: node kitewake/sky/make/bake.mjs" % id)
			found = IslandMaker.new().make(id, place, true)
		_kept[key] = found
	return _kept[key]


func _land() -> void:
	var rock := _body("Rock")
	var shape := CollisionShape3D.new()
	shape.shape = baked.land
	rock.add_child(shape)
	var built := _body("Built")
	for solid: Array in baked.solids:
		var box := BoxShape3D.new()
		box.size = solid[1]
		var holder := CollisionShape3D.new()
		holder.shape = box
		holder.transform = solid[0]
		if solid.size() > 2: # a deck is a body of its own: kites land on whatever is in this group
			var deck := _body("Deck")
			deck.add_to_group(&"deck")
			deck.add_child(holder)
		else:
			built.add_child(holder)


func _body(called: String) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = called
	body.collision_layer = LAND
	body.collision_mask = 0
	add_child(body)
	return body


func _show(id: String, place: Dictionary, steam: float) -> void:
	var style := IslandMaker.style_of(id)
	var own := IslandMaker.read(IslandMaker.STYLE % id)
	var colours: Dictionary = style["dark"] if place.get("colour", "") == "dark" and not own.has("colours") else style["colours"]
	var brow := SkyBrow.new()
	brow.slices = baked.brow
	var paint := SkyLight.paint("res://look/land.gdshader", id)
	for called: String in ["rock_a", "rock_b", "crack", "grass_a", "grass_b"]:
		paint.set_shader_parameter(called, Color.html(colours[called]))
	paint.set_shader_parameter("band", style.get("band", 0.05))
	paint.set_shader_parameter("columns", style.get("columns", 0.0))
	paint.set_shader_parameter("snow", style.get("snow", 0.0))
	if style.has("snow_wind"): # [x, z, radius, how much it has blown off]
		var wind: Array = style["snow_wind"]
		paint.set_shader_parameter("snow_wind", Vector4(wind[0], wind[1], wind[2], wind[3]))
	var soft := _soft(id, place)
	_either(_add(baked.near_rock, paint, 0.0, FAR), soft.near_rock if soft != null else null)
	var far := _add(baked.far_rock, paint, FAR, 0.0)
	_either(far, soft.far_rock if soft != null else null)
	far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_show_in_mirror(id, paint)
	if baked.things != null:
		_either(_add(baked.things, SkyLight.paint("paint"), 0.0, THINGS_FAR), soft.things if soft != null else null)
	if baked.plants != null:
		var plants := _add(baked.plants, SkyLight.paint("paint"), 0.0, PLANTS_FAR)
		brow.add(plants, SkyBrow.corners_of(baked.plants))
		if soft != null: # a node of its own for the switch, as SkyBrow shows and hides the plants themselves
			var clumps := _look_node(&"look_old")
			for node in get_children():
				if node is MeshInstance3D and (node as MeshInstance3D).mesh == baked.plants:
					node.reparent(clumps, false)
	if baked.cloth != null:
		_either(_add(baked.cloth, SkyLight.paint("cloth"), 0.0, THINGS_FAR), soft.cloth if soft != null else null)
	if soft != null:
		var grass := SkyGrass.new()
		grass.name = "Grass"
		grass.setup(soft, SkyLight.paint("grass", id), PLANTS_FAR)
		grass.add_to_group(&"look_new")
		grass.visible = false
		add_child(grass)
	var skin := {"wall": Color.html(colours["wall"]), "roof": Color.html(colours["roof"]), "trim": Color.html(colours["trim"])}
	if colours.has("roof_far"):
		skin["roof_far"] = Color.html(colours["roof_far"])
	if colours.has("rim"): # old lime, which nobody has burnt afresh
		skin["rim"] = Color.html(colours["rim"])
		paint.set_shader_parameter("lime", skin["rim"])
	var alive: bool = place.get("state", style.get("state", "alive")) != "closed"
	var pieces := baked.pieces.duplicate()
	for gone: String in place.get("without", []): # a flight's "changes" may take something away
		pieces.erase(gone)
	SkyPieces.join_far(pieces, skin, self, true)
	var today := self as Node3D
	if soft != null:
		today = _look_node(&"look_old")
	_show_pieces(pieces, skin, alive, steam, today, brow)
	for called: String in pieces: # what moves is the same node in both looks
		if not SkyPieces.keeps_still(called) and not SkyPieces.grown(called):
			for node in SkyPieces.show(called, pieces[called], skin, alive, steam):
				node.layers = SkyLight.LAND_LAYER
				add_child(node, true)
	if soft != null:
		for grown: String in pieces.keys().filter(SkyPieces.grown):
			pieces.erase(grown)
		SkyPieces.fresh = true
		_show_pieces(pieces, skin, alive, steam, _look_node(&"look_new"), brow)
		SkyPieces.fresh = false
	if baked.brow.is_empty(): # shaped in a hurry
		brow.free()
	else:
		add_child(brow)
	for at: Transform3D in pieces.get("furnace", []):
		for fire: Node3D in [FireLook.new(), FurnaceGlow.new()]:
			fire.transform = at
			SkyLight.keep_out_of_mirror(fire)
			add_child(fire)
	for at: Transform3D in pieces.get("ladle_house", []):
		var fire := FireLook.hearth()
		fire.transform = at * Transform3D(Basis(Vector3.UP, PI * 0.5), HEARTH)
		SkyLight.keep_out_of_mirror(fire)
		add_child(fire)


## All that keeps still, under `into`.
func _show_pieces(pieces: Dictionary, skin: Dictionary, alive: bool, steam: float, into: Node3D, brow: SkyBrow) -> void:
	var swap := SkyIslandFar.new()
	for node: Node in [swap, swap.near, swap.far]:
		into.add_child(node)
	SkyPieces.join_far(pieces, skin, swap.far, false)
	var joined := SkyPieces.join(pieces, skin, alive, swap.near)
	for node: Node in swap.near.get_children():
		brow.add(node as GeometryInstance3D, node.get_meta(&"corners"))
	for called: String in pieces:
		if called not in joined and (SkyPieces.keeps_still(called) or SkyPieces.grown(called)):
			for node in SkyPieces.show(called, pieces[called], skin, alive, steam):
				node.layers = SkyLight.LAND_LAYER
				(swap.near if SkyPieces.keeps_still(called) else into).add_child(node, true)


## What only one of the two looks has goes under a node like this one.
func _look_node(group: StringName) -> Node3D:
	var node := Node3D.new()
	node.visible = group == &"look_old"
	node.add_to_group(group)
	add_child(node)
	return node


## What this island has besides for the new look, or null.
func _soft(id: String, place: Dictionary) -> SoftIsland:
	var path := "res://sky/baked/soft_%s.res" % id
	if place.has("state") or not ResourceLoader.exists(path):
		return null
	var found := load(path) as SoftIsland
	return found if found != null and found.key == IslandMaker.soft_key(baked) else null


## `old` in today's look and the same place with `mesh` in the new one, hidden until the look is switched.
func _either(old: MeshInstance3D, mesh: ArrayMesh) -> void:
	if mesh == null:
		return
	var fresh := _add(mesh, old.material_override, old.visibility_range_begin, old.visibility_range_end)
	if old.visibility_range_begin > 0.0:
		fresh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fresh.visible = false
	fresh.add_to_group(&"look_new")
	old.add_to_group(&"look_old")


## The mirror's small picture shows the rock with a fifth of the triangles from any distance, in the same light but
## without shadows: its camera does not see LAND_LAYER, and so draws no shadows for it either.
func _show_in_mirror(id: String, paint: ShaderMaterial) -> void:
	var own := SkyLight.paint(paint.shader.resource_path, id + " in the mirror")
	for value: Dictionary in paint.shader.get_shader_uniform_list():
		own.set_shader_parameter(value["name"], paint.get_shader_parameter(value["name"]))
	own.set_shader_parameter("summed", true)
	var things := SkyLight.paint("paint", "in the mirror")
	things.set_shader_parameter("summed", true)
	for shown in [_add(baked.far_rock, own, 0.0, 0.0), _add(baked.things, things, 0.0, MIRROR_THINGS_FAR) if baked.things != null else null]:
		if shown != null:
			shown.layers = SkyLight.MIRROR_ONLY
			shown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## The chimneys that puff, in the world. Also asked by the checks.
func vents(warm: Array) -> Array:
	return baked.vents.filter(func(vent: Array) -> bool:
		var at: Vector3 = position + vent[0]
		return warm.all(func(air: Dictionary) -> bool:
			var column := Vector2(air["at"][0], air["at"][1])
			var from := Vector2(at.x, at.z)
			return Geometry2D.get_closest_point_to_segment(column, from, from + STEAM_DRIFT).distance_to(column) > LaneMap.warm_radius(air) + STEAM_CLEAR))


func _steam(strength: float, warm: Array) -> void:
	var from := vents(warm)
	if strength <= 0.0: # enough for a stove, not for a machine
		from = from.filter(func(vent: Array) -> bool: return float(vent[1]) < MACHINE)
	if not from.is_empty():
		var steam := SteamLook.at(from, strength)
		SkyLight.keep_out_of_mirror(steam)
		add_child(steam)


func _add(mesh: Mesh, paint: Material, from: float, to: float) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = paint
	node.layers = SkyLight.LAND_LAYER
	node.visibility_range_begin = from
	node.visibility_range_end = to
	add_child(node)
	return node

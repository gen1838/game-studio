class_name SkyIsland
extends Node3D
## One island in the game: puts a finished island (BakedIsland) at its place on the map, with its rock, its
## plants, its built things by name and the shapes a kite can hit.

const LAND := 1
## Beyond this many metres the rock with a fifth of the triangles is drawn, and small things are left out.
const FAR := 750.0
const THINGS_FAR := 1300.0

## Finished islands stay in memory once loaded, so a restart or the next flight costs nothing.
static var _kept: Dictionary[String, BakedIsland] = {}

var baked: BakedIsland


## `visible_too`: false leaves out everything that is only seen, for runs without a window.
static func make(id: String, place: Dictionary, visible_too: bool) -> SkyIsland:
	var island := SkyIsland.new()
	island.name = id
	island.position = IslandMaker.middle(place)
	island.baked = finished(id, place)
	island._land()
	if visible_too:
		island._show(id, place)
	return island


## From sky/baked/, or shaped now, roughly and slowly, when the map or the style has changed since.
static func finished(id: String, place: Dictionary) -> BakedIsland:
	var key := IslandMaker.key(id, place)
	if not _kept.has(key):
		var path := IslandMaker.file(id, place)
		var found := load(path) as BakedIsland if ResourceLoader.exists(path) else null
		if found == null or found.key != key:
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


func _show(id: String, place: Dictionary) -> void:
	var style := IslandMaker.style_of(id)
	var own := IslandMaker.read(IslandMaker.STYLE % id)
	var colours: Dictionary = style["dark"] if place.get("colour", "") == "dark" and not own.has("colours") else style["colours"]
	var paint := SkyLight.paint("rock", id)
	for called: String in ["rock_a", "rock_b", "crack", "grass_a", "grass_b"]:
		paint.set_shader_parameter(called, Color.html(colours[called]))
	paint.set_shader_parameter("band", style.get("band", 0.05))
	paint.set_shader_parameter("columns", style.get("columns", 0.0))
	_add(baked.near_rock, paint, 0.0, FAR)
	_add(baked.far_rock, paint, FAR, 0.0).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if baked.things != null:
		_add(baked.things, SkyLight.paint("paint"), 0.0, THINGS_FAR)
	if baked.cloth != null:
		_add(baked.cloth, SkyLight.paint("cloth"), 0.0, THINGS_FAR)
	var skin := {"wall": Color.html(colours["wall"]), "roof": Color.html(colours["roof"]), "trim": Color.html(colours["trim"])}
	var alive: bool = place.get("state", style.get("state", "alive")) != "closed"
	for called: String in baked.pieces:
		for node in SkyPieces.show(called, baked.pieces[called], skin, alive):
			node.layers = SkyLight.LAND_LAYER
			add_child(node)


func _add(mesh: Mesh, paint: Material, from: float, to: float) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = paint
	node.layers = SkyLight.LAND_LAYER
	node.visibility_range_begin = from
	node.visibility_range_end = to
	add_child(node)
	return node

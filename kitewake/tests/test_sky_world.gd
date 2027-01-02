extends RefCounted
## The real sky: finished islands fit the map, air answers as LaneMap says, rock and decks are solid.

## Triangles near one place in all directions at once. On 25 December 2026 the most was 1,222,003, in the middle of
## Doorstep. test_drawn_heaviest_places looks four ways from beside it, so that this number is tied to real pictures.
const MOST := 1_300_000


func _flights() -> Dictionary:
	var found := {}
	for file: String in DirAccess.get_files_at("res://flights"):
		var flight: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://flights/" + file)) if file.ends_with(".json") and file != "map.json" else null
		if flight is Dictionary and flight.has("islands"):
			found[file.get_basename()] = flight
	return found


## Fails after a change to flights/map.json or sky/islands/. Then run: node kitewake/sky/make/bake.mjs
func test_finished_islands_are_up_to_date(t: Check) -> void:
	var places := {}
	var on_map: Dictionary = IslandMaker.read(IslandMaker.MAP).get("islands", {})
	for id: String in on_map:
		places[id] = on_map[id]
	for called: String in _flights():
		var used := LaneMap.new(_flights()[called]).islands()
		for id: String in used:
			places["%s in %s" % [id, called]] = used[id]
	t.ok(places.size() >= 6, "islands on the map: %d" % places.size())
	for where: String in places:
		var id := where.get_slice(" ", 0)
		var path := IslandMaker.file(id, places[where])
		t.ok(ResourceLoader.exists(path), "%s exists" % path)
		if ResourceLoader.exists(path):
			t.ok(IslandMaker.is_fresh(load(path) as BakedIsland, id, places[where]), "%s is made from today's map, style and things. If not: node kitewake/sky/make/bake.mjs" % where)


func test_every_built_thing_has_a_name_and_a_stand_in(t: Check) -> void:
	var names := SkyPieces.names()
	t.ok("hall" in names and "tower" in names, "hall and tower are in the list")
	for called: String in names:
		t.ok(SkyPieces.has_model(called) or SkyPieces.stand_in(called, {}, true).get_faces().size() > 0, "%s can be shown" % called)
	for file: String in ResourceLoader.list_directory("res://sky/baked"):
		var island := load("res://sky/baked/" + file) as BakedIsland
		if island != null:
			for called: String in island.pieces:
				t.ok(called in names, "%s: \"%s\" is in pieces.json" % [file, called])


## A model takes the stand-in's place as soon as its file is there, for hall and tower too.
func test_models_replace_stand_ins(t: Check) -> void:
	var box := BoxMesh.new()
	box.size = Vector3(2.0, 3.0, 4.0)
	var node := MeshInstance3D.new()
	node.mesh = box
	var root := Node3D.new()
	root.add_child(node)
	node.owner = root
	node.position.y = 1.5
	var writer := GLTFDocument.new()
	var state := GLTFState.new()
	writer.append_from_scene(root, state)
	t.equal(writer.write_to_filesystem(state, "user://sky_test_piece.glb"), OK, "test model written")
	root.free()
	SkyPieces.use_list({"tower": {"file": "user://sky_test_piece.glb"}, "hall": {"file": "user://sky_test_piece.glb"}, "hive": {"file": "res://no_such_file.glb"}})
	for called: String in ["tower", "hall"]:
		t.ok(SkyPieces.has_model(called), "%s uses its file" % called)
		var shown := SkyPieces.show(called, [Transform3D.IDENTITY, Transform3D(Basis.IDENTITY, Vector3.RIGHT * 30.0)], {}, true)
		t.equal(shown.size(), 1, "%s: one part" % called)
		t.equal(shown[0].multimesh.instance_count, 2, "%s: two places" % called)
		t.near(shown[0].multimesh.mesh.get_aabb().size.y, 3.0, 0.01, "%s: the model's height" % called)
		for one in shown:
			one.free()
	t.ok(not SkyPieces.has_model("hive"), "no file, no model")
	SkyPieces.use_list({})


## Single things are joined. Their colours must stay those they have in a row of their own.
func test_joined_things_keep_their_colours(t: Check) -> void:
	var skin := {"wall": Color.html("#f5edd9"), "roof": Color.html("#c9803c"), "trim": Color.html("#4a6f8c")}
	for called: String in ["barrel", "woodpile"]: # what still has its first paint; nothing of the new look
		var alone := SkyPieces.show(called, [Transform3D.IDENTITY], skin, true)
		var into := Node3D.new()
		SkyPieces.join({called: [Transform3D.IDENTITY]}, skin, true, into)
		var colours := [Vector4.ZERO, Vector4.ZERO] # sums over the plain corners, with alpha, which marks lamps
		var corners := [0, 0]
		for side in 2:
			for node: GeometryInstance3D in alone if side == 0 else into.get_children():
				var mesh: Mesh = (node as MultiMeshInstance3D).multimesh.mesh if side == 0 else (node as MeshInstance3D).mesh
				for i in mesh.get_surface_count():
					var paint := (node.material_override if side == 1 else mesh.surface_get_material(i)) as ShaderMaterial
					if not paint.shader.resource_path.ends_with("/paint.gdshader"):
						continue
					for one: Color in mesh.surface_get_arrays(i)[Mesh.ARRAY_COLOR]:
						colours[side] += Vector4(one.r, one.g, one.b, one.a)
						corners[side] += 1
		t.ok(corners[0] > 0 and corners[0] == corners[1], "%s: as many plain corners joined as alone: %s" % [called, corners])
		t.ok((colours[0] / maxi(corners[0], 1)).distance_to(colours[1] / maxi(corners[1], 1)) < 0.01, "%s: joined %s, alone %s" % [called, colours[1] / maxi(corners[1], 1), colours[0] / maxi(corners[0], 1)])
		for node in alone:
			node.free()
		into.free()


## A new house has ten times the triangles of its far shape, so each is near or far by itself and is never joined.
func test_new_houses_are_not_joined(t: Check) -> void:
	var into := Node3D.new()
	var took := SkyPieces.join({"hoist_house": [Transform3D.IDENTITY], "barrel": [Transform3D.IDENTITY]}, {}, true, into)
	t.equal(took, ["barrel"], "what was joined; the caller shows the rest one by one")
	into.free()


func test_air_is_what_the_map_says(t: Check) -> void:
	Game.load_progress("")
	Game.start_flight("the_letter", 1)
	t.ok(Game.world.sky is WorldSky, "the real sky is in use")
	var map := LaneMap.new(Game.world.flight)
	for air: Dictionary in map.air():
		var at := LaneMap.point(air["at"]) if air["at"].size() == 3 else Vector3(air["at"][0], air["top"] * 0.5, air["at"][1])
		var here := Air.sample(at)
		if air["kind"] == "cloud":
			t.near(here.cloud, 1.0, 0.001, "%s: thick in the middle" % air["id"])
		else:
			t.near(here.lift, LaneMap.lift(air), 0.001, "%s: lift in the middle" % air["id"])
	t.near(Air.sample(Vector3(40.0, 300.0 + WorldSky.CAP_ABOVE, 1140.0)).cloud, 1.0, 0.001, "white inside the cloud over Shrug's warm air")
	var clear := Air.sample(Vector3(0.0, 280.0, 2420.0))
	t.ok(clear.cloud == 0.0 and clear.lift == 0.0, "still and clear at the start")
	t.near(Air.sample(Vector3(0.0, -20.0, 300.0)).cloud, 1.0, 0.001, "white under the sea's top")
	t.near(Air.sample(Vector3(900.0, Rules.num("sky.ceiling") + 40.0, 300.0)).lift, -Rules.num("sky.ceiling_sink"), 0.001, "sinking above the ceiling")
	Game.to_harbour()


## What the runner calls when a step begins or ends an air.
func test_air_can_come_and_go(t: Check) -> void:
	Game.load_progress("")
	var before := WorldSky.always_visible
	WorldSky.always_visible = true
	Game.start_flight("the_letter", 1)
	await t.ticks(30)
	var sky := Game.world.sky as WorldSky
	var over := Vector3(40.0, 300.0 + WorldSky.CAP_ABOVE, 1140.0)
	var signs := sky.get_node("shrug_air") as Node3D
	t.ok(signs.visible and signs.get_child_count() >= 2, "seeds and the small cloud are there")
	sky.show_air("shrug_air", false)
	t.equal(Air.sample(over).cloud, 0.0, "no cloud over air that has ended")
	t.ok(signs.visible, "its signs do not vanish at once")
	for i in 200:
		sky._process(0.01)
	t.ok(not signs.visible, "after two seconds they are gone")
	sky.show_air("shrug_air", true)
	t.near(Air.sample(over).cloud, 1.0, 0.001, "the cloud is back")
	for i in 200:
		sky._process(0.01)
	t.ok(signs.visible, "and so are its signs")
	sky.show_air("nothing", true)
	t.equal(t.errors().size(), 1, "an unknown name is refused")
	WorldSky.always_visible = before
	Game.to_harbour()


func test_the_wall_of_a_clear_room(t: Check) -> void:
	var half := Vector3(90.0, 50.0, 90.0)
	t.near(WorldSky._way_out(Vector3.ZERO, half, Vector3.ZERO, Vector3.RIGHT), 90.0, 0.01, "from the middle to the side")
	t.near(WorldSky._way_out(Vector3.ZERO, half, Vector3.ZERO, Vector3.UP), 50.0, 0.01, "and upwards")
	t.near(WorldSky._way_out(Vector3.ZERO, half, Vector3(60.0, 0.0, 0.0), Vector3.RIGHT), 30.0, 0.01, "close to the wall")
	t.near(WorldSky._way_out(Vector3.ZERO, half, Vector3(60.0, 0.0, 0.0), Vector3.LEFT), 150.0, 0.01, "right across")
	t.equal(WorldSky._way_out(Vector3.ZERO, half, Vector3(91.0, 0.0, 0.0), Vector3.LEFT), 0.0, "outside")


## The sun moves by the flight's seconds, also without a window, and the same way every time.
func test_the_hour_moves_with_the_flight(t: Check) -> void:
	Game.load_progress("")
	var seen: Array[Vector3] = []
	for run in 2:
		Game.start_flight("the_letter", 1)
		var sky := Game.world.sky as WorldSky
		sky.show_hour(8.0)
		var suns := sky.find_children("*", "DirectionalLight3D", true, false)
		t.ok(not suns.is_empty(), "there is a sun without a window")
		var before: Vector3 = suns[0].global_basis.z.normalized()
		t.ok(before.y > 0.2, "it stands in the sky at 8: %s" % before)
		await t.ticks(30)
		sky.show_hour(23.0)
		t.ok(suns[0].global_basis.z.normalized().is_equal_approx(before), "it does not jump")
		await t.ticks(600)
		t.near(sky.hour_now(), 3.5, 0.1, "after 10 s half way, over midnight")
		seen.append(suns[0].global_basis.z)
		await t.ticks(660)
		t.near(sky.hour_now(), 23.0, 0.001, "after 20 s there")
	t.equal(seen[0], seen[1], "the same direction in a replay")
	Game.to_harbour()


## Where the map has an island there is something to hit, and a deck is a deck exactly where the map says.
func test_land_is_solid(t: Check) -> void:
	Game.load_progress("")
	Game.start_flight("the_letter", 1)
	await t.ticks(2)
	var space := Game.world.get_world_3d().direct_space_state
	var down := func(at: Vector3) -> Dictionary: return space.intersect_ray(PhysicsRayQueryParameters3D.create(at, at + Vector3.DOWN * 400.0, 1))
	var map := LaneMap.new(Game.world.flight)
	var islands := map.islands()
	for id: String in islands:
		for hill: Dictionary in islands[id].get("hills", []):
			var foot := LaneMap.point(hill["at"])
			var hit: Dictionary = down.call(foot + Vector3.UP * 300.0)
			t.ok(not hit.is_empty() and absf(hit["position"].y - foot.y - hill["height"]) < 16.0, "%s: a hill about %d m high, found %s" % [id, hill["height"], hit.get("position", "nothing")])
	for id: String in map.decks():
		var deck := map.deck(id)
		var along: Vector3 = deck["way"] * (deck["length"] * 0.5 - 1.0)
		var across: Vector3 = (deck["way"] as Vector3).cross(Vector3.UP) * (deck["width"] * 0.5 - 1.0)
		for corner: Vector3 in [Vector3.ZERO, along + across, along - across, -along + across, -along - across]:
			var hit: Dictionary = down.call(deck["at"] + corner + Vector3.UP * 30.0)
			t.ok(not hit.is_empty() and (hit["collider"] as Node).is_in_group(&"deck"), "%s: deck at %s" % [id, corner])
			t.near(hit.get("position", Vector3.ZERO).y, deck["at"].y, 0.05, "%s: height at %s" % [id, corner])
	Game.to_harbour()


## Ways that are free on the plain map stay free in the real one.
func test_named_ways_are_free(t: Check) -> void:
	var flights := _flights()
	for called: String in flights:
		if not flights[called].has("steps"):
			continue
		Game.load_progress("")
		Game.start_flight(called, 1)
		await t.ticks(2)
		var space := Game.world.get_world_3d().direct_space_state
		var ball := SphereShape3D.new()
		ball.radius = 6.0
		var ask := PhysicsShapeQueryParameters3D.new()
		ask.shape = ball
		ask.collision_mask = 1
		var map := LaneMap.new(flights[called])
		var points := {}
		for kite: Dictionary in flights[called].get("kites", []):
			var bare := 0
			for point: Variant in kite.get("path", []):
				if point is Array: # a patrol's
					bare += 1
					points["%s's place %d" % [kite["id"], bare]] = LaneMap.point(point)
				elif point.has("fly"):
					points["%s's %s" % [kite["id"], point.get("name", "?")]] = LaneMap.point(point["fly"])
		for step: Dictionary in flights[called]["steps"]:
			if step.get("piece", "") in ["goto", "carry"] and step.has("place") and not map.decks().has(step["place"]):
				points[step["place"]] = map.place(step["place"])
		for where: String in points:
			ask.transform = Transform3D(Basis.IDENTITY, points[where])
			t.equal(space.intersect_shape(ask).size(), 0, "%s: 6 m free round %s" % [called, where])
		Game.to_harbour()


## Sunday's harbour lies at the foot of its cliff, which gives Tam her own ring back in flight 12: that rock is meant. It is one
## island, so the cliff stands in every flight that shows Sunday, and the exemption belongs to the deck (the lead, 30 December 2026).
## Only this deck, only behind it, only from so many metres past its middle on, and only rock. Nearer, or built, is still a fault.
const CLIFF_BEHIND := {"sunday.harbour": 60.0}


## A kite 20 m wide can come in to every deck, and leave it again straight on.
func test_decks_have_a_free_way_in_and_out(t: Check) -> void:
	var flights := _flights()
	for called: String in flights:
		Game.load_progress("")
		Game.start_flight(called, 1)
		await t.ticks(2)
		var space := Game.world.get_world_3d().direct_space_state
		var ball := SphereShape3D.new()
		ball.radius = 10.0
		var ask := PhysicsShapeQueryParameters3D.new()
		ask.shape = ball
		ask.collision_mask = 1
		var map := LaneMap.new(flights[called])
		for id: String in map.decks():
			var deck := map.deck(id)
			for i in 34:
				var away := (i - 12) * 10.0 # 120 m on, 210 m before
				var cliff: bool = away <= -float(CLIFF_BEHIND.get(id, INF))
				var out := maxf(absf(away) - deck["length"] * 0.5, 0.0)
				ask.transform = Transform3D(Basis.IDENTITY, deck["at"] - deck["way"] * away + Vector3.UP * (12.0 + out * 0.12))
				# Rock further than 125 m before a deck is levels' own choice: a way in may bend.
				var met := space.intersect_shape(ask, 4).filter(func(hit: Dictionary) -> bool: return (away < 125.0 and not cliff) or hit["collider"].name != "Rock")
				t.equal(met.size(), 0, "%s: free way to %s, %d m before it: %s" % [called, id, away, met])
		Game.to_harbour()


## On 25 December 2026 the decks' boards ended at 900 m together with the plants, and only their struts were left.
func test_decks_are_seen_as_far_as_their_island(t: Check) -> void:
	var seen := 0
	var wanted := 0
	var on_map: Dictionary = IslandMaker.read(IslandMaker.MAP)["islands"]
	for id: String in on_map:
		wanted += on_map[id].get("decks", {}).size()
		var made := load(IslandMaker.file(id, on_map[id])) as BakedIsland
		if made.things == null:
			continue
		var faces := made.things.get_faces()
		for solid: Array in made.solids:
			if solid.size() > 2:
				seen += 1
				var back := (solid[0] as Transform3D).affine_inverse()
				var half := (solid[1] as Vector3) * 0.5
				var room := AABB(-half, half * 2.0).grow(0.4)
				var near: PackedVector3Array = []
				for i in range(0, faces.size(), 3):
					if room.has_point(back * ((faces[i] + faces[i + 1] + faces[i + 2]) / 3.0)):
						near.append_array([back * faces[i], back * faces[i + 1], back * faces[i + 2]])
				var held := 0
				var asked := 0
				for x in range(ceili(-half.x) + 1, floori(half.x)):
					for z in range(ceili(-half.z) + 1, floori(half.z)):
						asked += 1
						for i in range(0, near.size(), 3):
							if Geometry3D.ray_intersects_triangle(Vector3(x + 0.13, half.y + 0.6, z + 0.13), Vector3.DOWN, near[i], near[i + 1], near[i + 2]) != null:
								held += 1
								break
				t.ok(held > asked * 0.9, "%s: %d of %d places on a deck have boards in the mesh that is seen from afar" % [id, held, asked])
	t.ok(seen == wanted and seen > 0, "%d decks of the map's %d" % [seen, wanted])


## Steam means that somebody is home. It must never be taken for lift.
func test_steam_and_wheels_tell_the_truth(t: Check) -> void:
	var flights := _flights()
	for called: String in flights:
		Game.load_progress("")
		Game.start_flight(called, 1)
		var map := LaneMap.new(flights[called])
		var warm := map.air().filter(func(air: Dictionary) -> bool: return air["kind"] == "warm")
		for island: Node in Game.world.sky.find_children("*", "SkyIsland", true, false) + Game.world.sky.get_children():
			if not island is SkyIsland:
				continue
			for vent: Array in (island as SkyIsland).vents(warm):
				var at: Vector3 = (island as SkyIsland).position + vent[0]
				for air: Dictionary in warm:
					for far: float in [0.0, 12.0, 24.0, 36.0]: # as far as the wind takes a puff
						t.ok(Vector2(at.x + far - air["at"][0], at.z + far * 0.25 - air["at"][1]).length() > LaneMap.warm_radius(air) + 8.0, "%s: no steam near %s, found at %s" % [called, air["id"], at])
			if island.name == "sunday":
				t.equal((island as SkyIsland).baked.vents.size(), 0, "nobody is home on Sunday")
			if island.name == "doorstep":
				t.ok((island as SkyIsland).vents(warm).size() > 5, "somebody is home on Doorstep")
		Game.to_harbour()
	var turns := func(called: String, alive: bool, steam: float) -> float:
		var shown := SkyPieces.show(called, [Transform3D.IDENTITY], {}, alive, steam)
		var paint: Material = shown[0].material_override if shown[0].material_override != null else shown[0].multimesh.mesh.surface_get_material(0)
		var spin: Variant = (paint as ShaderMaterial).get_shader_parameter("spin")
		shown[0].free()
		return 0.0 if spin == null else spin # the shader's own value is 0
	t.ok(turns.call("wheel", true, 1.0) != 0.0, "a harbour's wheel turns")
	t.equal(turns.call("wheel", true, 0.0), 0.0, "not when the springs are cold")
	t.equal(turns.call("wheel", false, 1.0), 0.0, "not on a left island")
	t.ok(turns.call("clock_hand", false, 0.0) != 0.0, "Fergus winds his clock all the same")


func test_a_flight_starts_quickly(t: Check) -> void:
	Game.load_progress("")
	Game.start_flight("the_letter", 1)
	Game.to_harbour()
	var start := Time.get_ticks_usec()
	Game.start_flight("the_letter", 1)
	t.ok(Time.get_ticks_usec() - start < 1_500_000, "a second start takes %d ms" % ((Time.get_ticks_usec() - start) / 1000))
	Game.to_harbour()


## Without a window: everything near enough to be drawn, in all directions at once, on a grid over every island of
## flights 1 to 3. No picture shows all of it, so this is not the limit for a picture. It stops a place from growing
## heavy unseen: the limit is just above the heaviest place when it was last set (see MOST).
func test_triangles_all_round(t: Check) -> void:
	var seen_before := WorldSky.always_visible
	WorldSky.always_visible = true
	for flight: String in ["the_letter", "pascos_stairs", "first_whistle"]:
		Game.load_progress("")
		Game.start_flight(flight, 1)
		var ranged := _ranged()
		var most := 0
		var where := Vector3.ZERO
		for island: Node3D in Game.world.sky.find_children("*", "SkyIsland", true, false):
			for x: float in [-150.0, -75.0, 0.0, 75.0, 150.0]:
				for z: float in [-150.0, -75.0, 0.0, 75.0, 150.0]:
					for up: float in [-20.0, 60.0]:
						var eye := island.position + Vector3(x, up, z)
						var sum := _drawn_from(eye, ranged)
						if sum > most:
							most = sum
							where = eye
		print("COUNT all round, %s: at most %d triangles, at %s" % [flight, most, where])
		t.ok(most > 100_000 and most < MOST, "%s: %d triangles near %s" % [flight, most, where])
		Game.to_harbour()
	WorldSky.always_visible = seen_before


## Everything with a mesh: [node, its box's middle in the world, triangles of one of it].
func _ranged() -> Array:
	var found := []
	var counted := {}
	for node: GeometryInstance3D in Game.world.sky.find_children("*", "GeometryInstance3D", true, false):
		var mesh: Mesh = (node as MeshInstance3D).mesh if node is MeshInstance3D else (node as MultiMeshInstance3D).multimesh.mesh if node is MultiMeshInstance3D else null
		if mesh == null or node.layers == World.MIRROR_ONLY:
			continue
		if not counted.has(mesh):
			counted[mesh] = mesh.get_faces().size() / 3
		var box := node.custom_aabb if node.custom_aabb.has_volume() else node.get_aabb() # as the engine measures
		found.append([node, (node.global_transform * box).get_center(), counted[mesh]])
	return found


func _drawn_from(eye: Vector3, ranged: Array) -> int:
	for swap in Game.world.sky.find_children("*", "SkyNearFar", true, false):
		(swap as SkyNearFar).sort_for(eye)
	var sum := 0
	for one: Array in ranged:
		var node: GeometryInstance3D = one[0]
		var far: float = (one[1] as Vector3).distance_to(eye)
		if not node.is_visible_in_tree() or far < node.visibility_range_begin or (node.visibility_range_end > 0.0 and far > node.visibility_range_end):
			continue
		var times := 1
		if node is MultiMeshInstance3D:
			var many := (node as MultiMeshInstance3D).multimesh
			times = many.visible_instance_count if many.visible_instance_count >= 0 else many.instance_count
		sum += one[2] * times
	return sum


## The real pictures, in a window: at most 800,000 triangles and 200 draws each, shadows not counted
## (project/kitewake/architecture.md has the reason). Only the player's own view counts here. The mirror draws the
## world once more in every third picture; it is in the line's last numbers, but in none of the limits.
## The ordinary run looks at the heaviest places only. Before islands are handed over: --every-place, four minutes.
func test_drawn_heaviest_places(t: Check) -> void:
	var places := {"the_letter": [["street, north", -150, 130, 150, 0], ["street, east", -150, 130, 150, 90], ["street, south", -150, 130, 150, 180], ["street, west", -150, 130, 150, 270], ["bowl", 80, 150, 1170, -60]]}
	if "--every-place" in OS.get_cmdline_user_args():
		places["the_letter"].append_array([["start", 0, 285, 2380, 0], ["dive", 6, 200, 1700, 0], ["deck", 45, 200, 250, -10]])
		places["pascos_stairs"] = [["first air", 0, 158, -45, -15], ["lower street", -135, 125, 265, 0], ["back home", 60, 240, -420, 200]]
		places["first_whistle"] = [["start", 40, 250, 1580, 0], ["from the south", 120, 330, 1800, 0], ["from the north", 40, 330, 560, 180], ["from the east", 560, 300, 1200, 270]]
	await _pictures(t, places)


func _pictures(t: Check, places: Dictionary) -> void:
	Game.load_progress("")
	var seen_before := WorldSky.always_visible
	WorldSky.always_visible = true
	var view := Game.get_viewport().get_viewport_rid()
	for flight: String in places:
		Game.start_flight(flight, 1)
		for place: Array in places[flight]:
			Game.world.put(Game.world.player, {"position": [place[1], place[2] + 500, place[3]], "yaw": place[4]}) # only after a long jump the camera looks the new way at once
			await t.ticks(2)
			Game.world.put(Game.world.player, {"position": [place[1], place[2], place[3]], "yaw": place[4]})
			await t.ticks(3)
			await RenderingServer.frame_post_draw
			var seen: Array[int] = []
			for kind: RenderingServer.ViewportRenderInfoType in [RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW]:
				for what: RenderingServer.ViewportRenderInfo in [RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME]:
					seen.append(RenderingServer.viewport_get_render_info(view, kind, what))
			print("COUNT %s, %s: view %d draws, %d triangles; shadows %d triangles; whole frame with kites, mirror and words %d draws, %d triangles" % [flight, place[0], seen[0], seen[1], seen[3],
					RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
			var ahead := -Game.get_viewport().get_camera_3d().global_basis.z
			var kite := (Game.world.player as Node3D).global_position
			t.ok(kite.distance_to(Vector3(place[1], place[2], place[3])) < 25.0 and Vector2(ahead.x, ahead.z).dot(Vector2(sin(deg_to_rad(place[4])), -cos(deg_to_rad(place[4])))) > 0.5,
					"%s: the picture shows what it should, not %s from %s" % [place[0], ahead, kite])
			t.ok(seen[1] > 0 and seen[1] < 800_000, "%s: %d triangles" % [place[0], seen[1]])
			t.ok(seen[0] < 200, "%s: %d draws" % [place[0], seen[0]])
		Game.to_harbour()
	WorldSky.always_visible = seen_before


## The mirror's own picture: at most 60 draws and 150,000 triangles, no shadows. Every place is a heavy one.
func test_drawn_mirror(t: Check) -> void:
	t.equal([SkyLight.MIRROR_ONLY, SkyLight.MAIN_ONLY], [World.MIRROR_ONLY, World.MAIN_ONLY], "the same layers as in World")
	Game.load_progress("")
	var seen_before := WorldSky.always_visible
	WorldSky.always_visible = true
	var view := SubViewport.new()
	view.size = Vector2i(200, 200)
	view.positional_shadow_atlas_size = 0
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	Game.add_child(view)
	view.world_3d = Game.get_viewport().find_world_3d()
	var camera := Camera3D.new()
	camera.fov = 62.0
	camera.far = 700.0
	camera.cull_mask = 1 | World.MIRROR_ONLY
	view.add_child(camera)
	for place: Array in [["nine_to_me", Vector3(-160, 172, 0), 180], ["five_in_a_day", Vector3(0, 190, -79), 120], ["pascos_stairs", Vector3(0, 158, -45), 120]]:
		Game.start_flight(place[0], 1)
		camera.global_transform = Transform3D(Basis(Vector3.UP, deg_to_rad(place[2])), place[1])
		await t.ticks(3)
		await RenderingServer.frame_post_draw
		var seen: Array[int] = []
		for kind: RenderingServer.ViewportRenderInfoType in [RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW]:
			for what: RenderingServer.ViewportRenderInfo in [RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME]:
				seen.append(RenderingServer.viewport_get_render_info(view.get_viewport_rid(), kind, what))
		print("COUNT mirror, %s: %d draws, %d triangles; shadows %d triangles" % [place[0], seen[0], seen[1], seen[3]])
		t.ok(seen[0] <= 60 and seen[1] > 1000 and seen[1] <= 150_000 and seen[3] == 0, "%s: %s" % [place[0], seen])
		Game.to_harbour()
	view.free()
	WorldSky.always_visible = seen_before


## What stands on Doorstep is left out from below its edge, where rock lies between, and only there.
func test_brow_hides_only_behind_rock(t: Check) -> void:
	var flight: Dictionary = IslandMaker.read("res://flights/the_letter.json")
	var baked := SkyIsland.finished("doorstep", LaneMap.new(flight).islands()["doorstep"])
	var brow := SkyBrow.new()
	brow.slices = baked.brow
	var middle := IslandMaker.middle(LaneMap.new(flight).islands()["doorstep"])
	var below := Vector3(-154.9, 131.7, 150.0) - middle
	var ground := baked.near_rock.get_aabb()
	var hidden := 0
	for at: Transform3D in baked.pieces["house_small"]:
		hidden += int(brow.behind_rock(below, at.origin + Vector3.UP))
		t.ok(not brow.behind_rock(at.origin + Vector3(0.0, 60.0, 0.0), at.origin + Vector3.UP), "from above every house is seen")
		t.ok(not brow.behind_rock(below, at.origin + Vector3.UP * ground.size.y * 2.0), "and so is what is far above the rock")
	t.ok(hidden > 3, "from the lower street, houses above are behind rock: %d" % hidden)
	brow.free()


## Who watches the Gorge comes only with a flight that says so, and hides nothing of the island by coming.
func test_a_flight_may_show_more(t: Check) -> void:
	var place: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://flights/map.json"))["islands"]["doorstep"]
	var usual := SkyIsland.finished("doorstep", place)
	t.ok(usual.loose.has("watchers"), "the watchers are a part of their own")
	t.equal(SkyIsland.parts_of("doorstep", place), ["alive"], "as it always is")
	var shown := place.duplicate()
	shown["also"] = ["watchers"]
	t.equal(SkyIsland.parts_of("doorstep", shown), ["alive", "watchers"], "with them")
	t.equal(IslandMaker.key("doorstep", shown), IslandMaker.key("doorstep", place), "no other bake for it")
	t.ok(usual.with(["alive", "watchers"]).pieces.size() >= usual.pieces.size(), "nothing is lost")

extends RefCounted
## The real sky: finished islands fit the map, air answers as LaneMap says, rock and decks are solid.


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
			for point: Dictionary in kite.get("path", []):
				if point.has("fly"):
					points["%s's %s" % [kite["id"], point.get("name", "?")]] = LaneMap.point(point["fly"])
		for step: Dictionary in flights[called]["steps"]:
			if step.get("piece", "") in ["goto", "carry"] and step.has("place") and not map.decks().has(step["place"]):
				points[step["place"]] = map.place(step["place"])
		for where: String in points:
			ask.transform = Transform3D(Basis.IDENTITY, points[where])
			t.equal(space.intersect_shape(ask).size(), 0, "%s: 6 m free round %s" % [called, where])
		Game.to_harbour()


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
				var out := maxf(absf(away) - deck["length"] * 0.5, 0.0)
				ask.transform = Transform3D(Basis.IDENTITY, deck["at"] - deck["way"] * away + Vector3.UP * (12.0 + out * 0.12))
				# Rock further than 125 m before a deck is levels' own choice: a way in may bend.
				var met := space.intersect_shape(ask, 4).filter(func(hit: Dictionary) -> bool: return away < 125.0 or hit["collider"].name != "Rock")
				t.equal(met.size(), 0, "%s: free way to %s, %d m before it: %s" % [called, id, away, met])
		Game.to_harbour()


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
		var spin: float = shown[0].material_override.get_shader_parameter("spin")
		shown[0].free()
		return spin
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


## 800,000 triangles in a picture. In a window (any test program with --check=test_sky_world.gd:test_triangles)
## the real pictures are counted. Without one, a sum of everything near at once, which no picture can exceed.
func test_triangles(t: Check) -> void:
	Game.load_progress("")
	var seen_before := WorldSky.always_visible
	WorldSky.always_visible = true
	var start := Time.get_ticks_msec()
	Game.start_flight("the_letter", 1)
	print("COUNT first start %d ms" % (Time.get_ticks_msec() - start))
	if DisplayServer.get_name() == "headless":
		var sum := 0
		for node: GeometryInstance3D in Game.world.sky.find_children("*", "GeometryInstance3D", true, false):
			if node is MeshInstance3D and node.visibility_range_begin == 0.0:
				sum += node.mesh.get_faces().size() / 3
			elif node is MultiMeshInstance3D:
				var many := (node as MultiMeshInstance3D).multimesh
				sum += many.mesh.get_faces().size() / 3 * many.instance_count
		print("COUNT all at once %d triangles" % sum)
		t.ok(sum > 100_000 and sum < 1_600_000, "everything of flight 1 at once: %d triangles" % sum)
	else:
		var view := Game.get_viewport().get_viewport_rid()
		for place: Array in [["start", 0, 285, 2380, 0], ["dive", 6, 200, 1700, 0], ["arch", 0, 110, 1700, 0], ["bowl", 80, 150, 1170, -60], ["deck", 45, 200, 250, -10]]:
			Game.world.put(Game.world.player, {"position": [place[1], place[2], place[3]], "yaw": place[4]})
			await t.ticks(3)
			await RenderingServer.frame_post_draw
			var seen: Array[int] = []
			for kind: RenderingServer.ViewportRenderInfoType in [RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW]:
				for what: RenderingServer.ViewportRenderInfo in [RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME]:
					seen.append(RenderingServer.viewport_get_render_info(view, kind, what))
			print("COUNT %s: view %d draws, %d triangles; shadows %d triangles; whole frame with kites, mirror and words %d draws, %d triangles" % [place[0], seen[0], seen[1], seen[3],
					RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
			t.ok(seen[1] > 0 and seen[1] < 800_000, "%s: %d triangles" % [place[0], seen[1]])
			t.ok(seen[0] < 150, "%s: %d draws" % [place[0], seen[0]])
		# What the shadow under the kite costs: the same picture with and without it, in turns.
		var took: Array[float] = [0.0, 0.0]
		Game.world.put(Game.world.player, {"position": [0, 156, 20], "yaw": 0})
		Game.world.sky.set_process(false)
		for i in 24:
			SkyLight.tell(&"kite_at", Vector4(0.0, 156.0, 20.0, 0.0) if i % 2 == 0 else SkyLight.NO_KITE)
			await RenderingServer.frame_post_draw
			var from := Time.get_ticks_usec()
			await RenderingServer.frame_post_draw
			took[i % 2] += (Time.get_ticks_usec() - from) / 12000.0
		print("COUNT a frame with the kite's shadow %.1f ms, without %.1f ms" % [took[0], took[1]])
		Game.world.sky.set_process(true)
	WorldSky.always_visible = seen_before
	Game.to_harbour()

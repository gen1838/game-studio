extends RefCounted
## The painted look (D45 to D47): the world has no lines, people keep thin ones, and the way out of a cloud has no step.


func test_every_hour_has_its_light(t: Check) -> void:
	for hour: Dictionary in SkyLight.HOURS:
		for light: String in ["su", "sk", "gr"]:
			t.ok(hour.has(light) and (hour[light] as Array).size() == 3, "%s o'clock says %s" % [hour["h"], light])
		var sky: Array = hour["sk"]
		t.ok(sky[2] >= sky[0], "%s o'clock: shade is cool, its light comes from the sky" % hour["h"])


func test_the_world_has_no_lines(t: Check) -> void:
	WorldSky.always_visible = true # without a window the sky makes only what can be hit
	Game.load_progress("")
	Game.start_flight("the_letter", 1)
	await t.ticks(2)
	var things := 0
	for node: GeometryInstance3D in Game.world.sky.find_children("*", "GeometryInstance3D", true, false):
		things += 1
		var paint := node.material_override as ShaderMaterial
		t.ok(paint == null or not "ink" in paint.shader.resource_path.get_file(), "%s has no ink" % node.name)
	t.ok(things > 20, "there is a world: %d things" % things)
	var lined := 0
	for node: GeometryInstance3D in (Game.world.player as Node3D).find_children("*", "GeometryInstance3D", true, false):
		var paint := node.material_override as ShaderMaterial
		if paint != null and "kite_line" in paint.shader.resource_path:
			lined += 1
		if node is MeshInstance3D and node.find_parent("KiteModel*") != null:
			t.equal(node.layers, SkyLight.LAND_LAYER, "%s: the player's wing shades the pilot" % node.name)
	t.ok(lined > 0, "the player keeps her lines")
	Game.to_harbour()
	WorldSky.always_visible = false


## On 28 December 2026 sea and island came out of a cloud within one frame: two shaders had a step just above "no cloud".
func test_drawn_no_step_out_of_a_cloud(t: Check) -> void:
	Game.load_progress("")
	Game.start_flight("the_letter", 1)
	Game.world.put(Game.world.player, {"position": [-17, 209, 330], "yaw": 0})
	await t.ticks(4)
	var sky: Node = Game.world.sky
	Game.get_tree().paused = true
	sky.set_process(false)
	sky.set_physics_process(false)
	var before: PackedByteArray = []
	var steps: Array[float] = []
	for i in 9: # the edge of a cloud, from clear air inwards. The step was between 0.28 and 0.32
		var amount: float = [0.24, 0.27, 0.29, 0.301, 0.31, 0.33, 0.36, 0.39, 0.42][i]
		(sky.get(&"light") as SkyLight).set_inside_cloud(amount, 25.0, 10.0)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var picture := Game.get_viewport().get_texture().get_image()
		picture.resize(96, 54, Image.INTERPOLATE_BILINEAR)
		picture.convert(Image.FORMAT_RGB8)
		var now := picture.get_data()
		if not before.is_empty():
			var sum := 0
			for k in now.size():
				sum += absi(now[k] - before[k])
			steps.append(sum / float(now.size()))
		before = now
	print("COUNT out of a cloud: ", steps)
	t.ok(steps.max() < 2.0, "no step while a cloud thins: %s" % [steps])
	t.ok(steps[2] < 1.0 and steps[3] < 1.0, "and none just above 0.3: %s, %s" % [steps[2], steps[3]])
	sky.set_process(true)
	sky.set_physics_process(true)
	Game.get_tree().paused = false
	Game.to_harbour()

extends RefCounted
func test_look(t: Check) -> void:
	Game.load_progress("")
	WorldSky.always_visible = true
	Game.start_flight("the_letter", 1)
	var view := Game.get_viewport().get_viewport_rid()
	var S := "/tmp/claude-0/s/599889995537/scratchpad/"
	await t.ticks(3)
	var land := ShaderMaterial.new(); land.shader = Shader.new(); land.shader.code = FileAccess.get_file_as_string(S + "plain_land.gdshader")
	var thing := ShaderMaterial.new(); thing.shader = Shader.new(); thing.shader.code = FileAccess.get_file_as_string(S + "plain_things.gdshader")
	print("MIRROR new ", t.tree.get_nodes_in_group("look_new").size(), " old ", t.tree.get_nodes_in_group("look_old").size())
	var off: Array[float] = []
	for grass: SkyGrass in t.tree.root.find_children("Grass", "SkyGrass", true, false):
		for field in grass.island.grass:
			var b := grass.island.grass[field]
			for i in range(0, b.size(), 16 * 40):
				var at := grass.global_position + Vector3(b[i + 3], b[i + 7], b[i + 11])
				var ray := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 1.5, at + Vector3.DOWN * 3.0, 1)
				var hit := Game.world.get_world_3d().direct_space_state.intersect_ray(ray)
				off.append(absf(hit["position"].y - at.y) if not hit.is_empty() else 9.0)
	off.sort()
	print("MIRROR ground differs, %d places: half under %.2f m, 95 in 100 under %.2f, 99 under %.2f" % [off.size(), off[off.size() / 2], off[off.size() * 95 / 100], off[off.size() * 99 / 100]])
	for look: String in OS.get_environment("LOOKS").split(","):
		for node: Node3D in t.tree.get_nodes_in_group("look_new"):
			node.visible = look != "old"
			if node is MeshInstance3D: node.material_override = land if (node.material_override as ShaderMaterial).shader.resource_path.ends_with("land.gdshader") else thing if node.material_override.shader.resource_path.ends_with("paint.gdshader") else node.material_override
		for node: Node3D in t.tree.get_nodes_in_group("look_old"): node.visible = look == "old"
		if look != "old":
			for node in Game.world.sky.find_children("*", "GeometryInstance3D", true, false):
				if node.name.begins_with("Outline") or node.name.begins_with("Lines") or (node.material_override is ShaderMaterial and "ink" in node.material_override.shader.resource_path): node.layers = 0
		for place: Array in [["east", 90], ["south", 180], ["west", 270], ["north", 0]]:
			Game.world.put(Game.world.player, {"position": [-150, 630, 150], "yaw": place[1]})
			await t.ticks(2)
			Game.world.put(Game.world.player, {"position": [-150, 130, 150], "yaw": place[1]})
			await t.ticks(3)
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			print("MIRROR %s %s view %d draws %d triangles" % [look, place[0], RenderingServer.viewport_get_render_info(view, 0, 2), RenderingServer.viewport_get_render_info(view, 0, 1)])
			if place[0] == "east": Game.get_viewport().get_texture().get_image().save_png(S + "cams/look_%s_east.png" % look)
		if look == "old": continue
		var camera := Camera3D.new()
		camera.fov = 50.0; camera.far = 20000.0; camera.cull_mask &= ~4
		Game.world.add_child(camera)
		for layer: Node in t.tree.root.find_children("*", "CanvasLayer", true, false): (layer as CanvasLayer).visible = false
		for shot: Array in JSON.parse_string(FileAccess.get_file_as_string(S + "newcams.json")):
			var middle: Vector3 = Game.world.sky.find_children(shot[1], "SkyIsland", true, false)[0].position
			camera.look_at_from_position(middle + Vector3(shot[2][0], shot[2][1], shot[2][2]), middle + Vector3(shot[3][0], shot[3][1], shot[3][2]))
			camera.make_current()
			await t.ticks(3)
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			Game.get_viewport().get_texture().get_image().save_png(S + "cams/new_%s.png" % shot[0])
			for node in t.tree.root.find_children("Grass", "SkyGrass", true, false): print("MIRROR ", shot[0], " ", node.get_parent().name, " tufts ", node.near.multimesh.visible_instance_count, " + ", node.far.multimesh.visible_instance_count)
		camera.queue_free()
	t.ok(true, "done")

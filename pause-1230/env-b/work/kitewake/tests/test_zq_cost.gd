extends RefCounted
## Draws of the quilt island part by part. Environment B only.
func test_cost(t: Check) -> void:
	Game.load_progress("")
	WorldSky.always_visible = true
	Game.start_flight("zz_q", 1)
	await t.ticks(3)
	var camera := Camera3D.new()
	camera.far = 20000.0; camera.cull_mask &= ~4
	Game.world.add_child(camera)
	var middle := Vector3(20, 210, 4000)
	camera.look_at_from_position(middle + Vector3(112, 20, -62), middle + Vector3(58, 3, 4))
	camera.make_current()
	var island := Game.world.sky.find_children("long_breath_quilts", "SkyIsland", true, false)[0] as Node3D
	var count := func() -> Array:
		await t.ticks(4)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var view := Game.get_viewport().get_viewport_rid()
		return [RenderingServer.viewport_get_render_info(view, 0, 2), RenderingServer.viewport_get_render_info(view, 0, 1), RenderingServer.viewport_get_render_info(view, 1, 2)]
	print("MIRROR all %s" % [await count.call()])
	for one: Node in island.find_children("*", "GeometryInstance3D", true, false):
		var part := one as GeometryInstance3D
		if not part.visible: continue
		part.visible = false
		print("MIRROR without %s %s: %s" % [part.name, part.material_override.shader.resource_path.get_file() if part.material_override is ShaderMaterial else "", await count.call()])
		part.visible = true
	island.visible = false
	print("MIRROR without the island %s" % [await count.call()])
	t.ok(true, "done")

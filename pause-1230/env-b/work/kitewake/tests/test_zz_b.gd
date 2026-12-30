extends RefCounted
## Pictures for environment B only. Not handed over.
const S := "/tmp/claude-0/s/599889995537/scratchpad/env-b/"
func test_cams(t: Check) -> void:
	Game.load_progress("")
	WorldSky.always_visible = true
	var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(S + "cams.json"))
	Game.start_flight(all.get("flight", "zz_b"), 1)
	await t.ticks(3)
	var camera := Camera3D.new()
	camera.far = 20000.0; camera.cull_mask &= ~4
	Game.world.add_child(camera)
	for layer: Node in t.tree.root.find_children("*", "CanvasLayer", true, false): (layer as CanvasLayer).visible = false
	for one: Dictionary in all["cams"]:
		camera.fov = one.get("fov", 60.0)
		var middle: Vector3 = Game.world.sky.find_children(one["island"], "SkyIsland", true, false)[0].position
		var a: Array = one["from"]; var b: Array = one["to"]
		if one.has("eye"): # stands on the ground, eyes at this height; "to" is measured from there too
			var top := middle + Vector3(a[0], 9.0, a[2])
			var hit := Game.world.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(top, top + Vector3.DOWN * 40.0, 1))
			var ground: float = hit["position"].y - middle.y if not hit.is_empty() else 0.0
			print("MIRROR %s stands on y %.1f, %s" % [one["name"], ground, hit["collider"].name if not hit.is_empty() else "nothing"])
			a = [a[0], ground + one["eye"], a[2]]; b = [b[0], ground + b[1], b[2]]
		camera.look_at_from_position(middle + Vector3(a[0], a[1], a[2]), middle + Vector3(b[0], b[1], b[2]))
		camera.make_current()
		if one.has("cloud"):
			Game.world.sky.lower_cloud(int(one["cloud"]))
			await t.ticks(int(one.get("wait", 13) * 60))
		await t.ticks(4)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var view := Game.get_viewport().get_viewport_rid()
		print("MIRROR %s %d draws %d triangles" % [one["name"], RenderingServer.viewport_get_render_info(view, 0, 2), RenderingServer.viewport_get_render_info(view, 0, 1)])
		Game.get_viewport().get_texture().get_image().save_png(S + "pics/%s.png" % one["name"])
	t.ok(true, "done")

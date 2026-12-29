extends RefCounted
## Pictures for environment B only. Not handed over.
const S := "/tmp/claude-0/s/599889995537/scratchpad/env-b/"
func test_cams(t: Check) -> void:
	Game.load_progress("")
	WorldSky.always_visible = true
	var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(S + "cams.json"))
	var look: Node = t.tree.get_first_node_in_group("look_switch")
	print("MIRROR switch ", look)
	if all.get("soft", false):
		SoftLook.turn(true)
	Game.start_flight(all.get("flight", "zz_b"), 1)
	await t.ticks(3)
	if all.get("soft", false):
		for node: Node3D in t.tree.get_nodes_in_group("look_new"): node.visible = true
		for node: Node3D in t.tree.get_nodes_in_group("look_old"): node.visible = false
	var camera := Camera3D.new()
	camera.far = 20000.0; camera.cull_mask &= ~4
	Game.world.add_child(camera)
	for layer: Node in t.tree.root.find_children("*", "CanvasLayer", true, false): (layer as CanvasLayer).visible = false
	for one: Dictionary in all["cams"]:
		camera.fov = one.get("fov", 60.0)
		var middle: Vector3 = Game.world.sky.find_children(one["island"], "SkyIsland", true, false)[0].position
		var a: Array = one["from"]; var b: Array = one["to"]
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

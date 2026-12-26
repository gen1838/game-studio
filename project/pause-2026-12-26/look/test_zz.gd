extends RefCounted
func test_drawn_barnaby(t: Check) -> void:
	Game.load_progress("")
	var view := Game.get_viewport().get_viewport_rid()
	Game.start_flight("the_letter", 1)
	var other := KiteModel.new(); Game.world.add_child(other); other.setup("barnaby")
	for place: Array in [["street, east", -150, 130, 150, 90], ["street, south", -150, 130, 150, 180], ["street, west", -150, 130, 150, 270], ["bowl", 80, 150, 1170, -60]]:
		Game.world.put(Game.world.player, {"position": [place[1], place[2] + 500, place[3]], "yaw": place[4]})
		await t.ticks(2)
		var said := ""
		for shown: bool in [false, true]:
			Game.world.put(Game.world.player, {"position": [place[1], place[2], place[3]], "yaw": place[4]})
			var eye := Game.get_viewport().get_camera_3d()
			other.visible = shown
			for i in 4:
				other.global_position = eye.global_position - eye.global_basis.z * 30.0
				other.pose(34.0, 0.0, 1.0, false, 0.0, 1.0 / 60.0)
				await t.ticks(1)
			await RenderingServer.frame_post_draw
			said += "%s %d draws %d triangles; " % ["with" if shown else "without", RenderingServer.viewport_get_render_info(view, 0, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME), RenderingServer.viewport_get_render_info(view, 0, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)]
		print("COUNT ", place[0], ": ", said)
	Game.to_harbour()
	var glass := SubViewport.new(); glass.size = Vector2i(200, 200); glass.positional_shadow_atlas_size = 0; glass.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	Game.add_child(glass); glass.world_3d = Game.get_viewport().find_world_3d()
	var back := Camera3D.new(); back.fov = 62.0; back.far = 700.0; back.cull_mask = 1 | World.MIRROR_ONLY; glass.add_child(back)
	for place: Array in [["nine_to_me", Vector3(-160, 172, 0), 180], ["five_in_a_day", Vector3(0, 190, -79), 120], ["pascos_stairs", Vector3(0, 158, -45), 120]]:
		Game.start_flight(place[0], 1)
		other = KiteModel.new(); Game.world.add_child(other); other.setup("barnaby")
		back.global_transform = Transform3D(Basis(Vector3.UP, deg_to_rad(place[2])), place[1])
		other.global_position = back.global_position - back.global_basis.z * 40.0
		var said := ""
		for shown: bool in [false, true]:
			other.visible = shown
			await t.ticks(3)
			await RenderingServer.frame_post_draw
			said += "%s %d draws %d triangles; " % ["with" if shown else "without", RenderingServer.viewport_get_render_info(glass.get_viewport_rid(), 0, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME), RenderingServer.viewport_get_render_info(glass.get_viewport_rid(), 0, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)]
		print("COUNT mirror ", place[0], ": ", said)
		Game.to_harbour()
	t.ok(true, "")
	glass.free()

extends RefCounted
## The limits of test_sky_world.gd, with a rival in the picture: there the player is alone.


## Barnaby races the player into Doorstep in the first flight. Close by he is at his heaviest, inked all round.
func test_drawn_street_with_rival(t: Check) -> void:
	Game.load_progress("")
	var view := Game.get_viewport().get_viewport_rid()
	Game.start_flight("the_letter", 1)
	for place: Array in [["east", 90], ["south", 180], ["west", 270], ["north", 0]]:
		Game.world.put(Game.world.player, {"position": [-150, 630, 130], "yaw": place[1]}) # only after a long jump the camera looks the new way at once
		await t.ticks(2)
		var rival := KiteModel.new()
		Game.world.add_child(rival)
		rival.setup("barnaby")
		var alone := 0
		for shown: bool in [false, true]:
			rival.visible = shown
			Game.world.put(Game.world.player, {"position": [-150, 130, 150], "yaw": place[1]}) # each time, because he flies on
			await t.ticks(3)
			var eye := Game.get_viewport().get_camera_3d()
			rival.global_position = eye.global_position - eye.global_basis.z * 14.0
			rival.pose(34.0, 0.0, 1.0, false, 0.0, 0.0)
			await RenderingServer.frame_post_draw
			var draws := RenderingServer.viewport_get_render_info(view, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
			var triangles := RenderingServer.viewport_get_render_info(view, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)
			print("COUNT street, %s, %s: %d draws, %d triangles" % [place[0], "with a rival" if shown else "alone", draws, triangles])
			if not shown:
				alone = triangles
				continue
			t.ok(triangles > alone + 1000, "street, %s: the rival is in the picture" % place[0])
			t.ok(draws < 200, "street, %s, with a rival: %d draws" % [place[0], draws])
			t.ok(triangles < 800_000, "street, %s, with a rival: %d triangles" % [place[0], triangles])
		rival.free()
	Game.to_harbour()

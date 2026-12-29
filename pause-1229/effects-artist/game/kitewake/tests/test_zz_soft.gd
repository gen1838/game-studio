extends RefCounted
## Private. The sign of warm air at measured distances, before sky, cloud and rock, in the old and in the new look.
const OUT := "/tmp/claude-0/s/599889995537/scratchpad/effects-artist/out/soft/"
func _shot(called: String, frames := 2) -> void:
	RenderingServer.render_loop_enabled = true
	for k in frames:
		await RenderingServer.frame_post_draw
	Game.get_viewport().get_texture().get_image().save_png(OUT + called + ".png")
	RenderingServer.render_loop_enabled = false
func test_soft(t: Check) -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	Game.load_progress("")
	Game.start_flight("the_letter", 1)
	RenderingServer.render_loop_enabled = false
	var sky: Node = Game.world.sky
	sky.set_process(true)
	var i := 0
	for one: Node3D in Game.world.kites():
		Game.world.put(one, {"position": [4000 + i * 200, 400, 6000]})
		one.set_physics_process(false)
		i += 1
	for own: Node in Game.world.find_children("*", "SeedsLook", true, false):
		(own as Node3D).visible = false
	for hud: Node in Game.get_tree().root.find_children("*", "CanvasLayer", true, false):
		(hud as CanvasLayer).visible = false
	var cam := Camera3D.new()
	cam.fov = 60.0
	cam.near = 0.25
	cam.far = 5000.0
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	Game.world.add_child(cam)
	var sea: float = Game.world.sea_level
	var column := SeedsLook.column(Vector3.ZERO, 60.0, 400.0 - sea, 8.0, 240)
	Game.world.add_child(column)
	print("FILM sea %.0f" % sea)
	var views := {
		"sky": [Vector3(900, 330, 1500), 25.0, 14.0],
		"cloud": [Vector3(900, 330, 1500), 25.0, -16.0],
		"rock": [Vector3(70, 130, 2500), 0.0, 2.0],
	}
	var switch: Node = Game.get_node("/root/LookSwitch")
	var looks: PackedStringArray = OS.get_environment("LOOKS").split(",")
	var hours: PackedStringArray = OS.get_environment("HOURS").split(",")
	for look in looks:
		SoftLook.turn(look != "old")
		SoftLook.fx(look == "mine")
		switch.call(&"refresh")
		for hour in hours:
			sky.get(&"light").call(&"set_hour", float(hour), 0.0)
			sky.set(&"_hour_from", float(hour))
			for view: String in views:
				var began := Time.get_ticks_msec()
				var from: Vector3 = views[view][0]
				cam.position = from
				cam.rotation = Vector3(deg_to_rad(views[view][2]), deg_to_rad(-views[view][1]), 0)
				cam.make_current()
				await _shot("warm", 2)
				var ahead := Vector3(sin(deg_to_rad(views[view][1])), 0, -cos(deg_to_rad(views[view][1])))
				for far: float in ([90.0, 300.0] if view == "sky" else [300.0]):
					var foot := from + ahead * far
					column.position = Vector3(foot.x, sea, foot.z)
					column.visible = true
					await t.ticks(2)
					await _shot("%s_%s_%s_%d_on" % [look, hour, view, int(far)], 1)
					column.visible = false
					await _shot("%s_%s_%s_%d_off" % [look, hour, view, int(far)], 1)
	RenderingServer.render_loop_enabled = true
	Game.to_harbour()
	t.ok(true, "")

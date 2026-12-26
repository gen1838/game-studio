extends RefCounted
const Pilots := preload("res://tests/flights_pilots.gd")
func test_run(t: Check) -> void:
	var out := "/tmp/claude-0/s/599889995537/scratchpad/effects-artist/out/nightfight/"
	DirAccess.make_dir_recursive_absolute(out)
	Game.load_progress("")
	var s := [0.0, 20.0, 0]
	RenderingServer.render_loop_enabled = false
	var watch := func() -> void:
		s[0] += 1.0 / 60.0
		RenderingServer.render_loop_enabled = s[0] > s[1] - 0.08
		if s[0] < s[1]:
			return
		# Only while somebody is in the picture, no red pennant asked: how he is found and followed.
		var cam := Game.get_viewport().get_camera_3d()
		for foe: Node3D in Game.world.kites():
			var at := foe.global_position
			if foe != Game.world.player and cam.is_position_in_frustum(at) and s[2] < 24:
				var spot := cam.unproject_position(at)
				Game.get_viewport().get_texture().get_image().save_png(out + "%02d.png" % s[2])
				print("FILM %02d at %.1f s, %.0f m, %d %d, flags %s" % [s[2], s[0], cam.global_position.distance_to(at), spot.x, spot.y, foe.call(&"flags")])
				s[2] += 1
				s[1] = s[0] + (0.5 if s[2] % 4 != 0 else 8.0)
				return
		s[1] = s[0] + 0.25
	var how: Dictionary = await Pilots.fly(t, "first_whistle", Pilots.fighter("beginner", true, 1), 170.0, 1000, watch)
	RenderingServer.render_loop_enabled = true
	print("FILM end %.0f s" % how["seconds"])
	t.ok(true, "")

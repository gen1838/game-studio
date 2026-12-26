extends "res://tests/test_zz_last.gd"
func test_fall(t: Check) -> void:
	out = "/tmp/claude-0/s/599889995537/scratchpad/effects-artist/out/fall/"
	DirAccess.make_dir_recursive_absolute(out)
	for calm: bool in [false, true]:
		for low: bool in [false, true]:
			Game.load_progress("")
			Options.put("reduce_motion", calm)
			Options.put("sound_signs", true)
			var me := await _begin(t, "first_whistle")
			var sea: float = Game.world.sea_level
			var y := sea + (30.0 if low else 170.0)
			Game.world.put(me, {"position": [-40, y, 900], "yaw": 0, "speed": 26})
			var him := Game.world.add_kite(&"barnaby", null, {"position": [-55, y + 8.0, 830], "yaw": 0, "speed": 26})
			him.set(&"pilot", Level.new())
			await t.ticks(20)
			var struck := him.global_position
			Events.bell_rung.emit(him, struck)
			him.set(&"fallen", true)
			for i in 5:
				await t.ticks(12 if i == 0 else 24)
				var bells: BellGlow = Game.world.get_node(^"Effects").bells
				await _shot("%s_%s_%d" % ["calm" if calm else "normal", "low" if low else "high", i])
				var cam: Vector3 = Game.get_viewport().get_camera_3d().get_global_transform_interpolated().origin
				var here := is_instance_valid(him) and him.is_inside_tree()
				if not bells._ringing.is_empty():
					var light: Vector3 = bells._ringing[-1]["shown"].global_position - cam
					print("FILM calm %s low %s %d here %s flags %s fell %.0f from struck %.1f deg, from him %s" % [calm, low, i, here, him.call(&"flags") if here else [], struck.y - him.global_position.y if here else -1.0, rad_to_deg(light.angle_to(struck - cam)), rad_to_deg(light.angle_to(him.global_position - cam)) if here else -1.0])
				else:
					print("FILM calm %s low %s %d here %s: no light left" % [calm, low, i, here])
			RenderingServer.render_loop_enabled = true
			Game.to_harbour()
	Game.load_progress("")
	t.ok(true, "")

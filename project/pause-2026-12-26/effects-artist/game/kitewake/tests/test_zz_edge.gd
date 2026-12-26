extends RefCounted
class Level:
	extends RefCounted
	var open := false
	func think(_kite: Node3D, _delta: float) -> KiteInput:
		return KiteInput.new()
const OUT := "/tmp/claude-0/s/599889995537/scratchpad/effects-artist/out/dayedge/"
var foes: Array = []
var cam: Camera3D
func _shot(called: String, frames := 3) -> void:
	RenderingServer.render_loop_enabled = true
	for k in frames:
		await RenderingServer.frame_post_draw
	Game.get_viewport().get_texture().get_image().save_png(OUT + called + ".png")
	RenderingServer.render_loop_enabled = false
func _look(lamp: bool) -> void:
	for foe: Node3D in foes:
		foe.get_node(^"Look").set(&"lamp", lamp)
		foe.get_node(^"Look").call(&"_see_scene")
	Game.world.player.get_node(^"Look").call(&"_see_scene")
func test_edge(t: Check) -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	Game.load_progress("")
	Game.start_flight("the_letter", 1)
	RenderingServer.render_loop_enabled = false
	var sky: Node = Game.world.sky
	sky.set_process(true)
	var me: Node3D = Game.world.player
	me.set(&"pilot", Level.new())
	for other: Node3D in Game.world.kites():
		if other != me:
			Game.world.put(other, {"position": [4000, 400, 4000]})
	for i in 3:
		var foe := Game.world.add_kite(&"check_foe%d" % i, null, {"position": [0, 262, 100]})
		foe.set(&"pilot", Level.new())
		foes.append(foe)
	cam = Camera3D.new()
	cam.fov = Game.get_viewport().get_camera_3d().fov
	cam.near = 0.25
	cam.far = 5000.0
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	Game.world.add_child(cam)
	var display: Node = Game.world.get_node_or_null(^"Display")
	# name: camera, looks at
	var views := {
		"2rock": [Vector3(70, 130, 2430), Vector3(70, 118, 2130)],
		"3below": [Vector3(70, 20, 2330), Vector3(70, 105, 2120)],
	}
	for view: String in views:
		cam.look_at_from_position(views[view][0], views[view][1])
		cam.make_current()
		Game.world.put(me, {"position": [views[view][0].x, views[view][0].y + 60.0, views[view][0].z + 40.0], "yaw": 0, "speed": 26})
		me.set_physics_process(false)
		for side: String in ["behind", "side"]:
			for i in 3:
				var far: float = [81.0, 148.0, 245.0][i]
				var way: Vector3 = cam.global_basis * Vector3([-0.17, 0.0, 0.13][i], 0.0, -1.0).normalized()
				var at := cam.global_position + way * far
				var yaw := rad_to_deg(atan2(way.x, -way.z)) + (90.0 if side == "side" else 0.0)
				Game.world.put(foes[i], {"position": [at.x, at.y, at.z], "yaw": yaw, "speed": 26})
				foes[i].set_physics_process(false)
				var hit := cam.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(cam.global_position, cam.global_position + way * 900.0, Patrol.LAND))
				var spot := cam.unproject_position(at)
				print("FILM %s %s %d %d %d %s" % [view, side, int(far), spot.x, spot.y, "rock at %.0f" % cam.global_position.distance_to(hit["position"]) if hit else "open"])
			await t.ticks(3)
			for hour: float in [10.0, 13.0]:
				if side == "side" and hour != 13.0:
					continue
				sky.get(&"light").call(&"set_hour", hour, 0.0)
				sky.set(&"_hour_from", hour)
				await _shot("%s_%s_%05.2f_set" % [view, side, hour], 2) # the new hour reaches the scene
				_look(false)
				await _shot("%s_%s_%05.2f_on" % [view, side, hour])
				if true:
					for foe: Node3D in foes: # by hand: the edge of the night by day
						for paint: ShaderMaterial in foe.get_node(^"Look").get(&"_paints"):
							paint.set_shader_parameter(&"night", 1.0)
					await _shot("%s_%s_%05.2f_off" % [view, side, hour])
				for foe: Node3D in foes:
					foe.hide()
				await _shot("%s_%s_%05.2f_none" % [view, side, hour], 2)
				for foe: Node3D in foes:
					foe.show()
	RenderingServer.render_loop_enabled = true
	Game.to_harbour()
	t.ok(true, "")
class Steer:
	extends RefCounted
	var side := 0.0
	func think(_kite: Node3D, _delta: float) -> KiteInput:
		var i := KiteInput.new()
		i.steer = Vector2(side, 0.0)
		return i
func test_tam(t: Check) -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	Game.load_progress("")
	Game.start_flight("the_letter", 1)
	RenderingServer.render_loop_enabled = false
	var sky: Node = Game.world.sky
	sky.set_process(true)
	sky.get(&"light").call(&"set_hour", 22.5, 0.0)
	sky.set(&"_hour_from", 22.5)
	var me: Node3D = Game.world.player
	var hands := Steer.new()
	me.set(&"pilot", hands)
	for rock: bool in [false, true]:
		for side: float in [0.0, -0.5, 1.0]:
			var at := Vector3(70, 100, 2330) if rock else Vector3(900, 250, 1500)
			Game.world.put(me, {"position": [at.x, at.y, at.z], "yaw": 0, "speed": 28})
			hands.side = side
			await t.ticks(45)
			await _shot("tam_%s_%.1f" % ["rock" if rock else "sky", side], 2)
			print("FILM tam rock %s steer %.1f bank %.0f deg" % [rock, side, rad_to_deg(me.get(&"model").bank)])
	RenderingServer.render_loop_enabled = true
	Game.to_harbour()
	t.ok(true, "")

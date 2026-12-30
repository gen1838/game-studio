extends RefCounted
const S := "/tmp/claude-0/s/599889995537/scratchpad/"
var _space: PhysicsDirectSpaceState3D

func _hits(shape: Shape3D, at: Vector3) -> Dictionary:
	var ask := PhysicsShapeQueryParameters3D.new()
	ask.shape = shape; ask.collision_mask = 1; ask.transform = Transform3D(Basis.IDENTITY, at)
	var met := {}
	for hit: Dictionary in _space.intersect_shape(ask, 32):
		var node := hit["collider"] as Node
		met[String(node.get_parent().name) + "/" + String(node.name)] = true
	return met

func _ball(r: float) -> SphereShape3D:
	var b := SphereShape3D.new(); b.radius = r
	return b

func _start(flight: String) -> void:
	Game.load_progress("")
	Game.start_flight(flight, 1)

func test_zz_ways(t: Check) -> void:
	var wrong := 0
	_start("unfinished/both_of_us"); await t.ticks(3)
	_space = Game.world.get_world_3d().direct_space_state
	for away in range(-120, 215, 5): # below zero: past the deck's middle
		var out := maxf(absf(away) - 30.0, 0.0)
		var met := _hits(_ball(10.0), Vector3(74, 164.0 + out * 0.12, 2104 + away))
		if not met.is_empty():
			var bad := away > -60 and away < 125 or met.keys().any(func(k: String) -> bool: return not k.ends_with("/Rock"))
			wrong += int(bad)
			print("NOTE way12 %d m: %s %s" % [away, met.keys(), "WRONG" if bad else "allowed"])
	var box := BoxShape3D.new(); box.size = Vector3(24, 19.4, 60)
	for part: Array in [[Vector3(74, 164.0, 2084), Vector3(24, 19.4, 60)], [Vector3(74, 166.5, 2049), Vector3(24, 20.6, 10)]]:
		box.size = part[1]
		var met := _hits(box, part[0]); wrong += met.size()
		print("NOTE way12 box at %s: %s" % [part[0], met.keys()])
	for x in [66, 74, 82]:
		var hit := _space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, 162, 2100), Vector3(x, 162, 1900), 1))
		print("NOTE echo wall at x %d: %s" % [x, hit.get("position", "none")])
	for p: Array in [["before_sunday", Vector3(74, 218, 2520)]]:
		var met := _hits(_ball(10.0), p[1]); wrong += met.size(); print("NOTE 12 %s: %s" % [p[0], met.keys()])
	_start("unfinished/lamp_at_sunday"); await t.ticks(3)
	_space = Game.world.get_world_3d().direct_space_state
	var column := CylinderShape3D.new(); column.radius = 65.0; column.height = 145.0
	var met14 := _hits(column, Vector3(10, 262.5, 2060)); wrong += met14.size()
	print("NOTE 14 column 65 m, y 190 to 335: %s" % [met14.keys()])
	var stack := _space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(10, 330, 2060), Vector3(10, 100, 2060), 1))
	print("NOTE 14 chimney top: %s" % [stack.get("position", "none")])
	var lamp := _space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(100, 330, 2000), Vector3(100, 100, 2000), 1))
	print("NOTE 14 lamp roof top: %s; ground beside: %s" % [lamp.get("position", "none"), _space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(103.5, 250, 2000), Vector3(103.5, 100, 2000), 1)).get("position", "none")])
	var near := 0
	for y in [235, 245, 255, 265]:
		for i in 24:
			var on := Vector3(100, y, 2000) + Vector3(cos(TAU * i / 24.0), 0, sin(TAU * i / 24.0)) * 30.0
			near += _hits(_ball(9.0), on).size()
	wrong += near
	print("NOTE 14 round the lamp from 21 m out, y 226 to 274: %d hits" % near)
	for p: Array in [["start", Vector3(-110, 180, 2110)], ["raider_a", Vector3(70, 205, 2040)], ["raider_b", Vector3(-260, 220, 2165)], ["checkpoint", Vector3(-90, 210, 2060)], ["raider_a again", Vector3(90, 230, 2030)], ["raider_b again", Vector3(-250, 245, 2060)]]:
		var met := _hits(_ball(6.0), p[1]); wrong += met.size(); print("NOTE 14 %s: %s" % [p[0], met.keys()])
	for name: String in ["unfinished/nobody_saw", "spring", "three_behind"]:
		_start(name); await t.ticks(3)
		_space = Game.world.get_world_3d().direct_space_state
		var lines: Array = []
		for kite: Dictionary in Game.world.flight.get("kites", []): lines.append(kite.get("path", []))
		for step: Dictionary in Game.world.flight["steps"]:
			var others: Dictionary = step.get("others", {})
			for id: String in others: lines.append(others[id].get("path", []))
		var asked := 0
		var hits := {}
		for line: Array in lines:
			var last: Variant = null
			for point: Variant in line:
				var raw: Variant = point.get("fly") if point is Dictionary else point
				if not raw is Array or (raw as Array).size() != 3: last = null; continue
				var on := Vector3(raw[0], raw[1], raw[2])
				if last != null:
					var n := ceili(on.distance_to(last) / 6.0)
					for i in n + 1:
						var at: Vector3 = (last as Vector3).lerp(on, float(i) / maxi(n, 1))
						if Vector2(at.x - 70, at.z - 2000).length() < 260.0:
							asked += 1
							for k: String in _hits(_ball(6.0), at): hits[k] = at
				last = on
		for place: String in Game.world.flight.get("places", {}):
			var raw: Variant = Game.world.flight["places"][place]
			if raw is Array and raw.size() == 3 and Vector2(raw[0] - 70, raw[2] - 2000).length() < 260.0:
				asked += 1
				for k: String in _hits(_ball(6.0), Vector3(raw[0], raw[1], raw[2])): hits[place + " " + k] = raw
		wrong += hits.size()
		print("NOTE %s: %d points near Sunday, hits %s" % [name, asked, hits])
	print("NOTE WAYS wrong: %d" % wrong)
	t.equal(wrong, 0, "ways")

func test_zz_mirror(t: Check) -> void:
	WorldSky.always_visible = true
	var view := SubViewport.new()
	view.size = Vector2i(200, 200); view.positional_shadow_atlas_size = 0; view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	Game.add_child(view); view.world_3d = Game.get_viewport().find_world_3d()
	var camera := Camera3D.new()
	camera.fov = 62.0; camera.far = 700.0; camera.cull_mask = 1 | World.MIRROR_ONLY
	view.add_child(camera)
	for place: Array in [["the_letter", Vector3(74, 190, 2230), 0], ["the_letter", Vector3(-60, 230, 2130), 45], ["the_letter", Vector3(210, 230, 1900), 225], ["the_letter", Vector3(70, 262, 1780), 180], ["unfinished/lamp_at_sunday", Vector3(-110, 200, 2090), 70], ["unfinished/zz_alive", Vector3(-60, 230, 2130), 45]]:
		_start(place[0])
		camera.global_transform = Transform3D(Basis(Vector3.UP, deg_to_rad(-place[2])), place[1])
		await t.ticks(3)
		await RenderingServer.frame_post_draw
		var d := RenderingServer.viewport_get_render_info(view.get_viewport_rid(), RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
		var n := RenderingServer.viewport_get_render_info(view.get_viewport_rid(), RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)
		print("NOTE mirror %s %s: %d draws, %d triangles%s" % [place[0], place[1], d, n, "" if d <= 60 and n <= 150000 else " OVER"])
		t.ok(d <= 60 and n > 1000 and n <= 150000, "mirror %s" % [place])
	view.free()

func test_zz_look(t: Check) -> void:
	WorldSky.always_visible = true
	var list: Array = JSON.parse_string(FileAccess.get_file_as_string(S + "env-sun/shots.json"))
	var now := ""
	var camera: Camera3D
	for shot: Array in list: # [name, flight, "eye", from, at, fov] or [name, flight, "kite", at, yaw, pitch]
		if shot[1] != now:
			now = shot[1]
			_start(now); await t.ticks(3)
			for layer: Node in t.tree.root.find_children("*", "CanvasLayer", true, false): (layer as CanvasLayer).visible = false
			camera = Camera3D.new(); camera.far = 20000.0; camera.cull_mask &= ~4
			Game.world.add_child(camera)
		var at := Vector3(shot[3][0], shot[3][1], shot[3][2])
		if shot[2] == "kite":
			Game.world.put(Game.world.player, {"position": [at.x, at.y + 500, at.z], "yaw": shot[4], "pitch": shot[5]})
			await t.ticks(2)
			Game.world.put(Game.world.player, {"position": shot[3], "yaw": shot[4], "pitch": shot[5]})
			Game.world.camera.make_current()
		else:
			camera.fov = shot[5]
			camera.look_at_from_position(at, Vector3(shot[4][0], shot[4][1], shot[4][2]))
			camera.make_current()
		await t.ticks(3)
		for i in 2: await RenderingServer.frame_post_draw
		var view := Game.get_viewport().get_viewport_rid()
		var d := RenderingServer.viewport_get_render_info(view, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
		var n := RenderingServer.viewport_get_render_info(view, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)
		print("NOTE picture %s: %d draws, %d triangles%s" % [shot[0], d, n, "" if d <= 200 and n <= 800000 else " OVER"])
		t.ok(d <= 200 and n <= 800000, "limits %s" % shot[0])
		Game.get_viewport().get_texture().get_image().save_png(S + "env-sun/pics/%s.png" % shot[0])

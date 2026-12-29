extends RefCounted
## TEMPORARY, never saved in main: what the start and the end of a flight cost, and whether the joined meshes stay the same.


func _took(from: int) -> float:
	return (Time.get_ticks_usec() - from) / 1000.0


func test_drawn_probe_start(t: Check) -> void:
	for flight: String in ["the_letter", "ring_for_ladle"]:
		var from := Time.get_ticks_usec()
		Game.start_flight(flight, 1)
		print("PICTURE start of %s: %.0f ms" % [flight, _took(from)])
		var sum := 0
		var joined := 0
		var corners := 0
		var names := []
		for node: GeometryInstance3D in Game.world.sky.find_children("*", "GeometryInstance3D", true, false):
			var mesh: Mesh = (node as MeshInstance3D).mesh if node is MeshInstance3D else (node as MultiMeshInstance3D).multimesh.mesh if node is MultiMeshInstance3D else null
			if not mesh is ArrayMesh:
				continue
			for surface in mesh.get_surface_count():
				var arrays := mesh.surface_get_arrays(surface)
				var count: int = arrays[Mesh.ARRAY_VERTEX].size()
				names.append("%s %d %d" % [str(Game.world.sky.get_path_to(node)).get_slice("@", 0), count, hash(arrays)])
				joined += 1
				corners += count
		names.sort()
		sum = hash(names)
		print("PICTURE %s: %d surfaces, %d corners, sum %d" % [flight, joined, corners, sum])
		for i in 3:
			await RenderingServer.frame_post_draw
		Game.to_harbour()
		await t.tree.process_frame
	t.ok(true, "")


func test_drawn_probe_end(t: Check) -> void:
	for turn in 2:
		Game.start_flight("the_letter", 1)
		for i in 5:
			await RenderingServer.frame_post_draw
		var said := PackedStringArray()
		var from := Time.get_ticks_usec()
		Events.flight_ended.emit("the_letter", true)
		said.append("flight_ended %.1f" % _took(from))
		from = Time.get_ticks_usec()
		Game._preparing.stop()
		Game.world._clear_kites()
		said.append("clear kites %.1f" % _took(from))
		from = Time.get_ticks_usec()
		Game.world._clear_sky()
		said.append("clear sky %.1f" % _took(from))
		Game.progress["flights"]["the_letter"] = {"won": true, "best_seconds": 1.0}
		Game.phase = Game.HARBOUR
		for link: Dictionary in Events.phase_changed.get_connections():
			from = Time.get_ticks_usec()
			(link["callable"] as Callable).call(Game.FLYING, Game.HARBOUR)
			said.append("%s %.1f" % [link["callable"], _took(from)])
		for i in 6:
			from = Time.get_ticks_usec()
			await t.tree.process_frame
			said.append("picture %.1f" % _took(from))
		print("PICTURE end %d: %s" % [turn, ", ".join(said)])
		Game.to_title()
	t.ok(true, "")

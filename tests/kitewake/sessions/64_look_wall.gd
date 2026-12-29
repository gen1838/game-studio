extends Node
## Along and into the rock of Doorstep, both looks: what one sees when close to walls and roofs. STAGED starts, then real mouse flight.
var d: Node
func play() -> void:
	d.style = "mouse"; await d.wait(0.8); await d.choose("Fly"); await d.until(d.flying, 90)
	var i := 0
	for run: Array in [[Vector3(-75, 172, 110), Vector3(-95, 178, 30)], [Vector3(-190, 200, 90), Vector3(-160, 200, 0)], [Vector3(-60, 160, -110), Vector3(-130, 165, -40)], [Vector3(-150, 118, 230), Vector3(-150, 104, 120)], [Vector3(-60, 128, 60), Vector3(-130, 128, 20)]]:
		var to: Vector3 = run[1] - run[0]
		d.P.place_at(Transform3D(Basis.from_euler(Vector3(0, atan2(-to.x, -to.z), 0)), run[0]), 32); d.let_go()
		await d.wait(0.6)
		var end: int = d.ticks + 420; var hit := false; var far := 999.0
		while d.ticks < end and d.flying() and not hit:
			var h: float = d.P.hull; var a: Vector2 = d.aim_at(run[1]); d.steer_to(a.x, clampf(a.y, -20, 10)); await get_tree().physics_frame
			hit = d.P.hull < h
		d.note("RUN %d touched %s at %s" % [i, hit, d.plain(d.P.position)])
		get_tree().paused = true
		await d.snap("wall_%d_new" % i); await d.tap(KEY_F2); await d.snap("wall_%d_old" % i); await d.tap(KEY_F2); get_tree().paused = false
		await d.wait(0.35); await d.snap("wall_%d_after" % i); i += 1

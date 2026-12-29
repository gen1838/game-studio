extends Node
## Whole ordinary way from Shrug to Doorstep through the small cloud, filmed 60 a second from z 760 to z 330. Both builds.
var d: Node
func play() -> void:
	d.style = "mouse"; await d.wait(0.8)
	if OS.get_environment("QA_LOOK") == "old": await d.tap(KEY_F2)
	await d.choose("Fly"); await d.until(d.flying, 90)
	d.P.place_at(Transform3D(Basis.IDENTITY, Vector3(-10, 235, 1050)), 38)
	var f := FileAccess.open(d.out + "/film.raw", FileAccess.WRITE); var n := 0
	while d.flying() and d.P.position.z > 330 and n < 1500:
		var a: Vector2 = d.aim_at(Vector3(-20, 200, 250)); d.steer_to(a.x, a.y); await get_tree().physics_frame
		if d.P.position.z > 760: continue
		RenderingServer.force_draw(false)
		var i := get_viewport().get_texture().get_image(); i.convert(Image.FORMAT_RGB8); f.store_buffer(i.get_data())
		if n % 20 == 0: d.note("FRAME %d at %s" % [n, d.plain(d.P.position)])
		n += 1
	f.close(); d.note("RESULT %d frames" % n)

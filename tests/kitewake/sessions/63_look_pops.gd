extends Node
## Film of small pictures, 30 a second, for things that pop or flicker. Raw RGB in out/film.raw. QA_LOOK=old: F2 on the title.
var d: Node
var f: FileAccess
var going := true
var n := 0
func film() -> void:
	f = FileAccess.open(d.out + "/film.raw", FileAccess.WRITE)
	while going:
		await get_tree().physics_frame; await get_tree().physics_frame
		if not d.flying(): continue
		RenderingServer.force_draw(false)
		var i := get_viewport().get_texture().get_image(); i.convert(Image.FORMAT_RGB8); f.store_buffer(i.get_data())
		if n % 30 == 0: d.note("FRAME %d at %s" % [n, d.plain(d.P.position)])
		n += 1
	f.close()
func play() -> void:
	d.style = "mouse"; await d.wait(0.8)
	if OS.get_environment("QA_LOOK") == "old": await d.tap(KEY_F2)
	await d.choose("Fly"); await d.until(d.flying, 90)
	d.P.place_at(Transform3D(Basis.IDENTITY, Vector3(0, 215, 1950)), 38); film()
	await d.go(Vector3(0, 95, 1545), 20); await d.go(Vector3(40, 160, 1230), 40)
	d.note("SKIP to Doorstep"); d.P.place_at(Transform3D(Basis.IDENTITY, Vector3(-60, 215, 620)), 38)
	await d.go(Vector3(-10, 200, 300), 40)
	await d.go(Vector3(-75, 172, 110), 15, 20, 10); await d.go(Vector3(-95, 178, 30), 20, 12, 25); await d.wait(1.5)
	going = false; await d.wait(0.2); d.note("RESULT %d frames" % n)

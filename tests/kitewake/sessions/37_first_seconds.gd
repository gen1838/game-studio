extends Node
## The first 3.2 s of flights 1, 2 and 3 with uninterrupted drawing: every picture is measured, every 4th kept small.
var d: Node
func play() -> void:
	RenderingServer.render_loop_enabled = true
	await d.wait(0.5)
	for one: String in ["The Letter", "Pasco", "First Whistle"]:
		await d.click_on("Choose a flight"); await d.wait(0.4); await d.click_on(one); await d.wait(0.3)
		if d.sees("Skip the talk"): await d.click_on("Skip the talk")
		await look(one.get_slice(" ", 1) if " " in one else one)
		await d.tap(KEY_R, 0.02)
		if one == "The Letter": await look("again")
		await d.tap(KEY_ESCAPE); await d.wait(0.3)
		await d.click_on("Stop and go to the harbour"); await d.wait(0.3)
		await d.click_on("Title screen"); await d.wait(0.3)
func look(name: String) -> void:
	var last: Image = null
	var began: int = d.ticks
	for i: int in 400:
		if d.ticks - began > 200: break
		await RenderingServer.frame_post_draw
		var im: Image = get_viewport().get_texture().get_image()
		im.convert(Image.FORMAT_RGB8)
		var big := im.duplicate()
		im.resize(160, 90, Image.INTERPOLATE_BILINEAR)
		var black := 0
		var change := 0.0
		for y: int in range(0, 90, 2):
			for x: int in range(0, 160, 2):
				var c := im.get_pixel(x, y)
				if c.v < 0.03: black += 1
				if last != null:
					var o := last.get_pixel(x, y)
					change += absf(c.r - o.r) + absf(c.g - o.g) + absf(c.b - o.b)
		last = im
		d.note("SHOWN %s %03d tick %d flight %.2f phase %s black %.1f%% change %.3f" % [name, i, d.ticks - began, Game.seconds(), Game.phase, black / 36.0, change / 3600.0])
		if i < 12 or i % 12 == 0:
			big.resize(640, 360, Image.INTERPOLATE_BILINEAR)
			big.save_png(d.out + "/%s_%03d.png" % [name, i])

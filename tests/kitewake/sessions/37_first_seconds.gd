extends Node
## The first seconds of flights 1, 2, 3 and of a restart with uninterrupted drawing, from the press on.
## At 60 pictures a second the first 24 pictures; at 10 a second (FPS=10 ./play-new.sh ...) the whole 3.5 s, as on a slow computer.
var d: Node
var slow := false
func press(part: String) -> void:
	for c: Node in get_tree().root.find_children("*", "Control", true, false):
		if c.is_visible_in_tree() and c.get("text") is String and String(c.get("text")).containsn(part):
			var at: Vector2 = c.get_global_transform_with_canvas() * (c.size / 2)
			at = get_viewport().get_screen_transform() * at
			d.point(at); await d.wait(0.1); d.button(1, true, at); await d.wait(0.08); d.button(1, false, at)
			return
	d.note("NOT FOUND " + part)
func play() -> void:
	d.free_drawing = true
	RenderingServer.render_loop_enabled = true
	var a: float = Time.get_ticks_msec(); var t0: int = Engine.get_process_frames(); var p0: int = d.ticks
	await d.wait(0.5)
	slow = (d.ticks - p0) > 2 * (Engine.get_process_frames() - t0)
	d.note("slow %s" % slow)
	for one: String in ["The Letter", "Pasco", "First Whistle"]:
		await d.click_on("Choose a flight"); await d.wait(0.4)
		await press(one)
		if one != "The Letter": await d.wait(0.4); await press("Skip the talk")
		await look(one.get_slice(" ", 1) if " " in one else one)
		if one == "The Letter":
			d.key(KEY_R, true); await look("again"); d.key(KEY_R, false)
		await d.tap(KEY_ESCAPE); await d.wait(0.3)
		await d.click_on("Stop and go to the harbour"); await d.wait(0.3)
		await d.click_on("Title screen"); await d.wait(0.3)
func look(name: String) -> void:
	var last: Image = null
	var began: int = d.ticks
	for i: int in 400:
		if d.ticks - began > 215 and not Game.preparing or (not slow and i >= 24): break
		await RenderingServer.frame_post_draw
		var im: Image = get_viewport().get_texture().get_image()
		im.convert(Image.FORMAT_RGB8)
		im.save_png(d.out + "/%s_%03d.png" % [name, i])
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
		d.note("SHOWN %s %03d flight %.2f phase %s black %.1f%% change %.3f" % [name, i, Game.seconds(), Game.phase, black / 36.0, change / 3600.0])

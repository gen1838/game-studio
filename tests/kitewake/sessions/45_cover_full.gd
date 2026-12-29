extends Node
## What is really on the screen while a flight is prepared, at full size with uninterrupted drawing.
var d: Node
func play() -> void:
	d.free_drawing = true
	RenderingServer.render_loop_enabled = true
	await d.wait(1); await d.tap(KEY_ENTER)
	for i: int in 45:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(d.out + "/c_%02d.png" % i)
		var c: Node = Game._preparing
		var k: Control = c._cover
		d.note("PIC %d preparing %s layer shown %s cover size %s bar %s wall %.2f" % [i, Game.preparing, c.visible, k.size if k else "-", k.get("part") if k else "-", Time.get_ticks_msec() / 1000.0])

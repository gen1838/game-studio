extends Node
## What a player's screen shows in the very first pictures of a flight: drawing is never switched off here.
var d: Node
func frames(name: String, n: int) -> void:
	for i: int in n:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(d.out + "/%s_%02d.png" % [name, i])
		d.note("FRAME %s %d flight second %.2f" % [name, i, Game.seconds()])
func play() -> void:
	RenderingServer.render_loop_enabled = true
	await d.wait(0.2)
	d.key(KEY_ENTER, true)
	await frames("start", 9)
	d.key(KEY_ENTER, false)
	d.key(KEY_R, true)
	await frames("restart", 4)

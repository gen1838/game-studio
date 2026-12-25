extends Node
## Changes the window's size in flight, in a talk and in menus.
var d: Node
func sizes(name: String) -> void:
	for s: Vector2i in [Vector2i(800, 600), Vector2i(1024, 768), Vector2i(1900, 700), Vector2i(640, 360), Vector2i(720, 1000)]:
		get_window().size = s
		await d.wait(0.4)
		await d.snap("%s_%dx%d" % [name, s.x, s.y])
	get_window().size = Vector2i(1280, 720)
	await d.wait(0.3)
func play() -> void:
	await d.wait(0.5)
	await sizes("title")
	await d.tap(KEY_ENTER); await d.wait(0.4)
	await d.click_on("Fly on"); await d.wait(2.5)
	await sizes("talk")
	await d.click_on("Skip the talk")
	await d.until(d.flying, 5); await d.wait(2.2)
	await sizes("flight")
	await d.tap(KEY_ESCAPE); await d.wait(0.3)
	await sizes("pause")

extends Node
## Largest text, less motion, mirror as signs only: talk, line, whistle, hint, pause, harbour, book.
var d: Node
func play() -> void:
	await d.wait(0.5)
	d.note("less motion %s, text %s" % [Options.on("reduce_motion"), Options.num("text_size")])
	await d.snap("title")
	await d.click_on("Fly on"); await d.wait(0.6); await d.snap("harbour")
	await d.click_on("Fly on"); await d.wait(3); await d.snap("talk")
	await d.click_on("Skip the talk")
	d.note("flying %s" % await d.until(d.flying, 5))
	var got := [false]
	Events.attack_warned.connect(func(_k: Node3D, _t: Node3D) -> void: got[0] = true)
	await d.wait(3); await d.snap("line")
	await d.until(func() -> bool: return got[0], 60)
	await d.wait(0.4); await d.snap("whistle")
	await d.wait(8.5); await d.snap("hint_and_line")
	await d.tap(KEY_ESCAPE); await d.wait(0.4); await d.snap("pause")
	await d.click_on("Settings"); await d.wait(0.5); await d.click_on("Buttons"); await d.wait(0.4); await d.snap("buttons")
	await d.tap(KEY_ESCAPE); await d.wait(0.2); await d.tap(KEY_ESCAPE); await d.wait(0.5)
	d.note("after two Escapes: %s" % Game.phase)
	await d.click_on("Stop and go to the harbour"); await d.wait(0.5)
	await d.click_on("The lane book"); await d.wait(0.5); await d.snap("book")
	await d.tap(KEY_ESCAPE); await d.wait(0.3)
	await d.click_on("Title screen"); await d.wait(0.3)
	await d.click_on("Choose a flight"); await d.wait(0.3)
	await d.click_on("The Letter"); await d.wait(0.5)
	d.note("flying %s" % await d.until(d.flying, 5))
	await d.wait(7.5); await d.snap("flight1")

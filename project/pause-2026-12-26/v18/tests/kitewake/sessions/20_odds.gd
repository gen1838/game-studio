extends Node
## Small checks: book at large text by mouse and keys, lines after a fall in flight 1, being brought back after he has won.
var d: Node
func play() -> void:
	await d.wait(0.5)
	Options.put("text_size", 1.5)
	await d.click_on("Fly on"); await d.wait(0.6)
	d.note("click the lane book"); await d.click_on("The lane book"); await d.wait(0.6); await d.snap("large_book_mouse")
	d.note("book open: %s" % d.sees("Five different pilots"))
	if not d.sees("Five different pilots"):
		await d.tap(KEY_DOWN); await d.wait(0.1); await d.tap(KEY_ENTER); await d.wait(0.6); await d.snap("large_book_keys")
		d.note("book open by keys: %s" % d.sees("Five different pilots"))
	await d.tap(KEY_ESCAPE); await d.wait(0.4)
	Options.put("text_size", 1.0)
	await d.click_on("Title screen"); await d.wait(0.4)
	await d.click_on("Choose a flight"); await d.wait(0.4); await d.click_on("The Letter")
	d.note("flying %s" % await d.until(d.flying, 5))
	d.note("FALL in flight 1 after 6 s")
	await d.wait(5); d.key(KEY_DOWN, true)
	await d.until(func() -> bool: return Game.phase == &"down", 25); d.let_go()
	await d.wait(20)
	d.note("PAST DOORSTEP, no hands, until brought back; he lands meanwhile")
	await d.tap(KEY_R)
	d.style = "mouse"
	await d.wait(134)
	d.note("now at %s" % d.plain(d.P.position))
	await d.go(Vector3(0, 165, 130), 25, 20, 5, 28)
	await d.land(Vector3(0, 150, 0))
	d.note("harbour %s" % await d.until(func() -> bool: return Game.phase == &"harbour", 30))
	await d.wait(1); await d.read_talk("x", false)

extends Node
## Every page of the settings, then large text and less motion, looked at in flight.
var d: Node
func play() -> void:
	await d.wait(0.5)
	await d.click_on("Settings"); await d.wait(0.5)
	for page: String in ["Help", "Flying", "Seeing", "Hearing", "Picture", "Buttons"]:
		await d.click_on(page); await d.wait(0.3); await d.snap("set_" + page.to_lower())
	await d.click_on("Seeing"); await d.wait(0.2)
	Options.put("text_size", 1.5); Options.put("reduce_motion", true); Options.put("mirror", "signs")
	await d.tap(KEY_ESCAPE); await d.wait(0.2); await d.tap(KEY_ESCAPE); await d.wait(0.6)
	d.note("reduce motion %s" % Options.on("reduce_motion"))
	await d.snap("large_title")
	await d.tap(KEY_ENTER); await d.wait(0.6)
	await d.click_on("Fly on"); await d.wait(3); await d.snap("large_talk")
	await d.click_on("Skip the talk")
	await d.until(d.flying, 5)
	var got := [false]
	Events.attack_warned.connect(func(_k: Node3D, _t: Node3D) -> void: got[0] = true)
	await d.wait(3); await d.snap("large_line")
	await d.until(func() -> bool: return got[0], 60)
	await d.wait(0.4); await d.snap("large_whistle")
	await d.wait(8); await d.snap("large_hint")
	await d.tap(KEY_ESCAPE); await d.wait(0.4); await d.snap("large_pause")
	await d.click_on("Stop and go to the harbour"); await d.wait(0.5); await d.snap("large_harbour")
	await d.click_on("The lane book"); await d.wait(0.5); await d.snap("large_book")

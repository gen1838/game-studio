extends Node
## Flight 2 by somebody who gets it wrong: tries to climb without warm air, falls, falls again, spills the honey.
var d: Node
func fall(why: String) -> void:
	d.note("FALL ON PURPOSE " + why)
	d.key(KEY_DOWN, true)
	d.note("  down: %s" % await d.until(func() -> bool: return Game.phase == &"down", 25))
	d.let_go()
	await d.until(d.flying, 6); await d.wait(3.0)
	d.note("  back at %s" % d.plain(d.P.position))
	await d.snap("back_" + why)
func play() -> void:
	await d.wait(0.5)
	await d.click_on("Choose a flight"); await d.wait(0.4); await d.click_on("Pasco"); await d.wait(0.4); await d.click_on("Skip the talk")
	d.note("flying %s" % await d.until(d.flying, 5))
	for i: int in 40 * 60:
		if d.flying(): d.steer_to(-90, 12 if d.P.speed > 20 else -5)
		await get_tree().physics_frame
	d.note("height after 40 s of hauling: %.0f" % d.P.position.y); await d.snap("hauling")
	await d.tap(KEY_R); await d.wait(0.5)
	await fall("start")
	await d.circle(Vector3(60, 0, -230), 174, 90, 34)
	await fall("washing")
	await d.go(Vector3(-160, 178, -330), 45, 40)
	await d.circle(Vector3(-160, 0, -330), 237, 120, 30)
	await fall("dark")
	await d.go(Vector3(-430, 230, -70), 45, 40)
	await d.circle(Vector3(-430, 0, -70), 287, 120, 30)
	await d.go(Vector3(-150, 292, 0), 26, 60); await d.wait(0.5)
	d.note("SPILL: away from the harbour, steep")
	for i: int in 9 * 60:
		if d.flying(): d.steer_to(-90, -12)
		await get_tree().physics_frame
		if i == 200: await d.snap("spilling")
	await d.wait(3); await d.snap("after_spill")
	d.note("SHORT CUT: straight at the deck from the hives, no brake")
	await d.go(Vector3(-150, 292, 0), 26, 60)
	await d.go(Vector3(0, 165, 260), 40, 30)
	await d.go(Vector3(0, 165, 130), 25, 30, 5, 26)
	await d.land(Vector3(0, 150, 0))
	d.note("harbour %s" % await d.until(func() -> bool: return Game.phase == &"harbour", 20))

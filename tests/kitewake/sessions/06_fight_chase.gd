extends Node
## Flight 3 by a newcomer who chases him all the time, slips late, and holds fire down when near. Twice.
var d: Node
func play() -> void:
	await d.wait(0.5)
	await d.tap(KEY_ENTER); await d.wait(0.5)
	await d.click_on("Fly on"); await d.wait(0.5)
	await d.click_on("Skip the talk")
	await d.until(d.flying, 10)
	d.clumsy = 0.5
	await d.fight("chase", 420, 1.2, true)
	d.note("RESULT %s after %.0f s" % [Game.phase, Game.seconds()])

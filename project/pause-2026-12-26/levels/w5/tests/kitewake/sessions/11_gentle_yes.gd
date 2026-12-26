extends Node
## As 10, but answers "Gentle" with Enter/click, then fights on with slips.
var d: Node
func play() -> void:
	await d.wait(0.5)
	await d.tap(KEY_ENTER); await d.wait(0.5)
	await d.click_on("Fly on"); await d.wait(0.5)
	await d.click_on("Skip the talk")
	await d.until(d.flying, 10)
	await d.until(func() -> bool: return d.sees("How would you like the fighting"), 900)
	await d.wait(1.5)
	d.note("OFFER")
	await d.snap("offer")
	await d.click_on("Gentle")
	await d.wait(0.5)
	d.note("gentle=%s phase %s" % [Options.on("gentle"), Game.phase])
	await d.fight2(300, 1.0, false, [Vector3(40, 0, 1140)], 6.0)
	d.note("RESULT %s after %.0f s" % [Game.phase, Game.seconds()])

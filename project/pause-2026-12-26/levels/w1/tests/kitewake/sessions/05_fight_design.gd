extends Node
## Flight 3 flown as game-design.md says it wins: climb, whistle, slip and dive, follow.
var d: Node
var plan := "design"
func play() -> void:
	await d.wait(0.5)
	await d.tap(KEY_ENTER)
	await d.wait(0.5)
	await d.click_on("Fly on")
	await d.wait(0.5)
	await d.click_on("Skip the talk")
	await d.until(d.flying, 10)
	await d.fight(plan, 420, 0.5, true, [Vector3(40, 0, 1140), Vector3(40, 0, 800), Vector3(360, 0, 1240), Vector3(-280, 0, 1240), Vector3(-280, 0, 760), Vector3(120, 0, 1600)])
	d.note("RESULT %s after %.0f s" % [Game.phase, Game.seconds()])

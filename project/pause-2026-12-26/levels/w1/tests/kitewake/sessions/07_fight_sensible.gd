extends Node
## Flight 3, three players one after the other from the harbour: good, slower, and one who never uses warm air.
var d: Node
const AIR := [Vector3(40, 0, 1140), Vector3(40, 0, 800), Vector3(360, 0, 1240), Vector3(-280, 0, 1240), Vector3(-280, 0, 760), Vector3(120, 0, 1600)]
func play() -> void:
	await d.wait(0.5)
	await d.tap(KEY_ENTER)
	await d.wait(0.5)
	await d.click_on("Fly on")
	await d.wait(0.5)
	await d.click_on("Skip the talk")
	await d.until(d.flying, 10)
	for how: Array in [["good", 0.45, true, 0.0], ["slower, unsteady aim", 0.8, true, 5.0], ["never climbs in warm air", 0.6, false, 2.0]]:
		d.note("PLAYER " + how[0])
		await d.fight2(300, how[1], how[2], AIR, how[3])
		d.note("RESULT %s: %s after %.0f s" % [how[0], Game.phase, Game.seconds()])
		if Game.phase == &"harbour":
			await d.wait(0.5)
			await d.click_on("Skip the talk")
			await d.wait(0.5)
			await d.click_on("Choose a flight")
			await d.wait(0.5)
			await d.click_on("First Whistle")
			await d.wait(0.5)
			await d.click_on("Skip the talk")
		else:
			await d.tap(KEY_ESCAPE)
			await d.wait(0.3)
			await d.click_on("Start this flight again")
		await d.until(d.flying, 10)

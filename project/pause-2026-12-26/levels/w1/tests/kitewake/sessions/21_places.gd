extends Node
## Flies close to the places of flights 1 to 3 to look at them, and to three spots where warm air stands.
var d: Node
func play() -> void:
	d.style = "keys"
	await d.wait(0.5)
	await d.click_on("Choose a flight"); await d.wait(0.4); await d.click_on("Pasco"); await d.wait(0.4); await d.click_on("Skip the talk")
	d.note("flying %s" % await d.until(d.flying, 5))
	for p: Array in [["harbour", Vector3(60, 165, 70)], ["houses", Vector3(-60, 175, 60)], ["hill", Vector3(-120, 185, 120)], ["street", Vector3(-250, 140, 150)], ["back", Vector3(-400, 160, 60)], ["washing_rock", Vector3(-200, 170, -300)], ["first_air", Vector3(40, 170, -190)]]:
		await d.go(p[1], 45, 40, 5, 24); await d.snap("near_" + p[0])
	await d.tap(KEY_ESCAPE); await d.wait(0.3)
	# Gentle row in the pause menu, by keys: down to it, right to switch
	await d.tap(KEY_DOWN); await d.wait(0.1); await d.tap(KEY_DOWN); await d.wait(0.1); await d.tap(KEY_DOWN); await d.wait(0.1)
	await d.tap(KEY_RIGHT); await d.wait(0.3); await d.snap("pause_gentle")
	d.note("gentle after Right in the pause menu: %s" % Options.on("gentle"))
	await d.click_on("Stop and go to the harbour"); await d.wait(0.5)
	await d.click_on("Title screen"); await d.wait(0.4)
	await d.click_on("Choose a flight"); await d.wait(0.4); await d.click_on("The Letter")
	await d.until(d.flying, 5)
	for p: Array in [["sunday", Vector3(-60, 210, 2150)], ["sunday2", Vector3(-200, 170, 1950)], ["shrug_rim", Vector3(0, 175, 1560)], ["shrug_houses", Vector3(150, 130, 1200)], ["shrug_wheels", Vector3(-60, 120, 1100)]]:
		await d.go(p[1], 60, 40, 5, 24); await d.snap("near_" + p[0])

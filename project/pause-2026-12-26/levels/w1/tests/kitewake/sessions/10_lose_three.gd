extends Node
## Flight 3 by somebody who does not touch the controls: loses, gets the Gentle offer, takes it, and goes on.
var d: Node
func offer() -> bool: return d.sees("How would you like the fighting")
func play() -> void:
	await d.wait(0.5)
	await d.tap(KEY_ENTER); await d.wait(0.5)
	await d.click_on("Fly on"); await d.wait(0.5)
	await d.click_on("Skip the talk")
	await d.until(d.flying, 10)
	var falls := [0]
	Events.phase_changed.connect(func(_f: StringName, to: StringName) -> void:
		if to == &"down": falls[0] += 1; d.note("LOSS %d after %.1f s" % [falls[0], Game.seconds()]))
	var warned := [false]
	Events.attack_warned.connect(func(_k: Node3D, _t: Node3D) -> void: warned[0] = true)
	await d.until(func() -> bool: return warned[0], 90)
	await d.wait(0.45); await d.snap("whistle_first")
	await d.wait(1.0); await d.snap("volley_first")
	var shots := 0
	for i: int in 1200:
		if offer(): break
		await d.wait(0.5)
		if Game.phase == &"down" and shots < 3:
			shots += 1; await d.snap("lost_%d" % shots); await d.wait(2.4)
	d.note("OFFER seen: %s, losses %d" % [offer(), falls[0]])
	await d.wait(0.6); await d.snap("offer")
	await d.tap(KEY_ESCAPE)
	await d.wait(0.5); d.note("after Escape: phase %s, offer %s" % [Game.phase, offer()])
	if not offer():
		await d.snap("after_escape")
		await d.tap(KEY_ESCAPE) if Game.phase == &"flying" else await d.wait(0.1)
		await d.wait(0.5); await d.snap("pause_after_offer")
		await d.click_on("Gentle"); await d.wait(0.3); await d.snap("pause_gentle_clicked")
		d.note("Gentle now %s" % Options.on("gentle"))
		if not Options.on("gentle"):
			await d.tap(KEY_RIGHT); d.note("after Right: %s" % Options.on("gentle"))
	if Game.phase == &"paused": await d.click_on("Fly on")
	await d.until(d.flying, 5)
	d.note("GENTLE PART begins, gentle=%s" % Options.on("gentle"))
	var n: int = falls[0]
	for i: int in 480:
		await d.wait(0.5)
		if falls[0] > n: break
	d.note("losses now %d" % falls[0])

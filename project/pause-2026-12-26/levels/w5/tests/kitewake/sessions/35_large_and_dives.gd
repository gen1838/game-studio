extends Node
## Flight 3 with the largest text, newcomer who dives and chases; first two steep dives.
var d: Node
var react := 0.9
var noise := 4.0
var climbs := false
var limit := 300.0
var half := -1
var fell := -1
func play() -> void:
	await d.wait(0.5)
	Options.put("text_size", 1.5)
	await d.tap(KEY_ENTER); await d.wait(0.5); await d.click_on("Fly on"); await d.wait(0.5); await d.click_on("Skip the talk")
	await d.until(d.flying, 5)
	d.state_every = 15
	d.watch_words()
	watch_rival()
	Events.kite_fell.connect(func(k: Node3D, _r: String) -> void:
		if k != d.P: fell = d.ticks; d.note("HE FELL %.1f s after half strength" % ((fell - half) / 60.0)))
	d.key(KEY_DOWN, true); await d.wait(2.2); await d.snap("dive"); d.key(KEY_DOWN, false); d.key(KEY_UP, true); await d.wait(2.0); await d.snap("pull_up"); d.let_go()
	hints()
	await d.fight2(limit, react, climbs, [Vector3(40, 0, 1140)], noise)
	d.let_go()
	d.note("RESULT phase %s, half at %.2f, fell at %.2f" % [Game.phase, half / 60.0, fell / 60.0])
	d.words_result()
	await d.wait(1); await d.snap("end")
func hints() -> void:
	await d.until(func() -> bool: return d.sees("Red pennant"), 90)
	await d.wait(1); await d.snap("hint_large")
func watch_rival() -> void:
	while Game.phase in [&"flying", &"down", &"paused"]:
		await get_tree().physics_frame
		for k: Node3D in Game.world.kites():
			if k != d.P and k.hull <= 75.0 and half < 0:
				half = d.ticks
				d.note("HALF STRENGTH: hull %.2f open %s" % [k.hull, "open" in k.flags()])
				series()
func series() -> void:
	for i: int in 9:
		if Game.phase != &"flying": return
		var foe: Node3D = null
		for k: Node3D in Game.world.kites():
			if k != d.P: foe = k
		if foe: d.note("AFTER HALF %.1f s: open %s, distance %.0f m, hull %.1f, words '%s'" % [(d.ticks - half) / 60.0, "open" in foe.flags(), foe.position.distance_to(d.P.position), foe.hull, d._disp().air_line._now.get("text", "")])
		await d.snap("half_%d" % i)
		await d.wait([0.25, 0.25, 0.5, 1.0, 1.0, 2.0, 4.0, 6.0, 1.0][i])

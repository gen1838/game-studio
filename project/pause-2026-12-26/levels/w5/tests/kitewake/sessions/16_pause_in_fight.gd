extends Node
## Pauses at the whistle, in a slip, in a volley, in a stall and after a fall, for 3 s each. Nothing may move or change.
var d: Node
func hold(name: String) -> void:
	var p: Vector3 = d.P.position; var h: float = d.P.hull; var s: float = Game.seconds()
	var k: Vector3 = Game.world.kites()[1].position
	await d.tap(KEY_ESCAPE)
	var phase := Game.phase
	var q: Vector3 = d.P.position
	await d.wait(3)
	var still: bool = d.P != null and d.P.position == q and Game.phase == phase
	d.note("PAUSE at %s: phase %s, stood still %s, hull %.0f to %.0f, rival moved %.1f m" % [name, phase, still, h, d.P.hull, Game.world.kites()[1].position.distance_to(k)])
	await d.snap("pause_" + name)
	await d.tap(KEY_ESCAPE)
	await d.wait(0.1)
	d.note("  then %s" % Game.phase)
func play() -> void:
	await d.wait(0.5)
	await d.tap(KEY_ENTER); await d.wait(0.5); await d.click_on("Fly on"); await d.wait(0.5); await d.click_on("Skip the talk")
	await d.until(d.flying, 5)
	var got := {}
	Events.attack_warned.connect(func(_k: Node3D, _t: Node3D) -> void: got["warn"] = d.ticks)
	Events.bolt_fired.connect(func(k: Node3D, _p: Vector3, _v: Vector3) -> void:
		if k != d.P: got["bolt"] = d.ticks)
	await d.until(func() -> bool: return got.has("warn"), 60); await d.wait(0.2)
	await hold("whistle")
	await d.until(func() -> bool: return got.has("bolt"), 10); await d.wait(0.1)
	await hold("volley")
	d.key(KEY_SHIFT, true); d.key(KEY_D, true); await d.wait(0.12)
	await hold("slip")
	d.let_go()
	d.key(KEY_UP, true)
	await d.until(func() -> bool: return d.P.model.stalled, 20)
	await hold("stall")
	d.let_go()
	d.note("TEST R in the middle of the fight")
	await d.tap(KEY_R); await d.wait(0.5); await d.snap("after_r")
	d.note("TEST go away from the fight")
	for i: int in 80 * 60:
		if d.flying(): d.steer_to(90, 0)
		await get_tree().physics_frame
	await d.snap("away")

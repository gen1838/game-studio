extends Node
## Flight 3 won, with a picture at each moment that matters, then the talk, the harbour, the book and the list.
var d: Node
var busy := false
func shot(name: String) -> void:
	if busy: return
	busy = true
	await d.snap(name); busy = false
func play() -> void:
	await d.wait(0.5)
	await d.tap(KEY_ENTER); await d.wait(0.5); await d.click_on("Fly on"); await d.wait(0.5); await d.click_on("Skip the talk")
	await d.until(d.flying, 5)
	var n := {}
	var once := func(name: String, after: float) -> void:
		n[name] = n.get(name, 0) + 1
		if n[name] > 2: return
		await d.wait(after); shot("%s_%d" % [name, n[name]])
	Events.attack_warned.connect(func(_k: Node3D, _t: Node3D) -> void: once.call("warned", 0.3))
	Events.bolt_hit.connect(func(k: Node3D, _b: Node3D, _x: float, _p: Vector3) -> void:
		if k != d.P: once.call("he_is_hit", 0.05))
	Events.kite_opened.connect(func(_k: Node3D, _s: float) -> void: once.call("open", 0.6))
	Events.gate_passed.connect(func(_k: Node3D, i: int) -> void: once.call("step%d" % i, 0.7))
	Events.kite_fell.connect(func(_k: Node3D, _r: String) -> void: once.call("fell", 0.9))
	await d.fight2(300, 0.5, false, [Vector3(40, 0, 1140)], 1.0)
	d.let_go()
	await d.wait(0.5)
	await d.read_talk("talk3b")
	await d.wait(1); await d.snap("harbour")
	await d.click_on("The lane book"); await d.wait(0.5); await d.snap("book")
	await d.tap(KEY_ESCAPE); await d.wait(0.4)
	await d.click_on("Choose a flight"); await d.wait(0.5); await d.snap("list")

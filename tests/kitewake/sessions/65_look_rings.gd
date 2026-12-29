extends Node
## Q in flight 1, then Barnaby's bell and wake STAGED ahead over cloud and sea, both looks.
var d: Node
func play() -> void:
	await d.wait(0.8); await d.choose("Fly"); await d.until(d.flying, 90)
	var foe: Node3D = Game.world.kites().filter(func(k: Node3D) -> bool: return k != d.P)[0]
	for look: String in ["new", "old"]:
		d.P.place_at(Transform3D(Basis.IDENTITY, Vector3(0, 230, 2700)), 34); foe.place_at(Transform3D(Basis.IDENTITY, Vector3(14, 244, 2610)), 34)
		await d.wait(0.8); Events.bell_rung.emit(foe, foe.position); await d.wait(0.8); await d.snap("rings_" + look)
		await d.tap(KEY_Q); await d.wait(0.6); await d.snap("own_bell_" + look); await d.tap(KEY_F2); await d.wait(2)

extends Node
## Flight 1 by somebody who does not care about the lesson card: flies straight to Doorstep and lands.
var d: Node
func play() -> void:
	d.style = "mouse"; d.state_every = 60
	await d.wait(0.5); await d.tap(KEY_ENTER)
	d.note("flying %s" % await d.until(d.flying, 90))
	await d.go(Vector3(0, 180, 1700), 40, 120, 8); await d.snap("arch"); await d.go(Vector3(40, 200, 1100), 40, 60)
	await d.go(Vector3(0, 185, 330), 40, 60); await d.go(Vector3(0, 165, 130), 25, 20, 5, 28)
	await d.land(Vector3(0, 150, 0)); await d.wait(1); await d.snap("landed"); await d.wait(5); await d.snap("landed_6s")
	d.note("NOW waits 60 s: %s" % await d.until(func() -> bool: return Game.phase == &"harbour", 60)); await d.snap("landed_66s")
	d.note("NOW tries to leave: mouse up, keys up, slip, space"); 
	for i: int in 60: d.mouse(0, -20); await get_tree().physics_frame
	d.key(KEY_UP, true); await d.wait(4); d.let_go(); await d.tap(KEY_SHIFT); await d.wait(2); await d.tap(KEY_SPACE); await d.wait(3)
	d.note("still at %s flags %s phase %s" % [d.plain(d.P.position), d.P.flags(), Game.phase]); await d.snap("landed_tries")

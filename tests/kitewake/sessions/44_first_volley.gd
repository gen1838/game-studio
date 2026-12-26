extends Node
## Barnaby says "First one's wide". Is it? QA_CASE: left, right, stay, up, down. Then straight on.
var d: Node
func play() -> void:
	await d.wait(0.5); await d.tap(KEY_ENTER); await d.wait(0.6); await d.tap(KEY_ENTER); await d.wait(0.6); await d.click_on("Skip the talk")
	d.note("flying %s" % await d.until(d.flying, 60))
	var got := [false]
	Events.attack_warned.connect(func(_k: Node3D, _t: Node3D) -> void: got[0] = true)
	d.note("whistle %s" % await d.until(func() -> bool: return got[0], 90)); await d.snap("whistle")
	await d.wait(0.6); await d.snap("whistle_06")
	var what := OS.get_environment("QA_CASE")
	if what != "stay":
		var k: int = {"left": KEY_A, "right": KEY_D, "up": KEY_W, "down": KEY_S}[what]
		d.key(KEY_SHIFT, true); d.key(k, true); await d.wait(0.1); d.key(KEY_SHIFT, false); d.key(k, false)
	await d.wait(0.6); await d.snap("bolts"); await d.wait(4)
	d.note("RESULT %s: hull %.0f of 100 after the first volley" % [what, d.P.hull])

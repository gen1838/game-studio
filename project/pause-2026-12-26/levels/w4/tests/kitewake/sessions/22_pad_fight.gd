extends Node
## Flight 3 by gamepad only: menus, prompts, slip, shoot, line, bell.
var d: Node
func play() -> void:
	d.style = "pad"
	await d.wait(0.5)
	await d.pad_tap(JOY_BUTTON_A); await d.wait(0.5); await d.pad_tap(JOY_BUTTON_A); await d.wait(0.5)
	for i: int in 12:
		if not d.sees("Skip the talk"): break
		await d.pad_tap(JOY_BUTTON_A); await d.wait(0.15)
	d.note("flying %s" % await d.until(d.flying, 5))
	var got := {}
	Events.attack_warned.connect(func(_k: Node3D, _t: Node3D) -> void: got["warn"] = got.get("warn", 0) + 1)
	await d.until(func() -> bool: return got.has("warn"), 60); await d.wait(0.35)
	d.axis(0, 1.0); await d.wait(0.05); await d.pad_tap(JOY_BUTTON_A); await d.wait(0.1); await d.snap("pad_slip"); d.axis(0, 0.0)
	await d.wait(1.5)
	await d.fight2(120, 1.0, false, [Vector3(40, 0, 1140)], 1.0)
	d.note("phase %s" % Game.phase); await d.wait(0.5); await d.snap("pad_end")

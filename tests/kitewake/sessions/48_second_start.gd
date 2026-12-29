extends Node
## The program started again on a home that was played before: title, "Choose a flight", "Fly on".
var d: Node
func play() -> void:
	await d.wait(1); await d.snap("title"); d.note("buttons: %s" % [["Fly", "Fly on", "Choose a flight", "Practise flying", "Settings", "Leave the game"].filter(func(w: String) -> bool: return d.sees(w))])
	await d.click_on("Choose a flight"); await d.wait(0.6); await d.snap("list"); await d.tap(KEY_ESCAPE); await d.wait(0.5); await d.snap("back")
	await d.click_on("Fly on"); await d.wait(1); await d.snap("fly_on")
	if d.sees("Skip the talk"): await d.click_on("Skip the talk")
	d.note("flying %s: %s" % [await d.until(d.flying, 60), Game.flight]); await d.wait(2); await d.snap("in_flight")
	await d.tap(KEY_ESCAPE); await d.wait(0.3); get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST); await d.wait(1); d.note("STILL HERE after the window was closed")

extends Node
## Retries: a fall in each flight, "start again" by holding R and from the menu, "Choose a flight", leaving in mid-flight.
var d: Node
func fall(name: String) -> void:
	d.note("FALL in %s" % name); d.key(KEY_DOWN, true)
	d.note("down %s" % await d.until(func() -> bool: return Game.phase == &"down", 60)); await d.wait(0.5); await d.snap(name + "_down"); d.let_go()
	d.note("flies again %s" % await d.until(d.flying, 10)); await d.wait(1.0); await d.snap(name + "_again"); d.note("%s after the fall at %s, piece %s" % [name, d.plain(d.P.position), Game.world.runner.piece.step["id"]])
func choose(what: String) -> void:
	await d.click_on("Choose a flight"); await d.wait(0.5); await d.snap("list_" + what.get_slice(" ", 0)); await d.click_on(what); await d.wait(0.6)
	if d.sees("Skip the talk"): await d.click_on("Skip the talk")
	d.note("%s flying %s" % [what, await d.until(d.flying, 60)])
func hold_r(name: String) -> void:
	await d.tap(KEY_R, 0.2); await d.wait(0.3); var t: float = Game.seconds(); d.note("R tapped: flight clock %.1f" % t)
	d.key(KEY_R, true); await d.wait(0.35); await d.snap(name + "_hold_r"); await d.wait(0.5); d.key(KEY_R, false); await d.wait(0.3)
	d.note("R held: flight clock %.1f, at %s" % [Game.seconds(), d.plain(d.P.position)])
func leave() -> void:
	await d.tap(KEY_ESCAPE); await d.wait(0.3); await d.click_on("Stop and go to the harbour"); await d.wait(0.6); d.note("phase %s" % Game.phase)
	await d.snap("harbour_after_leaving"); await d.click_on("Title screen"); await d.wait(0.5)
func play() -> void:
	d.style = "mouse"
	await d.wait(0.6); await d.snap("title")
	await choose("The Letter"); await d.wait(4); await fall("f1_lesson")
	d.note("LESSON %s" % await d.learn(Vector3(0, 200, 2950), 150, false)); await d.go(Vector3(0, 180, 1700), 40, 90, 8); await fall("f1_race"); await hold_r("f1"); await leave()
	await choose("Pasco"); await d.wait(5); await fall("f2"); await hold_r("f2"); await leave()
	await choose("First Whistle"); await d.wait(3); await fall("f3")
	await d.tap(KEY_ESCAPE); await d.wait(0.3); await d.snap("pause"); await d.click_on("Start this flight again"); await d.wait(0.5); d.note("again from the menu: %s, clock %.1f" % [Game.phase, Game.seconds()]); await leave()
	await d.click_on("Practise flying"); d.note("practice %s" % await d.until(d.flying, 60)); await d.wait(3); await d.snap("practice"); await leave()
	await d.click_on("Leave the game"); await d.wait(1); d.note("STILL HERE after Leave the game"); await d.snap("leave")

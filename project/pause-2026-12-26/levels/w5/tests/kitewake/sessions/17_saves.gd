extends Node
## What the title says about the save it found (the file is prepared from outside), and whether the game goes on.
var d: Node
func play() -> void:
	await d.wait(0.6)
	await d.snap("title" )
	d.note("problem '%s', won flights %s" % [Game.save_problem, Game.progress["flights"].keys()])
	await d.tap(KEY_ENTER); await d.wait(1.0); await d.snap("then")
	d.note("phase %s" % Game.phase)

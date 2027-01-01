extends Node
## Times the parts of ui.gd at the end of a flight, several times over.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Game.pause_without_focus = false; Game.load_progress("")
	run.call_deferred()
func ms(from: int) -> float: return (Time.get_ticks_usec() - from) / 1000.0
func run() -> void:
	for i in 5: await get_tree().process_frame
	load("res://core/preparing.gd").set(&"on", false)
	var ui := get_tree().root.find_children("Ui", "", true, false)[0]
	var all: Array[float] = []
	for time in 16:
		Game.start_flight("the_letter", 1)
		for i in 10: await RenderingServer.frame_post_draw
		Game.progress["flights"]["the_letter"] = {"won": true, "best_seconds": 1.0}
		Events.flight_ended.emit("the_letter", true); Game.world.clear(); Game.phase = Game.HARBOUR
		var t := Time.get_ticks_usec(); ui.call(&"_phase_changed", Game.FLYING, Game.HARBOUR); all.append(snappedf(ms(t), 0.1))
		for i in 3: await RenderingServer.frame_post_draw
	var first := all[0]; all.sort(); print("SEE ui.gd, 16 ends: first %.1f, least %.1f, middle %.1f, most %.1f" % [first, all[0], all[8], all[-1]])
	print("SEE all"); get_tree().quit()

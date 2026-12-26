extends RefCounted
## Reading ahead at the title (core/ahead.gd). Whether that holds up a picture only the measuring tool can say, on a
## PC with a graphics card (core/driver/frame_watch.gd).


func test_drawn_ahead(t: Check) -> void:
	Game.to_title()
	var ahead := Ahead.new()
	Preparing.on = true
	t.tree.root.add_child(ahead)
	var files := ahead._files.size()
	t.ok(files > 10, "only %d files to read ahead" % files)
	var begun := Time.get_ticks_msec()
	while not ahead.is_done() and Time.get_ticks_msec() - begun < 120000:
		await t.tree.process_frame
	t.ok(ahead.is_done(), "reading ahead does not end")
	t.equal(ahead._kept.size(), files, "files that were read")
	Preparing.on = false
	ahead.free()


## In flight nothing more is read.
func test_drawn_ahead_waits_in_flight(t: Check) -> void:
	Game.start_flight("first_flight", 1)
	Preparing.on = true
	var ahead := Ahead.new()
	t.tree.root.add_child(ahead)
	var files := ahead._files.size()
	for i in 5:
		await t.tree.process_frame
	t.equal(ahead._files.size(), files, "files still to read")
	Preparing.on = false
	ahead.free()
	Game.to_harbour()

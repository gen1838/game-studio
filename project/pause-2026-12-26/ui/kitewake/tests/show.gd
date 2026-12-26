extends Node
var out := ""
var times := {}
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--show="): out = a.trim_prefix("--show=")
	Game.pause_without_focus = false; Game.load_progress("")
	run.call_deferred()
func snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n]); print("SNAP ", n)
func fly(ui: Node, called: String, shot: String) -> void:
	var start := Time.get_ticks_msec()
	var pictures := 0
	Events.flight_started.connect(func(_a: String, _b: int) -> void: print("SEE %s world built after %d ms" % [called, Time.get_ticks_msec() - start]), CONNECT_ONE_SHOT)
	ui.call(&"_open_flight", called)
	var taken := 0
	while Game.preparing or pictures < 2:
		await RenderingServer.frame_post_draw
		pictures += 1
		var c: Variant = Game._preparing._cover
		if pictures == 1:
			get_viewport().get_texture().get_image().save_png("%s/cover_%s_0.png" % [out, shot])
		if c != null and c.get(&"part") > 0.55 and taken == 0:
			taken = 1
			print("SEE part %.2f, words %s" % [c.get(&"part"), Game.world.flight.get("name", "?") if Game.world else "?"])
			get_viewport().get_texture().get_image().save_png("%s/cover_%s_1.png" % [out, shot])
		if pictures in [1, 2, 3]: print("SEE %s picture %d after %d ms" % [called, pictures, Time.get_ticks_msec() - start])
	print("SEE %s: %d pictures, %d ms, not drawn before: %d" % [called, pictures, Time.get_ticks_msec() - start, Preparing._done.size()])
func run() -> void:
	for i in 10: await get_tree().process_frame
	var ui := get_tree().root.find_child("Ui", true, false)
	Game.start_flight("pascos_stairs")
	for node: GeometryInstance3D in Game.world.find_children("*", "GeometryInstance3D", true, false):
		for each: String in Preparing.ways(node): Preparing._done[each] = true
	Game.to_harbour(); await get_tree().process_frame
	Options.put("text_size", 1.5); UiLook.text_scale = 1.5; ui._root.theme = UiLook.theme()
	for i in 3: await get_tree().process_frame
	print("SEE text scale ", UiLook.text_scale)
	await fly(ui, "pascos_stairs", "largest")
	get_tree().quit()

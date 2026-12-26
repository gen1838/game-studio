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
			get_viewport().get_texture().get_image().save_png("%s/cover_%s_1.png" % [out, shot])
		if pictures in [1, 2, 3]: print("SEE %s picture %d after %d ms" % [called, pictures, Time.get_ticks_msec() - start])
	print("SEE %s: %d pictures, %d ms, not drawn before: %d" % [called, pictures, Time.get_ticks_msec() - start, Preparing._done.size()])
func run() -> void:
	for i in 10: await get_tree().process_frame
	var ui := get_tree().root.find_child("Ui", true, false)
	await snap("cover_title")
	ui.call(&"_do", &"flights"); for i in 3: await get_tree().process_frame
	await snap("cover_list_title")
	Game.to_harbour(); for i in 3: await get_tree().process_frame
	Preparing._done["all"] = true; Preparing.on = false
	Game.open_flight("the_letter"); await get_tree().process_frame
	for way: String in ["x"]:
		for node: GeometryInstance3D in Game.world.find_children("*", "GeometryInstance3D", true, false):
			for each: String in Preparing.ways(node): Preparing._done[each] = true
	Preparing.on = true
	Game.to_harbour(); await get_tree().process_frame
	await fly(ui, "pascos_stairs", "second")
	Game.to_harbour(); await get_tree().process_frame
	await fly(ui, "first_whistle", "third")
	Game.to_harbour(); await get_tree().process_frame
	await fly(ui, "the_letter", "again")
	# Still pictures of the card itself, over everything.
	var c: Control = Game._preparing._cover
	Game._preparing.visible = true
	if c == null: c = (load("res://ui/preparing.gd") as GDScript).new(); Game._preparing.add_child(c); c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for each: Array in [["half", 1.0, false, "pascos_stairs", 0.6], ["large", 1.5, false, "pascos_stairs", 0.6], ["still", 1.5, true, "first_whistle", 0.6], ["practice", 1.0, false, "first_flight", 0.0]]:
		Options.put("text_size", each[1]); UiLook.text_scale = each[1]; Options.put("reduce_motion", each[2])
		UiCover.flight = each[3]; c.call(&"show_part", 0.0); c.call(&"show_part", each[4])
		await get_tree().process_frame; await snap("card_" + each[0])
	Options.put("text_size", 1.5); UiLook.text_scale = 1.5; Options.put("reduce_motion", false)
	Game._preparing.visible = false
	Game.start_flight("first_whistle")
	Game.world.runner.set_physics_process(false); Game.world.flight["crossbow"] = true
	for k in Game.world.kites().slice(1): Game.world.remove_kite(k)
	for i in 5: await get_tree().process_frame
	ui._root.theme = UiLook.theme()
	var me := Game.world.player
	me.pilot = Hard.new(); Game.world.put(me, {"position": [0, 420, 900]})
	var b := Game.world.add_kite(&"barnaby", null, {}); b.set_physics_process(false)
	RenderingServer.render_loop_enabled = false
	var shot := false
	for i in 400:
		await get_tree().physics_frame
		b.global_position = me.global_transform * Vector3(20, 10, -90)
		if ui.display._own.any(ui.display.plates[0].get_rect().grow(-14.0).intersects) and ui.display.plates[0].modulate.a < 0.3 and not shot:
			shot = true
			RenderingServer.render_loop_enabled = true; await get_tree().process_frame; await snap("plate_slip"); RenderingServer.render_loop_enabled = false
	Options.put("text_size", 1.0); UiLook.text_scale = 1.0; ui._root.theme = UiLook.theme()
	me.pilot = null; Game.world.put(me, {"position": [0, 420, 900]})
	for i in 30: await get_tree().physics_frame
	b.global_position = me.global_transform * Vector3(20, 14, -90)
	Events.bell_rung.emit(b, b.global_position)
	for i in 30: await get_tree().physics_frame
	b.global_position = me.global_transform * Vector3(-16, -6, -70); b.fallen = true
	for i in 4: await get_tree().physics_frame
	RenderingServer.render_loop_enabled = true; await get_tree().process_frame; await snap("ring_falls")
	print("SEE slip shot ", shot)
	get_tree().quit()
class Hard:
	extends RefCounted
	func think(_k: Node3D, _d: float) -> KiteInput:
		var i := KiteInput.new(); i.steer = Vector2(-1, 0.3); i.slip = Vector2(-1, 0); return i

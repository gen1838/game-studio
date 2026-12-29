extends Node
var out := ""
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--show="): out = a.trim_prefix("--show=")
	Game.pause_without_focus = false; Game.load_progress("")
	run.call_deferred()
func snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n]); print("SNAP ", n)
func ticks(n: int) -> void:
	for i in n: await get_tree().physics_frame
func text(s: float) -> void:
	Options.put("text_size", s); Options.apply(get_tree())
	(get_tree().root.find_child("Ui", true, false)._root as Control).theme = UiLook.theme()
func run() -> void:
	for i in 5: await get_tree().process_frame
	var ui := get_tree().root.find_child("Ui", true, false)
	Preparing.on = false
	Game.start_flight("first_flight")
	Game.world.runner.set_physics_process(false)
	var me := Game.world.player
	var hands := Hands.new()
	me.pilot = hands
	var deck: Vector3 = Game.world.sky.get(&"deck")
	var way: Vector3 = Game.world.sky.get(&"deck_way")
	var from := deck + way * 26.0 + Vector3.UP * 3.0
	RenderingServer.render_loop_enabled = false
	Game.world.put(me, {"position": [from.x, from.y, from.z], "yaw": rad_to_deg(atan2(-way.x, way.z)), "pitch": -10.0, "speed": 21.0})
	await ticks(400)
	print("SEE landed ", me.model.landed, " speed ", me.speed, " spread ", me.model.spread)
	for one: Array in [[1.0, 1], [1.5, 2]]:
		text(one[0])
		Events.line_spoken.emit("tam", "a2_f9_310")
		await ticks(20)
		ui.display.sheet.page = one[1]
		RenderingServer.render_loop_enabled = true
		for k in 3: await get_tree().process_frame
		await snap("red_%s" % one[0])
		RenderingServer.render_loop_enabled = false
	text(1.0)
	RenderingServer.render_loop_enabled = true
	Game.to_harbour(); await get_tree().process_frame
	for key: String in ["a2_f12_450", "a2_f9_310"]:
		ui._talk([key] as Array[String], func() -> void: pass)
		for k in 4: await get_tree().process_frame
		await snap("talk_" + key)
		ui._close()
	# Does the card of flight 1 stand in a picture of the next flight?
	for round in 3:
		Game.start_flight("the_letter")
		for k in 8: await get_tree().process_frame
		print("SEE card in flight 1: ", ui.display.lesson.visible)
		Game.to_harbour()
		for k in 3: await get_tree().process_frame
		if round == 0: await RenderingServer.frame_post_draw
		elif round == 1: await get_tree().physics_frame
		else: await get_tree().process_frame
		Game.start_flight("first_flight")
		for k in 3:
			await RenderingServer.frame_post_draw
			print("SEE next flight, picture ", k + 1, " card ", ui.display.lesson.is_visible_in_tree())
	get_tree().quit()
class Hands:
	extends RefCounted
	var spread := 1.0
	func think(_k: Node3D, _d: float) -> KiteInput:
		var i := KiteInput.new(); i.spread = spread; return i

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
	for open: float in [1.0, 0.0]:
		hands.spread = open
		Events.goal_changed.emit("")
		await ticks(120)
		for one: Array in [[1.0, "a2_f9_310"], [1.5, "a2_f9_310"], [1.0, "a3_post_sten"]]:
			text(one[0])
			Events.line_spoken.emit("tam", "a3_f24_395"); Events.line_spoken.emit("tam", one[1])
			await ticks(60)
			RenderingServer.render_loop_enabled = true
			for i in 3: await get_tree().process_frame
			print("SEE own ", ui.display._own, " letter ", ui.display.parts.get("letter"), " landed ", me.model.landed)
			await snap("letter_%d_%s_%s" % [int(open), one[0], one[1]])
			RenderingServer.render_loop_enabled = false
			await ticks(300)
	get_tree().quit()
class Hands:
	extends RefCounted
	var spread := 1.0
	func think(_k: Node3D, _d: float) -> KiteInput:
		var i := KiteInput.new(); i.spread = spread; return i

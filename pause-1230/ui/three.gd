extends Node
var out := ""
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--show="): out = a.trim_prefix("--show=")
	Game.pause_without_focus = false; Game.load_progress("")
	run.call_deferred()
func ticks(n: int) -> void:
	RenderingServer.render_loop_enabled = false
	for i in n: await get_tree().physics_frame
	RenderingServer.render_loop_enabled = true
func snap(n: String) -> void:
	for i in 3: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n]); print("SNAP ", n)
func look(n: String, from: Vector3, at: Vector3, fov := 50.0) -> void:
	var c := Game.world.camera
	c.set_process(false); c.set_physics_process(false); c.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	c.fov = fov
	c.look_at_from_position(from, at)
	await snap(n)
func clock(h: float) -> void:
	for n in get_tree().root.find_children("*", "", true, false):
		if n.has_method(&"set_hour"): n.call(&"set_hour", h)
func fdir(turn: float) -> Vector3: return Vector3(sin(deg_to_rad(turn)), 0, cos(deg_to_rad(turn)))
func run() -> void:
	for i in 5: await get_tree().process_frame
	Preparing.on = false
	get_window().grab_focus()
	Game.pause_without_focus = false
	var hours := [["day", 10.0], ["dusk", 18.8], ["night", 23.0]]
	Game.start_flight("the_letter")
	Game.world.runner.set_physics_process(false)
	Events.goal_changed.emit("")
	var me := Game.world.player
	var mine := Hands.new(); mine.spread = 0.0; me.pilot = mine
	for h: Array in hours:
		Game.world.put(me, {"position": [150, 240, 330], "yaw": -25.0, "speed": 36.0})
		mine.steer = Vector2.ZERO
		clock(h[1])
		await ticks(20)
		mine.steer = Vector2(0.28, 0.0)
		await ticks(24)
		await snap("calm_" + h[0])
	Game.start_flight("first_whistle")
	Game.world.runner.set_physics_process(false)
	Events.goal_changed.emit("")
	me = Game.world.player
	var him: Node3D = null
	for k in Game.world.kites():
		if k != me: him = k
	mine = Hands.new(); mine.spread = 0.0; me.pilot = mine
	var his := Hands.new(); his.spread = 0.0; him.pilot = his
	var shows := get_tree().root.find_children("*", "UiDisplay", true, false)[0] as UiDisplay
	for h: Array in hours:
		for what: String in ["talk", "slip", "left", "behind", "ahead", "hurt"]:
			if what in ["left", "behind", "ahead", "hurt"] and h[0] != "day": continue
			me.set(&"shots", 8.4)
			Game.world.put(me, {"position": [150, 240, 330], "yaw": -25.0, "speed": 36.0})
			var p := Transform3D(Basis(Vector3.UP, deg_to_rad(25.0)), Vector3(150, 240, 330)) * ({"talk": Vector3(9, 3, -24), "slip": Vector3(12, 2, 38), "left": Vector3(-12, 2, 38), "behind": Vector3(1, 2, 40), "ahead": Vector3(8, 6, -70), "hurt": Vector3(9, 3, -24)}[what] as Vector3)
			Game.world.put(him, {"position": [p.x, p.y, p.z], "yaw": 150.0 if what == "ahead" else -40.0 if what in ["talk", "hurt"] else -25.0, "speed": 36.0})
			mine.steer = Vector2.ZERO; his.steer = Vector2.ZERO
			clock(h[1])
			await ticks(20)
			mine.steer = Vector2(0.28, 0.0); his.steer = Vector2(0.6, 0.2)
			if what == "talk": Events.line_spoken.emit("barnaby", "Next one's real. Be elsewhere.")
			elif what != "hurt": Events.attack_warned.emit(him, me)
			if what == "hurt": me.set(&"hull", Rules.num("player_kite.hull") * 0.5)
			await ticks(24)
			me.set(&"shots", 8.4)
			await ticks(1)
			await snap(what + "_" + h[0])
			for c in shows.slip_sign.get_children():
				if c is UiStroke and what in ["slip", "left", "behind", "ahead"]: print("SEE red ", what, " way ", shows.slip_sign._way, " ", c.picture, " on ", c.is_on(), " vis ", c.is_visible_in_tree(), " at ", c.position, " turn ", c.rotation, " box ", c.box, " size ", UiStroke.texture(c.picture).get_size(), " s ", c._look.get_shader_parameter(&"shown"), " g ", c._look.get_shader_parameter(&"gone"), " body ", c._look.get_shader_parameter(&"body"), " mod ", c.modulate, c.self_modulate)
			print("SEE ", what, " shots ", me.get(&"shots"), " danger ", shows.mirror.in_danger())
			if what not in ["talk", "hurt"]: Events.attack_ended.emit(him)
			shows.air_line.clear()
			await ticks(20)
	print("SEE all")
	get_tree().quit()
func disc(n: int, r: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in n: o.append(Vector2(cos(TAU * i / n), sin(TAU * i / n)) * r)
	return o
class Hands:
	extends RefCounted
	var spread := 1.0
	var steer := Vector2.ZERO
	var fire := false
	func think(_k: Node3D, _d: float) -> KiteInput:
		var i := KiteInput.new(); i.spread = spread; i.steer = steer; i.fire = fire; return i


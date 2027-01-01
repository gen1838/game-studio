extends Node
var out := ""
var only: PackedStringArray = []
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--show="): out = a.trim_prefix("--show=")
		if a.begins_with("--shapes="): only = a.trim_prefix("--shapes=").split(",")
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
var shows: UiDisplay
var me: Node3D
var him: Node3D
var mine: Hands
var his: Hands
func shape(size: Vector2i, text: float) -> void:
	get_window().size = size
	Options.put("text_size", text); Options.apply(get_tree())
func start(flight: String) -> void:
	Game.start_flight(flight)
	var idle := Game.world.runner; idle.set_physics_process(false)
	for of: Signal in [Events.landed, Events.kite_fell]:
		for each: Dictionary in of.get_connections():
			if (each["callable"] as Callable).get_object() == idle: of.disconnect(each["callable"])
	Events.goal_changed.emit("")
	me = Game.world.player; him = null
	for k in Game.world.kites():
		if k != me: him = k
	mine = Hands.new(); mine.spread = 0.0; me.pilot = mine
	if him != null:
		his = Hands.new(); his.spread = 0.0; him.pilot = his
const FROM := Vector3(150, 240, 330)
func at(place: Vector3, turned: float, hour: float, n := 24) -> void:
	me.set(&"shots", 8.4)
	Game.world.put(me, {"position": [FROM.x, FROM.y, FROM.z], "yaw": -25.0, "speed": 36.0})
	mine.steer = Vector2.ZERO
	if him != null:
		var p := Transform3D(Basis(Vector3.UP, deg_to_rad(25.0)), FROM) * place
		Game.world.put(him, {"position": [p.x, p.y, p.z], "yaw": turned, "speed": 36.0})
		his.steer = Vector2.ZERO
	clock(hour); Game.world.sky._hour_from = hour
	await ticks(16)
	mine.steer = Vector2(0.28, 0.0)
	if him != null: his.steer = Vector2(0.4, 0.1)
	await ticks(n)
const WAYS := {"right": Vector3(12, 2, 38), "left": Vector3(-12, 2, 38), "below": Vector3(1, 2, 40), "aheadright": Vector3(8, 6, -70), "aheadleft": Vector3(-14, 4, -70)}
func attack(way: String, name: String, hour: float, hull := 1.0) -> void:
	await at(WAYS[way], 150.0 if way.begins_with("ahead") else -25.0, hour, 8)
	me.set(&"hull", Rules.num("player_kite.hull") * hull)
	Events.attack_warned.emit(him, me)
	me.set(&"shots", 8.4)
	await ticks(18)
	await snap(name)
	print("SEE ", name, " way ", shows.slip_sign._way, " parts ", shows.parts)
	Events.attack_ended.emit(him)
	await ticks(16)
func run() -> void:
	for i in 5: await get_tree().process_frame
	Preparing.on = false
	get_window().grab_focus()
	shows = get_tree().root.find_children("*", "UiDisplay", true, false)[0] as UiDisplay
	for each: Array in [["hd", Vector2i(1920, 1080), 1.0], ["hd150", Vector2i(1920, 1080), 1.5], ["w", Vector2i(2560, 1080), 1.0], ["s10", Vector2i(1280, 800), 1.25], ["s43", Vector2i(1024, 768), 1.0], ["s43big", Vector2i(1024, 768), 1.5]]:
		if not only.is_empty() and not each[0] in only: continue
		var n: String = each[0] + "_"
		var full: bool = each[0] == "hd"
		shape(each[1], each[2])
		await ticks(4)
		start("the_letter")
		Options.put("sound_signs", true)
		await at(Vector3.ZERO, 0.0, 10.0)
		Events.goal_changed.emit("[slip] Red pennant, whistle, then slip aside.")
		await ticks(20); await snap(n + "hint")
		Events.goal_changed.emit("a1_f1_goal_dive")
		var real := Game.world.runner
		var teacher := Teacher.new(); Game.world.runner = teacher
		teacher.lesson = {"move": "climb", "goal": "a1_f1_goal_climb", "hint": "a1_f1_hint_climb", "share": 0.6, "gained": 23.0}
		shows.set_physics_process(false); shows._again = 0.4
		await ticks(40); await snap(n + "step")
		shows._again = 0.0; shows.set_physics_process(true)
		teacher.lesson["share"] = 1.0
		await ticks(4)
		if full: await snap(n + "step_done")
		Game.world.runner = real; teacher.free()
		Events.goal_changed.emit("")
		var before := Air.source
		var wind := Wind.new(); Air.source = wind; wind.lift = -6.0
		await ticks(80)
		if full or each[2] > 1.4: await snap(n + "sinking")
		Air.source = before; wind.free()
		if full:
			UiDevice.pad = true
			Events.goal_changed.emit("[fire] Shoot at the cloth."); await ticks(20)
			UiDevice.pad = true; await ticks(2); await snap(n + "pad")
			UiDevice.pad = false; Events.goal_changed.emit("")
			await at(Vector3.ZERO, 0.0, 23.0); await snap(n + "night_calm")
		start("first_whistle")
		if full: print("SEE bolts before the first whistle: ", UiDisplay.is_armed(), ", the flight says ", Game.world.flight.get("crossbow"))
		Game.world.flight["crossbow"] = true
		await at(Vector3(9, 3, -24), -40.0, 10.0, 4)
		Events.line_spoken.emit("barnaby", "Next one's real. Be elsewhere."); await ticks(20)
		await snap(n + "talk")
		if full: Events.kite_opened.emit(him, 3.0); await ticks(6); await snap(n + "open"); Events.kite_closed.emit(him)
		shows.air_line.clear()
		await at(Vector3(9, 3, -24), -40.0, 10.0, 4)
		Events.line_spoken.emit("barnaby", LONGEST); await ticks(20); await snap(n + "longest"); shows.air_line.clear()
		for way: String in WAYS: await attack(way, n + way, 10.0)
		await attack("left", n + "left_hurt", 10.0, 0.3)
		await attack("below", n + "below_hurt", 10.0, 0.3)
		me.set(&"hull", Rules.num("player_kite.hull") * 0.6); await ticks(16); await snap(n + "hurt")
		if full:
			for hour: Array in [["dusk", 18.8], ["night", 23.0]]:
				await attack("right", n + "right_" + hour[0], hour[1])
				await at(Vector3(9, 3, -24), -40.0, hour[1], 4)
				Events.line_spoken.emit("barnaby", "Next one's real. Be elsewhere."); await ticks(20)
				await snap(n + "talk_" + hour[0]); shows.air_line.clear()
			Options.put("help_slip", "never"); await attack("right", n + "whistle", 10.0); Options.put("help_slip", "always")
			UiDevice.pad = true; await attack("below", n + "below_pad", 10.0); UiDevice.pad = false
			me.set(&"shots", 0.4)
			me.set(&"hull", Rules.num("player_kite.hull"))
			Game.world.put(me, {"position": [150, Game.world.sea_level + 26.0, 330], "yaw": -25.0, "speed": 15.0}); await ticks(3)
			me.set(&"shots", 0.4); await snap(n + "slow_low_empty")
			await at(Vector3(9, 3, -24), -40.0, 10.0, 4)
			Events.bell_rung.emit(him, him.global_position); await ticks(30); await snap(n + "bell")
		Events.kite_fell.emit(me, "bolt")
		Events.line_spoken.emit("barnaby", "Got you. Again?")
		await ticks(20); await snap(n + "fallen")
	if not only.is_empty() and not "time" in only:
		print("SEE all"); get_tree().quit(); return
	# How long the display's own scripts take for one picture, with everything on it: speech, then an attack.
	shape(Vector2i(1920, 1080), 1.0); start("first_whistle"); Game.world.flight["crossbow"] = true
	me.set(&"hull", Rules.num("player_kite.hull") * 0.5)
	await at(WAYS["right"], -25.0, 10.0, 4); me.set(&"hull", Rules.num("player_kite.hull") * 0.5)
	Events.line_spoken.emit("barnaby", LONGEST); Events.goal_changed.emit("a1_f1_goal_dive"); await ticks(20)
	await timed("speech and goal")
	Events.attack_warned.emit(him, me); await timed("the attack's first 60 pictures")
	print("SEE all")
	get_tree().quit()
const LONGEST := "a3_f24_110"
func timed(what: String) -> void:
	var worst := 0; var all := 0
	var parts: Array[Node] = [shows]
	parts.append_array(shows.find_children("*", "Control", true, false).filter(func(c: Node) -> bool: return c.has_method(&"_process") and c.get_script() != null))
	for i: int in 60:
		var from := Time.get_ticks_usec()
		for part: Node in parts: part.call(&"_process", 1.0 / 60.0)
		var took := Time.get_ticks_usec() - from
		worst = maxi(worst, took); all += took
		await get_tree().process_frame
	print("SEE time, ", what, ": on average ", all / 60, " us, worst ", worst, " us")
class Teacher:
	extends Node
	var lesson := {}
class Wind:
	extends Node
	var lift := 0.0
	func sample_air(_at: Vector3, out: Air) -> void: out.lift = lift
class Hands:
	extends RefCounted
	var spread := 1.0
	var steer := Vector2.ZERO
	var fire := false
	func think(_k: Node3D, _d: float) -> KiteInput:
		var i := KiteInput.new(); i.spread = spread; i.steer = steer; i.fire = fire; return i


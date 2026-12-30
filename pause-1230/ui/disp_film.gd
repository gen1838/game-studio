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
	Game.world.runner.set_physics_process(false)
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
	clock(hour)
	await ticks(16)
	mine.steer = Vector2(0.28, 0.0)
	if him != null: his.steer = Vector2(0.4, 0.1)
	await ticks(n)
const WAYS := {"right": Vector3(12, 2, 38), "left": Vector3(-12, 2, 38), "below": Vector3(1, 2, 40), "aheadright": Vector3(8, 6, -70), "aheadleft": Vector3(-14, 4, -70)}
func attack(way: String, name: String, hour: float) -> void:
	await at(WAYS[way], 150.0 if way.begins_with("ahead") else -25.0, hour, 8)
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
	start("first_whistle")
	Game.world.flight["crossbow"] = true
	await at(WAYS["right"], -25.0, 10.0)
	# One picture is one sixtieth of a second here (--fixed-fps 60), so every sixth is a tenth.
	for i: int in 43:
		if i == 3: Events.attack_warned.emit(him, me)
		if i == 33: Events.attack_ended.emit(him)
		await RenderingServer.frame_post_draw
		if i % 6 == 0:
			get_viewport().get_texture().get_image().save_png("%s/film_%d.png" % [out, i / 6]); print("SNAP film ", i / 6, " shown ", shows.slip_sign._stroke._shown, " gone ", shows.slip_sign._stroke._gone)
	print("SEE all")
	get_tree().quit()
class Hands:
	extends RefCounted
	var spread := 1.0
	var steer := Vector2.ZERO
	var fire := false
	func think(_k: Node3D, _d: float) -> KiteInput:
		var i := KiteInput.new(); i.spread = spread; i.steer = steer; i.fire = fire; return i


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
	Game.start_flight("the_letter")
	Game.world.runner.set_physics_process(false)
	Events.goal_changed.emit("")
	var me := Game.world.player
	var mine := Hands.new(); mine.spread = 0.0; me.pilot = mine
	var shows := get_tree().root.find_children("*", "UiDisplay", true, false)[0] as UiDisplay
	var call := Call.new()
	for i in 12: call.roll.append("k%d" % i)
	call.lit = ["k0", "k1", "k2", "k4", "k5", "k6", "k7", "k9", "k10"]
	for h: Array in [["day", 10.0], ["dusk", 18.8], ["night", 23.0]]:
		Game.world.put(me, {"position": [150, 240, 330], "yaw": -25.0, "speed": 36.0})
		mine.steer = Vector2.ZERO
		clock(h[1])
		shows.mirror.lamps.asks = call
		call.seconds = 100.0; call.rolled_at = 100.0
		await ticks(20)
		mine.steer = Vector2(0.28, 0.0)
		call.seconds = 101.6; await ticks(20)
		await snap("lamps_%s_half" % h[0]); print("SEE ", shows.mirror.lamps.says)
		call.seconds = 104.0; await ticks(20)
		await snap("lamps_%s_all" % h[0]); print("SEE ", shows.mirror.lamps.says)
		shows.mirror.lamps.asks = null; shows.mirror.lamps.clear()
	print("SEE all")
	get_tree().quit()
class Call:
	extends RefCounted
	var roll: Array = []
	var lit: Array = []
	var rolled_at := 0.0
	var seconds := 0.0
class Hands:
	extends RefCounted
	var spread := 1.0
	var steer := Vector2.ZERO
	var fire := false
	func think(_k: Node3D, _d: float) -> KiteInput:
		var i := KiteInput.new(); i.spread = spread; i.steer = steer; i.fire = fire; return i


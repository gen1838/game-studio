extends "res://tests/test_zz_last.gd"
## At the moment of drawing: how far is the light from where it belongs, seen from the camera that draws.
var bells: BellGlow
var him: Node3D
var struck: Vector3
var most := {"drawn_him": 0.0, "drawn_struck": 0.0, "early": 0.0, "ticks": 0, "n": 0}
var tick := 0
var follows := true
func _angle(to: Vector3) -> float:
	var cam := Game.get_viewport().get_camera_3d().get_global_transform_interpolated().origin
	return rad_to_deg(((bells._ringing[-1]["shown"] as Node3D).global_position - cam).angle_to(to - cam))
func _drawn() -> void:
	if bells == null or bells._ringing.is_empty() or him == null: return
	if bells._ringing[-1]["age"] < 0.05: return
	var goal := him.get_global_transform_interpolated().origin if follows else struck
	var key := "drawn_him" if follows else "drawn_struck"
	most[key] = maxf(most[key], _angle(goal))
	most["ticks"] = maxi(most["ticks"], Engine.get_physics_frames() - tick)
	tick = Engine.get_physics_frames()
	most["n"] += 1
func _early() -> void:
	if bells == null or bells._ringing.is_empty() or him == null or bells._ringing[-1]["age"] < 0.05: return
	most["early"] = maxf(most["early"], _angle(him.get_global_transform_interpolated().origin if follows else struck))
func test_drawn(t: Check) -> void:
	out = "/tmp/claude-0/s/599889995537/scratchpad/effects-artist/out/drawn/"
	DirAccess.make_dir_recursive_absolute(out)
	Game.load_progress("")
	var me := await _begin(t, "first_whistle")
	RenderingServer.render_loop_enabled = true
	RenderingServer.frame_pre_draw.connect(_drawn)
	t.tree.process_frame.connect(_early)
	bells = Game.world.get_node(^"Effects").bells
	for each: bool in [true, false]:
		follows = each
		Game.world.put(me, {"position": [-40, Game.world.sea_level + 170.0, 900], "yaw": 0, "speed": 45})
		var kite := Game.world.add_kite(&"barnaby", null, {"position": [-60, Game.world.sea_level + 178.0, 840], "yaw": 0, "speed": 26})
		kite.set(&"pilot", Level.new())
		await t.ticks(10)
		struck = kite.global_position
		tick = Engine.get_physics_frames()
		him = kite
		Events.bell_answered.emit(kite, struck, not each)
		kite.set(&"fallen", true)
		await t.ticks(50)
		if each:
			await RenderingServer.frame_post_draw
			Game.get_viewport().get_texture().get_image().save_png(out + OS.get_environment("OUT") + ".png")
		await t.ticks(20)
		bells.clear()
		him = null
		Game.world.remove_kite(kite)
		await t.ticks(3)
	RenderingServer.frame_pre_draw.disconnect(_drawn)
	t.tree.process_frame.disconnect(_early)
	print("FILM %s pictures %d, ticks in one picture up to %d. At drawing: beside him %.3f, beside struck %.3f. At process_frame up to %.2f" % [OS.get_environment("OUT"), most["n"], most["ticks"], most["drawn_him"], most["drawn_struck"], most["early"]])
	Game.to_harbour()
	t.ok(true, "")

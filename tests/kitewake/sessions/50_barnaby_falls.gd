extends Node
## Barnaby's fall in flight 3. STAGED: he is put 70 m in front of the player and loses his last cloth by command.
## QA_HIGH: his height. 300 = clear air, 8 = just over the cloud sea, so that he rings inside it. QA_CALM=1: less motion.
var d: Node
func off(to: Vector3, place: Vector3) -> float:
	var c: Vector3 = get_viewport().get_camera_3d().get_global_transform_interpolated().origin
	return rad_to_deg((to - c).angle_to(place - c))
func play() -> void:
	var high := OS.get_environment("QA_HIGH").to_float()
	if OS.get_environment("QA_CALM"): Options.put("reduce_motion", true)
	d.style = "keys"; await d.wait(0.5); await d.tap(KEY_ENTER); await d.wait(0.5); await d.click_on("Fly on"); await d.wait(0.5); await d.click_on("Skip the talk")
	await d.until(d.flying, 30); await d.wait(6)
	var foe: Node3D = Game.world.kites().filter(func(k: Node3D) -> bool: return k != d.P)[0]
	var way: Vector3 = -d.P.basis.z; way.y = 0; way = way.normalized()
	foe.lose_hull(999, "bolt"); await d.wait(0.5); d.note("at half strength: hull %.0f" % foe.hull)
	var me := Transform3D(d.P.basis, Vector3(300, high + 14, 500)); me.basis = Basis(Vector3.UP, 0)
	d.P.place_at(me, 34); foe.place_at(me.translated(Vector3(0, -14, -70)), 30)
	await d.wait(0.5); await d.snap("before")
	Events.bell_rung.connect(func(k: Node3D, at: Vector3) -> void: if k == foe: d.note("HE RINGS at %s, in cloud %s" % [d.plain(at), "cloud" in foe.flags()]))
	foe.pilot.set("hull_floor", 0.0); foe.lose_hull(999, "bolt"); d.note("HIT, less motion %s" % Options.on("reduce_motion"))
	for i: int in 16:
		if Game.phase != &"flying": break
		await d.snap("fall_%02d" % i)
		var lights: Array = Game.world.get_node(^"Effects").bells._ringing
		d.note("FALL %02d he %s flags %s lights %s" % [i, d.plain(foe.position), foe.flags(), lights.map(func(b: Dictionary) -> String: return "age %.1f off him %.1f, off where struck %.1f deg" % [b["age"], off(b["shown"].global_position, foe.get_global_transform_interpolated().origin), off(b["shown"].global_position, b["at"])])])
		if d.P != null and Game.phase == &"flying": d.aim_at(foe.position); d.steer_to(d.aim_at(foe.position).x, clampf(d.aim_at(foe.position).y, -8 if d.P.position.y > 14 else 4, 10))
		await d.wait(0.35)
	d.note("RESULT phase %s" % Game.phase); await d.wait(1.5); await d.snap("after")
